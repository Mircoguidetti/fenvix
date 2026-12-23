#!/bin/bash
# conti.txt (Python) e conti-awk.txt (jq, sort, awk) hanno gli stessi numeri? Uso: bash confronta.sh risultati
# Ogni riga di awk deve esserci in Python con le stesse cifre; i tetti di core si confrontano in ordine (N, prudente, tetto).
set -euo pipefail
: "${1:?serve la cartella dei risultati}"
norma() { grep -v '^#' "$1" | grep -v '|' | grep -v ' / ' | sed 's/ (800 URAM)//; s/ (960 URAM)//; s/, tetto delle LUT del core di oggi/-LUT/' | sort -u; }
manca=$(comm -13 <(norma "$1/conti.txt") <(norma "$1/conti-awk.txt"))
[ -z "$manca" ] || { echo "righe diverse:"; echo "$manca"; exit 1; }
diff <(grep '|' "$1/conti.txt" | grep -v '^#' | awk -F' [|] ' '{ print $2, $NF }') <(grep -v '^#' "$1/conti-awk.txt" | grep ' / ' | awk '{ print $3, $4, $5, $6 }')
echo "uguali: $(norma "$1/conti-awk.txt" | wc -l) righe e $(grep -v '^#' "$1/conti-awk.txt" | grep -c ' / ') tetti"
