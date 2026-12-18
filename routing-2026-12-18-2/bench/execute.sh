#!/bin/sh
# Portable to BusyBox. Work in an isolated directory containing the tested binary.
set -eu
cpu=$1
job=$2
case "$cpu" in ''|*[!0-9]*) exit 2;; esac
cd "$(dirname "$0")"
test -d "/sys/devices/system/cpu/cpu$cpu"
cpuinfo=/sys/devices/system/cpu/cpu$cpu
common=vpp,dpdk,jit_lpm,jit_hash,jit_dir16,jit_dir24,memcpy,jit_empty
methods=$common,jit_fib
dataset=$job
profile=mixed
limit=6
need=395000
case "$job" in
  p100|p1000) ;;
  scatter100k|real100k)
      limit=12
      need=640000
      profile=uniform32
      methods=$methods,vpp_chain,dpdk_chain,jit_lpm_chain,jit_fib_chain ;;
  full)
      # Run FIB separately to limit peak memory on the 2 GiB tablet.
      limit=22; need=1080000; methods=$common ;;
  fullfib)
      limit=24; need=875000; methods=jit_fib; dataset=full ;;
  *) echo "unknown table: $job" >&2; exit 2 ;;
esac
if [ "$#" -eq 3 ]; then methods=$3; fi
mem=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
if [ "$mem" -lt "$need" ]; then
    echo "Need $need KiB available before $job, found $mem KiB." >&2
    exit 1
fi
echo "JOB,$job,$cpu,$limit,$methods"
echo "SYSTEM,$(uname -r),$(awk -F: '/^model name/{sub(/^ +/,"",$2);print $2;exit}' /proc/cpuinfo),$(cat "$cpuinfo"/cpufreq/scaling_governor 2>/dev/null || echo unknown)"
echo "TOPOLOGY,$(cat "$cpuinfo"/topology/thread_siblings_list),$(cat "$cpuinfo"/cache/index2/shared_cpu_list)"
echo "JIT_ENABLED,$(cat /proc/sys/net/core/bpf_jit_enable 2>/dev/null || echo unknown)"
read start rest < /proc/uptime
echo "BEFORE,$start,$mem"
taskset -c "$cpu" timeout -k 1 "$limit" ./matched --only "$methods" "$profile" 3 65536 2026121822 "$dataset"
read end rest < /proc/uptime
echo "AFTER,$end,$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)"
