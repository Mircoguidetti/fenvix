#!/usr/bin/env bash
# Rilancio delle corse del Rocket a 64 core di coda.sh dopo il riavvio della macchina del 19/12 sera (stesso ordine).
cd "$(dirname "$0")"
printf '%s\n' "porte.py r64_f8_k256_Lf2_s2" | ./corri.sh 1
printf '%s\n' "vincolo.py r64_f8_k256_Lf2_s2" | ./corri.sh 1
printf '%s\n' "vincolo.py r64_f8_k256_Lf2_s2 --forma gruppi2" | ./corri.sh 1
