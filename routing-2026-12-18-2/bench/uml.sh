#!/bin/bash
# Unprivileged host process running an isolated ARCH=um Linux kernel and initramfs.
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")/.."
out=$PWD/build/uml
mkdir -p "$out"
mkdir -p fib-config/build
archive=${1:-fib-config/build/linux-7.3.4.tar.xz}
if [[ ! -f $archive ]]; then
    curl -fL https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.4.tar.xz -o "$archive"
fi
echo "b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f  $archive" |sha256sum -c -
src=$(mktemp -d /tmp/routing-uml.XXXXXXXX)
trap 'rm -rf -- "$src"' EXIT
tar -xf "$archive" --strip-components=1 -C "$src"
cp ../routing-2026-12-18/bench/{routebench.c,bench_abi.h,rb_nft.h} "$src/init/"
# UML exposes a wall clock but no KVM steal clock. Keep the timed body intact.
sed -i -e 's/r.steal = paravirt_steal_clock(smp_processor_id());/r.steal = 0;/' \
       -e '/r.steal = paravirt_steal_clock(smp_processor_id()) - r.steal;/d' "$src/init/routebench.c"
if grep -q paravirt_steal_clock "$src/init/routebench.c"; then exit 1; fi
echo 'obj-y += routebench.o' >> "$src/init/Makefile"
cp fib-config/bench/guest.config "$src/.config"
export ARCH=um SUBARCH=x86_64 KBUILD_BUILD_USER=bench KBUILD_BUILD_HOST=local
export KBUILD_BUILD_TIMESTAMP='2026-12-18 00:00:00 UTC' KBUILD_BUILD_VERSION=1
cd "$src"
scripts/config -e 64BIT -e STATIC_LINK -d SMP -d MODULES -d HOSTFS -d MCONSOLE \
    -d BLK_DEV_UBD -d UML_NET -d UML_TIME_TRAVEL_SUPPORT -d UML_WATCHDOG -d SSL \
    -d VT -d VT_CONSOLE -d PORT_CHAN -d PTY_CHAN -d TTY_CHAN -d XTERM_CHAN -e NULL_CHAN -e STDERR_CONSOLE \
    --set-str CON_ZERO_CHAN fd:0,fd:1 --set-str CON_CHAN null -e HIGH_RES_TIMERS \
    -e IP_ROUTE_MULTIPATH -d IPV6_SIT -d BPF_JIT_ALWAYS_ON -d BPF_JIT \
    -d DEBUG_INFO -e DEBUG_INFO_NONE -d NF_TABLES -d WERROR
make -s olddefconfig
for opt in 64BIT STATIC_LINK UML IP_SET_HASH_NET IP_SET NETFILTER_XTABLES INET IPV6 \
    DEVTMPFS BLK_DEV_INITRD BINFMT_ELF BINFMT_SCRIPT BPF_SYSCALL; do
    grep -qx "CONFIG_$opt=y" .config || { echo "missing $opt"; exit 1; }
done
if grep -Eq '^CONFIG_(VT|HOSTFS|BLK_DEV_UBD|UML_NET|MCONSOLE|UML_TIME_TRAVEL_SUPPORT|SMP)=y' .config; then exit 2; fi
nice -n 12 make -s -j"${JOBS:-10}" linux
strip -o "$out/linux" linux
cp .config "$out/"
cp init/routebench.o net/netfilter/ipset/{ip_set_hash_net,ip_set_core}.o "$out/"
scripts/diffconfig "$out/../../fib-config/bench/guest.config" .config > "$out/diff.txt"
sha256sum "$out/linux"
