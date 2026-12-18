#!/bin/sh
# This guest has one vCPU, no external disks, no network and no shared mounts.
set -eu
cpu=$1
case "$cpu" in ''|*[!0-9]*) exit 2;; esac
cd "$(dirname "$0")"
test -r /dev/kvm && test -w /dev/kvm || { echo 'KVM unavailable' >&2; exit 1; }
mem=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
test "$mem" -ge 810000 || { echo "insufficient free memory" >&2; exit 1; }
echo "JOB,guest,$cpu,20,ipset"
echo "GUEST,7.3.4,512,1,host"
echo "SYSTEM,$(uname -r),$(awk -F: '/^model name/{sub(/^ +/,"",$2);print $2;exit}' /proc/cpuinfo),$(cat /sys/devices/system/cpu/cpu"$cpu"/cpufreq/scaling_governor 2>/dev/null || echo unknown)"
read start rest < /proc/uptime
echo "BEFORE,$start,$mem"
taskset -c "$cpu" timeout -k 1 20 ./lib/ld-linux-x86-64.so.2 --library-path ./lib ./qemu -L firmware \
  -nodefaults -no-user-config -accel kvm -cpu host -smp 1 -m 512 \
  -display none -serial stdio -monitor none -nic none -no-reboot \
  -kernel kernel -initrd guest.cpio -append 'console=ttyS0 loglevel=4 panic=-1'
read end rest < /proc/uptime
echo "AFTER,$end,$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)"
