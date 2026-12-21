#!/bin/bash
# G0: misura del tempo per ciclo di ogni variante (costruite da costruisci.sh) e del motore da solo.
# Ogni corsa una dopo l'altra, niente altro in esecuzione (lo controlla chi lancia). Scrive LAVORO/misure.csv:
# variante,ripetizione,secondi,cicli,esito,impronta  (secondi = tempo di orologio di tutto il programma, avvio
# compreso; esito OK solo con uscita 0 e il messaggio di riuscita del banco, che controlla testo, fine, cicli e impronta)
# Uso: bash misura.sh LAVORO RIPETIZIONI variante...   (variante "solo" = guscio/solo_motore)
set -uo pipefail
LAV=$(cd "$1" && pwd); R=$2; shift 2
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
OUT=$LAV/misure.csv
[ -f "$OUT" ] || echo "variante,ripetizione,secondi,cicli,esito,impronta" > "$OUT"
for r in $(seq 1 "$R"); do
  for v in "$@"; do
    if [ "$v" = solo ]; then cmd=("$LAV/solo_motore" "$LAV/pico.fnxm" "$LAV/firmware.hex")
    else cmd=("$LAV/obj-$v/Vtb" "+FIRMWARE=$LAV/firmware.hex" "+FNXM=$LAV/pico.fnxm"); fi
    t0=$(date +%s.%N)
    "${cmd[@]}" > "$LAV/corsa-$v-$r.log" 2>&1
    rc=$?
    t1=$(date +%s.%N)
    L=$LAV/corsa-$v-$r.log
    cicli=$(grep -oE "cicli [0-9]+" "$L" | head -1 | cut -d' ' -f2)
    imp=$(grep -oE "impronta [0-9a-f]{16}" "$L" | head -1 | cut -d' ' -f2)
    esito=ERRORE
    if [ $rc -ne 0 ]; then esito="ERRORE(uscita $rc)"
    elif grep -qE "G0 base: OK|G0 solo motore:.*: OK" "$L"; then esito=OK
    elif grep -q "\[G0\] cicli" "$L" && grep -qE "UVM_ERROR : +0$" "$L" && grep -qE "UVM_FATAL : +0$" "$L"; then esito=OK
    fi
    printf '%s,%s,%.3f,%s,%s,%s\n' "$v" "$r" "$(echo "$t1 - $t0" | bc)" "${cicli:-0}" "$esito" "${imp:-nessuna}" | tee -a "$OUT"
  done
done
