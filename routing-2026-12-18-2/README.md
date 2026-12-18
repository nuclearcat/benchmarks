# IPv4 route lookup on Atom, P-cores and E-cores

18 December 2026 · Intel Atom Z3740 and Intel Core i9-12900T · Arithmetic mean nanoseconds per lookup

**On the Atom, the order of VPP and DPDK reversed when the same 100,000 prefix lengths were placed differently.** DPDK took 103.64 ns versus VPP’s 117.43 ns for scattered prefixes. VPP took 56.50 ns versus DPDK’s 101.13 ns for a sample from a real BGP view.

![Mean VPP and DPDK lookup times for two placements of 100,000 prefixes on the Atom, P-core and E-core. Each panel has its own time scale.](results/placement.svg)

This short [companion experiment](../routing-2026-12-18/README.md) uses one x86-64-v2 executable on all three cores. All results here are new measurements. The [methodology](METHODOLOGY.md) gives the workloads, timer boundaries, CPU placement and build commands.

## Conclusions

1. **Route count alone is a poor predictor of lookup cost.** Both 100k tables contain 63,979 /24s and produce about 8% hits. The scattered table splits 50,841 /16s, the BGP sample 18,017. VPP therefore read a child table on 77.48% and 27.61% of queries, respectively. DPDK used a single /24 table read throughout these inputs. Its Atom means differed by 2.51 ns.
2. **Independent keys benefit the cores by different amounts.** For scattered 100k, making each VPP query depend on the preceding result raised mean time by 1.59× on the Atom, 4.32× on the E-core and 9.40× on the P-core. This measures the effect of chaining, including the extra instructions. It cannot identify a single hardware cause.
3. **A single mask makes a hash competitive.** For 1,000 /24s the Atom’s BPF hash took 92.36 ns, versus 240.41 ns for the FIB helper and 285.80 ns for the BPF trie. On scattered 100k, a miss required 16 successive hash probes. The hash averaged 3,573.03 ns. This result applies to the tested longest-prefix algorithm.
4. **An indexed BPF array is worth testing for read-heavy policies.** On the Atom’s full view the 16-bit root with sparse child pages took 152.08 ns for 26.50 MiB of array payload. A dense /24 array took 187.82 ns for 64 MiB. The sparse array was fastest among the five BPF methods for four of the five Atom inputs. On the i9, the dense array led the BPF methods on both 100k inputs and the full view. Updates, rebuilds and concurrent access were outside the experiment.
5. **The lookup ratios depend on the workload and timer.** The four ratios for scattered 100k ranged from 7.51× to 12.28× on the Atom. Applying a single speed factor to packet forwarding would also require the cost of parsing, policy, next-hop and neighbor selection, rewriting and I/O.

## Read the measurements

Only Python 3.11+ and Bash are needed for the saved results.

```bash
cd routing-2026-12-18-2
./run_test.sh compare-100k-all --saved
./run_test.sh compare-100k-all --chain --saved
./run_test.sh all-full-atom --saved
./run_test.sh ipset-1000-all --saved
./run_test.sh --check
```

Omit `--saved` to measure a case after [building the programs](METHODOLOGY.md#reproduce-the-tests). The command `./run_test.sh --list` lists method, table and core names. A running VPP installation is unnecessary.

## Native lookup times

Each cell is the mean of 196,608 lookups, measured in groups of **64 independent keys**. Lower is faster. The VPP and DPDK columns use direct scalar library calls in user space. The remaining five columns use JIT-compiled eBPF. FIB means the IPv4 BPF helper. Trie means `BPF_MAP_TYPE_LPM_TRIE`. The last two columns are BPF array layouts.

| Input | Core | VPP | DPDK | FIB | Trie | Hash | Sparse /16 | Dense /24 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 100 /24s | Atom | 18.16 | 75.20 | 219.60 | 201.52 | 80.21 | 53.44 | 119.81 |
| | P | 5.34 | 6.54 | 48.88 | 42.43 | 17.45 | 9.23 | 11.34 |
| | E | 6.57 | 10.59 | 63.04 | 48.82 | 21.30 | 11.28 | 18.69 |
| 1,000 /24s | Atom | 26.37 | 80.40 | 240.41 | 285.80 | 92.36 | 67.43 | 126.22 |
| | P | 5.59 | 6.52 | 53.73 | 68.62 | 20.54 | 9.53 | 11.34 |
| | E | 7.91 | 11.14 | 71.89 | 78.93 | 25.73 | 11.69 | 18.94 |
| Scattered 100k | Atom | 117.43 | 103.64 | 882.06 | 1,272.71 | 3,573.03 | 204.82 | 196.25 |
| | P | 8.47 | 7.86 | 111.66 | 207.59 | 238.05 | 17.16 | 13.29 |
| | E | 20.76 | 14.20 | 154.04 | 221.35 | 366.91 | 37.77 | 22.18 |
| BGP sample 100k | Atom | 56.50 | 101.13 | 544.96 | 709.03 | 3,558.32 | 91.71 | 194.72 |
| | P | 6.01 | 8.48 | 110.18 | 133.04 | 259.13 | 12.55 | 14.04 |
| | E | 18.00 | 14.61 | 130.73 | 147.77 | 366.63 | 30.51 | 22.81 |
| Full view | Atom | 91.36 | 100.15 | 1,135.20 | 1,466.00 | 3,087.48 | 152.08 | 187.82 |
| | P | 8.54 | 8.89 | 269.15 | 468.79 | 403.97 | 16.35 | 13.37 |
| | E | 22.98 | 13.07 | 300.43 | 432.98 | 695.84 | 32.90 | 21.02 |

The full view has **1,109,764 IPv4 prefixes** from [RIPE RIS RRC20, peer AS20612](https://data.ris.ripe.net/rrc20/2026.12/bview.20261218.0000.gz). The /24-only inputs and full view use 50% hits. Both 100k inputs sample uniform IPv4 addresses, with 8.016% and 8.006% hits. Comparing across those profiles changes both the table and traffic. Each platform used the same address and expected-label sequences per table.

[Means and three individual rounds](results/summary.csv) · [Raw timer totals](results/rounds.csv) · [Trace fingerprints](results/traces.csv) · [Per-method cross-core ratios](results/core_comparison.csv)

## Branch prediction and query order

The [Intel Atom Z3740](https://www.intel.com/content/www/us/en/products/sku/76759/intel-atom-processor-z3740-2m-cache-up-to-1-86-ghz/specifications.html) uses Silvermont. Its integer scheduler can issue work out of order. Memory addresses are generated and operations scheduled in order, while completion can occur out of order. Intel describes up to eight outstanding misses. Branch prediction and the overlap of memory requests are separate mechanisms. See [Intel’s optimization manual, §6.5](https://cdrdv2-public.intel.com/814199/356477-Optimization-Reference-Manual-V2-002.pdf#page=103).

In the original-order [counter pass](results/pmu.csv), the Atom recorded **345.0** branch misses per 1,000 VPP queries on the BGP sample and **297.2** on scattered prefixes. The sample was still faster. The difference in table depth matters when interpreting branch counters.

A separate paired test kept the same addresses in each batch and grouped terminal /16 entries before those requiring a child read. DPDK received the same permutations. Grouping cost was excluded.

![On the Atom, grouping reduces VPP mispredictions and lookup time. DPDK time changes by under 0.4 ns in both cases.](results/branch-order.svg)

On the BGP sample, grouping reduced the VPP mean from 56.52 to 35.23 ns. The DPDK mean moved from 102.16 to 102.11 ns. The experiment measures sensitivity to order. It also changes the sequence of memory accesses and does not establish a per-misprediction penalty or the net benefit of sorting packets. These are repeated traces with their own warm-up, separate from the main timing table.

[Paired measurements](results/order_paired.csv) · [All cores and observed ranges](results/order_summary.csv) · [VPP and DPDK assembly](fib-config/results/asm/portable/v2.asm)

## How the ratios compare with 45–70×

[How VPP Finds a Route](https://haryachyy.wordpress.com/2026/12/14/how-vpp-finds-a-route/) reports 45–70× for 100,000 routes on an AMD EPYC 7742. The first line below uses [the published times](../routing-2026-12-18/VPP_REVIEW.md#results-for-100000-prefixes). The other lines use our scattered 100k table. Each factor is the first method’s mean divided by the second’s. Hardware, route generation and timing boundaries differ from the article.

| Scattered 100k comparison | FIB / VPP | Trie / VPP | FIB / DPDK | Trie / DPDK |
|---|---:|---:|---:|---:|
| Published 100k | 53.6× | 44.7× | 70.2× | 58.6× |
| Atom, independent | 7.51× | 10.84× | 8.51× | 12.28× |
| Atom, chained | 4.77× | 6.85× | 4.74× | 6.81× |
| P-core, independent | 13.19× | 24.51× | 14.21× | 26.42× |
| P-core, chained | 1.37× | 2.34× | 1.15× | 1.98× |
| E-core, independent | 7.42× | 10.66× | 10.85× | 15.59× |
| E-core, chained | 1.73× | 2.42× | 1.54× | 2.16× |

An independent batch models several ready destinations. A chain requires each previous result to decode the next key. On scattered 100k the P-core VPP mean rose from 8.47 to 79.56 ns, while the Atom rose from 117.43 to 186.46 ns. A single packet path can include dependent stages even when different packets overlap. Neither measurement gives end-to-end packet latency.

[All four ratios by workload](results/ratios.csv) · [Effect of chaining by method](results/dependency.csv) · [Longer i9 study](../routing-2026-12-18/VPP_REVIEW.md)

## Linux ipset

These are Linux `hash:net` means in ns per lookup from **User-Mode Linux 7.3.4**, one identical guest binary on all three cores. Its timer spans 4,096 in-kernel lookups. Host scheduling delays are included. Keep this comparison separate from the native 64-key measurements.

| Input | Atom | P-core | E-core |
|---|---:|---:|---:|
| 100 /24s | 160.17 | 32.65 | 45.57 |
| 1,000 /24s | 176.52 | 42.17 | 56.76 |
| Scattered 100k | 3,219.82 | 453.55 | 570.99 |
| BGP sample 100k | 3,219.40 | 455.31 | 570.99 |
| Full view | 2,856.48 | 781.71 | 815.24 |

The Atom’s KVM guest stopped during kernel initialization. No Atom KVM time was recorded. The separate i9 KVM checks appear as `guest` in [summary.csv](results/summary.csv). [Details of both environments](METHODOLOGY.md#linux-ipset) explain their different timers.

## Do IPv6 and Netfilter affect IPv4 FIB lookup?

Both native systems supported IPv6 and Netfilter. The benchmark uses an explicit IPv4 table and single-path routes. Firewall traversal, connection tracking and IPv6 route lookup are outside the timer.

In [four Atom kernel builds](fib-config/README.md), the 1,528-byte `fib_table_lookup()` body and its relocations were identical. Related functions and structure offsets changed. On an i9 P-core, 48 controlled guest boots produced direct FIB means of **72.02 vs 72.04 ns** for scattered 100k and **125.61 vs 127.12 ns** for the full view with both options off versus both on. The [paired boot results](fib-config/results/changes.csv) show variation and no uniform penalty across inputs. The measurements do not quantify the cost of applying firewall rules to real packets.
