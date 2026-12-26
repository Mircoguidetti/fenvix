#!/bin/bash
# Can the compiler for 8 FPGAs of multi-fpga/ take a chip with the UVM packet logic inside, and is the program equal to the chip?
# Usage: bash pl_packets_new_compiler.sh CONFIG OUT_DIR TORUS     e.g. BigRocket3x3CoreMeshConfig /tmp/pl/3x3 6x6
# The steps up to chip.fnx are the ones of uvm-ring-sum/chip.sh; then multi-fpga/ as it is, without and with the lane, dead state kept.
# The chip has no license: OUT_DIR stays outside the repository.
set -euo pipefail
R0=$(cd "$(dirname "$0")/../.." && pwd); RS=$R0/uvm-ring-sum; CFG=$1; mkdir -p "$2"; W=$(cd "$2" && pwd); TORUS=$3
source "$RS/base.sh"; A=$BASE/uvm-attach; source "$FNX_STRUMENTI/ambiente.sh"; PY="$FNX_STRUMENTI/venv-o8/bin/python -B"
if [ ! -s "$W/chip.fnx" ]; then
  bash "$BASE/uvm-reference-bench/prepare.sh" "$CFG" "$W/chip"
  N=$(cat "$W/chip/tiles.txt"); python3 "$A/pk_top.py" "$N" > "$W/pktop.sv"; bash "$RS/rtl/convert.sh" "$W/logic" "$N"
  { echo "$W/logic/bench_types.sv"; echo "$RS/rtl/pk_ring_sum.sv"; ls "$BASE"/uvm-packets/rtl/pk_watch.sv "$RS"/rtl/pk_{slave,tile}.sv "$W/logic/pk_logic_$N.sv" "$W"/chip/src/*.sv "$W"/chip/src/*.v "$W/pktop.sv"; } > "$W/sources.txt"
  begin=$(date +%s)
  python3.11 -I "$BASE/lr10-fnxir/converti_lr10.py" verilog --top PkTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 $(cat "$W/sources.txt") -o "$W/both.fnx" > "$W/convert.log" 2>&1 \
    || { tail -5 "$W/convert.log" | cut -c1-600; exit 1; }
  grep -m1 '^PkTop:' "$W/convert.log"; echo "converted in $(($(date +%s) - begin)) s"
  python3 "$A/lookahead.py" "$FERMO/lab/rtl-fpga/fase1/fnxir" "$W/both.fnx" "$W/chip.fnx"
fi
for kind in none lane; do
  begin=$(date +%s); extra=; [ $kind = none ] || extra=--lane
  $PY "$R0/multi-fpga/compile_multi.py" "$W/chip.fnx" --fpgas 8 --torus "$TORUS" --memories-every 4 --seeds 1 --exchange 1919 --L 5 --levels 3 $extra --keep-dead-state \
    --work "$W/work" --processes 2 --out "$W/$kind" > "$W/$kind.log" 2>&1 || { echo "$kind: refused: $(tail -1 "$W/$kind.log" | cut -c1-600)"; continue; }
  echo "$kind: compiled in $(($(date +%s) - begin)) s: $(python3 -c "import json,sys; r=json.load(open(sys.argv[1])); print({k: r[k] for k in ('cycles','cycles_reactive','early_reads','exchange_tolerated') if k in r})" "$W/$kind.report.json" | cut -c1-600)"
  $PY "$R0/multi-fpga/run_chip.py" "$W/chip.fnx" "$W/$kind" --cycles 100 2>&1 | tail -3 | cut -c1-400 || true
done
