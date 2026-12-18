# IPv6, Netfilter and IPv4 FIB lookup

[Main study](../README.md) · [Timer definitions](../METHODOLOGY.md) · Linux 7.3.4, x86-64, GCC 15.2.0

**The core IPv4 trie function was identical across four configurations in each build family.** Other parts of the path changed. In 48 measured boots on the i9 P-core, both options together changed the median paired direct lookup time by −0.12% for scattered 100k and +0.23% for the full view. The largest full-view pair differed by +9.40%. The data do not establish a consistent cost for including both subsystems.

Two experiments answer different questions. The first examines object files built with the Atom’s actual configuration and three variants. The second times four small, controlled guest kernels on the i9. No host was rebooted or reconfigured for the matrix.

## What executed

The [Atom configuration](bench/atom.config) has `IPV6=y`, `NETFILTER=y`, `NF_CONNTRACK=y`, `NETFILTER_XTABLES=y`, `IP_ROUTE_MULTIPATH=y` and `BPF_JIT_ALWAYS_ON=y`. Its SHA-256 matches the [runtime configuration digest](../results/raw/atom-system.log). The native i9 runs Linux 7.3.7. Its full configuration and matching object files were unavailable. The [runtime capture](../results/raw/pcore-system.log) records `nf_hook_slow` and `ip6_route_output_flags` as evidence of both capabilities. The original study’s 7.1.10 ipset guest also enabled both features.

* The direct path in [run_fib()](../../routing-2026-12-18/bench/routebench.c) gets its table before starting the clock. Each iteration sets the IPv4 destination, calls `fib_table_lookup(..., FIB_LOOKUP_NOREF)` and returns the metric on success.
* The [BPF program](../../routing-2026-12-18/bench/bpf.h) selects AF_INET and uses `DIRECT | TBID | SKIP_NEIGH`. In `net/core/filter.c`, the skb helper dispatches to the IPv4 function. It checks the input device and forwarding, gets the selected table, calls the trie, checks the result and populates forwarding fields. A single path and a loopback output device are used. There is no multipath choice or neighbor lookup in this workload.
* A successful route can call `fib_lookup_good_nhc()` from `net/ipv4/fib_trie.c`. Device field accesses can therefore change even with a byte-identical outer trie function. None of these timed calls traverses a firewall ruleset, connection tracking, the IPv6 FIB or a receive/forward/transmit pipeline.

## Assembly for the Atom configuration

The first digit of a build code denotes IPv6. The second denotes Netfilter. One means enabled. Each build starts with the same [kernel source archive](https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.4.tar.xz) and configuration, then applies the requested changes and `olddefconfig`. Dependent options also change. See the configuration deltas for [00](results/asm/atom/00.diff), [01](results/asm/atom/01.diff) and [10](results/asm/atom/10.diff). The [11 delta](results/asm/atom/11.diff) is empty. Kbuild rewrites the architecture in one generated comment from `Linux/x86` to `Linux/x86_64`. That changes the file digest while preserving every configuration setting.

| Atom object symbol | [00](results/asm/atom/00.asm) | [01](results/asm/atom/01.asm) | [10](results/asm/atom/10.asm) | [11](results/asm/atom/11.asm) |
|---|---:|---:|---:|---:|
| `fib_table_lookup` | 1,528 | 1,528 | 1,528 | 1,528 |
| `fib_lookup_good_nhc` | 115 | 115 | 115 | 115 |
| `fib_get_table` | 62 | 62 | 62 | 62 |
| `bpf_skb_fib_lookup` | 239 | 239 | 382 | 382 |
| `bpf_ipv4_fib_lookup` | 1,311 | 1,311 | 1,472 | 1,472 |
| `bpf_ipv6_fib_lookup` | absent | absent | 1,374 | 1,374 |

Entries are **symbol sizes in bytes**, including untaken paths. The [symbol table](results/symbols.csv) includes instruction counts, raw function-body hashes and hashes of the relative locations, types, destinations, addends and widths of in-function text relocations. The four `fib_table_lookup` bodies have 375 decoded instructions, 23 relocations and matching hashes. The whole object files contain additional code and metadata.

With IPv6 enabled the skb helper contains an IPv6 path. The IPv4 helper also has support for handling an IPv6 gateway in its neighbor code. Those extra bytes do not imply that every IPv4 lookup executes the additional instructions. At fixed IPv6 status the Netfilter switch changes some displacements even where instruction counts are equal.

| Kbuild layout probe | 00 | 01 | 10 | 11 |
|---|---:|---:|---:|---:|
| `net_device.ifindex` | 0xd8 | 0xe0 | 0xd8 | 0xe0 |
| `net_device.ip_ptr` | 0x418 | 0x420 | 0x420 | 0x428 |
| `net.ipv4.fib_table_hash` | 0x548 | 0x548 | 0x588 | 0x588 |

The [offset probe](bench/offsets.c) uses the kernel headers from each build. For example, `fib_lookup_good_nhc` reads `[rax + 0x420]` at +0x1a in [10](results/asm/atom/10.asm), versus `[rax + 0x428]` in [11](results/asm/atom/11.asm). The [measured layouts](results/layout.csv) identify `ip_ptr` as the shifted field. A different displacement alone does not quantify a time cost.

### Verification against linked code

The reference kernel image and the Atom’s running kernel notes had GNU build ID `465c22903074b383154ad4b7a9718bd0a49240dc`. For each of eight symbols, the [comparison tool](bench/assembly.py) located a unique sequence of non-relocated bytes in the extracted image and compared all non-relocated bytes at the resulting position. Linux `objtool --hacks=jump_label` converts three tracepoint jumps to NOPs in the trie. The [post-objtool listing](results/asm/atom/11-fib-after-objtool.asm) records the seven changed bytes.

Across the eight symbols, 5,720 compared bytes matched and 324 linker-written bytes were excluded. For the trie, 1,436 matched and 92 were excluded. This validates the linked image before runtime alternatives and static keys. The running kernel’s memory was not read. See [image checks](results/linked.csv), [build hashes](results/objects.csv) and [the corresponding checks for the linked library and UML programs](results/linked_apps.csv).

## Controlled timing on the i9 P-core

The timing matrix uses an independent [small baseline](bench/guest.config). All four builds include multiple IPv4 routing tables, multipath support and the BPF JIT. The build disables ipset, Xtables, nftables and connection tracking in every configuration. The Netfilter comparison thus measures framework inclusion plus its Kconfig dependencies. The [driver patch](bench/if-ipset.patch) excludes the unavailable ipset code. The timed FIB and JIT functions are unchanged.

The four guest builds have identical 1,350-byte trie bodies and matching in-function relocations. Their `run_fib` and `run_jit` loops are also identical across configurations. These guest objects are separate from the Atom objects. Inspect guest disassembly for [00](results/asm/guest/00.asm), [01](results/asm/guest/01.asm), [10](results/asm/guest/10.asm) and [11](results/asm/guest/11.asm).

**Mean nanoseconds per lookup.** Each cell contains 12 boots × 3 timed rounds × 65,536 queries = 2,359,296 checked results.

| Input | Timer | Both off · 00 | Netfilter · 01 | IPv6 · 10 | Both on · 11 |
|---|---|---:|---:|---:|---:|
| 100 /24s | Direct FIB | 13.92 | 13.96 | 13.96 | 13.91 |
| | BPF helper | 42.85 | 43.60 | 42.39 | 42.29 |
| | BPF helper ×64 | 43.58 | 44.35 | 43.55 | 43.47 |
| 1,000 /24s | Direct FIB | 17.94 | 17.98 | 18.04 | 17.96 |
| | BPF helper | 48.26 | 48.91 | 47.94 | 47.66 |
| | BPF helper ×64 | 49.01 | 49.86 | 48.79 | 48.64 |
| Scattered 100k | Direct FIB | 72.02 | 71.86 | 71.96 | 72.04 |
| | BPF helper | 101.26 | 101.09 | 100.37 | 100.37 |
| | BPF helper ×64 | 103.22 | 103.22 | 102.74 | 102.40 |
| BGP sample 100k | Direct FIB | 62.36 | 62.40 | 62.68 | 62.39 |
| | BPF helper | 91.16 | 91.17 | 90.63 | 90.32 |
| | BPF helper ×64 | 93.54 | 93.96 | 93.10 | 92.74 |
| Full view | Direct FIB | 125.61 | 126.45 | 125.40 | 127.12 |
| | BPF helper | 197.40 | 197.92 | 198.03 | 199.50 |
| | BPF helper ×64 | 198.67 | 200.60 | 199.95 | 202.66 |

* Direct FIB (`fib`) and one BPF program invocation per address (`jit_fib`) use 4,096-address timed kernel loops. They subtract the capped KVM steal increment per batch. Their wall totals are retained.
* BPF helper ×64 (`jit_fib64`) uses the same 64-address program and kernel test-run clock as the main study, here inside KVM. This timer exposes a duration with no separate vCPU steal measurement. In the **main** study `jit_fib` denotes the 64-key native helper.
* [time.cpp](bench/time.cpp) verifies every result and rotates the three methods through the three timing positions. [time.sh](bench/time.sh) boots each guest on CPU 8, with a single host-model vCPU, 896 MiB of RAM, KVM clock, no disk and no network. Each series starts with one discarded 11 boot. The four measured blocks are `00 01 11 10`, `01 10 00 11`, `10 11 01 00` and `11 00 10 01`. Each build occupies every position once per series and every ordered adjacent pair occurs once. Three complete series give 12 paired blocks.
* For every pair within a block the relative change is `100 × (time_B / time_A − 1)`. Percentages are computed per pair before summarizing. For direct FIB, 11 versus 00 ranged from −0.67% to +0.90% on scattered 100k and −0.79% to +9.40% on the full view. Frequency scaling, memory placement and guest scheduling remained sources of variation. The results apply to these kernels and inputs.

[Means](results/means.csv) · [Paired changes with ranges](results/changes.csv) · [All individual pairs](results/paired.csv) · [Boot means](results/by_boot.csv) · [Boot order](results/boots.csv) · [Rounds](results/rounds.csv) · [Series 1](results/fib-matrix.log) · [Series 2](results/fib-matrix-2.log) · [Series 3](results/fib-matrix-3.log)

## Reproduction

Run from this `fib-config/` directory. `python3 -B bench/analyze.py --check` verifies the saved timings without compiling a kernel.

For new builds, complete the parent study’s [native and UML build steps](../METHODOLOGY.md#reproduce-the-tests). Use Python with pyelftools 0.33 and Capstone 5.0.7 to reproduce the instruction listings. Both builders accept a verified Linux 7.3.4 tar.xz archive path or fetch it automatically. All kernel source edits are made in throwaway directories.

```bash
./bench/objects.sh
./bench/kernels.sh
../bench/prepare_guest.sh
./bench/prepare.sh
python3 -B bench/assembly.py --out build/inspection
objdump -drw -Mintel --disassemble=fib_table_lookup build/11/fib_trie.o
objdump -drw -Mintel --disassemble=bpf_ipv4_fib_lookup build/11/filter.o
```

The four local Atom object sets are under `build/{00,01,10,11}/`. Guest objects are under `build/guest/`. The linked-image check requires the matching uncompressed reference ELF. Add `--image PATH_TO_VMLINUX --objtool build/objtool` to the listing command when that image is available. Binaries are excluded from the repository.

On a machine with KVM, use an idle P-core in place of CPU 8. For a separate measurement host, copy the prepared `../build/kvm/` directory first. The script verifies [its input hashes](results/guest.sha256) against the local build manifest before boot. Save the logs in a new directory and run the analyzer on the build machine.

```bash
out=$(mktemp -d ../runs-fib.XXXXXXXX)
for suffix in '' -2 -3; do
    sh ../build/kvm/time.sh 8 > "$out/fib-matrix$suffix.log" || exit 1
done
python3 -B bench/analyze.py --directory "$out"
```

The [analysis](bench/analyze.py) checks all traces against the parent study, enforces the boot and batch counts and emits the four single-switch contrasts plus the joint 00-to-11 contrast. Preserve the CPU label and guest clock when comparing runs.
