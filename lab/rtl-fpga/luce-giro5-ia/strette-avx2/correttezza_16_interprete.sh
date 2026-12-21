#!/bin/bash
# 16 tile contro l'interprete (11,2 GB, circa 4.600 s: da solo sulla macchina): dump della corsia 1 di AVX2 B = 4 dopo
# 40.000 cicli. Uso: bash correttezza_16_interprete.sh CARTELLA USCITA
set -euo pipefail
C=$1; out=$2
QUI=$(cd "$(dirname "$0")" && pwd)
D=$(mktemp -d /tmp/int16.XXXX)
GLIBC_TUNABLES=glibc.cpu.hwcaps=-AVX512F,-AVX512VL,-AVX512BW,-AVX512DQ,-AVX512CD "$C/strette_avx2/lotti_avx2_b4" 40000 16 "$C/strette_avx2/modello.mappa" 1 "$D/d.txt" > /dev/null
{ echo "# $(basename "$C"): interprete della fase 1, 40.000 cicli, sul dump della corsia 1 di strette_avx2/lotti_avx2_b4 (AVX-512 spento). MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC."
  python3 -I "$QUI/../../luce-giro4/lotti_grandi/prova_interprete.py" "$C/chip.fnx" 40000 1 "$D/d.txt"; } > "$out" 2>&1
rm -rf "$D"
