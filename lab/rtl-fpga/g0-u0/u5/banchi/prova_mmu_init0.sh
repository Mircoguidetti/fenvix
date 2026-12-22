#!/bin/bash
# U5, prova della soluzione per la MMU (RISULTATI.md, "Cosa serve dopo" punto 1): copia di mmu_unico.v (scritto da
# rifai_banchi.sh) con ogni voce della RAM `fpga_ram.mem` messa a 0 da un blocco generate (`initial mem[i] = 0`), poi il
# convertitore di N5 (usato da fuori) con tempo e memoria. Chip cambiato apposta: solo per vedere dove si ferma dopo.
# Uso: bash prova_mmu_init0.sh CARTELLA_DI_RIFAI_BANCHI   (scrive lì mmu_init0.v, conv-mmu-init0.log)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
N5=$QUI/../../../n5-clock/fnxir2
W=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
riga='^reg \[(DATAWIDTH-1):0\] mem \[(MEMDEPTH-1):0\]'
[ "$(grep -c "$riga" "$W/mmu_unico.v")" = 1 ] || { echo "la dichiarazione di mem in fpga_ram non è una sola"; exit 1; }
n=$(grep -n "$riga" "$W/mmu_unico.v" | cut -d: -f1)
awk -v n="$n" '{print} NR==n{print "genvar fnx_i; generate for (fnx_i = 0; fnx_i < MEMDEPTH; fnx_i = fnx_i + 1) begin : fnx_zero initial mem[fnx_i] = {DATAWIDTH{1'"'"'b0}}; end endgenerate  // aggiunto per la prova U5"}' \
  "$W/mmu_unico.v" > "$W/mmu_init0.v"
python3 -I "$QUI/memoria.py" python3 -I "$N5/converti2.py" verilog --top ct_mmu_top "$W/mmu_init0.v" \
  --clock forever_cpuclk=2 -o "$W/mmu_init0.fnx2" > "$W/conv-mmu-init0.log" 2>&1 || true
echo "mmu con la RAM a 0 nel convertitore di N5: $(head -c 400 "$W/conv-mmu-init0.log" | tr '\n' ' ')"
