// SPDX-License-Identifier: GPL-2.0-only
#pragma once
#include "review/inputs.h"
#include <bit>
#include <ifaddrs.h>
#include <net/if_arp.h>
#include <netpacket/packet.h>
#include <sys/resource.h>

// Called only after successful unshare and verification of a new namespace.
// Linux with CONFIG_IPV6_SIT=y can also install a disabled sit0 fallback.
static void check_private_links() {
    ifaddrs *head = nullptr;
    checked(getifaddrs(&head), "inspect new network namespace");
    bool loopback = false, fallback = false;
    for (auto *it=head; it; it=it->ifa_next) {
        require(it->ifa_addr && it->ifa_addr->sa_family == AF_PACKET,
                "unexpected address in new namespace");
        auto *link = reinterpret_cast<sockaddr_ll *>(it->ifa_addr);
        require(!(it->ifa_flags & IFF_UP), "interface already up in new namespace");
        if (string(it->ifa_name) == "lo" && link->sll_hatype == ARPHRD_LOOPBACK &&
            (it->ifa_flags & IFF_LOOPBACK) && link->sll_ifindex == 1 && !loopback)
            loopback = true;
        else if (string(it->ifa_name) == "sit0" && link->sll_hatype == ARPHRD_SIT &&
                 link->sll_ifindex > 1 && !fallback)
            fallback = true;
        else
            throw std::runtime_error("unexpected link in new namespace");
    }
    freeifaddrs(head);
    require(loopback, "missing private loopback");
    puts(fallback ? "ISOLATION,new_netns_lo_sit0_down" : "ISOLATION,new_netns_lo_only");
}

static Policy short_table(const string &name) {
    static_assert(std::endian::native == std::endian::little && sizeof(Route) == 12);
    if (name=="p100" || name=="p1000") return review_policy(name);
    require(name=="full" || name=="scatter100k" || name=="real100k", "unsupported table");
    Policy p;
    p.routes.resize(name=="full" ? 1109764 : 100000);
    std::ifstream f(name+".routes",std::ios::binary);
    f.read(reinterpret_cast<char *>(p.routes.data()), p.routes.size()*sizeof(Route));
    require(f && f.peek()==EOF, "wrong input size");
    Route prev{};
    for (auto x : p.routes) {
        require(x.len>0 && x.len<=32 && x.net==(x.net & x.mask()) && x.value>0 &&
                x.value<0x1000000 && std::tie(prev.len,prev.net)<std::tie(x.len,x.net),
                "invalid/unsorted input");
        prev=x;
    }
    return p;
}

static void record_progress(const string &name, unsigned round) {
    std::ifstream freq("/sys/devices/system/cpu/cpu"+to_string(sched_getcpu())+
                       "/cpufreq/scaling_cur_freq");
    u64 khz=0;
    freq >> khz;
    struct rusage u{};
    checked(getrusage(RUSAGE_SELF,&u),"getrusage");
    printf("SAMPLE,%s,%u,%lu,%lu,%ld,%ld,%ld\n",name.c_str(),round,now_ns(),khz,
           u.ru_maxrss,u.ru_nvcsw,u.ru_nivcsw);
}
