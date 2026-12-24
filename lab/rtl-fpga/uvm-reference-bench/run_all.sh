#!/bin/bash
# Repeats every local check of the bench and writes results/. Usage: bash run_all.sh WORK_DIR
# About 35 minutes with 4 processors and 16 GB. lr10 does not fit here: .github/workflows/uvm-reference-bench.yml runs it.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=$1; R=$HERE/results; mkdir -p "$W" "$R"; cd "$HERE"
prepare_and_build() { # CONFIG DIR [faulty]
  bash prepare.sh "$1" "$W/$2" ${3:-}
  bash build.sh "$W/$2" > "$W/$2/build.log" 2>&1 || { grep -E '^%Error|error:' "$W/$2/build.log" | cut -c1-200 | head; exit 1; }
}
matrix() { # DIR HEX FILE: one line of "AGENTS SEED [plusargs]" for each run on standard input
  rm -rf "$W/$1/logs"
  xargs -P "${PAR:-4}" -L 1 bash run.sh "$W/$1" "$W/$2" | sort -t'|' -k4,4 -k2,2V -k3,3 > "$R/$3" || true   # FAIL lines are results
  cat "$R/$3"
}
prepare_and_build BigRocket3x3CoreMeshConfig 3x3
prepare_and_build BigRocket3x3CoreMeshConfig 3x3f faulty
prepare_and_build BigRocket5x5CoreMeshConfig 5x5
bash prepare.sh BigRocket10x10CoreMeshConfig "$W/lr10"
python3 -I compare_ports.py "$W/3x3" "$W/lr10" > "$R/ports-3x3-lr10.md"
python3 -I sw/make_hex.py "$W/t6_3.hex" 6 3
python3 -I sw/make_hex.py "$W/t22_3.hex" 22 3

{ for n in 1 2 4 8; do for s in 1 2 3; do echo "$n $s"; done; done
  for s in 1 2; do echo "8 $s +MEM_LAT=0 +STALL=0"; echo "8 $s +MEM_LAT=200 +STALL=50"; done; } | matrix 3x3 t6_3.hex 3x3-good.txt
for f in 0 1 2 3 4 5 6 7; do for n in 1 2 4 8; do echo "$n 1 +FAULT=$f +MAX_CYCLES=300000"; done; done | matrix 3x3f t6_3.hex 3x3-faults.txt
for n in 14 22 24; do for s in 1 2 3; do echo "$n $s"; done; done | matrix 5x5 t22_3.hex 5x5-good.txt
for d in 3x3 5x5; do grep -hoE '\[(QUIET|CHECKS)\].*' "$W/$d"/logs/*.log | sort | uniq -c | sed "s/^ */$d x/"; done > "$R/checks-and-silence.txt"
{ ls uvm/*.sv* sw/* ./*.py ./*.sh; echo "$W/t6_3.hex"; echo "$W/t22_3.hex"; } | xargs sha256sum | sed "s|$W/||" > "$R/sha256.txt"

# what must be true; one test per line with its own exit, because "set -e" ignores a failure inside "a && b" or after "!"
bash check_results.sh "$R"
