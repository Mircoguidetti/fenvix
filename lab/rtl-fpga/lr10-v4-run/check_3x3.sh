#!/bin/bash
# P2, and the part of P1 on the 6-core chip: the short program from reset to the end on 8 FPGAs, without the lane and with it. Every cycle against the same Verilog
# and the published one in Verilator, the whole state at the end by name; the same marks of the registers in the two programs at every cycle; a run in three pieces and one
# with a single thread are equal to the whole one. Usage: bash check_3x3.sh      after build_3x3.sh
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; P=$LAB/lr10-program; d=$W/3x3; t=$d/short
python3 -I "$LAB/lr10-all-cores/make_program.py" "$t.hex" 6 2 32
bash "$LAB/lr10-all-cores/run_published.sh" "$W/original-3x3" "$t.hex" "$t.bus"
"$d/vl/run_verilator" "$t.hex" 2000000 "$t.reference"
for kind in none lane; do
  echo "== $kind"; o=$t.$kind
  "$W/run_v4" "$d/$kind.run" "$t.hex" --cycles 2000000 --threads 4 --trace "$o.txt" --marks "$o.marks" --state "$o.state" --save "$o.saved"
  cycles=$(($(wc -l < "$o.txt") - 1))
  python3 -I "$P/compare.py" "$o.txt" "$t.reference" & a=$!
  python3 -I "$P/compare.py" "$o.txt" "$t.bus" --original & b=$!
  wait $a; wait $b
  $PY "$P/compare_state.py" "$LAB" "$d" "$d/$kind" "$o.state" "$t.hex" $cycles
  rm -f "$o".piece.*; resume=()                                      # the same run in three pieces
  for n in 20000 50001 2000000; do
    "$W/run_v4" "$d/$kind.run" "$t.hex" --cycles $n --threads 3 --trace "$o.piece.txt" --marks "$o.piece.marks" --state "$o.piece.state" --save "$o.piece.new" ${resume[@]+"${resume[@]}"} \
      > "$o.piece.log" && code=0 || code=$?
    [ $code = $([ $n = 2000000 ] && echo 0 || echo 3) ] || { cat "$o.piece.log"; exit 1; }
    mv "$o.piece.new" "$o.piece.saved"; resume=(--resume "$o.piece.saved")
  done
  for x in txt marks state saved; do cmp "$o.$x" "$o.piece.$x"; done; echo "in three pieces: the same trace, marks, state and saved machine"
  "$W/run_v4" "$d/$kind.run" "$t.hex" --cycles 5000 --threads 1 --trace "$o.one.txt" --marks "$o.one.marks" > /dev/null || [ $? = 3 ]
  head -5001 "$o.txt" | cmp - "$o.one.txt"; head -5000 "$o.marks" | cmp - "$o.one.marks"; echo "with one thread: the same 5000 cycles"
done
cmp "$t.none.marks" "$t.lane.marks"; echo "EQUAL marks of the registers at $(wc -l < "$t.none.marks") cycles, and of the memories every 100, with the lane and without"
sha256sum "$t.hex" "$t.none.marks" "$t.none.txt" | sed "s#$W/##"
