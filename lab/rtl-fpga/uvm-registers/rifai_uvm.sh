#!/bin/bash
# U3, U4, U5b: all the tests of uvm-registers from a new folder, in parts. Each part writes FOLDER/result.txt; exit 1 if one fails.
#   gen      the wrappers (genera.py --backdoor): about 15 minutes on 4 cores, most of it PicoRV32 and the small Rocket
#   quick    the rules, the messages, the binds, the random access by name on the small chips
#   random   the random access by name on PicoRV32 (1 and 2 FPGA) and on the small Rocket
#   model    the register model of UVM, 2017 and 2020
#   falling  assertions and a clocking block after a write at the falling edge: the limit of the plan, and what is right
#   faults   the faults put on purpose (prova_faults.py)
#   g3       a UVM test for each case of G3; needs CASES, the folder of `g1-g2/prova_casi.sh CASES '^g3_'`
#   firtool  a chip from FIRRTL where firtool gives to a register the name of another one
# The small Rocket needs SRC, the folder of g4/fnx_da_firrtl.py (chip.sv, chip.fnx, rapporto.json: g4/prova_g4.sh makes it), and
# FIR, the one with FnxRocketPorte.fir and .anno.json (SRC/../fir if it is not given).
#   p0p1     P0 (slang reads the wrapper) and P1 (the C side needs only svdpi.h) on wrappers with --backdoor
# Usage: [CASES=DIR] SRC=DIR [FIR=DIR] bash rifai_uvm.sh FOLDER PART...
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; W=$(cd "$1" && pwd); shift
TOOLS=${FNX_STRUMENTI:-/home/claude/strumenti}
source "$TOOLS/ambiente.sh"
export PY=$TOOLS/venv/bin/python HERE W TOOLS SRC=${SRC:-} CASES=${CASES:-}
export FIR=${FIR:-$SRC/../fir}
export PICO=$TOOLS/src-picorv32/picorv32.v
step() {  # step NAME command...
  local n=$1 t; t=$(date +%s); shift
  "$@" > "$W/$n.log" 2>&1; local rc=$?
  echo "$n: exit $rc, $(( $(date +%s) - t )) s: $(grep -v '^$' "$W/$n.log" | tail -1 | cut -c1-300)" | tee -a "$W/result.txt"
  [ $rc -eq 0 ] || touch "$W/failed-$n"
}
gen() { local n=$1; shift; rm -rf "$W/$n"; step "gen-$n" "$PY" -I "$HERE/../g1-g2/genera.py" "$@" --backdoor --accetta-rapporto -o "$W/$n"; }
random() { local n=$1; shift; step "random-$n" "$PY" -I "$HERE/random_backdoor.py" --gen "$W/$n" --work "$W/random/$n" "$@"; }
export -f step gen random
together() { xargs -P "$1" -I{} bash -c '{}'; }       # the lines of the input, some at a time
case " $* " in *" gen "*|*" random "*) [ -e "$SRC/chip.sv" ] || { echo "SRC: the folder of g4/fnx_da_firrtl.py with the small Rocket is needed"; exit 2; } ;; esac
C=$HERE/chips; mkdir -p "$W/random"; rm -f "$W"/failed-*
for part in "$@"; do
  case $part in
    gen) step rocket-chip "$PY" -I "$HERE/reset_at_once.py" "$SRC/chip.sv" "$W/chip_mux.sv"
      step rocket-names "$PY" -I "$HERE/../g1-g2/firtool_names.py" --top FnxRocketPorte --fir "$FIR/FnxRocketPorte.fir" --anno "$FIR/FnxRocketPorte.anno.json" \
        --verilog "$SRC/chip.sv" --fnx "$SRC/chip.fnx" -o "$W/rocket-names.json"
      together 4 <<L ;;
gen dev1 --top dev --verilog $C/dev.v
gen rocket --top FnxRocketPorte --fnx $SRC/chip.fnx --firtool-names $W/rocket-names.json --verilog $W/chip_mux.sv --rapporto $SRC/rapporto.json --senza-confronto
gen dev2 --top dev --F 2 --verilog $C/dev.v
gen c1 --top c1 --verilog $C/c1.v
gen c2 --top c2 --verilog $C/c2.sv
gen pico1 --top picorv32 --verilog $PICO
gen pico2 --top picorv32 --F 2 --verilog $PICO
gen chip --top chip --verilog $HERE/binds/chip.sv
gen wide --top wide --verilog $C/rules/wide.v
gen vector --top vector --verilog $C/rules/vector.sv
gen blocking --top blocking --verilog $C/blocking.v
gen errs --top errs --verilog $C/errs.v
gen early --top early --F 2 --verilog $C/early.v
L
    quick) together 3 <<L ;;
step rules $PY -I $HERE/prova_rules.py $W/rules $PICO
step errors $PY -I $HERE/prova_errors.py --errs $W/errs --early $W/early --wide $W/wide --vector $W/vector --work $W/errors
step binds $PY -I $HERE/prova_binds.py --gen $W/chip --work $W/binds
random dev1 --top dev --chip $C/dev.v
random blocking --top blocking --chip $C/blocking.v
random dev2 --top dev --chip $C/dev.v --seed 2
random c1 --top c1 --chip $C/c1.v
random c2 --top c2 --chip $C/c2.sv
L
    random) together 2 <<L ;;
random pico1 --top picorv32 --chip $PICO --cycles 3000
random pico2 --top picorv32 --chip $PICO --cycles 3000 --seed 2
random rocket --top FnxRocketPorte --chip $SRC/chip.sv --cycles 1000
L
    model) step model "$PY" -I "$HERE/reg_model/prova_reg_model.py" --gen "$W/dev1" --work "$W/model" ;;
    firtool) step firtool "$PY" -I "$HERE/prova_firtool.py" --work "$W/firtool" ;;
    falling) step falling "$PY" -I "$HERE/binds/prova_falling.py" --gen "$W/chip" --work "$W/falling" ;;
    faults) step faults "$PY" -I "$HERE/prova_faults.py" $(for x in dev1 pico blocking errs early wide vector chip; do echo "--$x $W/${x/pico/pico1}"; done) --work "$W/faults" --jobs 4 ;;
    p0p1) step p0p1 bash "$HERE/prova_p0_p1.sh" "$W/p0p1" "$W"/{dev1,dev2,c2,errs,pico1} ;;
    g3) step g3 "$PY" -I "$HERE/g3/prova_g3_uvm.py" --gens "$CASES" --work "$W/g3" --jobs 2 ;;
    *) echo "no part $part"; exit 2 ;;
  esac
done
! compgen -G "$W/failed-*" > /dev/null
