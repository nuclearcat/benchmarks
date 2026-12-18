// SPDX-License-Identifier: GPL-2.0-only
#pragma once
// Task-scoped user events. The two groups never run concurrently.
#include "review/lookup.h"
#include "review/perf.h"
#include "review/traffic.h"
#include <net/if.h>
#include <sched.h>
#include "short.h"

struct Raw { u64 count,enabled,running,a,b; };

struct Group {
    Fds fds;
    int leader=-1;
    Raw previous{};
    Group(unsigned pmu, unsigned first, unsigned other) {
        for (u64 code : {first,other}) {
            perf_event_attr a{};
            a.type=pmu; a.config=code; a.size=sizeof(a);
            a.disabled=(leader<0);
            a.exclude_hv=a.exclude_kernel=a.exclude_guest=1;
            a.read_format=PERF_FORMAT_GROUP|PERF_FORMAT_TOTAL_TIME_ENABLED|PERF_FORMAT_TOTAL_TIME_RUNNING;
            int f=fds.keep(checked(syscall(SYS_perf_event_open,&a,0,-1,leader,PERF_FLAG_FD_CLOEXEC),"counter"));
            if (leader<0) leader=f;
        }
    }
    void start() const {
        checked(ioctl(leader,PERF_EVENT_IOC_ENABLE,PERF_IOC_FLAG_GROUP),"enable");
    }
    Raw stop() {
        checked(ioctl(leader,PERF_EVENT_IOC_DISABLE,PERF_IOC_FLAG_GROUP),"disable");
        Raw a{};
        require(read(leader,&a,sizeof(a))==sizeof(a) && a.count==2,"counter group unavailable");
        const Raw &b=previous;
        Raw d{2,a.enabled-b.enabled,a.running-b.running,a.a-b.a,a.b-b.b};
        previous=a;
        if (!d.enabled || d.running!=d.enabled || !d.a) {
            fprintf(stderr,"bad group: %lu %lu %lu %lu\n",d.a,d.b,d.enabled,d.running);
            throw std::runtime_error("counters did not run for entire sample");
        }
        return d;
    }
};
