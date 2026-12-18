#!/bin/bash
# Build the guest process and initramfs. Reuse the short experiment's KVM runtime.
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")/.."
stage=build/fib-init
mkdir -p "$stage"/{dev,proc,sys,bin}
g++ -std=c++20 -static -O3 -march=x86-64-v2 -Wall -Wextra -Werror -Wno-unused-function \
    -I../bench -I../../routing-2026-12-18/bench bench/time.cpp -o "$stage/guest"
cp -a ../build/initramfs/{bin,init,scatter100k.routes,real100k.routes,full.routes} "$stage/"
dst=../build/kvm
(cd "$stage"; printf '%s\n' . bin bin/busybox bin/sh proc sys dev init guest scatter100k.routes real100k.routes full.routes |
    cpio --quiet -o -H newc) > "$dst/fib.cpio"
for code in 00 01 10 11; do cp "build/guest/$code/bzImage" "$dst/kernel-$code"; done
cp bench/time.sh "$dst"
(cd "$dst"; sha256sum time.sh kernel-?? fib.cpio qemu lib/* firmware/* > fib.sha256)
