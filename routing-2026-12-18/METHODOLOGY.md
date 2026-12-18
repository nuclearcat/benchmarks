# IPv4 lookup benchmark methodology

**One lookup takes one IPv4 address and returns a 32-bit label.** The longest matching prefix supplies the label. Zero means a miss. The benchmark reports the mean time for this operation in nanoseconds, including the result store. It measures lookups in a populated, read-only table. It excludes route installation, live updates and packet forwarding.

[Lookup result](#what-the-lookup-returns) · [Execution modes](#what-runs-where) · [VPP and DPDK](#vpp-and-dpdk) · [Linux FIB, ipset and nftables](#linux-fib-ipset-and-nftables) · [BPF maps](#bpf-tries-hashes-and-arrays) · [Inputs](#input-tables-and-probes) · [Timing](#timing-and-validation)

## What the lookup returns

The [article’s diagram](https://haryachyy.wordpress.com/wp-content/uploads/2026/12/route-longest-match.png) calls the winning result “port 4”. In the [four-route test](bench/review/inputs.h), `10.1.5.7` matches the /32 and returns label `4`. For a single-path example, **next-hop ID** is more precise. Several next hops can share one outgoing interface and require different destination MAC addresses.

In [VPP 25.10](https://github.com/FDio/vpp/blob/v25.10/src/vnet/ip/ip4_forward.h#L327-L355), the IPv4 mtrie returns a **load-balance object index**, even for a single path. VPP uses that object to select a path. For a resolved Ethernet next hop, the [adjacency](https://docs.fd.io/vpp/23.10/developer/corefeatures/fib/dataplane.html) supplies the outgoing interface and link-layer rewrite. These steps can use pre-resolved state without a second longest-prefix search.

Before timing, the [benchmark adapter](bench/review/vpp.c) populates the mtrie leaves with test labels in place of object indexes. **The VPP timer includes the lookup and result store.** It excludes load-balance object access, ECMP selection, adjacency access and packet rewriting.

## Running VPP without installing VPP

The benchmark compiles the original VPP 25.10 IPv4 lookup functions into a standalone executable. The project supplies the loader, input addresses and timer. The program needs no VPP daemon, `vppctl`, network interface or DPDK service. The same approach runs the DPDK 23.11 lookup functions without initializing its Environment Abstraction Layer (EAL).

Run these commands from the directory containing [run_test.sh](run_test.sh). Replace `cpu0` with an allowed logical CPU if necessary.

```bash
./run_test.sh vpp-100-cpu0 --local --quick
./run_test.sh dpdk-100-cpu0 --local --quick
./run_test.sh compare-100k-both --saved
```

The first two commands build and run one measured pass on a synthetic table. The third reads the recorded four-method comparison offline. For a full local run on 100,000 scattered prefixes, use `./run_test.sh vpp-100k-cpu0 --local` with `data/full.txt` available. See the [run instructions](README.md) for inputs and dependencies.

## What runs where

The [case definitions](bench/cases.py) map `METHOD-TABLE-CORE` to a driver. `--mode` selects its execution path. The same method can have different calling conventions and timers in different modes.

| Mode | Code that runs | Timed group | Reported time |
|---|---|---:|---|
| `native` | [Host driver](bench/review/matched.cpp) calling user-space functions or a JIT-compiled BPF program | 64 | Elapsed time for user-space functions or duration reported by the BPF test runner |
| `direct` | [User-space driver](bench/review/review.cpp) calling scalar or four-address functions in a loop | 1,000,000 | Elapsed time |
| `thp` | Same direct loop with transparent huge pages requested for eligible table regions | 1,000,000 | Elapsed time |
| `guest` | [Comparison driver](bench/review/review.cpp) inside KVM with user-space functions and [kernel calls](bench/routebench.c) | Up to 4,096 | Elapsed time for both paths |
| `linux` | [Linux driver](bench/guest.cpp) using the guest kernel for ipset, FIB and BPF | 4,096 | Active time |
| `nft` | [nftables driver](bench/nft.h) in a separate guest kernel build with nf_tables enabled | 4,096 | Active time |

**Build machine.** The launcher uses Bash and Python 3.11+. `--saved` reads CSVs without compiling, connecting to a host or starting a VM. For new runs, [build_named.sh](bench/build_named.sh) builds the selected static C++20 driver. On a clean build the shared `native`, `direct`, `thp` and `guest` drivers use both VPP and DPDK objects, even for one selected method. [sources.sh](bench/review/sources.sh) downloads missing release archives and verifies their SHA-256 digests. [build.sh](bench/review/build.sh) generates headers and compiles the adapters. The recorded builds used Clang 18.1.8 for the adapters and GCC 15.2.0 for these drivers, with `-O3 -march=x86-64-v3`. The separate Linux and nftables drivers use `-O2`.

**Execution machine.** The [launcher](bench/run_test.py) packages the driver and selected input for a local or SSH run. The target needs x86-64 Linux, Python 3, `taskset` and a CPU compatible with the built driver. The [worker](bench/worker.py) pins execution to one logical CPU with `taskset`. `cpuN` selects that CPU explicitly. `pcore` and `ecore` require matching Linux CPU masks. `both` runs them sequentially. The recorded Intel Core i9-12900T trials used CPU 8 for P and CPU 20 for E under Linux 7.3.7. Frequency was allowed to vary.

* User-space VPP and DPDK runs need no BPF privileges. Native BPF cases require permission to create maps and load programs. The native FIB helper additionally creates and checks a private network namespace with loopback only. Routes and forwarding settings stay inside that namespace.
* KVM modes require a guest image, QEMU, static BusyBox and cpio on the build machine, and access to `/dev/kvm` on the target. [kernel.sh](bench/kernel.sh) builds the image for `guest` and `linux`. Use `bench/kernel.sh --nft` for `nft`. The Linux 7.1.10 guest uses one pinned virtual CPU, 4 GiB RAM, no disk and no network device. A built-in driver exposes `/dev/routebench` inside that guest. The loaders use netlink and BPF system calls directly. No host `ipset`, `nft` or `bpftool` command is required.
* `--mode direct --pmu` and `--mode thp` require access to the tested Intel performance counters. [perf.h](bench/review/perf.h) counts user-mode events on the calling thread. The recorded direct rows use `pmu`. A new `direct` run defaults to counters off. Huge-page requests use `madvise` on complete 2 MiB regions. [Page observations](results/review/pages.csv) record process-wide anonymous huge-page totals.

## Method reference

The first column gives the runner name. The second gives the identifier in the original measurement CSVs. New named summaries use the runner name. Use `./run_test.sh --list` for combinations supported by each mode. The runner treats underscores in case names as hyphens, so `lpm_trie-1000-pcore` and `lpm-trie-1000-pcore` select the same test.

### VPP and DPDK

Scalar tests default to `native` and also support `direct`, `thp` and `guest`. The x4 tests default to `direct` and also support `thp`. For a scalar versus x4 comparison, select `--mode direct` for both.

| Method | Recorded name | Timed operation |
|---|---|---|
| `vpp` | `vpp`, `vpp_batch` | [VPP scalar adapter](bench/review/vpp.c) calls `ip4_fib_forwarding_lookup()` on the 16-8-8 mtrie. The first 16 bits select a root entry. More-specific prefixes may require one or two further byte-indexed reads. |
| `vpp4` | `vpp4` | `ip4_fib_forwarding_lookup_x4()` processes four independent addresses per call. |
| `dpdk` | `dpdk`, `dpdk_batch` | [DPDK scalar adapter](bench/review/dpdk.c) calls `rte_lpm_lookup()` on DIR-24-8. The first 24 bits select a root entry. A split entry requires a further lookup using the last byte. |
| `dpdk4` | `dpdk4` | `rte_lpm_lookupx4()` processes four independent addresses per call. |

The adapters populate the lookup structures offline, applying shorter prefixes first. Each new child table inherits its parent's result before more-specific entries override it. Inputs are prepared in network byte order for VPP and host byte order for DPDK. The clock excludes this conversion, control-plane databases and the packet graph. The x4 denominator counts addresses. The named `guest` comparison uses the two `_batch` rows, which match the guest kernel's group size. The full guest suite also records long user-space loops.

### Linux FIB, ipset and nftables

The runner name `fib` (alias `bpf-fib`) defaults to `native` and also supports `guest` and `linux`. The direct kernel call `fib-direct` (alias `linux-fib`) defaults to `linux` and also supports `guest`. ipset uses `linux`. The nftables methods use `nft`.

To compare the two FIB calls with identical probes, group sizes and timing rules, select the same mode explicitly.

```bash
./run_test.sh fib-100k-pcore --mode guest --saved
./run_test.sh fib-direct-100k-pcore --mode guest --saved
```

| Method | Recorded name | Timed operation |
|---|---|---|
| `fib` | `jit_fib` | A [BPF program](bench/bpf.h) builds a request, calls `bpf_fib_lookup()` with `DIRECT`, `TBID` and `SKIP_NEIGH`, and returns `rt_metric` on success. |
| `fib-direct` | `fib` | The [guest kernel loop](bench/routebench.c) sets the destination, calls `fib_table_lookup()` on a preselected table with `FIB_LOOKUP_NOREF`, and reads the route priority. |
| `ipset` | `ipset` | Write the address into the source field of a prepared IPv4 packet buffer, call `ip_set_test()` on `hash:net` with mark mapping enabled, and read the matched mark. |
| `nft-hash` | `nft_hash` | Mask and probe one sized exact map per expanded prefix length, longest first. The guest verifies the `hash_fast` backend. |
| `nft-auto` | `nft_auto` | Perform the same probes with no requested capacity. The guest verifies the `rhash` backend. |
| `nft-interval` | `nft_interval` | Search one red-black tree of disjoint ranges. Construction resolves overlaps and merges adjacent ranges with equal labels before timing. |

The [netlink loader](bench/netlink.h) installs single-path unicast routes via loopback and stores the expected label as the metric. Both FIB paths skip policy rule traversal and neighbor resolution. The helper also prepares forwarding information. The ipset test uses revision 7 with `skbinfo`. The [nftables timer](bench/rb_nft.h) includes `nft_set_do_lookup()`, any retries and the value read. Firewall rule traversal and applying a mark to a live packet are outside these timers.

### BPF tries, hashes and arrays

The 32-bit array, trie and original hash programs default to `native` and also support `guest` and `linux`. The raw map calls default to `linux` and also support `guest`. The runner uses `linux` for the compact arrays and expanded hash.

| Method | Recorded name | Timed operation |
|---|---|---|
| `lpm` | `jit_lpm` | Query a `BPF_MAP_TYPE_LPM_TRIE` with a search length of 32 and the network-order address. The kernel returns the longest match. |
| `hash` | `jit_hash` | Probe a `BPF_MAP_TYPE_HASH` at the original prefix lengths, longest first. Stop on the first hit. A single length uses a four-byte masked address. Multiple lengths use an eight-byte length and address key. |
| `hash-expanded` | `jit_expanded` | Probe one exact hash after expanding prefixes to /16, /24 or /32. Only populated lengths are tried, in descending order. |
| `raw-lpm` | `raw_lpm` | The guest kernel calls the trie map's `map_lookup_elem` operation directly from C. |
| `raw-hash` | `raw_hash` | The guest kernel calls the hash map operation directly, looping over the original lengths if needed. |
| `sparse` | `jit_dir16` | Index the root with 16 address bits, then use up to two more bytes to follow child pages in a BPF array with 32-bit cells. |
| `sparse16` | `jit_dir16_u16` | Same 16-8-8 layout with 16-bit cells. |
| `dir24` | `jit_dir24` | Index the root with 24 address bits and use the final byte for a child page when needed. Cells are 32 bits. |
| `dir24-16` | `jit_dir24_u16` | Same 24-8 layout with 16-bit cells. |

[Program and map construction](bench/bpf.h) happens before timing. The trie uses `BPF_F_NO_PREALLOC`. Hash capacity is the smallest power of two at least 1.5 times the key count. The JIT hash program emits a probe for each distinct length. [Prefix expansion](bench/routes.h) replaces each prefix with all covered keys at the next supported length, keeping the most specific original label on collisions. This trades more stored keys for fewer probes.

The custom array methods use `BPF_MAP_TYPE_ARRAY` with 256 cells per page. A cell holds a label or a tagged child index. A 16-bit cell has 15 payload bits. The scattered 100k table needs 50,841 child pages below its /16 root, exceeding the 32,768 possible indexes. The runner excludes `sparse16` for that table. The 32-bit `sparse` method remains available.

The full suites include additional comparisons outside the named method list. `raw_expanded` uses the direct kernel hash operation on expanded keys. `jit_split` uses one four-byte-key BPF hash per expanded length when multiple lengths are present. The nftables suite also reruns the JIT trie and hash baselines in its own kernel build. The `copy` and `memcpy` controls copy input keys. `jit_empty` passes each key through a BPF program. No control time is subtracted.

Other accepted aliases are `lpm-trie`, `trie` and `bpf-lpm` for `lpm`, `bpf-hash` for `hash`, `dir16` for `sparse`, `nft` for `nft-hash`, and `article` for `compare`.

## Input tables and probes

| Table | Construction | Default profile |
|---|---|---|
| `4` | Four nested /8, /16, /24 and /32 routes inside 10/8 | Uniform |
| `100`, `1000` | Distinct pseudo-random unicast /24s, seed 6122026. The first 100 form a subset of the 1,000. | Mixed |
| `100k` | Sample 100,000 prefixes from the full view, then redraw aligned networks at the same lengths, rejecting duplicates. | Uniform |
| `real100k` | Keep the original networks from the same sample without replacement, layout seed 20261214. | Uniform |
| `full` | 1,109,764 unique IPv4 prefixes from one RIPE RIS RRC20 peer, AS20612, at 2026-12-18 00:00 UTC. | Mixed |

The [RIB extractor](bench/extract_rib.py) selects the peer with the largest IPv4 unicast view. The [100k generator](bench/review/inputs.h) fixes the layout across query seeds. All three BGP-derived cases need `data/full.txt`. Prefixes come from the RIB or the stated transformation. Forwarding labels are synthetic.

* `hit` chooses a prefix uniformly, then an address within it. A more-specific prefix can still win. `miss` rejects matching addresses. `mixed` shuffles equal counts of hits and misses.
* `uniform` allows the hit rate to emerge from address coverage. [Comparison probes](bench/review/traffic.h) sample the entire IPv4 space, recorded as `uniform32`. The [Linux and nftables generator](bench/routes.h) filters selected special-use ranges for uniform probes and misses.
* `hot` repeats one shuffled 50% mix per round. The block contains 1,000 addresses for the comparison driver and 1,024 for Linux and nftables. The named native driver supports `uniform`, `hit` and `mixed`.
* The separate `sweep` experiment in the full direct suite holds the four routes fixed, rejects hits and varies the address window to change the portion of DPDK's root table accessed.

## Timing and validation

The default comparison uses independent keys already available at the start of each group. With `--chain`, each result decodes the next address using XOR. The decoded sequence is identical to the independent sequence. Decoding is timed. The chain resets every 64 keys in native mode and once per million-key loop in scalar direct and THP modes. See [what this means for forwarding](INTERPRETATION.md).

| Named modes | Seeds | Measured rounds per seed | Queries per round | Queries per mean |
|---|---|---:|---:|---:|
| Native, direct, THP, guest | 2026121822–2026121824 | 3 | 1,000,000 | 9,000,000 |
| Linux, nftables | 2026121802–2026121804 | 10 | 262,144 | 7,864,320 |

Each seed starts a fresh process or guest. Round zero warms the workload and is excluded. Before each measured method the comparison drivers warm 128,000 keys. The [Linux and nftables workload](bench/workload.h) warms 16,384 keys, or 131,072 for the full view. Method order is shuffled within a profile. A named test times only the selected methods. Setup can still allocate tables for other methods, so process memory includes more than the selected structure. `--quick` reduces the test to one seed and one measured round.

* **User space.** `CLOCK_MONOTONIC_RAW` brackets the lookup loop. Copies into and out of grouped buffers are outside the timer. A million-key guest comparison uses 244 full groups of 4,096 and one of 576.
* **Native BPF.** [The host runner](bench/run_native.h) writes a private input array, invokes `BPF_PROG_TEST_RUN` once per group and reads back the outputs. The reported duration covers the program's vector access, 64 subprogram calls and result stores. Preparation, outer system-call overhead and validation stay outside that duration.
* **Guest kernel.** [The guest runner](bench/run_guest.h) submits a group by ioctl. The kernel resolves handles and copies inputs before timing the loop with `ktime_get_ns()` on the KVM clock. Each JIT lookup runs one unattached `SCHED_CLS` program with a pre-parsed address in the packet buffer's mark field.

**Elapsed mean** equals total measured nanoseconds divided by total measured lookups. **Active mean** deducts KVM-reported time when the virtual CPU was descheduled, capped at each group's elapsed duration, before division. The `guest` comparison uses elapsed means for both paths. The `linux` and `nft` modes use active means. No completed rounds are trimmed.

The [interval reference](bench/routes.h) resolves overlapping prefixes independently of the timed lookup functions. Drivers check addresses on either side of interval boundaries and compare every timed result with the expected label. The [result validator](bench/presentation.py) checks successful completion, round counts, hit counts and, for the comparison drivers, the recorded [address and label fingerprints](results/review/traces.csv) when supplied.

`compare` selects VPP, DPDK, the BPF FIB helper and the BPF trie. Each [time ratio](results/review/ratios.csv) divides a helper or trie mean by a VPP or DPDK mean with matching data, profile, dependency pattern, mode and core. The range spans four pairs. It gives no confidence interval or end-to-end speedup. `all` selects all compatible methods within one mode. The [64-key means](results/review/summary64.csv) and [long-loop and guest means](results/review/summary.csv) retain separate rows for each core. A `_chain` suffix denotes a dependent measurement.

New runs write parameters, CPU selection, per-seed logs and summaries under `runs/`. The original measurements stay under `results/`. Queueing, NIC I/O, the forwarding graph, packet parsing, NAT and connection tracking are outside the benchmark. A per-result mean cannot establish packet latency percentiles or sustained packet rate.
