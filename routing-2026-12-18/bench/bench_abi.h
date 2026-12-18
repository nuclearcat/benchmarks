/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef ROUTEBENCH_ABI_H
#define ROUTEBENCH_ABI_H
#include <linux/types.h>
#include <linux/ioctl.h>

enum rb_mode { RB_IPSET, RB_FIB, RB_JIT, RB_MAP, RB_COPY,
               RB_NFT_RANGE, RB_NFT_FIXED, RB_NFT_AUTO };
#define RB_BATCH 4096
struct rb_key {
    __u32 length;
    __be32 addr;
};
struct rb_request {
    __u64 in, out, ns, steal;
    __u32 mode, target, count, nlengths;
    __u32 lengths[32];
};
#define RB_RUN _IOWR('R', 1, struct rb_request)
#endif
