#!/bin/bash
# Quale memcpy/memmove/memset sceglie glibc a runtime (gdb: prima funzione di glibc fermata dopo main), per ogni
# eseguibile senza AVX-512, con e senza GLIBC_TUNABLES. Uso: bash glibc_controllo.sh CARTELLA_CHIP >> USCITA
C=$1
printf 'set pagination off\nbreak main\nrun\nrbreak ^__memmove_\nrbreak ^__memcpy_\nrbreak ^__memset_\ncontinue\nquit\n' > /tmp/glibc_controllo.gdb
NOAVX="glibc.cpu.hwcaps=-AVX512F,-AVX512VL,-AVX512BW,-AVX512DQ,-AVX512CD"
echo "# $(basename "$C"): funzione di glibc chiamata per prima dopo main (gdb), MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC"
for e in strette_avx2/lotti_avx2_b4 strette/lotti_noavx_gen4 vl3_noavx512/vl; do
  if [[ $e == vl3* ]]; then a=(5); else a=(5 16 "$C/$(dirname $e)/modello.mappa"); fi
  for g in con senza; do
    if [ $g = con ]; then x=$(GLIBC_TUNABLES=$NOAVX timeout 300 gdb -q -batch -x /tmp/glibc_controllo.gdb --args "$C/$e" "${a[@]}" 2>&1)
    else x=$(env -u GLIBC_TUNABLES timeout 300 gdb -q -batch -x /tmp/glibc_controllo.gdb --args "$C/$e" "${a[@]}" 2>&1); fi
    echo "$e, $g GLIBC_TUNABLES: $(echo "$x" | grep -E '^Breakpoint [0-9]+, ' | grep -v ' main ' | head -1 | sed 's/^Breakpoint [0-9]*, //')"
  done
done
