#!/bin/sh
set -eu
cpu=$1
name=$2
case "$cpu" in ''|*[!0-9]*) exit 2;; esac
case "$name" in cpu|cpu_core|cpu_atom) ;; *) exit 2;; esac
cd "$(dirname "$0")"
pmu=/sys/bus/event_source/devices/$name
for event in branch-instructions:c4 branch-misses:c5 cpu-cycles:3c instructions:c0; do
    grep -qi "^event=0x$(echo "$event" |cut -d: -f2)$" "$pmu/events/$(echo "$event" |cut -d: -f1)" ||
        { echo "unexpected event encoding $event" >&2; exit 1; }
done
echo "PMU_DEVICE,$name,$(cat "$pmu/caps/pmu_name")"
read start rest < /proc/uptime
echo "BEFORE,$start"
case "${3:-branches}" in branches|order) ;; *) exit 2;; esac
taskset -c "$cpu" timeout -k 1 8 "./${3:-branches}" "$(cat "$pmu/type")"
read end rest < /proc/uptime
echo "AFTER,$end"
