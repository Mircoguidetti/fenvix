#!/bin/bash
# Punto aperto del giro 1 (revisione gstack, rilievo ALTO 1): il banco UVM fa più lavoro quando il chip è dietro il
# guscio, o fa lo stesso lavoro ma con più miss della cache (contesa con il modello C++ del motore)?
# Fa girare le 6 varianti con N copie sotto cachegrind per C cicli (+FERMA, tb_uvm_N.sv e tb_base_N.sv di genera.py)
# con una cache simulata come quella di un core di questa macchina (L1d 48 KiB, L2 2 MiB per core, lscpu) e scrive i
# conteggi in LAVORO/nN/profilo-C/. Due lunghezze (per esempio 10000 e 20000) tolgono l'avvio di UVM dai conti. I numeri di cachegrind non dipendono dal rumore della macchina: le corse vanno anche
# insieme (4 alla volta).
# Uso: bash profilo.sh LAVORO N [CICLI=10000]   (varianti già costruite con costruisci_agenti.sh dal genera.py con FERMA)
set -euo pipefail
LAV=$(cd "$1" && pwd); N=$2; C=${3:-10000}
D=$LAV/n$N; O=$D/profilo-$C
mkdir -p "$O"
printf '%s\n' rtl-base rtl-uvm17 rtl-uvm20 gus-base gus-uvm17 gus-uvm20 | xargs -P 4 -I{} sh -c \
  "valgrind --tool=cachegrind --cache-sim=yes --I1=32768,8,64 --D1=49152,12,64 --LL=2097152,16,64 \
   --cachegrind-out-file=$O/{}.out $D/obj-{}/Vtb +FIRMWARE=$LAV/firmware.hex +FNXM=$D/multi.fnxm +FERMA=$C > $O/{}.log 2>&1"
for v in rtl-base rtl-uvm17 rtl-uvm20 gus-base gus-uvm17 gus-uvm20; do
  grep -q "FERMA: chiuso a $C cicli" "$O/$v.log" || { echo "$v: non si è fermata a $C cicli"; exit 1; }
done
echo "profili in $O"
