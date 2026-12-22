#!/bin/bash
# Fase 3, P10: stima gratis delle risorse di un core (fnx_core con il banco N4) con Yosys 0.72 per UltraScale+
# (yowasp-yosys==0.72.0.0.post1310, come n4-memoria). Non è Vivado: serve solo a sapere se 8 x 8 core possono stare
# nella VU47P prima di pagare la sintesi. Uso: bash stima_yosys.sh   (scrive risultati/stima-yosys.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); R=$QUI/../rtl
Y=${YOSYS:-/home/claude/strumenti/venv-yosys/bin/yowasp-yosys}
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
cp "$R/fnx_core.sv" "$QUI/../../n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v" "$T/"
cd "$T"
$Y -q -p "read_verilog -sv rf_diviso_rete256_lutram.v fnx_core.sv; synth_xilinx -flatten -family xcup -top fnx_core; tee -q -o core.stat stat" >/dev/null 2>&1
mkdir -p "$QUI/risultati"
{ $Y -V
  echo "# fnx_core (L=14, W=16384, P=4096, XD=4096), synth_xilinx -flatten -family xcup"
  grep -E '^ +[0-9]+ +[A-Z][A-Z0-9_]+$' core.stat
  # LUT di logica = LUT1-6; LUT come memoria: RAM64M8 e RAM32M16 = 8 LUT ciascuna, RAM32M e RAM64M = 4, SRL16E = 1
  awk '$2 ~ /^LUT[1-6]$/ {l += $1} $2 == "RAM64M8" || $2 == "RAM32M16" {m += 8*$1} $2 == "RAM64M" || $2 == "RAM32M" {m += 4*$1}
       $2 == "SRL16E" || $2 == "SRLC32E" {m += $1} $2 ~ /^FD/ {f += $1} $2 == "RAMB36E2" {b += $1} $2 == "RAMB18E2" {b += $1/2}
       $2 == "URAM288" {u += $1} $2 == "DSP48E2" {d += $1}
       END { printf "un core: LUT logica %d, LUT memoria %d, FF %d, BRAM36 %.1f, URAM %d, DSP %d\n", l, m, f, b, u, d
             printf "64 core: LUT %d (%.1f%% di 1303680), BRAM36 %.0f (%.1f%% di 2016), URAM %d, DSP %d\n", 64*(l+m), 6400*(l+m)/1303680, 64*b, 6400*b/2016, 64*u, 64*d }' core.stat
} > "$QUI/risultati/stima-yosys.txt"
cat "$QUI/risultati/stima-yosys.txt"
