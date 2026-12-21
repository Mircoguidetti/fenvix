#!/bin/bash
# G0: le prove che DEVONO fallire. Ogni variante rotta (costruita da costruisci.sh) si lancia una volta; la prova è
# superata solo se la corsa fallisce (uscita diversa da 0, oppure UVM_ERROR > 0). Esce con 1 se una variante rotta
# passa come buona. Scrive LAVORO/prove_rotte.txt.
# Uso: bash prove_rotte.sh LAVORO variante...
set -uo pipefail
LAV=$(cd "$1" && pwd); shift
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
OUT=$LAV/prove_rotte.txt
: > "$OUT"
male=0
for v in "$@"; do
  L=$LAV/rotta-$v.log
  "$LAV/obj-$v/Vtb" +FIRMWARE="$LAV/firmware.hex" +FNXM="$LAV/pico.fnxm" > "$L" 2>&1
  rc=$?
  e=$(grep -oE "UVM_ERROR : +[0-9]+" "$L" | grep -oE "[0-9]+$")
  riga=$(grep -E "G0 base: cicli|\[G0\] cicli" "$L" | head -1 | grep -oE "cicli .*")
  perche=$(grep -E "G0 base: ERRORE|UVM_ERROR .*\[G0\]" "$L" | sed -E 's/.*\[G0\] //; s/.*(G0 base: ERRORE[^"]*).*/\1/' | tr '\n' ';')
  # conta come presa solo se la corsa è arrivata al banco e il banco ha detto l'errore (revisioni del giro 2: un
  # binario mancante o un programma del motore mancante non sono un errore preso)
  if ! grep -qE "G0 base: ERRORE|UVM_ERROR .*\[G0\]" "$L"; then esito="NON VALIDA: il banco non ha dato il suo errore"; male=1
  elif [ $rc -ne 0 ] || [ "${e:-0}" -gt 0 ]; then esito="fallisce come deve"; else esito="PASSA: la prova non prende l'errore"; male=1; fi
  echo "$v: $esito (uscita $rc, UVM_ERROR ${e:--}); ${riga:-nessun riassunto}; ${perche}" | tee -a "$OUT"
done
exit $male
