#!/bin/bash
# One program on the 3x3 (6 cores): model from reset to the end; every cycle against the same Verilog in Verilator and against the published
# Verilog; whole final state by name; registers and memories that moved. As lr10-program/check_3x3.sh, for any program.
# Usage: bash check_3x3.sh NAME [THREADS]      W/3x3/NAME.hex -> W/3x3/NAME.* (traces, state, save)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); P=$HERE/../lr10-program; S=${FNX_STRUMENTI:-/home/claude/strumenti}; W=${W:-/tmp/lr10p}; t=$W/3x3/$1
bash "$HERE/run_published.sh" "$W/original-3x3" "$t.hex" "$t.bus" > "$t.published.log" 2>&1 & a=$!
"$W/3x3/vl/run_verilator" "$t.hex" 2000000 "$t.reference" > "$t.verilator.log" 2>&1 & b=$!
"$W/run_model" "$W/3x3/all.fnxm" "$t.hex" --cycles 2000000 --threads "${2:-2}" --trace "$t.txt" --state "$t.state" --save "$t.saved" && c=0 || c=$?
wait $a && wait $b && [ $c = 0 ] || { tail -3 "$t.published.log" "$t.verilator.log"; echo "a run did not end well (model: $c)"; exit 1; }
cat "$t.published.log" "$t.verilator.log"
python3 -I "$P/compare.py" "$t.txt" "$t.reference" & a=$!
python3 -I "$P/compare.py" "$t.txt" "$t.bus" --original & b=$!
"$S/venv-o8/bin/python" -I "$P/compare_state.py" "$W/v4/lab/rtl-fpga" "$W/3x3" "$W/3x3/all" "$t.state" "$t.hex" $(($(wc -l < "$t.txt") - 1)) & c=$!
wait $a; wait $b; wait $c
python3 -I "$HERE/moved.py" "$W/3x3/all" "$t.saved" 6
sha256sum "$t.hex" "$t.bus" "$t.txt" "$t.state" | sed "s#$W/##"
