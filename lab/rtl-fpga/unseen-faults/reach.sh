#!/bin/bash
# Does the chip get, from the reset, to a state where these faults make a difference? Real runs: the program goes in through the load port, the chip works,
# and at every cycle the faulty program is given the state the chip is in (hard_states --style run:). A fault that is seen here is a "yes".
# Not seen is not a "no". Usage: bash reach.sh FAULTS OUT CYCLES JOBS PROGRAM...      PROGRAM: directed:1, directed:2, wild:SEED, or NAME for W/3x3/NAME.hex
# OUT.PROGRAM.log for each, OUT.txt: "LABEL SEEN by PROGRAM at cycle N ..." or "LABEL NOT SEEN"
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export HERE W=${W:-/tmp/lr10p} list=$1 out=$2 cycles=$3; jobs=$4; shift 4; mkdir -p "$(dirname "$out")"; rm -f "$out.txt"
one() {
  set -euo pipefail
  hex=$out.$1.hex
  case $1 in directed:*) python3 -I "$HERE/wild_program.py" "$hex" --directed "${1#*:}";; wild:*) python3 -I "$HERE/wild_program.py" "$hex" "${1#*:}";; *) cp "$W/3x3/$1.hex" "$hex";; esac
  "$W/hard_states" "$W/3x3/all.fnxm" "$W/3x3/all.lavoro/chip.fnx" --style "run:$hex" --states "$cycles" --faults "$list" --reach > "$out.$1.log" || { tail -1 "$out.$1.log"; exit 1; }; }
export -f one
printf '%s\n' "$@" | xargs -P "$jobs" -I{} bash -c 'one {}'
for p in "$@"; do awk -v p="$p" '$2 == "SEEN" {sub(":", "", $9); print $1, p, $9}' "$out.$p.log"; done |
  awk '!whole {by[$1] = by[$1] (by[$1] ? "; " : " ") $2 " at cycle " $3; next} {print $1, ($1 in by) ? "SEEN by" by[$1] : "NOT SEEN"}' - whole=1 "$list" > "$out.txt"
echo "$(grep -c " SEEN by" "$out.txt") of $(wc -l < "$list") reached from the reset"
