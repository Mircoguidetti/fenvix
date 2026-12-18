#!/bin/bash
# O5, secondo modo per la quota in istruzioni FNX-W: legge l'elenco "da dove nasce ogni istruzione" scritto da
# quota_ripetuta.py --scrivi-w (è il registro del compilatore, W.da_dove) e fa da solo, con jq e awk, il collegamento
# istruzione -> istanza (nodi, registri, memorie della mappa delle istanze) e il conteggio per copia.
# Uso: bash quota_w.sh ELENCO_W X.ist.json ESPRESSIONE_AWK [DA_TOGLIERE]   (espressione dinamica di awk, senza barre intorno; es. '/ldut/tile_prci_domain(_[0-9]+)?/')
# DA_TOGLIERE: espressione tolta dal pezzo trovato per avere il numero della copia (pezzi con nomi diversi della stessa copia)
set -euo pipefail
T=$(mktemp -d)
jq -r '.nodi | to_entries[] | "op\t\(.key)\t\(.value)"' "$2" > $T/m
jq -r '.registri | to_entries[] | "next\t\(.key)\t\(.value)"' "$2" >> $T/m
jq -r '.memorie | to_entries[] | "memw\t\(.key)\t\(.value)"' "$2" >> $T/m
awk -F'\t' -v RX="$3" -v NORM="${4:-}" '
  FNR == NR { ist[$1 SUBSEP $2] = "/" $3 "/"; next }
  { n++; p = ist[$1 SUBSEP $2]; if (p != "" && match(p, RX)) { c = substr(p, RSTART, RLENGTH); if (NORM != "") gsub(NORM, "", c); k[c]++; dentro++ } }
  END { for (c in k) { nc++; v[k[c]]++ }
        printf "istruzioni FNX-W %d; copie %d; nelle copie %d (%.2f%%); istruzioni per copia:", n, nc, dentro, 100 * dentro / n
        for (x in v) printf " %d x %d", v[x], x; print "" }' $T/m "$1"
rm -rf $T
