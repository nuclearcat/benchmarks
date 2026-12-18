#!/bin/sh
# No root required. All items created here are temporary. Supply an idle logical CPU.
set -eu
umask 077
cpu=$1
case "$cpu" in ''|*[!0-9]*) exit 2;; esac
cd "$(dirname "$0")"
sha256sum -c uml.sha256 >/dev/null
mem=$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)
test "$mem" -ge 810000 || { echo "insufficient available memory" >&2; exit 1; }
test "$(df -k /tmp | awk 'END {print $4}')" -ge 600000 || { echo "need 600000 KiB in /tmp" >&2; exit 1; }
dir=$(mktemp -d /tmp/route-uml.XXXXXXXX)
trap 'rm -rf -- "$dir"' EXIT
cp linux guest.cpio uml-launch "$dir/"
(
    cd "$dir"
    mkdir scratch
    if test "$(id -u)" = 0; then chown 65534:65534 scratch; fi
    chmod 711 .
    chmod 555 linux uml-launch
    chmod 444 guest.cpio
    echo "JOB,uml,$cpu,20,ipset"
    echo "GUEST,7.3.4,512,1,um"
    echo "SYSTEM,$(uname -r),$(awk -F: '/^model name/{sub(/^ +/,"",$2);print $2;exit}' /proc/cpuinfo),$(cat /sys/devices/system/cpu/cpu"$cpu"/cpufreq/scaling_governor 2>/dev/null || echo unknown)"
    read start rest < /proc/uptime
    echo "BEFORE,$start,$mem"
    # The UML console registers both FDs in epoll. Give it a pipe even
    # when the caller redirects stdout to a regular log file.
    (taskset -c "$cpu" ./uml-launch </dev/null && echo OK >status) | cat
    test -f status
    read end rest < /proc/uptime
    echo "AFTER,$end,$(awk '/^MemAvailable:/{print $2}' /proc/meminfo)"
)
