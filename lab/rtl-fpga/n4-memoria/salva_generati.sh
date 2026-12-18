#!/bin/bash
# N4: salva in generati/ il FIRRTL e il Verilog dei due chip rifatti da esegui.sh (Rocket a 64 core e Gemmini 16×16 +
# Rocket), compressi, con le impronte sha256 dei file non compressi. Così le altre sessioni li usano senza mill/Maven.
# Verilog: firtool con le stesse opzioni del convertitore e dei banchi Verilator (fase1/fnxir/converti.py, comando_firtool):
#   --annotation-file X.anno.json --disable-annotation-unknown --lowering-options=disallowPackedArrays
# Uso: bash salva_generati.sh   (dopo esegui.sh passi 0-3; FNX_STRUMENTI e N4 come in esegui.sh)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; T=${N4:-/tmp/n4}
source $S/ambiente.sh
O=$QUI/generati; L=$T/generati; mkdir -p $O $L
R=$T/c64/el; G=$S/src-gemmini/gen-serie
cp $R/FnxRocketTop.fir $L/rocket64.fir; cp $R/FnxRocketTop.anno.json $L/rocket64.anno.json
cp $G/p.fir $L/gemmini16.fir; cp $G/p.anno.json $L/gemmini16.anno.json
for n in rocket64 gemmini16; do
  firtool $L/$n.fir --annotation-file $L/$n.anno.json --disable-annotation-unknown \
    --lowering-options=disallowPackedArrays -o $L/$n.sv
done
(cd $L && sha256sum rocket64.fir rocket64.anno.json rocket64.sv gemmini16.fir gemmini16.anno.json gemmini16.sv) > $O/SHA256SUMS
for f in rocket64.fir rocket64.anno.json rocket64.sv gemmini16.fir gemmini16.anno.json gemmini16.sv; do
  xz -9 -T4 -c $L/$f > $O/$f.xz
done
firtool --version | grep -i circt > $O/versione-firtool.txt
ls -l $O
