# IPv4 route lookup experiment

This package accompanies an [independent comparison](VPP_REVIEW.md) of the VPP 25.10 and DPDK 23.11 IPv4 lookup functions, Linux FIB and eBPF. It contains source code, the public cases and aggregate measurements. No private input, packet capture, server credentials or prebuilt executables are required.

![In the four-route example, 10.1.5.7 matches the /32 and returns label 4. The adjacent 10.1.5.8 falls back to the /24 and returns label 3. Setup and verification are outside the timer.](results/review/lookup.svg)

The numbers 1–4 are test labels. In the [VPP test](METHODOLOGY.md#what-the-lookup-returns), the label takes the place of a load-balance object index. The timer excludes next-hop selection and packet rewriting.

## Named tests

The [methodology](METHODOLOGY.md) maps the commands to their source functions, build requirements and timing boundaries. The VPP and DPDK functions run in a standalone executable without installing either forwarding stack.

The [measurement guide](INTERPRETATION.md) defines the 64-key batches, independent and dependent probes, and the scope of the measurements. The [ratios CSV](results/review/ratios.csv) gives all four time ratios for each test condition. These commands read recorded data using Python 3.11+.

```bash
./run_test.sh --list
./run_test.sh compare-100k-both --saved
./run_test.sh compare-100k-pcore --saved --chain
./run_test.sh compare-real100k-ecore --mode guest --profile hit --saved
python3 -B bench/test_named.py
python3 -B bench/review/readme_figures.py --check
```

The named cases use `METHOD-TABLE-CORE`. The `100k` case scatters prefixes at their sampled lengths. The `real100k` case retains the addresses in the BGP sample. Both use uniform IPv4 probes by default. The `100`, `1000` and `full` cases default to an equal mix of hits and misses. `compare` selects VPP, DPDK, the FIB helper and the BPF LPM trie. `both` runs one P-core and one E-core in sequence. The offline tests check the named cases against the recorded summaries and test a local transport without connecting to a host.

For new measurements, use the build dependencies below. The first invocation builds the selected driver. A P-core or E-core suffix requires the corresponding Linux CPU mask. On a different system specify a logical CPU number such as `cpu0` from the process affinity mask. These examples run locally. The 100k and full-view cases require the RIB extraction described below.

```bash
./run_test.sh vpp-100-cpu0 --quick
./run_test.sh vpp-100k-pcore
./run_test.sh dpdk-full-ecore --profile mixed
./run_test.sh compare-100k-both
```

Native single-method VPP and DPDK runs need no BPF privileges. The four-method comparison also requires BPF and private network namespace permissions. The KVM modes use the guest image described below. The package has no preset SSH destination. New measurements go to unique subdirectories in `runs/`. The original means remain unchanged.

## Native lookup times

![Three of 64 keys on one CPU. Independent lookups can overlap. In the dependent run, each answer decodes the next address.](results/review/dependencies.svg)

Both modes resolve the same addresses in the same order. The four-route example above illustrates the dependency. The comparison below uses 100,000 scattered prefixes. With `--chain`, each group starts with one available key followed by 63 dependent lookups.

![Mean nanoseconds per lookup for VPP, DPDK, the FIB helper and the BPF trie. On the P-core, VPP takes 8.54 ns with independent keys and 74.12 ns with a dependency chain.](results/review/native-100k.svg)

In each pair, the upper bar shows independent lookups and the lower bar shows dependent lookups. The [original 64-key measurements](results/review/summary64.csv) include the per-seed means. Each core ran separately. The [forwarding guide](INTERPRETATION.md) explains the additional work involved in processing a packet.

## Linux lookup times

![Mean active nanoseconds per lookup for seven Linux methods on two /24 sets and a full IPv4 view. The P-core ipset means are 30.9, 40.0 and 544.3 ns.](results/review/linux.svg)

Each mean covers 7,864,320 lookups with 50% hits in a Linux 7.1.10 guest. The guest processes groups of 4,096 keys. Active time excludes KVM-reported descheduling. Sparse and DIR-24 use BPF arrays with 16-bit cells. The [paired results](results/cores.csv) include elapsed time and a separate nftables build. The [method reference](METHODOLOGY.md#linux-fib-ipset-and-nftables) describes the kernel calls.

Read these results offline with Python 3.11+.

```bash
./run_test.sh ipset-100-both --saved
./run_test.sh all-1000-both --mode linux --saved
./run_test.sh all-full-both --mode linux --saved
./run_test.sh all-full-both --mode nft --saved
```

The per-round totals are available for Linux on the [P-core](results/rounds.csv) and [E-core](results/e-core/rounds.csv), and for nftables on the [P-core](results/nft/rounds.csv) and [E-core](results/e-core/nft/rounds.csv).

## Run the direct lookups

Use a Linux x86-64-v3 system with Python 3.11+, GCC with static C++ libraries, Clang 18, CMake, Ninja, Meson, curl, Python PLY, Jinja2, pyelftools and libnuma development headers. The two source releases are downloaded and verified by SHA-256 before extraction. The lookup wrappers use the actual header functions for these releases. They populate only the lookup structures offline. No EAL, NIC or forwarding service is needed.

Choose an idle core from the allowed CPU list. Replace the example CPU with its logical number. Use a different output directory for each invocation.

```bash
sha256sum -c SHA256SUMS
python3 bench/review/verify_public.py
bench/review/sources.sh
bench/review/build.sh
lscpu -e=CPU,CORE,SOCKET,NODE,ONLINE
python3 bench/review/public.py --cpu 8 --smoke --out build/check
python3 bench/review/public.py --cpu 8 --out build/direct
```

The first two commands verify the package and recalculate every published public mean from the round data. They require only the checksum utility and Python. The remaining commands build and run the benchmark.

The default run requires no administrative privileges. It covers the four nested routes, synthetic sets of 100 and 1,000 distinct /24s, and the address-range sweep. `means.csv` contains arithmetic mean nanoseconds per lookup, three seed means and the observed hit rate. The per-seed logs contain all timed iterations and validation markers. An independent interval oracle checks outputs. Each mean covers nine million keys. A chained run forces the next query to depend on the previous lookup value. Both address generation and validation are outside the timer.

## Add the public BGP view

The public [RIPE RIS archive](https://data.ris.ripe.net/rrc20/2026.12/bview.20261218.0000.gz) contains multiple views. The extractor selects one intact peer, AS20612, at 2026-12-18 00:00 UTC. It verifies the dump checksum. The runner checks the extracted prefix file as well. The RIB and release tarballs are not bundled.

```bash
mkdir -p data results
curl -L --fail https://data.ris.ripe.net/rrc20/2026.12/bview.20261218.0000.gz -o data/bview.20261218.0000.gz
python3 bench/extract_rib.py
python3 bench/review/placement.py
python3 bench/review/public.py --cpu 8 --rib --out build/with-rib
```

The additional inputs are 100,000 real prefixes sampled without replacement, a scattered table with the same prefix lengths, and the 1,109,764-prefix view. Forwarding labels are synthetic. Three seeds vary the queries and order of methods. Each table uses one fixed layout. Uniform IPv4 covers every 32-bit address. Hits are sampled uniformly over prefixes, then hosts within the chosen prefix. Mixed traffic contains half hits and half misses. Hot repeats a 1,000-key shuffled mix. The address sweep keeps the four prefixes fixed and tests only misses over different portions of the DPDK root.

The placement script calculates the expected number of VPP child tables under each sampling design. It conditions on the prefix length counts of the measured tables. Its output is independent of the machine's speed.

For a separate check of the BPF trie memory calculation, run the following after extracting the RIB. The program counts implicit branch nodes using two independent methods. The command compares the result against the supplied CSV.

```bash
g++ -std=c++20 -O3 -Wall -Wextra -Werror bench/review/nodes.cpp -o build/nodes
(cd data && ../build/nodes --public) > build/nodes.csv
diff -u results/review/nodes.csv build/nodes.csv
```

Run `python3 -B bench/review/readme_figures.py` to regenerate the README illustrations using the standard library. For the two figures in the comparison report, install Matplotlib and run `python3 bench/review/figures.py`. Rendering can vary with fonts and library versions.

The optional `--mode pmu` and `--mode thp` arguments to `public.py` require a compatible Alder Lake hybrid PMU with the tested sysfs aliases and permission to profile the calling thread. In `run_test.sh` use `--mode direct --pmu` or `--mode thp` for those two configurations. THP requests large pages on eligible regions of the lookup tables. No system-wide page policy is changed. Each direct timing covers one million keys in a single user-space loop. A lookup returns a label or zero for a miss.

## Additional measurements

* `results/review/summary.csv` includes the native long loops and PMU counts, the THP run, and a separate Linux 7.1.10 KVM guest. The guest invokes kernel lookup functions in batches of up to 4,096. Compare `vpp_batch` and `dpdk_batch` with `fib`, `jit_fib`, `raw_lpm` and `jit_lpm` for the same group size. `jit_dir16` and `jit_dir24` use tagged 32-bit BPF array cells.
* `summary64.csv` covers a separate native Linux 7.3.7 trial in 64-key groups. The user-space timer and the kernel test runner have different call costs. Controls are provided. No baseline is subtracted.
* The guest and native test sources are included for inspection. They are optional. The ordinary direct runner above does not invoke privileged operations. The kernel driver belongs only in the disposable guest. Never install the test kernel on a router.

To build a guest on a KVM-capable host, install the standard Linux kernel build dependencies, static BusyBox, cpio and QEMU. The launcher provides no disk, networking or host filesystem. The scripts build Linux in a temporary directory and verify the source checksum. Replace CPU 8 with an available logical CPU.

```bash
mkdir -p data
curl -L --fail https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.1.10.tar.xz -o data/linux-7.1.10.tar.xz
bench/kernel.sh
./run_test.sh ipset-100-cpu8 --quick
bench/kernel.sh --nft
./run_test.sh nft-interval-100-cpu8 --quick
```

For the full guest comparison, first [build the direct lookup driver](#run-the-direct-lookups) and [extract the BGP view](#add-the-public-bgp-view). The first numeric parameters below mean three measured rounds, one million queries per round and a seed.

```bash
bench/pack.sh --review 3 1000000 2026121822 example4 p100 p1000 scatter100k real100k full
./run.sh guest1 8
```

The optional `bench/review/matched.sh` builds the 64-key test driver. With permission to create a private network namespace and BPF objects, run `taskset -c 8 ../build/matched 3 1000000 2026121822 example4 p100 p1000 scatter100k real100k full` from `data/` on a dedicated test machine. It exits unless it creates a fresh, loopback-only network namespace. Routes live only inside that namespace. Use seeds 2026121822, 2026121823 and 2026121824 for the complete comparison. Always run one benchmark at a time.
