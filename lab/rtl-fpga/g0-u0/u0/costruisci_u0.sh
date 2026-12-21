#!/bin/bash
# U0: esempio UVM di Antmicro (preso così com'è, commit e2c9b49) con Verilator 5.054.
# Uso: bash costruisci_u0.sh LAVORO ESEMPIO_ANTMICRO variante...   (LAVORO preparato da prepara_reg.py e con
#      libmotore.so, come per G0)
# Varianti: orig-17 orig-20 (esempio originale, senza chip), rtl-17 rtl-20 (reg_dut.v in Verilator),
#           gus-17 gus-20 (reg_dut dietro il guscio, modello C++ del motore), rotto-17 (guscio con l'uscita a 0).
# 17 = UVM 2017-1.0 (copia nel sorgente di Verilator 5.054, test_regress/t/uvm, senza DPI); 20 = UVM 2020.3.1 di
# Accellera con UVM_NO_DPI (comando del README di Antmicro).
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
LAV=$(cd "$1" && pwd); EX=$(cd "$2" && pwd); shift 2
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
S=$FNX_STRUMENTI
UVM17=$S/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
UVM20=${UVM20:-/home/claude/g0u0/est/uvmcore/src}
J=$(nproc)
VL="verilator -Wno-fatal --binary -j $J --top-module tbench_top +incdir+$EX"
GUS_C="$QUI/guscio_reg.cpp -CFLAGS -I$LAV -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"
for v in "$@"; do
  case $v in
    *-17) U="$UVM17";;
    *-20) U="+incdir+$UVM20 +define+UVM_NO_DPI $UVM20/uvm_pkg.sv";;
    *) echo "variante sconosciuta $v"; exit 2;;
  esac
  case $v in
    orig-*) F="$EX/sig_pkg.sv $EX/tb.sv";;
    rtl-*) F="$EX/sig_pkg.sv $QUI/tb_reg.sv $QUI/reg_dut.v";;
    gus-*) F="$EX/sig_pkg.sv $QUI/tb_reg.sv $QUI/guscio_reg.sv $GUS_C";;
    rotto-*) F="$EX/sig_pkg.sv $QUI/tb_reg.sv $QUI/guscio_reg.sv $GUS_C -CFLAGS -DGUSCIO_ROTTO";;
    *) echo "variante sconosciuta $v"; exit 2;;
  esac
  $VL -Mdir "$LAV/u0-$v" $U $F > "$LAV/costruisci-u0-$v.log" 2>&1 || { echo "$v: compilazione fallita, $LAV/costruisci-u0-$v.log"; exit 1; }
  echo "$v: costruito"
done
