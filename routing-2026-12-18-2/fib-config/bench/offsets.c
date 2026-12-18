// SPDX-License-Identifier: GPL-2.0-only
// Read sizes of these symbols with nm. An extra byte also encodes offset zero.
#include <linux/netdevice.h>
#include <net/net_namespace.h>
#include <linux/inetdevice.h>
#include <net/ip_fib.h>

#define OFFSET(id, type, field) const unsigned char off_##id[offsetof(struct type, field) + 1] = {}
OFFSET(net_device__ifindex, net_device, ifindex);
OFFSET(net_device__ip_ptr, net_device, ip_ptr);
OFFSET(net__ipv4_fib_table_hash, net, ipv4.fib_table_hash);
OFFSET(net__ipv4, net, ipv4);
OFFSET(in_device__cnf, in_device, cnf);
OFFSET(fib_info__fib_priority, fib_info, fib_priority);
const unsigned char size_net_device[sizeof(struct net_device)] = {};
const unsigned char size_net[sizeof(struct net)] = {};
