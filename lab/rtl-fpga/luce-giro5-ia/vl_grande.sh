#!/bin/bash
# Luce giro 5, 16 tile: Verilator per i chip dove le opzioni di prepara_chip.sh non si compilano su questa macchina.
# Verilator (lo strumento) non cambia; cambiano solo opzioni sue e di g++:
#   - --output-split-cfuncs 1000: Verilator spezza le funzioni lunghe (a 16 tile una funzione delle memorie di Gemmini
#     ha 11.000 righe e g++ -O3 o -Os non la finisce in 20 minuti, MISURATO);
#   - il file con le asserzioni (una funzione di circa 49.000 righe che Verilator non spezza) con -O1: con -O3 e
#     con -O2 g++ chiede più di 14 GB su 15 (MISURATO), con -O1 2 GB;
#   - OPT_SLOW -O1: i file "Slow" sono il codice freddo (avvio); le opzioni di serie di Verilator non li ottimizzano.
# Il resto come prepara_chip.sh (-O3 -march=native). Si usa uguale anche sugli 8 tile, per misurare quanto cambia.
# Uso: bash vl_grande.sh CARTELLA_CHIP [PROCESSI]   (CARTELLA con chip.sv; esce CARTELLA/vl3/vl, tempi in tempi.txt)
set -euo pipefail
C=$(realpath -m "$1"); P=${2:-2}
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")" && pwd)
LG=$QUI/../luce-giro4/lotti_grandi
source "$DEST/ambiente.sh"
T="$C/tempi.txt"
passo() { local nome=$1; shift; python3 -I "$QUI/tempo.py" "$T" "$nome" "$@"; }
V=$C/vl3
if [ ! -f "$V/VFnxRocketTop.mk" ]; then
  passo "verilator (vl3, --output-split-cfuncs 1000)" verilator --cc --exe -O3 --x-assign 0 --x-initial 0 --no-timing \
    -Wno-fatal -Wno-lint -Wno-style -DSYNTHESIS --output-split-cfuncs 1000 --top-module FnxRocketTop --Mdir "$V" \
    "$LG/banco_vl_rocket.cpp" "$C/chip.sv" -o vl > "$C/vl3_build.log" 2>&1
fi
cd "$V"
OPZ=(OPT_FAST="-O3 -march=native" OPT_SLOW="-O1 -march=native" OPT_GLOBAL="-O3 -march=native")
F=$(grep -c "Assertion failed" VFnxRocketTop___024root__[0-9]*.cpp | sort -t: -k2 -rn | head -1 | cut -d: -f1)
O=${F%.cpp}.o
echo "file delle asserzioni: $F" | tee -a "$T"
if [ ! -f "$O" ]; then
  CMD=$(make -n -f VFnxRocketTop.mk "${OPZ[@]}" "$O" | grep "^g++ .* $F" | head -1)
  [ -n "$CMD" ] || { echo "comando per $F non trovato"; exit 1; }
  CMD=$(echo "$CMD" | sed "s/-O3 -march=native/-O1 -march=native/; s/-include [A-Za-z0-9_]*__pch.h.fast//")
  passo "g++ -O1 del solo $F" bash -c "$CMD"
fi
passo "g++ verilator vl3 (resto: fast -O3, slow -O1)" make -j "$P" -o "$O" -f VFnxRocketTop.mk "${OPZ[@]}" \
  >> "$C/vl3_build.log" 2>&1
{ echo "# size di vl3"; size vl; } >> "$C/dimensioni.txt"
tail -n 2 "$C/dimensioni.txt"
