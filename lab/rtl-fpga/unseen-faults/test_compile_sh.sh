#!/bin/bash
# lr10-program/compile.sh from an empty folder: with the line it had before 25/12/2026 it must stop because isa.csv is missing, with the one it has now the
# 3x3 must come out with the saved fingerprints. Usage: bash test_compile_sh.sh      after lr10-all-cores/build_3x3.sh; about 3 minutes, two compilations together
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); P=$HERE/../lr10-program; W=${W:-/tmp/lr10p}; D=$(mktemp -d "$W/compile-sh.XXXX"); trap 'rm -rf "$D"' EXIT
now='lab/rtl-fpga docs/rtl-fpga/contratti | tar'
[ "$(grep -c "$now" "$P/compile.sh")" = 1 ]
mkdir -p "$D/repo/lab/rtl-fpga/lr10-program" "$D/before" "$D/after"      # the script as it was, in a folder like its own, reading the same git
sed "s#$now#lab/rtl-fpga | tar#" "$P/compile.sh" > "$D/repo/lab/rtl-fpga/lr10-program/compile.sh"
cp "$P/export_program.py" "$D/repo/lab/rtl-fpga/lr10-program/"; ln -s "$(git -C "$HERE" rev-parse --absolute-git-dir)" "$D/repo/.git"
run() { V4=$D/$1/v4 bash "$2/compile.sh" "$W/3x3/chip.fnx" "$D/$1/all" 6x6 --tieni-stato-morto > "$D/$1/log" 2>&1; }
run before "$D/repo/lab/rtl-fpga/lr10-program" & a=$!
run after "$P" & b=$!
wait $a && x=0 || x=$?; wait $b && y=0 || y=$?
[ $x != 0 ] && grep -q "No such file or directory: .*isa.csv" "$D/before/log" || { echo "the line of before did not stop on isa.csv (exit $x)"; tail -3 "$D/before/log"; exit 1; }
echo "line of before: stops, $(grep -o "No such file or directory: .*isa.csv" "$D/before/log" | tail -1 | sed "s#$D##")"
[ $y = 0 ] || { echo "the line of now does not work"; tail -5 "$D/after/log"; exit 1; }
for f in all.fnxp.json all.fnxp.bin all.fnxm; do
  right=$(awk -v n="/tmp/lr10p/3x3/$f" '$2 == n {print $1}' "$P/results/3x3-convert.txt")
  [ -n "$right" ] && [ "$(sha256sum < "$D/after/$f" | cut -d' ' -f1)" = "$right" ] || { echo "line of now: DIFFERENT fingerprint: $f"; exit 1; }
  echo "line of now: same fingerprint, $f"
done
