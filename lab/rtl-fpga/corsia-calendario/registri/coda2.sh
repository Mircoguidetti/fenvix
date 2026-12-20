#!/usr/bin/env bash
# Corsa corta del Rocket a 6 core (giro 1 delle revisioni: il piano chiede anche br6_k256_Lf2_s2), dopo le corse
# vincolate del br6 lungo di coda.sh; gira accanto al Rocket a 64 core (circa 3,5 + 7 GB).
cd "$(dirname "$0")"
while pgrep -f "vincolo.py br6_k256_Lf2_s2_lungo" > /dev/null; do sleep 60; done
printf '%s\n' "porte.py br6_k256_Lf2_s2" | ./corri.sh 1
printf '%s\n' "vincolo.py br6_k256_Lf2_s2" | ./corri.sh 1
