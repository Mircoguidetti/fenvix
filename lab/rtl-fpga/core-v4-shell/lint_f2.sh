#!/bin/bash
# Lint del top F2 della v4 (rtl/fnx_cl_f2.sv), con i file veri di AWS. Uso: bash lint_f2.sh
# Come fase3/f2/lint_f2.sh: nessun avviso dai file nostri, top compreso. rc 0 = passato.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); RADICE=$(cd "$QUI/../../.." && pwd); F2=$RADICE/lab/rtl-fpga/fase3/f2
AWS=$(bash "$F2/prendi_aws_cl.sh")
source /home/claude/strumenti/ambiente.sh
case "$(verilator --version)" in "Verilator 5.054"*) ;; *) echo "ERRORE: serve Verilator 5.054" >&2; exit 1;; esac
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mapfile -t FILE < <(grep -v '^#' "$QUI/sorgenti.txt")
verilator --lint-only --top-module fnx_cl_f2 -Wno-fatal \
  -I"$AWS/hdk/common/shell_stable/design/interfaces" -I"$AWS/hdk/cl/examples/CL_TEMPLATE/design" -I"$F2" \
  -I"$RADICE/lab/rtl-fpga/scambio-pcim/rtl" -I"$QUI/rtl" \
  "$RADICE/lab/rtl-fpga/core-v4/rtl/fnx4.vlt" "${FILE[@]/#/$RADICE/}" \
  "$AWS/hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv" "$QUI/../cl-v4-clock/bench/xilinx_models.sv" "$QUI/rtl/fnx_cl_f2.sv" > "$T/lint.log" 2>&1 || { cat "$T/lint.log" >&2; exit 1; }
# avvisi ammessi: i file di AWS e il banco N4
if grep -E "^%(Warning|Error)" "$T/lint.log" | grep -v -E "sh_ddr.stub.sv|cl_ports.vh|cl_id_defines.vh|n4-memoria" | grep .; then exit 1; fi
echo "lint F2 con il core v4: passato ($(grep -c -E '^%Warning' "$T/lint.log") avvisi, tutti nei file di AWS o nel banco N4)"
