#!/bin/bash
# Build four test kernels with one source tree, compiler and fixed baseline.
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")/.."
dst=$PWD/build/guest
mkdir -p "$dst"
archive=${1:-build/linux-7.3.4.tar.xz}
if [[ ! -f "$archive" ]]; then
    curl -fL https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.4.tar.xz -o "$archive"
fi
echo "b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f  $archive" | sha256sum -c -
src=$(mktemp -d /tmp/fib-guests.XXXXXXXX)
trap 'rm -rf -- "$src"' EXIT
tar -xf "$archive" -C "$src" --strip-components=1
old=../../routing-2026-12-18/bench
echo "1508fb6c07dad32c2188b99d7311d7997aa0af8fb9bc1f3e1dfc840f2a451021  $old/routebench.c" | sha256sum -c -
patch -s -o "$src/init/routebench.c" "$old/routebench.c" < bench/if-ipset.patch
cp "$old"/{bench_abi.h,rb_nft.h} "$src/init/"
echo 'obj-y += routebench.o' >> "$src/init/Makefile"
export ARCH=x86_64 KBUILD_BUILD_USER=bench KBUILD_BUILD_HOST=local
export KBUILD_BUILD_TIMESTAMP='2026-12-18 00:00:00 UTC' KBUILD_BUILD_VERSION=1
case ${2:-matrix} in
    matrix) variants=(ipset 11 10 00 01) ;;
    ipset) variants=("$2") ;;
    *) echo 'Use matrix or ipset' >&2; exit 2 ;;
esac
for code in "${variants[@]}"; do
    echo "Building $code"
    out="$dst/$code"
    mkdir -p "$out"
    cp bench/guest.config "$src/.config"
    (
        cd "$src"
        scripts/config -e MTRR -e X86_PAT -e IP_ROUTE_MULTIPATH -d IPV6_SIT
        if [[ $code != ipset ]]; then
            scripts/config -d IP_SET -d NETFILTER_XTABLES -d NF_TABLES -d NF_CONNTRACK
            if [[ ${code:0:1} = 0 ]]; then scripts/config -d IPV6; fi
            if [[ ${code:1:1} = 0 ]]; then scripts/config -d NETFILTER; fi
        fi
        make -s olddefconfig
        for flag in MTRR X86_PAT INET IP_MULTIPLE_TABLES IP_ROUTE_MULTIPATH KVM_GUEST BPF_JIT_ALWAYS_ON; do
            grep -qx "CONFIG_$flag=y" .config || { echo "missing $flag"; exit 1; }
        done
        if [[ $code != ipset ]]; then
            for flag in IPV6 NETFILTER; do
                want=${code:0:1}
                if [[ $flag == NETFILTER ]]; then want=${code:1:1}; fi
                if [[ $want == 1 ]]; then grep -qx "CONFIG_$flag=y" .config
                else grep -qx "# CONFIG_$flag is not set" .config; fi
            done
            if grep -Eq '^CONFIG_(IP_SET|NF_CONNTRACK|NF_TABLES|NETFILTER_XTABLES)=y' .config; then exit 1; fi
        else
            grep -qx 'CONFIG_IP_SET_HASH_NET=y' .config
        fi
        nice -n 12 make -s -j"${JOBS:-10}" bzImage
        cp net/ipv4/{fib_trie,fib_frontend,fib_semantics}.o net/core/filter.o init/routebench.o \
            arch/x86/boot/bzImage .config "$out/"
        scripts/diffconfig "$dst/../../bench/guest.config" .config > "$out/diff.txt"
        sha256sum "$out/bzImage"
    )
done
