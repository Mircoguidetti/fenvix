#!/bin/bash
# G0: costruisce le varianti del banco di PicoRV32 (Verilator così com'è, strumenti di lab/rtl-fpga/installa.sh).
# Uso: bash costruisci.sh LAVORO [varianti...]   (LAVORO già preparato da guscio/prepara_pico.py)
# Varianti: {rtl,gus,rotto,sottile}-{base,uvm17,uvm20} e {rtl,gus,sottile,istr}-traccia (banco di traccia.sh)
#   rtl = picorv32.v in Verilator; gus = guscio a mano + modello C++ del motore; rotto = guscio con le uscite in
#   ritardo di un ciclo; sottile = guscio con mem_valid sbagliato nei cicli in cui il banco risponde (il firmware
#   finisce uguale, cambia solo l'impronta); istr = guscio con mem_instr sbagliato nei cicli senza richiesta (lo vede
#   solo traccia.sh). rotto e sottile devono fallire (prove_rotte.sh). base = banco senza UVM; uvm17 = UVM 2017-1.0 (copia nel sorgente di
#   Verilator 5.054, test_regress/t/uvm, senza DPI); uvm20 = UVM 2020.3.1 di Accellera (UVM_NO_DPI, come Antmicro).
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
LAV=$(cd "$1" && pwd); shift
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
S=$FNX_STRUMENTI
PICO=$S/src-picorv32/picorv32.v
UVM17=$S/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
UVM20=${UVM20:-/home/claude/g0u0/est/uvmcore/src}
MOTORE=$QUI/../fase2/modello/motore.cpp
J=$(nproc)
# libreria del motore: stesso comando di fase2/modello/veloce.py (costruisci), -O2
if [ ! -f "$LAV/libmotore.so" ]; then
  g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
fi
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J"
GUS_C="$QUI/guscio/guscio_pico.cpp -CFLAGS -I$LAV -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"
for v in "$@"; do
  d=$LAV/obj-$v
  case $v in
    rtl-*|gus-*|rotto-*|sottile-*|istr-*) ;;
    *) echo "variante sconosciuta $v"; exit 2;;
  esac
  case $v in
    rtl-*) CHIP="$PICO"; C="";;
    gus-*) CHIP="$QUI/guscio/guscio_pico.sv"; C="$GUS_C";;
    rotto-*) CHIP="$QUI/guscio/guscio_pico.sv"; C="$GUS_C -CFLAGS -DGUSCIO_ROTTO";;
    sottile-*) CHIP="$QUI/guscio/guscio_pico.sv"; C="$GUS_C -CFLAGS -DGUSCIO_SOTTILE";;
    istr-*) CHIP="$QUI/guscio/guscio_pico.sv"; C="$GUS_C -CFLAGS -DGUSCIO_ISTR";;
  esac
  case $v in
    *-base) BANCO="$QUI/uvm-pico/tb_base.sv"; U="";;
    *-traccia) BANCO="$QUI/uvm-pico/tb_traccia.sv"; U="";;
    *-uvm17) BANCO="$QUI/uvm-pico/pico_if.sv $QUI/uvm-pico/pico_pkg.sv $QUI/uvm-pico/tb.sv"; U="$UVM17";;
    *-uvm20) BANCO="$QUI/uvm-pico/pico_if.sv $QUI/uvm-pico/pico_pkg.sv $QUI/uvm-pico/tb.sv"
             U="+incdir+$UVM20 +define+UVM_NO_DPI $UVM20/uvm_pkg.sv";;
  esac
  t0=$(date +%s)
  $VL --top-module tb -Mdir "$d" $U $BANCO $CHIP $C > "$LAV/costruisci-$v.log" 2>&1 || { echo "$v: compilazione fallita, $LAV/costruisci-$v.log"; exit 1; }
  echo "$v: costruito in $(( $(date +%s) - t0 )) s"
done
