#!/bin/bash
# Prova UVM: compila un banco con Verilator (5.054 di installa.sh, o quello nella cartella FNX_VERILATOR_DIR se data) e una
# libreria UVM data (primo argomento), senza modificare né Verilator né UVM.
set -u; T0=$(date +%s)
UVM=$1; OUT=$2; shift 2; DIAG=${DIAG:-}
source /home/claude/strumenti/ambiente.sh
if [ -n "${FNX_VERILATOR_DIR:-}" ]; then PATH=$FNX_VERILATOR_DIR:$PATH; fi   # Verilator compilato a parte (PIANO-v4, U5c parte 1)
verilator --binary --timing -j 4 --top-module tb \
  -Wno-fatal -Wno-lint -Wno-style --error-limit 200 \
  +define+UVM_NO_DPI +define+UVM_REPORT_DISABLE_FILE_LINE "$@" \
  +incdir+$UVM/src $DIAG $UVM/src/uvm_pkg.sv \
  -f uart_abs.f --Mdir $OUT -o Vtb > $OUT.log 2>&1
echo "uscita $? secondi $(( $(date +%s) - T0 ))" >> $OUT.log
