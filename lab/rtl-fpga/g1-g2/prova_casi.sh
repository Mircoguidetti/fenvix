#!/bin/bash
# G1: the cases in cases/*/cases.txt (reviewers of rounds 35 to 45 and of docs/rtl-fpga/g1-g2/PIANO-direttive.md): the
# chip and the wrapper are built with the same bench, the same Verilator options and the same file before them, in the
# folder of the case, with relative file names. The wrapper must print the lines of the chip and end with the same code,
# or not build and say the name in the table (`stop NAME`), or stop while it runs with that text (`fatal TEXT`), or genera.py must stop with the text after `genera`; the chip must always
# run and print something. A chip of more files is a.v+b.v. Options for genera.py are in the file genera.args of the
# folder. A folder that no table names is an error. Exits with 1 if a case is not as expected.
# Usage: bash prova_casi.sh WORK [REGEX of the names]
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; WORK=$(cd "$1" && pwd); ONLY=${2:-.}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python; ENGINE=$HERE/../fase2/modello/motore.cpp
CASES=$HERE/cases; J=${FNX_POOL:-$(nproc)}
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$ENGINE" | cut -d' ' -f1)\"" "$ENGINE" -o "$WORK/libmotore.so" || exit 1
VL="verilator -Wno-fatal -Wno-lint -Wno-style -j 1 --x-initial 0 --x-assign 0"; VL_WALL="verilator -Wall -j 1"
LINK=(-CFLAGS "-I$HERE" -CFLAGS -std=c++17 -LDFLAGS "-L$WORK -lmotore -Wl,-rpath,$WORK")
rm -f "$WORK"/*.result
grep -hv '^#' "$CASES"/*/cases.txt | wc -l | grep -qx 0 && { echo "no cases"; exit 1; }
table() {  # the rows of all the tables, the folder with its round
  local t; for t in "$CASES"/*/cases.txt; do grep -v '^#' "$t" | awk -F'|' -v OFS='|' -v d="$(basename "$(dirname "$t")")" '{ $2 = d "/" $2; print }'; done
}
unused=$(comm -23 <(cd "$CASES" && ls -d */*/ | sed 's|/$||' | sort) <(table | cut -d'|' -f2 | sort -u))
[ -z "$unused" ] || { echo "folders that no table names: $unused"; exit 1; }
[ -z "$(table | cut -d'|' -f1 | sort | uniq -d)" ] || { echo "two cases with the same name"; exit 1; }
# a wrapper's folder has the name of its case folder and top module: two chips would share it
twice=$(table | awk -F'|' '{ n = split($3, t, " "); split($4, c, " "); for (i = 1; i <= n; i++) print $2, t[i], c[i] }' | sort -u | cut -d' ' -f1,2 | uniq -d)
[ -z "$twice" ] || { echo "two chips with the same folder and top module: $twice"; exit 1; }
generate() {  # generate FOLDER TOP CHIP: once for all the cases of a chip
  local d=$WORK/gen-${1//\//-}-$2 more=(); [ -f "$CASES/$1/genera.args" ] && read -ra more < "$CASES/$1/genera.args"
  # shellcheck disable=SC2086
  rm -rf "$d"; cd "$CASES/$1" && "$PY" -I "$HERE/genera.py" --top "$2" --verilog ${3//+/ } -I . -o "$d" "${more[@]}" > "$d.log" 2>&1 || touch "$d.failed"
}
one() {
  local n=$1 f=$2 tops=$3 chips=$4 tb=$5 o=$6 pre=$7 want=$8 w=$WORK/$1 a="" b rc crc=125 stops="" t c=() g=() vl=$VL how=(--binary --top-module tb) x=Vtb
  [[ "$tb" = *.cpp ]] && how=(--cc --exe --build --top-module "$tops") x=V$tops
  rm -rf "$w"; mkdir -p "$w"; cd "$CASES/$f" || return
  [ "$o" = WALL ] && o='' vl=$VL_WALL       # with every warning, and a warning stops the build
  for t in ${chips//+/ }; do c+=("$t"); done
  for t in $tops; do
    if [[ "$want" = genera\ * ]]; then
      stops="$n: ok, $want"
      grep -qF -- "${want#genera }" "$WORK/gen-${f//\//-}-$t.log" && [ -e "$WORK/gen-${f//\//-}-$t.failed" ] || {
        echo "$n: WRONG, genera.py does not stop as expected: $(tail -1 "$WORK/gen-${f//\//-}-$t.log" | cut -c1-300)"; return; }
      continue
    fi
    [ -e "$WORK/gen-${f//\//-}-$t.failed" ] && { echo "$n: WRONG, genera.py stops: $(tail -1 "$WORK/gen-${f//\//-}-$t.log" | cut -c1-300)"; return; }
    g+=("$WORK/gen-${f//\//-}-$t/guscio_$t.sv" "$WORK/gen-${f//\//-}-$t/guscio_$t.cpp")
  done
  # shellcheck disable=SC2086
  $vl "${how[@]}" $o -I. -Mdir "$w/chip" ${pre:+"$pre"} "${c[@]}" "$tb" > "$w/chip.log" 2>&1 && {
    timeout 60 "$w/chip/$x" > "$w/chip.txt" 2> "$w/chip.err"; crc=$?; a=$(cat "$w/chip.txt" "$w/chip.err" | grep -v '^- '); }
  [ "$crc" -lt 124 ] && [ -n "$a" ] || { echo "$n: WRONG, the chip does not run"; return; }
  [ -n "$stops" ] && { echo "$stops"; return; }
  # shellcheck disable=SC2086
  if $vl "${how[@]}" $o -I. -Mdir "$w/wrapper" ${pre:+"$pre"} "${g[@]}" "$HERE/guscio_comune.cpp" "$HERE/nomi.cpp" "${LINK[@]}" "$tb" > "$w/wrapper.log" 2>&1; then
    timeout 60 "$w/wrapper/$x" > "$w/wrapper.txt" 2> "$w/wrapper.err"; rc=$?
    b=$(cat "$w/wrapper.txt" "$w/wrapper.err" | grep -v '^- \|^guscio .* Vcycle')
    if [[ "$want" = fatal\ * ]] && [ "$rc" -ne 0 ] && grep -qF -- "${want#fatal }" <<< "$b"; then echo "$n: ok, $want"
    elif [ "$want" = same ] && [ "$a" = "$b" ] && [ "$rc" = "$crc" ]; then echo "$n: ok, same: $(tail -1 <<< "$a")"
    else echo "$n: WRONG, expected \"$want\", chip \"$(tail -1 <<< "$a")\" wrapper \"$(tail -1 <<< "$b")\", exit $crc and $rc"; fi
  elif [[ "$want" = stop\ * ]] && grep '^%Error' "$w/wrapper.log" | grep -qF -- "${want#stop }"; then echo "$n: ok, $want"
  else echo "$n: WRONG, expected \"$want\", the wrapper does not build: $(grep -m1 '^%Error' "$w/wrapper.log" | cut -c1-300)"; fi
}
pool() { while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do wait -n; done; "$@" & }
rm -f "$WORK"/*.failed
while read -r f t c; do pool generate "$f" "$t" "$c"; done < <(table | awk -F'|' -v r="$ONLY" '$1 ~ r {
  n = split($3, t, " "); split($4, c, " "); for (i = 1; i <= n; i++) print $2, t[i], c[i] }' | sort -u)
wait
total=0
while IFS='|' read -r n f tops chips tb o pre want; do
  [[ "$n" =~ $ONLY ]] || continue
  total=$((total + 1)); pool one "$n" "$f" "$tops" "$chips" "$tb" "$o" "$pre" "$want" > "$WORK/$n.result"
done < <(table)
wait
cat "$WORK"/*.result | tee "$WORK/prova_casi.txt"
good=$(grep -c ': ok, ' "$WORK/prova_casi.txt")
echo "$good of $total cases as expected" | tee -a "$WORK/prova_casi.txt"
[ "$total" -gt 0 ] && [ "$good" -eq "$total" ]
