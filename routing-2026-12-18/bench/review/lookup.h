/* SPDX-License-Identifier: Apache-2.0 */
#pragma once
#include <stdint.h>
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct {
    uint32_t net, bits, label;
} rib_entry;
typedef struct {
    size_t root, extension, count;
} allocated;
typedef void (*lookup_fn)(const uint32_t *,uint32_t *,size_t);
void *table_alloc(size_t);
allocated vpp_load(const rib_entry *,size_t,size_t);
allocated dpdk_load(const rib_entry *,size_t,size_t);
void vpp_free(void);
void dpdk_free(void);
void vpp_scalar(const uint32_t *,uint32_t *,size_t);
void vpp_four(const uint32_t *,uint32_t *,size_t);
void vpp_chain(const uint32_t *,uint32_t *,size_t);
void dpdk_scalar(const uint32_t *,uint32_t *,size_t);
void dpdk_four(const uint32_t *,uint32_t *,size_t);
void dpdk_chain(const uint32_t *,uint32_t *,size_t);
static inline uint32_t token(uint32_t val) { return val | (val << 16); }
#ifdef __cplusplus
}
#endif
