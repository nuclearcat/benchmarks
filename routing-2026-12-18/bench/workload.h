/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "selection.h"
#include "review/inputs.h"

// Extra sensitivity tests. Use real /24s or isolate one winning prefix length
// in the complete policy. All profiles still use the ordinary lookup code.
static Trace matched_length(u32 length, const Routes &r, const Oracle &o,
                            const Oracle &winning, u32 count, std::mt19937 &rng) {
    Routes only;
    for (auto x : r) if (x.len==length) only.push_back(x);
    require(!only.empty(), "missing requested prefix length");
    std::uniform_int_distribution<size_t> choose(0,only.size()-1);
    Trace t;
    for (u64 tries=0; t.keys.size()<count; ++tries) {
        if (tries>=count*100ULL) throw std::runtime_error("no reachable hits at this length");
        const Route &x = only[choose(rng)];
        u32 addr = x.net | (rng() & ~x.mask());
        if (winning.find(addr)==length) t.push(addr,o.find(addr));
    }
    return t;
}

static void bench(int fd, unsigned id, const string &name, unsigned rounds, unsigned count, u32 seed) {
    bool lengths = name=="lengths";
    bool sample = name=="sample100" || name=="sample1000";
    Policy p=review_policy((lengths || sample) ? "bypass" : name);
    if (name=="real100k" || name=="scatter100k") p.buckets=p.limit=262144;
    if (sample) {
        std::erase_if(p.routes, [](Route x) { return x.len!=24; });
        std::mt19937 layout(seed);
        std::shuffle(p.routes.begin(),p.routes.end(),layout);
        u32 n = name=="sample100" ? 100 : 1000;
        require(p.routes.size()>=n, "not enough real /24 routes");
        p.routes.resize(n);
        std::sort(p.routes.begin(),p.routes.end(),[](Route a,Route b){return a.net<b.net;});
    }
    Oracle o(p.routes);
    printf("DATA,%s,%zu,%llu\n", name.c_str(), p.routes.size(), (unsigned long long)o.coverage());
    Fds fds;
    auto methods = prepare(lengths ? "bypass" : name, p, id, fds, fd);
    {
        Trace edges;
        for (u32 x : o.edges()) edges.push(x,o.find(x));
        size_t checked_methods=0;
        for (const auto &m : methods) if (selected.has(m.name)) {
            run(fd,m,edges);
            ++checked_methods;
        }
        require(selected.methods.empty() || selected.methods.size()==checked_methods,
                "unsupported or duplicate method");
        printf("CHECK,%s,%zu,%zu\n",name.c_str(),edges.keys.size(),checked_methods);
    }
    std::mt19937 rng(seed+id);
    std::mt19937 order(seed^id^0xf2c7c932u);
    vector<string> profiles{"hit","miss","mixed","uniform","hot"};
    std::optional<Oracle> winning;
    if (sample) profiles={"mixed"};
    if (lengths) {
        profiles={"hit32","hit24","hit16","hit12","miss"};
        Routes labeled=p.routes;
        for (auto &r : labeled) r.value=r.len;
        winning.emplace(labeled);
    }
    selected.check(selected.methods.size(),profiles);
    auto trace = [&](const string &profile, u32 n) {
        if (lengths && profile.starts_with("hit"))
            return matched_length(std::stoul(profile.substr(3)),p.routes,o,*winning,n,rng);
        return probes(profile,p.routes,o,n,rng);
    };
    for (unsigned i=0; i<=rounds; ++i) {
        std::shuffle(profiles.begin(), profiles.end(), order);
        for (const auto &profile : profiles) {
            Trace t;
            if (profile=="hot") {
                Trace small = probes("mixed",p.routes,o,1024,rng);
                for (u32 j=0; j<count/1024; ++j) {
                    t.keys.insert(t.keys.end(),small.keys.begin(),small.keys.end());
                    t.labels.insert(t.labels.end(),small.labels.begin(),small.labels.end());
                    t.hits += small.hits;
                }
            } else {
                t = trace(profile,count);
            }
            require(t.keys.size()==count, "bad trace size");
            if (profile!="uniform") {
                size_t n = profile.starts_with("hit") ? count : profile=="miss" ? 0 : count/2;
                require(t.hits==n, "bad hit ratio");
            }
            // Warm up on independent inputs of the same distribution.
            // Hot traffic intentionally repeats the exact same 1,024 probes.
            auto warm_n=std::min(count, name=="full" ? 131072u : 16384u);
            Trace warm = profile=="hot" ? Trace{} : trace(profile,warm_n);
            if (profile=="hot") {
                warm.keys.assign(t.keys.begin(),t.keys.begin()+warm_n);
                warm.labels.assign(t.labels.begin(),t.labels.begin()+warm_n);
            }
            std::shuffle(methods.begin(),methods.end(),order);
            // Generate all probes and shuffle the full list to preserve the
            // original RNG sequence when timing a single named method.
            if (!selected.profile.empty() && selected.profile!=profile) continue;
            for (const auto &m : methods) {
                if (!selected.has(m.name)) continue;
                run(fd,m,warm);
                Timing s=run(fd,m,t);
                if (i) printf("ROW,%s,%s,%s,%u,%u,%zu,%lu,%lu,%lu,%lu,%lu\n",
                       name.c_str(),profile.c_str(),m.name.c_str(),i,count,t.hits,
                       s.elapsed,s.steal,s.interrupted,s.batches,s.worst);
            }
        }
        printf("ROUND,%s,%u\n",name.c_str(),i);
    }
}
