#!/bin/bash
# Runs both calculations and compares every number. Exit 1 if one differs.
cd "$(dirname "$0")" || exit 1
a=$(mktemp) b=$(mktemp); trap 'rm -f "$a" "$b"' EXIT
python3 speed_synthesis.py > synthesis_speed.txt || exit 1
awk -F'|' '
  /^speed/ { n = ($4 ~ /^sends.*of one/) ? "late one" : ($4 ~ /^sends/) ? "late eight" : ($4 ~ /^early.*of one/) ? "early one" : ($4 ~ /^early/) ? "early eight" : "limit"
             sub("x", "", $6); sub(" MHz", "", $7); print $2 "|" $3 "|" n "|" $6 "|" $7 }
  /^area/  { if (!($2 in f)) f[$2] = ++c; if ($3 == 324 || $3 == 266 || $3 == 256) { split($4, q, " "); print "bram|" f[$2] "|" $3 "|" q[2] } }
  /^most/  { print "most|" f[$2] "|" $3 }' synthesis_speed.txt | sort > "$a"
awk -f speed_synthesis.awk synthesis_numbers.csv ../compilatore-v4/unfinished/part2/logs/batches-measure.txt | sort > "$b"
diff "$a" "$b" && echo "same numbers in both ways: $(wc -l < "$a") rows"
