#!/bin/bash
# S8k: elabora, converte e confronta con Verilator Rocket con N core grandi, ogni passo sotto il tetto di memoria.
# Uso: misura_core.sh N [cicli]   (risultati in $LAVORO/N/, riassunto su stdout)
set -uo pipefail
N=$1; CICLI=${2:-300}
QUI=$(cd "$(dirname "$0")" && pwd)
S=${FNX_STRUMENTI:-/home/claude/strumenti}
LAVORO=${LAVORO:-/tmp/misura_core}
TETTO=${TETTO:-10.7}
J=$S/jdk17/jdk-17.0.13+11/bin/java
A=$S/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar
D=$LAVORO/$N; rm -f "$D"/elabora*.log "$D"/gc-*.log; mkdir -p "$D/el"  # niente log di prove vecchie
export PATH=$S/src-dtc/dtc:$PATH LD_LIBRARY_PATH=$S/inst/lib FNX_CORE=$N FNX_BOOTROM=$S/src-rocket/rom-prova64/rom.img
M="python3 $QUI/misura_albero.py --tetto $TETTO"
elabora() {
  rm -rf "$D/el"; mkdir -p "$D/el"
  (cd $S/src-rocket/rc && $M $J -Xmx$1 -Xlog:gc:file=$D/gc-$1.log -cp $A:$S/src-rocket/fnx-classi \
    freechips.rocketchip.diplomacy.Main --dir $D/el --top fenvix.FnxRocketTop --config fenvix.FnxMultiProvaConfig)
}
echo "== N=$N elaborazione -Xmx8g"
elabora 8g > $D/elabora.log 2>&1; R=$?
tail -n 1 $D/elabora.log
if [ $R = 99 ]; then echo "== N=$N fermata dal tetto con 8g: si rifà con -Xmx4g"; elabora 4g > $D/elabora4.log 2>&1; R=$?; tail -n 1 $D/elabora4.log; fi
grep -q OutOfMemoryError $D/elabora*.log && echo "== N=$N OutOfMemoryError della JVM"
[ $R = 0 ] || { echo "== N=$N ELABORAZIONE FERMATA (uscita $R)"; exit $R; }
GC=$D/gc-8g.log; [ -f $D/elabora4.log ] && GC=$D/gc-4g.log  # solo il log dell'elaborazione riuscita
echo "heap vivo massimo dopo una GC: $(grep -o -- '->[0-9]*M' $GC | tr -d '>M-' | sort -n | tail -1) MB"
echo "== N=$N conversione"
$M python3 -I $QUI/../fnxir/converti.py firrtl $D/el/FnxRocketTop.fir --annotazioni $D/el/FnxRocketTop.anno.json \
  --ignora-annotazioni-sconosciute -o $D/rocket.fnx > $D/converti.log 2>&1; R=$?
grep -E "operazioni|MISURA_ALBERO|ERRORE" $D/converti.log | head -3
[ $R = 0 ] || { echo "== N=$N CONVERSIONE FERMATA (uscita $R)"; exit $R; }
echo "== N=$N confronto con Verilator, $CICLI cicli"
$M python3 -I $QUI/../prova_rocket.py --fir $D/el/FnxRocketTop.fir --anno $D/el/FnxRocketTop.anno.json \
  --cicli $CICLI --lavoro $D/prova > $D/prova.log 2>&1; R=$?
grep -E "PASSO|cicli confrontati|registri confrontati|bit-ciclo|mai confrontati|tempi|MISURA_ALBERO|Differenza|Errore|ERRORE" $D/prova.log | cut -c1-200 | tail -10
[ $R = 0 ] || { echo "== N=$N CONFRONTO FERMATO (uscita $R)"; exit $R; }
echo "== N=$N tutto sotto il tetto"
