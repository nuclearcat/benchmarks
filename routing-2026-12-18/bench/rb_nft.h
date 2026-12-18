/* SPDX-License-Identifier: GPL-2.0-only */
/* Supplemental offline guest only. Resolve and check the exact backend
 * outside the clock while holding the same RCU read lock as the lookup.
 */
#include <net/netfilter/nf_tables_core.h>

static int run_nft(struct rb_data *d, struct rb_request *r)
{
	struct nftables_pernet *nn = nft_pernet(&init_net);
	const struct nft_table *tb, *found = NULL;
	const struct nft_set *set, *maps[3] = {};
	const struct nft_set_ops *ops;
	const struct nft_set_ext *ext;
	const bool range = r->mode == RB_NFT_RANGE;
	const bool fixed = r->mode == RB_NFT_FIXED;
	u32 mask[3], n = r->nlengths, i, j, key;
	char name[32];
	u64 start;

	if (!n || n > 3 || (range && n != 1))
		return -EINVAL;
	snprintf(name, sizeof(name), "bench%u", r->target);
	list_for_each_entry_rcu(tb, &nn->tables, list) {
		if (tb->family == NFPROTO_IPV4 && nft_is_active(&init_net, tb) &&
		    !strcmp(name, tb->name)) {
			found = tb;
			break;
		}
	}
	if (!found)
		return -ENOENT;
	ops = range ? &nft_set_rbtree_type.ops :
		fixed ? &nft_set_hash_fast_type.ops : &nft_set_rhash_type.ops;
	for (j = 0; j < n; ++j) {
		mask[j] = htonl(~0U << (32 - r->lengths[j]));
		snprintf(name, sizeof(name), "%c%u",
			 range ? 'r' : fixed ? 'h' : 'a', r->lengths[j]);
		list_for_each_entry_rcu(set, &found->sets, list) {
			if (!nft_is_active(&init_net, set) || strcmp(name, set->name))
				continue;
			if (set->klen != 4 || set->dlen != 4 || set->dtype != NFT_DATA_VALUE ||
			    set->flags != (NFT_SET_MAP | (range ? NFT_SET_INTERVAL : 0)) ||
			    set->ops != ops)
				return -EOPNOTSUPP;
			maps[j] = set;
			break;
		}
		if (!maps[j])
			return -ENOENT;
	}
	start = ktime_get_ns();
	for (i = 0; i < r->count; ++i) {
		key = (__force u32)d->in[i] & mask[0];
		ext = nft_set_do_lookup(&init_net, maps[0], &key);
		if (!ext && n > 1) {
			key &= mask[1];
			ext = nft_set_do_lookup(&init_net, maps[1], &key);
			if (!ext && n > 2) {
				key &= mask[2];
				ext = nft_set_do_lookup(&init_net, maps[2], &key);
			}
		}
		d->out[i] = ext ? nft_set_ext_data(ext)->data[0] : 0;
	}
	r->ns = ktime_get_ns() - start;
	return 0;
}
