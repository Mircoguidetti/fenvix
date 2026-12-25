#!/bin/bash
# The compiler of the v4 (used from outside, nothing changed) on one chip, with a result ready after 14 or 5 cycles (its own option --L)
# and with the exchange between the FPGAs hidden as far as it can. Same split between the FPGAs in every run, two attempts per FPGA.
# Usage: real_compiler.sh CHIP.fnx WORK "tori" "exchanges" "latencies"      a row per run: torus, exchange, L, VCPL, period,
# then for each FPGA: VCPL, last XSEND, instructions needed by other FPGAs, words of the longest program, instructions
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); T=$2; mkdir -p "$T"; div=()
for t in $3; do for x in $4; do for L in $5; do
  n=$T/$t-X$x-L$L; e=(); [ "$x" = 0 ] || e=(--exchange "$x")
  "${FNX_STRUMENTI:?}/venv-o8/bin/python" -B "$HERE/../../compilatore-v4/compila4.py" "$1" --F 8 --toro "$t" --memorie-ogni 4 --semi 1 2 "${e[@]}" --L "$L" \
    --processi 4 --uscita "$n" "${div[@]}" > "$n.log" 2>&1 || { tail -3 "$n.log" >&2; exit 1; }
  [ ${#div[@]} -gt 0 ] || div=(--divisione "$n.lavoro/divisione.json")
  python3 - "$n.rapporto.json" "$t" "$x" "$L" <<'P'
import json, sys
r = json.load(open(sys.argv[1]))
f = sorted(r['scelti'], key=lambda c: c['p'])
print(*sys.argv[2:], r['vcpl'], r['batches']['period'] if int(sys.argv[3]) else r['vcpl'], *(' '.join(str(c[k]) for c in f) for k in ('vcpl', 'ultimo_xsend', 'urgenti', 'programma', 'istruzioni')), sep='\t', flush=True)
P
done; done; done
