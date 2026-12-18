#!/bin/bash
# Prova "lotti" sul chip di N PicoRV32: costruisce FNX-IR, il modello a lotti (B = 1, 4, 8, 16) e Verilator
# (-O3, C++ -O3, --x-assign 0 --x-initial 0, un thread, come fase2/numeri/istruzioni_verilator.py), poi li fa girare.
# Uso: bash prova_multi.sh N CICLI CORSIE CARTELLA     (strumenti di lab/rtl-fpga/installa.sh)
set -euo pipefail
N=$1; CICLI=$2; NC=$3; L=$4
QUI=$(cd "$(dirname "$0")" && pwd)
source /home/claude/strumenti/ambiente.sh
mkdir -p "$L"
PICO=/home/claude/strumenti/src-picorv32/picorv32.v
python3 -I "$QUI/multi_pico.py" "$N" > "$L/multi.v"
[ -f "$L/fw/firmware.bin" ] || bash "$QUI/../../fase1/banco/firmware/compila.sh" "$L/fw" > /dev/null
python3 -I - "$L" "$PICO" <<'PY'
import sys, os
sys.path.insert(0, os.path.join(os.environ.get('QUI_F1', '/home/claude/fenvix/lab/rtl-fpga/fase1'), 'fnxir'))
import converti
L, pico = sys.argv[1], sys.argv[2]
t, _ = converti.mlir_da_verilog([pico, os.path.join(L, 'multi.v')], 'multi_pico')
f, _ = converti.converti_testo(t, 'verilog')
open(os.path.join(L, 'multi.fnx'), 'w').write(f.testo())
print(f'FNX-IR: {len(f.nodi)} operazioni, {len(f.regs)} registri, {len(f.mems)} memorie')
PY
python3 -I "$QUI/genera_lotti.py" "$L/multi.fnx" "$L/modello.h"
python3 -I "$QUI/genera_banchi_multi.py" "$N" "$L"
for B in 1 4 8 16; do
  TIMEFORMAT="g++ lotti B=$B: %R s"; time g++ -O3 -march=native -std=c++17 -DBL=$B -I"$L" -o "$L/lotti_b$B" "$L/banco_lotti.cpp" -Wno-psabi
done
rm -rf "$L/vl"
TIMEFORMAT="verilator+g++: %R s"
time { verilator --cc --exe -O3 --x-assign 0 --x-initial 0 --no-timing -Wno-fatal -Wno-lint -Wno-style \
  --top-module multi_pico --Mdir "$L/vl" "$L/banco_vl.cpp" "$PICO" "$L/multi.v" -o vl_multi > "$L/vl_build.log" 2>&1 &&
  make -j 4 -C "$L/vl" -f Vmulti_pico.mk OPT_FAST="-O3 -march=native" OPT_SLOW="-O3 -march=native" \
  OPT_GLOBAL="-O3 -march=native" >> "$L/vl_build.log" 2>&1; } || { tail -20 "$L/vl_build.log"; exit 1; }
tail -1 "$L/vl_build.log"
echo "== Verilator (1 test, 1 thread)"
"$L/vl/vl_multi" "$CICLI" "$L/fw/firmware.bin"
for B in 1 4 8 16; do
  echo "== lotti B=$B, $NC corsie (1 thread)"
  "$L/lotti_b$B" "$CICLI" "$NC" "$L/fw/firmware.bin" "$L/modello.mappa"
done
