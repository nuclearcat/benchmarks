#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export PATH=/usr/bin:/bin
test -d build/libs
src=build/libs/vpp-25.10/src
out=build/libs/vpp-build
d=build/libs/dpdk-23.11
b=build/libs/dpdk-build
if [[ ! -f $out/CMakeFiles/vnet/ip/ip.api_enum.h ]]; then
    echo v25.10-0 > "$src/scripts/.version"
    CC=clang-18 cmake -G Ninja -S "$src" -B "$out" -DCMAKE_BUILD_TYPE=Release -DVPP_USE_LTO=OFF -DVPP_IP_FIB_MTRIE_16=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    dest="$out/CMakeFiles/vnet/ip"
    mkdir -p "$dest"
    "$src/tools/vppapigen/vppapigen" --includedir "$src" --input "$src/vnet/ip/ip.api" --outputdir "$dest" --output "$dest/ip.api.h"
fi
if [[ ! -f $b/rte_build_config.h ]]; then
    meson setup "$b" "$d" -Dplatform=generic -Ddisable_drivers='*' -Denable_libs=lpm -Dtests=false -Dexamples=''
fi
flags=(-std=gnu11 -O3 -march=x86-64-v3 -fno-strict-aliasing -Werror -Wall -Wextra -D_GNU_SOURCE)
clang-18 "${flags[@]}" -isystem "$src" -isystem "$out/CMakeFiles" -c bench/review/vpp.c -o build/vpp.o
includes=()
for sub in lpm eal/include eal/linux/include eal/x86/include rcu ring log kvargs telemetry
do
    includes+=(-isystem "$d/lib/$sub")
done
clang-18 "${flags[@]}" -isystem "$b" -isystem "$d/config" "${includes[@]}" -include rte_config.h -c bench/review/dpdk.c -o build/dpdk.o
g++ -std=c++20 -march=x86-64-v3 -O3 -Wall -Wextra -Werror -static bench/review/review.cpp build/vpp.o build/dpdk.o -o build/review
