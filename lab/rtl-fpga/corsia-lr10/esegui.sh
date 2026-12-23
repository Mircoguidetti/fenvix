#!/bin/bash
# Rifà tutto. Prima servono i pezzi di lr10 senza stato morto (`o8-memorie/esegui.sh`, passo 6b). Le corse già in risultati/ non si rifanno.
# Uso: bash esegui.sh PEZZI [CARTELLA]     Tempo: circa 2 ore e mezza con 4 CPU, 9 GB.
set -euo pipefail
cd "$(dirname "$0")"
PEZZI=$1 T=${2:-/tmp/corsia-lr10}
PY="${FNX_STRUMENTI:?}/venv-o8/bin/python -I -B"
mkdir -p "$T"
g++ -O3 -march=native -std=c++17 -Wall -Wextra -o "$T/corsia" corsia.cpp
# 1. il calendario C++ è uguale a quello Python (corsie fatte con calendario_corsia.py e calendario_vincolato.py, 50 minuti)
$PY corsia_lr10.py "$PEZZI" --o risultati/python --disegno "$T/disegni" --proc 2 6:315:4:1 5:315:4:1
$PY prepara.py "$PEZZI" --o "$T/bin" --proc 2 6:315:4:1 5:315:4:1
$PY prove.py "$T/corsia" "$PEZZI" "$T/bin" "$T/disegni/p5-k315-N4-s1.pkl:2" "$T/disegni/p6-k315-N4-s1.pkl:10" | tee risultati/prove.txt
# 2. tutte le corse, ognuna ricontrollata
CONF=()
for s in 1 2 3; do
  for f in 315:4:$s 420:4:$s 331:4:$s:senza; do
    for p in 6 5 0 1 2 3 4 7; do CONF+=("$p:$f"); done
  done
done
$PY tutte.py "$T/corsia" "$PEZZI" "$T/bin" "${CONF[@]}"
# 3. un guasto messo apposta per ogni voce del ricontrollo
$PY ricontrolla.py "$PEZZI" "$T/bin/p6-k315-N4-s1.cal" --guasti | tee risultati/guasti.txt
# 4. tabelle in due modi
python3 conti.py > risultati/conti.txt
bash conti.sh risultati > risultati/conti-awk.txt
