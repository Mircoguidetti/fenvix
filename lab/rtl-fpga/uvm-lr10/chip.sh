#!/bin/bash
# The chip with the UVM packet logic for the first TILES cores inside, as FNX-IR. The steps of lavori-lanciabili/probes/pl_packets_new_compiler.sh, with fewer watched cores than the chip has.
# Usage: bash chip.sh CONFIG OUT_DIR TILES [faulty]    e.g. BigRocket10x10CoreMeshConfig /tmp/ul/c22 20      -> OUT_DIR/{chip,logic,pktop.sv,sources.txt,chip.fnx}
#   Agents of the bench: mem, mmio, then one for each core, so N agents watch N - 2 cores (none with 1 and 2).
# The chip has no license: OUT_DIR stays outside the repository.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); RS=$HERE/../uvm-ring-sum; CFG=$1; mkdir -p "$2"; W=$(cd "$2" && pwd); T=$3; F=${4:-}
source "$RS/base.sh"; A=$BASE/uvm-attach; source "$FNX_STRUMENTI/ambiente.sh"
bash "$BASE/uvm-reference-bench/prepare.sh" "$CFG" "$W/chip" $F
[ -z "$F" ] || python3 -I "$A/faults_convertible.py" "$W/chip" hits
N=$(cat "$W/chip/tiles.txt"); [ "$T" -le "$N" ]; echo "$T" > "$W/watched.txt"
python3 "$A/pk_top.py" "$T" $F > "$W/pktop.sv"; [ "$(grep -o "\.cores(8'd$T)" "$W/pktop.sv" | wc -l)" = 1 ]
sed -i "s/\.cores(8'd$T)/.cores(8'd$N)/" "$W/pktop.sv"                  # the logic wants the cores of the chip, watched or not (pk_logic.sv)
bash "$RS/rtl/convert.sh" "$W/logic" "$T"
ls "$W"/logic/bench_types.sv "$BASE"/uvm-packets/rtl/pk_watch.sv "$RS"/rtl/pk_{ring_sum,slave,tile}.sv "$W/logic/pk_logic_$T.sv" "$W"/chip/src/*.sv "$W"/chip/src/*.v "$W/pktop.sv" | grep -v fnx_fault_pkg > "$W/order.txt"
{ grep bench_types "$W/order.txt"; grep pk_ring_sum "$W/order.txt"; grep -vE 'bench_types|pk_ring_sum' "$W/order.txt"; } > "$W/sources.txt"
begin=$(date +%s)
python3 "$FERMO/lab/rtl-fpga/fase1/rocket/misura_albero.py" --tetto "${LIMIT:-14}" /usr/bin/python3.11 -I "$BASE/lr10-fnxir/converti_lr10.py" verilog --top PkTop \
  -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 $(cat "$W/sources.txt") -o "$W/both.fnx" > "$W/convert.log" 2>&1 || { tail -5 "$W/convert.log" | cut -c1-600; exit 1; }
grep -m1 '^PkTop:' "$W/convert.log"; echo "converted in $(($(date +%s) - begin)) s"
python3 "$A/lookahead.py" "$FERMO/lab/rtl-fpga/fase1/fnxir" "$W/both.fnx" "$W/chip.fnx"
sha256sum "$W/chip.fnx" | cut -c1-64
