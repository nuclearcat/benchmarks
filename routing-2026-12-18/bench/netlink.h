/* SPDX-License-Identifier: GPL-2.0-only */
#pragma once
#include "common.h"
#include <net/if.h>
#include <linux/netlink.h>
#include <linux/netfilter/nfnetlink.h>
#include <linux/netfilter/ipset/ip_set.h>
#include <linux/rtnetlink.h>

// Guest-only control plane. Synchronous acknowledgements are outside the clock.
template<size_t Size = 512>
class Netlink {
protected:
    int fd;
    u32 seq = 0;
    alignas(8) char buf[Size];
    nlmsghdr *h = reinterpret_cast<nlmsghdr*>(buf);
    nlattr *attr(size_t off) { return reinterpret_cast<nlattr*>(buf+off); }
public:
    explicit Netlink(int protocol)
        : fd(checked(socket(AF_NETLINK, SOCK_RAW, protocol), "netlink socket")) {}
    ~Netlink() { close(fd); }
    template <typename T> void start(unsigned type, const T &v) {
        memset(buf, 0, sizeof(buf));
        h->nlmsg_len = NLMSG_LENGTH(sizeof(v));
        h->nlmsg_type = type;
        h->nlmsg_flags = NLM_F_REQUEST | NLM_F_ACK | NLM_F_CREATE | NLM_F_EXCL;
        h->nlmsg_seq = ++seq;
        memcpy(NLMSG_DATA(h), &v, sizeof(v));
    }
    size_t put(int type, const void *ptr, size_t len) {
        auto at = NLMSG_ALIGN(h->nlmsg_len);
        h->nlmsg_len = at + NLA_ALIGN(NLA_HDRLEN + len);
        if (h->nlmsg_len > sizeof(buf)) throw std::runtime_error("netlink message too big");
        auto a = attr(at);
        a->nla_len = NLA_HDRLEN + len;
        a->nla_type = type;
        if (len) memcpy(buf+at+NLA_HDRLEN, ptr, len);
        return at;
    }
    size_t nest(int type) { return put(type | NLA_F_NESTED, nullptr, 0); }
    void finish(size_t p) { attr(p)->nla_len = h->nlmsg_len - p; }
    void str(int type, const string &s) { put(type, s.c_str(), s.size()+1); }
    void byte(int type, uint8_t x) { put(type, &x, 1); }
    void net32(int type, u32 x) {
        x = htonl(x);
        put(type | NLA_F_NET_BYTEORDER, &x, 4);
    }
    void word(int type, u32 x) { put(type, &x, 4); }
    void submit() {
        sockaddr_nl dst{};
        dst.nl_family = AF_NETLINK;
        checked(sendto(fd, buf, h->nlmsg_len, 0, (sockaddr*)&dst, sizeof(dst)), "sendto");
        const int size = checked(recv(fd, buf, sizeof(buf), 0), "netlink ACK");
        if (size < int(NLMSG_LENGTH(sizeof(nlmsgerr))) ||
            h->nlmsg_type != NLMSG_ERROR || h->nlmsg_seq != seq)
            throw std::runtime_error("bad netlink ACK");
        int err = -reinterpret_cast<nlmsgerr*>(NLMSG_DATA(h))->error;
        if (err) {
            errno = err;
            checked(-1, ("netlink message #" + to_string(seq)).c_str());
        }
    }
};

inline void enable_guest_loopback() {
    int fd = checked(socket(AF_INET, SOCK_DGRAM, 0), "lo");
    ifreq q{};
    strcpy(q.ifr_name, "lo");
    checked(ioctl(fd, SIOCGIFFLAGS, &q), "lo flags");
    q.ifr_flags |= IFF_UP;
    checked(ioctl(fd, SIOCSIFFLAGS, &q), "lo up");
    close(fd);
}
inline void load_fib(const Routes &routes, unsigned id) {
    Netlink nl(NETLINK_ROUTE);
    const u32 loopback = if_nametoindex("lo");
    require(loopback != 0 && id < 253, "guest FIB setup");
    rtmsg r{};
    r.rtm_family = AF_INET;
    r.rtm_table = id;
    r.rtm_protocol = RTPROT_STATIC;
    r.rtm_scope = RT_SCOPE_LINK;
    r.rtm_type = RTN_UNICAST;
    for (const auto &x : routes) {
        r.rtm_dst_len = x.len;
        nl.start(RTM_NEWROUTE, r);
        nl.word(RTA_DST, htonl(x.net));
        nl.word(RTA_OIF, loopback);
        nl.word(RTA_PRIORITY, x.value);
        nl.submit();
    }
}
inline void load_ipset(const Routes &routes, unsigned id, u32 buckets, u32 limit, u32 seed) {
    Netlink nl(NETLINK_NETFILTER);
    nfgenmsg nfg{};
    nfg.nfgen_family = AF_INET;
    const string name = "bench" + to_string(id);
    auto start = [&](int cmd) {
        nl.start((NFNL_SUBSYS_IPSET << 8) | cmd, nfg);
        nl.byte(IPSET_ATTR_PROTOCOL, IPSET_PROTOCOL);
        nl.str(IPSET_ATTR_SETNAME, name);
    };
    start(IPSET_CMD_CREATE);
    nl.str(IPSET_ATTR_TYPENAME, "hash:net");
    nl.byte(IPSET_ATTR_REVISION, 7);
    nl.byte(IPSET_ATTR_FAMILY, AF_INET);
    auto data = nl.nest(IPSET_ATTR_DATA);
    nl.net32(IPSET_ATTR_HASHSIZE, buckets);
    nl.net32(IPSET_ATTR_MAXELEM, limit);
    nl.net32(IPSET_ATTR_INITVAL, seed);
    nl.byte(IPSET_ATTR_BUCKETSIZE, 12);
    nl.net32(IPSET_ATTR_CADT_FLAGS, IPSET_FLAG_WITH_SKBINFO);
    nl.finish(data);
    nl.submit();
    for (const auto &x : routes) {
        start(IPSET_CMD_ADD);
        data = nl.nest(IPSET_ATTR_DATA);
        auto ip = nl.nest(IPSET_ATTR_IP);
        nl.net32(IPSET_ATTR_IPADDR_IPV4, x.net);
        nl.finish(ip);
        nl.byte(IPSET_ATTR_CIDR, x.len);
        u64 mark = htobe64((u64(x.value)<<32) | 0xffffffffu);
        nl.put(IPSET_ATTR_SKBMARK | NLA_F_NET_BYTEORDER, &mark, sizeof(mark));
        nl.finish(data);
        nl.submit();
    }
}
