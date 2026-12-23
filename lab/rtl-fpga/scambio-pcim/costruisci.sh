#!/bin/bash
# Costruisce il banco in Verilator. Uso: costruisci.sh <cartella di uscita> [cartella rtl] [POS0 esadecimale]
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); D=$1; R=${2:-$QUI/rtl}; P=${3:-000000}
mkdir -p "$D"
verilator --cc --exe --build -j "${J:-2}" --x-assign unique --x-initial unique -Wno-fatal -O3 "-GPOS0=24'h$P" \
  -CFLAGS "-O2 -std=c++17 -msse4.2 -DPOS0=0x$P" "-I$R" --top-module fnxs_scambio --Mdir "$D" \
  "$R/fnxs_scambio.sv" "$R/fnxs_manda.sv" "$R/fnxs_ricevi.sv" "$QUI/banco/banco.cpp" -o banco > "$D/costruisci.log" 2>&1 \
  || { grep -E "rror" "$D/costruisci.log" | head -20; exit 1; }
