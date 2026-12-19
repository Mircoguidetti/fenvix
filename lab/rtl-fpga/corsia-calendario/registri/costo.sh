#!/bin/bash
# Secondo conto del costo della corsia in core normali (il primo è costo.py), indipendente: le celle si leggono con awk
# dai file di Yosys e la formula di N4 si riscrive qui. Uso: bash costo.sh  (stampa; deve dare gli stessi core di costo.py)
# Cosa si conta (STIMATO, formula di n4-memoria/a2/conti_a2.sh): core = min(URAM, BRAM, LUT), con la corsia che toglie
# 8 URAM (memorie di programma), i suoi LUT e la sua LUTRAM; core normale del contratto v2 (BANCO-DIVISO.md r. 73):
# 1.085 LUT, 24.576 bit di LUTRAM, 4 BRAM36; la corsia non usa BRAM.
cd "$(dirname "$0")/risultati"
N=${1:-}                                   # core degli incroci; vuoto = il più grande dei porte-*.json
[ -n "$N" ] || N=$(cat porte-*.json | tr ',' '\n' | grep -E '"(core_che_mandano|core_destinazione)"' | tr -dc '0-9\n' | sort -n | tail -1)
for f in sintesi-*.stat; do
  v=${f#sintesi-}; v=${v%.stat}
  g=1; case $v in g4*) g=2;; esac            # piano B: due gruppi da 4 = due volte la sintesi di un gruppo
  awk -v v=$v -v n=$N -v g=$g '
    $2 ~ /^LUT[1-6]$/ || $2 == "INV" || $2 == "SRL16E" { l += $1 }
    $2 == "RAM64M8" || $2 == "RAM32M16" { l += 8 * $1; r += 512 * $1 }
    $2 == "SRL16E" { r += 64 * $1 }
    END {
      l = l * g; r = r * g; MB = 36.7 * 1048576
      xa = 8 * 25 * int((n - 1 + 2) / 3)          # incrocio degli arrivi: ceil((n-1)/3) LUT6 per bit, 8 porte da 25 bit
      xp = n * 28 * 3                             # incrocio delle partenze: ceil(8/3) = 3 LUT6 per bit, 28 bit a core
      L = l + xa + xp
      u1 = int((800 - 8) / 1.5); u2 = int((960 - 8) / 1.5); b1 = int(1680 / 4); b2 = int(2016 / 4)
      x1 = int((1303640 * 800 / 960 - L) / 1085); x2 = int((1303640 - L) / 1085)
      y1 = int((MB * 800 / 960 - r) / 24576); y2 = int((MB - r) / 24576)
      c1 = u1; if (b1 < c1) c1 = b1; if (x1 < c1) c1 = x1; if (y1 < c1) c1 = y1
      c2 = u2; if (b2 < c2) c2 = b2; if (x2 < c2) c2 = x2; if (y2 < c2) c2 = y2
      printf "awk %s n=%d: LUT %d (corsia %d, incroci %d + %d) LUTRAM %d bit | URAM %d/%d BRAM %d/%d LUT %d/%d LUTRAM %d/%d | core %d/%d, costo %d/%d\n", \
        v, n, L, l, xa, xp, r, u1, u2, b1, b2, x1, x2, y1, y2, c1, c2, b1 - c1, b2 - c2
    }' $f
done
