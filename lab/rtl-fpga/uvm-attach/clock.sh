#!/bin/bash
# RATIO of table4: how much slower the machine of uvm-packets was than this one. The same program ("UVM alone", 22 agents, uvm-packets/measure_uvm.sh) timed there (results/measure_uvm.csv)
# and here. Usage: bash clock.sh HERE_CSV...      Prints: median there / median here, lowest there / highest here, highest there / lowest here. Counted with python and with sort and awk;
# exit 1 if the two are not the same.
set -euo pipefail
THERE=$(cd "$(dirname "$0")/../uvm-packets/results" && pwd)/measure_uvm.csv
middle() { awk -F, 'FNR > 1 && $2 == 22 {printf "%.12f\n", $3 / $4}' "$@" | sort -g | awk '{a[NR] = $1} END {printf "%.12f %.12f %.12f", NR % 2 ? a[(NR + 1) / 2] : (a[NR / 2] + a[NR / 2 + 1]) / 2, a[1], a[NR]}'; }
A=$(echo "$(middle "$THERE") $(middle "$@")" | awk '{printf "%.3f %.3f %.3f", $1 / $4, $2 / $6, $3 / $5}')
B=$(python3 -I -c '
import csv, statistics, sys
t, h = ([float(r["host_ns"]) / float(r["cycles"]) for f in files for r in csv.DictReader(open(f)) if r["agents"] == "22"] for files in (sys.argv[1:2], sys.argv[2:]))
print(f"{statistics.median(t) / statistics.median(h):.3f} {min(t) / max(h):.3f} {max(t) / min(h):.3f}")' "$THERE" "$@")
[ "$A" = "$B" ] && echo "$A" || { echo "awk $A, python $B"; exit 1; }
