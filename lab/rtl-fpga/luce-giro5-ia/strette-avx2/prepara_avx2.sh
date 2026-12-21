#!/bin/bash
# Strada AVX2 su un chip vero già preparato da ../strette/prepara.sh (CARTELLA con chip.fnx, tile/, strette/, vl3/).
#   1. lotti AVX2: genera_avx2.py -> CARTELLA/strette_avx2, compilati B = 4 e B = 8 con -mno-avx512f
#      -DSTRETTE_RICHIEDI_AVX2 (lotti_avx2_b4, lotti_avx2_b8; nomi nuovi = oggetti nuovi)
#   2. base generica senza AVX-512: CARTELLA/strette (lotti.h di genera_strette.py, non toccato) B = 4 -mno-avx512f
#      (lotti_noavx_gen4), come ieri
#   3. Verilator con AVX-512 spento (vl_noavx512.sh)
#   4. controllo: nessuna istruzione AVX-512 (registri zmm, k, xmm/ymm16-31) negli eseguibili senza AVX-512
# Uso: [BS="4 8"] bash prepara_avx2.sh CARTELLA [PROCESSI]   (BS: quali B compilare; B = 8 senza AVX-512 compila
# lento: un file fino a 30 min di g++ -O3, MISURATO a 4 tile)
set -euo pipefail
C=$(realpath -m "$1"); P=${2:-2}
QUI=$(cd "$(dirname "$0")" && pwd)
CV=$QUI/../strette/compila_variante.sh
T="$C/tempi.txt"
passo() { local nome=$1; shift; python3 -I "$QUI/../tempo.py" "$T" "$nome" "$@"; }
[ -f "$C/strette_avx2/lotti.h" ] || passo "genera strette_avx2" python3 -I "$QUI/genera_avx2.py" "$C/chip.fnx" "$C/chip.ist.json" "$C/strette_avx2"
for b in ${BS:-4 8}; do
  [ -x "$C/strette_avx2/lotti_avx2_b$b" ] || PROCESSI=$P passo "g++ strette_avx2 B=$b" bash "$CV" "$C/strette_avx2" $b avx2_b$b -mno-avx512f -DSTRETTE_RICHIEDI_AVX2
done
[ -x "$C/strette/lotti_noavx_gen4" ] || PROCESSI=$P passo "g++ strette generico B=4 senza AVX-512" bash "$CV" "$C/strette" 4 noavx_gen4 -mno-avx512f
[ -x "$C/vl3_noavx512/vl" ] || bash "$QUI/vl_noavx512.sh" "$C" "$P"
{
  echo "# righe con registri AVX-512 (zmm, k0-7, xmm/ymm16-31) in objdump; MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC"
  for e in $(for b in ${BS:-4 8}; do echo strette_avx2/lotti_avx2_b$b; done) strette/lotti_noavx_gen4 vl3_noavx512/vl strette/lotti_b8 tile/lotti_b8 vl3/vl; do
    echo "$e: $(objdump -d --no-show-raw-insn "$C/$e" | grep -cE '%zmm|%k[0-7]|%[xy]mm(1[6-9]|2[0-9]|3[01])' || true)"
  done
  echo "# size"; size $(for b in ${BS:-4 8}; do echo "$C/strette_avx2/lotti_avx2_b$b"; done) "$C/strette/lotti_noavx_gen4" "$C/vl3_noavx512/vl"
} > "$C/avx2-controllo.txt"
cat "$C/avx2-controllo.txt"
