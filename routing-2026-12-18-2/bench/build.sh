#!/bin/bash
# Use the lookup adapters and pinned releases from the sibling study.
set -euo pipefail
cd -P -- "$(dirname -- "$0")/.."
export PATH=/usr/bin:/bin
old=../routing-2026-12-18
echo "460e7e5347a6e0d02d7e26c45dc9cd1a5cad1693ad18fb01a7bff14b9bcde032  $old/bench/review/matched.cpp" | sha256sum -c -
stage=build/portable
mkdir -p "$stage"/{bench/review,build/libs}
for archive in vpp-25.10.tar.gz dpdk-23.11.tar.xz; do
    if [[ -f "$old/build/libs/$archive" && ! -e "$stage/build/libs/$archive" ]]; then
        cp "$old/build/libs/$archive" "$stage/build/libs/"
    fi
done
cp "$old"/bench/review/{sources.sh,vpp.c,dpdk.c,lookup.h} "$stage/bench/review/"
# Keep generated headers and object files separate from the x86-64-v3 build.
# Stop after the two C adapters; the batch driver is linked below.
sed -e 's/-march=x86-64-v3/-march=x86-64-v2/g' -e '/^g++ /,$d' \
    "$old/bench/review/build.sh" > "$stage/bench/review/adapters.sh"
bash "$stage/bench/review/sources.sh"
bash "$stage/bench/review/adapters.sh"
patch -s -o "$stage/matched.cpp" "$old/bench/review/matched.cpp" < bench/native.patch
flags=(-std=c++20 -O3 -march=x86-64-v2 -Wall -Wextra -Werror -Ibench -I"$old/bench" -I"$old/bench/review")
g++ "${flags[@]}" -static "$stage/matched.cpp" "$stage"/build/{vpp,dpdk}.o -o build/matched
g++ "${flags[@]}" bench/tables.cpp -o build/tables
sha256sum build/matched
g++ "${flags[@]}" -Wno-unused-function -static bench/branches.cpp "$stage"/build/{vpp,dpdk}.o -o build/branches
sha256sum build/branches
g++ "${flags[@]}" -Wno-unused-function -static bench/order.cpp "$stage"/build/{vpp,dpdk}.o -o build/order
sha256sum build/order
