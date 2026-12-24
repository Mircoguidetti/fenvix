#!/bin/bash
# compare.py must accept the good traces and refuse every broken one. Usage: bash test_compare.sh MODEL.txt REFERENCE.txt BUS.txt
# (the 3x3 traces of run_model, run_verilator and count_cycles.sh for the same program, whole runs)
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); M=$1; V=$2; O=$3; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; bad=0
t() { local want=$1 name=$2 said code; shift 2; said=$(python3 -I "$HERE/compare.py" "$@" 2>&1); code=$?
  [ $code = "$want" ] && echo "ok   $name: $said" || { echo "FAIL $name (exit $code, expected $want): $said"; bad=1; }; }
head -3000 "$M" > "$T/short"; head -3000 "$V" > "$T/shortv"; head -c -5 "$M" > "$T/cut"; cut -d' ' -f1-44 "$M" > "$T/missing"
awk 'NR == 1 {print; next} {for (i = 3; i <= NF; i++) $i = "0"; print}' "$M" > "$T/still"
head -n -1 "$O" > "$T/less"; { cat "$O"; tail -1 "$O"; } > "$T/more"; awk 'NR == 2000 {$NF = "1"} {print}' "$M" > "$T/one"
t 0 'good' "$M" "$V"; t 0 'good, original' "$M" "$O" --original; t 0 'part of a run, asked' "$T/short" "$T/shortv" --partial 2999
t 1 'model too short' "$T/short" "$V"; t 1 'reference too short' "$M" "$T/shortv"; t 1 'the test never ends' "$T/short" "$T/shortv"
t 1 'last line cut' "$T/cut" "$V"; t 1 'an output missing' "$T/missing" "$V"; t 1 'one value of one cycle' "$T/one" "$V"
t 1 'nothing changes' "$T/still" "$T/still"; t 1 'nothing changes, part' "$T/still" "$T/still" --partial 100
t 1 'fewer cycles than asked' "$T/short" "$T/shortv" --partial 3500
t 1 'original one cycle shorter' "$M" "$T/less" --original; t 1 'original one cycle longer' "$M" "$T/more" --original
exit $bad
