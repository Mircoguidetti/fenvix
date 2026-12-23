#!/bin/bash
# Dove il piano B 2 pubblicato non migliora il B 1, `affina` rende il calendario del B 1: stessa divisione fra i core del primo calendario, quindi lo
# stesso conto di `risultati/primo.txt`. Una riga per colonna pubblicata dei chip contati solo sul primo calendario. Uso: bash b2.sh > risultati/b2.txt
set -euo pipefail
cd "$(dirname "$0")/../corsia-calendario"
for f in risultati/{m16,br1,br6}_*.json; do
  jq -r --arg n "$(basename "$f" .json)" '.fpga[0].varianti | to_entries[] | select(.value.affinato) | [$n, .key, .value.migliorato.vcpl, .value.affinato.vcpl,
    .value.istruzioni_corsia, .value.affinato.istruzioni_corsia] | @tsv' "$f"
done | awk -F'\t' -v OFS='\t' '{u = $3 == $4 && $5 == $6; print $1, $2, "B1 " $3, "B2 " $4, u ? "stesso calendario" : "calendario nuovo: non contato"}'
for f in registri/risultati/vincolo-{br1,br6}_*.json; do
  jq -r --arg n "$(basename "$f" .json)" '.fpga[0] | [$n, "banchi", "B1 \(.vcpl_b1)", "B2 \(.vcpl_b2)",
    (if .vcpl_b1 == .vcpl_b2 then "stesso calendario" else "calendario nuovo: non contato" end)] | @tsv' "$f"
done
