#!/bin/bash
# The packet logic with the sums through the converter of lr10, by itself: uvm-packets/rtl/convert.sh with the files of this folder.
# Prints operations, registers and memories. Usage: bash convert.sh OUT_DIR TILES...
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/../base.sh"; OUT=$1; shift; mkdir -p "$OUT"; OUT=$(cd "$OUT" && pwd); source "$FNX_STRUMENTI/ambiente.sh"
python3 -I -c "import sys; sys.dont_write_bytecode = True; sys.path.insert(0, '$BASE/uvm-reference-bench'); import tile_port; print(tile_port.gen_sv(), end='')" > "$OUT/tile_tl.svh"
sed -e "/tile_tl.svh/{r $OUT/tile_tl.svh
d}" "$BASE/uvm-reference-bench/uvm/bench_types.sv" > "$OUT/bench_types.sv"
for n in "$@"; do
  python3 -I "$BASE/uvm-packets/rtl/gen_logic.py" "$n" > "$OUT/pk_logic_$n.sv"
  python3.11 -I "$BASE/lr10-fnxir/converti_lr10.py" verilog --top pk_logic "$OUT/bench_types.sv" "$BASE/uvm-packets/rtl/pk_watch.sv" "$HERE"/pk_{ring_sum,slave,tile}.sv \
    "$OUT/pk_logic_$n.sv" -o "$OUT/logic_$n.fnx" > "$OUT/convert_$n.log" 2>&1 || { echo "tiles $n: NOT CONVERTED"; tail -15 "$OUT/convert_$n.log" | cut -c1-400; exit 1; }
  echo "tiles $n: $(grep -c '^%' "$OUT/logic_$n.fnx") operations, $(grep -c '^reg ' "$OUT/logic_$n.fnx") registers, $(grep -c '^mem ' "$OUT/logic_$n.fnx") memories"
done
