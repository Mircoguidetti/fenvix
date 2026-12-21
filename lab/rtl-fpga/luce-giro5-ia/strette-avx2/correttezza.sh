#!/bin/bash
# Correttezza della strada AVX2 su un chip vero (CARTELLA da ../strette/prepara.sh + prepara_avx2.sh):
#   1. impronte di tutte le 16 corsie e dump della corsia 1 dopo CICLI cicli: AVX2 B = 4 e B = 8 contro
#      strette/lotti_b8 (AVX-512, già uguale all'interprete in RISULTATO-parole-strette.md §3)
#   2. se CICLI_INT > 0: interprete della fase 1 (prova_interprete.py del giro 4) sul dump della corsia 1 di AVX2 B = 4
#      e di AVX2 B = 8 dopo CICLI_INT cicli
# Gli eseguibili AVX2 girano con GLIBC_TUNABLES senza AVX-512. Uso: bash correttezza.sh CARTELLA CICLI CICLI_INT USCITA
set -euo pipefail
C=$1; c=$2; ci=$3; out=$4
QUI=$(cd "$(dirname "$0")" && pwd)
LG=$QUI/../../luce-giro4/lotti_grandi
export NOAVX="glibc.cpu.hwcaps=-AVX512F,-AVX512VL,-AVX512BW,-AVX512DQ,-AVX512CD"
D=$(mktemp -d /tmp/corr_avx2.XXXX)
gira() { # eseguibile cicli dump
  local e=$1 n=$2 d=$3 mappa="$C/$(dirname "$1")/modello.mappa"
  if [[ $e == strette/lotti_b8 ]]; then "$C/$e" "$n" 16 "$mappa" 1 "$d"; else GLIBC_TUNABLES=$NOAVX "$C/$e" "$n" 16 "$mappa" 1 "$d"; fi
}
{
echo "# $(basename "$C"): strada AVX2 (AVX-512 spento) contro strette/lotti_b8 (AVX-512) e contro l'interprete, corsia 1. MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC."
gira strette/lotti_b8 "$c" "$D/rif.txt" | grep impronta > "$D/rif.imp"
for e in strette_avx2/lotti_avx2_b4 strette_avx2/lotti_avx2_b8; do [ -x "$C/$e" ] || continue
  gira "$e" "$c" "$D/x.txt" | grep impronta > "$D/x.imp"
  echo "## $e, $c cicli: impronte di 16 corsie $(diff -q "$D/rif.imp" "$D/x.imp" > /dev/null && echo "uguali $(wc -l < "$D/x.imp") su $(wc -l < "$D/rif.imp")" || echo DIVERSE); dump della corsia 1 $(cmp -s "$D/rif.txt" "$D/x.txt" && echo "uguale, $(wc -l < "$D/x.txt") parole" || echo DIVERSO)"
done
if [ "$ci" -gt 0 ]; then
  for e in strette_avx2/lotti_avx2_b4 strette_avx2/lotti_avx2_b8; do [ -x "$C/$e" ] || continue
    gira "$e" "$ci" "$D/int.txt" > /dev/null
    echo "## interprete, $ci cicli, sul dump della corsia 1 di $e"
    python3 -I "$LG/prova_interprete.py" "$C/chip.fnx" "$ci" 1 "$D/int.txt"
  done
fi
} > "$out" 2>&1
rm -rf "$D"
cat "$out"
