#!/bin/bash
# Quanti core stanno nel banco diviso per ogni misura della parte della rete Rn (registri R-Rn..R-1 scritti solo dalla
# rete, 0..R-Rn-1 solo dalla pipeline), dai valori vivi di registri_divisi.py: un core sta se Pv <= R-Rn, Nv <= Rn e
# Hv <= R-Pv-Nv. Uso: bash rete_parametro.sh   (scrive risultati/rete-parametro.txt)
set -euo pipefail
cd "$(dirname "$0")/risultati"
for f in gemmini16-k80 c64-f8-k256; do for rn in 128 256 512 1024; do
  awk -F'\t' -v rn=$rn -v f=$f 'NR>1{n++; pv=$10; nv=$11; hv=$12; if (pv<=2048-rn && nv<=rn && hv<=2048-pv-nv) s++;
    if (pv>mp) mp=pv; if (nv>mn) mn=nv}
    END{printf "%s Rn %d: core che stanno %d su %d (Pv massimo %d contro %d, Nv massimo %d contro %d)\n", f, rn, s, n, mp, 2048-rn, mn, rn}' $f.tsv
done; done | tee rete-parametro.txt
