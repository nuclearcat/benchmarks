#!/bin/sh
# Read only CPU, kernel build and capability evidence. No host names or addresses.
set -eu
cpu=$1
dev=$2
case "$cpu" in ''|*[!0-9]*) exit 2;; esac
case "$dev" in cpu|cpu_core|cpu_atom) ;; *) exit 2;; esac
cpu_dir=/sys/devices/system/cpu/cpu$cpu
pmu=/sys/bus/event_source/devices/$dev
echo "CPU,$cpu,$(uname -r)"
awk -F: -v cpu="$cpu" '/^processor/{use=($2+0==cpu)}
use && /^(cpu family|model|model name|stepping|microcode)[[:space:]]*:/ {
    sub(/[[:space:]]+$/, "",$1); sub(/^[[:space:]]+/,"",$2)
    print "ID," $1 "," $2
}' /proc/cpuinfo
for c in "$cpu_dir"/cache/index*; do
    echo "CACHE,$(cat "$c/level"),$(cat "$c/type"),$(cat "$c/size"),$(cat "$c/shared_cpu_list")"
done
echo "SIBLINGS,$(cat "$cpu_dir/topology/thread_siblings_list")"
echo "FREQUENCY,$(cat "$cpu_dir/cpufreq/scaling_driver"),$(cat "$cpu_dir/cpufreq/scaling_governor"),$(cat "$cpu_dir/cpufreq/scaling_min_freq"),$(cat "$cpu_dir/cpufreq/scaling_max_freq")"
echo "PMU,$dev,$(cat "$pmu/caps/pmu_name"),$(cat "$pmu/type")"
for e in branch-instructions branch-misses cpu-cycles instructions; do echo "EVENT,$e,$(cat "$pmu/events/$e")"; done
if test -r /proc/config.gz; then
    echo "CONFIG_SHA256,$(zcat /proc/config.gz |sha256sum |cut -d' ' -f1)"
    zcat /proc/config.gz|grep -E '^CONFIG_(IPV6|NETFILTER|NF_CONNTRACK|BPF_SYSCALL|BPF_JIT_ALWAYS_ON|IP_ROUTE_MULTIPATH|IP_MULTIPLE_TABLES)='
elif test -r /sys/kernel/tracing/available_filter_functions; then
    grep -Ex 'ip6_route_output_flags|nf_hook_slow|bpf_ipv4_fib_lookup|bpf_skb_fib_lookup|fib_table_lookup' /sys/kernel/tracing/available_filter_functions | sort
fi
