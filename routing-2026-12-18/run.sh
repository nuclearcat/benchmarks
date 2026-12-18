#!/bin/bash
# Run one CPU in a disposable, offline lab. KVM is mandatory for timing.
set -euo pipefail
cd -- "$(dirname -- "$0")"
umask 077
suffix=
if [[ ${1:-} == --nft ]]; then suffix=-nft; shift; fi
cpu=${2:-${CPU:-8}}
[[ "$cpu" =~ ^[0-9]+$ ]] || exit 2
if [[ ! -r /dev/kvm || ! -w /dev/kvm ]]; then
    echo "KVM device unavailable. Hardware timing requires a KVM-capable host." >&2
    exit 1
fi
if [[ ${1:-} == --check ]]; then
    qemu-system-x86_64 -accel help
    taskset -c "$cpu" true
    exit
fi
log=${1:-test}
[[ "$log" =~ ^[a-zA-Z0-9_-]+$ ]] || exit 2
mkdir -p build/logs
file="build/logs/$log.log"
if [[ -e "$file" || -e "${file%.log}.host.csv" ]]; then
    echo "Log already exists. Choose a different run name." >&2
    exit 1
fi
record=(python3 bench/record.py "$file" "$cpu")
if [[ -n ${LOGGER_CPU:-} ]]; then
    [[ $LOGGER_CPU =~ ^[0-9]+$ && $LOGGER_CPU != "$cpu" ]] || exit 2
    record=(taskset -c "$LOGGER_CPU" "${record[@]}")
fi
timeout 1800 taskset -c "$cpu" qemu-system-x86_64 -accel kvm -cpu host -smp 1 -m 4096 \
    -nodefaults -display none -no-reboot -nic none -serial stdio -monitor none \
    -kernel "build/bzImage-7.1.10$suffix" -initrd build/lab.cpio \
    -append 'console=ttyS0 loglevel=4 panic=-1' | "${record[@]}"
grep -qx PASS "$file"
grep -qx "Guest_exit=0" "$file"
