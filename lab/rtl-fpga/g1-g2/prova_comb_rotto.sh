#!/bin/bash
# G3: the bench of cases/g3/mix must find each defect put by hand in the wrapper of that chip: a register of the cone that
# arrives one cycle late, the second write of a memory lost, a sum changed into a difference, an input read only at the
# edge. The wrapper as it is must print the lines of the chip. With only --fnx genera.py must stop.
# Usage: bash prova_comb_rotto.sh WORK
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; W=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python; ENGINE=$HERE/../fase2/modello/motore.cpp; C=$HERE/cases/g3/mix
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$ENGINE" | cut -d' ' -f1)\"" "$ENGINE" -o "$W/libmotore.so" || exit 1
"$PY" -I "$HERE/genera.py" --top mix --verilog "$C/mix.v" -o "$W/gen" > "$W/genera.log" 2>&1 || { tail -1 "$W/genera.log"; exit 1; }
e=0
"$PY" -I "$HERE/genera.py" --top mix --fnx "$W/gen/mix.fnx" --nessun-segno -o "$W/gen-fnx" > "$W/genera-fnx.log" 2>&1 && e=1
grep -q "they need the source too (--verilog)" "$W/genera-fnx.log" || e=1
echo "only --fnx: $(tail -1 "$W/genera-fnx.log" | cut -c1-200)"
"$PY" -I - "$W/gen/guscio_mix.sv" "$W" <<'P' || { echo "a defect could not be put in the wrapper"; exit 1; }
import re, sys
text, work = open(sys.argv[1]).read(), sys.argv[2]
def put(name, pattern, change):
    new, n = re.subn(pattern, change, text, count=1, flags=re.M)
    assert n == 1, name
    open(f'{work}/{name}.sv', 'w').write(new)
put('right', r'\Z', '')
put('late', r'^    (fnx_r_\d+) <= (fnx_t_fnx_r_\d+);', r'    \1 <= $past_\1; $past_\1 = \2;'.replace('$past', 'late'))
late = open(f'{work}/late.sv').read()
n = re.search(r'late_(fnx_r_\d+)', late).group(1)
open(f'{work}/late.sv', 'w').write(re.sub(rf'^  reg (\[\d+:0\]) {n} = (.*);', rf'  reg \1 {n} = \2; reg \1 late_{n} = \2;', late, flags=re.M))
put('lost', r'^    if \(fnx_t_fnx_w_\d+_1_en.*\n', '')
put('sum', r'^(  wire \[7:0\] fnx_n_\d+ = fnx_n_\d+) \+', r'\1 -')
put('input', r'^  wire \[7:0\] (fnx_n_\d+) = in;', r'  reg [7:0] \1 = 0; always @(posedge clk) \1 = in;')
late = open(f'{work}/input.sv').read()       # the output that is the input itself reads it at the edge too
new, n = re.subn(r'^  assign thru = in;', '  assign thru = ' + re.search(r'reg \[7:0\] (fnx_n_\d+) = 0;', late).group(1) + ';', late, flags=re.M)
assert n == 1, 'input'
open(f'{work}/input.sv', 'w').write(new)
P
run() {     # run NAME FILES...
  local n=$1; shift
  verilator -Wno-fatal -Wno-lint -Wno-style --binary -j 1 --x-initial 0 --x-assign 0 --top-module tb -Mdir "$W/obj-$n" "$@" "$C/tb.sv" \
    > "$W/build-$n.log" 2>&1 || { echo "does not build" > "$W/$n.txt"; return; }
  "$W/obj-$n/Vtb" 2> "$W/$n.err" | grep -v '^- ' > "$W/$n.txt"
}
run chip "$C/mix.v" &
for n in right late lost sum input; do
  run $n "$W/$n.sv" "$W/gen/guscio_mix.cpp" "$HERE/guscio_comune.cpp" "$HERE/nomi.cpp" -CFLAGS "-I$HERE" -CFLAGS -std=c++17 \
    -LDFLAGS "-L$W -lmotore -Wl,-rpath,$W" &
done
wait
[ "$(wc -l < "$W/chip.txt")" -gt 1000 ] || e=1
for n in right late lost sum input; do
  d=$(diff "$W/chip.txt" "$W/$n.txt" | grep -c '^[<>]')
  grep "does not build\|Fatal" "$W/$n.txt" && e=1
  [ $n = right ] && [ "$d" -ne 0 ] && e=1
  [ $n != right ] && [ "$d" -eq 0 ] && e=1
  echo "$n: $d lines different from the chip of $(wc -l < "$W/chip.txt")"
done
echo "exit $e"; exit $e
