#!/bin/bash
# G0: misura del tempo per ciclo di ogni variante (costruite da costruisci.sh) e del motore da solo.
# Ogni corsa una dopo l'altra, niente altro in esecuzione (lo controlla chi lancia). Scrive LAVORO/misure.csv:
# variante,ripetizione,secondi,cicli,esito   (secondi = tempo di orologio di tutto il programma, avvio compreso)
# Uso: bash misura.sh LAVORO RIPETIZIONI variante...   (variante "solo" = guscio/solo_motore)
set -uo pipefail
LAV=$(cd "$1" && pwd); R=$2; shift 2
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
OUT=$LAV/misure.csv
[ -f "$OUT" ] || echo "variante,ripetizione,secondi,cicli,esito" > "$OUT"
for r in $(seq 1 "$R"); do
  for v in "$@"; do
    if [ "$v" = solo ]; then cmd=("$LAV/solo_motore" "$LAV/pico.fnxm" "$LAV/firmware.hex")
    else cmd=("$LAV/obj-$v/Vtb" "+FIRMWARE=$LAV/firmware.hex" "+FNXM=$LAV/pico.fnxm"); fi
    t0=$(date +%s.%N)
    "${cmd[@]}" > "$LAV/corsa-$v-$r.log" 2>&1
    rc=$?
    t1=$(date +%s.%N)
    cicli=$(grep -oE "cicli [0-9]+" "$LAV/corsa-$v-$r.log" | head -1 | cut -d' ' -f2)
    if grep -qE "G0 base: OK|G0 solo motore:.*OK" "$LAV/corsa-$v-$r.log"; then esito=OK
    elif grep -q "UVM_ERROR :    0" "$LAV/corsa-$v-$r.log" && grep -q "UVM_FATAL :    0" "$LAV/corsa-$v-$r.log"; then esito=OK
    else esito=ERRORE; fi
    [ $rc -ne 0 ] && esito="ERRORE(uscita $rc)"
    printf '%s,%s,%.3f,%s,%s\n' "$v" "$r" "$(echo "$t1 - $t0" | bc)" "${cicli:-0}" "$esito" | tee -a "$OUT"
  done
done
