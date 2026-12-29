#!/bin/bash
# The chip of 6 cores, all watched, ready for check.sh and link_faults.sh: both programs, UVM, today's bench, the engine. Usage: bash six.sh DIR [faulty] KINDS...     KINDS: lane none
#   -> DIR/{bin,uvm,stage,p6.hex} and DIR/{good,faulty}/{chip.fnx,shadow.so,both,p-lane,p-none}; what is already there is not made again. The chip has no license: DIR stays outside the repository.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; D=$(cd "$1" && pwd); shift; source "$HERE/pinned.sh"; source "$FNX_STRUMENTI/ambiente.sh"; CFG=BigRocket3x3CoreMeshConfig F= S=good; [ "$1" != faulty ] || { F=faulty S=faulty; shift; }
C=$D/$S; mkdir -p "$C" "$D/bin"; quiet() { local log=$1; shift; "$@" > "$log" 2>&1 || { tail -5 "$log" | cut -c1-400; exit 1; }; }
[ -s "$C/chip.fnx" ] || bash "$HERE/chip.sh" $CFG "$C" 6 $F
[ -x "$D/bin/attach_engine" ] || g++ -std=c++20 -O2 -march=native -I"$HERE" -I"$HERE/../uvm-attach" -I"$V4RUN_DIR" "$HERE/engine_v4.cpp" -rdynamic -ldl -pthread -o "$D/bin/attach_engine"     # the name that run.sh knows
[ -s "$D/p6.hex" ] || python3 -I "$HERE/../uvm-reference-bench/sw/make_hex.py" "$D/p6.hex" 6 3
[ -d "$D/stage" ] || bash "$HERE/stage.sh" "$D/stage" 6
[ -x "$D/uvm/obj/Vtb" ] || quiet "$D/uvm.log" bash "$D/stage/uvm-ring-sum/build.sh" uvm "$C/chip" "$D/uvm"
[ -x "$C/both/obj/Vtb" ] || quiet "$C/both.log" bash "$BASE/uvm-packets/build.sh" both "$C/chip" "$C/both"
[ -s "$C/shadow.so" ] || bash "$BASE/uvm-attach/shadow.sh" "$C"
for k in "$@"; do P=$C/p-$k; mkdir -p "$P"
  { [ -s "$C/kept-$k-1.fnxp.json" ] && grep -qs "^EQUAL" "$C/kept-$k-1.check"; } || TORUS=6x6 KEEP=1 bash "$HERE/cycles.sh" "$C" 8 1 "$k" "$C/cycles.csv" kept
  "$FNX_STRUMENTI/venv-o8/bin/python" -B "$HERE/names.py" "$V4RUN_DIR" "$C/chip.fnx" "$C/kept-$k-1" --work "$C/work-kept" "$P/prog"
  ln -sf prog.run "$P/prog.fnxm"; ln -sf prog.names "$P/native.so"; ln -sf ../shadow.so "$P/shadow.so"            # the names that run.sh and check.sh of uvm-attach know
done
