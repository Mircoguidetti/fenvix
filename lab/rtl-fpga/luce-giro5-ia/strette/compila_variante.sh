#!/bin/bash
# Parole strette: compila i lotti già generati (CARTELLA con lotti.h e i .cpp) con opzioni diverse da fai.sh, per
# vedere quanto conta AVX-512. Stesse opzioni di fai.sh (-O3 -march=native -std=c++17) più quelle date.
#   generico B=8:     bash compila_variante.sh CARTELLA 8 gen8 -DSTRETTE_GENERICO
#   senza AVX-512 B=4: bash compila_variante.sh CARTELLA 4 avx2 -mno-avx512f
# Esce CARTELLA/lotti_NOME. Uso: bash compila_variante.sh CARTELLA B NOME [OPZIONI...]
set -euo pipefail
C=$1; B=$2; N=$3; shift 3
cd "$C"
mkdir -p "obj_$N"
ls *.cpp | xargs -P"${PROCESSI:-3}" -I{} sh -c "[ -f obj_$N/\$(basename {} .cpp).o ] || g++ -O3 -march=native -std=c++17 -DBL=$B $* -I. -c {} -o obj_$N/\$(basename {} .cpp).o -Wno-psabi"
g++ -o "lotti_$N" obj_"$N"/*.o
size "lotti_$N"
