#!/usr/bin/env bash
# Ordine delle corse lunghe (memoria: il Rocket a 64 core chiede circa 7 GB, il Rocket a 6 core circa 3,5 GB).
cd "$(dirname "$0")"
while pgrep -f "porte.py br6_k256_Lf2_s2_lungo" > /dev/null || pgrep -f "vincolo.py br1" > /dev/null; do sleep 60; done
printf '%s\n' "vincolo.py br6_k256_Lf2_s2_lungo" "vincolo.py br6_k256_Lf2_s2_lungo --forma gruppi2" | ./corri.sh 2
printf '%s\n' "porte.py r64_f8_k256_Lf2_s2" | ./corri.sh 1
printf '%s\n' "vincolo.py r64_f8_k256_Lf2_s2" | ./corri.sh 1
printf '%s\n' "vincolo.py r64_f8_k256_Lf2_s2 --forma gruppi2" | ./corri.sh 1
