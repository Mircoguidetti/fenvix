#!/bin/bash
# Replays in Verilator, on the ORIGINAL files of the design, of what the formal checks found. Usage: replay/run.sh NAME   (needs verilator 5 in PATH)
set -euo pipefail
cd "$(dirname "$0")"
declare -A SRC=([consegna_reset]=../../core-v4/rtl/fnx4_consegna.sv)
B=${FV_BUILD:-/tmp/fv-build}/replay-$1; mkdir -p "$B"
verilator --binary --timing -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC --x-initial unique --Mdir "$B" --top-module "$1" "${SRC[$1]}" "$1.sv" > "$B/build.log" 2>&1 || { tail -20 "$B/build.log"; exit 1; }
"$B/V$1" +verilator+rand+reset+2 +verilator+seed+1
