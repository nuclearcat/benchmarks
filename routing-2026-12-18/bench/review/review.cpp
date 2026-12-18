/* SPDX-License-Identifier: GPL-2.0-only */
// Compare stock inline forwarding functions on the same key stream used
// for the guest-only Linux tests. Table construction precedes all timing.
#include "../bpf.h"
#include "../netlink.h"
#include "../run_guest.h"
#include "../selection.h"
#include "lookup.h"
#include "perf.h"
#include <fcntl.h>
#include <numeric>
#include <unordered_set>
#include <sys/resource.h>

#include "inputs.h"

struct Geometry {
    vector<bool> parents16=vector<bool>(65536),parents24=vector<bool>(1u<<24);
    Geometry(const Routes &r,const string &name,const Oracle &o) {
        vector<rib_entry> entries;
        size_t n16=0,n24=0,slash24=0;
        unsigned hist[33]{};
        for (const auto &x : r) {
            require(x.value && x.value<0x1000000,"invalid label");
            entries.push_back({x.net,x.len,x.value});
            ++hist[x.len];
            slash24+=x.len==24;
            if (x.len>16 && !parents16[x.net>>16]) {
                ++n16;
                parents16[x.net>>16]=true;
            }
            if (x.len>24 && !parents24[x.net>>8]) {
                ++n24;
                parents24[x.net>>8]=true;
            }
        }
        auto v=vpp_load(entries.data(),entries.size(),n16+n24);
        auto d=dpdk_load(entries.data(),entries.size(),n24);
        printf("DATA,%s,%zu,%zu,%lu,%zu,%zu,%zu,%zu,%zu,%zu,%zu\n",name.c_str(),
               r.size(),slash24,o.coverage(),n16,n24,v.root,v.count*v.extension,
               d.root,d.count*d.extension,anon_huge_kib());
        printf("HIST,%s",name.c_str());
        for (auto n : hist) printf(",%u",n);
        puts("");
    }
    ~Geometry() { vpp_free(); dpdk_free(); }
};

#include "traffic.h"

struct Inputs {
    const Trace &t;
    vector<u32> be_chain,host,host_chain,answers;
    u64 fingerprint=14695981039346656037ull;
    size_t second=0,third=0,lines=0;
    Inputs(const Trace &trace,const Geometry &g,bool stats) : t(trace) {
        size_t n=t.keys.size();
        require(n && !(n%4),"x4 lookup needs a multiple of 4");
        be_chain.resize(n); host.resize(n); host_chain.resize(n); answers.resize(n);
        vector<bool> used(stats ? 1u<<20 : 0);
        u32 prev=0;
        for (size_t i=0;i<n;++i) {
            u32 a=ntohl(t.keys[i]);
            host[i]=a;
            be_chain[i]=t.keys[i]^token(prev);
            host_chain[i]=a^token(prev);
            prev=t.labels[i];
            if (stats) {
                fingerprint=(fingerprint^a)*1099511628211ull;
                fingerprint=(fingerprint^prev)*1099511628211ull;
                second+=g.parents16[a>>16];
                third+=g.parents24[a>>8];
                if (!used[a>>12]) {used[a>>12]=true; ++lines;}
            }
        }
    }
};

static void baseline(const u32 *src,u32 *dst,size_t n) {
    memcpy(dst,src,n*sizeof(u32));
}

struct Direct {
    const char *name;
    lookup_fn func;
    bool network_order,chain,copy;
    bool chunks=false;
    Timing measure(Inputs &in,Events *pmu,Counts &c) const {
        const auto &keys=network_order ? (chain ? in.be_chain : in.t.keys)
                                       : (chain ? in.host_chain : in.host);
        const auto &answers=copy ? keys : in.t.labels;
        std::fill(in.answers.begin(),in.answers.end(),UINT32_MAX);
        Timing x;
        if (chunks) {
            // Match RB_RUN batch size and hot input/output buffers. Exclude
            // the copies around the timed loop just as the driver does.
            alignas(64) u32 src[RB_BATCH],dst[RB_BATCH]{};
            for (size_t i=0;i<keys.size();i+=RB_BATCH) {
                size_t len=std::min<size_t>(RB_BATCH,keys.size()-i);
                memcpy(src,keys.data()+i,len*sizeof(u32));
                auto start=now_ns();
                func(src,dst,len);
                x.elapsed+=now_ns()-start;
                memcpy(in.answers.data()+i,dst,len*sizeof(u32));
            }
        } else {
            if (pmu) pmu->start();
            auto start=now_ns();
            func(keys.data(),in.answers.data(),keys.size());
            x.elapsed=now_ns()-start;
            if (pmu) c=pmu->stop();
        }
        if (in.answers!=answers) {
            auto idx=std::mismatch(answers.begin(),answers.end(),in.answers.begin()).first-answers.begin();
            throw std::runtime_error(string("incorrect result ")+name+" query "+to_string(idx)+
                    " expected "+to_string(answers[idx])+" actual "+to_string(in.answers[idx]));
        }
        return x;
    }
};

static void test(int fd,unsigned id,const string &name,u32 rounds,u32 n,u32 seed, Events &pmu) {
    auto p=review_policy(name);
    const auto &r=p.routes;
    const Oracle o(r);
    const Geometry g(r,name,o);
    Fds fds;
    vector<Method> kernel;
    if (fd>=0) {
        load_fib(r,id);
        kernel.emplace_back("fib",RB_FIB,id);
        kernel.emplace_back("jit_fib",RB_JIT,fds.keep(Program{}.fib(id)));
        kernel.emplace_back("jit_empty",RB_JIT,fds.keep(Program{}.empty()));
        add_maps(kernel,fds,r,"lpm",true);
        add_maps(kernel,fds,r,"hash",false);
        add_pages(kernel,fds,r,16);
        add_pages(kernel,fds,r,24);
    }
    vector<Direct> direct{
        {"vpp",vpp_scalar,true,false,false},
        {"vpp4",vpp_four,true,false,false},
        {"vpp_chain",vpp_chain,true,true,false},
        {"dpdk",dpdk_scalar,false,false,false},
        {"dpdk4",dpdk_four,false,false,false},
        {"dpdk_chain",dpdk_chain,false,true,false},
        {"memcpy",baseline,false,false,true}
    };
    if (fd>=0) {
        direct.push_back({"vpp_batch",vpp_scalar,true,false,false,true});
        direct.push_back({"dpdk_batch",dpdk_scalar,false,false,false,true});
    }
    std::erase_if(direct,[](const Direct &m){return !selected.has(m.name);});
    std::erase_if(kernel,[](const Method &m){return !selected.has(m.name);});
    vector<size_t> methods(direct.size()+kernel.size());
    std::iota(methods.begin(),methods.end(),0);
    {
        Trace edges;
        for (u32 x : o.edges()) edges.push(x,o.find(x));
        for (auto &k : kernel) run(fd,k,edges);
        size_t num=edges.keys.size();
        while (edges.keys.size()%4) edges.push(0,o.find(0));
        Inputs in(edges,g,false);
        Counts c;
        for (auto &d : direct) d.measure(in,nullptr,c);
        printf("CHECK,%s,%zu,%zu\n",name.c_str(),num,methods.size());
    }
    bool sweep=name=="sweep";
    vector<string> profiles{"uniform32","hit","miss","mixed","hot"};
    if (sweep) {
        profiles.clear();
        for (auto kib : {4,16,32,64,128,256,512,1024,2048,4096,8192,16384,24576,32768,49152,65536})
            profiles.push_back("kib"+to_string(kib));
    }
    selected.check(methods.size(),profiles);
    std::mt19937 order(seed^stable_id(name)^0xf2c7c932u);
    for (unsigned i=0;i<=rounds;i++) {
        std::shuffle(profiles.begin(),profiles.end(),order);
        for (auto &profile : profiles) {
            if (!selected.profile.empty() && selected.profile!=profile) continue;
            // Keep trace generation independent of the scheduled methods.
            std::seed_seq seq{seed,stable_id(name),stable_id(profile),i};
            std::mt19937 rng(seq);
            auto t=queries(profile,r,o,n,rng);
            Inputs in(t,g,true);
            auto m=std::min(n,128000u);
            Trace warm;
            if (profile=="hot") {
                warm.keys.assign(t.keys.begin(),t.keys.begin()+m);
                warm.labels.assign(t.labels.begin(),t.labels.begin()+m);
            } else warm=queries(profile,r,o,m,rng);
            Inputs pre(warm,g,false);
            if (i) printf("TRACE,%s,%s,%u,%u,%zu,%zu,%zu,%zu,%lu\n",
                          name.c_str(),profile.c_str(),i,n,t.hits,in.second,in.third,in.lines,in.fingerprint);
            std::shuffle(methods.begin(),methods.end(),order);
            for (size_t k : methods) {
                Counts c;
                Timing x;
                const char *method;
                if (k<direct.size()) {
                    auto &d=direct[k];
                    method=d.name;
                    d.measure(pre,nullptr,c);
                    x=d.measure(in,i ? &pmu : nullptr,c);
                } else {
                    auto &d=kernel[k-direct.size()];
                    method=d.name.c_str();
                    run(fd,d,warm);
                    x=run(fd,d,t);
                }
                if (i) printf("ROW,%s,%s,%s,%u,%u,%zu,%lu,%lu,%lu,%lu,%lu,%lu,%lu,%lu\n",
                             name.c_str(),profile.c_str(),method,i,n,t.hits,x.elapsed,x.steal,
                             x.interrupted,c.enabled,c.running,c.refs,c.miss,c.cycles);
            }
        }
        printf("ROUND,%s,%u\n",name.c_str(),i);
    }
    printf("HUGE,%s,%zu\n",name.c_str(),anon_huge_kib());
}

int main(int argc,char **argv) try {
    setvbuf(stdout,nullptr,_IOLBF,0);
    selected.parse(argc,argv);
    require(argc>=6,"usage: review --vm|--plain|--pmu|--thp ROUNDS COUNT SEED DATASET ...");
    string mode=argv[1];
    unsigned rounds=std::stoul(argv[2]), n=std::stoul(argv[3]);
    u32 seed=std::stoul(argv[4]);
    require(n>=1000 && !(n%4) && rounds,"bad counts");
    int fd=-1,pmu=0;
    large_pages=mode=="--thp";
    if (mode=="--vm") {
        fd=checked(open("/dev/routebench",O_RDWR),"open /dev/routebench");
        enable_guest_loopback();
        std::ofstream enable("/proc/sys/net/ipv4/conf/lo/forwarding");
        enable<<"1\n";
        enable.close();
        require(bool(enable),"enable guest loopback forwarding");
    } else if (mode=="--pmu" || large_pages) {
        cpu_set_t cpus;
        checked(sched_getaffinity(0,sizeof(cpus),&cpus),"affinity");
        require(CPU_COUNT(&cpus)==1,"pin to one CPU");
        for (string type : {"cpu_core","cpu_atom"}) {
            string path="/sys/devices/"+type+"/";
            std::ifstream ls(path+"cpus");
            unsigned lo,hi;
            char hyphen;
            if (!(ls>>lo>>hyphen>>hi) || hyphen!='-') continue;
            auto cpu=unsigned(sched_getcpu());
            if (cpu>=lo && cpu<=hi) {
                std::ifstream(path+"type")>>pmu;
                for (auto [file,expect] : {std::pair{"cache-references","event=0x2e,umask=0x4f"},
                       {"cache-misses","event=0x2e,umask=0x41"},{"cpu-cycles","event=0x3c"}}) {
                    string val;
                    std::ifstream(path+"events/"+file)>>val;
                    require(val==expect,"different PMU aliases");
                }
            }
        }
        require(pmu,"unknown PMU. Use --plain without counters");
    } else require(mode=="--plain","unknown mode");
    printf("PARAMS,%s,%u,%u,%u,%d,%d\n",mode.c_str(),rounds,n,seed,sched_getcpu(),pmu);
    Events events(pmu);
    for (int i=5;i<argc;i++) test(fd,100+i-5,argv[i],rounds,n,seed,events);
    if (fd>=0) close(fd);
    printf("PASS\n");
    return 0;
} catch (const std::exception &e) {
    fprintf(stderr,"FAIL: %s\n",e.what());
    return 1;
}
