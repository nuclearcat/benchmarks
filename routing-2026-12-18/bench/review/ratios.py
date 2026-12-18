"""Ordered, dimensionless ratios of four mean lookup times from one workload."""


def factors(vpp, dpdk, fib, trie):
    if min(vpp, dpdk, fib, trie) <= 0:
        raise ValueError('Expected positive timings for all four methods')
    return dict(fib_over_vpp=fib/vpp, trie_over_vpp=trie/vpp,
                fib_over_dpdk=fib/dpdk, trie_over_dpdk=trie/dpdk)
