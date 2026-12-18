# Benchmarks

The [18 December 2026 IPv4 lookup study](routing-2026-12-18/README.md) measures average nanoseconds per lookup on a P-core and an E-core of an Intel Core i9-12900T. It covers VPP, DPDK, the Linux FIB, eBPF, ipset and nftables.

From this directory, use Python 3.11+ to read the recorded measurements offline.

```bash
cd routing-2026-12-18
./run_test.sh compare-100k-both --saved
./run_test.sh compare-100k-both --chain --saved
./run_test.sh all-full-both --mode linux --saved
```

![Mean nanoseconds per lookup on 100,000 scattered IPv4 prefixes. For both cores, making each key depend on the previous result increases VPP and DPDK times more than the BPF times.](routing-2026-12-18/results/review/native-100k.svg)

The [native comparison](routing-2026-12-18/README.md#native-lookup-times) uses groups of 64 addresses. The [Linux results](routing-2026-12-18/README.md#linux-lookup-times) include 100 and 1,000 /24s and a full BGP view of 1,109,764 prefixes.

See the [methodology](routing-2026-12-18/METHODOLOGY.md) for each timed operation, the [measurement guide](routing-2026-12-18/INTERPRETATION.md) for implications for packet forwarding and the [comparison report](routing-2026-12-18/VPP_REVIEW.md) for the speed ratios.
