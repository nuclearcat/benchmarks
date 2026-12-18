#!/bin/bash
set -euo pipefail
umask 077
cd -P -- "$(dirname -- "$0")"
exec python3 -B bench/run_test.py "$@"
