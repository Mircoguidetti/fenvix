#!/bin/bash
# Verilator con AVX-512 spento: stessi passi e stesse opzioni di ../vl_grande.sh (che non si cambia), con
# "-march=native -mno-avx512f" al posto di "-march=native", in una cartella sua (CARTELLA/vl3_noavx512).
# Il C++ di Verilator è quello già fatto da vl_grande.sh in CARTELLA/vl3 (copiato senza oggetti, eseguibile e
# intestazioni precompilate), così i due Verilator differiscono solo per le opzioni di g++.
# Uso: bash vl_noavx512.sh CARTELLA_CHIP [PROCESSI]      Esce CARTELLA/vl3_noavx512/vl.
set -euo pipefail
C=$(realpath -m "$1"); P=${2:-2}
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")" && pwd)
G5=$QUI/..
source "$DEST/ambiente.sh"
T="$C/tempi.txt"
passo() { local nome=$1; shift; python3 -I "$G5/tempo.py" "$T" "$nome" "$@"; }
V=$C/vl3_noavx512
[ -f "$C/vl3/VFnxRocketTop.mk" ] || { echo "manca $C/vl3 (vl_grande.sh)"; exit 1; }
if [ ! -f "$V/VFnxRocketTop.mk" ]; then
  mkdir -p "$V"
  (cd "$C/vl3" && find . -maxdepth 1 -type f ! -name '*.o' ! -name '*.d' ! -name '*.gch' ! -name '*.a' ! -name vl \
     -exec cp -p {} "$V/" \;)
fi
cd "$V"
M="-march=native -mno-avx512f"
OPZ=(OPT_FAST="-O3 $M" OPT_SLOW="-O1 $M" OPT_GLOBAL="-O3 $M")
F=$(grep -c "Assertion failed" VFnxRocketTop___024root__[0-9]*.cpp | sort -t: -k2 -rn | head -1 | cut -d: -f1)
O=${F%.cpp}.o
echo "vl3_noavx512, file delle asserzioni: $F" | tee -a "$T"
if [ ! -f "$O" ]; then
  CMD=$(make -n -f VFnxRocketTop.mk "${OPZ[@]}" "$O" | grep "^g++ .* $F" | head -1)
  [ -n "$CMD" ] || { echo "comando per $F non trovato"; exit 1; }
  CMD=$(echo "$CMD" | sed "s/-O3 $M/-O1 $M/; s/-include [A-Za-z0-9_]*__pch.h.fast//")
  echo "$CMD" | grep -q -- "-O1 $M" || { echo "opzioni del file delle asserzioni non trovate"; exit 1; }
  passo "g++ -O1 -mno-avx512f del solo $F" bash -c "$CMD"
fi
passo "g++ verilator vl3_noavx512 (resto: fast -O3, slow -O1, -mno-avx512f)" make -j "$P" -o "$O" -f VFnxRocketTop.mk \
  "${OPZ[@]}" >> "$C/vl3_noavx512_build.log" 2>&1
grep -c -- "-mno-avx512f" "$C/vl3_noavx512_build.log" | sed 's/^/righe di compilazione con -mno-avx512f: /' | tee -a "$T"
{ echo "# size di vl3_noavx512"; size vl; } >> "$C/dimensioni.txt"
