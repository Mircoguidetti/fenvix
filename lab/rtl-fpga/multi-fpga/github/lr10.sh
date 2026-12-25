#!/bin/bash
# lr10 from its Verilog to a program for 8 FPGAs, on a free standard machine: 5 stages, exchange 1,919, every FPGA with the same seed.
# The chip has no license: every machine downloads it and builds it; only numbers and fingerprints come out.
# Usage: bash lr10.sh SPLIT SEED lane|none      SPLIT: ops-1 (the one of the compiler), words-1, ops-2 ...        lane: 306 cores; none: 324, then 330
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); M=$HERE/..; LAB=$HERE/../..; split=$1 seed=$2 kind=$3
export FNX_STRUMENTI=${FNX_STRUMENTI:?} DEMO=${DEMO:?} W=${W:?}; export FERMO=$W/pinned
S=$FNX_STRUMENTI; mkdir -p "$S/dl" "$W"
get() { [ -f "$S/dl/$2" ] || curl -fsSL --retry 6 --retry-all-errors -o "$S/dl/$2" "$1"; echo "$3  $S/dl/$2" | sha256sum -c --quiet -; }
# the versions of ../../installa.sh, without Verilator
get https://github.com/llvm/circt/releases/download/firtool-1.165.0/circt-full-shared-linux-x64.tar.gz circt.tar.gz 9ffa53e8159eee87b5aa81e67cd0de8e2efcb614359cab9fed9f454e0dd46ca6
get https://raw.githubusercontent.com/kahypar/kahypar/v1.3.7/config/km1_kKaHyPar_sea20.ini km1_kKaHyPar_sea20.ini fcac49bf0ba547cabee11f0cdb67a45ac402531a18547db65562afdb810c6466
[ -d "$S/circt" ] || { mkdir -p "$S/circt"; tar xzf "$S/dl/circt.tar.gz" -C "$S/circt" --strip-components=1; }
[ -d "$S/venv-o8" ] || { python3.13 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6 z3-solver==4.13.4.0; }
mkdir -p "$S/inst/lib"; cp "$(find "$S/venv-o8" -name libz3.so | head -1)" "$S/inst/lib/libz3.so.4"
cat > "$S/ambiente.sh" <<EOF
export PATH="$S/circt/bin:\$PATH" LD_LIBRARY_PATH="$S/inst/lib" FNX_STRUMENTI="$S" FNX_KAHYPAR_INI="$S/dl/km1_kKaHyPar_sea20.ini"
EOF
source "$S/ambiente.sh"; PY="$S/venv-o8/bin/python -B"
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
LIMIT=14 bash "$LAB/lr10-program/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
echo "219896a3 expected"; sha256sum "$W/10x10/chip.fnx" | grep -q ^219896a3 || { echo "another chip"; exit 1; }
date -u; $PY "$HERE/split.py" "${split%-*}" "${split#*-}" "$W/10x10/chip.fnx" "$W/split.json"; sha256sum "$W/split.json"
[ "$kind" = lane ] && toruses=18x17 extra=--lane jobs=3 || { toruses="18x18 22x15" extra= jobs=2; }
for torus in $toruses; do
  date -u; out=$W/$torus
  $PY "$M/compile_multi.py" "$W/10x10/chip.fnx" --fpgas 8 --torus $torus --memories-every 4 --seeds "$seed" --exchange 1919 --transport 2032 --L 5 $extra \
    --partition "$W/split.json" --work "$W/work" --processes $jobs --out "$out" > "$out.log" 2>&1 || { tail -20 "$out.log" | cut -c1-1500; exit 1; }
  grep -v '^{' "$out.log" | cut -c1-400
  echo "RESULT $split $seed $kind $torus $(python3 -c "import json,sys; r=json.load(open(sys.argv[1])); print(json.dumps(r))" "$out.report.json")"
  date -u; $PY "$M/run_chip.py" "$W/10x10/chip.fnx" "$out" --cycles 30 --seed "$seed" --every 10
done
date -u
