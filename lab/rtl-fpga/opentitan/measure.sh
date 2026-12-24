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
quiet=; for try in $(seq 20); do [ "$(busy)" -ge 30 ] || { quiet=1; break; }; done      # 30 ticks = 0.1 of one core for 3 s; it waits for quiet for one minute
[ -n "$quiet" ] || { echo "something else is running on this machine"; exit 3; }
name=$(basename "$1")-$program${limit:+-$limit}; dir=$(mktemp -d "$logs/$name.XXXX"); cd "$dir"
# without these two $urandom chooses the speed of the entropy source: the values are those that all.sv has (SYNTHESIS)
args=(+rng_srate_value=120 +entropy_rate_value=5 --meminit=rom,"$rom" --meminit=flash0,"$flash" --meminit=otp,"$otp" +UARTDPI_LOG_uart0=uart0.txt ${limit:+--term-after-cycles=$limit})
# host: time that the host gave to other machines; others: other programs here during the run (all the busy time less that of the simulator)
ticks() { awk '/^cpu / {print $9, $2 + $3 + $4 + $5 + $6 + $7 + $8 + $9, $2 + $3 + $4 + $7 + $8}' /proc/stat; }; TIMEFORMAT='%U %S'
before=$(ticks); from=$(date +%s.%N)
rc=0; { time "$sim" "${args[@]}" > out.txt 2> err.txt < /dev/null; } 2> cpu.txt || rc=$?
to=$(date +%s.%N); load=$(echo "$before $(ticks) $(tail -1 cpu.txt) $(getconf CLK_TCK)" |
  awk '{t = $5 - $2; printf "host %.1f%% others %.1f%%", 100 * ($4 - $1) / t, 100 * ($6 - $3 - ($7 + $8) * $9) / t}')
if grep -q '^TEST PASSED CHECKS' out.txt; then outcome=PASS; elif grep -q '^TEST FAILED CHECKS' out.txt; then outcome=FAIL
elif [ -n "$limit" ] && grep -q "^Simulation timeout of $limit cycles" out.txt; then outcome="stopped at $limit"; else outcome="NO END (exit $rc)"; fi
awk -v n="$name" -v extra="$load" -v o="$outcome" -v rc=$rc -v out="$(echo "$to $from" | awk '{printf "%.1f", $1 - $2}')" '
  /^Executed cycles:/ {c = $3} /^Wallclock time:/ {s = $3}
  END {if (!c || !s) {print n, "no statistics, exit", rc; exit 1}
    printf "%s | %d cycles | %.1f s (%.1f s from outside) | %.0f cycles/s | %s | exit %d | %s\n", n, c, s, out, c / s, o, rc, extra}' out.txt | tee -a "$logs/rows.txt"
case $outcome in PASS|"stopped at"*) [ "$rc" = 0 ] ;; *) exit 1 ;; esac
