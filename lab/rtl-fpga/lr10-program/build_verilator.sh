#!/bin/bash
# Builds run_verilator for a converted chip: the same Verilog files given to the converter (OUT/src). State starts at 0 as in FNX-IR.
# Usage: bash build_verilator.sh OUT        -> OUT/vl/run_verilator
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"
ulimit -v 12000000
cd "$1"; rm -rf vl; mkdir vl
python3 -I - "$HERE" <<'P'
import sys
sys.path.insert(0, sys.argv[1])
from harness import OUTPUTS
for kind in ('NAME', 'VALUE'):
    with open('vl/ports_' + kind.lower() + 's.inc', 'w') as h:
        h.write(''.join(f'{kind}({n}, {(w + 3) // 4})\n' for n, w in OUTPUTS))
P
s=$(date +%s)
python3 -I "$HERE/peak.py" verilator verilator --cc --exe -O3 --x-assign 0 --x-initial 0 --top FnxTop --Mdir vl --threads 1 \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -Wno-WIDTH -Wno-fatal -CFLAGS "-I$HERE -I$PWD/vl" -o run_verilator \
  "$HERE/run_verilator.cpp" src/*.sv src/*.top.mems.v > vl/verilator.log 2>&1 || { tail -5 vl/verilator.log; exit 1; }
tail -1 vl/verilator.log; m=$(date +%s)
make -C vl -f VFnxTop.mk -j "${JOBS:-4}" OPT_FAST=-O1 OPT_SLOW=-O1 OPT_GLOBAL=-O1 > vl/make.log 2>&1 || { tail -5 vl/make.log; exit 1; }
echo "verilator $((m - s)) s, C++ $(($(date +%s) - m)) s"
