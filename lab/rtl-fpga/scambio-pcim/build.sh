#!/bin/bash
# Builds the bench in Verilator. Usage: build.sh <output folder> [rtl folder] [POS0 in hexadecimal]
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); D=$1; R=${2:-$HERE/rtl}; P=${3:-000000}
mkdir -p "$D"
verilator --cc --exe --build -j "${J:-2}" --x-assign unique --x-initial unique -Wno-fatal -O3 "-GPOS0=24'h$P" \
  -CFLAGS "-O2 -std=c++17 -msse4.2 -DPOS0=0x$P" "-I$R" --top-module fnxs_exchange --Mdir "$D" \
  "$R/fnxs_exchange.sv" "$R/fnxs_send.sv" "$R/fnxs_receive.sv" "$HERE/bench/bench.cpp" -o bench > "$D/build.log" 2>&1 \
  || { grep -E "rror" "$D/build.log" | head -20; exit 1; }
