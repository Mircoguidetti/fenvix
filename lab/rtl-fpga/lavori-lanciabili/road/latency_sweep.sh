#!/bin/bash
# How many engine cycles one chip cycle takes when a result is ready after L cycles instead of 14, with the lane scheduler of
# corsia-lr10 (used from outside: only its constant L changes, in a copy). Every schedule is checked again by ricontrolla.py, same change.
# Usage: [LANE_AT="14 5"] [NF=8] latency_sweep.sh PIECES WORK "FPGAs" "cores per FPGA" "latencies"      PIECES from lr10-fnxir/pezzi_lr10.py prepara or whole_piece.py
# FUSE=1: with the richer instructions of fuse.py, in the copies of prepara.py and ricontrolla.py
# X=1933: every value for another FPGA must leave X cycles before the end (exchange time); the VCPL is then the period with the exchange hidden
#   as far as this split allows. The check is told to add the same X, and still finds the end by itself.
# Rows: chip piece, cores, L, lane (0/1), VCPL, limit of this split, heaviest core, instructions+sends+copies, mistakes found by the check
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$HERE/../..; PIECES=$1 T=$2
PY="${FNX_STRUMENTI:?}/venv-o8/bin/python -I -B"
mkdir -p "$T/bin"
fused() { [ -z "${FUSE:-}" ] || sed -i "s/lut\.fondi(W)\[0\]/__import__('fuse').fuse(lut.fondi(W)[0])[0]/; s#^import lr10 #sys.path.insert(0, '$HERE'); import lr10 #" "$1"; }
first=$T/first; rm -rf "$first"; mkdir -p "$first"; for x in "$R"/*; do ln -s "$(realpath "$x")" "$first/"; done
rm "$first/corsia-lr10"; cp -r "$R/corsia-lr10" "$first/"; fused "$first/corsia-lr10/prepara.py"
CONF=(); for p in $3; do for k in $4; do CONF+=("$p:$k:4:1"); done; done
$PY "$first/corsia-lr10/prepara.py" "$PIECES" --o "$T/bin" --proc 3 "${CONF[@]}" >&2
one() {  # p k L lane
  d=$T/L$3; n=p$1-k$2-N4-s1; o=$d/$n-$4; mkdir -p "$o"
  extra=(); [ "$4" = 1 ] && extra=(--passi 300 --giri-passo 3 --pazienza 40 --catene 8 --nf "${NF:-8}")
  json=$("$d/corsia" "$T/bin/$n.bin" "$o/$n.cal" --giri 30 "${extra[@]}")
  cp "$T/bin/$n.div.pkl" "$o/"
  check=$($PY "$d/copy/corsia-lr10/ricontrolla.py" "$PIECES" "$o/$n.cal") || check="FAILED $check"
  rm "$o/$n.cal"
  printf 'p%s\t%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$json" "$(tr '\n\t' '  ' <<<"$check")"
}
export -f one; export T PY PIECES NF
for L in $5; do                      # a copy of the tree for each L: the check imports its neighbours by relative path
  d=$T/L$L; rm -rf "$d"; mkdir -p "$d/copy"
  for x in "$R"/*; do ln -s "$(realpath "$x")" "$d/copy/"; done
  rm "$d/copy/corsia-lr10"; cp -r "$R/corsia-lr10" "$d/copy/"
  sed -i "s/const int L = 14, CICLI/const int L = $L, CICLI/" "$d/copy/corsia-lr10/corsia.cpp"
  sed -i "s/vcpl=vcpl, L=14, Lf=Lf/vcpl=vcpl, L=$L, Lf=Lf/" "$d/copy/corsia-lr10/ricontrolla.py"
  sed -i "s/^static int durata(const Nodo &z) { return pipe_(z.core) /&+ (z.tipo == XINVIO ? ${X:-0} : 0) /" "$d/copy/corsia-lr10/corsia.cpp"
  grep -q "XINVIO ? ${X:-0} : 0" "$d/copy/corsia-lr10/corsia.cpp"
  sed -i "s/^\( *\)fine = max(.*/&  # X/; s/err\['vcpl'\] += fine/fine = max([fine] + [t + pipe(c) + ${X:-0} for tipo, c, _d, _k, _x, t in nodi if tipo == 'xinvio']); &/" "$d/copy/corsia-lr10/ricontrolla.py"
  fused "$d/copy/corsia-lr10/ricontrolla.py"
  grep -q "const int L = $L, CICLI" "$d/copy/corsia-lr10/corsia.cpp"; grep -q "L=$L, Lf=Lf" "$d/copy/corsia-lr10/ricontrolla.py"
  g++ -O3 -march=native -std=c++17 -o "$d/corsia" "$d/copy/corsia-lr10/corsia.cpp"
done
for L in $5; do for p in $3; do for k in $4; do echo "$p $k $L 0"; [[ " ${LANE_AT-14} " == *" $L "* ]] && echo "$p $k $L 1"; done; done; done \
  | grep . | xargs -P 4 -L 1 bash -c 'one $0 $1 $2 $3'
