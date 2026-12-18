#!/bin/bash
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")/.."
gcc -std=gnu11 -Wall -Wextra -Werror -O2 -static bench/uml-launch.c -o build/uml/uml-launch
cp bench/uml-run.sh build/kvm/guest.cpio build/uml/
cd build/uml
sha256sum linux uml-run.sh uml-launch guest.cpio >uml.sha256
