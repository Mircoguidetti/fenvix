#!/bin/bash
# Test 2: the public UVM bench of the adder (cheajguevara/Verilator_UVM, an asynchronous reset active low), not changed, with the chip in
# Verilator and with the wrapper, 3 seeds; then with the broken chip of g0-u0/u5/banchi and its wrapper. The reports must be the same line
# by line (without the lines of the simulator), 0 errors with the good chip and 18 with the broken one.
# Usage: bash prova_uvm_adder.sh NEW_FOLDER
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); G=$HERE/../g1-g2; [ -e "$1" ] && { echo "give a new folder"; exit 2; }
mkdir -p "$1"; W=$(cd "$1" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"; PY=$S/venv/bin/python; e=0
get() { git init -q "$W/$1" && git -C "$W/$1" fetch -q --depth 1 "$2" "$3" && git -C "$W/$1" checkout -q FETCH_HEAD || exit 1; }
get uvmvlt https://github.com/chipsalliance/uvm-verilator 5d72b6618acfddece7f09382a032ccbc05862fdc
get adder https://github.com/cheajguevara/Verilator_UVM 41aed9ff3f99de03dba6046ad0d961e4303bcb1c
U=$W/uvmvlt/src; TB="$U/uvm_pkg.sv tb/adder_if.sv tb/adder_pkg.sv tb/tb_top.sv"
one() {     # one NAME CHIP
  "$PY" -I "$G/genera.py" --top adder --verilog "$2" --clock clk=2 -o "$W/gen-$1" > "$W/gen-$1.log" 2>&1 || { echo "WRONG: genera.py: $(tail -1 "$W/gen-$1.log")"; return 1; }
  cp -r "$W/adder" "$W/chip-$1"; cp -r "$W/adder" "$W/wrap-$1"
  make -C "$W/chip-$1" compile UVM_HOME="$U" VERILATOR=verilator SRCS="$2 $TB" > "$W/chip-$1.log" 2>&1 &
  make -C "$W/wrap-$1" compile UVM_HOME="$U" VERILATOR=verilator SRCS="$W/gen-$1/guscio_adder.sv $W/gen-$1/guscio_adder.cpp $G/guscio_comune.cpp $G/nomi.cpp $HERE/../fase2/modello/motore.cpp -CFLAGS -I$G -CFLAGS -std=c++17 $TB" \
    VERILATOR_FLAGS="--binary -j 4 --trace --timing -Wno-fatal +incdir+$U +define+UVM_NO_DPI --top-module tb_top" > "$W/wrap-$1.log" 2>&1
  wait
  for s in 1 2 3; do
    for x in chip wrap; do
      (cd "$W/$x-$1" && ./obj_dir/Vtb_top +UVM_TESTNAME=adder_test +verilator+seed+$s > "$W/$x-$1-$s.log" 2> "$W/$x-$1-$s.err")
      grep -vE "^- |^guscio |Report:|walltime|cpu " "$W/$x-$1-$s.log" > "$W/$x-$1-$s.txt"
    done
    n=$(grep -E "^UVM_ERROR :" "$W/wrap-$1-$s.log" | grep -oE "[0-9]+$"); p=$(grep -c "PASS:" "$W/wrap-$1-$s.log")
    if cmp -s "$W/chip-$1-$s.txt" "$W/wrap-$1-$s.txt" && [ "$n" = "$3" ]; then echo "ok $1 seed $s: the same $(wc -l < "$W/wrap-$1-$s.txt") lines, UVM_ERROR $n, PASS $p"
    else echo "WRONG $1 seed $s: UVM_ERROR $n, $(diff "$W/chip-$1-$s.txt" "$W/wrap-$1-$s.txt" | head -4)"; e=1; fi
  done
}
one good "$W/adder/rtl/adder.sv" 0 || e=1
one broken "$(cd "$HERE/../g0-u0/u5/banchi" && pwd)/adder_rotto.sv" 18 || e=1
echo "DONE exit $e"; exit $e
