#!/bin/bash
# PkTop in Verilator as a shared library, for the comparison at every cycle. Usage: bash shadow.sh OUT_DIR (made by chip.sh)  -> OUT_DIR/shadow.so
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=$(cd "$1" && pwd); source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
rm -rf "$W/shadow"
verilator --cc --vpi --public-flat-rw --x-initial 0 --x-assign 0 --no-timing --output-groups 24 -Wno-fatal -Wno-lint -Wno-style --top-module PkTop --Mdir "$W/shadow" \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -CFLAGS "-fPIC -fno-gnu-unique" $(cat "$W/sources.txt") > "$W/shadow.log" 2>&1 || { grep -m5 -E '^%Error' "$W/shadow.log"; exit 1; }
make -s -C "$W/shadow" -f VPkTop.mk -j "${JOBS:-4}" OPT_FAST=-O1 OPT_SLOW=-O0 OPT_GLOBAL=-O1 libVPkTop >> "$W/shadow.log" 2>&1 || { tail -3 "$W/shadow.log"; exit 1; }
I=$(verilator --getenv VERILATOR_ROOT)/include
g++ -shared -fPIC -O1 -std=c++20 -fno-gnu-unique -Wl,-Bsymbolic -DTOP=VPkTop -DTOP_NAME='"PkTop"' -DTOP_H='"VPkTop.h"' -I"$HERE" -I"$W/shadow" -I"$I" -I"$I/vltstd" "$HERE/shadow.cpp" \
  -Wl,--whole-archive "$W/shadow/libVPkTop.a" "$W/shadow/libverilated.a" -Wl,--no-whole-archive -pthread -o "$W/shadow.so"
