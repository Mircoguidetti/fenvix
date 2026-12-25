#!/bin/bash
# RATIO of table4: how much slower the machine of uvm-packets was than this one. The same program ("UVM alone", 22 agents, uvm-packets/measure_uvm.sh) timed there (results/measure_uvm.csv)
# and here. Usage: bash clock.sh HERE_CSV...      Median of the time per cycle there / here, counted with python and with sort and awk; exit 1 if the two are not the same.
set -euo pipefail
THERE=$(cd "$(dirname "$0")/../uvm-packets/results" && pwd)/measure_uvm.csv
middle() { awk -F, 'FNR > 1 && $2 == 22 {printf "%.12f\n", $3 / $4}' "$@" | sort -g | awk '{a[NR] = $1} END {print NR % 2 ? a[(NR + 1) / 2] : (a[NR / 2] + a[NR / 2 + 1]) / 2}' CONVFMT=%.12g OFMT=%.12g; }
A=$(awk -v a="$(middle "$THERE")" -v b="$(middle "$@")" 'BEGIN {printf "%.3f", a / b}')
B=$(python3 -I -c '
import csv, statistics, sys
m = lambda files: statistics.median(float(r["host_ns"]) / float(r["cycles"]) for f in files for r in csv.DictReader(open(f)) if r["agents"] == "22")
print(f"{m(sys.argv[1:2]) / m(sys.argv[2:]):.3f}")' "$THERE" "$@")
[ "$A" = "$B" ] && echo "$A" || { echo "awk $A, python $B"; exit 1; }
