#!/bin/bash
# I µs per Vcycle con i numeri di `rimisura.sh`: `registri/vivado/frequenza.py` di oggi, su una copia dove i VCPL Lf 4 con i banchi sono quelli nuovi.
# Uso: bash frequenza.sh > risultati/rimisura/frequenza.txt        (Lf 2 e due gruppi restano quelli pubblicati, colpiti o dubbi)
set -euo pipefail
cd "$(dirname "$0")"
C=$(mktemp -d); trap 'rm -rf "$C"' EXIT
mkdir -p "$C/registri"
cp -r ../corsia-calendario/risultati "$C/"
cp -r ../corsia-calendario/registri/{risultati,vivado} "$C/registri/"
for n in sr1_k64_Lf4_s4 br1_k128_Lf4_s4 br6_k256_Lf4_s4; do
  jq '{fpga: [.vincolo]}' "risultati/rimisura/$n.json" > "$C/registri/risultati/vincolo-$n-gruppo-n4.json"
done
python3 -I -B "$C/registri/vivado/frequenza.py" | sed -n '/CON i vincoli/,$p'
