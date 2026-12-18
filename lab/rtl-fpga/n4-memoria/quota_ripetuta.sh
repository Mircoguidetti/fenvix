#!/bin/bash
# O5, secondo modo indipendente da quota_ripetuta.py (solo per le operazioni FNX-IR): jq sulla mappa delle istanze.
# Uso: bash quota_ripetuta.sh X.ist.json ESPRESSIONE_JQ    (es. '^ldut/tile_prci_domain(_[0-9]+)?/')
set -euo pipefail
echo "# $1, blocco $2"
echo "operazioni: $(jq '.nodi | length' "$1"), nelle copie: $(jq --arg r "$2" '[.nodi[] | select(test($r))] | length' "$1")"
echo "operazioni per copia (valori diversi): $(jq -c --arg r "$2" '[.nodi[] | capture("(?<c>" + $r + ")") | .c] | group_by(.) | map(length) | unique' "$1"), copie: $(jq --arg r "$2" '[.nodi[] | capture("(?<c>" + $r + ")") | .c] | unique | length' "$1")"
