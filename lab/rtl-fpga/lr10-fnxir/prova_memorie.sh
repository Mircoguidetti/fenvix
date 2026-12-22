#!/bin/bash
# lr10-fnxir: cosa fa il passo --hw-aggregate-to-comb a una memoria con 2 letture. Tre strade sullo stesso file.
# Uso: bash prova_memorie.sh   (servono strumenti/ e $FERMO, li prepara converti.sh)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); export FERMO=${FERMO:-/tmp/fermo}; T=$(mktemp -d)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
L=$FERMO/lab/rtl-fpga; F=$QUI/prove/due_letture.sv
una() { echo "== $1"; shift; "$@" verilog --top due_letture "$F" -o "$T/x.fnx" | head -1; grep -E "^(reg|mem) " "$T/x.fnx"; }
una "convertitore della fase 1 (fase1/fnxir/converti.py)" python3 -I "$L/fase1/fnxir/converti.py"
una "strada di luce-giro4 (converti_leggero.py)" python3 -I "$L/luce-giro4/rocket/converti_leggero.py"
una "converti_lr10.py" /usr/bin/python3.11 -I "$QUI/converti_lr10.py"
