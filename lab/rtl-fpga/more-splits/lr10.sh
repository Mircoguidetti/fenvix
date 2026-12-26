#!/bin/bash
# lr10 with one partition between the 8 FPGAs, from its Verilog to a program compared with the chip, on a free standard machine.
# The same steps and options as ../multi-fpga/github/lr10.sh; only the partition is made by pool.py, and it has to be the one chosen before (SHA).
# The chip has no license: every machine downloads it; only numbers and fingerprints come out.
# Usage: bash lr10.sh WEIGHT-SEED-EPSILON SHA SEED lane|none         SHA: first characters of the sha256 of the partition; SEED: of the split between the cores
#        SEED may be FIRST-LAST: every FPGA keeps the seed of its own shortest computation (compile_multi.py --seeds); the result is called WEIGHT-SEED-EPSILON-of-N, seed FIRST
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); LAB=$HERE/..; M=$LAB/multi-fpga; split=$1 sha=$2 seed=$3 kind=$4
[[ $split =~ ^(ops|words|cost|time2?|even)-[0-9]+-0\.[0-9]+$ && $sha =~ ^[0-9a-f]{8,}$ && $seed =~ ^[0-9]+(-[0-9]+)?$ && $kind =~ ^(lane|none)$ ]] || { echo "arguments: $*"; exit 1; }
export FNX_STRUMENTI=${FNX_STRUMENTI:?} DEMO=${DEMO:?} W=${W:?}; export FERMO=$W/pinned
S=$FNX_STRUMENTI; mkdir -p "$W"
echo "COMPILER $(git -C "$HERE" rev-parse HEAD)"
for again in 60 180 0; do                                    # a download may fail (a 503 of GitHub, 26/12); what is there already is not made again
  DEST=$S bash "$LAB/installa.sh" > "$W/tools.log" 2>&1 && break
  tail -20 "$W/tools.log"; [ $again != 0 ] || exit 1; sleep $again
done
[ -d "$S/venv-o8" ] || { python3.13 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
source "$S/ambiente.sh"; PY="$S/venv-o8/bin/python -B"
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
LIMIT=14 bash "$LAB/lr10-program/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
sha256sum "$W/10x10/chip.fnx" | grep -q ^219896a3 || { echo "another chip"; exit 1; }
date -u
if [ -f "$HERE/results/$split.json.xz" ]; then                  # made before: `even` takes KaHyPar more than half an hour
  xz -dc "$HERE/results/$split.json.xz" > "$W/split.json"
else
  IFS=- read -r weight number epsilon <<< "$split"
  $PY "$HERE/pool.py" prepare "$weight" "$W/10x10/chip.fnx" "$W/hypergraph.pkl"
  $PY "$HERE/pool.py" split "$W/hypergraph.pkl" "$W/splits" "$number:$epsilon" --processes 1
  cp "$W/splits/$split.json" "$W/split.json"
fi
sha256sum "$W/split.json"
sha256sum "$W/split.json" | grep -q "^$sha" || { echo "another partition than the one chosen"; exit 1; }
[ "$kind" = lane ] && toruses=18x17 extra=--lane jobs=3 || { toruses="18x18 22x15" extra= jobs=2; }
seeds=$(seq -s ' ' "${seed%-*}" "${seed#*-}") name=$split; [ -n "$seeds" ] || { echo "no seeds: $seed"; exit 1; }
[[ $seed != *-* ]] || name=$split-of-$(wc -w <<< "$seeds")
seed=${seed%-*}
for torus in $toruses; do for X in 1919 2700; do
  date -u; out=$W/$torus-$X
  $PY "$M/compile_multi.py" "$W/10x10/chip.fnx" --fpgas 8 --torus $torus --memories-every 4 --seeds $seeds --exchange $X --transport 2032 --levels 3 --L 5 $extra \
    --partition "$W/split.json" --work "$W/work" --processes $jobs --out "$out" > "$out.log" 2>&1 || { tail -20 "$out.log" | cut -c1-1500; exit 1; }
  grep -v '^{' "$out.log" | cut -c1-400
  echo "RESULT $name $seed $kind $torus $(python3 -c "import json,sys; r=json.load(open(sys.argv[1])); print(json.dumps(r))" "$out.report.json")"
  date -u; $PY "$M/run_chip.py" "$W/10x10/chip.fnx" "$out" --cycles 30 --seed "$seed" --every 10
done; done
date -u
