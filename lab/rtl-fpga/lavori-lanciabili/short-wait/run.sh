#!/bin/bash
# First test of docs/rtl-fpga/lavori-lanciabili/STRADA-5.5x-25-12.md, par. 7: lr10 with memory, 8 FPGAs of 324 cores, compiler v4 as it is in
# the commit PINNED, a result ready after L cycles instead of 14. Same split between the FPGAs and same six attempts for every L; the split
# between the cores does not depend on L either. With --exchange every attempt gives two schedules: the one of X = 0 and the one that sends early.
# Usage: run.sh CHIP.fnx WORK "latencies" [exchange] [seeds]      WORK/L<n>.rapporto.json, WORK/L<n>.log; candidates.py reads them
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); chip=$1 T=$2 X=${4:-1919} seeds=${5:-1 2 3 4 5 6}; PINNED=${PINNED:-2041ae2c}
V4=$T/v4; [ -d "$V4/lab" ] || { mkdir -p "$V4"; git -C "$HERE/../../../.." archive "$PINNED" lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$V4"; }
for L in $3; do
  split=(); [ ! -f "$T/split.json" ] || split=(--divisione "$T/split.json")
  python3 "$V4/lab/rtl-fpga/fase1/rocket/misura_albero.py" --tetto "${LIMIT:-14}" "${FNX_STRUMENTI:?}/venv-o8/bin/python" -B "$V4/lab/rtl-fpga/compilatore-v4/compila4.py" \
    "$chip" --F 8 --toro "${TORUS:-18x18}" --memorie-ogni 4 --semi $seeds --exchange "$X" --L "$L" --processi "${JOBS:-4}" --uscita "$T/L$L" "${split[@]}" > "$T/L$L.log" 2>&1 \
    || { tail -5 "$T/L$L.log"; exit 1; }
  [ -f "$T/split.json" ] || cp "$T/L$L.lavoro/divisione.json" "$T/split.json"
  rm -f "$T/L$L".lavoro/cand-*.pkl "$T/L$L.fnxp".*            # gigabytes; every number is in the report
  tail -3 "$T/L$L.log" | cut -c1-300; sha256sum "$T/split.json"
done
