#!/bin/bash
# Build the selected driver in a separate directory. Retain the measured binaries.
set -euo pipefail
cd -P -- "$(dirname -- "$0")/.."
umask 077
mkdir -p build/named
target=${1:?expected matched, review, guest or nft}
flags=(-static -std=c++20 -Wall -Wextra -Werror)
case "$target" in
    matched|review)
        if [[ ! -s build/vpp.o || ! -s build/dpdk.o ]]; then
            bench/review/sources.sh
            bench/review/build.sh
        fi
        files=("bench/review/$target.cpp" build/vpp.o build/dpdk.o)
        flags+=(-march=x86-64-v3 -O3)
        ;;
    guest|nft)
        files=(bench/guest.cpp)
        flags+=(-O2)
        if [[ $target == nft ]]; then flags+=(-DRB_EXTRA_NFT); fi
        ;;
    *) echo "Unknown driver" >&2; exit 2 ;;
esac
dst="build/named/$target"
for input in "${files[@]}" bench/*.h bench/review/*.h "$0" bench/build_named.sh; do
    if [[ ! -x $dst || $input -nt $dst ]]; then
        tmp=$(mktemp "build/named/$target.XXXXXXXX")
        trap 'rm -f -- "$tmp"' EXIT
        g++ "${flags[@]}" "${files[@]}" -o "$tmp"
        chmod 700 "$tmp"
        mv -f -- "$tmp" "$dst"
        break
    fi
done
