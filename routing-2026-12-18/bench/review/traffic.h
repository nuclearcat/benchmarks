/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "../routes.h"

static u32 stable_id(const string &s) {
    u32 h=2166136261u;
    for (auto c : s) h=(h^u32(c))*16777619u;
    return h;
}

// Uniform32 intentionally includes every address, including 10/8. Fixed
// hit fractions use a prefix-uniform hit and a full-space rejection miss.
static Trace queries(const string &profile,const Routes &r,const Oracle &o,u32 n,std::mt19937 &rng) {
    Trace t;
    t.keys.reserve(n); t.labels.reserve(n);
    bool hot=profile=="hot";
    bool sweep=profile.starts_with("kib");
    u64 width=sweep ? std::stoul(profile.substr(3))*65536ull : 1ull<<32;
    require(width && width<=1ull<<32,"invalid sweep size");
    auto choose=std::uniform_int_distribution<size_t>(0,r.size()-1);
    auto other=std::uniform_int_distribution<u32>(0,width-1);
    u32 base=hot ? 1000 : n;
    for (u32 i=0;i<base;++i) {
        bool want=profile=="hit" || ((profile=="mixed" || hot) && i<base/2);
        u32 a,v;
        if (want) {
            auto x=r[choose(rng)];
            a=x.net | (rng() & ~x.mask());
            v=o.find(a);
            require(v,"missing hit");
        } else {
            do {
                a=other(rng);
                // Rotating an aligned address window to 128/1 avoids the
                // matched 10/8 except at the very largest requested spans.
                if (sweep) a+=0x80000000u;
                v=o.find(a);
            } while (profile!="uniform32" && v);
        }
        t.push(a,v);
    }
    if (profile=="mixed" || hot) {
        for (u32 i=base;i>1;--i) {
            auto j=std::uniform_int_distribution<u32>(0,i-1)(rng);
            std::swap(t.keys[i-1],t.keys[j]);
            std::swap(t.labels[i-1],t.labels[j]);
        }
    }
    for (u32 i=base;i<n;++i)
        t.push(ntohl(t.keys[i%base]),t.labels[i%base]);
    require(t.keys.size()==n,"short trace");
    return t;
}
