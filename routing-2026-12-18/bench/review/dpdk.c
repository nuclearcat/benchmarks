/* SPDX-License-Identifier: Apache-2.0 */
// The real DPDK 23.11 IPv4 LPM data path. Populate each lookup table
// directly offline, independent of the rule database, EAL and device setup.
#include <stdlib.h>
#include <string.h>
#include "lookup.h"
#include <rte_lpm.h>
static struct rte_lpm *lpm;
_Static_assert(sizeof(struct rte_lpm_tbl_entry)==4,"unexpected DPDK entry");

allocated dpdk_load(const rib_entry *routes,size_t n,size_t nplies) {
    lpm=table_alloc(sizeof(*lpm));
    memset(lpm,0,sizeof(*lpm));
    if (nplies) lpm->tbl8=table_alloc(1024*nplies);
    size_t used=0;
    for (size_t i=0;i<n;i++) {
        rib_entry r=routes[i];
        unsigned depth=24;
        struct rte_lpm_tbl_entry *dst=&lpm->tbl24[r.net>>8];
        if (r.bits>24) {
            if (!dst->valid_group) {
                if (used>=nplies) abort();
                struct rte_lpm_tbl_entry *child=lpm->tbl8+256*used;
                for (size_t j=0;j<256;j++) child[j]=*dst;
                child->valid_group=1;
                *dst=(struct rte_lpm_tbl_entry){.next_hop=used++, .valid=1, .valid_group=1};
            }
            dst=lpm->tbl8+256*dst->next_hop+(r.net&255);
            depth=32;
        }
        for (unsigned j=0;j<(1u<<(depth-r.bits));j++) {
            dst[j].next_hop=r.label;
            dst[j].valid=1;
            dst[j].depth=r.bits;
        }
    }
    if (used!=nplies) abort();
    return (allocated){sizeof(lpm->tbl24),256*sizeof(*lpm->tbl8),used};
}
void dpdk_free(void) {free(lpm->tbl8); free(lpm); lpm=NULL;}
void dpdk_scalar(const uint32_t *restrict in,uint32_t *restrict out,size_t n) {
    for (size_t i=0;i<n;i++) {
        uint32_t hop;
        out[i]=rte_lpm_lookup(lpm,in[i],&hop)==0 ? hop : 0;
    }
}
void dpdk_four(const uint32_t *restrict in,uint32_t *restrict out,size_t n) {
    for (size_t i=0;i<n;i+=4) {
        xmm_t v=_mm_loadu_si128((const xmm_t*)(in+i));
        rte_lpm_lookupx4(lpm,v,out+i,0);
    }
}
void dpdk_chain(const uint32_t *restrict in,uint32_t *restrict out,size_t n) {
    uint32_t prev=0;
    for (size_t i=0;i<n;i++) {
        uint32_t hop;
        uint32_t key=in[i]^token(prev);
        out[i]=prev=rte_lpm_lookup(lpm,key,&hop)==0 ? hop : 0;
    }
}
