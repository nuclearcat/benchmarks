/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "../routes.h"
#include <unordered_set>

static Policy review_policy(const string &name) {
    if (name=="example4" || name=="sweep") {
        Policy p;
        for (const char *s : {"10.0.0.0/8","10.1.0.0/16","10.1.5.0/24","10.1.5.7/32"})
            p.routes.push_back(parse_route(s,p.routes.size()+1));
        return p;
    }
    if (name!="scatter100k" && name!="real100k") return policy(name,".");
    auto p=policy("full",".");
    std::mt19937 rng(20261214);
    std::shuffle(p.routes.begin(),p.routes.end(),rng);
    p.routes.resize(100000);
    if (name=="scatter100k") {
        std::unordered_set<u64> used;
        for (auto &x : p.routes) {
            do {
                x.net=rng() & x.mask();
            } while (!used.insert((u64(x.len)<<32)|x.net).second);
            x.value=(x.len<<8) | ((x.net*0x9e3779b1u)>>24);
        }
    }
    std::sort(p.routes.begin(),p.routes.end(),[](auto x, auto y) {
        return std::tie(x.len,x.net)<std::tie(y.len,y.net);
    });
    return p;
}
