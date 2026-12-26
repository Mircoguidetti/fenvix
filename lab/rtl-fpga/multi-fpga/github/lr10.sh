#!/bin/bash
# lr10 from its Verilog to a program for 8 FPGAs, on a free standard machine: 5 stages, every FPGA with the same seed.
# The chip has no license: every machine downloads it and builds it; only numbers and fingerprints come out.
# Usage: bash lr10.sh SPLIT SEED lane|none      SPLIT: ops-1 (the one of the compiler), words-1, ops-2 ...        lane: 306 cores; none: 324, then 330
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); M=$HERE/..; LAB=$HERE/../..; split=$1 seed=$2 kind=$3
export FNX_STRUMENTI=${FNX_STRUMENTI:?} DEMO=${DEMO:?} W=${W:?}; export FERMO=$W/pinned
S=$FNX_STRUMENTI; mkdir -p "$W"
DEST=$S bash "$LAB/installa.sh" > "$W/tools.log" 2>&1 || { tail -20 "$W/tools.log"; exit 1; }
[ -d "$S/venv-o8" ] || { python3.13 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
source "$S/ambiente.sh"; PY="$S/venv-o8/bin/python -B"
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
LIMIT=14 bash "$LAB/lr10-program/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
echo "219896a3 expected"; sha256sum "$W/10x10/chip.fnx" | grep -q ^219896a3 || { echo "another chip"; exit 1; }
date -u; $PY "$HERE/split.py" "${split%-*}" "${split#*-}" "$W/10x10/chip.fnx" "$W/split.json"; sha256sum "$W/split.json"
[ "$kind" = lane ] && toruses=18x17 extra=--lane jobs=3 || { toruses="18x18 22x15" extra= jobs=2; }
for torus in $toruses; do for X in 1919 2700; do             # the exchange expected, and one longer than what the circuit can make with a transport of 2,032 (exchange_bound)
  date -u; out=$W/$torus-$X
  $PY "$M/compile_multi.py" "$W/10x10/chip.fnx" --fpgas 8 --torus $torus --memories-every 4 --seeds "$seed" --exchange $X --transport 2032 --levels 3 --L 5 $extra \
    --partition "$W/split.json" --work "$W/work" --processes $jobs --out "$out" > "$out.log" 2>&1 || { tail -20 "$out.log" | cut -c1-1500; exit 1; }
  grep -v '^{' "$out.log" | cut -c1-400
  echo "RESULT $split $seed $kind $torus $(python3 -c "import json,sys; r=json.load(open(sys.argv[1])); print(json.dumps(r))" "$out.report.json")"
  date -u; $PY "$M/run_chip.py" "$W/10x10/chip.fnx" "$out" --cycles 30 --seed "$seed" --every 10
done; done
date -u
