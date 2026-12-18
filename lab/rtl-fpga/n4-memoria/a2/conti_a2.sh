#!/bin/bash
# N4, prova A2: core per FPGA per ogni variante del banco dei registri, in due modi.
# Primo modo (python): BRAM e LUT letti dai file di stat di Yosys (risultati/a2-*.stat).
# Secondo modo (awk): BRAM contati dalla forma dei blocchi (RAMB36E2 = 2.048 × 18 bit in un porta di lettura e una di
#   scrittura, RAMB18E2 = 1.024 × 18; una copia per ogni porta di lettura e per ogni banco di scrittura), LUT presi dal
#   primo modo (Yosys è l'unica misura dei LUT).
# Formula (STIMATO, CAPACITA.md §2 e conti_n4.py r. 25): core = min(URAM, BRAM, LUT), con
#   URAM: floor(800 / (1 + 0,5)) e floor(960 / 1,5) per O8 "1 core su 4 con 2 URAM" (533 / 640);
#   BRAM: floor(1.680 / b) e floor(2.016 / b), b = BRAM da 36 Kb per core (un RAMB18 = mezzo);
#   LUT:  floor(1.303.640 × 800/960 / l) e floor(1.303.640 / l), l = 545 (core di Manticore, che ha già il suo banco
#         da 4 BRAM) + i LUT in più della variante.
set -euo pipefail
cd "$(dirname "$0")/risultati"
python3 -I - <<'PY'
import re, math
def celle(f):
    t = open(f).read().split('=== design hierarchy ===')[1].split('Count including submodules')[2]
    return {m.group(2): int(m.group(1)) for m in re.finditer(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', t, re.M)}
for v in ('rf_1w4r', 'rf_2w4r_lvt', 'rf_2w4r_diviso'):
    c = celle(f'a2-{v}.stat')
    b = c.get('RAMB36E2', 0) + c.get('RAMB18E2', 0) / 2
    lut = sum(n for k, n in c.items() if k.startswith('LUT'))
    l = 545 + lut
    uram = (math.floor(800 / 1.5), math.floor(960 / 1.5))
    br = (math.floor(1680 / b), math.floor(2016 / b))
    lu = (math.floor(1303640 * 800 / 960 / l), math.floor(1303640 / l))
    core = tuple(min(x) for x in zip(uram, br, lu))
    print(f'python {v}: BRAM36 {b:g} LUT in più {lut} FF {c.get("FDRE", 0)} | tetti URAM {uram[0]}/{uram[1]} BRAM {br[0]}/{br[1]} LUT {lu[0]}/{lu[1]} | core per FPGA {core[0]}/{core[1]}')
PY
L1=$(awk '/Count including submodules/{n++} n==2 && $2 ~ /^LUT/{s+=$1} END{print s+0}' a2-rf_1w4r.stat)
L2=$(awk '/Count including submodules/{n++} n==2 && $2 ~ /^LUT/{s+=$1} END{print s+0}' a2-rf_2w4r_lvt.stat)
L3=$(awk '/Count including submodules/{n++} n==2 && $2 ~ /^LUT/{s+=$1} END{print s+0}' a2-rf_2w4r_diviso.stat)
awk -v L1=$L1 -v L2=$L2 -v L3=$L3 'function f(x){return int(x)} function mn(a,b,c){m=a; if(b<m)m=b; if(c<m)m=c; return m}
BEGIN {
  # forma: 2.048 registri × 17 bit, 4 letture; RAMB36 = 2.048 × 18 (1 per copia), RAMB18 = 1.024 × 18 (2 per copia)
  n = split("rf_1w4r rf_2w4r_lvt rf_2w4r_diviso rf_doppia_frequenza", v, " ")
  b[1] = 4 * 1;            l[1] = L1   # 4 copie da 2.048
  b[2] = 2 * 4 * 1;        l[2] = L2   # 2 banchi (uno per scrittura) × 4 copie da 2.048
  b[3] = 2 * 4 * 0.5;      l[3] = L3   # 2 metà da 1.024 × 4 copie, una copia = 1 RAMB18 = mezzo RAMB36
  b[4] = 2 * 1;            l[4] = 0    # 2 copie a frequenza doppia (2 porte × 2 accessi = 4 per ciclo: 1 scrittura e 3 letture); non sintetizzata
  for (i = 1; i <= n; i++) {
    u1 = f(800 / 1.5); u2 = f(960 / 1.5); b1 = f(1680 / b[i]); b2 = f(2016 / b[i])
    x1 = f(1303640 * 800 / 960 / (545 + l[i])); x2 = f(1303640 / (545 + l[i]))
    printf "awk %s: BRAM36 %g LUT in più %d | tetti URAM %d/%d BRAM %d/%d LUT %d/%d | core per FPGA %d/%d\n", v[i], b[i], l[i], u1, u2, b1, b2, x1, x2, mn(u1, b1, x1), mn(u2, b2, x2)
  } }'
