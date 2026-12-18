/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "bpf.h"
#include "routes.h"

struct Vector {
    u32 in[native_batch], output[native_batch];
};

static Timing run(int fd, const Method &m, const Trace &t) {
    Timing stats;
    Vector vector{};
    const auto &expected = m.control() ? t.keys : t.labels;
    const u32 key = 0;
    // Local SCHED_CLS test input, always consumed by the kernel test runner.
    unsigned char frame[64]{};
    frame[12]=8;
    frame[14]=0x45;
    frame[17]=50;
    for (size_t i=0; i<t.keys.size(); i+=native_batch) {
        auto n=std::min<size_t>(native_batch,t.keys.size()-i);
        memcpy(vector.in, &t.keys[i], n*4);
        if (chain_queries)
            for (size_t j=1; j<n; ++j) vector.in[j]^=expected[i+j-1];
        memset(vector.output, 0xff, sizeof(vector.output));
        update_map(fd, &key, &vector);
        union bpf_attr a{};
        a.test.prog_fd = m.req.target;
        a.test.data_in = uintptr_t(frame);
        a.test.data_size_in = sizeof(frame);
        a.test.repeat = 1;
        checked(syscall(SYS_bpf, BPF_PROG_TEST_RUN, &a, sizeof(a)), "BPF_PROG_TEST_RUN");
        if (a.test.retval!=native_batch)
            throw std::runtime_error("test vector lookup failed");
        stats.elapsed+=a.test.duration;
        stats.worst=std::max<u64>(stats.worst,a.test.duration);
        ++stats.batches;
        union bpf_attr read{};
        read.map_fd=fd;
        read.key=uintptr_t(&key);
        read.value=uintptr_t(&vector);
        checked(syscall(SYS_bpf, BPF_MAP_LOOKUP_ELEM,&read,sizeof(read)), "read outputs");
        if (memcmp(vector.output,&expected[i],n*4))
            throw std::runtime_error("native verification mismatch for "+m.name);
    }
    return stats;
}
