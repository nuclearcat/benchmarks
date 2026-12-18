#!/bin/bash
set -euo pipefail
cd -P -- "$(dirname -- "$0")/.."
here=$PWD
cd ../routing-2026-12-18/data
echo 'd8fac51de6efde59eaf37113a390bf4a94f79039309825ed3c4ae272bdfe3048  full.txt' | sha256sum -c -
"$here/build/tables" "$here/build"
cd "$here/build"
sha256sum matched scatter100k.routes real100k.routes full.routes > native.sha256
tar -cf - matched scatter100k.routes real100k.routes full.routes native.sha256 | gzip -1n > native.tar.gz
