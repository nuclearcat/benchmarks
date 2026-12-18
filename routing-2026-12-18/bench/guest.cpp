/* SPDX-License-Identifier: GPL-2.0-only */
#include "bpf.h"
#include "netlink.h"
#include "routes.h"
#include <fcntl.h>
#include <optional>
#ifdef RB_EXTRA_NFT
#include "nft.h"
#endif

#include "run_guest.h"

static vector<Method> prepare(const string &name, const Policy &policy, unsigned id, Fds &fds, int) {
#ifdef RB_EXTRA_NFT
    (void)name;
    return prepare_nft(policy,id,fds);
#else
    const auto &routes = policy.routes;
    vector<Method> methods;
    methods.emplace_back("copy", RB_COPY, 0);
    methods.emplace_back("jit_empty", RB_JIT, fds.keep(Program{}.empty()));
    printf("SETUP,%s,ipset,%u,%u\n", name.c_str(), policy.buckets, policy.limit);
    load_ipset(routes, id, policy.buckets, policy.limit, policy.seed);
    methods.emplace_back("ipset", RB_IPSET, id);
    printf("SETUP,%s,fib\n", name.c_str());
    load_fib(routes, id);
    methods.emplace_back("fib", RB_FIB, id);
    methods.emplace_back("jit_fib", RB_JIT, fds.keep(Program{}.fib(id)));
    add_maps(methods, fds, routes, "lpm", true);
    add_maps(methods, fds, routes, "hash", false);
    add_pages(methods, fds, routes, 16);
    add_pages(methods, fds, routes, 24);
    // The fixed scattered 100k input requires 50,841 child pointers.
    // Compact cells reserve one tag bit, leaving room for 32,768 indices.
    if (name!="scatter100k") add_pages<uint16_t>(methods,fds,routes,16);
    add_pages<uint16_t>(methods, fds, routes, 24);
    if (name=="bypass" || name=="full") {
        Routes normalized = expand(routes);
        add_maps(methods, fds, normalized, "expanded", false);
        if (name=="bypass") {
            load_ipset(routes, id+1, 16384, policy.limit, policy.seed);
            methods.emplace_back("ipset_large", RB_IPSET, id+1);
            load_ipset(normalized, id+2, 16384, policy.limit, policy.seed);
            methods.emplace_back("ipset_expanded", RB_IPSET, id+2);
        }
    }
    return methods;
#endif
}

#include "workload.h"

int main(int argc, char **argv) try {
    setvbuf(stdout, nullptr, _IOLBF, 0);
    selected.parse(argc,argv);
    require(argc>=5, "usage: guest ROUNDS COUNT SEED DATASET ...");
    unsigned rounds=std::stoul(argv[1]), count=std::stoul(argv[2]);
    u32 seed=std::stoul(argv[3]);
    require(count>=RB_BATCH && !(count%RB_BATCH) && rounds>0, "bad run parameters");
    // Require the dedicated offline kernel before doing any guest setup.
    int fd=checked(open("/dev/routebench",O_RDWR), "open /dev/routebench");
    enable_guest_loopback();
    {
        std::ofstream enable("/proc/sys/net/ipv4/conf/lo/forwarding");
        enable << "1\n";
        enable.close();
        require(bool(enable), "enable guest loopback forwarding");
    }
    printf("PARAMS,%u,%u,%u\n",rounds,count,seed);
    for (int i=4; i<argc; ++i) {
        unsigned id=100+4*(i-4);
        if (!selected.methods.empty()) {
            // The full run used this table order to seed its traces.
            const vector<string> original{"p100","p1000","bypass","full"};
            auto pos=std::find(original.begin(),original.end(),argv[i]);
            if (pos!=original.end()) id=100+4*(pos-original.begin());
        }
        bench(fd,id,argv[i],rounds,count,seed);
    }
    printf("PASS\n");
    close(fd);
    return 0;
} catch (const std::exception &e) {
    fprintf(stderr,"FAIL: %s\n", e.what());
    return 1;
}
