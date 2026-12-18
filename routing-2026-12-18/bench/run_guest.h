/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "routes.h"

static Timing run(int fd, const Method &m, const Trace &t) {
    rb_request r = m.req;
    u32 answers[RB_BATCH];
    Timing total;
    r.out = uintptr_t(answers);
    const auto &expected = m.control() ? t.keys : t.labels;
    for (size_t i=0; i<t.keys.size(); i+=RB_BATCH) {
        r.in = uintptr_t(t.keys.data()+i);
        r.count = std::min<size_t>(RB_BATCH, t.keys.size()-i);
        if (ioctl(fd, RB_RUN, &r)<0) checked(-1, m.name.c_str());
        total.elapsed += r.ns;
        total.steal += std::min(r.ns, r.steal);
        total.interrupted += r.steal != 0;
        ++total.batches;
        total.worst = std::max<u64>(total.worst, r.ns - std::min(r.ns,r.steal));
        if (memcmp(answers, expected.data()+i, r.count*sizeof(u32))) {
            for (u32 j=0; j<r.count; ++j) {
                if (answers[j]!=expected[i+j]) {
                    fprintf(stderr, "ERROR %s at query %zu, expected %u got %u\n",
                            m.name.c_str(), i+j, expected[i+j], answers[j]);
                    throw std::runtime_error("answer mismatch");
                }
            }
        }
    }
    return total;
}
