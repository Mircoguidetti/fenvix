#!/bin/bash
# Runs one program of OpenTitan on one simulator of build_sim.sh and prints one row: variant, program, cycles, seconds, cycles per second, outcome.
# Usage: bash measure.sh BUILD_FOLDER IMAGES_FOLDER PROGRAM LOG_FOLDER [CYCLES]      without CYCLES it runs to the end of the program
# It starts only when nothing else is using the machine. Seconds are taken twice: by OpenTitan's own driver
# (steady clock around the cycles) and here from outside (date, with start-up and loading of the memories).
set -euo pipefail
sim=$(cd "$1" && pwd)/Vchip_sim_tb; images=$(cd "$2" && pwd); program=$3; mkdir -p "$4"; logs=$(cd "$4" && pwd); limit=${5:-}
one() { local f; f=$(ls "$images"/$1 2> /dev/null) || true; [ "$(wc -l <<< "$f")" = 1 ] && [ -n "$f" ] || { echo "wanted one file: $1" >&2; exit 2; }; echo "$f"; }
rom=$(one '*rom*.39.scr.vmem'); otp=$(one 'img_rma*.vmem'); flash=$(one "${program}*.64.vmem")
busy() { read -r _ u n s i w q sq _ < /proc/stat; local a=$((u + n + s + q + sq)); sleep 3; read -r _ u n s i w q sq _ < /proc/stat; echo $((u + n + s + q + sq - a)); }
for try in $(seq 21); do [ "$(busy)" -ge 30 ] || break; done      # 30 ticks = 0.1 of one core for 3 s; it waits for quiet for one minute
[ "$try" -lt 21 ] || { echo "something else is running on this machine"; exit 3; }
name=$(basename "$1")-$program${limit:+-$limit}; dir=$(mktemp -d "$logs/$name.XXXX"); cd "$dir"
# without these two the bench draws the speed of the entropy source at random: the values are those that all.sv has (SYNTHESIS)
args=(+rng_srate_value=120 +entropy_rate_value=5 --meminit=rom,"$rom" --meminit=flash0,"$flash" --meminit=otp,"$otp" +UARTDPI_LOG_uart0=uart0.txt ${limit:+--term-after-cycles=$limit})
from=$(date +%s.%N)
rc=0; "$sim" "${args[@]}" > out.txt 2> err.txt < /dev/null || rc=$?
to=$(date +%s.%N)
if grep -q '^TEST PASSED CHECKS' out.txt; then outcome=PASS; elif grep -q '^TEST FAILED CHECKS' out.txt; then outcome=FAIL
elif [ -n "$limit" ] && grep -q "^Simulation timeout of $limit cycles" out.txt; then outcome="stopped at $limit"; else outcome="NO END (exit $rc)"; fi
awk -v n="$name" -v o="$outcome" -v rc=$rc -v out="$(echo "$to $from" | awk '{printf "%.1f", $1 - $2}')" '
  /^Executed cycles:/ {c = $3} /^Wallclock time:/ {s = $3}
  END {if (!c || !s) {print n, "no statistics, exit", rc; exit 1}
    printf "%s | %d cycles | %.1f s (%.1f s from outside) | %.0f cycles/s | %s | exit %d\n", n, c, s, out, c / s, o, rc}' out.txt | tee -a "$logs/rows.txt"
