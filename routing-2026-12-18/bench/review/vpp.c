/* SPDX-License-Identifier: Apache-2.0 */
// The real FD.io VPP v25.10 inline data path, with an offline, read-only
// table loader. No vlib worker state or control-plane FIB is required.
#include <stdlib.h>
#include <string.h>
#include "lookup.h"
#include <vnet/ip/ip.h>
#include <vnet/fib/ip4_fib.h>
#ifndef VPP_IP_FIB_MTRIE_16
#error "The 16-8-8 VPP build is required"
#endif
ip4_fib_16_t *ip4_fib_16s;
ip4_mtrie_8_ply_t *ip4_ply_pool;
_Static_assert(sizeof(ip4_mtrie_16_t)==327680,"unexpected mtrie root");
_Static_assert(sizeof(ip4_mtrie_8_ply_t)==1344,"unexpected mtrie ply");

allocated vpp_load(const rib_entry *routes,size_t n,size_t nplies) {
    ip4_fib_16s=table_alloc(sizeof(*ip4_fib_16s));
    ip4_ply_pool=table_alloc((nplies+1)*sizeof(*ip4_ply_pool));
    memset(ip4_fib_16s,0,sizeof(*ip4_fib_16s));
    ip4_mtrie_16_ply_t *root=&ip4_fib_16s->mtrie.root_ply;
    for (size_t j=0;j<65536;j++) root->leaves[j]=IP4_MTRIE_LEAF_EMPTY;
    size_t used=0;
    // Routes are sorted by increasing prefix length. Shorter labels
    // propagate into each newly allocated ply before its first override.
    for (size_t i=0;i<n;i++) {
        rib_entry r=routes[i];
        unsigned depth=16;
        u32 *leaves=root->leaves;
        u8 *bits=root->dst_address_bits_of_leaves;
        unsigned idx=__builtin_bswap16(r.net>>16);
        while (depth<r.bits) {
            if (ip4_mtrie_leaf_is_terminal(leaves[idx])) {
                if (++used>nplies) abort();
                ip4_mtrie_8_ply_t *child=ip4_ply_pool+used;
                for (size_t j=0;j<256;j++) child->leaves[j]=leaves[idx];
                memset(child->dst_address_bits_of_leaves,bits[idx],256);
                child->dst_address_bits_base=depth;
                child->n_non_empty_leafs=0;
                leaves[idx]=used<<1;
                bits[idx]=depth;
            }
            ip4_mtrie_8_ply_t *child=ip4_ply_pool+(leaves[idx]>>1);
            leaves=child->leaves;
            bits=child->dst_address_bits_of_leaves;
            depth+=8;
            idx=(r.net>>(32-depth))&255;
        }
        unsigned span=1u<<(depth-r.bits);
        for (unsigned j=0;j<span;j++) {
            unsigned k=depth==16 ? __builtin_bswap16((r.net>>16)+j) : idx+j;
            leaves[k]=(r.label<<1)|1;
            bits[k]=r.bits;
        }
    }
    if (used!=nplies) abort();
    return (allocated){sizeof(ip4_mtrie_16_t),sizeof(*ip4_ply_pool),used};
}

void vpp_free(void) {
    free(ip4_fib_16s); free(ip4_ply_pool);
    ip4_fib_16s=NULL; ip4_ply_pool=NULL;
}

void vpp_scalar(const uint32_t *restrict in,uint32_t *restrict out,size_t n) {
    for (size_t i=0;i<n;i++) {
        ip4_address_t a={.as_u32=in[i]};
        out[i]=ip4_fib_forwarding_lookup(0,&a);
    }
}
void vpp_four(const uint32_t *restrict in,uint32_t *restrict out,size_t n) {
    for (size_t i=0;i<n;i+=4) {
        ip4_address_t a[4];
        memcpy(a,in+i,sizeof(a));
        ip4_fib_forwarding_lookup_x4(0,0,0,0,a,a+1,a+2,a+3,
                                     out+i,out+i+1,out+i+2,out+i+3);
    }
}
void vpp_chain(const uint32_t *restrict in,uint32_t *restrict out,size_t n) {
    uint32_t prev=0;
    for (size_t i=0;i<n;i++) {
        ip4_address_t a={.as_u32=in[i]^token(prev)};
        out[i]=prev=ip4_fib_forwarding_lookup(0,&a);
    }
}
