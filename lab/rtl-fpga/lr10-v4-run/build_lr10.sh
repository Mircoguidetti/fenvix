#!/bin/bash
# lr10 compiled for 8 FPGAs, as multi-fpga/github/lr10.sh does with an exchange of 1,919 cycles: the chip is downloaded and converted here, only numbers and fingerprints come out.
# Usage: bash build_lr10.sh SPLIT SEED lane|none [LEVELS] [PROCESSES]     after setup.sh     SPLIT: words-1, ops-2 ... or time2-3-0.005  SEED: 3, or 3@22x15 for another torus than 18x17 with the lane and 18x18 without     -> W/lr10/KIND.*
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"; split=$1 seed=$2 kind=$3 levels=${4:-3} processes=${5:-2}; d=$W/lr10; mkdir -p "$d"
[ -f "$W/10x10/chip.fnx" ] || LIMIT=${LIMIT:-14} bash "$LAB/lr10-program/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
sha256sum "$W/10x10/chip.fnx" | grep -q ^219896a3809b71b9cf6b730f72e26f31716dfad6209186f36535a98c65c507b2 || { echo "DIFFERENT fingerprint: chip.fnx"; exit 1; }
date -u
if [[ $split == *-*-* ]]; then                                       # of ../more-splits, from the commit of git that made it: the partition has to be the one measured there
  more=36b89c081d30bcd7373cc52d9d7aaec83c6e9146:lab/rtl-fpga/more-splits; IFS=- read -r weight number epsilon <<< "$split"
  git -C "$HERE" show "$more/pool.py" > "$HERE/pool-of-git.py"
  $PY "$HERE/pool-of-git.py" prepare "$weight" "$W/10x10/chip.fnx" "$W/hypergraph.pkl"
  $PY "$HERE/pool-of-git.py" split "$W/hypergraph.pkl" "$W/splits" "$number:$epsilon" --processes 1 | cut -c1-600
  rm "$HERE/pool-of-git.py" "$W/hypergraph.pkl"; mv "$W/splits/$split.json" "$d/split-$split.json"
  (cd "$d" && git -C "$HERE" show "$more/results/partitions.sha256" | sed -n "s/  $split.json$/  split-$split.json/p" | grep . | sha256sum -c -)
else $PY "$LAB/multi-fpga/github/split.py" "${split%-*}" "${split#*-}" "$W/10x10/chip.fnx" "$d/split-$split.json"; fi
[ "$kind" = lane ] && torus=18x17 extra=--lane || { torus=18x18 extra=; }
[[ $seed != *@* ]] || { torus=${seed#*@}; seed=${seed%@*}; }
date -u; $PY "$LAB/multi-fpga/compile_multi.py" "$W/10x10/chip.fnx" --fpgas 8 --torus $torus --memories-every 4 --seeds "$seed" --exchange 1919 --transport 2032 --levels "$levels" --L 5 $extra \
  --partition "$d/split-$split.json" --work "$W/work-$split" --processes "$processes" --out "$d/$kind" > "$d/$kind.log" 2>&1 || { tail -20 "$d/$kind.log" | cut -c1-1500; exit 1; }
grep -v '^{' "$d/$kind.log" | cut -c1-300
python3 -c "import json,sys; r=json.load(open(sys.argv[1])); print('PROGRAM', *sys.argv[2:], {k: r[k] for k in ('isa','cycles','exchange','exchange_tolerated','exchange_bound','early_reads','dead_state_removed','torus')})" \
  "$d/$kind.report.json" "$split" "seed $seed torus $torus"
$PY "$HERE/export.py" "$d/$kind" "$d/$kind.run"
sha256sum "$d/split-$split.json" "$d/$kind".fnx?.* "$d/$kind.run" | sed "s#$W/##"
