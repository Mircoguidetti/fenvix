#!/bin/bash
# lr10 with memory, 8 FPGAs of 324 cores, compiler v4 at the commit PINNED (the same of lavori-lanciabili/short-wait/run.sh of the other
# account, so that the numbers can be put side by side), with the split among the FPGAs weighted as SPLIT_WEIGHT says.
# Usage: SPLIT_WEIGHT=ops|words bash run.sh CHIP.fnx OUT L "seeds" [exchange]        OUT.log, OUT.rapporto.json
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); chip=$1 out=$2 L=$3 seeds=$4 X=${5:-0}; PINNED=${PINNED:-2041ae2c}; S=${FNX_STRUMENTI:?}; : "${SPLIT_WEIGHT:?say SPLIT_WEIGHT=ops (the weight of the compiler) or words}"
V4=${V4:-/tmp/lr10p/v4-$PINNED}      # taken out of git in a folder apart and moved when whole: a broken copy is never used
[ -d "$V4/lab" ] || { rm -rf "$V4.part"; mkdir -p "$V4.part"; git -C "$HERE/../../.." archive "$PINNED" lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$V4.part"; mv "$V4.part" "$V4"; }
ex=(); [ "$X" = 0 ] || ex=(--exchange "$X")
python3 "$V4/lab/rtl-fpga/fase1/rocket/misura_albero.py" --tetto "${LIMIT:-13}" "$S/venv-o8/bin/python" -B "$HERE/weighted_split.py" "$V4/lab/rtl-fpga" \
  "$chip" --F 8 --toro "${TORUS:-18x18}" --memorie-ogni 4 --semi $seeds --L "$L" --processi "${JOBS:-2}" --uscita "$out" "${ex[@]}" > "$out.log" 2>&1 \
  || { tail -5 "$out.log"; exit 1; }
rm -f "$out".lavoro/cand-*.pkl "$out.fnxp".*
tail -3 "$out.log" | cut -c1-300
