#!/bin/bash
# The 3x3 (6 cores), built with the scripts of lr10-program: converted and compiled chip, whose fingerprints must be the ones saved there, the
# same Verilog in Verilator and the published chip. Then the random states for the faults. Usage: bash build_3x3.sh     after setup.sh
# What is there already is checked and not built again.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); P=$HERE/../lr10-program; S=${FNX_STRUMENTI:-/home/claude/strumenti}; W=${W:-/tmp/lr10p}
export DEMO=${DEMO:-/home/claude/ext/demo} FERMO=$W/pinned V4=$W/v4
[ -f "$W/3x3/chip.fnx" ] || bash "$P/convert.sh" BigRocket3x3CoreMeshConfig "$W/3x3"
[ -f "$W/3x3/all.fnxm" ] || bash "$P/compile.sh" "$W/3x3/chip.fnx" "$W/3x3/all" 6x6 --tieni-stato-morto
for f in chip.fnx all.fnxp.json all.fnxp.bin all.fnxm; do
  right=$(awk -v n="/tmp/lr10p/3x3/$f" '$2 == n {print $1}' "$P/results/3x3-convert.txt")
  [ -n "$right" ] && [ "$(sha256sum < "$W/3x3/$f" | cut -d' ' -f1)" = "$right" ] || { echo "DIFFERENT fingerprint: $f"; exit 1; }
  echo "same fingerprint as lr10-program: $f"
done
[ -x "$W/3x3/vl/run_verilator" ] || bash "$P/build_verilator.sh" "$W/3x3"
[ -x "$W/original-3x3/obj/VMain" ] || bash "$P/count_cycles.sh" BigRocket3x3CoreMeshConfig "$W/original-3x3" 2
states() { "$S/venv-o8/bin/python" "$HERE/states.py" "$W/v4/lab/rtl-fpga" "$W/3x3/all.lavoro/chip.fnx" "$W/3x3/all" "$W/3x3/states-$1.new" "${@:2}" \
  && mv "$W/3x3/states-$1.new" "$W/3x3/states-$1.bin"; }
states random --cycles 60 --seed 1 --every 10 & a=$!
states low --cycles 60 --seed 2 --every 10 --reset-low & b=$!
states many --cycles 300 --seed 3 --every 1 --reset-low & c=$!
wait $a; wait $b; wait $c
