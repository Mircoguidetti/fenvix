#!/usr/bin/env bash
# Rilancio dopo il secondo riavvio della macchina (19/12, 23:10): solo il calendario vincolato del Rocket a 64 core.
# Le porte r64 hanno 6 FPGA su 8 nel registro della corsa interrotta (risultati/porte.py_r64_f8_k256_Lf2_s2.log).
cd "$(dirname "$0")"
printf '%s\n' "vincolo.py r64_f8_k256_Lf2_s2" | ./corri.sh 1
