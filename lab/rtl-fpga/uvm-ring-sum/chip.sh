#!/bin/bash
# uvm-attach/chip.sh with the packet logic of this folder; everything else comes from the fixed commits of base.sh.
# From the published Verilog to what the engine runs: chip and packet logic together, stop_next, program for 8 FPGAs.
# Usage: bash chip.sh CONFIG OUT_DIR TORUS [faulty]      e.g. BigRocket3x3CoreMeshConfig /tmp/ua/3x3 6x6
# Makes OUT_DIR/{chip,pktop.sv,sources.txt,chip.fnx,prog.fnxm}. The chip has no license: OUT_DIR stays outside the repository.
# Before: installa.sh, and the environment venv-o8 (docs/rtl-fpga/uvm-ring-sum/RISULTATI.md).
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/base.sh"; R=$BASE; A=$BASE/uvm-attach; CFG=$1; mkdir -p "$2"; W=$(cd "$2" && pwd); TORUS=$3; F=${4:-}
source "$FNX_STRUMENTI/ambiente.sh"
bash "$R/uvm-reference-bench/prepare.sh" "$CFG" "$W/chip" $F
[ -z "$F" ] || python3 -I "$A/faults_convertible.py" "$W/chip" hits
N=$(cat "$W/chip/tiles.txt")
python3 "$A/pk_top.py" "$N" $F > "$W/pktop.sv"
bash "$HERE/rtl/convert.sh" "$W/logic" "$N"
ls "$W"/logic/bench_types.sv "$R"/uvm-packets/rtl/pk_watch.sv "$HERE"/rtl/pk_{ring_sum,slave,tile}.sv "$W/logic/pk_logic_$N.sv" "$W"/chip/src/*.sv "$W"/chip/src/*.v "$W/pktop.sv" | grep -v fnx_fault_pkg > "$W/order.txt"
{ grep bench_types "$W/order.txt"; grep pk_ring_sum "$W/order.txt"; grep -vE 'bench_types|pk_ring_sum' "$W/order.txt"; } > "$W/sources.txt"
python3.11 -I "$R/lr10-fnxir/converti_lr10.py" verilog --top PkTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 $(cat "$W/sources.txt") \
  -o "$W/both.fnx" > "$W/convert.log" 2>&1 || { tail -5 "$W/convert.log" | cut -c1-600; exit 1; }
grep -m1 '^PkTop:' "$W/convert.log"
python3 "$A/lookahead.py" "$FERMO/lab/rtl-fpga/fase1/fnxir" "$W/both.fnx" "$W/chip.fnx"
V4=$V4 bash "$R/lr10-program/compile.sh" "$W/chip.fnx" "$W/prog" "$TORUS" --tieni-stato-morto > "$W/compile.log" 2>&1 || { tail -5 "$W/compile.log"; exit 1; }
grep -E '^(controllo|VCPL|MISURA|compiled)' "$W/compile.log" | cut -c1-200
[ ! -s "$W/prog.tolti.txt" ] || { echo "the compiler removed state"; exit 1; }
python3 "$A/early_reads.py" "$FERMO/lab/rtl-fpga/fase1/fnxir" "$W/prog.lavoro/chip.fnx"
sha256sum "$W"/{chip.fnx,prog.fnxm} | sed "s|$W/||"
