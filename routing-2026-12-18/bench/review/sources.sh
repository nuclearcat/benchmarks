#!/bin/bash
# Download pinned sources only if needed, verify before extracting.
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build/libs
cd build/libs
if [[ ! -e vpp-25.10.tar.gz ]]; then
    curl -L --fail --show-error --max-time 180 https://codeload.github.com/FDio/vpp/tar.gz/refs/tags/v25.10 -o vpp-25.10.tar.gz
fi
if [[ ! -e dpdk-23.11.tar.xz ]]; then
    curl -L --fail --show-error --max-time 180 https://fast.dpdk.org/rel/dpdk-23.11.tar.xz -o dpdk-23.11.tar.xz
fi
sha256sum -c - <<'HASHES'
e3165f0209ae41d439d76ac6da11491eb07c7cecae199d7d9ed228155f4c9fcf  vpp-25.10.tar.gz
64fa58fdfc9e9510e8e414e3bedd165bd3d4ca465a231b280323f83cd53fd865  dpdk-23.11.tar.xz
HASHES
if [[ ! -d vpp-25.10 ]]; then tar -xf vpp-25.10.tar.gz; fi
if [[ ! -d dpdk-23.11 ]]; then tar -xf dpdk-23.11.tar.xz; fi
