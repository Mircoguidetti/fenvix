#!/bin/bash
# R1 and the reference side of R2: the published chip with a 64 KiB memory in Verilator 5.054, one thread, with the options of
# n4-memoria/a4/corsa_a4.sh. For every program: cycle of "Test passed", time, peak memory, and the two buses at every cycle.
# Usage: bash count_cycles.sh CONFIG OUT N...      e.g. BigRocket10x10CoreMeshConfig /tmp/lr10p/original-10x10 2 4
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; DEMO=${DEMO:-/home/claude/ext/demo}
config=$1; out=$2; shift 2
source "$S/ambiente.sh"
[ "$(git -C "$DEMO" rev-parse HEAD)" = 46cb8a77c078a2ff19369894f2f8b80c55cd0037 ]
ulimit -v 12000000
if [ ! -x "$out/obj/VMain" ]; then
  [ -d "$DEMO/workloads/src/rocket/$config" ] || { echo "no chip $config"; exit 1; }
  rm -rf "$out/src" "$out/obj"; mkdir -p "$out"; python3 -I "$HERE/prepare_original.py" "$DEMO" "$config" "$out/src"
  cd "$out"; ls src/*.sv src/*.v > files.f; s=$(date +%s)
  python3 -I "$HERE/peak.py" verilator verilator --cc --exe -O3 --x-assign 0 --top Main --Mdir obj --threads 1 \
    -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 -URANDOMIZE_GARBAGE_ASSIGN -URANDOMIZE_MEM_INIT -Wno-WIDTH \
    -Wno-fatal "$DEMO/workloads/common/VHarness.cpp" -f files.f > verilator.log 2>&1 || { tail -5 verilator.log; exit 1; }
  m=$(date +%s); echo "$config verilator $((m - s)) s, $(tail -1 verilator.log)"
  make -C obj -f VMain.mk -j "${JOBS:-4}" OPT_FAST=-O1 OPT_SLOW=-O1 OPT_GLOBAL=-O1 > make.log 2>&1 || { tail -5 make.log; exit 1; }
  echo "$config C++ $(($(date +%s) - m)) s"
fi
cd "$out"
for n in "$@"; do
  echo "== $config mt-mm_$n"
  python3 -I "$HERE/peak.py" run ./obj/VMain +binary="$DEMO/workloads/src/chipyard-common/bench/mt-mm/mt-mm_$n.hex" \
    +max-cycles=1000000 +bus="$out/bus-$n.txt" 2>&1
done
