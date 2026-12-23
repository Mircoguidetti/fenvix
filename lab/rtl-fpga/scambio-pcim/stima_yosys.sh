#!/bin/bash
# Stima gratis delle risorse del modulo con Yosys 0.72 per UltraScale+ (come fase3/aws/stima_yosys.sh). Non è Vivado: non dice il clock.
# Uso: stima_yosys.sh   (scrive risultati/stima-yosys.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
Y=${YOSYS:-/home/claude/strumenti/venv-yosys/bin/yowasp-yosys}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp "$QUI"/rtl/*.sv "$QUI"/rtl/*.svh "$T/"; cd "$T"
"$Y" -q -p "read_verilog -sv fnxs_manda.sv fnxs_ricevi.sv fnxs_scambio.sv; synth_xilinx -flatten -family xcup -top fnxs_scambio; tee -q -o m.stat stat; tee -o m.ltp ltp -noff" > y.log 2>&1 || { tail -5 y.log; exit 1; }
{ "$Y" -V
  echo "# fnxs_scambio, synth_xilinx -flatten -family xcup"
  grep -E '^ +[0-9]+ +[A-Z][A-Z0-9_]+$' m.stat
  awk '$2 ~ /^LUT[1-6]$/ {l += $1} $2 == "RAM64M8" || $2 == "RAM32M16" {m += 8*$1} $2 == "RAM64M" || $2 == "RAM32M" {m += 4*$1}
       $2 == "SRL16E" || $2 == "SRLC32E" {m += $1} $2 ~ /^FD/ {f += $1} $2 == "RAMB36E2" {b += $1} $2 == "RAMB18E2" {b += $1/2}
       END { printf "modulo: LUT logica %d, LUT memoria %d, FF %d, BRAM36 %.1f\n", l, m, f, b
             printf "sulla VU47P: LUT %.2f%% di 1303680, FF %.2f%% di 2607360, BRAM36 %.2f%% di 2016\n", 100*(l+m)/1303680, 100*f/2607360, 100*b/2016 }' m.stat
  grep -m1 "Longest topological path" m.ltp || true
} > "$QUI/risultati/stima-yosys.txt"
cat "$QUI/risultati/stima-yosys.txt"
