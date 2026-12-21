#!/bin/bash
# U0: lancia le varianti costruite da costruisci_u0.sh, con z3 nel PATH (randomize() dell'esempio lo chiede: vedi
# ../../mercato/uvm/esegui.sh), e riassume: errori UVM, confronti dello scoreboard uguali e diversi.
# Uso: bash esegui_u0.sh LAVORO variante...
set -uo pipefail
LAV=$(cd "$1" && pwd); shift
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
[ -x "$FNX_STRUMENTI/venv/bin/z3" ] || { echo "manca z3 in $FNX_STRUMENTI/venv/bin (installa.sh)"; exit 2; }
export PATH="$PATH:$FNX_STRUMENTI/venv/bin"
for v in "$@"; do
  "$LAV/u0-$v/Vtbench_top" +UVM_TESTNAME=sig_model_test +FNXM="$LAV/reg.fnxm" > "$LAV/corsa-u0-$v.log" 2>&1
  rc=$?
  e=$(grep -oE "UVM_ERROR : +[0-9]+" "$LAV/corsa-u0-$v.log" | grep -oE "[0-9]+$")
  f=$(grep -oE "UVM_FATAL : +[0-9]+" "$LAV/corsa-u0-$v.log" | grep -oE "[0-9]+$")
  ug=$(grep -c "are the same" "$LAV/corsa-u0-$v.log")
  di=$(grep -c "are different\|Received is not equal sent" "$LAV/corsa-u0-$v.log")
  echo "$v: uscita $rc, UVM_ERROR ${e:-?}, UVM_FATAL ${f:-?}, confronti uguali $ug, diversi $di"
done
