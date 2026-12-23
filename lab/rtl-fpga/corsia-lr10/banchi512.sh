#!/bin/bash
# Prova a parte, fuori dalla regola: la stessa ricerca di tutte.py a 315 core con 512 registri per banco della corsia invece di 256.
# Uso: bash banchi512.sh CORSIA PEZZI CARTELLA_BIN SEME     Scrive risultati/banchi512-s<SEME>.jsonl (FPGA 0-7) e .tsv (il ricontrollo)
set -euo pipefail
CORSIA=$(realpath "$1") PEZZI=$(realpath "$2") B=$(realpath "$3") S=$4
cd "$(dirname "$0")"
PY="${FNX_STRUMENTI:?}/venv-o8/bin/python -I -B"
O=$(mktemp -d)
seq 0 7 | xargs -P 3 -I{} sh -c "ln -s $B/p{}-k315-N4-s$S.div.pkl $O/ && $CORSIA $B/p{}-k315-N4-s$S.bin $O/p{}-k315-N4-s$S.cal \
  --giri 5 --passi 400 --giri-passo 3 --pazienza 40 --catene 16 --registri 512 > $O/p{}.json"
cat "$O"/p?.json > "risultati/banchi512-s$S.jsonl"
$PY ricontrolla.py "$PEZZI" "$O"/p?-k315-N4-s"$S".cal --registri 512 --o "risultati/banchi512-s$S.tsv"
rm -r "$O"
