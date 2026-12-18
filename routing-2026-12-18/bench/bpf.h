/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "common.h"
#include <linux/bpf.h>
#include <sys/syscall.h>
#include <bit>
#include <cstddef>
#include <fstream>
#include <net/if.h>

inline u64 map_bytes(int fd) {
    std::ifstream info("/proc/self/fdinfo/" + to_string(fd));
    string line;
    while (std::getline(info,line))
        if (line.starts_with("memlock:")) return std::stoull(line.substr(8));
    throw std::runtime_error("fdinfo has no map accounting");
}

inline int create_map(bpf_map_type type, u32 key, u32 value, u32 size) {
    union bpf_attr a{};
    a.map_type = type;
    a.key_size = key;
    a.value_size = value;
    a.max_entries = size;
    if (type == BPF_MAP_TYPE_LPM_TRIE) a.map_flags = BPF_F_NO_PREALLOC;
    return checked(syscall(SYS_bpf, BPF_MAP_CREATE, &a, sizeof(a)), "map create");
}
inline void update_map(int fd, const void *key, const void *value) {
    union bpf_attr a{};
    a.map_fd = fd;
    a.key = uintptr_t(key);
    a.value = uintptr_t(value);
    checked(syscall(SYS_bpf, BPF_MAP_UPDATE_ELEM, &a, sizeof(a)), "map populate");
}

// Emit a small SCHED_CLS program for each specific set of lengths, avoiding a
// generic loop in the JIT. r6 holds the IPv4 address across map helper calls.
// Programs are never attached. Input is skb->mark, output is the matched label.
constexpr int native_batch = 64;
// Only used in the optional native driver. Each next input is encoded using
// the previous expected output. Decode with that lookup's actual result.
inline bool chain_queries = false;

class Program {
    vector<bpf_insn> v;
    int vector_fd;
    void emit(uint8_t op, int dst=0, int src=0, int off=0, int32_t imm=0) {
        bpf_insn x{};
        x.code = op; x.dst_reg = dst; x.src_reg = src; x.off = off; x.imm = imm;
        v.push_back(x);
    }
    void alu(int dst, int op, u32 constant) {
        emit(BPF_ALU | op | BPF_K, dst, 0, 0, int32_t(constant));
    }
    void mov(int dst, int src) { emit(BPF_ALU64 | BPF_MOV | BPF_X, dst, src); }
    void exit_prog() { emit(BPF_JMP | BPF_EXIT); }
#ifdef RB_TEST_RUN_FIB
    void read_ip(int dst, bool fib_context=false) {
#else
    void read_ip(int dst) {
        constexpr bool fib_context=false;
#endif
        if (vector_fd >= 0) {
            // Native check only. Run one BPF subprogram per address within
            // a single timed BPF_PROG_TEST_RUN. The vector is FD-private.
            // The FIB helper also needs the original skb context. Keep it
            // in a callee-saved register and pass it as the second argument.
            if (fib_context) mov(8,1);
            emit(BPF_ST | BPF_W | BPF_MEM, 10, 0, -4, 0);
            map_get(vector_fd, -4);
            emit(BPF_JMP | BPF_JNE | BPF_K, 0, 0, 1, 0);
            exit_prog();
            mov(6, 0);
            if (chain_queries) alu(7,BPF_MOV,0);
            const size_t func = v.size() + ((chain_queries ? 5 : 3)+int(fib_context))*native_batch + 2;
            for (int i=0; i<native_batch; ++i) {
                emit(BPF_LDX | BPF_MEM | BPF_W, 1, 6, 4*i);
                if (chain_queries) emit(BPF_ALU | BPF_XOR | BPF_X, 1, 7);
                if (fib_context) mov(2,8);
                emit(BPF_JMP | BPF_CALL, 0, BPF_PSEUDO_CALL, 0, func-v.size()-1);
                emit(BPF_STX | BPF_MEM | BPF_W, 6, 0, 4*(native_batch+i));
                if (chain_queries) mov(7,0);
            }
            alu(0, BPF_MOV, native_batch);
            exit_prog();
            require(v.size()==func, "subprogram offset mismatch");
            mov(dst, 1);
            if (fib_context) mov(1,2);
            return;
        }
        emit(BPF_LDX | BPF_MEM | BPF_W, dst, 1, offsetof(__sk_buff, mark));
    }
    void map_get(int fd, int key_off) {
        emit(BPF_LD | BPF_DW | BPF_IMM, 1, BPF_PSEUDO_MAP_FD, 0, fd);
        emit(0);
        mov(2, 10);
        emit(BPF_ALU64 | BPF_K | BPF_ADD, 2, 0, 0, key_off);
        emit(BPF_JMP | BPF_CALL, 0, 0, 0, BPF_FUNC_map_lookup_elem);
    }
    int load() {
        static char log[1024*1024];
        union bpf_attr a{};
        a.prog_type = BPF_PROG_TYPE_SCHED_CLS;
        a.insns = uintptr_t(v.data());
        a.insn_cnt = v.size();
        a.license = uintptr_t("GPL");
        int fd = syscall(SYS_bpf, BPF_PROG_LOAD, &a, sizeof(a));
        if (fd < 0) {
            int e = errno;
            a.log_buf = uintptr_t(log);
            a.log_size = sizeof(log);
            a.log_level = 1;
            int diagnostic = syscall(SYS_bpf, BPF_PROG_LOAD, &a, sizeof(a));
            if (diagnostic>=0) close(diagnostic);
            size_t len=strnlen(log,sizeof(log));
            fprintf(stderr, "%.8000s\n", log + (len > 8000 ? len-8000 : 0));
            errno = e;
            checked(fd, "prog load");
        }
        return fd;
    }
public:
    explicit Program(int io=-1): vector_fd(io) {}
    int empty() {
        read_ip(0);
        exit_prog();
        return load();
    }
    int fib(u32 table) {
        static_assert(sizeof(bpf_fib_lookup)%8 == 0);
        constexpr int off = -int(sizeof(bpf_fib_lookup));
#ifdef RB_TEST_RUN_FIB
        read_ip(6,true);
#else
        read_ip(6);
#endif
        for (int p=off; p<0; p+=8)
            emit(BPF_ST | BPF_MEM | BPF_DW, 10, 0, p, 0);
        emit(BPF_ST | BPF_MEM | BPF_B, 10, 0, off+int(offsetof(bpf_fib_lookup,family)), AF_INET);
        emit(BPF_ST | BPF_MEM | BPF_W, 10, 0, off+int(offsetof(bpf_fib_lookup,ifindex)),
             if_nametoindex("lo"));
        emit(BPF_ST | BPF_MEM | BPF_W, 10, 0, off+int(offsetof(bpf_fib_lookup,tbid)), table);
        emit(BPF_STX | BPF_MEM | BPF_W, 10, 6, off+int(offsetof(bpf_fib_lookup,ipv4_dst)));
        mov(2, 10);
        emit(BPF_ALU64 | BPF_K | BPF_ADD, 2, 0, 0, off);
        alu(3, BPF_MOV, sizeof(bpf_fib_lookup));
        alu(4, BPF_MOV, BPF_FIB_LOOKUP_DIRECT | BPF_FIB_LOOKUP_TBID | BPF_FIB_LOOKUP_SKIP_NEIGH);
        emit(BPF_JMP | BPF_CALL, 0, 0, 0, BPF_FUNC_fib_lookup);
        emit(BPF_JMP | BPF_JNE | BPF_K, 0, 0, 2, BPF_FIB_LKUP_RET_SUCCESS);
        emit(BPF_LDX | BPF_MEM | BPF_W, 0, 10, off+int(offsetof(bpf_fib_lookup,rt_metric)));
        exit_prog();
        alu(0, BPF_MOV, 0);
        exit_prog();
        return load();
    }
    int lookup(int fd, const vector<u32> &lens, bool trie, const vector<int> &split={}) {
        require(split.empty() || (!trie && split.size()==lens.size()),"invalid split maps");
        read_ip(6);
        bool wide = trie || (lens.size()!=1 && split.empty());
        size_t i=0;
        for (auto n : lens) {
            if (wide) emit(BPF_ST | BPF_W | BPF_MEM, 10, 0, -8, n);
            // Lengths are descending. Each step masks off more bits.
            if (n != 32) alu(6, BPF_AND, htonl(~u32(0) << (32-n)));
            emit(BPF_STX | BPF_W | BPF_MEM, 10, 6, -4);
            map_get(split.empty() ? fd : split[i++], wide ? -8 : -4);
            emit(BPF_JMP | BPF_JEQ | BPF_K, 0, 0, 2, 0);
            emit(BPF_LDX | BPF_MEM | BPF_W, 0, 0);
            exit_prog();
        }
        alu(0, BPF_MOV, 0);
        exit_prog();
        return load();
    }
    // Each ARRAY value is one page of 256 labels. Top bit set indicates
    // a redirect, indexed relative to the first page after the root.
    int pages(int fd, unsigned first, unsigned last, bool compact) {
        u32 flag = compact ? 0x8000 : 0x80000000;
        read_ip(6);
        emit(BPF_ALU | BPF_END | BPF_FROM_BE, 6, 0, 0, 32);
        mov(7, 6);
        alu(7, BPF_RSH, 40-first);
        for (unsigned n=first; n<=last; n+=8) {
            emit(BPF_STX | BPF_W | BPF_MEM, 10, 7, -4);
            map_get(fd, -4);
            emit(BPF_JMP | BPF_JNE | BPF_K, 0, 0, 1, 0);
            exit_prog();
            mov(7, 6);
            if (n != 32) alu(7, BPF_RSH, 32-n);
            alu(7, BPF_AND, 255);
            alu(7, BPF_LSH, compact ? 1 : 2);
            emit(BPF_ALU64 | BPF_ADD | BPF_X, 0, 7);
            emit(BPF_LDX | BPF_MEM | (compact ? BPF_H : BPF_W), 0, 0);
            if (n < last) {
                emit(BPF_JMP32 | BPF_JSET | BPF_K, 0, 0, 1, int32_t(flag));
                exit_prog();
                mov(7, 0);
                alu(7, BPF_AND, flag-1);
                alu(7, BPF_ADD, 1u << (first-8));
            }
        }
        exit_prog();
        return load();
    }
};

inline void add_maps(vector<Method>& methods, Fds &fds, const Routes &routes,
                     const string &name, bool trie, int io=-1) {
    vector<u32> lens;
    if (trie) {
        lens.push_back(32);
    } else {
        bool present[33]{};
        for (const auto &x : routes) present[x.len] = true;
        for (int n=32; n>0; --n) if (present[n]) lens.push_back(n);
    }
    bool wide = trie || lens.size() > 1;
    const u32 capacity = trie ? u32(routes.size()) : std::bit_ceil(u32((routes.size()*3+1)/2));
    int fd = fds.keep(create_map(trie ? BPF_MAP_TYPE_LPM_TRIE : BPF_MAP_TYPE_HASH,
                                 wide ? 8 : 4, 4, capacity));
    for (const auto &x : routes) {
        rb_key k{x.len, htonl(x.net)};
        update_map(fd, wide ? (void*)&k : (void*)&k.addr, &x.value);
    }
    if (io<0) methods.emplace_back("raw_"+name, RB_MAP, fd, lens);
    int prog = fds.keep(Program{io}.lookup(fd, lens, trie));
    methods.emplace_back("jit_"+name, RB_JIT, prog);
    printf("MAP,%s,%zu,%u,%zu,%u,%lu\n", name.c_str(), routes.size(), capacity,
           lens.size(), wide ? 8 : 4, map_bytes(fd));
}

template<typename Cell=u32>
inline void add_pages(vector<Method> &methods, Fds &fds, const Routes &routes, unsigned first,
                      int io=-1) {
    using Page = std::array<Cell, 256>;
    constexpr u32 indirect = 1u << (sizeof(Cell)*8-1);
    const u32 roots = 1u << (first-8);
    vector<Page> pages(roots);
    unsigned last = first;
    // Parent prefixes must be installed before children. Newly split pages
    // inherit their parent's label, including nonzero fallback values.
    for (const auto &r : routes) {
        if (r.value >= indirect) throw std::runtime_error("label too large");
        unsigned depth = first;
        u32 page = r.net >> (40-first);
        while (r.len > depth) {
            unsigned octet = (r.net >> (32-depth)) & 255;
            u32 next = pages[page][octet];
            if (!(next & indirect)) {
                u32 index = pages.size()-roots;
                if (index >= indirect) throw std::runtime_error("too many pages");
                pages[page][octet] = indirect | index;
                pages.emplace_back().fill(next);
                next = index;
            }
            page = roots + (next & ~indirect);
            depth += 8;
        }
        last = std::max(depth, last);
        u32 start = ((page<<8) | ((r.net >> (32-depth)) & 255));
        u32 count = 1u << (depth-r.len);
        for (u32 i=start; i<start+count; ++i) pages[i>>8][i&255] = r.value;
    }
    int fd = fds.keep(create_map(BPF_MAP_TYPE_ARRAY, 4, sizeof(Page), pages.size()));
    for (u32 i=0; i<pages.size(); ++i) update_map(fd, &i, &pages[i]);
    int prog = fds.keep(Program{io}.pages(fd, first, last, sizeof(Cell)==2));
    string name = "dir" + to_string(first) + (sizeof(Cell)==2 ? "_u16" : "");
    methods.emplace_back("jit_"+name, RB_JIT, prog);
    printf("PAGES,%s,%u,%u,%zu,%zu,%lu\n", name.c_str(), first, last, pages.size(),
           pages.size()*sizeof(Page), map_bytes(fd));
}
