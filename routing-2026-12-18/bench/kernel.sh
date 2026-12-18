#!/bin/bash
# Build only in a private directory. The guest has no disk and no network.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
mkdir -p build results
archive=data/linux-7.1.10.tar.xz
echo "67d2f4697a02f3bec98e744b1bdc307e920c24bb4e88b5ee97dc9a34e9aa9999  $archive" | sha256sum -c
# Avoid Kbuild special characters in absolute paths.
if [[ ! -e build/kernel ]]; then
    if [[ -L build/kernel ]]; then unlink build/kernel; fi
    tmp=$(mktemp -d /tmp/lookup-kernel.XXXXXXXX)
    tar -xf "$archive" --strip-components=1 -C "$tmp"
    ln -s "$tmp" build/kernel
    echo 'obj-y += routebench.o' >> "$tmp/init/Makefile"
fi
out=$PWD/results
suffix=
if [[ ${1:-} == --nft ]]; then suffix=-nft; fi
cp bench/{routebench.c,bench_abi.h,rb_nft.h} build/kernel/init/
cd "$(realpath build/kernel)"
if [[ ! -e .config ]]; then
    make ARCH=x86_64 tinyconfig
    scripts/config -e 64BIT -e SMP -e PRINTK -e BUG -e MULTIUSER -e POSIX_TIMERS \
        -e TTY -e SERIAL_8250 -e SERIAL_8250_CONSOLE -e SERIAL_EARLYCON \
        -e PROC_FS -e SYSFS -e SYSCTL -e PROC_SYSCTL -e FUTEX -e SHMEM -e TMPFS \
        -e DEVTMPFS -e DEVTMPFS_MOUNT -e BLK_DEV_INITRD -e RD_GZIP -e BINFMT_ELF -e BINFMT_SCRIPT \
        -e HYPERVISOR_GUEST -e PARAVIRT -e KVM_GUEST -e ACPI -e PCI -e PCI_DIRECT \
        -e KALLSYMS -e ELF_CORE -e HIGH_RES_TIMERS -e CPU_MITIGATIONS -e JUMP_LABEL \
        -e NET -e NETDEVICES -e INET -e NETFILTER -e NETFILTER_ADVANCED -e NETFILTER_XTABLES \
        -e IP_SET -e IP_SET_HASH_NET -e IP_ADVANCED_ROUTER -e IP_MULTIPLE_TABLES \
        -e NET_SCHED -e NET_CLS_BPF -e NET_CLS_ACT -e BPF_SYSCALL -e BPF_JIT -e BPF_JIT_ALWAYS_ON \
        -d CC_OPTIMIZE_FOR_SIZE -e CC_OPTIMIZE_FOR_PERFORMANCE -e SLUB -d SLUB_TINY \
        -d KERNEL_XZ -e KERNEL_GZIP -d DEBUG_KERNEL -e RANDOMIZE_BASE -e RELOCATABLE \
        -e SYSVIPC -e EPOLL -e UNIX -e FILE_LOCKING -e EVENTFD -e SIGNALFD -e TIMERFD \
        -e FIB_RULES -e BPF_EVENTS -e X86_LOCAL_APIC -e X86_IO_APIC -e X86_X2APIC
    make ARCH=x86_64 olddefconfig
fi
if [[ $suffix == -nft ]]; then
    scripts/config -e NF_TABLES -e NF_TABLES_IPV4
else
    scripts/config -d NF_TABLES
fi
make ARCH=x86_64 olddefconfig
cp .config "$out/kernel$suffix.config"
for k in 64BIT BPF_JIT_ALWAYS_ON NET_CLS_BPF KVM_GUEST IP_SET_HASH_NET IP_MULTIPLE_TABLES BINFMT_ELF DEVTMPFS SERIAL_8250_CONSOLE CC_OPTIMIZE_FOR_PERFORMANCE; do
    grep -q "^CONFIG_${k}=y$" .config || { echo "Missing CONFIG_$k" >&2; exit 2; }
done
nice -n 10 make ARCH=x86_64 -j"${JOBS:-8}" bzImage
sha256sum arch/x86/boot/bzImage
cp arch/x86/boot/bzImage "$out/../build/bzImage-7.1.10$suffix"
