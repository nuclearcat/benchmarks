// SPDX-License-Identifier: GPL-2.0-only
/* Built into the private, offline guest only. Nothing is attached to an interface.
 * Run a whole vector inside the kernel so loading, verification, netlink and
 * userspace round trips cannot dominate a nanoseconds-per-lookup measurement.
 */
#include <linux/bpf.h>
#include <linux/filter.h>
#include <linux/fs.h>
#include <linux/init.h>
#include <linux/ip.h>
#include <linux/ktime.h>
#include <linux/miscdevice.h>
#include <linux/netfilter.h>
#include <linux/netfilter/x_tables.h>
#include <linux/netfilter/ipset/ip_set.h>
#include <linux/skbuff.h>
#include <linux/sched/cputime.h>
#include <linux/uaccess.h>
#include <net/ip_fib.h>
#include <net/net_namespace.h>
#include "bench_abi.h"

struct rb_data {
	__be32 in[RB_BATCH];
	u32 out[RB_BATCH];
};

#ifdef CONFIG_NF_TABLES
#include "rb_nft.h"
#endif

static noinline u64 run_ipset(struct rb_data *d, unsigned int count, int idx,
			      struct sk_buff *skb)
{
	struct nf_hook_state state = { .net = &init_net, .pf = NFPROTO_IPV4 };
	struct xt_action_param par = { .state = &state };
	struct ip_set_adt_opt opt = {
		.family = NFPROTO_IPV4, .dim = IPSET_DIM_ONE,
		.flags = IPSET_DIM_ONE_SRC, .cmdflags = IPSET_FLAG_MAP_SKBMARK,
		.ext.timeout = UINT_MAX,
	};
	struct iphdr *ip = ip_hdr(skb);
	unsigned int i;
	u64 start = ktime_get_ns();

	for (i = 0; i < count; ++i) {
		ip->saddr = d->in[i];
		d->out[i] = ip_set_test(idx, skb, &par, &opt)
			  ? opt.ext.skbinfo.skbmark : 0;
	}
	return ktime_get_ns() - start;
}

static noinline u64 run_fib(struct rb_data *d, unsigned int count, struct fib_table *tb)
{
	struct flowi4 fl = { .flowi4_scope = RT_SCOPE_UNIVERSE };
	struct fib_result res = {};
	unsigned int i;
	u64 start = ktime_get_ns();

	for (i = 0; i < count; ++i) {
		fl.daddr = d->in[i];
		d->out[i] = fib_table_lookup(tb, &fl, &res, FIB_LOOKUP_NOREF)
			  ? 0 : res.fi->fib_priority;
	}
	return ktime_get_ns() - start;
}

static noinline u64 run_jit(struct rb_data *d, unsigned int count,
			    struct bpf_prog *prog, struct sk_buff *skb)
{
	unsigned int i;
	u64 start = ktime_get_ns();

	for (i = 0; i < count; ++i) {
		/* Use mark as a scratch register for a pre-parsed network-order IP. */
		skb->mark = (__force u32)d->in[i];
		d->out[i] = bpf_prog_run(prog, skb);
	}
	return ktime_get_ns() - start;
}

static noinline u64 run_map(struct rb_data *d, const struct rb_request *req,
			    struct bpf_map *map)
{
	struct rb_key key = { .length = 32 };
	__be32 mask[32];
	u32 i, j, *p;
	u64 start;

	for (j = 0; j < req->nlengths; ++j)
		mask[j] = htonl(~0U << (32 - req->lengths[j]));
	start = ktime_get_ns();
	if (map->map_type == BPF_MAP_TYPE_LPM_TRIE) {
		for (i = 0; i < req->count; ++i) {
			key.addr = d->in[i];
			p = map->ops->map_lookup_elem(map, &key);
			d->out[i] = p ? *p : 0;
		}
	} else if (map->key_size == 4) {
		for (i = 0; i < req->count; ++i) {
			__be32 addr = d->in[i] & mask[0];

			p = map->ops->map_lookup_elem(map, &addr);
			d->out[i] = p ? *p : 0;
		}
	} else {
		for (i = 0; i < req->count; ++i) {
			p = NULL;
			for (j = 0; j < req->nlengths; ++j) {
				key.length = req->lengths[j];
				key.addr = d->in[i] & mask[j];
				p = map->ops->map_lookup_elem(map, &key);
				if (p)
					break;
			}
			d->out[i] = p ? *p : 0;
		}
	}
	return ktime_get_ns() - start;
}

static long rb_ioctl(struct file *file, unsigned int cmd, unsigned long arg)
{
	struct rb_data *d = file->private_data;
	void __user *user = (void __user *)arg;
	struct rb_request r;
	struct bpf_prog *prog = NULL;
	struct bpf_map *map = NULL;
	struct fib_table *tb;
	ip_set_id_t idx = IPSET_INVALID_ID;
	struct sk_buff *skb = NULL;
	struct iphdr *ip;
	unsigned int i, bytes;
	int err = 0;

	if (cmd != RB_RUN || !capable(CAP_SYS_ADMIN))
		return -EPERM;
	if (copy_from_user(&r, user, sizeof(r)))
		return -EFAULT;
	if (!r.count || r.count > RB_BATCH || r.nlengths > 32)
		return -EINVAL;
	for (i = 0; i < r.nlengths; ++i)
		if (r.lengths[i] < 1 || r.lengths[i] > 32)
			return -EINVAL;
	bytes = r.count * sizeof(u32);
	if (copy_from_user(d->in, u64_to_user_ptr(r.in), bytes))
		return -EFAULT;
	if (r.mode == RB_IPSET) {
		struct ip_set *set;
		struct {
			struct nlattr hdr;
			char name[IPSET_MAXNAMELEN];
		} attr = {};

		attr.hdr.nla_len = NLA_HDRLEN + 1 +
			scnprintf(attr.name, sizeof(attr.name), "bench%u", r.target);
		idx = ip_set_get_byname(&init_net, &attr.hdr, &set);
		if (idx == IPSET_INVALID_ID)
			return -ENOENT;
		if (strcmp(set->type->name, "hash:net") || set->family != NFPROTO_IPV4) {
			err = -EINVAL;
			goto done;
		}
	} else if (r.mode == RB_JIT) {
		prog = bpf_prog_get_type(r.target, BPF_PROG_TYPE_SCHED_CLS);
		if (IS_ERR(prog))
			return PTR_ERR(prog);
		if (!prog->jited) {
			err = -EOPNOTSUPP;
			goto done;
		}
	} else if (r.mode == RB_MAP) {
		map = bpf_map_get(r.target);
		if (IS_ERR(map))
			return PTR_ERR(map);
		if (map->value_size != 4 ||
		    !((map->map_type == BPF_MAP_TYPE_LPM_TRIE && map->key_size == 8) ||
		      (map->map_type == BPF_MAP_TYPE_HASH && r.nlengths &&
		       (map->key_size == 8 || (map->key_size == 4 && r.nlengths == 1))))) {
			err = -EINVAL;
			goto done;
		}
	}
	if (r.mode == RB_IPSET || r.mode == RB_JIT) {
		skb = alloc_skb(sizeof(*ip), GFP_KERNEL);
		if (!skb) {
			err = -ENOMEM;
			goto done;
		}
		skb_reset_network_header(skb);
		ip = skb_put_zero(skb, sizeof(*ip));
		ip->version = 4;
		ip->ihl = 5;
		ip->tot_len = htons(sizeof(*ip));
		skb->protocol = htons(ETH_P_IP);
		skb->dev = init_net.loopback_dev;
	}
	rcu_read_lock_bh();
	r.steal = paravirt_steal_clock(smp_processor_id());
	switch (r.mode) {
	case RB_IPSET:
		r.ns = run_ipset(d, r.count, idx, skb);
		break;
	case RB_FIB:
		tb = fib_get_table(&init_net, r.target);
		if (!tb)
			err = -ENOENT;
		else
			r.ns = run_fib(d, r.count, tb);
		break;
	case RB_JIT:
		r.ns = run_jit(d, r.count, prog, skb);
		break;
	case RB_MAP:
		r.ns = run_map(d, &r, map);
		break;
#ifdef CONFIG_NF_TABLES
	case RB_NFT_RANGE:
	case RB_NFT_FIXED:
	case RB_NFT_AUTO:
		err = run_nft(d, &r);
		break;
#endif
	case RB_COPY: {
		u64 start = ktime_get_ns();

		for (i = 0; i < r.count; ++i)
			d->out[i] = (__force u32)d->in[i];
		r.ns = ktime_get_ns() - start;
		break;
	}
	default:
		err = -EINVAL;
	}
	r.steal = paravirt_steal_clock(smp_processor_id()) - r.steal;
	rcu_read_unlock_bh();
	if (!err && (copy_to_user(u64_to_user_ptr(r.out), d->out, bytes) ||
		     copy_to_user(user, &r, sizeof(r))))
		err = -EFAULT;
done:
	kfree_skb(skb);
	if (idx != IPSET_INVALID_ID)
		ip_set_put_byindex(&init_net, idx);
	if (prog)
		bpf_prog_put(prog);
	if (map)
		bpf_map_put(map);
	return err;
}

static int rb_open(struct inode *inode, struct file *file)
{
	file->private_data = kzalloc(sizeof(struct rb_data), GFP_KERNEL);
	return file->private_data ? 0 : -ENOMEM;
}

static int rb_close(struct inode *inode, struct file *file)
{
	kfree(file->private_data);
	return 0;
}

static const struct file_operations rb_ops = {
	.open = rb_open, .release = rb_close, .unlocked_ioctl = rb_ioctl,
};

static struct miscdevice rb_device = {
	.minor = MISC_DYNAMIC_MINOR, .name = "routebench", .fops = &rb_ops,
	.mode = 0600,
};

static int __init rb_init(void)
{
	return misc_register(&rb_device);
}
device_initcall(rb_init);
