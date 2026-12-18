#!/bin/bash
# Luce giro 4: Rocket del Verilog pubblicato da Parendi -> FNX-IR, solo per misurare il calendario (nessuna simulazione).
# Uso: bash prepara_rocket.sh CONFIG CARTELLA   (es. SmallRocket1CoreBusConfig /tmp/sr1)
# 1. copia i sorgenti (repository epfl-vlsc/parendi-paperspace-demo, commit 46cb8a7, come n4-memoria/esegui.sh);
# 2. APPROSSIMAZIONE dichiarata: i pochi registri con reset asincrono (`posedge clock or posedge reset`, celle
#    AsyncResetReg di rocket-chip, reset preso da logica: il convertitore v0 e quello di N5 li rifiutano, S8c-bis)
#    diventano a reset sincrono. Il grafo cambia di un MUX per registro in quelle celle (sul Rocket piccolo: 3 file);
# 3. involucro FnxTop (involucro.py): un clock e un reset per tutti gli ingressi di clock/reset di DigitalTop;
# 4. plusarg_reader sostituito da plusarg_stub.v (uscita = DEFAULT);
# 5. conversione con converti_leggero.py (convertitore v0 usato da fuori, meno memoria), tetto 10,5 GB.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); CFG=$1; OUT=$2; S=${FNX_STRUMENTI:-/home/claude/strumenti}
DEMO=${DEMO:-/tmp/ext/demo}
[ -d $DEMO ] || git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo $DEMO
git -C $DEMO checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037
mkdir -p $OUT/src && rm -f $OUT/src/*
cp $DEMO/workloads/src/rocket/$CFG/*.sv $OUT/src/
cp $DEMO/workloads/src/rocket/$CFG/*top.mems.v $OUT/src/
n=$( (grep -l "posedge clock or posedge reset" $OUT/src/* || true) | wc -l)   # 0 file: grep esce con 1
sed -i 's/always @(posedge clock or posedge reset)/always @(posedge clock)/' $OUT/src/*
echo "file con reset asincrono resi sincroni: $n" > $OUT/prepara.txt
python3 -I $QUI/involucro.py $OUT/src/DigitalTop.sv > $OUT/src/fnx_top.sv
source $S/ambiente.sh
( ulimit -v 10500000; python3 -I $QUI/converti_leggero.py verilog --top FnxTop -DPRINTF_COND=0 -DSTOP_COND=0 \
  -DASSERT_VERBOSE_COND=0 $OUT/src/*.sv $QUI/plusarg_stub.v $OUT/src/*top.mems.v -o $OUT/dt.fnx )
sha256sum $OUT/dt.fnx >> $OUT/prepara.txt
