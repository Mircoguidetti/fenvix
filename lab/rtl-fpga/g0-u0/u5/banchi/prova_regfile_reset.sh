#!/bin/bash
# U5, banco del regfile (revisione gstack dei giri 1 e 2): il banco non pilota mai `rst_n` (solo dichiarato in
# tb/regfile_if.sv), quindi in Verilator vale 0 e il chip resta in reset. Con l'opzione di Verilator al momento della
# corsa `+verilator+rand+reset+1` (valori iniziali a caso, nessun file cambiato) `rst_n` parte a un valore a caso.
# Qui: reg_test sui semi 1..N, chip giusto e chip rotto (copia del clone con `vif.rdata <= ~mem[vif.addr];`), con e
# senza l'opzione; per ogni caso letture controllate, differenze e semi con UVM_ERROR.
# Uso: bash prova_regfile_reset.sh CARTELLA_DI_RIFAI_BANCHI [N]   (scrive CARTELLA/regfile-reset/ e il riassunto)
set -uo pipefail
W=$(cd "$1" && pwd); N=${2:-300}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
export PATH=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin:$PATH   # z3 per randomize()
U=$W/uvmvlt/src
D=$W/regfile-reset; mkdir -p "$D"
if [ ! -x "$D/rotto/.obj_dir/Vtb_top" ]; then
  rm -rf "$D/rotto"; cp -r "$W/regfile" "$D/rotto"; rm -rf "$D/rotto/.obj_dir"
  grep -q 'vif.rdata <= mem\[vif.addr\];' "$D/rotto/tb/regfile.sv" || { echo "riga del chip non trovata"; exit 1; }
  sed -i 's/vif.rdata <= mem\[vif.addr\];/vif.rdata <= ~mem[vif.addr];/' "$D/rotto/tb/regfile.sv"
  (cd "$D/rotto" && verilator -j 0 -CFLAGS -O0 -Wno-fatal -Wno-lint --Mdir .obj_dir --binary --build-jobs 4 --quiet-stats \
    --quiet-build --timescale 1ns/1ps --timing --top-module tb_top +incdir+$U +incdir+$PWD/tb +define+UVM_NO_DPI \
    +define+UVM_REPORT_DISABLE_FILE_LINE $U/uvm_pkg.sv -f "$W/regfile.f" > "$D/rotto-build.log" 2>&1) || { echo "costruzione fallita"; exit 1; }
fi
for chip in giusto rotto; do
  [ $chip = giusto ] && X=$W/regfile/.obj_dir/Vtb_top || X=$D/rotto/.obj_dir/Vtb_top
  for op in senza rand; do
    [ $op = rand ] && O="+verilator+rand+reset+1" || O=""
    m=0; d=0; e=0
    for s in $(seq 1 "$N"); do
      L=$D/$chip-$op-$s.log
      # shellcheck disable=SC2086
      (cd "$W/regfile" && "$X" +UVM_TESTNAME=reg_test +verilator+quiet +verilator+seed+$s $O +UVM_VERBOSITY=UVM_HIGH) > "$L" 2>&1 || true
      m=$((m + $(grep -c "matched:" "$L" || true))); d=$((d + $(grep -c "mismatch at" "$L" || true)))
      grep -qE "UVM_ERROR : +0$" "$L" || e=$((e + 1))
    done
    echo "regfile reg_test, chip $chip, ${op/rand/con +verilator+rand+reset+1}: semi 1-$N, letture giuste $m, differenze $d, semi con UVM_ERROR $e"
  done
done | tee "$D/riassunto.txt"
