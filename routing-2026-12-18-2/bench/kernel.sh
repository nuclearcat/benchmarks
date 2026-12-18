#!/bin/bash
# Build only the reference KVM ipset guest.
set -euo pipefail
cd -P -- "$(dirname -- "$0")/.."
source_file=${1:-$PWD/fib-config/build/linux-7.3.4.tar.xz}
exec bash fib-config/bench/kernels.sh "$(realpath -m -- "$source_file")" ipset
