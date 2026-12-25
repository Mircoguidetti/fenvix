#!/bin/bash
# The same random inputs on two builds of random_tb.sv. Usage: bash random_runs.sh BUILD_A BUILD_B < LIST     (PAR=runs at the same time)
#   LIST: "MODE SEED CYCLES FAULT" for each run. One line per run: same or DIFFERENT; the run; the last fingerprint of both; the cycles
#   that the engine of the wrapper did on both sides (0 is a chip in Verilator); the hash of the outputs only, if the chip has faults;
#   the requests and answers taken. Every fingerprint line (one each 1000 cycles and the last) must be the same, and the run must reach its end.
#   The last lines say which copy of the chip or wrapper each side was (build.sh).
source "$(dirname "$0")/common.sh"; A=$(cd "$1" && pwd); B=$(cd "$2" && pwd); LOGS=$(mktemp -d "$B/random.XXXX"); export A B LOGS
xargs -P "${PAR:-2}" -L 1 bash -c '
  for x in A B; do
    stdbuf -oL "${!x}/obj/Vtb" +MODE=$1 +SEED=$2 +CYCLES=$3 +FAULT=$4 > "$LOGS/$1_$2_$3_$4.$x.all" 2>&1
    grep -E "^(FP|RANDOM|OUTPUTS) " "$LOGS/$1_$2_$3_$4.$x.all" > "$LOGS/$1_$2_$3_$4.$x"
    declare "engine$x=$(sed -n "s/^guscio FnxTop: \([0-9]*\) Vcycle$/\1/p" "$LOGS/$1_$2_$3_$4.$x.all")"
  done
  a="$LOGS/$1_$2_$3_$4.A"; b="$LOGS/$1_$2_$3_$4.B"; v=same
  cmp -s "$a" "$b" && grep -q "^RANDOM seed $2 mode $1 finished after $3 cycles$" "$a" && [ "$(grep -c "^FP" "$a")" = $(($3 / 1000 + 1)) ] || v=DIFFERENT
  o=$(sed -n "s/^OUTPUTS //p" "$a")
  echo "$v | mode $1 seed $2 cycles $3 fault $4 | $(grep "^FP end" "$a" | cut -d" " -f4) $(grep "^FP end" "$b" | cut -d" " -f4) | engine ${engineA:-0} and ${engineB:-0} | outputs ${o:--} |$(grep "^FP end" "$a" | cut -d: -f2)"' run > "$LOGS/lines"
sort "$LOGS/lines"; n=$(wc -l < "$LOGS/lines"); s=$(grep -c '^same ' "$LOGS/lines" || true)
for x in A B; do for f in chip wrapper; do [ ! -f "${!x}/$f.txt" ] || echo "side $x: $(cat "${!x}/$f.txt")"; done; done
if [ "$n" -gt 0 ] && [ "$n" = "$s" ]; then echo "ALL THE SAME: $s of $n"; else echo "NOT THE SAME: $s of $n"; exit 1; fi
