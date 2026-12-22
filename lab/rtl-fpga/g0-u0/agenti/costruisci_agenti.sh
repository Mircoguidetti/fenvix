#!/bin/bash
# Misura con N agenti: costruisce le varianti per un N (Verilator così com'è, strumenti di lab/rtl-fpga/installa.sh).
# Uso: bash costruisci_agenti.sh LAVORO N varianti...   (LAVORO/nN preparato da genera.py e prepara_multi.py)
# Varianti: {rtl,gus,rotto,reg,rip}-{base,uvm17,uvm20}
#   rtl = multi_N.v (N copie di picorv32.v) in Verilator; gus = guscio_N.sv + guscio_multi.cpp + modello C++ del
#   motore; rotto = guscio con le uscite dell'ultima copia in ritardo di un ciclo (deve fallire); reg = guscio che
#   scrive le uscite di ogni ciclo in $FNX_TRACCIA; rip = guscio senza motore che le rilegge da lì (modo 3).
#   base = un banco1.sv per copia, senza UVM; uvm17/uvm20 = N agenti di G0 (multi_pkg.sv) con UVM 2017-1.0 o 2020.3.1,
#   gli stessi file UVM di ../costruisci.sh.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
LAV=$(cd "$1" && pwd); N=$2; shift 2
D=$LAV/n$N
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
S=$FNX_STRUMENTI
PICO=$S/src-picorv32/picorv32.v
UVM17=$S/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
UVM20=${UVM20:-/home/claude/g0u0/est/uvmcore/src}
MOTORE=$QUI/../../fase2/modello/motore.cpp
G0=$QUI/../uvm-pico
J=$(nproc)
# libreria del motore: stesso comando di ../costruisci.sh
if [ ! -f "$LAV/libmotore.so" ]; then
  g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
fi
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J"
GUS_C="$QUI/guscio_multi.cpp -CFLAGS -I$D -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"
for v in "$@"; do
  d=$D/obj-$v
  case $v in
    rtl-*) CHIP="$D/multi_$N.v $PICO"; C="";;
    gus-*) CHIP="$D/guscio_$N.sv"; C="$GUS_C";;
    rotto-*) CHIP="$D/guscio_$N.sv"; C="$GUS_C -CFLAGS -DGUSCIO_ROTTO";;
    reg-*) CHIP="$D/guscio_$N.sv"; C="$GUS_C -CFLAGS -DGUSCIO_REGISTRA";;
    rip-*) CHIP="$D/guscio_$N.sv"; C="$GUS_C -CFLAGS -DGUSCIO_RIPETI";;
    *) echo "variante sconosciuta $v"; exit 2;;
  esac
  case $v in
    *-base) BANCO="$QUI/banco1.sv $D/tb_base_$N.sv"; U="";;
    *-uvm17) BANCO="+define+N_AGENTI=$N $G0/pico_if.sv $G0/pico_pkg.sv $QUI/multi_pkg.sv $D/tb_uvm_$N.sv"; U="$UVM17";;
    *-uvm20) BANCO="+define+N_AGENTI=$N $G0/pico_if.sv $G0/pico_pkg.sv $QUI/multi_pkg.sv $D/tb_uvm_$N.sv"
             U="+incdir+$UVM20 +define+UVM_NO_DPI $UVM20/uvm_pkg.sv";;
    *) echo "variante sconosciuta $v"; exit 2;;
  esac
  t0=$(date +%s)
  $VL --top-module tb -Mdir "$d" $U $BANCO $CHIP $C > "$D/costruisci-$v.log" 2>&1 || { echo "n$N $v: compilazione fallita, $D/costruisci-$v.log"; exit 1; }
  echo "n$N $v: costruito in $(( $(date +%s) - t0 )) s"
done
