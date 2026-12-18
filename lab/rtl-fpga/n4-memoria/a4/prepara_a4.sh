#!/bin/bash
# N4, prova A4: prepara le due cartelle della corsa in $A4 (predefinito /tmp/a4) dal Verilog di Parendi
# (clone di github.com/epfl-vlsc/parendi-paperspace-demo al commit 46cb8a77c078a2ff19369894f2f8b80c55cd0037, come
# esegui.sh passo 1):
#   s16384: lr10 com'è (banco di prova SIZE(16384) = 128 KiB);
#   s8192:  uguale, con SIZE(8192) = 64 KiB in SimTLRAM.sv r. 318 (l'unica riga che cambia).
# In tutte e due SimRAMLoadHex.sv è sostituito dalla copia con le misure (a4/SimRAMLoadHex.sv: stesso circuito, più
# le righe che contano accessi e scritture e stampano l'impronta alla fine).
# Uso: bash prepara_a4.sh; poi bash corsa_a4.sh s16384 e bash corsa_a4.sh s8192
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); A4=${A4:-/tmp/a4}; PD=${PARENDI:-/tmp/ext/parendi-paperspace-demo}
[ -d $PD ] || git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo $PD
git -C $PD checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037
P=$PD/workloads; V=$P/src/rocket/BigRocket10x10CoreMeshConfig
mkdir -p $A4; cp $P/common/VHarness.cpp $A4/
for v in s16384 s8192; do
  rm -rf $A4/$v; mkdir -p $A4/$v/src
  cp $V/*.sv $V/*.v $A4/$v/src/; cp $P/src/chipyard-common/Main.sv $A4/$v/src/Main.sv
  cp $QUI/SimRAMLoadHex.sv $A4/$v/src/SimRAMLoadHex.sv
done
sed -i 's/^    \.SIZE(16384),$/    .SIZE(8192),/' $A4/s8192/src/SimTLRAM.sv
diff $A4/s16384/src/SimTLRAM.sv $A4/s8192/src/SimTLRAM.sv || true   # deve mostrare solo la r. 318
