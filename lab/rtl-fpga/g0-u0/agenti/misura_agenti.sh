#!/bin/bash
# Misura con N agenti: tempo per ciclo di ogni variante (costruite da costruisci_agenti.sh), come ../misura.sh.
# Ogni corsa una dopo l'altra, niente altro in esecuzione (lo controlla chi lancia). Scrive LAVORO/misure_agenti.csv:
# agenti,variante,ripetizione,secondi,cicli,esito,impronta  (secondi = tempo di orologio di tutto il programma, avvio
# compreso; esito OK solo con uscita 0 e il messaggio di riuscita del banco: il banco base esce con 1 se una copia
# sbaglia testo, fine, cicli o impronta; quello UVM dà UVM_ERROR per ogni agente che sbaglia)
# Uso: [PRIMA=K] bash misura_agenti.sh LAVORO RIPETIZIONI "N..." variante...   (ripetizioni da K, di solito 1, a RIPETIZIONI)
set -uo pipefail
LAV=$(cd "$1" && pwd); R=$2; NN=$3; shift 3
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
OUT=$LAV/misure_agenti.csv
[ -f "$OUT" ] || echo "agenti,variante,ripetizione,secondi,cicli,esito,impronta" > "$OUT"
for r in $(seq "${PRIMA:-1}" "$R"); do
  for n in $NN; do
    D=$LAV/n$n
    for v in "$@"; do
      L=$D/corsa-$v-$r.log
      t0=$(date +%s.%N)
      "$D/obj-$v/Vtb" "+FIRMWARE=$LAV/firmware.hex" "+FNXM=$D/multi.fnxm" > "$L" 2>&1
      rc=$?
      t1=$(date +%s.%N)
      riga=$(grep -oE "agenti $n, cicli [0-9]+, impronta [0-9a-f]{16}" "$L" | head -1)
      cicli=$(echo "$riga" | grep -oE "cicli [0-9]+" | cut -d' ' -f2)
      imp=$(echo "$riga" | grep -oE "impronta [0-9a-f]{16}" | cut -d' ' -f2)
      esito=ERRORE
      if [ $rc -ne 0 ]; then esito="ERRORE(uscita $rc)"
      elif [ -z "$riga" ]; then esito=ERRORE
      elif grep -q "G0 base: OK" "$L"; then esito=OK
      elif grep -qE "UVM_ERROR : +0$" "$L" && grep -qE "UVM_FATAL : +0$" "$L"; then esito=OK
      fi
      printf '%s,%s,%s,%.3f,%s,%s,%s\n' "$n" "$v" "$r" "$(echo "$t1 - $t0" | bc)" "${cicli:-0}" "$esito" "${imp:-nessuna}" | tee -a "$OUT"
    done
  done
done
