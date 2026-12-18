#!/bin/bash
# Rumore delle misure L1: 5 corse alternate per chip (N = 1, 2, 8 PicoRV32), 300.000 cicli, processo fissato sul core 2.
# Prima: bash prova_multi.sh N 300000 16 /tmp/multiN per N = 1, 2, 8 (costruisce Verilator e lotti_b8).
# Uso: bash misura_rumore.sh USCITA
set -euo pipefail
[ $# -eq 1 ] || { echo "uso: bash misura_rumore.sh USCITA" >&2; exit 1; }
out=$1
echo "# Rumore: 5 corse alternate per chip, 300.000 cicli, processo fissato sul core 2 (taskset -c 2); Verilator 1 test, lotti B=8 con 16 corsie. MISURATO $(date +%d/%m/%Y)." > "$out"
for N in 1 2 8; do for r in 1 2 3 4 5; do
  v=$(taskset -c 2 /tmp/multi$N/vl/vl_multi 300000 /tmp/multi$N/fw/firmware.bin | awk '/cicli al secondo/{print $NF}')
  l=$(taskset -c 2 /tmp/multi$N/lotti_b8 300000 16 /tmp/multi$N/fw/firmware.bin /tmp/multi$N/modello.mappa | awk '/cicli\*corsie/{print $NF}')
  [ -n "$v" ] && [ -n "$l" ] || { echo "misura mancante per N=$N corsa $r" >&2; exit 1; }
  python3 -c "print('N=$N corsa $r verilator $v lotti $l rapporto %.3f' % ($l / $v))"
done; done >> "$out"
