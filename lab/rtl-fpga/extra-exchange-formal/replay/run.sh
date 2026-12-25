#!/bin/bash
# Replays in Verilator, on the ORIGINAL files of the design, of what the formal checks found. Usage: replay/run.sh NAME [fixed]   (needs verilator 5 in PATH)
# With `fixed`: on a copy (in $FV_BUILD, the original is not touched) with the correction which the report proposes.
set -euo pipefail
cd "$(dirname "$0")"
declare -A SRC=([consegna_reset]=../../core-v4/rtl/fnx4_consegna.sv [consegna_overrun]=../../core-v4/rtl/fnx4_consegna.sv)
S=${SRC[$1]}; B=${FV_BUILD:-/tmp/fv-build}/replay-$1${2:+-$2}; mkdir -p "$B"
if [ "${2:-}" = fixed ]; then
  O="$B/$(basename "$S")"
  case $1 in
    consegna_reset) k=2; sed -e 's/e2_cv\[i\] <= e1\.v &&/e2_cv[i] <= !rst \&\& e1.v \&\&/' -e "s/e3_cv <= e2_cv;/e3_cv <= rst ? '0 : e2_cv;/" "$S" > "$O";;
    consegna_overrun) k=3; sed -e 's/^  assign e_arrivo = .*/  logic [2:0] presi [NLOT];                  \/\/ places taken, until the last word has been given\n  assign e_arrivo = i_v \&\& presi[i_l] >= q_max;/' \
      -e "s/^      assign deve_b\[i\] = .*/&\n      always_ff @(posedge clk) presi[i] <= rst ? 3'd0 : presi[i] + {2'b0, i_fine \&\& i_l == LB'(i)} - su;/" "$S" > "$O";;
  esac
  [ "$(diff "$S" "$O" | grep -c '^>')" = $k ] || { echo "the correction does not fit the file any more"; exit 1; }
  S="$B/$(basename "$S")"
fi
verilator --binary --timing -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC --x-initial unique --Mdir "$B" --top-module "$1" "$S" "$1.sv" > "$B/build.log" 2>&1 || { tail -20 "$B/build.log"; exit 1; }
"$B/V$1" +verilator+rand+reset+2 +verilator+seed+1
