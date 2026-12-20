#!/bin/bash
# Parole strette: Verilator, lotti di oggi (codice dei tile condiviso) e lotti a parole strette, stessi cicli per
# tutti, corse alternate sullo stesso core; i lotti con 8 e con 16 corsie (B = 8) nella stessa corsa.
# Uso: bash misura.sh CARTELLA_CHIP CICLI CORSE CORE USCITA      (CARTELLA da prepara.sh)
# Una riga per corsa: cicli/s di Verilator, cicli*corsie/s dei lotti, rapporto con Verilator.
set -euo pipefail
C=$1; c=$2; corse=$3; core=$4; out=$5
echo "# $(basename "$C"): $corse corse alternate, taskset -c $core; $c cicli per tutti; lotti B=8. MISURATO $(date -u +%d/%m/%Y\ %H:%M) UTC." > "$out"
vl() { taskset -c "$core" "$C/vl3/vl" "$c" | awk '/cicli al secondo/{print $NF}'; }
lo() { taskset -c "$core" "$C/$1/lotti_b8" "$c" "$2" "$C/$1/modello.mappa" | awk '/cicli\*corsie/{print $NF}'; }
for r in $(seq "$corse"); do
  v=$(vl); t8=$(lo tile 8); s8=$(lo strette 8); t16=$(lo tile 16); s16=$(lo strette 16)
  python3 -c "
import sys
v, t8, s8, t16, s16 = map(float, sys.argv[1:])
print(f'corsa $r verilator {v:.0f} | 8 corsie: tile {t8:.0f} ({t8 / v:.3f}) strette {s8:.0f} ({s8 / v:.3f}) | '
      f'16 corsie: tile {t16:.0f} ({t16 / v:.3f}) strette {s16:.0f} ({s16 / v:.3f})')" "$v" "$t8" "$s8" "$t16" "$s16" >> "$out"
done
python3 -I "$(dirname "$0")/mediane.py" "$out" >> "$out"
cat "$out"
