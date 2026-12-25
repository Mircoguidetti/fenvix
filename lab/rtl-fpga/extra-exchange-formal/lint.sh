#!/bin/bash
# A signal of a harness which nobody drives becomes a constant for the solver, and part of the proof is empty without a word. Verilator finds them.
# Usage: lint.sh   (needs Verilator and Yosys). The outputs of exchange_stubs.sv are left out: they are free on purpose (jobs.py, `stubs`). Prints one line per harness; "0" is what we want.
cd "$(dirname "$0")" || exit 1
C4=../core-v4/rtl; SP=../scambio-pcim/rtl; SH=../exchange-shell/rtl; bad=0
one() { t=$1; shift; o=$(verilator --lint-only -Wall -Wno-fatal --timing -I$SP -Iprops --top "$t" "$@" 2>&1); e=$(grep -c "^%Error" <<< "$o")
  u=$(grep "UNDRIVEN\|IMPLICIT\|PINMISSING" <<< "$o" | grep "props/\|sim/" | grep -v exchange_stubs); n=$(grep -c . <<< "$u"); echo "$t: $n without a driver, $e errors"; [ "$n" = 0 ] || { echo "$u" | cut -c1-200; bad=1; }; [ "$e" = 0 ] || { grep "^%Error" <<< "$o" | head -3 | cut -c1-200; bad=1; }; }
# these two use names which Verilator keeps for itself: Yosys, whose own reader leaves such a signal without a driver, looks at them
two() { u=$(yosys -p "read_verilog -sv -DCOVER $2 $3; hierarchy -top $1; proc; flatten; check" 2>&1); n=$(grep -c "used but has no driver" <<< "$u"); grep -q "^Found and reported" <<< "$u" || n="not read"; echo "$1: $n without a driver"; [ "$n" = 0 ] || bad=1; }
two skid_props $SH/exchange_skid.sv props/skid_props.sv
two tap_props $SH/exchange_ocl_tap.sv props/tap_props.sv
for t in send_ind send_again send_ev send_time; do one $t -DCOVER $SP/fnxs_send.sv props/$t.sv; done
one recv_ind -DCOVER -DMORE $SP/fnxs_receive.sv props/recv_ind.sv
one recv_time -DCOVER $SP/fnxs_receive.sv props/recv_time.sv
one exchange_ind -DCOVER $SP/fnxs_exchange.sv props/exchange_ind.sv props/exchange_stubs.sv
for m in raccolta consegna passo; do one ${m}_props -DCOVER $C4/fnx4_$m.sv props/${m}_props.sv; done
for m in raccolta consegna passo; do one load_$m -DCOVER $C4/fnx4_$m.sv props/load_props.sv; done
exit $bad
