/* SPDX-License-Identifier: GPL-2.0-only */
// Same native kernel and machine. Both sides receive 64 hot inputs, one
// timed invocation per group and exactly the same sequence of IPv4 keys.
#define RB_TEST_RUN_FIB 1
#include "../run_native.h"
#include "../selection.h"
#include "../netlink.h"
#include "lookup.h"
#include "inputs.h"
#include "traffic.h"
#include "perf.h"
#include <sys/stat.h>
#include <sched.h>
#include <numeric>
#include <fcntl.h>

static void offline_fib() {
#ifdef RB_GUEST_SMOKE
    // Compile-time smoke test only in a disposable guest with the built-in driver.
    close(checked(open("/dev/routebench",O_RDWR),"guest driver"));
    puts("ISOLATION,guest");
#else
    // No route or sysctl operations until a new, private network namespace
    // has been created and checked. There are no host interfaces or mounts.
    struct stat before{},after{};
    checked(stat("/proc/self/ns/net",&before),"old network namespace");
    checked(unshare(CLONE_NEWNET),"create private network namespace");
    checked(stat("/proc/self/ns/net",&after),"new network namespace");
    require(before.st_ino!=after.st_ino,"network namespace unchanged");
    auto *names=if_nameindex();
    require(names && names[0].if_name && string(names[0].if_name)=="lo" &&
            names[1].if_index==0,"expected only a private loopback");
    if_freenameindex(names);
    puts("ISOLATION,new_netns_lo_only");
#endif
    enable_guest_loopback();
    std::ofstream enable("/proc/sys/net/ipv4/conf/lo/forwarding");
    enable<<"1\n";
    enable.close();
    require(bool(enable),"enable private loopback forwarding");
}

static void copy64(const u32 *src,u32 *out,size_t n) {
    memcpy(out,src,n*sizeof(u32));
}

struct User {
    const char *name;
    lookup_fn fn;
    bool chain,be;
    Timing time(const Trace &t) const {
        Timing s;
        alignas(64) u32 inputs[native_batch]{},out[native_batch]{};
        for (size_t i=0;i<t.keys.size();i+=native_batch) {
            auto n=std::min<size_t>(native_batch,t.keys.size()-i);
            for (size_t j=0;j<n;++j) {
                u32 val=be ? t.keys[i+j] : ntohl(t.keys[i+j]);
                inputs[j]=chain && j ? val^token(t.labels[i+j-1]) : val;
            }
            std::fill_n(out,native_batch,UINT32_MAX);
            auto start=now_ns();
            fn(inputs,out,native_batch);
            auto ns=now_ns()-start;
            s.elapsed+=ns;
            ++s.batches;
            s.worst=std::max(s.worst,ns);
            const u32 *expected=fn==copy64 ? inputs : t.labels.data()+i;
            if (memcmp(expected,out,n*sizeof(u32)))
                throw std::runtime_error(string(name)+" mismatched native result");
        }
        return s;
    }
};

static void load_userspace(const Routes &r) {
    std::unordered_set<u32> base,deep;
    vector<rib_entry> entries;
    for (auto x : r) {
        if (x.len>16) base.insert(x.net>>16);
        if (x.len>24) deep.insert(x.net>>8);
        entries.push_back({x.net,x.len,x.value});
    }
    vpp_load(entries.data(),entries.size(),base.size()+deep.size());
    dpdk_load(entries.data(),entries.size(),deep.size());
}

static void test(int io,const string &name,unsigned table,u32 seed,u32 rounds,u32 n) {
    auto p=review_policy(name);
    auto &r=p.routes;
    Oracle o(r);
    printf("DATA,%s,%zu,%lu\n",name.c_str(),r.size(),o.coverage());
    if (selected.pair("jit_fib")) load_fib(r,table);
    if (selected.pair("vpp") || selected.pair("dpdk")) load_userspace(r);
    Fds fds;
    vector<Method> bpf;
    vector<User> user{
        {"vpp",vpp_scalar,false,true}, {"dpdk",dpdk_scalar,false,false},
        {"vpp_chain",vpp_chain,true,true}, {"dpdk_chain",dpdk_chain,true,false},
        {"memcpy",copy64,false,false}
    };
    std::erase_if(user,[](const User &u){return !selected.has(u.name);});
    // Reuse the same map for independent and dependent variants.
    for (string type : {"jit_empty","jit_fib"}) {
        if (!selected.pair(type)) continue;
        for (bool chain : {false,true}) {
            chain_queries=chain;
            int fd=type=="jit_empty" ? Program{io}.empty() : Program{io}.fib(table);
            bpf.emplace_back(type,RB_JIT,fds.keep(fd));
        }
    }
    for (auto type : {string("lpm"),string("hash"),string("dir16"),string("dir24")}) {
        if (!selected.pair("jit_"+type)) continue;
        auto base=fds.list.size();
        chain_queries=false;
        if (type=="lpm" || type=="hash")
            add_maps(bpf,fds,r,type,type=="lpm",io);
        else
            add_pages(bpf,fds,r,type=="dir16" ? 16 : 24,io);
        require(fds.list.size()==base+2,"unexpected map descriptors");
        const int map=fds.list[base];
        chain_queries=true;
        int prog;
        if (type=="lpm") prog=Program{io}.lookup(map,{32},true);
        else if (type=="hash") {
            vector<u32> lengths;
            for (auto it=r.rbegin();it!=r.rend();++it)
                if (lengths.empty() || lengths.back()!=it->len) lengths.push_back(it->len);
            prog=Program{io}.lookup(map,lengths,false);
        } else {
            auto first=type=="dir16" ? 16u : 24u;
            auto last=std::max(first,((r.back().len+7)/8)*8);
            prog=Program{io}.pages(map,first,last,false);
        }
        bpf.emplace_back("jit_"+type,RB_JIT,fds.keep(prog));
    }
    vector<size_t> methods(user.size());
    std::iota(methods.begin(),methods.end(),0);
    for (size_t k=0;k<bpf.size();++k) {
        if (k%2) require(bpf[k-1].name==bpf[k].name,"invalid BPF method pair");
        if (!selected.has(bpf[k].name+(k%2?"_chain":""))) continue;
        methods.push_back(user.size()+k);
        bpf_prog_info info{};
        union bpf_attr a{};
        a.info.bpf_fd=bpf[k].req.target;
        a.info.info_len=sizeof(info);
        a.info.info=uintptr_t(&info);
        checked(syscall(SYS_bpf,BPF_OBJ_GET_INFO_BY_FD,&a,sizeof(a)),"program info");
        require(info.jited_prog_len>0,"JIT required");
        printf("JIT,%s,%s%s,%u\n",name.c_str(),bpf[k].name.c_str(),k%2?"_chain":"",info.jited_prog_len);
    }
    vector<string> profiles{"uniform32","hit","mixed"};
    selected.check(methods.size(),profiles);
    auto measure=[&](size_t index,const Trace &t) {
        if (index<user.size()) return user[index].time(t);
        auto k=index-user.size();
        chain_queries=k%2;
        return run(io,bpf[k],t);
    };
    {
        Trace edges;
        for (u32 key : o.edges()) edges.push(key,o.find(key));
        auto count=edges.keys.size();
        while (edges.keys.size()%native_batch) edges.push(0,o.find(0));
        for (auto k : methods) measure(k,edges);
        printf("CHECK,%s,%zu,%zu\n",name.c_str(),count,methods.size());
    }
    std::mt19937 order(seed^stable_id(name)^0xbbbbaaaa);
    for (u32 i=0;i<=rounds;++i) {
        std::shuffle(profiles.begin(),profiles.end(),order);
        for (auto &profile : profiles) {
            if (!selected.profile.empty() && selected.profile!=profile) continue;
            std::seed_seq seq{seed,stable_id(name),stable_id(profile),i};
            std::mt19937 rng(seq);
            auto t=queries(profile,r,o,n,rng);
            auto warm=queries(profile,r,o,std::min(128000u,n),rng);
            if (i) {
                u64 hash=14695981039346656037ull;
                for (u32 j=0;j<n;++j) {
                    hash=(hash^ntohl(t.keys[j]))*1099511628211ull;
                    hash=(hash^t.labels[j])*1099511628211ull;
                }
                printf("TRACE,%s,%s,%u,%u,%zu,%lu\n",name.c_str(),profile.c_str(),i,n,t.hits,hash);
            }
            std::shuffle(methods.begin(),methods.end(),order);
            for (size_t idx : methods) {
                auto k=idx-user.size();
                string method=idx<user.size() ? string(user[idx].name) : bpf[k].name+(k%2?"_chain":"");
                measure(idx,warm);
                Timing x=measure(idx,t);
                require(x.batches==n/native_batch && x.elapsed,"short 64-key run");
                if (i) printf("ROW,%s,%s,%s,%u,%u,%zu,%lu,%lu,%lu\n",
                            name.c_str(),profile.c_str(),method.c_str(),i,n,t.hits,x.elapsed,x.batches,x.worst);
            }
        }
        printf("ROUND,%s,%u\n",name.c_str(),i);
    }
    if (selected.pair("vpp") || selected.pair("dpdk")) {vpp_free(); dpdk_free();}
}

int main(int argc,char **argv) try {
    setvbuf(stdout,nullptr,_IOLBF,0);
    selected.parse(argc,argv);
    require(argc>=5,"usage: matched ROUNDS COUNT SEED DATASET ...");
    unsigned rounds=std::stoul(argv[1]),n=std::stoul(argv[2]),seed=std::stoul(argv[3]);
    require(n>=native_batch && !(n%native_batch) && rounds,"invalid native counts");
    cpu_set_t cpus;
    checked(sched_getaffinity(0,sizeof(cpus),&cpus),"affinity");
    require(CPU_COUNT(&cpus)==1,"pin to one CPU");
    if (selected.pair("jit_fib")) offline_fib();
    else puts("ISOLATION,no_fib");
    printf("PARAMS,%u,%u,%u,%d,%d\n",rounds,n,seed,sched_getcpu(),native_batch);
    Fds fds;
    bool need_bpf=selected.methods.empty() || std::any_of(selected.methods.begin(),selected.methods.end(),
            [](const string &m){ return m.starts_with("jit_"); });
    int io=need_bpf ? fds.keep(create_map(BPF_MAP_TYPE_ARRAY,4,sizeof(Vector),1)) : -1;
    for (int i=4;i<argc;++i) test(io,argv[i],100+i-4,seed,rounds,n);
    puts("PASS");
    return 0;
} catch (const std::exception &e) {
    fprintf(stderr,"FAIL: %s\n",e.what());
    return 1;
}
