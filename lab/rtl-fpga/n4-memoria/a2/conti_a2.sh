#!/bin/bash
# N4, prova A2: core per FPGA per ogni variante del banco dei registri, in due modi.
# Primo modo (python): BRAM, LUT e LUTRAM letti dai file di stat di Yosys (risultati/a2-*.stat).
# Secondo modo (awk): BRAM contati dalla forma dei blocchi (RAMB36E2 = 2.048 × 18 bit con una porta di lettura e una di
#   scrittura, RAMB18E2 = 1.024 × 18; una copia per ogni porta di lettura e per ogni banco di scrittura); LUT e LUTRAM
#   riletti dai file di stat con awk (Yosys è l'unica misura dei LUT).
# Formula (STIMATO, come CAPACITA.md §2 e conti_n4.py): core = min(URAM, BRAM, LUT, LUTRAM), con
#   URAM:   floor(800 / 1,5) e floor(960 / 1,5) per O8 "1 core su 4 con 2 URAM" (533 / 640);
#   BRAM:   floor(1.680 / b) e floor(2.016 / b), b = BRAM da 36 Kb per core (un RAMB18 = mezzo);
#   LUT:    floor(1.303.640 × 800/960 / l) e floor(1.303.640 / l); 1.303.640 = 2.392 core × 545 LUT (CAPACITA.md r. 104;
#           la VU47P ha 1.304K LUT, guida AMD UltraScale+); l = 545 (core di Manticore, con il suo banco da 4 BRAM)
#           + LUT in più della variante (LUT1-6, INV, e 8 LUT per ogni RAM64M8 usata come LUTRAM);
#   LUTRAM: solo se la variante ne usa: floor(36,7 Mb × 800/960 / r) e floor(36,7 Mb / r), r = bit di LUTRAM per core
#           (512 per RAM64M8), 36,7 Mb = RAM distribuita massima della VU47P (RIPORTATO, guida AMD UltraScale+); i Mb
#           di AMD sono binari (2^20 bit: 2.016 BRAM × 36.864 bit = 70,875 × 2^20, i "70,9 Mb" della guida).
#           Vuol dire che tutta la LUTRAM della FPGA è per i banchi dei registri (STIMATO, è un tetto).
set -euo pipefail
cd "$(dirname "$0")/risultati"
python3 -I - <<'PY'
import re, math
def celle(f):
    t = open(f).read().split('=== design hierarchy ===')[1].split('Count including submodules')[2]
    return {m.group(2): int(m.group(1)) for m in re.finditer(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', t, re.M)}
MB = 36.7 * 2**20
for v in ('rf_1w4r', 'rf_2w4r_lvt', 'rf_2w4r_lvt_array', 'rf_2w4r_lvt_xor', 'rf_2w4r_lvt_xor_m8', 'rf_2w4r_diviso'):
    c = celle(f'a2-{v}.stat')
    b = c.get('RAMB36E2', 0) + c.get('RAMB18E2', 0) / 2
    r = 512 * c.get('RAM64M8', 0)
    lut = sum(n for k, n in c.items() if k.startswith('LUT')) + c.get('INV', 0) + 8 * c.get('RAM64M8', 0)
    l = 545 + lut
    uram = (math.floor(800 / 1.5), math.floor(960 / 1.5))
    br = (math.floor(1680 / b), math.floor(2016 / b))
    lu = (math.floor(1303640 * 800 / 960 / l), math.floor(1303640 / l))
    lr = (math.floor(MB * 800 / 960 / r), math.floor(MB / r)) if r else (10**9, 10**9)
    core = tuple(min(x) for x in zip(uram, br, lu, lr))
    tlr = f' LUTRAM {lr[0]}/{lr[1]}' if r else ''
    print(f'python {v}: BRAM36 {b:g} LUT in più {lut} FF {c.get("FDRE", 0)} bit LUTRAM {r} | tetti URAM {uram[0]}/{uram[1]} BRAM {br[0]}/{br[1]} LUT {lu[0]}/{lu[1]}{tlr} | core per FPGA {core[0]}/{core[1]}')
PY
# LUT (LUT1-6 + INV + 8 per RAM64M8) e bit di LUTRAM letti con awk
lut() { awk '/Count including submodules/{n++} n==2 && ($2 ~ /^LUT/ || $2 == "INV"){s+=$1} n==2 && $2 == "RAM64M8"{s+=8*$1} END{print s+0}' a2-$1.stat; }
lr()  { awk '/Count including submodules/{n++} n==2 && $2 == "RAM64M8"{s+=512*$1} END{print s+0}' a2-$1.stat; }
awk -v L1=$(lut rf_1w4r) -v L2=$(lut rf_2w4r_lvt) -v L3=$(lut rf_2w4r_lvt_array) -v L4=$(lut rf_2w4r_lvt_xor) \
    -v L5=$(lut rf_2w4r_diviso) -v R4=$(lr rf_2w4r_lvt_xor) -v L7=$(lut rf_2w4r_lvt_xor_m8) -v R7=$(lr rf_2w4r_lvt_xor_m8) '
function f(x){return int(x)} function mn(a,b,c,d){m=a; if(b<m)m=b; if(c<m)m=c; if(d<m)m=d; return m}
BEGIN {
  # forma: 2.048 registri × 17 bit, 4 letture; RAMB36 = 2.048 × 18 (1 per copia), RAMB18 = 1.024 × 18 (2 per copia)
  n = split("rf_1w4r rf_2w4r_lvt rf_2w4r_lvt_array rf_2w4r_lvt_xor rf_2w4r_diviso rf_doppia_frequenza rf_2w4r_lvt_xor_m8", v, " ")
  MB = 36.7 * 1048576
  b[1] = 4 * 1;       l[1] = L1; r[1] = 0    # 1 scrittura: 4 copie da 2.048
  b[2] = 2 * 4 * 1;   l[2] = L2; r[2] = 0    # 2 scritture: 2 banchi (uno per scrittura) × 4 copie; tabella LVT in FF
  b[3] = 2 * 4 * 1;   l[3] = L3; r[3] = 0    # come sopra, tabella scritta come array
  b[4] = 2 * 4 * 1;   l[4] = L4; r[4] = R4   # come sopra, tabella col metodo XOR in LUTRAM
  b[5] = 2 * 4 * 0.5; l[5] = L5; r[5] = 0    # 2 metà da 1.024 × 4 copie, una copia = 1 RAMB18 = mezzo RAMB36
  b[6] = 2 * 1;       l[6] = 0;  r[6] = 0    # 2 copie a frequenza doppia, porta doppia: 4 accessi per ciclo del core per
                                             # copia = le 2 scritture + 2 letture; 2 copie = 2 scritture e 4 letture.
                                             # Non sintetizzata (STIMATO): vale se i BRAM reggono il doppio della frequenza
  b[7] = 2 * 4 * 1;   l[7] = L7; r[7] = R7   # come la 4, tabelle in RAM64M8 fatte a mano (2 × 32 blocchi da 64 × 8)
  for (i = 1; i <= n; i++) {
    u1 = f(800 / 1.5); u2 = f(960 / 1.5); b1 = f(1680 / b[i]); b2 = f(2016 / b[i])
    x1 = f(1303640 * 800 / 960 / (545 + l[i])); x2 = f(1303640 / (545 + l[i]))
    if (r[i] > 0) { y1 = f(MB * 800 / 960 / r[i]); y2 = f(MB / r[i]); t = sprintf(" LUTRAM %d/%d", y1, y2) }
    else { y1 = 1e9; y2 = 1e9; t = "" }
    printf "awk %s: BRAM36 %g LUT in più %d bit LUTRAM %d | tetti URAM %d/%d BRAM %d/%d LUT %d/%d%s | core per FPGA %d/%d\n", v[i], b[i], l[i], r[i], u1, u2, b1, b2, x1, x2, t, mn(u1, b1, x1, y1), mn(u2, b2, x2, y2)
  } }'
