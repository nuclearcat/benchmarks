#!/bin/sh
# One warm-up boot followed by a balanced four-sequence crossover.
set -eu
cpu=$1
case "$cpu" in ''|*[!0-9]*) exit 2;; esac
cd "$(dirname "$0")"
test -r /dev/kvm && test -w /dev/kvm
test "$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)" -ge 1500000
sha256sum -c fib.sha256 >/dev/null
echo "MATRIX,$cpu,$(uname -r),$(cat /sys/devices/system/cpu/cpu"$cpu"/cpufreq/scaling_governor || echo unknown)"
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
boot() {
    read start rest < /proc/uptime
    echo "BOOT,$1,$2,$start"
    taskset -c "$cpu" timeout -k 1 18 ./lib/ld-linux-x86-64.so.2 --library-path ./lib ./qemu -L firmware \
       -nodefaults -no-user-config -accel kvm -cpu host -smp 1 -m 896 \
       -display none -serial stdio -monitor none -nic none -no-reboot \
       -kernel "kernel-$2" -initrd fib.cpio -append 'console=ttyS0 loglevel=4 panic=-1' > "$tmp" 2>&1 ||
       { cat "$tmp"; exit 1; }
    tr -d '\r' < "$tmp"
    grep -q '^PASS' "$tmp" && grep -q '^Guest_exit=0' "$tmp" || exit 1
    read end rest < /proc/uptime
    echo "END,$1,$2,$end"
}
boot 0 11
[ "${2:-}" != pilot ] || exit 0
for group in '00 01 11 10' '01 10 00 11' '10 11 01 00' '11 00 10 01'; do
    block=$((${block:-0} + 1))
    for id in $group; do boot "$block" "$id"; done
done
echo COMPLETE
