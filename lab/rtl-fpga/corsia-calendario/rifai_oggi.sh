#!/usr/bin/env bash
# Il compilatore di oggi al suo meglio, per ogni chip delle corse (oggi_migliore.py). Uso: ./rifai_oggi.sh
set -euo pipefail
cd "$(dirname "$0")"
PY=/home/claude/strumenti/venv/bin/python
"$PY" oggi_migliore.py /tmp/multi1/multi.fnx risultati/oggi/m1.json --k 4,8,16,32 > risultati/oggi/m1.log 2>&1
"$PY" oggi_migliore.py /tmp/multi16/multi.fnx risultati/oggi/m16.json --k 32,64,128,256 > risultati/oggi/m16.log 2>&1
"$PY" oggi_migliore.py /tmp/sr1/dt.fnx risultati/oggi/sr1.json --k 32,64,128 > risultati/oggi/sr1.log 2>&1
"$PY" oggi_migliore.py /tmp/br1/dt.fnx risultati/oggi/br1.json --k 32,64,128,256 > risultati/oggi/br1.log 2>&1
"$PY" oggi_migliore.py /tmp/br6/dt.fnx risultati/oggi/br6.json --k 128,256 > risultati/oggi/br6.log 2>&1
echo fatto
