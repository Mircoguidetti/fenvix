#!/bin/bash
# All the checks on the 3x3 for one program, once the pieces are built (README.md): model from reset to the end; every cycle against
# the same Verilog in Verilator and against the published Verilog; whole final state by name.
# Usage: bash check_3x3.sh N [THREADS]       N: 2, 4 or 32 (mt-mm_N). W=/tmp/lr10p: working folder
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; DEMO=${DEMO:-/home/claude/ext/demo}; W=${W:-/tmp/lr10p}
PYTHON=${PYTHON:-$S/venv-o8/bin/python}; words=$DEMO/workloads/src/chipyard-common/bench/mt-mm/mt-mm_$1.hex; t=$W/3x3/check-$1
bash "$HERE/count_cycles.sh" BigRocket3x3CoreMeshConfig "$W/original-3x3" "$1" | grep -v finish &
"$W/3x3/vl/run_verilator" "$words" 600000 "$t.reference" & "$W/run_model" "$W/3x3/all.fnxm" "$words" --cycles 600000 --threads "${2:-2}" --trace "$t.txt" --state "$t.state"
wait %1; wait %2
python3 -I "$HERE/compare.py" "$t.txt" "$t.reference"
python3 -I "$HERE/compare.py" "$t.txt" "$W/original-3x3/bus-$1.txt" --original
"$PYTHON" -I "$HERE/compare_state.py" "$W/v4/lab/rtl-fpga" "$W/3x3" "$W/3x3/all" "$t.state" "$words" $(($(wc -l < "$t.txt") - 1))
