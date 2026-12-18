/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "common.h"
#include <fstream>
#include <random>
#include <set>
#include <tuple>

struct Policy {
    Routes routes;
    u32 buckets = 1024, limit = 65536, seed = 0x45123456;
};

inline Route parse_route(const string &text, u32 value) {
    auto p = text.find('/');
    auto ip = text.substr(0, p);
    u32 n = (p == string::npos) ? 32 : std::stoul(text.substr(p+1));
    in_addr a{};
    require(inet_pton(AF_INET, ip.c_str(), &a) == 1 && n > 0 && n <= 32, "bad CIDR");
    Route r{ntohl(a.s_addr), n, value};
    require((r.net & r.mask()) == r.net && value && value < 0x80000000u, "bad route");
    return r;
}
inline bool normal_unicast(u32 a) {
    u32 x=a>>24, y=a>>16, z=a>>8;
    return x && x < 224 && x != 10 && x != 127 && (a>>22) != (0x64400000u>>22)
        && y != 0xa9fe && (a>>20) != 0xac1 && y != 0xc0a8 && (y>>1) != 0x6309
        && z != 0xc00000 && z != 0xc00002 && z != 0xc63364 && z != 0xcb0071;
}
inline Policy policy(const string &name, const string &dir) {
    Policy p;
    if (name == "p100" || name == "p1000") {
        std::mt19937 rng(6122026);
        std::set<u32> nets;
        while (nets.size() < (name == "p100" ? 100 : 1000)) {
            u32 net = rng() & 0xffffff00u;
            if (normal_unicast(net) && nets.insert(net).second)
                p.routes.push_back({net, 24, u32(1+nets.size()%256)});
        }
    } else if (name == "bypass") {
        std::ifstream in(dir+"/bypass.save");
        string line, network;
        std::getline(in, line);
        int count = 0;
        require(sscanf(line.c_str(),
            "create bypass hash:net family inet hashsize %u maxelem %u skbinfo bucketsize 12 initval %x%n",
            &p.buckets, &p.limit, &p.seed, &count) == 3 && size_t(count) == line.size(), "unexpected ipset header");
        while (std::getline(in, line)) {
            char cidr[40];
            u32 val;
            require(sscanf(line.c_str(), "add bypass %39s skbmark %x%n", cidr, &val, &count)==2
                    && size_t(count)==line.size(), "unexpected set entry");
            p.routes.push_back(parse_route(cidr, val));
        }
    } else if (name == "full") {
        std::ifstream in(dir+"/full.txt");
        string cidr;
        p.buckets = p.limit = 1u<<21;
        while (in >> cidr) {
            auto r = parse_route(cidr, 1);
            // Real prefixes, synthetic nonzero forwarding labels. Include length
            // so a wrong less-specific hit cannot return the expected value.
            r.value = (r.len << 8) | ((r.net * 0x9e3779b1u) >> 24);
            p.routes.push_back(r);
        }
        require(p.routes.size()==1109764, "wrong full RIB size");
    } else throw std::runtime_error("unknown dataset: "+name);
    require(!p.routes.empty() && p.routes.size()<=p.limit, "empty or oversized set");
    std::sort(p.routes.begin(), p.routes.end(), [](const Route &a, const Route &b) {
        return std::tie(a.len,a.net) < std::tie(b.len,b.net);
    });
    return p;
}

// At each target length update less-specific entries first. For equal target
// keys, the most specific original route wins. Different lengths stay separate.
inline Routes expand(const Routes &routes) {
    Routes result;
    for (u32 target : {16,24,32}) {
        vector<std::pair<u32,u64>> entries;
        for (const auto &r : routes) {
            if (r.len>target || (target!=16 && r.len<=target-8)) continue;
            auto step = 1ULL << (32-target);
            for (u64 a=r.net; a<r.end(); a+=step)
                entries.emplace_back(u32(a), (u64(r.len)<<32) | r.value);
        }
        std::sort(entries.begin(), entries.end());
        for (size_t i=0; i<entries.size(); ++i)
            if (i+1==entries.size() || entries[i].first != entries[i+1].first)
                result.push_back({entries[i].first, target, u32(entries[i].second)});
    }
    return result;
}

// Independent reference using disjoint intervals. At every boundary process
// removals before additions and take the longest remaining prefix.
class Oracle {
    vector<u32> starts, answers;
public:
    explicit Oracle(const Routes &r) {
        struct Event { u64 pos; u32 length, value; };
        vector<Event> e;
        e.reserve(r.size()*2 + 1);
        for (auto x : r) {
            e.push_back({x.net,x.len,x.value});
            e.push_back({x.end(),x.len,0});
        }
        std::sort(e.begin(), e.end(), [](const Event &a, const Event &b) {
            return std::tie(a.pos,a.value) < std::tie(b.pos,b.value);
        });
        u32 active[33]{};
        if (e[0].pos) { starts.push_back(0); answers.push_back(0); }
        for (size_t i=0; i<e.size();) {
            u64 at = e[i].pos;
            while (i < e.size() && e[i].pos == at) {
                const auto &x = e[i++];
                require((active[x.length]!=0) != (x.value!=0), "duplicate or invalid prefix");
                active[x.length] = x.value;
            }
            if (at > UINT32_MAX) break;
            int length = 32;
            while (length && !active[length]) --length;
            starts.push_back(u32(at));
            answers.push_back(active[length]);
        }
    }
    u32 find(u32 a) const {
        auto it = std::upper_bound(starts.begin(), starts.end(), a);
        return answers[(it-starts.begin())-1];
    }
    // Produce non-overlapping [start,end) ranges for an interval map.
    // Adjacent addresses with the same effective label share one range.
    template<typename Fn> void ranges(Fn add) const {
        for (size_t i=0; i<starts.size();) {
            u64 lo=starts[i];
            u32 v=answers[i++];
            while (i<starts.size() && answers[i]==v) ++i;
            if (v) add(lo,i==starts.size() ? 1ULL<<32 : u64(starts[i]),v);
        }
    }
    vector<u32> edges() const {
        vector<u32> v;
        v.reserve(starts.size()*2);
        for (auto x : starts) {
            if (x && v.back() != x-1) v.push_back(x-1);
            v.push_back(x);
        }
        if (v.back() != UINT32_MAX) v.push_back(UINT32_MAX);
        return v;
    }
    u64 coverage() const {
        u64 n=0;
        for (size_t i=0; i<starts.size(); ++i)
            if (answers[i]) n += ((i+1 < starts.size()) ? starts[i+1] : 1ULL<<32)-starts[i];
        return n;
    }
};

struct Trace {
    vector<u32> keys, labels;
    size_t hits=0;
    void push(u32 addr, u32 val) {
        keys.push_back(htonl(addr));
        labels.push_back(val);
        hits += val != 0;
    }
};
inline Trace probes(const string &profile, const Routes &r, const Oracle &o,
                    u32 count, std::mt19937 &rng) {
    Trace t;
    t.keys.reserve(count); t.labels.reserve(count);
    std::uniform_int_distribution<size_t> choose(0, r.size()-1);
    for (u32 i=0; i<count; ++i) {
        u32 addr, value;
        if (profile=="hit" || (profile=="mixed" && i<count/2)) {
            auto &x = r[choose(rng)];
            addr = x.net | (rng() & ~x.mask());
            value = o.find(addr);
            require(value != 0, "failed hit generation");
        } else {
            do { addr = rng(); } while (!normal_unicast(addr) ||
                    (profile!="uniform" && o.find(addr)));
            value = o.find(addr);
        }
        t.push(addr, value);
    }
    if (profile=="mixed") {
        for (size_t i=count; i>1; --i) {
            auto j=std::uniform_int_distribution<size_t>(0,i-1)(rng);
            std::swap(t.keys[i-1], t.keys[j]);
            std::swap(t.labels[i-1], t.labels[j]);
        }
    }
    return t;
}
