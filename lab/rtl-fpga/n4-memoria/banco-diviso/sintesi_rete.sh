#!/bin/bash
# Banco diviso con la parte della rete da 256 e 512 registri: sintesi Yosys 0.72 per UltraScale+ (stesso comando di
# a2/sintesi_a2.sh). Uso: bash sintesi_rete.sh   (scrive risultati/rete-*.stat e risultati/rete-sintesi.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); D=${BD:-/tmp/bd}; Y=${YOSYS:-/home/claude/strumenti/venv-yosys/bin/yowasp-yosys}
mkdir -p $D $QUI/risultati; cp $QUI/rf_diviso_rete*.v $D/; cd $D
{ $Y -V; for t in rf_diviso_rete256 rf_diviso_rete512 rf_diviso_rete256_lutram rf_diviso_rete512_lutram; do
  rm -f $t.stat $t.log
  $Y -l $t.log -p "read_verilog $t.v; synth_xilinx -family xcup -top $t; tee -q -o $t.stat stat" > /dev/null 2>&1
  grep -q '=== design hierarchy ===' $t.stat || { echo "ERRORE: $t senza statistiche" >&2; exit 1; }
  cp $t.stat $QUI/risultati/rete-$t.stat
  echo "# $t"; awk '/=== design hierarchy ===/{h=1; n=0} h && /Count including submodules/{n++} h && n==2 && /^ +[0-9]+ +[A-Z][A-Z0-9_]+$/' $t.stat
done; } > $QUI/risultati/rete-sintesi.txt
cat $QUI/risultati/rete-sintesi.txt
