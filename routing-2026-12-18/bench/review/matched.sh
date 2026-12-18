#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
g++ -static -std=c++20 -O3 -march=x86-64-v3 -Wall -Wextra -Werror "$@" bench/review/matched.cpp build/vpp.o build/dpdk.o -o build/matched
