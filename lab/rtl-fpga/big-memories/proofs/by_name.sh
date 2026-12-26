#!/bin/bash
# A chip with a memory in pieces, in the wrapper of genera.py --backdoor: a bench reads and writes its registers and reads its memory
# by name (uvm_hdl_*) at random, once with the chip in Verilator and once with the wrapper: the same values, with 1 and 2 FPGAs.
# Then the same with an engine that swaps the two pieces when it is asked from outside: it has to be found (genera.py itself stops).
# genera.py compares 40 cycles with Verilator, not 8,000: its interpreter looks at all the 65,536 entries at each cycle.
# Usage: bash by_name.sh NEW_FOLDER        about 2 minutes on 4 cores; exit 1 if anything is wrong
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); LAB=$(cd "$HERE/../.." && pwd); TOOLS=${FNX_STRUMENTI:-/home/claude/strumenti}
source "$TOOLS/ambiente.sh"; PY=$TOOLS/venv/bin/python
[ ! -e "$1" ] || { echo "$1 is already there"; exit 2; }
mkdir -p "$1/broken/lab/rtl-fpga" && W=$(cd "$1" && pwd) || exit 2
gen() { local lab=$1 to=$2; shift 2; "$PY" -I "$lab/g1-g2/genera.py" --top by_name --verilog "$HERE/by_name.v" --backdoor --cicli-confronto 40 --accetta-rapporto "$@" -o "$W/$to" > "$W/$to.log" 2>&1; }
one() {
  gen "$LAB" "f$1" --F "$1" || { tail -1 "$W/f$1.log" | cut -c1-400; return 1; }
  grep -qE '^6d656d -1 ' "$W/f$1/by_name.fnxm" || { echo "$1 FPGA: the memory is not in pieces"; return 1; }
  "$PY" -I "$LAB/uvm-registers/random_backdoor.py" --top by_name --chip "$HERE/by_name.v" --gen "$W/f$1" --work "$W/run$1" --cycles 200 --seed "$1" > "$W/run$1.log" 2>&1
  local rc=$?; echo "$1 FPGA: $(tail -1 "$W/run$1.log" | cut -c1-300)"; return $rc
}
broken() {
  local new=$W/broken/lab/rtl-fpga
  ln -s "$(cd "$LAB/../../docs" && pwd)" "$W/broken/docs"
  (cd "$LAB" && cp -r g1-g2 fase1 fase2 fase3 "$new/") || return 1
  sed -i 's|auto &x = pezzi\[voce / banco \* ppv + parola\];|auto \&x = pezzi[(1 - voce / banco) * ppv + parola];|' "$new/fase2/modello/motore.cpp"
  ! cmp -s "$LAB/fase2/modello/motore.cpp" "$new/fase2/modello/motore.cpp" || { echo "broken engine: the line to change is not there"; return 1; }
  if gen "$new" broken_out; then echo "broken engine: NOT FOUND"; return 1; fi
  grep -q 'differ' "$W/broken_out.log" || { echo "broken engine: stopped for another reason: $(tail -1 "$W/broken_out.log" | cut -c1-300)"; return 1; }
  echo "broken engine: found: $(tail -1 "$W/broken_out.log" | cut -c1-200)"
}
one 1 & a=$!; one 2 & b=$!; broken & c=$!
bad=0; for p in $a $b $c; do wait $p || bad=1; done
[ $bad = 0 ] && echo "by_name: fine" || echo "by_name: WRONG"
exit $bad
