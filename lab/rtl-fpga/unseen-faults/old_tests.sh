#!/bin/bash
# What the tests of lr10-all-cores (three series of random states, two programs) see of a list of faults, to compare with hard_states on the same list.
# A program can only see a fault that changes something in at least one cycle of its own run: that is asked first for all the faults together
# (hard_states --style run:), and only those are run one by one, as in lr10-all-cores/run_early.sh, comparing the outputs and the final state.
# Usage: bash old_tests.sh FAULTS OUT [JOBS]      needs W/3x3/states-*.bin and check_3x3.sh for mt-mm_2 and short.   OUT.txt: "LABEL SEEN by NAME ..." or "LABEL NOT SEEN"
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export HERE W=${W:-/tmp/lr10p} list=$1; out=$2; jobs=${3:-4}; export A=$HERE/../lr10-all-cores P=$W/3x3/all.fnxm D=$W/old-tests
export PROGRAMS=${PROGRAMS:-"mt-mm_2 short"}
rm -rf "$D" "$out.txt"; mkdir -p "$D"
one() {
  set -uo pipefail
  label=$1; bad=$D/$label-$2.fnxm; python3 -I "$HERE/pick_faults.py" "$P" --one "$(awk -v l="$label" '$1 == l' "$list")" "$bad" || { echo "$label $2 TROUBLE the changed program was not written"; return; }
  if [ "$2" = states ]; then
    for s in random low many; do
      said=$("$W/run_states" "$bad" "$W/3x3/states-$s.bin"); case $? in 0) echo "$label $s no";; 1) echo "$label $s SEEN";; *) echo "$label $s TROUBLE $said";; esac
    done
  else
    n=$2; t=$D/$label-$n
    said=$(RUN_MODEL=$W/run_model REFERENCE=$W/3x3/$n.reference bash "$A/run_early.sh" "$bad" "$W/3x3/$n.hex" --cycles $(($(wc -l < "$W/3x3/$n.reference") + 499)) --threads 1 --trace "$t.txt" --state "$t.state"); code=$?
    said=$(tail -1 <<< "$said"); compared=$(python3 -I "$A/../lr10-program/compare.py" "$t.txt" "$W/3x3/$n.reference" 2>&1); differs=$?
    if [ $code = 1 ] && [[ $said == "STOPPED at cycle"* && $said != *malformato* ]]; then echo "$label $n SEEN"
    elif [[ $code != [03] || $differs != [01] || ! $compared =~ ^(EQUAL|DIFFERENT) ]]; then echo "$label $n TROUBLE exit $code $said $compared"
    elif [ $differs = 1 ] || ! cmp -s "$t.state" "$W/3x3/$n.state"; then echo "$label $n SEEN"
    else echo "$label $n no"; fi
    rm -f "$t".*
  fi
  rm -f "$bad"; }
export -f one
for s in random low many; do "$W/run_states" "$P" "$W/3x3/states-$s.bin" > /dev/null; done      # without faults they are equal
awk '{print $1}' "$list" | xargs -P "$jobs" -I{} bash -c 'one {} states' > "$D/all"
grep -vwFf <(awk '$3 == "SEEN" {print $1}' "$D/all") "$list" > "$D/left.list" || true
if [ -s "$D/left.list" ]; then
  for n in $PROGRAMS; do
    "$W/hard_states" "$P" "$W/3x3/all.lavoro/chip.fnx" --style "run:$W/3x3/$n.hex" --states $(($(wc -l < "$W/3x3/$n.reference") - 1)) --faults "$D/left.list" > "$D/run-$n.log" &
  done
  for n in $PROGRAMS; do wait -n; done
  for n in $PROGRAMS; do
    grep -q "^EQUAL" "$D/run-$n.log"
    awk -v n="$n" '$2 == "SEEN" {print $1, n}' "$D/run-$n.log"
  done | xargs -r -P "$jobs" -L 1 bash -c 'one "$0" "$1"' >> "$D/all"
fi
! grep TROUBLE "$D/all" || exit 1
awk 'NR == FNR {if ($3 == "SEEN") by[$1] = by[$1] " " $2; next} {print $1, ($1 in by) ? "SEEN by" by[$1] : "NOT SEEN"}' <(sort -V "$D/all") "$list" > "$out.txt"
echo "$(grep -c " SEEN by" "$out.txt") of $(wc -l < "$list") seen by the tests of lr10-all-cores"
