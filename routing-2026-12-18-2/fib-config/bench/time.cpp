// SPDX-License-Identifier: GPL-2.0-only
// This program is installed only in the diskless guest initramfs.
#define RB_TEST_RUN_FIB 1
#include "bpf.h"
#include "routes.h"
#include "netlink.h"
#include "run_guest.h"
namespace vector_run {
#include "run_native.h"
}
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
    printf("DATA,%s,%zu,%lu\n",name.c_str(),r.size(),o.coverage());
    load_fib(r,id);
    Fds fds;
    int io=fds.keep(create_map(BPF_MAP_TYPE_ARRAY,4,sizeof(vector_run::Vector),1));
    Method direct("fib",RB_FIB,id);
    Method helper("jit_fib",RB_JIT,fds.keep(Program{}.fib(id)));
    Method vector64("jit_fib64",RB_JIT,fds.keep(Program{io}.fib(id)));
    for (const Method *m:{&helper,&vector64}) {
        bpf_prog_info info{};
        bpf_attr a{};
        a.info.bpf_fd=m->req.target;
        a.info.info_len=sizeof(info);
        a.info.info=uintptr_t(&info);
        checked(syscall(SYS_bpf,BPF_OBJ_GET_INFO_BY_FD,&a,sizeof(a)),"program info");
        require(info.jited_prog_len,"JIT disabled");
        printf("JIT,%s,%s,%u\n",name.c_str(),m->name.c_str(),info.jited_prog_len);
    }
    const auto query=[&](const Method &m,const Trace &t){
        return &m==&vector64 ? vector_run::run(io,m,t) : run(fd,m,t);
    };
    vector<Method *> methods{&direct,&helper,&vector64};
    {
        Trace edges;
        const auto all=o.edges();
        const size_t checks=std::min<size_t>(4096,all.size());
        for (size_t i=0; i<checks; ++i) {
            u32 key=all[i*(all.size()-1)/(checks-1)];
            edges.push(key,o.find(key));
        }
        for (const auto m:methods) query(*m,edges);
        printf("CHECK,%s,%zu,3\n",name.c_str(),checks);
    }
    std::mt19937 order(seed^stable_id(name));
    std::shuffle(methods.begin(),methods.end(),order);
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
        std::rotate(methods.begin(),methods.begin()+1,methods.end());
        for (const auto m:methods) {
            query(*m,warm);
            auto x=query(*m,t);
            require(x.batches==count/(m==&vector64 ? native_batch : RB_BATCH)
                    && x.elapsed>x.steal,"bad guest totals");
            if (i) printf("ROW,%s,%s,%s,%u,%u,%zu,%lu,%lu,%lu,%lu,%lu\n",
                  name.c_str(),profile.c_str(),m->name.c_str(),i,count,t.hits,x.elapsed,x.batches,
                  x.worst,x.steal,x.interrupted);
        }
        printf("ROUND,%s,%u\n",name.c_str(),i);
    }
}

int main() try {
    setvbuf(stdout,nullptr,_IOLBF,0);
    int fd=checked(open("/dev/routebench",O_RDWR),"open guest routebench device");
    enable_guest_loopback();
    std::ofstream enable("/proc/sys/net/ipv4/conf/lo/forwarding");
    enable<<"1\n";
    enable.close();
    require(bool(enable),"enable guest loopback forwarding");
    printf("PARAMS,%u,%u,%u,0,%d,%d\n",rounds,count,seed,RB_BATCH,native_batch);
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
