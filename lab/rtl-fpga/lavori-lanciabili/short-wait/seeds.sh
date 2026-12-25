#!/bin/bash
# Does the fast lane pay on lr10 with 5 stages? The rule C5b of docs/rtl-fpga/PIANO-v4.md: the lane counts if it is at least 5 % faster as the median
# of 3 seeds and faster in all three, against 331 cores without it. Compiler v4 wants a full torus, so 330 cores (22 x 15); 324 (18 x 18) beside it.
# In a comparison every FPGA has the same seed of KaHyPar, with the lane (306 cores, 18 x 17) and without.
# Usage: seeds.sh LAVORO OUT "seeds"      LAVORO: the .lavoro folder of run.sh. Peak 5.4 GB a preparation, two at a time. Results: OUT/res/*.jsonl
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); lav=$1 T=$2; PY=${FNX_STRUMENTI:?}/venv-o8/bin/python
mkdir -p "$T/res"; export HERE lav T PY
one() { read -r nx ny s p <<< "$1"; d=$T/$((nx * ny))-s$s; mkdir -p "$d"; [ -s "$d/fpga$p.pkl" ] && exit 0
  ulimit -v 7000000; "$PY" -B "$HERE/both.py" prepare "$lav" "$p" "$s" "$nx" "$ny" 4 "$d" > "$d/prepare$p.log" 2>&1 || { rm -f "$d/fpga$p".*; echo "FAILED $1"; exit 1; }
  echo "$1 $(date +%T)"; }
export -f one
for s in $3; do for f in "18 17" "22 15" "18 18"; do for p in 0 1 2 3 4 5 6 7; do echo "$f $s $p"; done; done; done | xargs -d '\n' -P "${JOBS:-2}" -I{} bash -c 'one "{}"'
for s in $3; do
  for f in "330 0" "324 0" "306 1"; do set -- $f; r=$T/res/$1-s$s.jsonl; [ -s "$r" ] && continue
    "$PY" -B "$HERE/both.py" run "$T/$1-s$s" 5 "$2" 1919 1 "${RUNS:-4}" slack > "$r.part"; mv "$r.part" "$r"; echo "$1 seed $s $(date +%T)"; done; done
echo end
