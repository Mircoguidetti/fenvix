#!/bin/bash
# Length of the reset of the cores given by the real bridge (fnx4_cl.sv), in Verilator. Usage: bash reset_length.sh NEW_FOLDER   (about 1 minute)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$HERE/../..; source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
mkdir "$1"
verilator --cc --exe --build -j 4 -O1 -Wno-fatal -Wno-lint --top-module fnx_cl --Mdir "$1/obj" -GNX=2 -GNY=2 -I"$R/core-v4-shell/rtl" \
  "$R"/core-v4/rtl/*.vlt "$R"/core-v4/rtl/*.sv "$R"/core-v4-shell/rtl/fnx4_{anello,per_cl,cl}.sv "$R/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v" "$R/fase3/rtl/fnx_nodo.sv" "$HERE/reset_length.cpp" > "$1/build.log" 2>&1 || { grep Error "$1/build.log"; exit 1; }
"$1/obj/Vfnx_cl"
