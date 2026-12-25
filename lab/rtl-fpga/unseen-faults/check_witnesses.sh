#!/bin/bash
# "It has an effect" shown in the engine: every state found by fault_effect.py is given to the good and to the faulty program. The good one must end as
# the interpreter of the project says, the faulty one must not. States with the memories at zero: run_states of lr10-all-cores, not changed. Those with
# full memories: hard_states --load. Usage: bash check_witnesses.sh FAULTS ANSWERS OUT      FAULTS: list of pick_faults.py; ANSWERS.txt, ANSWERS.states:
# what fault_effect.py wrote. Exit 1 if a fault with an effect has no state, or if a state makes no difference: then the formulas are wrong.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}; S=${FNX_STRUMENTI:-/home/claude/strumenti}
export HERE W list=$1 answers=$2; out=$3
export D=$W/witness; rm -rf "$D"; mkdir -p "$D"
"$S/venv-o8/bin/python" "$HERE/witness_states.py" "$W/v4/lab/rtl-fpga" "$W/3x3/all.lavoro/chip.fnx" "$W/3x3/all" "$answers.states" "$D"
one() {
  set -euo pipefail
  label=$1; kind=$2; line=$(awk -v l="$label" '$1 == l' "$list"); bad=$D/$label.fnxm
  if [ "$kind" = zero ]; then
    python3 -I "$HERE/pick_faults.py" "$W/3x3/all.fnxm" --one "$line" "$bad"
    good=$("$W/run_states" "$W/3x3/all.fnxm" "$D/$label.bin") && x=0 || x=$?
    said=$("$W/run_states" "$bad" "$D/$label.bin") && y=0 || y=$?
    rm -f "$bad"
    [ $x = 0 ] && [ $y = 1 ] && echo "$label SHOWN by run_states: ${said:0:200}" || echo "$label WRONG: good $x ${good:0:100}; faulty $y ${said:0:100}"
  else
    awk -v l="$label" '$1 == "#" {on = $2 == l; next} on' "$answers.states" > "$D/$label.state"; echo "$line" > "$D/$label.list"
    said=$("$W/hard_states" "$W/3x3/all.fnxm" "$W/3x3/all.lavoro/chip.fnx" --load "$D/$label.state" --faults "$D/$label.list") && x=0 || x=$?
    seen=$(grep "^$label SEEN" <<< "$said" || true)
    [ $x = 0 ] && [ -n "$seen" ] && echo "$label SHOWN by hard_states, full memories: ${seen#*: }" || echo "$label WRONG: $x ${said: -200}"
  fi; }
export -f one
awk '$1 == "#" {print $2, $3}' "$answers.states" | xargs -P 4 -L 1 bash -c 'one "$0" "$1"' | sort -V > "$out"
effects=$(grep -c "^[^ ]* EFFECT" "$answers.txt")
tail -n +1 "$out" | grep -v " SHOWN " || true
shown=$(grep -c " SHOWN " "$out" || true)
echo "$shown of $effects faults with an effect shown in the engine"
[ "$shown" = "$effects" ] && [ "$effects" -gt 0 ]
