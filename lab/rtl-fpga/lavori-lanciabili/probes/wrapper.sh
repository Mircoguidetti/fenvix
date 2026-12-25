#!/bin/bash
# Does genera.py make the wrapper of the 6-core chip of the reference bench? The random comparison with Verilator is skipped.
# Usage: bash wrapper.sh NEW_FOLDER   (about 30 minutes; the unlicensed chip stays in the folder, outside the repository)
set -euo pipefail
R=$(cd "$(dirname "$0")/../.." && pwd); mkdir "$1"; W=$(cd "$1" && pwd)
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$FNX_STRUMENTI/ambiente.sh"; export FERMO=${FERMO:-/tmp/fermo}
[ -d "$FERMO/lab/rtl-fpga" ] || { mkdir -p "$FERMO"; git -C "$R/../.." archive 8581e1fc lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$FERMO"; }
bash "$R/uvm-reference-bench/prepare.sh" BigRocket3x3CoreMeshConfig "$W/chip"
echo "wires set to z, now 0: $(grep -c "'bz;" "$W/chip/src/DCache.sv")"; sed -i "s/'bz;/'h0;/" "$W/chip/src/DCache.sv"
cd "$R"
python3.11 -I lr10-fnxir/converti_lr10.py verilog --top FnxTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 \
  "$W"/chip/src/*.sv "$W"/chip/src/*.v -o "$W/chip.fnx" > "$W/convert.log" 2>&1 || { tail -5 "$W/convert.log"; exit 1; }
begin=$SECONDS; rc=0
"$FNX_STRUMENTI/venv/bin/python" -I g1-g2/genera.py --top FnxTop --fnx "$W/chip.fnx" --verilog "$W"/chip/src/*.sv "$W"/chip/src/*.v \
  --accetta-rapporto --senza-confronto -o "$W/wrapper" > "$W/genera.log" 2>&1 || rc=$?
tail -c 1500 "$W/genera.log"; echo "genera.py exit $rc, $((SECONDS - begin)) s"; exit $rc
