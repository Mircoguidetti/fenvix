#!/bin/bash
# Core per FPGA delle varianti del banco diviso con la parte della rete più piccola, con la formula di a2/conti_a2.sh
# (min di URAM con O8 "1 su 4", BRAM, LUT, LUTRAM; Mb di AMD binari). Due modi: python e awk sugli stessi .stat.
# Uso: bash conti_rete.sh   (scrive risultati/rete-conti.txt)
set -euo pipefail
cd "$(dirname "$0")/risultati"
V="rf_diviso_rete256 rf_diviso_rete512 rf_diviso_rete256_lutram rf_diviso_rete512_lutram"
{ python3 -I - $V <<'PY'
import math, re, sys
for v in sys.argv[1:]:
    t = open(f'rete-{v}.stat').read().split('=== design hierarchy ===')[1].split('Count including submodules')[2]
    c = {m.group(2): int(m.group(1)) for m in re.finditer(r'^ +(\d+) +([A-Z][A-Z0-9_]+)$', t, re.M)}
    b = c.get('RAMB36E2', 0) + c.get('RAMB18E2', 0) / 2
    r = 512 * c.get('RAM64M8', 0)
    lut = sum(n for k, n in c.items() if k.startswith('LUT')) + c.get('INV', 0) + 8 * c.get('RAM64M8', 0)
    l, MB = 545 + lut, 36.7 * 2 ** 20
    u = (533, 640)
    br = (math.floor(1680 / b), math.floor(2016 / b))
    lu = (math.floor(1303640 * 800 / 960 / l), math.floor(1303640 / l))
    lr = (math.floor(MB * 800 / 960 / r), math.floor(MB / r)) if r else (10 ** 9, 10 ** 9)
    core = tuple(min(x) for x in zip(u, br, lu, lr))
    print(f'python {v}: BRAM36 {b:g} LUT in più {lut} bit LUTRAM {r} | core per FPGA {core[0]}/{core[1]}')
PY
for v in $V; do awk -v v=$v '/Count including submodules/{n++} n==2 && $2=="RAMB36E2"{b+=$1} n==2 && $2=="RAMB18E2"{b+=$1/2}
  n==2 && ($2 ~ /^LUT/ || $2=="INV"){l+=$1} n==2 && $2=="RAM64M8"{l+=8*$1; r+=512*$1}
  function f(x){return int(x)} function mn(a,b,c,d){m=a; if(b<m)m=b; if(c<m)m=c; if(d<m)m=d; return m}
  END{MB=36.7*1048576; y1=1e9; y2=1e9; if(r>0){y1=f(MB*800/960/r); y2=f(MB/r)}
    printf "awk %s: BRAM36 %g LUT in più %d bit LUTRAM %d | core per FPGA %d/%d\n", v, b, l, r,
      mn(533, f(1680/b), f(1303640*800/960/(545+l)), y1), mn(640, f(2016/b), f(1303640/(545+l)), y2)}' rete-$v.stat; done
} | tee rete-conti.txt
