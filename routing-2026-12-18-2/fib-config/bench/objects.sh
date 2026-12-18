#!/bin/bash
# Rebuild only the network translation units. The running kernel is untouched.
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")/.."
dst=$PWD/build
mkdir -p "$dst"
archive=${1:-$dst/linux-7.3.4.tar.xz}
if [[ ! -f "$archive" ]]; then
    curl -fL https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.4.tar.xz -o "$archive"
fi
echo "b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f  $archive" | sha256sum -c -
src=$(mktemp -d /tmp/fib-objects.XXXXXXXX)
trap 'rm -rf -- "$src"' EXIT
tar -xf "$archive" -C "$src" --strip-components=1
cp bench/offsets.c "$src/net/ipv4/rb_offsets.c"
export ARCH=x86_64 KBUILD_BUILD_USER=bench KBUILD_BUILD_HOST=local
export KBUILD_BUILD_TIMESTAMP='2026-12-18 00:00:00 UTC' KBUILD_BUILD_VERSION=1
for code in 11 10 00 01; do
    echo "IPv6=${code:0:1} NETFILTER=${code:1:1}"
    out="$dst/$code"
    mkdir -p "$out"
    cp bench/atom.config "$src/.config"
    (
        cd "$src"
        if [[ ${code:0:1} = 0 ]]; then scripts/config --disable IPV6; fi
        if [[ ${code:1:1} = 0 ]]; then scripts/config --disable NETFILTER; fi
        nice -n 10 make -s olddefconfig
        for flag in IPV6 NETFILTER; do
            want=${code:0:1}
            if [[ $flag == NETFILTER ]]; then want=${code:1:1}; fi
            if [[ $want == 1 ]]; then grep -qx "CONFIG_$flag=y" .config
            else grep -qx "# CONFIG_$flag is not set" .config; fi
        done
        objs=(net/ipv4/rb_offsets.o net/ipv4/fib_trie.o net/ipv4/fib_frontend.o net/ipv4/fib_semantics.o net/core/filter.o)
        nice -n 10 make -s -j"${JOBS:-8}" "${objs[@]}"
        cp "${objs[@]}" .config "$out/"
        if [[ $code == 11 && -x tools/objtool/objtool ]]; then
            cp tools/objtool/objtool "$dst/objtool"
        fi
        scripts/diffconfig "$dst/../bench/atom.config" .config > "$out/diff.txt"
    )
done
