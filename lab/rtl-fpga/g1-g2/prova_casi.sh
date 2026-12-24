#!/bin/bash
# G1: the cases in cases/round35/cases.txt (reviewers of round 35 and of docs/rtl-fpga/g1-g2/PIANO-direttive.md): the
# chip and the wrapper are built with the same bench, the same Verilator options and the same file before them. The
# wrapper must print the lines of the chip, or not build and say the name in the table; the chip must always run and
# print something. A case not in the table is an error. Exits with 1 if a case is not as expected.
# Usage: bash prova_casi.sh WORK [REGEX of the names]
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; WORK=$(cd "$1" && pwd); ONLY=${2:-.}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python; ENGINE=$HERE/../fase2/modello/motore.cpp
CASES=$HERE/cases/round35; J=${FNX_POOL:-$(nproc)}
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$ENGINE" | cut -d' ' -f1)\"" "$ENGINE" -o "$WORK/libmotore.so" || exit 1
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j 1 --x-initial 0 --x-assign 0 --top-module tb"
LINK=(-CFLAGS "-I$HERE" -CFLAGS -std=c++17 -LDFLAGS "-L$WORK -lmotore -Wl,-rpath,$WORK")
rm -f "$WORK"/*.result
generate() {  # generate FOLDER TOP CHIP: once for all the cases of a chip
  local d=$WORK/gen-$1-$2
  rm -rf "$d"; "$PY" -I "$HERE/genera.py" --top "$2" --verilog "$CASES/$1/$3" -I "$CASES/$1" -o "$d" > "$d.log" 2>&1 || touch "$d.failed"
}
one() {
  local n=$1 f=$2 tops=$3 chips=$4 tb=$5 o=$6 pre=$7 want=$8 d=$CASES/$2 w=$WORK/$1 a b t c=() g=()
  rm -rf "$w"; mkdir -p "$w"
  for t in $chips; do c+=("$d/$t"); done
  for t in $tops; do
    [ -e "$WORK/gen-$f-$t.failed" ] && { echo "$n: WRONG, genera.py stops: $(tail -1 "$WORK/gen-$f-$t.log" | cut -c1-300)"; return; }
    g+=("$WORK/gen-$f-$t/guscio_$t.sv" "$WORK/gen-$f-$t/guscio_$t.cpp")
  done
  # shellcheck disable=SC2086
  $VL $o "-I$d" -Mdir "$w/chip" ${pre:+"$d/$pre"} "${c[@]}" "$d/$tb" > "$w/chip.log" 2>&1 && "$w/chip/Vtb" > "$w/chip.txt" 2>&1 \
    && a=$(grep -v '^- ' "$w/chip.txt") && [ -n "$a" ] || { echo "$n: WRONG, the chip does not run"; return; }
  # shellcheck disable=SC2086
  if $VL $o "-I$d" -Mdir "$w/wrapper" ${pre:+"$d/$pre"} "${g[@]}" "$HERE/guscio_comune.cpp" "$HERE/nomi.cpp" "${LINK[@]}" "$d/$tb" > "$w/wrapper.log" 2>&1; then
    "$w/wrapper/Vtb" > "$w/wrapper.txt" 2>&1; b=$(grep -v '^- \|^guscio .* Vcycle' "$w/wrapper.txt")
    if [ "$want" = same ] && [ "$a" = "$b" ]; then echo "$n: ok, same: $(tail -1 <<< "$a")"
    else echo "$n: WRONG, expected \"$want\", chip \"$(tail -1 <<< "$a")\" wrapper \"$(tail -1 <<< "$b")\""; fi
  elif [ "$want" != same ] && grep '^%Error' "$w/wrapper.log" | grep -qF -- "${want#stop }"; then echo "$n: ok, $want"
  else echo "$n: WRONG, expected \"$want\", the wrapper does not build: $(grep -m1 '^%Error' "$w/wrapper.log" | cut -c1-300)"; fi
}
pool() { while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do wait -n; done; "$@" & }
rm -f "$WORK"/*.failed
while read -r f t c; do pool generate "$f" "$t" "$c"; done < <(grep -v '^#' "$CASES/cases.txt" | awk -F'|' -v r="$ONLY" '$1 ~ r {
  n = split($3, t, " "); split($4, c, " "); for (i = 1; i <= n; i++) print $2, t[i], c[i] }' | sort -u)
wait
total=0
while IFS='|' read -r n f tops chips tb o pre want; do
  [[ "$n" = \#* || ! "$n" =~ $ONLY ]] && continue
  total=$((total + 1)); pool one "$n" "$f" "$tops" "$chips" "$tb" "$o" "$pre" "$want" > "$WORK/$n.result"
done < "$CASES/cases.txt"
wait
cat "$WORK"/*.result | tee "$WORK/prova_casi.txt"
good=$(grep -c ': ok, ' "$WORK/prova_casi.txt")
echo "$good of $total cases as expected" | tee -a "$WORK/prova_casi.txt"
[ "$total" -gt 0 ] && [ "$good" -eq "$total" ]
