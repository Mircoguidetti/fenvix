#!/bin/bash
# Misura con N agenti: il guscio rotto (uscite dell'ultima copia in ritardo di un ciclo) deve essere preso, e solo
# sull'ultima copia. Valida solo se il banco dà il suo errore:
#   rotto-base:  uscita diversa da 0 e "G0 base: ERRORE" (il banco1 di quella copia non vede il trap);
#   rotto-uvm17: "UVM_ERROR : k" con k > 0, errori solo dell'agente N-1 (agt<N-1>, "agente N-1") e nessuno degli altri.
# Esce con 1 se una prova rotta passa o fallisce per un altro motivo.
# Uso: bash prove_rotte_agenti.sh LAVORO "N..."
set -uo pipefail
LAV=$(cd "$1" && pwd); NN=$2
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
male=0
for n in $NN; do
  D=$LAV/n$n; u=$((n - 1))
  L=$D/rotta-base.log
  "$D/obj-rotto-base/Vtb" "+FIRMWARE=$LAV/firmware.hex" "+FNXM=$D/multi.fnxm" > "$L" 2>&1; rc=$?
  if [ $rc -ne 0 ] && grep -q "G0 base: ERRORE" "$L" && grep -q "tb.b$u.banco" "$L"; then
    echo "N=$n rotto-base: preso (uscita $rc, $(grep -oE 'Assertion failed in tb.b[0-9]+.banco' "$L" | head -1))"
  else echo "N=$n rotto-base: NON preso come atteso (uscita $rc)"; male=1; fi
  L=$D/rotta-uvm17.log
  "$D/obj-rotto-uvm17/Vtb" "+FIRMWARE=$LAV/firmware.hex" "+FNXM=$D/multi.fnxm" > "$L" 2>&1; rc=$?
  k=$(grep -oE "UVM_ERROR : +[0-9]+" "$L" | grep -oE "[0-9]+$")
  altri=$(grep -E "^UVM_ERROR [^:]" "$L" | grep -vE "agt$u\.mon|agente $u:" | wc -l)
  suoi=$(grep -E "^UVM_ERROR [^:]" "$L" | grep -cE "agt$u\.mon|agente $u:")
  if [ "${k:-0}" -gt 0 ] && [ "$altri" -eq 0 ] && [ "$suoi" -eq "$k" ]; then
    echo "N=$n rotto-uvm17: preso ($k UVM_ERROR, tutti dell'agente $u)"
  else echo "N=$n rotto-uvm17: NON preso come atteso (UVM_ERROR ${k:-?}, dell'agente $u $suoi, di altri $altri)"; male=1; fi
done
exit $male
