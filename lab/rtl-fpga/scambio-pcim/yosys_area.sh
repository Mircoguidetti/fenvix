#!/bin/bash
# Free estimate of the resources of the module with Yosys 0.72 for UltraScale+ (like fase3/aws/stima_yosys.sh). It is not Vivado: it does not give the clock.
# Usage: yosys_area.sh   (writes results/yosys-area.txt)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
Y=${YOSYS:-/home/claude/strumenti/venv-yosys/bin/yowasp-yosys}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp "$HERE"/rtl/*.sv "$HERE"/rtl/*.svh "$T/"; cd "$T"
"$Y" -q -p "read_verilog -sv fnxs_send.sv fnxs_receive.sv fnxs_exchange.sv; synth_xilinx -flatten -family xcup -top fnxs_exchange; tee -q -o m.stat stat" > y.log 2>&1 || { tail -5 y.log; exit 1; }
{ "$Y" -V
  echo "# fnxs_exchange, synth_xilinx -flatten -family xcup"
  grep -E '^ +[0-9]+ +[A-Z][A-Z0-9_]+$' m.stat
  awk '$2 ~ /^LUT[1-6]$/ {l += $1} $2 == "RAM64M8" || $2 == "RAM32M16" {m += 8*$1} $2 == "RAM64M" || $2 == "RAM32M" {m += 4*$1}
       $2 == "SRL16E" || $2 == "SRLC32E" {m += $1} $2 ~ /^FD/ {f += $1} $2 == "RAMB36E2" {b += $1} $2 == "RAMB18E2" {b += $1/2}
       END { printf "module: logic LUT %d, memory LUT %d, FF %d, BRAM36 %.1f\n", l, m, f, b
             printf "on the VU47P: LUT %.2f%% of 1303680, FF %.2f%% of 2607360, BRAM36 %.2f%% of 2016\n", 100*(l+m)/1303680, 100*f/2607360, 100*b/2016 }' m.stat
} > "$HERE/results/yosys-area.txt"
cat "$HERE/results/yosys-area.txt"
