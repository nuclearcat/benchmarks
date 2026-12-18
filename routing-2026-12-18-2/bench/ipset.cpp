// SPDX-License-Identifier: GPL-2.0-only
// Runs only inside the disposable guest built for the original experiment.
#include "batch.h"
#include "run_guest.h"
#include "review/perf.h"
#include "review/traffic.h"
#include <fcntl.h>
#include <sched.h>
#include "short.h"

static constexpr u32 seed=2026121822, count=65536, rounds=3;
static void measure(int fd, const string &name, unsigned id) {
    auto p=short_table(name);
    const auto &r=p.routes;
    Oracle o(r);
    const string profile=name.ends_with("100k") ? "uniform32" : "mixed";
    if (profile=="uniform32") p.buckets=p.limit=262144;
    if (name=="full") p.buckets=p.limit=1u<<21;
    printf("DATA,%s,%zu,%lu\n",name.c_str(),r.size(),o.coverage());
    printf("SET,%s,%u,%u,%u\n",name.c_str(),p.buckets,p.limit,p.seed);
    load_ipset(r,id,p.buckets,p.limit,p.seed);
    Method method("ipset",RB_IPSET,id);
    {
        Trace edges;
        const auto all=o.edges();
        const size_t checks=std::min<size_t>(4096,all.size());
        for (size_t i=0; i<checks; ++i) {
            u32 key=all[i*(all.size()-1)/(checks-1)];
            edges.push(key,o.find(key));
        }
        run(fd,method,edges);
        printf("CHECK,%s,%zu,1\n",name.c_str(),checks);
    }
    for (u32 i=0; i<=rounds; ++i) {
        std::seed_seq seq{seed,stable_id(name),stable_id(profile),i};
        std::mt19937 rng(seq);
        auto t=queries(profile,r,o,count,rng);
        auto warm=queries(profile,r,o,16384,rng);
        if (i) {
            u64 fingerprint=14695981039346656037ull;
            for (u32 j=0;j<count;++j) {
                fingerprint=(fingerprint^ntohl(t.keys[j]))*1099511628211ull;
                fingerprint=(fingerprint^t.labels[j])*1099511628211ull;
            }
            printf("TRACE,%s,%s,%u,%u,%zu,%lu\n",name.c_str(),profile.c_str(),i,count,t.hits,fingerprint);
        }
        run(fd,method,warm);
        Timing x=run(fd,method,t);
        require(x.batches==count/RB_BATCH && x.elapsed>x.steal,"bad guest totals");
        if (i) printf("ROW,%s,%s,ipset,%u,%u,%zu,%lu,%lu,%lu,%lu,%lu\n",
                      name.c_str(),profile.c_str(),i,count,t.hits,x.elapsed,x.batches,x.worst,x.steal,x.interrupted);
        printf("ROUND,%s,%u\n",name.c_str(),i);
    }
}

int main() try {
    setvbuf(stdout,nullptr,_IOLBF,0);
    int fd=checked(open("/dev/routebench",O_RDWR),"open guest routebench device");
    printf("PARAMS,%u,%u,%u,0,%d\n",rounds,count,seed,RB_BATCH);
    unsigned id=100;
    for (const char *table : {"p100","p1000","scatter100k","real100k","full"})
        measure(fd,table,id++);
    close(fd);
    puts("PASS");
    return 0;
} catch (const std::exception &e) {
    fprintf(stderr,"FAIL: %s\n",e.what());
    return 1;
}
