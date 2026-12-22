#!/bin/bash
# lr10-fnxir: converte un Rocket pubblicato da Parendi in FNX-IR con prepara.sh (la strada di luce-giro4, passi di circt-opt corretti), e misura
# tempo e picco di memoria di tutto l'albero dei processi con il tetto della fase 1 (10,7 GB, memoria di tutta la macchina).
# Codice fisso: fase1, luce-giro4 e fase2 dal commit 8581e1fc (18/12, quello con cui luce-giro4 ha convertito il 3x3),
# estratti in $FERMO. Il convertitore di oggi (5b6af70b) rifiuta questi Verilog: le memorie piccole `*_combMem` non hanno
# valore iniziale e il controllo Q5 aggiunto da N5 il 20/12 (`memorie_tolte`) si ferma (corsa del 22/12, RISULTATI).
# Uso: bash converti.sh CONFIG CARTELLA     (es. BigRocket3x3CoreMeshConfig /tmp/lr/3x3)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); R=$(git -C "$QUI" rev-parse --show-toplevel)
FERMO=${FERMO:-/tmp/fermo}; L=$FERMO/lab/rtl-fpga
[ -d "$L" ] || { mkdir -p "$FERMO"; git -C "$R" archive 8581e1fc lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$FERMO"; }
mkdir -p "$2"; export FERMO DEMO=${DEMO:-/tmp/ext/demo}
python3 "$L/fase1/rocket/misura_albero.py" --tetto 10.7 bash "$QUI/prepara.sh" "$1" "$2" \
  > "$2/corsa.log" 2>&1 && u=0 || u=$?
grep -v "  AVVISO:" "$2/corsa.log" | cut -c1-600; echo "avvisi: $(grep -c "  AVVISO:" "$2/corsa.log" || true)"; cat "$2/prepara.txt"; exit $u
