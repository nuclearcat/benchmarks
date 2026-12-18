# IPv4 route lookup times and speed ratios

Benchmark date 18 December 2026 · Reference [How VPP Finds a Route, 14 December 2026](https://haryachyy.wordpress.com/2026/12/14/how-vpp-finds-a-route/)

## Results for 100,000 prefixes

The published 100,000-route results span 44.7–70.2× across four method pairs. For 100,000 scattered prefixes and uniform IPv4 probes on an Intel Core i9-12900T, the measured ranges were 12.4–20.2× on a P-core and 6.7–11.6× on an E-core. Each ratio divides the mean Linux FIB helper or BPF LPM trie time by the mean VPP or DPDK time for the same probes.

The native test used groups of 64 independent queries. P-core means were 8.54 ns for VPP 25.10, 8.50 ns for DPDK 23.11, 105.78 ns for the Linux FIB helper and 171.45 ns for the BPF trie. Each mean covers nine million lookups. With each query dependent on the preceding result within the group, the P-core ratios were 1.1–2.3×.

A separate scalar loop compared two 100,000-prefix tables with identical length counts. VPP needed a second table for 77.6% of uniform probes on scattered prefixes and 27.5% on prefixes sampled from a BGP view. The corresponding P-core means were 7.63 and 4.72 ns. Both tables had approximately 8% hits.

### Ratios of mean lookup times

Each column divides the time for the first method by the time for the second. The [published chart](https://haryachyy.wordpress.com/wp-content/uploads/2026/12/lookup-all.png) gives VPP 7.6 ns, DPDK 5.8 ns, Linux via BPF 407 ns and BPF LPM trie 340 ns. The reference uses the article’s Linux result in the FIB columns. The exact Linux interface, flags, query generator, hit ratio and batch size were not specified. The Intel measurements use a separate platform and a documented workload.

**Native** runs directly on one pinned core under Linux 7.3.7. Each timed batch contains **64 IPv4 addresses**. VPP and DPDK each process the batch in a user-space loop. Each BPF program processes one batch per invocation of the kernel test runner. KVM rows use a separate Linux 7.1.10 guest with one pinned virtual CPU.

* **Independent** means every key is available before the timer starts. The processor can overlap different lookups. Dividing total time by query count measures time per result at the achieved throughput.
* **Dependent** means the preceding result must decode the next key with XOR. The first key in each batch is unencoded. The other 63 form a chain. Both tests look up the same addresses in the same order. The dependent time includes decoding work and limits overlap. Neither column measures packet latency.

| Measurement | FIB / VPP | Trie / VPP | FIB / DPDK | Trie / DPDK |
|---|---:|---:|---:|---:|
| Published, 100k | 53.6× | 44.7× | 70.2× | 58.6× |
| Native, independent, P | 12.4× | 20.1× | 12.4× | 20.2× |
| Native, independent, E | 6.7× | 9.7× | 8.0× | 11.6× |
| Native, dependent, P | 1.4× | 2.3× | 1.1× | 1.8× |
| Native, dependent, E | 1.9× | 2.8× | 1.6× | 2.3× |
| KVM, up to 4,096 independent, P | 13.8× | 22.0× | 14.0× | 22.3× |
| KVM, up to 4,096 independent, E | 5.7× | 7.5× | 6.1× | 8.0× |

See the [methodology for each lookup](METHODOLOGY.md) and [how the two modes relate to forwarding workloads](INTERPRETATION.md).

The ranges describe the minimum and maximum of four method pairs. They are not confidence intervals. With distinct query distributions the P-core native ranges were 17.9–49.3× for hits only and 13.0–25.3× for a shuffled 50% hit rate. The full view yielded 18.5–26.6× for uniform IPv4 and 35.5–49.8× for a 50% hit rate. [All ratios and underlying means](results/review/ratios.csv) are grouped by CPU, measurement path, prefix set and workload.

## Test conditions

All times below are arithmetic means in **ns per query, P-core / E-core**. A pinned i9-12900T P-core and E-core ran separately, with 1.25 MiB and 2 MiB of L2 respectively. The E-core shares that cache with three neighboring cores. Both have access to the 30 MiB L3. This is an independent test on a different microarchitecture.

The code calls the original [VPP 25.10 scalar and x4 forwarding functions](https://github.com/FDio/vpp/blob/v25.10/src/vnet/fib/ip4_fib.h#L135-L216) and [DPDK 23.11 LPM functions](https://doc.dpdk.org/api-23.11/rte__lpm_8h_source.html) using offline loaders for their lookup structures. It prepares address byte order before the timer and checks every returned label. The test excludes the packet graph, control plane, EAL, device I/O and updates. These are independent measurements with a documented generator. The article does not provide the harness needed to replay its measurements exactly.

### 1. Address distribution and lookup depth

All four example routes are inside 10.0.0.0/8. For uniform 32-bit addresses, a hit has probability 1/256. Only 1/65,536 probes need a second VPP table, and 1/16,777,216 need the third. In one million probes that is about 3,906 hits, 15 second reads and 0.06 third reads. The nine million uniform probes produced **0.3931% hits**, **142** second reads and **0** third reads.

| Four nested routes | VPP | DPDK | VPP dependent | DPDK dependent |
|---|---:|---:|---:|---:|
| Uniform IPv4 | 0.66 / 1.58 | 7.33 / 16.53 | 5.58 / 8.76 | 86.54 / 93.46 |
| All hits | 5.62 / 7.90 | 4.80 / 5.81 | 9.42 / 11.15 | 7.46 / 8.53 |
| 50% hits | 5.53 / 6.62 | 6.11 / 16.87 | 8.84 / 10.80 | 43.06 / 49.72 |
| Hot 50% mix | 0.87 / 1.51 | 0.89 / 1.48 | 5.24 / 7.41 | 6.06 / 8.01 |

The all-hit generator chooses a prefix uniformly and then a host. The hot mix repeats a 1,000-key block. The independent columns measure throughput in a tight scalar loop. For a dependent run the previous result is needed to decode the next IP. This adds instructions and suppresses cross-query overlap. It does not measure packet latency.

For example, the P-core took 1.99 user-mode cycles per independent VPP query on the uniform stream. The compiler unrolled both scalar loops by two. The CPU can begin several independent root reads before the first one finishes. A throughput of 0.66 ns per result is compatible with a much longer wait for one result.

### 2. Prefix placement

The two 100,000-prefix inputs have exactly the same length counts, including **63,979 /24s**. One samples a real [RIPE RIS IPv4 view](https://data.ris.ripe.net/rrc20/2026.12/bview.20261218.0000.gz) without replacement. The other redraws the network of each prefix uniformly at its original length while rejecting duplicate keys. The full view has 1,109,764 unique prefixes from peer AS20612. Forwarding labels are synthetic.

| Uniform IPv4 | Split /16s | VPP MiB | Hits | VPP second read | VPP scalar | DPDK scalar |
|---|---:|---:|---:|---:|---:|---:|
| Scattered 100k | 50,841 | 65.48 | 7.99% | 77.58% | 7.63 / 21.22 | 7.68 / 17.55 |
| Sampled 100k | 18,017 | 23.41 | 8.02% | 27.49% | 4.72 / 14.98 | 7.40 / 16.50 |
| Full view | 26,875 | 34.76 | 72.85% | 41.01% | 6.44 / 21.51 | 7.47 / 16.31 |

![VPP and DPDK means for three route placements](results/review/placement.png)

A /16 entry that has any more-specific route needs a child table, even if most addresses in that /16 ultimately miss. That explains why this million-route view needs fewer child tables than the smaller scattered set. DPDK uses the same 64 MiB root throughout. None of these three sets contains a prefix longer than /24.

An [independent calculation](results/review/placement.json) predicts **50,948** split /16s for scattered prefixes and **18,010** for sampling the RIB, given the measured length counts. Both observations are within 0.22% of their expectations. For each /16, the [calculation](bench/review/placement.py) finds the probability of drawing no longer prefix in that block, then sums the complementary probabilities over all 65,536 blocks. This checks the table geometry independently of the timing loop.

On the P-core with the scattered set, the three VPP seed means spanned 7.37–7.85 ns and the DPDK means spanned 7.53–7.86 ns. With the real sample VPP used fewer cycles (15.1 vs 22.9 on scattered) and had fewer last-level cache miss events (0.184 vs 0.569 per query). Each table had three query seeds and a single fixed layout.

### 3. Cache pressure, pages and batching

In a separate experiment the four routes were fixed and every probe missed. Widening the region addressed in DPDK’s root from 64 KiB to almost the full 64 MiB changed the P-core mean from **0.70 to 7.43 ns**. Dependent queries changed from **4.24 to 79.58 ns**. On the same independent stream, L3 miss events per query rose from **0.003 to 0.747**.

![DPDK timing and cache misses across address ranges](results/review/cache.png)

A separate full IPv4 uniform pass touched about 644,526 distinct 64-byte DPDK root lines per million queries, or 39.3 MiB. A line counted once may be evicted and fetched again. The hardware events include code, data, speculation and some prefetches. They measure the entire timed loop and can exceed one per query. [Intel P-core events](https://perfmon-events.intel.com/platforms/alderlake/core-events/p-core/) and [Intel E-core events](https://perfmon-events.intel.com/platforms/alderlake/core-events/e-core/) define their scope.

For 100,000 scattered prefixes and uniform IPv4, the independent DPDK mean was **7.68 / 17.55 ns** with ordinary pages and **6.78 / 10.71 ns** with transparent huge pages requested on large table regions. The [page observations](results/review/pages.csv) confirm allocation. VPP's x4 function gave **6.48 / 20.57 ns** with ordinary pages, versus **7.63 / 21.22 ns** for scalar. CPU frequency was allowed to vary and runs used a fixed order of page modes.

On the E-core with the **real 100k sample**, changing the page mode reversed the ranking. VPP and DPDK averaged 14.98 and 16.50 ns on ordinary pages. With large pages they averaged 13.93 and 10.40 ns respectively.

The counters help separate elapsed time from cycles. On that same input DPDK on the P-core took 7.40 ns on ordinary pages and 6.63 ns in the large-page run, yet the two averages were 21.46 and 21.55 user-mode cycles. On the E-core they were 36.72 and 24.36 cycles. Page mode and processor frequency varied between runs. The [per-round measurements](results/review/rounds.csv) and [frequency samples](results/review/host.csv) make this sensitivity visible.

### 4. Linux FIB and map interfaces

This comparison interleaved user-space lookups with Linux 7.1.10 in a single-vCPU KVM guest. Each timed group used at most 4,096 keys and warm input and output buffers. The following are elapsed means for the **scattered 100k** table. KVM reported 0.28% / 0.60% steal time across this table's measured kernel batches, including the hash baselines.

| Method | Uniform IPv4 | All hits | 50% hits | Hot mix |
|---|---:|---:|---:|---:|
| VPP scalar | 7.35 / 22.96 | 4.51 / 13.57 | 6.52 / 20.81 | 1.23 / 2.72 |
| DPDK scalar | 7.27 / 21.55 | 3.82 / 12.97 | 5.87 / 21.37 | 1.17 / 2.36 |
| Linux FIB, direct | 72.92 / 97.69 | 28.85 / 56.40 | 55.46 / 88.88 | 14.24 / 34.89 |
| Linux FIB via BPF | 101.66 / 131.41 | 61.74 / 123.03 | 90.08 / 136.52 | 49.78 / 84.71 |
| LPM map, direct | 160.18 / 171.58 | 173.08 / 187.98 | 169.95 / 185.00 | 126.00 / 140.25 |
| LPM map via JIT | 162.06 / 173.10 | 175.16 / 188.88 | 168.77 / 186.20 | 128.22 / 140.78 |
| BPF 16-8-8 array | 15.63 / 36.48 | 8.11 / 18.60 | 14.64 / 31.97 | 4.52 / 8.35 |
| BPF 24-8 array | 12.26 / 30.02 | 5.88 / 15.72 | 10.94 / 27.95 | 2.88 / 4.24 |
| BPF pass-through | 1.54 / 2.16 | 1.31 / 1.74 | 1.40 / 1.95 | 1.29 / 1.74 |

The direct FIB call uses a preselected table and returns a route metric. The [BPF FIB helper](https://docs.ebpf.io/linux/helper-function/bpf_fib_lookup/) also prepares and returns forwarding information. It used DIRECT, TBID and SKIP_NEIGH in this test. The exact Linux path in the article is unspecified. The direct trie calls the kernel map operation. The JIT version supplies the key and invokes the map from a BPF program. The arrays also run in JIT BPF and use 32-bit tagged cells.

In the guest, uniform probes gave 13.8–22.3× on the P-core and 5.7–8.0× on the E-core. Repeating a 1,000-key block with a 50% hit rate gave 40.5–109.5× and 31.1–59.7× respectively.

### 5. Native kernel cross-check

Linux 7.3.7 ran the same traces in groups of 64. The BPF programs used the kernel test runner in a fresh network namespace. Each method received the same logical sequence and batch size. The user-space methods timed their function calls with a monotonic clock. Both controls and the full set of distributions are in the [detailed tables](results/review/summary64.csv).

| Uniform IPv4 | Scattered 100k | Scattered, dependent | Sampled 100k | Full view |
|---|---:|---:|---:|---:|
| VPP scalar | 8.54 / 21.01 | 74.12 / 72.80 | 5.65 / 15.14 | 7.58 / 22.21 |
| DPDK scalar | 8.50 / 17.55 | 94.55 / 87.54 | 8.57 / 17.39 | 8.54 / 17.42 |
| BPF FIB helper | 105.78 / 140.21 | 106.36 / 139.84 | 97.91 / 120.69 | 158.17 / 205.76 |
| BPF LPM trie | 171.45 / 203.46 | 172.59 / 203.90 | 111.49 / 129.56 | 201.71 / 232.60 |
| BPF hash, original lengths | 218.27 / 363.41 | 219.21 / 362.71 | 217.11 / 363.39 | 481.35 / 975.57 |
| BPF 16-8-8 array | 15.95 / 31.18 | 70.95 / 66.74 | 10.02 / 14.53 | 12.91 / 22.47 |
| BPF 24-8 array | 11.57 / 20.98 | 85.89 / 78.71 | 11.63 / 21.05 | 11.49 / 20.88 |

Dependency resets every 64 keys. The dependent test adds a decoding step to the loop. The kernel test runner and user-space loops use different timers and invocation paths. Each measurement includes its own call overhead.

## Memory accounting

* The [VPP root structure](https://github.com/FDio/vpp/blob/v25.10/src/vnet/ip/ip4_mtrie.h#L59-L73) has 65,536 four-byte leaves and 65,536 one-byte lengths. That gives **256 KiB of leaves + 64 KiB of metadata = 320 KiB** before children. A used child takes 1,344 bytes in this build. The [memory function](https://github.com/FDio/vpp/blob/v25.10/src/vnet/ip/ip4_mtrie.c#L689-L702) starts at the complete structure size. The 256× contrast applies to leaf arrays. Comparing 64 MiB with the whole VPP root gives 204.8×. Neither figure describes all the memory for a VRF.
* The [article’s memory figure](https://haryachyy.wordpress.com/wp-content/uploads/2026/12/route-memory-2.png) explicitly charges DPDK for the first table only. The [DPDK LPM implementation](https://doc.dpdk.org/guides-23.11/prog_guide/lpm_lib.html) also needs extension capacity and a rule database. Neither is included in the root size.
* Linux 7.1.10 [reports](https://github.com/gregkh/linux/blob/v7.1.10/kernel/bpf/lpm_trie.c#L764-L772) the BPF trie’s entry count times the per-node size. Its [internal branches](https://github.com/gregkh/linux/blob/v7.1.10/kernel/bpf/lpm_trie.c#L405-L444) also consume nodes. On the scattered 100k input with four-byte labels, the kernel reported 3,200,000 bytes. The [node audit](results/review/nodes.csv) found 95,796 extra branches. At 32 bytes each, the combined logical node storage is 6,265,472 bytes before allocator overhead. The estimate applies to the kernel and value size tested here.

## Evidence

Each mean includes nine million queries over three seeds with three measured passes each. No completed timing round was removed. The included CSV files contain the public tables and controls. The [recipe](README.md), [trace statistics](results/review/profiles.csv), [long-loop and guest means](results/review/summary.csv), [native 64-key means](results/review/summary64.csv) and [table geometry](results/review/tables.json) document the comparisons.
