// SPDX-License-Identifier: GPL-2.0-only
#include "counters.h"

struct Test { const char *name; lookup_fn fn; bool be,chain; };

static void table(const string &name,Group &br,Group &ipc) {
    auto p=short_table(name);
    std::vector<bool> child(65536);
    vector<rib_entry> entries;
    for (auto x:p.routes) {
        require(x.len<=24,"these inputs end at /24");
        if (x.len>16) child[x.net>>16]=true;
        entries.push_back({x.net,x.len,x.value});
    }
    vpp_load(entries.data(),entries.size(),std::count(child.begin(),child.end(),true));
    dpdk_load(entries.data(),entries.size(),0);
    Oracle oracle(p.routes);
    vector<Test> methods{{"vpp",vpp_scalar,true,false},{"dpdk",dpdk_scalar,false,false},
                         {"vpp_chain",vpp_chain,true,true},{"dpdk_chain",dpdk_chain,false,true}};
    constexpr unsigned seed=2026121822,n=65536;
    std::mt19937 order(seed^stable_id(name));
    for (unsigned round=0;round<=3;++round) {
        std::seed_seq seq{seed,stable_id(name),stable_id("uniform32"),round};
        std::mt19937 rng(seq);
        auto t=queries("uniform32",p.routes,oracle,n,rng);
        auto warm=queries("uniform32",p.routes,oracle,16384,rng);
        u64 hash=14695981039346656037ull;
        unsigned second=0;
        for (unsigned j=0;j<n;++j) {
            u32 a=ntohl(t.keys[j]);
            hash=(hash^a)*1099511628211ull;
            hash=(hash^t.labels[j])*1099511628211ull;
            second+=child[a>>16];
        }
        std::shuffle(methods.begin(),methods.end(),order);
        for (auto m:methods) {
            for (const Trace *v:{&warm,&t}) {
                auto keys=v->keys;
                for (size_t j=0;j<keys.size();++j) {
                    if (!m.be) keys[j]=ntohl(keys[j]);
                    if (m.chain && (j%64)) keys[j]^=token(v->labels[j-1]);
                }
                vector<u32> out(keys.size(),~0u);
                const bool measured=round && v==&t;
                auto sweep=[&](Group &g) {
                    std::fill(out.begin(),out.end(),~0u);
                    if (measured) g.start();
                    for (size_t j=0;j<keys.size();j+=64) m.fn(keys.data()+j,out.data()+j,64);
                    auto result=measured ? g.stop() : Raw{};
                    require(out==v->labels,"answer mismatch");
                    return result;
                };
                Raw d=sweep(br);
                if (measured) {
                    Raw c=sweep(ipc);
                    require(d.b<=d.a && c.b,"invalid event counts");
                    printf("PMU,%s,%s,%u,%u,%lu,%u,%lu,%lu,%lu,%lu,%lu,%lu,%lu,%lu\n",
                           name.c_str(),m.name,round,n,hash,second,d.a,d.b,
                           c.a,c.b,d.enabled,d.running,c.enabled,c.running);
                }
            }
        }
    }
    vpp_free();
    dpdk_free();
}

int main(int argc,char **argv) try {
    setvbuf(stdout,nullptr,_IOLBF,0);
    cpu_set_t cpus;
    checked(sched_getaffinity(0,sizeof(cpus),&cpus),"affinity");
    require(CPU_COUNT(&cpus)==1 && argc==2,"usage: taskset -c CPU ./branches PMU_TYPE");
    unsigned pmu=std::stoul(argv[1]);
    printf("COUNTERS,%d,%u,0xc4,0xc5,0x3c,0xc0\n",sched_getcpu(),pmu);
    Group br(pmu,0xc4,0xc5),ipc(pmu,0x3c,0xc0);
    for (const char *ds:{"scatter100k","real100k"}) table(ds,br,ipc);
    puts("PASS");
    return 0;
} catch (const std::exception &e) {
    fprintf(stderr,"FAIL: %s\n",e.what());
    return 1;
}
