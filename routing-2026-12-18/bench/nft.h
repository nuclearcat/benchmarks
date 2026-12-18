/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "netlink.h"
#include "routes.h"
#include <linux/netfilter/nf_tables.h>
#include <bit>

// Offline guest only. Use one NETLINK_NETFILTER socket and commit bounded
// batches of elements. No chain, rule, hook or packet generation is needed.
class Nft : private Netlink<65536> {
    vector<char> batch;
    string table, map;
    u32 id=0;
    size_t list=0;

    void queue(unsigned flags) {
        h->nlmsg_flags=NLM_F_REQUEST | flags;
        batch.insert(batch.end(),buf,buf+h->nlmsg_len);
    }
    void mark(unsigned msg, unsigned flags) {
        nfgenmsg g{};
        g.res_id=htons(NFNL_SUBSYS_NFTABLES);
        start(msg,g);
        queue(flags);
    }
    void begin(unsigned msg) {
        if (batch.empty()) mark(NFNL_MSG_BATCH_BEGIN,0);
        nfgenmsg g{};
        g.nfgen_family=AF_INET;
        start((NFNL_SUBSYS_NFTABLES<<8) | msg,g);
    }
    void commit() {
        if (batch.empty()) return;
        mark(NFNL_MSG_BATCH_END,NLM_F_ACK);
        sockaddr_nl dst{};
        dst.nl_family=AF_NETLINK;
        checked(sendto(fd,batch.data(),batch.size(),0,(sockaddr*)&dst,sizeof(dst)),"nft batch");
        int size=checked(recv(fd,buf,sizeof(buf),0),"nft batch reply");
        require(size>=int(NLMSG_LENGTH(sizeof(nlmsgerr))) && h->nlmsg_type==NLMSG_ERROR,
                "malformed nft ACK");
        int rc = -reinterpret_cast<nlmsgerr*>(NLMSG_DATA(h))->error;
        if (rc) {
            errno=rc;
            checked(-1,("nft "+table+"/"+map+" sequence "+to_string(h->nlmsg_seq)).c_str());
        }
        require(h->nlmsg_seq==seq,"missing nft commit");
        batch.clear();
    }
    void close_list() {
        if (!list) return;
        finish(list);
        queue(NLM_F_CREATE | NLM_F_EXCL);
        list=0;
        if (batch.size()>4u*1024*1024) commit();
    }
    void element(u32 addr,u32 value) {
        if (!list) {
            begin(NFT_MSG_NEWSETELEM);
            str(NFTA_SET_ELEM_LIST_TABLE,table);
            str(NFTA_SET_ELEM_LIST_SET,map);
            list=nest(NFTA_SET_ELEM_LIST_ELEMENTS);
        }
        auto item=nest(NFTA_LIST_ELEM);
        auto key=nest(NFTA_SET_ELEM_KEY);
        word(NFTA_DATA_VALUE,htonl(addr));
        finish(key);
        if (value) {
            auto data=nest(NFTA_SET_ELEM_DATA);
            word(NFTA_DATA_VALUE,value);
            finish(data);
        } else {
            net32(NFTA_SET_ELEM_FLAGS,NFT_SET_ELEM_INTERVAL_END);
        }
        finish(item);
    }
    void create(const string &name, bool range, u32 entries) {
        map=name;
        begin(NFT_MSG_NEWSET);
        str(NFTA_SET_TABLE,table);
        str(NFTA_SET_NAME,name);
        net32(NFTA_SET_ID,++id);
        net32(NFTA_SET_FLAGS,NFT_SET_MAP | (range ? NFT_SET_INTERVAL : 0));
        net32(NFTA_SET_KEY_LEN,4);
        net32(NFTA_SET_DATA_TYPE,NFT_DATA_VALUE);
        net32(NFTA_SET_DATA_LEN,4);
        if (entries) {
            auto desc=nest(NFTA_SET_DESC);
            net32(NFTA_SET_DESC_SIZE,entries);
            finish(desc);
        }
        queue(NLM_F_CREATE | NLM_F_EXCL);
        commit();
    }
public:
    explicit Nft(u32 target):Netlink(NETLINK_NETFILTER),table("bench"+to_string(target)) {
        int bytes=8*1024*1024;
        checked(setsockopt(fd,SOL_SOCKET,SO_SNDBUFFORCE,&bytes,sizeof(bytes)),"guest nft send buffer");
        timeval timeout{90,0};
        checked(setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&timeout,sizeof(timeout)),"nft timeout");
        begin(NFT_MSG_NEWTABLE);
        str(NFTA_TABLE_NAME,table);
        queue(NLM_F_CREATE | NLM_F_EXCL);
        commit();
    }
    void ranges(const Routes &routes) {
        create("r32",true,0);
        u32 count=0;
        Oracle(routes).ranges([&](u64 lo,u64 hi,u32 mark) {
            element(lo,mark);
            if (hi<(1ULL<<32)) element(hi,0);
            ++count;
            // Keep each pair in a single transaction.
            if (h->nlmsg_len>60000) close_list();
        });
        close_list();
        commit();
        printf("NFT,interval,%u,0\n",count);
    }
    void exact(const Routes &routes,u32 n,bool sized) {
        auto total=std::count_if(routes.begin(),routes.end(),[&](Route x){return x.len==n;});
        u32 capacity=sized ? std::bit_ceil(u32((3*total+1)/2)) : 0;
        create((sized ? "h":"a")+to_string(n),false,capacity);
        for (auto r:routes) {
            if (r.len!=n) continue;
            element(r.net,r.value);
            if (h->nlmsg_len>60000) close_list();
        }
        close_list();
        commit();
        printf("NFT,%s,%zu,%u\n",map.c_str(),size_t(total),capacity);
    }
};

static vector<Method> prepare_nft(const Policy &p,u32 id,Fds &fds) {
    vector<Method> methods;
    Nft nft(id);
    nft.ranges(p.routes);
    methods.emplace_back("nft_interval",RB_NFT_RANGE,id,vector<u32>{32});
    auto keys=expand(p.routes);
    vector<u32> lengths;
    for (unsigned n:{32,24,16}) {
        if (std::none_of(keys.begin(),keys.end(),[&](Route r){return r.len==n;})) continue;
        lengths.push_back(n);
        nft.exact(keys,n,true);
        nft.exact(keys,n,false);
    }
    methods.emplace_back("nft_hash",RB_NFT_FIXED,id,lengths);
    methods.emplace_back("nft_auto",RB_NFT_AUTO,id,lengths);
    add_maps(methods,fds,p.routes,"lpm",true);
    add_maps(methods,fds,keys,lengths.size()==1 ? "hash":"expanded",false);
    std::erase_if(methods,[](const Method &m){return m.req.mode==RB_MAP;});
    if (lengths.size()>1) {
        vector<int> maps;
        for (u32 n:lengths) {
            auto count=std::count_if(keys.begin(),keys.end(),[&](Route x){return x.len==n;});
            u32 capacity=std::bit_ceil(u32((3*count+1)/2));
            int fd=fds.keep(create_map(BPF_MAP_TYPE_HASH,4,4,capacity));
            maps.push_back(fd);
            for (auto r:keys) {
                if (r.len!=n) continue;
                u32 key=htonl(r.net);
                update_map(fd,&key,&r.value);
            }
            printf("MAP,split%u,%zu,%u,1,4,%lu\n",n,size_t(count),capacity,map_bytes(fd));
        }
        int prog=fds.keep(Program{}.lookup(-1,lengths,false,maps));
        methods.emplace_back("jit_split",RB_JIT,prog);
    }
    return methods;
}
