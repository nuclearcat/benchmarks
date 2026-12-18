# From lookup measurements to packet forwarding

See the [methodology](METHODOLOGY.md) for each implementation, the input tables and the timing boundaries. The examples here show how those measurements relate to packets.

## What “native, 64 independent” means

**Native** means the program ran on the physical host under Linux 7.3.7. Each run used one logical CPU. The P-core and E-core ran separately. In the KVM experiment, Linux 7.1.10 ran on a single virtual CPU pinned to one physical core.

**64** is the number of IPv4 addresses per timed group on that one CPU. Each VPP and DPDK group uses one call into a scalar loop. Each BPF group uses one kernel test invocation. The benchmark divides the sum of the timed durations by the total number of lookups. A reported mean covers 9,000,000 addresses in 140,625 groups, across three seeds.

**Independent** means all 64 input addresses are ready before timing begins. The processor can start a later lookup while a preceding load waits for data. The mean measures time per result for a stream of independent questions.

**Dependent** means the first address is ready and the other 63 require the preceding result. Before timing, the generator encodes each subsequent address with the preceding expected label. During timing, the actual result decodes that address by XOR. Both tests resolve the same addresses in the same order. A new chain starts after every 64 keys. The dependent result includes the decoding instructions. It measures sensitivity to serialization, including in cases where the original queries are unrelated.

## Example on one P-core

These are mean nanoseconds per lookup for the same uniform IPv4 probes over 100,000 scattered prefixes. The hit rate was 7.99%. The [per-method results](results/review/summary64.csv) include variation across the three seeds.

| Method | Independent | Dependent |
|---|---:|---:|
| VPP scalar | 8.54 | 74.12 |
| DPDK scalar | 8.50 | 94.55 |
| Linux FIB helper via BPF | 105.78 | 106.36 |
| BPF LPM trie | 171.45 | 172.59 |
| BPF DIR-24 array | 11.57 | 85.89 |

Across the four comparisons of the FIB helper and trie with VPP and DPDK, the ratios were **12.4–20.2× independent** and **1.1–2.3× dependent**. The numerator and denominator in each ratio use the same dependency pattern. The [comparison report](VPP_REVIEW.md) gives all four ratios and the published reference results.

For VPP, 64 × 8.54 ns gives about **547 ns per independent group** on average. The first result need not be ready after 8.54 ns. The dependent group took about **4,744 ns** on average. This comparison measures the effect of requiring the preceding answer before starting each subsequent lookup.

Read both sets of recorded means without starting a new test.

```bash
./run_test.sh compare-100k-both --saved
./run_test.sh compare-100k-both --saved --chain
```

## Interpreting a forwarding workload

* **Packets with their own destination addresses.** When several packets are available together, lookups can overlap. Independent throughput is relevant to this part of the workload. A batch of 64 here describes the test harness. A real packet-processing loop may use a different batch size.
* **A lookup keyed by a prior result.** A first lookup may identify a table or next-hop object needed for a second lookup. That dependency limits overlap within one packet. The dependent test isolates this constraint with an artificial chain. It does not simulate an entire recursive forwarding path. Other packets can still be processed concurrently.
* **Low traffic or a single packet.** Neither column measures arrival-to-departure time. A single isolated lookup also has different cache and execution conditions from a warmed chain. Per-packet latency and tail percentiles require separate measurements.

### How repeated destinations change the comparison

Two independent workloads used the same scattered 100,000-prefix table and **50% hits** on the P-core. Both ran in the Linux 7.1.10 guest with groups of up to 4,096 keys. The first generated one million probes per measured round. The second repeated a shuffled block of 1,000 probes. All entries are mean ns per lookup except the last column.

| Probe sequence | VPP | DPDK | FIB via BPF | BPF trie | Four time ratios |
|---|---:|---:|---:|---:|---:|
| Fresh shuffled mix | 6.52 | 5.87 | 90.08 | 168.77 | 13.8–28.8× |
| Repeated 1,000-key block | 1.23 | 1.17 | 49.78 | 128.22 | 40.5–109.5× |

The two workloads had equal hit rates and different address reuse. A traffic trace would be needed to quantify reuse for a particular router. Both rows come from the [guest measurements](results/review/ratios.csv).

```bash
./run_test.sh compare-100k-pcore --mode guest --profile mixed --saved
./run_test.sh compare-100k-pcore --mode guest --profile hot --saved
```

### Translating a mean into CPU time

For one lookup per packet, the estimated fraction of a core at a given packet rate is the rate in packets per second multiplied by mean nanoseconds per lookup, divided by one billion. At 10 million lookups per second, the observed 8.54 ns would correspond to 85.4 milliseconds of lookup work per second, or 8.54% of one core, if the measured throughput held under load. The experiment did not measure packet rate.

The timers exclude input generation, oracle verification and device I/O. They omit the complete packet graph, firewall traversal, queueing, PPPoE processing, NAT and connection tracking. Other packet processing can change cache residency, frequency and available overlap.

### What an end-to-end comparison would measure

A forwarding test would send the same timestamped packet stream through each complete configuration on a dedicated test path. Report offered and forwarded packets per second, loss, CPU usage, median and tail latency at each offered load. Record packet size, flow popularity, hit rate, lookup depth, core affinity, clock policy, burst size, NUMA placement and whether routes are changing. Keep forwarding semantics, next-hop resolution and packet processing consistent. No such packet-rate or latency measurements are included here.
