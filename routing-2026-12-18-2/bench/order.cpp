// SPDX-License-Identifier: GPL-2.0-only
// Change only order *inside* each 64-key group. No grouping work inside either timer.
#include "counters.h"

static Trace partition64(const Trace &src,const vector<bool> &child) {
    Trace out;
    require(src.keys.size()%64==0,"incomplete group");
    for (size_t i=0;i<src.keys.size();i+=64) {
        for (bool nested:{false,true}) {
            for (size_t j=i;j<i+64;++j) {
                u32 addr=ntohl(src.keys[j]);
                if (child[addr>>16]==nested) out.push(addr,src.labels[j]);
            }
        }
        require(out.keys.size()==i+64,"lost key");
    }
    require(out.hits==src.hits,"hit count changed");
    return out;
}

static u64 fingerprint(const Trace &t) {
    u64 sum=14695981039346656037ull;
    for (size_t i=0;i<t.keys.size();++i) {
        sum=(sum^ntohl(t.keys[i]))*1099511628211ull;
        sum=(sum^t.labels[i])*1099511628211ull;
    }
    return sum;
}

static void table(const string &name,Group &br) {
    auto p=short_table(name);
    vector<bool> child(65536);
    vector<rib_entry> entries;
    for (auto x:p.routes) {
        require(x.len<=24,"prefix longer than /24");
        if (x.len>16) child[x.net>>16]=true;
        entries.push_back({x.net,x.len,x.value});
    }
    vpp_load(entries.data(),entries.size(),std::count(child.begin(),child.end(),true));
    dpdk_load(entries.data(),entries.size(),0);
    Oracle oracle(p.routes);
    constexpr u32 seed=2026121822,n=65536;
    for (unsigned round=0;round<=3;++round) {
        std::seed_seq seq{seed,stable_id(name),stable_id("uniform32"),round};
        std::mt19937 rng(seq);
        auto t=queries("uniform32",p.routes,oracle,n,rng);
        auto warm=queries("uniform32",p.routes,oracle,16384,rng);
        auto grouped=partition64(t,child);
        auto pre=partition64(warm,child);
        unsigned second=0;
        for (auto k:t.keys) second+=child[ntohl(k)>>16];
        for (unsigned ix=0;ix<2;++ix) {
            bool vpp=bool((round+ix)%2);
            lookup_fn fn=vpp ? vpp_scalar : dpdk_scalar;
            // Pre-touch the same full trace once per method so the first order
            // does not have to populate cache for the other three replays.
            {
                auto keys=t.keys;
                if (!vpp) for (auto &k:keys) k=ntohl(k);
                vector<u32> out(keys.size(),~0u);
                for (size_t j=0;j<keys.size();j+=64) fn(keys.data()+j,out.data()+j,64);
                require(out==t.labels,"prime mismatch");
            }
            // AB, BA for a given table, round and method. Each has its own warm-up.
            for (unsigned step=0;step<4;++step) {
                bool sorted=(step==1 || step==2)^vpp^bool(round%2);
                const Trace &sample=sorted ? grouped : t;
                const Trace &prime=sorted ? pre : warm;
                u64 elapsed=0;
                for (auto v:{&prime,&sample}) {
                    alignas(64) u32 input[64],output[64];
                    for (size_t j=0;j<v->keys.size();j+=64) {
                        for (size_t k=0;k<64;++k)
                            input[k]=vpp ? v->keys[j+k] : ntohl(v->keys[j+k]);
                        std::fill_n(output,64,~0u);
                        u64 start=now_ns();
                        fn(input,output,64);
                        u64 ns=now_ns()-start;
                        if (v==&sample) elapsed+=ns;
                        require(!memcmp(output,v->labels.data()+j,64*sizeof(u32)),"incorrect result");
                    }
                }
                if (!round) continue;
                // One separate counter sweep to avoid clock calls within the counted region.
                auto keys=sample.keys;
                if (!vpp) for (auto &k:keys) k=ntohl(k);
                vector<u32> output(sample.keys.size(),~0u);
                br.start();
                for (size_t j=0;j<keys.size();j+=64) fn(keys.data()+j,output.data()+j,64);
                auto d=br.stop();
                require(output==sample.labels && d.b<=d.a,"invalid counter pass");
                printf("ORDER,%s,%s,%u,%u,%s,%u,%zu,%lu,%lu,%u,%lu,%lu,%lu,%lu,%lu\n",
                       name.c_str(),vpp?"vpp":"dpdk",round,step,sorted?"grouped":"original",
                       n,sample.hits,fingerprint(t),fingerprint(sample),second,elapsed,d.a,d.b,d.enabled,d.running);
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
    require(CPU_COUNT(&cpus)==1 && argc==2,"usage: taskset -c CPU ./order PMU_TYPE");
    unsigned pmu=std::stoul(argv[1]);
    printf("COUNTERS,%d,%u,0xc4,0xc5\n",sched_getcpu(),pmu);
    Group br(pmu,0xc4,0xc5);
    for (const char *ds:{"scatter100k","real100k"}) table(ds,br);
    puts("PASS");
    return 0;
} catch (const std::exception &e) {
    fprintf(stderr,"FAIL: %s\n",e.what());
    return 1;
}
