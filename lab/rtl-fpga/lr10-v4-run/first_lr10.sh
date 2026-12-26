#!/bin/bash
# P4 and P6 on lr10: its first cycles with run_lr10.sh, three flipped bits and a changed line of expected.txt, which have to be seen; without the lane the real host program
# too, from reset. Usage: bash first_lr10.sh lane|none      after build_lr10.sh      HOST_CYCLES: of the run with the host program (12000)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; kind=$1
expected=$LAB/lr10-all-cores/results/expected.txt; p=$W/lr10/$kind o=$W/lr10/$kind.all; h=${HOST_CYCLES:-12000}
LIMIT_CYCLES=$((h > 12000 ? h : 12000)) bash "$HERE/run_lr10.sh" "$kind" 4; date -u
echo "== faults that have to be seen"
sed '/^block 0-/s/.$/x/' "$expected" > "$o.wrong"
if python3 -I "$HERE/first_blocks.py" "$o.txt" "$o.wrong" > "$o.said"; then echo "WRONG: a changed line of expected.txt was not seen"; exit 1; fi; echo "a changed line of expected.txt: seen"
for seed in 1 2 3; do
  read -r cycle word < <(python3 -I -c "import json,random,sys; r=random.Random(sys.argv[1]); print(r.randrange(8300, 12000), r.randrange(sum(len(x['padrone']) for x in json.load(open(sys.argv[2]))['registri'].values())))" "$seed" "$p.fnxp.json")
  "$W/run_v4" "$p.run" "$o.hex" --cycles $((cycle + 1)) --threads 4 --marks "$o.fault" --fault "$cycle:$word:0" > "$o.said" || [ $? = 3 ] || { cat "$o.said"; exit 1; }
  first=$(cmp "$o.fault" <(head -n $((cycle + 1)) "$o.marks") | sed 's/.* line //' || true)
  [ "$first" = $((cycle + 1)) ] || { echo "WRONG: bit 0 of word $word after cycle $cycle: first different line '$first'"; exit 1; }; echo "bit 0 of word $word after cycle $cycle: seen in the marks of that cycle"
done
if [ "$kind" = none ]; then
  echo "== host program"; h=${HOST_CYCLES:-12000}; make -s -C "$LAB/host-v4" build/tests.so build/model.so
  "$W/run_v4" "$p.run" "$o.hex" --cycles "$h" --state "$o.host" > "$o.said" || [ $? = 3 ] || { cat "$o.said"; exit 1; }
  $PY "$HERE/host_run.py" "$p" "$o.hex" "$o.txt" "$o.host" --cycles "$h" --seed 1; date -u
fi
echo "THE FIRST CYCLES OF lr10 ARE RIGHT: $kind"
