#!/bin/bash
# La rimisura dei tre Rocket. Uso: bash rimisura.sh CARTELLA_TSV (nuova, percorso assoluto)    Chip come nel README.
# Tempo STIMATO: circa 25 minuti con 3 processi, fino a 4 GB.
set -euo pipefail
T=$1; case "$T" in /*) ;; *) echo "serve un percorso assoluto"; exit 1;; esac
mkdir -p "$T"; [ -z "$(ls -A "$T")" ] || { echo "$T non è vuota"; exit 1; }
cd "$(dirname "$0")"
. "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY="$FNX_STRUMENTI/venv-o8/bin/python -I -B" R=risultati/rimisura
mkdir -p $R
declare -A P
for c in sr1_k64_Lf4_s4 br1_k128_Lf4_s4 br6_k256_Lf4_s4; do
  $PY rimisura.py $c $([ $c = sr1_k64_Lf4_s4 ] && echo --verilator) --o $R --tsv "$T" > "$T.$c.log" 2>&1 & P[$c]=$!
done
male=0
for c in "${!P[@]}"; do wait "${P[$c]}" || { male=1; echo "$c non è finita: $T.$c.log"; tail -3 "$T.$c.log" | cut -c1-1500; }; done
[ $male = 0 ] || exit 1
for c in sr1_k64_Lf4_s4 br1_k128_Lf4_s4 br6_k256_Lf4_s4; do grep -P '\tprima\t' "$T.$c.log"; done | tee $R/righe.txt
bash conta.sh "$T" | tee $R/conto-awk.txt                         # secondo conto: 9 calendari, i legami di ogni chip, 0 spezzati
[ "$(awk '($2 == 108 || $2 == 299 || $2 == 2118) && $3 == 0' $R/conto-awk.txt | wc -l)" = 9 ] || { echo "il secondo conto non torna"; exit 1; }
