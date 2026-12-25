#!/bin/bash
# The whole CL (the F2 top, the v4 core, the exchange) on the real port list of AWS: no warning may come from our files, the top included.
# Same filter as fase3/f2/lint_f2.sh: only the files of AWS and the N4 register file may warn.   lint.sh [folder whose files take the place of the real ones]   rc 0 = passed
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); LAB=$(cd "$HERE/.." && pwd); RTL=${1:-}
AWS=${AWS_FPGA_CL:-$(bash "$LAB/fase3/f2/prendi_aws_cl.sh")}
source "${DEST:-/home/claude/strumenti}/ambiente.sh"
case "$(verilator --version)" in "Verilator 5.054"*) ;; *) echo "ERROR: Verilator 5.054 is needed" >&2; exit 1;; esac
python3 "$HERE/make_rtl.py" --check >&2
mapfile -t FILES < <(python3 -c 'import sys; sys.path.insert(0, sys.argv[1]); import make_rtl; print("\n".join(make_rtl.cl_files(sys.argv[2])))' "$HERE" "$RTL")
LOG=$(mktemp); trap 'rm -f "$LOG"' EXIT
for CROSSING in 1 0; do
verilator --lint-only -GCROSSING=$CROSSING --top-module fnx_cl_f2 -Wno-fatal -I"$AWS/hdk/common/shell_stable/design/interfaces" -I"$AWS/hdk/cl/examples/CL_TEMPLATE/design" \
  ${RTL:+-I"$RTL"} -I"$LAB/core-v4-shell/rtl" -I"$LAB/fase3/f2" -I"$LAB/scambio-pcim/rtl" "$AWS/hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv" "$LAB/cl-v4-clock/bench/xilinx_models.sv" "${FILES[@]}" > "$LOG" 2>&1 || { cat "$LOG" >&2; exit 1; }
if grep -E "^%(Warning|Error)" "$LOG" | grep -v -E "sh_ddr.stub.sv|cl_ports.vh|n4-memoria" >&2; then exit 1; fi
echo "lint of the F2 top with the v4 core and the exchange, crossing $CROSSING: passed ($(grep -c -E '^%Warning' "$LOG") warnings, all in the files of AWS or in the N4 register file)"
done
