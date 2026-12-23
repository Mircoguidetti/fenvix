#!/bin/bash
# Rifà tutto. Prima servono i pezzi di lr10 senza stato morto (`o8-memorie/esegui.sh`, passo 6b). Le corse già in risultati/ non si rifanno.
# Uso: bash esegui.sh PEZZI [CARTELLA]     Tempo: circa 2 ore e mezza, più 45 minuti per il passo 5, con 4 CPU, fino a 9 GB con una divisione alla volta.
set -euo pipefail
cd "$(dirname "$0")"
PEZZI=$1 T=${2:-/tmp/corsia-lr10}
PY="${FNX_STRUMENTI:?}/venv-o8/bin/python -I -B"
mkdir -p "$T"
g++ -O3 -march=native -std=c++17 -Wall -Wextra -o "$T/corsia" corsia.cpp
# 1. il calendario C++ è uguale a quello Python (corsie fatte con calendario_corsia.py e calendario_vincolato.py, 50 minuti)
$PY corsia_lr10.py "$PEZZI" --o risultati/python --disegno "$T/disegni" --proc 2 6:315:4:1 5:315:4:1
$PY prepara.py "$PEZZI" --o "$T/prova" --proc 2 6:315:4:1 5:315:4:1
$PY prove.py "$T/corsia" "$PEZZI" "$T/prova" "$T/disegni/p5-k315-N4-s1.pkl:2" "$T/disegni/p6-k315-N4-s1.pkl:10" | tee risultati/prove.txt
# 2. tutte le corse, ognuna ricontrollata
CONF=()
for s in 1 2 3; do
  for f in 315:4:$s 420:4:$s 331:4:$s:senza 420:4:$s:senza; do
    for p in 6 5 0 1 2 3 4 7; do CONF+=("$p:$f"); done
  done
done
$PY tutte.py "$T/corsia" "$PEZZI" "$T/bin" "${CONF[@]}"
# 2b. a parte: 512 registri per banco della corsia, seme 1 (serve la divisione anche se il JSON c'è già)
$PY prepara.py "$PEZZI" --o "$T/bin" --proc 1 {0..7}:315:4:1
bash banchi512.sh "$T/corsia" "$PEZZI" "$T/bin" 1
# 3. un guasto messo apposta per ogni voce del ricontrollo
C="$T/bin/p6-k315-N4-s1.cal"; [ -e "$C" ] || C="$T/prova/p6-k315-N4-s1.cal"
$PY ricontrolla.py "$PEZZI" "$C" --guasti | tee risultati/guasti.txt
# 4. tabelle in due modi
python3 conti.py > risultati/conti.txt
bash conti.sh risultati > risultati/conti-awk.txt
# 5. a parte: ricerca più lunga sulle FPGA 0 e 6, seme 1 (circa 45 minuti una alla volta, 12 con 4 insieme), poi il ricontrollo
mkdir -p "$T/lunga"
for x in 0:315 0:420 6:315 6:420; do
  n="p${x%:*}-k${x#*:}-N4-s1"
  $PY prepara.py "$PEZZI" --o "$T/bin" --proc 1 "$x:4:1" >&2      # salta le divisioni già fatte
  ln -sf "$(realpath "$T/bin/$n.div.pkl")" "$T/lunga/"
  "$T/corsia" "$T/bin/$n.bin" "$T/lunga/$n.cal" --giri 5 --passi 600 --giri-passo 5 --pazienza 60 --catene 8
done > risultati/lunga-s1.jsonl
$PY ricontrolla.py "$PEZZI" "$T"/lunga/*.cal > risultati/lunga-ricontrollo.txt
