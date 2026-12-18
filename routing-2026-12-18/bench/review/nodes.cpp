/* SPDX-License-Identifier: GPL-2.0-only */
// Count the branching prefixes needed for a path-compressed binary LPM trie.
// No slab, allocator, control structures, or RCU reserve in the byte estimate.
#include "inputs.h"
#include <bit>

static u64 key(u32 a,u32 bits) {
    return (u64(bits)<<32) | (bits ? a & (UINT32_MAX<<(32-bits)) : 0u);
}

int main(int argc, char **argv) {
    const bool public_only = argc==2 && string(argv[1])=="--public";
    require(argc==1 || public_only,"usage: nodes [--public]");
    puts("dataset,routes,leaves,unary,binary,intermediate,total_nodes,reported_node_bytes,logical_node_bytes");
    for (auto name : {"example4","p100","p1000","bypass","scatter100k","real100k","full"}) {
        if (public_only && string(name)=="bypass") continue;
        auto r=review_policy(name).routes;
        std::sort(r.begin(),r.end(),[](Route x,Route y) {
            return std::tie(x.net,x.len)<std::tie(y.net,y.len);
        });
        // The two child subtrees of an internal node are consecutive in
        // this order. Their last and first keys yield its common prefix.
        std::unordered_set<u64> all,branch;
        for (size_t i=0;i<r.size();++i) {
            auto x=r[i];
            require(all.insert(key(x.net,x.len)).second,"duplicate input");
            if (!i) continue;
            auto prev=r[i-1];
            u32 common=std::countl_zero(x.net^prev.net);
            if (common<prev.len && common<x.len)
                branch.insert(key(prev.net,common));
        }
        size_t intermediate=0;
        for (auto k : branch) if (!all.count(k)) ++intermediate;

        // Independent check. Every leaf or unary node is explicit. In any
        // binary tree, the number of two-child nodes is leaves minus one.
        vector<size_t> ancestors;
        vector<uint8_t> sides(r.size());
        for (size_t i=0;i<r.size();++i) {
            while (!ancestors.empty() && r[ancestors.back()].end()<=r[i].net) ancestors.pop_back();
            if (!ancestors.empty()) {
                auto parent=ancestors.back();
                require(r[parent].len<r[i].len && r[parent].end()>=r[i].end(),"prefix nesting");
                sides[parent]|=1u<<((r[i].net>>(31-r[parent].len))&1);
            }
            ancestors.push_back(i);
        }
        size_t leaves=std::count(sides.begin(),sides.end(),0);
        size_t binary=std::count(sides.begin(),sides.end(),3);
        require(leaves==1+binary+intermediate && branch.size()==leaves-1,"LPM node count mismatch");
        size_t total=intermediate+r.size();
        printf("%s,%zu,%zu,%zu,%zu,%zu,%zu,%zu,%zu\n",name,r.size(),leaves,
               r.size()-leaves-binary,binary,intermediate,total,r.size()*32,total*32);
    }
}
