#!/bin/bash
# Corse alternate modo 1 (rtl) / modo 3 (rip) con l'ordine bilanciato (giro 4): nelle ripetizioni dispari l'ordine è
# rtl-base rtl-uvm17 rtl-uvm20 rip-base rip-uvm17 rip-uvm20, nelle pari quello inverso. Scrive ALTRA/misure_agenti.csv
# con misura_agenti.sh. ALTRA deve avere in n<N>/ i collegamenti a obj-rtl-*, obj-rip-* e multi.fnxm della cartella
# di rifai_agenti.sh, e firmware.hex; le uscite registrate sono in LAV/n<N>/uscite.bin.
# Uso: bash alterna_agenti.sh LAV ALTRA RIPETIZIONI "N..."    (circa 3,0 min per ripetizione con 8 copie, 0,87 con 1)
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
LAV=$(cd "$1" && pwd); ALTRA=$2; R=$3; NN=$4
DIR="rtl-base rtl-uvm17 rtl-uvm20 rip-base rip-uvm17 rip-uvm20"
INV="rip-uvm20 rip-uvm17 rip-base rtl-uvm20 rtl-uvm17 rtl-base"
for n in $NN; do
  for r in $(seq 1 "$R"); do
    if [ $((r % 2)) -eq 1 ]; then V=$DIR; else V=$INV; fi
    FNX_TRACCIA="$LAV/n$n/uscite.bin" PRIMA=$r bash "$QUI/misura_agenti.sh" "$ALTRA" "$r" "$n" $V
  done
done
