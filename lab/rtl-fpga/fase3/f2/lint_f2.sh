#!/bin/bash
# Lint del top F2 (fase 3, P9 §3.2): fnx_cl_f2.sv con cl_ports.vh, i .vh del template e lo stub di sh_ddr di AWS.
# Uso: bash lint_f2.sh   (rc 0 = passato). Rifà fnx_cl_f2.sv con fai_top.py in una cartella temporanea e controlla che
# sia uguale a quello del repo (nessun cambio a mano), senza riscrivere quello del repo.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
AWS=$(bash "$QUI/prendi_aws_cl.sh")
source /home/claude/strumenti/ambiente.sh
case "$(verilator --version)" in "Verilator 5.054"*) ;; *) echo "ERRORE: serve Verilator 5.054" >&2; exit 1;; esac
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
python3 "$QUI/fai_top.py" "$AWS" "$T/nuovo.sv"         # il file del repo non si tocca (B7 del giro 1)
cmp "$T/nuovo.sv" "$QUI/fnx_cl_f2.sv" || { echo "ERRORE: fnx_cl_f2.sv del repo diverso da quello di fai_top.py" >&2; exit 1; }
R=$QUI/../rtl
verilator --lint-only --top-module fnx_cl_f2 -Wno-fatal \
  -I"$AWS/hdk/common/shell_stable/design/interfaces" -I"$AWS/hdk/cl/examples/CL_TEMPLATE/design" -I"$QUI" \
  "$R/fnx.vlt" "$QUI/../../n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v" "$R/fnx_nodo.sv" "$R/fnx_core.sv" \
  "$R/fnx_macchina.sv" "$R/fnx_cl.sv" "$AWS/hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv" "$QUI/fnx_cl_f2.sv" \
  > "$T/lint.log" 2>&1 || { cat "$T/lint.log" >&2; exit 1; }
# avvisi solo dai file di AWS (lo stub e cl_ports.vh); nessuno dai nostri
if grep -E "^%(Warning|Error)" "$T/lint.log" | grep -v -E "sh_ddr.stub.sv|cl_ports.vh|n4-memoria" | grep -q .; then
  grep -E "^%(Warning|Error)" "$T/lint.log" | grep -v -E "sh_ddr.stub.sv|cl_ports.vh|n4-memoria" >&2; exit 1
fi
echo "lint F2: passato ($(grep -c -E '^%Warning' "$T/lint.log") avvisi, tutti nei file di AWS o del banco N4)"
rm -rf "$T"
