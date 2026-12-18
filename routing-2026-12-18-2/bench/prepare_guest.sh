#!/bin/bash
# Build on the workstation. Transfer no device settings or private inputs.
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")/.."
old=../routing-2026-12-18
guest=build/kvm
stage=build/initramfs
mkdir -p "$guest"/{lib,firmware} "$stage"/{dev,proc,sys,bin}
patch -s -o build/batch.h "$old/bench/netlink.h" < bench/batch.patch
g++ -std=c++20 -static -O2 -march=x86-64-v2 -Wall -Wextra -Werror -Wno-unused-function \
    -Ibuild -I"$old/bench" bench/ipset.cpp -o "$stage/guest"
cp build/{scatter100k,real100k,full}.routes "$stage/"
cp "$(command -v busybox)" "$stage/bin/"
if ldd "$stage/bin/busybox" >/dev/null 2>&1; then echo 'Need static BusyBox' >&2; exit 1; fi
ln -sf busybox "$stage/bin/sh"
cat > "$stage/init" <<'INIT'
#!/bin/sh
/bin/busybox mount -t proc proc /proc
/bin/busybox mount -t sysfs sys /sys
/bin/busybox mount -t devtmpfs dev /dev
/bin/busybox uname -r
/bin/busybox cat /sys/devices/system/clocksource/clocksource0/current_clocksource
/guest
echo Guest_exit=$?
/bin/busybox poweroff -f
INIT
chmod 700 "$stage/init"
(cd "$stage"; printf '%s\n' . bin bin/busybox bin/sh proc sys dev init guest scatter100k.routes real100k.routes full.routes |
    cpio --quiet -o -H newc) > "$guest/guest.cpio"
if [[ ${1:-} == --uml-only ]]; then exit 0; fi
cp fib-config/build/guest/ipset/bzImage "$guest/kernel"
cp "$(command -v qemu-system-x86_64)" "$guest/qemu"
ldd "$guest/qemu" | awk '/=> \// {print $3} $1~/^\// {print $1}' |
    while read -r lib; do cp -L "$lib" "$guest/lib/"; done
for image in bios-256k.bin linuxboot_dma.bin linuxboot.bin kvmvapic.bin; do
    for dir in /usr/share/qemu /usr/share/seabios; do
        if test -r "$dir/$image"; then cp -L "$dir/$image" "$guest/firmware/"; break; fi
    done
    test -f "$guest/firmware/$image"
done
cp bench/guest.sh "$guest/"
cd "$guest"
sha256sum guest.sh kernel guest.cpio qemu lib/* firmware/* > guest.sha256
tar -cf - guest.sh kernel guest.cpio qemu lib firmware guest.sha256 | gzip -1n > ../guest.tar.gz
