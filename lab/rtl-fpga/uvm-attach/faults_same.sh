#!/bin/bash
# The chip rewritten by faults_convertible.py has the same faults as uvm-reference-bench: today's bench must give, line by line, the verdict, the end, the errors by
# name and the times the fault acts of uvm-reference-bench/results/3x3-faults.txt. Usage: bash faults_same.sh BOTH_DIR HEX OUT_FILE    (BOTH_DIR: uvm-packets/build.sh both on chip.sh faulty)
set -uo pipefail
export HERE=$(cd "$(dirname "$0")" && pwd) B=$1 HEX=$2; OUT=$3
one() { bash "$HERE/../uvm-packets/run.sh" "$B" "same_$1_$2" "$HEX" "$2" 1 +PACKETS=0 +FAULT="$1" +MAX_CYCLES=300000; true; }
export -f one
for f in 0 1 2 3 4 5 6 7; do for n in 1 2 4 8; do echo "$f $n"; done; done | xargs -P "${PAR:-4}" -L1 bash -c 'one "$@"' _ > "$OUT.lines"
key() {     # verdict, agents, fault, end, errors and fatals, names, times
  sed -nE 's/^(PASS|FAIL) \|.*agents ([0-9]+) \| seed 1 \|(.*)$/\1 \2 \3/p' "$1" | awk '{
    line = $0; match(line, /(test finished|stopped) at cycle [0-9]+/); end = substr(line, RSTART, RLENGTH)
    match(line, /errors [0-9]+ fatal [0-9]+/); err = substr(line, RSTART, RLENGTH); ids = ""
    while (match(line, /\[[A-Z]+\] [0-9]+/)) {ids = ids " " substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH)}
    match($0, /FAULT [0-9]+ applied [0-9]+ times/); print $1, "agents", $2, "|", end, "|", err, "|" ids, "|", substr($0, RSTART, RLENGTH)}' | sort
}
key "$HERE/../uvm-reference-bench/results/3x3-faults.txt" > "$OUT.want"; key "$OUT.lines" > "$OUT"
same=$(comm -12 "$OUT.want" "$OUT" | wc -l)
echo "same lines: $same of $(wc -l < "$OUT.want")"
[ "$same" = 32 ] && [ "$(wc -l < "$OUT")" = 32 ]
