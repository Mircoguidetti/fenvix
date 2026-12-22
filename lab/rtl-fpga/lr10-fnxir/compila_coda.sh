#!/bin/bash
# lr10-fnxir, punto 4: compila più FPGA insieme (una per processo, pezzi_lr10.py compila), al più N alla volta, sotto il
# tetto di memoria della fase 1. Uso: compila_coda.sh CARTELLA_PEZZI N k:p[:letti|:base] ...
# Con lr10 N = 1: una compilazione arriva a 5,1-5,6 GB, due insieme superano il tetto (22/12, tre prove fermate).
set -e
QUI=$(cd "$(dirname "$0")" && pwd); C=$1; N=$2; shift 2
source /home/claude/strumenti/ambiente.sh
export QUI C
printf '%s\n' "$@" | python3 $QUI/../fase1/rocket/misura_albero.py --tetto 10.7 xargs -P $N -I{} bash -c \
  'IFS=: read k p l <<<"{}"; /home/claude/strumenti/venv/bin/python -I $QUI/pezzi_lr10.py compila $C $p $k $l > $C/k$k-p$p${l:+-$l}.log 2>&1'
