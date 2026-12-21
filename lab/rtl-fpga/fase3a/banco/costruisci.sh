#!/bin/bash
# Costruisce misura_finta: misura.c sopra la piattaforma finta (cl_tst.sv di AWS in Verilator, non modificato).
# Uso: bash banco/costruisci.sh [cartella di uscita]   (predefinita: /tmp/fnx-3a). Stampa il percorso del programma.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
OUT=${1:-/tmp/fnx-3a}
AWS=$(bash "$QUI/prendi_aws.sh")
source /home/claude/strumenti/ambiente.sh          # Verilator v5.054 di lab/rtl-fpga/installa.sh
case "$(verilator --version)" in "Verilator 5.054"*) ;; *) echo "ERRORE: serve Verilator 5.054" >&2; exit 1;; esac
mkdir -p "$OUT"
D=$AWS/hdk/cl/examples/cl_dram_hbm_dma/design; L=$AWS/hdk/common/lib
verilator --cc --build -j 4 -Wno-fatal -Wno-lint -Wno-style --top-module cl_tst +define+NO_XILINX_XPM_RAM \
  -Mdir "$OUT/obj" "$D/cl_tst.sv" "$L/flop_fifo.sv" "$L/bram_2rw.sv" "$L/bram_1w1r.sv" > "$OUT/verilator.log" 2>&1 \
  || { tail -30 "$OUT/verilator.log" >&2; exit 1; }
VR=$(verilator --getenv VERILATOR_ROOT)
rm -f "$OUT"/*.o "$OUT/misura_finta"          # niente oggetti vecchi: se una compilazione fallisce, il link fallisce
{
  gcc -O2 -Wall -Wextra -Werror -std=c11 -c "$QUI/../misura/misura.c" -o "$OUT/misura.o" &&
  g++ -O2 -Wall -Wextra -Werror -std=c++17 -I"$OUT/obj" -isystem "$VR/include" -isystem "$VR/include/vltstd" \
      -c "$QUI/piattaforma_finta.cpp" -o "$OUT/finta.o" &&
  g++ -O2 -std=c++17 -w -I"$VR/include" -c "$VR/include/verilated.cpp" -o "$OUT/verilated.o" &&
  g++ -O2 -std=c++17 -w -I"$VR/include" -c "$VR/include/verilated_threads.cpp" -o "$OUT/verilated_threads.o" &&
  g++ "$OUT/misura.o" "$OUT/finta.o" "$OUT/obj/Vcl_tst__ALL.a" "$OUT/verilated.o" "$OUT/verilated_threads.o" -lpthread -o "$OUT/misura_finta"
} > "$OUT/compila.log" 2>&1 || { cat "$OUT/compila.log" >&2; exit 1; }
echo "$OUT/misura_finta"
