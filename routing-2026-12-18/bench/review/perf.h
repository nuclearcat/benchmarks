/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "../common.h"
#include <linux/perf_event.h>
#include <sys/syscall.h>
#include <sys/mman.h>
#include <ctime>
#include <fstream>

static u64 now_ns() {
    timespec t{};
    checked(clock_gettime(CLOCK_MONOTONIC_RAW,&t),"clock");
    return u64(t.tv_sec)*1000000000+t.tv_nsec;
}

struct Counts {
    u64 n=0,enabled=0,running=0,refs=0,miss=0,cycles=0;
};

// Task-scoped events on just the native user process. Both PMUs advertise
// these three raw encodings in sysfs on the tested Alder Lake host.
class Events {
    Fds fds;
    int leader=-1;
    Counts prev{};
public:
    explicit Events(int pmu) {
        if (!pmu) return;
        for (unsigned encoding : {0x4f2eu,0x412eu,0x3cu}) {
            perf_event_attr e{};
            e.size=sizeof(e); e.type=pmu;
            e.config=encoding;
            e.exclude_kernel=e.exclude_hv=1;
            e.disabled=leader<0;
            e.read_format=PERF_FORMAT_GROUP|PERF_FORMAT_TOTAL_TIME_ENABLED|PERF_FORMAT_TOTAL_TIME_RUNNING;
            int f=fds.keep(checked(syscall(SYS_perf_event_open,&e,0,-1,leader,
                                          PERF_FLAG_FD_CLOEXEC),"perf_event_open"));
            if (leader<0) leader=f;
        }
    }
    void start() const {
        if (leader>=0)
            checked(ioctl(leader,PERF_EVENT_IOC_ENABLE,PERF_IOC_FLAG_GROUP),"perf enable");
    }
    Counts stop() {
        Counts c;
        if (leader<0) return c;
        checked(ioctl(leader,PERF_EVENT_IOC_DISABLE,PERF_IOC_FLAG_GROUP),"perf disable");
        require(read(leader,&c,sizeof(c))==sizeof(c) && c.n==3,"bad PMU read");
        Counts d{3,c.enabled-prev.enabled,c.running-prev.running,c.refs-prev.refs,
                 c.miss-prev.miss,c.cycles-prev.cycles};
        prev=c;
        require(d.running && d.cycles && d.running<=d.enabled, "PMU not scheduled");
        return d;
    }
};

static bool large_pages=false;
extern "C" void *table_alloc(size_t n) {
    constexpr size_t huge=2u<<20;
    void *p=nullptr;
    if (posix_memalign(&p,n>=huge ? huge : 64,n)) abort();
    if (large_pages && n>=huge && madvise(p,n/huge*huge,MADV_HUGEPAGE)) abort();
    return p;
}
[[maybe_unused]] static size_t anon_huge_kib() {
    std::ifstream in("/proc/self/smaps_rollup");
    string line;
    while (getline(in,line)) {
        size_t n=0;
        if (sscanf(line.c_str(),"AnonHugePages: %zu kB",&n)==1) return n;
    }
    return 0;
}
