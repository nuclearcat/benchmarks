# How the lookup tests work

[Results and conclusions](README.md) · [Kernel configuration experiment](fib-config/README.md) · [First study](../routing-2026-12-18/METHODOLOGY.md)

## Scope

The input is an already parsed IPv4 address. The output is a 32-bit label for the longest matching prefix, or zero on a miss. Each implementation receives the same ordered queries and expected labels for a given dataset and round. A route table, a stream of destinations and a timer together define the measurement.

In VPP the leaf represents a load-balance object index. A real router can still choose a next hop, resolve a neighbor and rewrite the packet. A physical port alone cannot represent that decision. The offline loader substitutes the test label for the index. DPDK returns its next-hop field. Linux uses the route priority and ipset uses the stored mark. The benchmark ends at the returned label.

No packet reaches a wire. Packet parsing, ACLs, firewall hooks, neighbor discovery, rewriting, output queues and NIC I/O are outside the measurement. Installation and validation are also outside each timer. Update performance, memory reclamation under updates and multicore scaling are unmeasured.

## Platforms

| Label | Processor | Logical CPU | Shared L2 as reported by Linux | Host Linux | Scaling driver and governor |
|---|---|---:|---|---|---|
| Atom | Intel Atom Z3740, Silvermont | 3 | 1,024 KiB across CPUs 2–3 | 7.3.4-t100ta | intel_cpufreq, ondemand |
| P | Intel Core i9-12900T, P-core | 8 | 1,280 KiB across threads 8–9 | 7.3.7 | intel_pstate, powersave |
| E | Intel Core i9-12900T, E-core | 20 | 2,048 KiB across CPUs 20–23 | 7.3.7 | intel_pstate, powersave |

The i9 reports a shared 30,720 KiB L3. The Atom reports two CPUs sharing the selected L2 and no L3. The hybrid PMU names identify the i9 core classes. The Atom has its own Silvermont PMU. See the [Atom](results/raw/atom-system.log), [P-core](results/raw/pcore-system.log) and [E-core](results/raw/ecore-system.log) captures from [probe.sh](bench/probe.sh).

Each test used a single pinned CPU. Frequency scaling remained active. The native logs include frequency samples at round boundaries, resource usage and free memory. They do not establish a sustained clock or an idle sibling. Machine-to-machine differences include CPU, memory, active frequency and kernel build. No earlier i9 timing was substituted for a run of the portable binary.

The six native jobs took 47.17 s on the Atom, 6.99 s on P and 10.60 s on E, including setup. The full-view FIB ran in a separate process to reduce peak memory. The Atom’s additional UML job took 9.99 s. These are sums of [job durations](results/jobs.csv), excluding transfers, build time, counter diagnostics and boot diagnostics.

## Datasets and queries

| Shell name | Recorded name | Prefixes | Queries | Hits in 196,608 timed keys |
|---|---|---:|---|---:|
| `100` | p100 | 100 distinct /24s | Mixed | 98,304 |
| `1000` | p1000 | 1,000 distinct /24s | Mixed | 98,304 |
| `100k` | scatter100k | 100,000 | Uniform IPv4 | 15,760 |
| `real100k` | real100k | 100,000 | Uniform IPv4 | 15,741 |
| `full` | full | 1,109,764 | Mixed | 98,304 |

* The [small-set generator](../routing-2026-12-18/bench/routes.h) draws unique eligible /24s with MT19937 seed 6122026.
* The [RIB extractor](../routing-2026-12-18/bench/extract_rib.py) selects one peer, AS20612, from the [RRC20 snapshot at 00:00 UTC on 18 December 2026](https://data.ris.ripe.net/rrc20/2026.12/bview.20261218.0000.gz). This full IPv4 view is specific to that peer and time. Its longest prefix is /24. Route labels are synthetic.
* The [100k generator](../routing-2026-12-18/bench/review/inputs.h) samples that view without replacement using seed 20261214. The scattered set redraws network bits at the same prefix lengths, rejects duplicate prefixes and keeps the exact length histogram. The tables contain 16 lengths each. The full view contains 17.
* A mixed hit chooses a prefix uniformly and a host within it. Overlapping routes can return a more-specific label. A miss rejects random IPv4 addresses until one falls outside coverage. The generator shuffles equal counts of both. Uniform IPv4 draws all 32 bits without conditioning on the result. The two 100k draws have separate dataset seeds. The same-table comparisons across methods and cores share exact traces. The two table placements are matched in distribution, with different individual queries.
* The [query generator](../routing-2026-12-18/bench/review/traffic.h) seeds MT19937 from 2026121822, stable dataset and profile IDs, and the round. Each round draws 65,536 keys followed by 16,384 warm-up keys. Each method processes the warm-up first. Round zero runs in full and contributes no timed data. Method order is shuffled in each native round.
* An independent interval oracle supplies expected labels. The boundary preflight checks 402 and 4,000 keys for the small inputs and 4,096 evenly spaced boundary keys for each larger one. Every timed result is checked. The [15 fingerprints](results/traces.csv) cover ordered address/label pairs. They detect mismatched workloads. They are separate from the SHA-256 file checks.

## Timers and methods

Each primary mean is total measured nanoseconds divided by total keys, without subtracting an empty-loop estimate. Each timed round has 1,024 groups of 64 or 16 groups of 4,096. The [summary](results/summary.csv) lists each round and the aggregate. The [raw totals](results/rounds.csv) retain the worst observed batch and any guest steal time. Three short rounds with one layout describe the observed samples. They do not characterize a latency distribution.

| Command | Measured work |
|---|---|
| `vpp` | [FD.io VPP v25.10](../routing-2026-12-18/bench/review/vpp.c) inline IPv4 16-8-8 mtrie lookup. Root and child arrays are filled offline, propagating parent results. A terminal /16 entry stops the lookup. |
| `dpdk` | [DPDK 23.11](../routing-2026-12-18/bench/review/dpdk.c) scalar `rte_lpm_lookup()` on an offline DIR-24-8 table. The /24 root has 2²⁴ four-byte entries. The current inputs never require a /32 extension. |
| `fib` | JIT-compiled SCHED_CLS program calling `bpf_fib_lookup()` with IPv4, `DIRECT`, `TBID` and `SKIP_NEIGH`. One single-path unicast route per prefix, explicit test table on private loopback, forwarding enabled for that loopback. The helper looks up the device and table and returns `rt_metric` on success. It performs more work than a call to `fib_table_lookup()` with a preselected table. |
| `lpm` or `lpm-trie` | One `BPF_MAP_TYPE_LPM_TRIE` lookup with a /32 IPv4 query and an eight-byte key. The map is created with `BPF_F_NO_PREALLOC`. |
| `hash` | One `BPF_MAP_TYPE_HASH` with an unrolled descending-length search. For /24-only tables one masked address is sufficient. Mixed tables include length in the key and stop on the first hit. All present lengths are tried on a miss. |
| `sparse` | BPF array of 1,024-byte pages, 256 four-byte entries per page. A /16 root entry either contains a label or points to a child page for the next octet. Child entries inherit the parent's fallback label. |
| `dir24` | Same BPF page format with a /24 root. All tested prefixes fit at that level. Array payload is 64 MiB. |
| `ipset` | Linux `ip_set_test()` on a `hash:net` set with `skbinfo`, in a dedicated UML kernel. See below for the separate KVM check. |

The [native driver](../routing-2026-12-18/bench/review/matched.cpp) receives the [short-run changes](bench/native.patch). VPP and DPDK use scalar loops, one timed call per 64 keys. The interval between two `CLOCK_MONOTONIC_RAW` reads includes loop work and result writes. Addresses are presented in each library’s expected byte order. The experiment does not run a VPP worker, DPDK EAL or an installed routing daemon. The [build](bench/build.sh) uses Clang 18 for both C adapters and GCC 15.2 for the C++ driver, with `-O3 -march=x86-64-v2`. Table allocations of 2 MiB or more have 2 MiB alignment. No huge-page advice was requested.

The [BPF generator](../routing-2026-12-18/bench/bpf.h) emits a specialized subprogram and 64 calls per invocation. The [runner](../routing-2026-12-18/bench/run_native.h) records the kernel’s `BPF_PROG_TEST_RUN` duration with repeat one. Input transfer, result retrieval and validation occur outside that duration. Program dispatch, input-vector access, lookups and writes inside the program are included. A positive JIT size is required. No program is attached to an interface. The results include separate `memcpy` and `jit_empty` controls. The two timer boundaries differ, so cross-method ratios compare complete timed paths.

The FIB process calls `unshare(CLONE_NEWNET)`, checks a new namespace inode, and [checks the interfaces](bench/short.h) before configuring loopback. A down, unaddressed SIT fallback is allowed on kernels that create one. All table writes and loopback forwarding changes stay inside the new namespace. The other jobs create no FIB routes.

## Independence and branch counters

With independent destinations all 64 keys are ready. Dividing by 64 gives time per result at the achieved throughput. A chain leaves the first address unchanged and XOR-encodes the other 63 using preceding expected labels. At runtime the previous **actual** result decodes the next address. The resulting sequence matches the independent case. The C adapters use `token(label)` and BPF uses the label directly. Each group starts a new chain. Decode work, cache state and instruction scheduling all contribute to the timing. The [first study’s interpretation guide](../routing-2026-12-18/INTERPRETATION.md) discusses packet processing.

[branches.cpp](bench/branches.cpp) measures user-space library loops in a separate diagnostic, with the same three address streams per 100k dataset. [pmu.sh](bench/pmu.sh) checks the advertised raw events for the pinned core. One user-thread event group counts retired branches and misses (C4 and C5). A second sweep counts cycles and instructions (3C and C0). Kernel, hypervisor and guest execution are excluded. Each group must run for its entire enabled interval. The [counter totals](results/pmu_rounds.csv) include the loop, calls and returns. They cannot attribute misses to a particular instruction. Cycles and nanoseconds come from different passes.

[order.cpp](bench/order.cpp) uses the same independent library functions. For each 64-key group it stably partitions by whether the first 16 bits have any more-specific route. All terminal keys come first. The keys, labels, membership of each batch and per-class order are preserved. DPDK receives the identical permutation. After an untimed replay of each full trace, the two orders alternate as ABBA or BAAB. Each replay has a 16,384-key warm-up, a 64-key timing loop and a separate whole-trace branch count. Six timed replays per condition give 393,216 queries. Keys repeat, so the numbers belong to this diagnostic alone. The [observed ranges](results/order_summary.csv) include a wide P-core spread, particularly on the first step of each round. No step was discarded.

In [the portable assembly](fib-config/results/asm/portable/v2.asm), `vpp_scalar` tests the terminal bit at +0x3b and branches at +0x3f. A second terminal test follows. For these inputs a child read reaches at most /24. The `dpdk_scalar` extension test is at +0x25 and the jump at +0x2c. The /24 lookup resolves a hit or miss without taking that extension. The two methods have different data access patterns even on exactly the same keys.

## Linux ipset

Both guest variants run the [same user program](bench/ipset.cpp) and the [same timed kernel function](../routing-2026-12-18/bench/routebench.c). The loader uses [batched netlink setup](bench/batch.patch). Each lookup writes a source IPv4 address into a prepared skb, invokes `ip_set_test()` and copies the matching mark or zero. The clock brackets 4,096 lookups in the kernel. Request copying, set reference acquisition, skb allocation and user/kernel transitions are outside that interval. All sets use initval `0x45123456`. The small inputs use hashsize 1,024 and maxelem 65,536. Each 100k set uses 262,144 for both. The full set uses 2,097,152 for both.

* **UML** uses one [Linux 7.3.4 User-Mode Linux kernel](bench/uml.sh) on all three physical core types. The static process drops root privileges when launched by root, disables privilege acquisition and pins the kernel process and descendants. It runs a memory-only initramfs with 512 MiB, no host filesystem driver, network backend or block image. The virtual `timer` derives from host `CLOCK_MONOTONIC` in 256 ns ticks, amortized over 4,096 lookups. UML has no KVM steal counter. The driver sets the field to zero and reports elapsed time including scheduling delays. The timed function is unchanged. See [UML assembly](fib-config/results/asm/uml/um.asm).
* **KVM** uses one host-model vCPU and 512 MiB. A [diskless, networkless QEMU guest](bench/guest.sh) uses `kvm-clock`. Each batch subtracts the smaller of elapsed time and the vCPU steal increment. The raw elapsed and adjusted means are both retained. On the Atom, KVM stopped in `__text_poke()` at `arch/x86/kernel/alternative.c:2513` before the workload. The i9 KVM numbers are recorded separately as `guest`. No kernel module was loaded into either host.

## Reproduce the tests

Keep both dated directories side by side. For the saved results, run `./run_test.sh --check` with Python 3.11+ and Bash. No source downloads or privileged operations are needed. The check regenerates tables and charts in memory and verifies fingerprints, result counts, the configuration study, instruction listings and file hashes.

For fresh measurements, build on an x86-64 Linux workstation. Use the [first study’s dependencies](../routing-2026-12-18/README.md#run-the-direct-lookups), GNU patch, a static C++ toolchain and Linux UAPI headers. The build verifies the VPP and DPDK source archive hashes. The binary can run on x86-64-v2 machines. The /24-only native cases require no BGP download.

```bash
cd routing-2026-12-18-2
./bench/build.sh
./run_test.sh vpp-100-local --cpu 0
```

For the other inputs, follow [the RIB extraction instructions](../routing-2026-12-18/README.md#add-the-public-bgp-view) through `python3 bench/extract_rib.py` in the first directory. From this directory, run the following commands. Select an available logical CPU in place of 0.

```bash
./bench/prepare.sh
./run_test.sh vpp-100k-local --cpu 0
./run_test.sh compare-100k-local --cpu 0 --chain
./run_test.sh all-full-local --cpu 0
```

The comparison and BPF methods require permission to create the maps and run JIT-compiled SCHED_CLS programs. FIB also needs permission to create and configure a network namespace and an IPv4 kernel with multiple routing tables. Pure VPP and DPDK cases run without these privileges. Run in an appropriate lab environment. The launcher checks available memory, pins the process and enforces [per-job timeouts](bench/execute.sh).

For guest builds add static BusyBox, cpio, the usual Linux kernel build tools and a temporary filesystem with enough space for a kernel source tree. The scripts download and verify Linux 7.3.4 when needed. Supply a local archive as the first argument to a kernel builder to reuse it. KVM also needs QEMU, its firmware and access to `/dev/kvm`. UML needs an executable tmpfs and permission to trace its own child processes.

```bash
./bench/uml.sh
./bench/prepare_guest.sh --uml-only
./bench/prepare_uml.sh
./run_test.sh ipset-full-local --cpu 0

# Optional KVM reference
./bench/kernel.sh
./bench/prepare_guest.sh
./run_test.sh ipset-kvm-1000-pcore --cpu 8
```

For a remote Linux machine, add `--host user@machine` to a single case. A private, ignored `lab.host` may instead contain lines formatted as `atom user@tablet 3`, `pcore user@desktop 8` and `ecore user@desktop 20`. Use actual SSH aliases and CPU numbers. Without a mapping the runner uses the local machine. The labels check for the recorded CPU model and, for the i9, PMU CPU membership. Use `local` plus `--cpu` for different hardware. The remote endpoint needs a POSIX shell, tar with gzip, taskset, timeout, sha256sum, an executable temporary filesystem and the relevant kernel permissions. No compiler or Python is needed there.

```bash
./run_test.sh vpp-100k-atom
./run_test.sh compare-real100k-both
./run_test.sh suite-atom
./run_test.sh --list
```

A suite runs the six native jobs and a single UML boot. It includes the two chained 100k comparisons. A named ipset case also runs a single boot containing all five tables and selects the requested rows. New logs, input hashes and CSVs go into unique `runs/` directories. The SSH runner verifies its payload in a temporary directory and removes that directory on exit. The lab file, builds and fresh runs stay local.

To repeat the separate PMU diagnostics, place `build/branches`, `build/order`, `build/{scatter100k,real100k}.routes` and `bench/pmu.sh` together on the target. Execute `sh pmu.sh 3 cpu` and `sh pmu.sh 3 cpu order` on the Atom. Use `8 cpu_core` and `20 cpu_atom` on the i9. Access to per-thread hardware counters is required.

The archive includes [native hashes](results/native.sha256), [UML hashes](results/uml.sha256), [KVM hashes](results/kvm.sha256), [timing logs](results/raw/) and [build metadata](fib-config/results/objects.csv). They identify the measured artifacts. Compiler, firmware, archive timestamps and system-library differences can change rebuilt binary hashes. Console line endings are normalized and generated UML scratch paths are replaced with a placeholder. The timing records are unchanged.
