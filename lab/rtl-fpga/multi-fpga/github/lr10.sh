#!/bin/bash
# lr10 from its Verilog to a program for 8 FPGAs, on a free standard machine: 5 stages, every FPGA with the same seed.
# The chip has no license: every machine downloads it and builds it; only numbers and fingerprints come out.
# Usage: bash lr10.sh SPLIT SEED lane|none|keep [golden|record]      SPLIT: ops-1 (the one of the compiler), words-1, ops-2 ...        lane: 306 cores; none: 324, then 330;
#        keep: 324, with --keep-dead-state, and the split is of the chip with that state too
#        golden: only the first torus and the exchange expected; the fingerprints of the files have to be those of golden_lr10.txt; record: the same, and they are only printed
# M: folder of the compiler, if it is not the one of this file
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); M=${M:-$HERE/..}; LAB=$HERE/../..; split=$1 seed=$2 kind=$3 golden=${4:-}
export FNX_STRUMENTI=${FNX_STRUMENTI:?} DEMO=${DEMO:?} W=${W:?}; export FERMO=$W/pinned
S=$FNX_STRUMENTI; mkdir -p "$W"
DEST=$S bash "$LAB/installa.sh" > "$W/tools.log" 2>&1 || { tail -20 "$W/tools.log"; exit 1; }
[ -d "$S/venv-o8" ] || { python3.13 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
source "$S/ambiente.sh"; PY="$S/venv-o8/bin/python -B"
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
LIMIT=14 bash "$LAB/lr10-program/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
echo "219896a3 expected"; sha256sum "$W/10x10/chip.fnx" | grep -q ^219896a3 || { echo "another chip"; exit 1; }
state=; [ "$kind" != keep ] || state=--keep-dead-state
date -u; $PY "$HERE/split.py" "${split%-*}" "${split#*-}" "$W/10x10/chip.fnx" "$W/split.json" $state; sha256sum "$W/split.json"
extra="--partition $W/split.json" exchanges="1919 2700" wrong=0
case $kind in
  lane) toruses=18x17 extra="$extra --lane" jobs=3;;
  none) toruses="18x18 22x15" jobs=2;;
  keep) toruses=18x18 extra="$extra $state" jobs=2;;
  *) echo "lane, none or keep, not $kind"; exit 1;;
esac
[ -z "$golden" ] || { toruses=${toruses%% *} exchanges=1919; }
for torus in $toruses; do for X in $exchanges; do             # the exchange expected, and one longer than what the circuit can make with a transport of 2,032 (exchange_bound)
  date -u; out=$W/$torus-$X
  $PY "$M/compile_multi.py" "$W/10x10/chip.fnx" --fpgas 8 --torus $torus --memories-every 4 --seeds "$seed" --exchange $X --transport 2032 --levels 3 --L 5 $extra \
    --work "$W/work" --processes $jobs --out "$out" > "$out.log" 2>&1 || { tail -20 "$out.log" | cut -c1-1500; exit 1; }
  grep -v '^{' "$out.log" | cut -c1-400
  echo "RESULT $split $seed $kind $torus $(python3 -c "import json,sys; r=json.load(open(sys.argv[1])); print(json.dumps(r))" "$out.report.json")"
  for suffix in .fnxp.json .fnxp.bin .fnxc.bin .removed.txt; do
    [ -f "$out$suffix" ] || continue
    line="$split $seed $kind $torus $X $suffix $(sha256sum < "$out$suffix" | cut -c1-64)"; echo "FINGERPRINT $line"
    [ "$golden" != golden ] || grep -qxF "$line" "$HERE/golden_lr10.txt" || { echo "ANOTHER PROGRAM: golden_lr10.txt says $(grep "^${line% *} " "$HERE/golden_lr10.txt")"; wrong=1; }
  done
  early=$(python3 -c "import json,sys; print(json.load(open(sys.argv[1]))['early_reads'])" "$out.report.json")
  if [ "$kind" = keep ] && [ "$early" != 0 ]; then echo "$early early reads: run_chip.py cannot compare it"; continue; fi
  date -u; $PY "$M/run_chip.py" "$W/10x10/chip.fnx" "$out" --cycles 30 --seed "$seed" --every 10
done; done
date -u
exit $wrong
