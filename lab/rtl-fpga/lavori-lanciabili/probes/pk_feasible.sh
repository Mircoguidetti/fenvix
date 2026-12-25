#!/bin/bash
# Can the engine's compiler take a chip and the packet logic together? 3x3 chip, 6 cores. Values are NOT compared with Verilator.
# Usage: bash pk_feasible.sh NEW_FOLDER   (about 5 minutes; the unlicensed chip stays in the folder, outside the repository)
# Before: installa.sh, then: python3 -m venv $S/venv-o8 && $S/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6 (S = /home/claude/strumenti)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$(cd "$HERE/../.." && pwd); mkdir -p "$(dirname "$1")"; mkdir "$1"; W=$(cd "$1" && pwd)
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$FNX_STRUMENTI/ambiente.sh"; export FERMO=${FERMO:-/tmp/fermo}
bash "$R/uvm-reference-bench/prepare.sh" BigRocket3x3CoreMeshConfig "$W/chip"
python3 "$HERE/pk_top.py" 6 > "$W/pktop.sv"
cd "$R"
bash uvm-packets/rtl/convert.sh "$W/logic" 6
L=uvm-packets/rtl
python3.11 -I lr10-fnxir/converti_lr10.py verilog --top PkTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 \
  "$W/logic/bench_types.sv" "$R"/$L/pk_{watch,slave,tile}.sv "$W/logic/pk_logic_6.sv" "$W"/chip/src/*.sv "$W"/chip/src/*.v "$W/pktop.sv" \
  -o "$W/both.fnx" > "$W/convert.log" 2>&1 || { tail -5 "$W/convert.log"; exit 1; }
grep -m1 '^PkTop:' "$W/convert.log"
mkdir "$W/v4"; git -C "$R/../.." archive a5e90ee0 lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$W/v4"
V4=$W/v4 bash lr10-program/compile.sh "$W/both.fnx" "$W/prog" 6x6 --tieni-stato-morto | tail -8
