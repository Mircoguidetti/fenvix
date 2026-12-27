#!/bin/bash
# The 6-core chip: converted (the fingerprint is the one of lr10-program), compiled for 8 FPGAs without the lane and with it, all its state kept; the same Verilog
# and the published one in Verilator. What is there already is not built again; the programs are, if the compiler has changed. Usage: bash build_3x3.sh      after setup.sh      -> W/3x3/none.*, W/3x3/lane.*
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; P=$LAB/lr10-program; d=$W/3x3
[ -f "$d/chip.fnx" ] || bash "$P/convert.sh" BigRocket3x3CoreMeshConfig "$d" | cut -c1-300
right=$(awk '$2 == "/tmp/lr10p/3x3/chip.fnx" {print $1}' "$P/results/3x3-convert.txt")
[ -n "$right" ] && [ "$(sha256sum < "$d/chip.fnx" | cut -d' ' -f1)" = "$right" ] || { echo "DIFFERENT fingerprint: chip.fnx"; exit 1; }
compiler=$( (find "$LAB" "$LAB/../../docs/rtl-fpga" -type f \( -name '*.py' -o -name '*.cpp' -o -name '*.h' -o -name '*.csv' \) -not -path "*/lr10-v4-run/*" -not -path '*/build/*' | LC_ALL=C sort | xargs -d '\n' cat
  cat "$HERE/build_3x3.sh" "$d/chip.fnx") | sha256sum)               # a program is kept as long as these are the same
for kind in none lane; do
  [ "$(cat "$d/$kind.compiler" 2>/dev/null)" = "$compiler" ] || $PY "$LAB/multi-fpga/compile_multi.py" "$d/chip.fnx" --fpgas 8 --torus 6x6 --memories-every 4 --seeds 1 --exchange 1919 --transport 2032 --levels 3 --L 5 \
    $([ $kind = none ] || echo --lane) --keep-dead-state --work "$d/work" --processes 2 --out "$d/$kind" | cut -c1-600
  echo "$compiler" > "$d/$kind.compiler"; $PY "$HERE/export.py" "$d/$kind" "$d/$kind.run"; sha256sum "$d/$kind".fnx?.* "$d/$kind.run" | sed "s#$W/##"
done
[ -x "$d/vl/run_verilator" ] || bash "$P/build_verilator.sh" "$d"
[ -x "$W/original-3x3/obj/VMain" ] || bash "$P/count_cycles.sh" BigRocket3x3CoreMeshConfig "$W/original-3x3" 2
