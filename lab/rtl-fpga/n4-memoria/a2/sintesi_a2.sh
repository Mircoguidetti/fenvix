#!/bin/bash
# N4, prova A2: sintesi delle varianti del banco dei registri con Yosys 0.72 (yowasp-yosys, PyPI, versione fissata)
# per UltraScale+ (synth_xilinx -family xcup: blocchi RAMB36E2 / RAMB18E2, gli stessi della VU47P). Vivado non è
# raggiungibile da questa macchina (www.xilinx.com e download.amd.com rifiutati dalla rete; serve un account AMD).
# Yosys non piazza e non misura i tempi: conta celle (BRAM, LUT, FF). Il WASM di Yosys vede solo la cartella in cui
# gira: si lavora in una copia in $A2 (predefinito /tmp/a2).
# Uso: bash sintesi_a2.sh   (scrive risultati/a2-*.log e risultati/a2-sintesi.txt)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); A2=${A2:-/tmp/a2}; Y=${YOSYS:-/home/claude/strumenti/venv-yosys/bin/yowasp-yosys}
mkdir -p $A2 $QUI/risultati; cp $QUI/rf_*.v $A2/; cd $A2
{ $Y -V; for t in rf_1w4r rf_2w4r_lvt rf_2w4r_lvt_array rf_2w4r_lvt_xor rf_2w4r_lvt_xor_m8 rf_2w4r_diviso; do
  rm -f $t.stat $t.log
  $Y -l $t.log -p "read_verilog $t.v; synth_xilinx -family xcup -top $t; tee -q -o $t.stat stat" > /dev/null 2>&1
  # se Yosys non ha scritto le statistiche del design intero, ci si ferma (niente file vecchi ricopiati)
  grep -q '=== design hierarchy ===' $t.stat || { echo "ERRORE: $t senza statistiche" >&2; exit 1; }
  cp $t.log $QUI/risultati/a2-$t.log; cp $t.stat $QUI/risultati/a2-$t.stat
  # celle del design intero: il secondo blocco "Count including submodules" dopo "design hierarchy" del solo stat finale
  echo "# $t"; awk '/=== design hierarchy ===/{h=1; n=0} h && /Count including submodules/{n++} h && n==2 && /^ +[0-9]+ +[A-Z][A-Z0-9_]+$/' $t.stat
  echo "  (memorie in LUTRAM: righe RAM64M/RAM64M8/RAM32M/RAM128X1D/RAM256X1D sopra; il banco dei registri deve stare in"
  echo "   RAMB; in rf_2w4r_lvt_xor e _xor_m8 la LUTRAM è voluta: sono le tabelle t0 e t1)"
done; } > $QUI/risultati/a2-sintesi.txt
cat $QUI/risultati/a2-sintesi.txt
