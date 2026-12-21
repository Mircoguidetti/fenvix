#!/usr/bin/env bash
# Calendario vincolato con Lf 4 (piano B della frequenza, dopo la corsa di Vivado del 21/12) sul Rocket grande e sul Rocket a 6 core.
cd "$(dirname "$0")"
printf '%s\n' "vincolo.py br1_k128_Lf4_s4" "vincolo.py br6_k256_Lf4_s4" | ./corri.sh 2
