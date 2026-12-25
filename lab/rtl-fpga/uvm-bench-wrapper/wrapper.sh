#!/bin/bash
# The wrapper of one chip of chips.sh. Usage: bash wrapper.sh WORK zero|fault CYCLES [NEW_OUT]   (CYCLES of each run of the random comparison)
# CYCLES 0: without the comparison, only to start other work before the real one is ready (the hashes in the summary then say if they are the same).
# Result: the new folder WORK/zero.wrapper or WORK/fault.wrapper. Needs python3.11 (see converti_lr10.py).
source "$(dirname "$0")/common.sh"; W=$(cd "$1" && pwd); C=$2; O=${4:-$W/$C.wrapper}; mkdir "$O"
begin=$SECONDS
python3.11 -I "$HERE/convert.py" "$LR10" "$O/report.json" verilog --top FnxTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 \
  "$W/$C"/src/*.sv "$W/$C"/src/*.v -o "$O/chip.fnx" > "$O/convert.log" 2>&1 || { tail -5 "$O/convert.log" | quote; exit 1; }
echo "converted in $((SECONDS - begin)) s"; begin=$SECONDS; rc=0
"$PY" -I "$HERE/genera_fast.py" "$G12" --top FnxTop --fnx "$O/chip.fnx" --rapporto "$O/report.json" --accetta-rapporto \
  --verilog "$W/conditions.v" "$W/$C"/src/*.sv "$W/$C"/src/*.v $([ "$3" = 0 ] && echo --senza-confronto || echo "--cicli-confronto $3") -o "$O" > "$O/genera.log" 2>&1 || rc=$?
[ $rc = 0 ] || tail -c 1500 "$O/genera.log" | quote
echo "genera.py exit $rc, $((SECONDS - begin)) s"; [ $rc = 0 ] || exit $rc
python3 -I "$HERE/wrapper_summary.py" "$O"
