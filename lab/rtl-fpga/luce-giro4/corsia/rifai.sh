#!/usr/bin/env bash
# Rifà tutte le corse della corsia veloce (E2) con il limite `core` incluso. Uso: ./rifai.sh  (file .fnx in /tmp, vedi README)
set -euo pipefail
cd "$(dirname "$0")"
PY=/home/claude/strumenti/venv/bin/python
corri() {  # nome chip k Lf salto [nf]
  echo "# $(date -Is) $2 k $3 Lf $4 salto $5 nf ${6:-8}" > "risultati/$1.log"
  "$PY" corsia.py "$2" 1 "$3" "risultati/$1.json" --Lf "$4" --salto "$5" --nf "${6:-8}" --controllo >> "risultati/$1.log" 2>&1
}
for s in 2 4 8; do corri sr1_k64_Lf2_s$s /tmp/sr1/dt.fnx 64 2 $s; done
corri sr1_k64_Lf2_s2_nf16 /tmp/sr1/dt.fnx 64 2 2 16
for s in 2 4; do corri sr1_k64_Lf4_s$s /tmp/sr1/dt.fnx 64 4 $s; done
for k in 64 128; do corri br1_k${k}_Lf2_s2 /tmp/br1/dt.fnx $k 2 2; corri br1_k${k}_Lf4_s4 /tmp/br1/dt.fnx $k 4 4; done
corri m16_k128_Lf2_s2 /tmp/multi16/multi.fnx 128 2 2; corri m16_k128_Lf4_s4 /tmp/multi16/multi.fnx 128 4 4
corri m1_k16_Lf2_s2 /tmp/multi1/multi.fnx 16 2 2; corri m1_k4_Lf2_s2 /tmp/multi1/multi.fnx 4 2 2
corri br6_k256_Lf2_s2 /tmp/br6/dt.fnx 256 2 2; corri br6_k256_Lf4_s4 /tmp/br6/dt.fnx 256 4 4
echo fatto
