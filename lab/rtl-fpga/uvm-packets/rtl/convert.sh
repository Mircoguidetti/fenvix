#!/bin/bash
# Passes the synthesizable half through the converter of lr10 (lr10-fnxir/converti_lr10.py on the code fixed at 8581e1fc, as lr10 was)
# and prints operations, registers and memories. Usage: bash convert.sh OUT_DIR TILES...
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); OUT=$1; shift; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd)
R=$(git -C "$HERE" rev-parse --show-toplevel); export FERMO=${FERMO:-/tmp/fermo}
[ -d "$FERMO/lab/rtl-fpga" ] || { mkdir -p "$FERMO"; git -C "$R" archive 8581e1fc lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$FERMO"; }
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
python3 -I -c "import sys; sys.dont_write_bytecode = True; sys.path.insert(0, '$HERE/../../uvm-reference-bench'); import tile_port; print(tile_port.gen_sv(), end='')" > "$OUT/tile_tl.svh"
# the converter reads plain files: the include is put in place
sed -e "/tile_tl.svh/{r $OUT/tile_tl.svh
d}" "$HERE/../../uvm-reference-bench/uvm/bench_types.sv" > "$OUT/bench_types.sv"
PY=$(command -v python3.11 || command -v python3)
for n in "$@"; do
  python3 -I "$HERE/gen_logic.py" "$n" > "$OUT/pk_logic_$n.sv"
  "$PY" -I "$R/lab/rtl-fpga/lr10-fnxir/converti_lr10.py" verilog --top pk_logic "$OUT/bench_types.sv" "$HERE/pk_watch.sv" "$HERE/pk_slave.sv" \
    "$HERE/pk_tile.sv" "$OUT/pk_logic_$n.sv" -o "$OUT/logic_$n.fnx" > "$OUT/convert_$n.log" 2>&1 || { echo "tiles $n: NOT CONVERTED"; tail -15 "$OUT/convert_$n.log" | cut -c1-400; exit 1; }
  echo "tiles $n: $(grep -c '^%' "$OUT/logic_$n.fnx") operations, $(grep -c '^reg ' "$OUT/logic_$n.fnx") registers, $(grep -c '^mem ' "$OUT/logic_$n.fnx") memories"
done
