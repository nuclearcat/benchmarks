/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "bench_abi.h"
#include <arpa/inet.h>
#include <unistd.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <algorithm>
#include <array>
#include <cerrno>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <stdexcept>
#include <string>
#include <vector>

using u32 = uint32_t;
using u64 = uint64_t;
using std::string;
using std::vector;
using std::to_string;

inline void require(bool ok, const string &reason) {
    if (!ok) throw std::runtime_error(reason);
}
inline int checked(int v, const char *what) {
    if (v < 0) {
        const int e = errno;
        throw std::runtime_error(string(what) + ": " + strerror(e) + " (" + to_string(e) + ")");
    }
    return v;
}
struct Fds {
    vector<int> list;
    int keep(int fd) { list.push_back(fd); return fd; }
    ~Fds() { for (int fd : list) close(fd); }
};
struct Route {
    u32 net, len, value; // host order, value 0 reserved for a miss
    u32 mask() const { return ~u32(0) << (32-len); }
    u64 end() const { return u64(net) + (1ULL << (32-len)); }
};
using Routes = vector<Route>;
struct Method {
    string name;
    rb_request req{};
    Method(string n, rb_mode m, u32 target, const vector<u32> &lengths = {}) : name(n) {
        req.mode = m;
        req.target = target;
        req.nlengths = lengths.size();
        require(lengths.size() <= 32, "bad number of lengths");
        std::copy(lengths.begin(), lengths.end(), req.lengths);
    }
    bool control() const { return name == "jit_empty" || name == "copy"; }
};

struct Timing {
    u64 elapsed=0, steal=0, worst=0, interrupted=0, batches=0;
};
