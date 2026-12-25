#!/bin/bash
# From the published Verilog to what the engine runs: chip and packet logic together, stop_next, program for 8 FPGAs.
# Usage: bash chip.sh CONFIG OUT_DIR TORUS [faulty]      e.g. BigRocket3x3CoreMeshConfig /tmp/ua/3x3 6x6
# Makes OUT_DIR/{chip,pktop.sv,sources.txt,chip.fnx,prog.fnxm}. The chip has no license: OUT_DIR stays outside the repository.
# Before: installa.sh, and the environment venv-o8 (docs/rtl-fpga/uvm-attach/RISULTATI.md).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$(cd "$HERE/.." && pwd); CFG=$1; mkdir -p "$2"; W=$(cd "$2" && pwd); TORUS=$3; F=${4:-}
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$FNX_STRUMENTI/ambiente.sh"; export FERMO=${FERMO:-/tmp/fermo}; V4=${V4:-/tmp/ua/v4}
bash "$R/uvm-reference-bench/prepare.sh" "$CFG" "$W/chip" $F
[ -z "$F" ] || python3 -I "$HERE/faults_convertible.py" "$W/chip" hits
N=$(cat "$W/chip/tiles.txt")
python3 "$HERE/pk_top.py" "$N" $F > "$W/pktop.sv"
bash "$R/uvm-packets/rtl/convert.sh" "$W/logic" "$N"
ls "$W"/logic/bench_types.sv "$R"/uvm-packets/rtl/pk_{watch,slave,tile}.sv "$W/logic/pk_logic_$N.sv" "$W"/chip/src/*.sv "$W"/chip/src/*.v "$W/pktop.sv" | grep -v fnx_fault_pkg > "$W/order.txt"
{ grep bench_types "$W/order.txt"; grep -v bench_types "$W/order.txt"; } > "$W/sources.txt"
python3.11 -I "$R/lr10-fnxir/converti_lr10.py" verilog --top PkTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 $(cat "$W/sources.txt") \
  -o "$W/both.fnx" > "$W/convert.log" 2>&1 || { tail -5 "$W/convert.log" | cut -c1-600; exit 1; }
grep -m1 '^PkTop:' "$W/convert.log"
python3 "$HERE/lookahead.py" "$FERMO/lab/rtl-fpga/fase1/fnxir" "$W/both.fnx" "$W/chip.fnx"
[ -d "$V4/docs" ] || { mkdir -p "$V4"; git -C "$R/../.." archive a5e90ee0 lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$V4"; }
V4=$V4 bash "$R/lr10-program/compile.sh" "$W/chip.fnx" "$W/prog" "$TORUS" --tieni-stato-morto > "$W/compile.log" 2>&1 || { tail -5 "$W/compile.log"; exit 1; }
grep -E '^(controllo|VCPL|MISURA|compiled)' "$W/compile.log" | cut -c1-200
[ ! -s "$W/prog.tolti.txt" ] || { echo "the compiler removed state"; exit 1; }
python3 "$HERE/early_reads.py" "$FERMO/lab/rtl-fpga/fase1/fnxir" "$W/prog.lavoro/chip.fnx"
sha256sum "$W"/{chip.fnx,prog.fnxm} | sed "s|$W/||"
