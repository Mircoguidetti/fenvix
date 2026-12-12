#!/bin/bash
# Secondo modo (indipendente dal Python): dalla lista "O indirizzo dimensione" / "R bersaglio"
# rifà in awk il taglio in pagine da 2 MB e conta i bersagli distinti per pagina e in tutto.
# Uso: check_pages.sh <file dump>
f=$1
awk 'BEGIN{P=2097152; page=0; used=0}
$1=="O"{ if (used+$3>P){page++; used=0}; used+=$3; next }
$1=="R"{ print page, $2 }' "$f" > "$f.pr"
echo "riferimenti_uscenti $(wc -l < "$f.pr")"
echo "pagine_fredde $(awk 'BEGIN{P=2097152;n=1;u=0} $1=="O"{if(u+$3>P){n++;u=0};u+=$3} END{print n}' "$f")"
echo "somma_bersagli_distinti_per_pagina $(sort -u -S 2G "$f.pr" | wc -l)"
echo "bersagli_distinti_globali $(cut -d" " -f2 "$f.pr" | sort -u -S 2G | wc -l)"
echo "pagine_heap_con_bersaglio $(cut -d" " -f2 "$f.pr" | sort -u -S 2G | awk '{printf "%d\n", $1/2097152}' | sort -u | wc -l)"
rm -f "$f.pr"
