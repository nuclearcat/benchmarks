#!/bin/bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
mkdir -p build/{root/{proc,sys,dev,bin},logs}
flags=()
mode=
if [[ ${1:-} == --nft ]]; then flags=(-DRB_EXTRA_NFT); shift; fi
if [[ ${1:-} == --review ]]; then
    shift
    cp build/review build/root/guest
    mode='--vm '
else
    g++ -static -O2 -std=c++20 -Wall -Wextra -Werror "${flags[@]}" -o build/root/guest bench/guest.cpp
fi
cp /usr/bin/busybox build/root/bin/
ln -sf busybox build/root/bin/sh
if [[ "$*" =~ bypass|sample|lengths ]]; then
    cp data/bypass.save build/root/
else
    rm -f build/root/bypass.save
fi
if [[ "$*" =~ full|100k ]]; then
    cp data/full.txt build/root/
else
    rm -f build/root/full.txt
fi
for a in "$@"; do [[ "$a" =~ ^[a-z0-9]+$ ]] || exit 2; done
cat > build/root/init <<INIT
#!/bin/sh
/bin/busybox mount -t proc proc /proc
/bin/busybox mount -t sysfs sys /sys
/bin/busybox mount -t devtmpfs dev /dev
/bin/busybox uname -a
/bin/busybox grep -m1 'model name' /proc/cpuinfo
/bin/busybox cat /sys/devices/system/clocksource/clocksource0/current_clocksource
/bin/busybox grep -m1 'MemTotal' /proc/meminfo
/bin/busybox cat /proc/sys/net/core/bpf_jit_enable
/guest ${mode}$*
echo Guest_exit=\$?
/bin/busybox poweroff -f
INIT
chmod 700 build/root/init
(cd build/root; find . -print0 | cpio --null -o -H newc --quiet) > build/lab.cpio
