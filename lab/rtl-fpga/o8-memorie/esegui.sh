#!/bin/bash
# O8 (A1 e, per lr10, A3): tutti i passi come sono stati fatti il 22/12/2026 (0 €, questa macchina, 4 core, 15 GB).
# Nessun file del compilatore cambia. Il 64 core vuole circa 3 GB per processo, lr10 circa 5 GB: --proc è scelto per
# questo. Le corse in più processi danno gli stessi numeri: ogni configurazione è un processo pulito.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); R=$QUI/..; S=${FNX_STRUMENTI:-/home/claude/strumenti}; T=${O8:-/tmp/o8}; N=${N4:-/tmp/n4}
export FNX_STRUMENTI=$S FNX_KAHYPAR_INI=$S/dl/km1_kKaHyPar_sea20.ini LD_LIBRARY_PATH=$S/inst/lib
export PATH=$S/inst/bin:$S/circt/bin:$PATH
mkdir -p $T $N/gem $N/c64
# 0. strumenti (installa.sh) e un ambiente Python con kahypar 1.3.7 e numpy 2.2.6
bash $R/installa.sh
[ -d $S/venv-o8 ] || { python3 -m venv $S/venv-o8 && $S/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
PY="$S/venv-o8/bin/python -I"
# 1. gli stessi FNX-IR di N4: convertitore del commit 924dc4a9 (quello di oggi è cambiato) sui FIRRTL di n4-memoria/generati
FERMO=$T/924; [ -d $FERMO ] || { mkdir -p $FERMO; (cd "$(git -C $QUI rev-parse --show-toplevel)" && git archive 924dc4a9 lab/rtl-fpga docs/rtl-fpga/contratti) | tar x -C $FERMO; }
converti() {   # nome in generati, uscita, cartella e convertitore. Senza --mappa-istanze esce un altro FNX-IR (altro sha)
  for f in fir anno.json; do xz -dc $R/n4-memoria/generati/$1.$f.xz > $N/$1.$f; done
  (cd $FERMO/lab/rtl-fpga/$3 && python3 -I $4 firrtl $N/$1.fir --annotazioni $N/$1.anno.json --ignora-annotazioni-sconosciute \
    --mappa-istanze $N/$1.ist.json -o $2)
}
[ -e $N/gem/serie.fnx ] || converti gemmini16 $N/gem/serie.fnx gemmini converti_gemmini.py
[ -e $N/c64/rocket.fnx ] || converti rocket64 $N/c64/rocket.fnx fase1/fnxir converti.py
sha256sum -c - <<X
028ab908a756c89e6a2e1d0139e3d2ecf58d0ab200e5b0230267ff5c7e62ae5b  $N/gem/serie.fnx
8c776d27000c6f7c41d6004449f077219d2b34acb70796e9a5acfe30364957b7  $N/c64/rocket.fnx
X
cd $QUI
# 2. prove dello strumento
mkdir -p risultati; $PY prove.py > risultati/prove.txt
# 3. Gemmini (circa 35 s a corsa)
G="$PY misura.py $N/gem/serie.fnx --fronte $T/fg --o $T/r/gem --programmi $T/gemp --proc 3"
$G 80:oggi:1 $(for n in 0 2 4 8; do for s in 1 2 3 4 5 6 7 8; do echo 80:$n:$s; done; done)
$G $(for s in 1 2 3; do for c in 126:0 126:4 126:8 160:0 208:0 266:0 266:4 340:4 340:8 420:4 420:8 120:2; do echo $c:$s; done; done)
# 4. Rocket a 64 core su 8 FPGA (7-13 minuti a corsa)
C="$PY misura.py $N/c64/rocket.fnx --F 8 --fronte $T/f64 --o $T/r/c64 --programmi $T/c64p --proc 3"
$C 256:2:1 420:4:1 420:8:1 80:0:2 80:0:3 96:0:2 96:0:3 $(for s in 1 2 3; do for c in 256:0 256:4 256:8 126:0 126:4 126:8 \
  151:0 151:4 151:8 120:2 144:2 100:4 120:4; do echo $c:$s; done; done)
# 5. i programmi sono giusti: modello C++ contro interprete a ogni ciclo, e un guasto messo apposta (64 core: 10 GB, da solo)
$PY modello.py $N/gem/serie.fnx --cicli 400 $T/gemp/k80-N{0,2,4,8}-s1 > risultati/modello-gem.txt
$PY modello.py $N/gem/serie.fnx --cicli 400 --guasto $T/gemp/k80-N4-s1 >> risultati/modello-gem.txt
$PY modello.py $N/c64/rocket.fnx --anticipato $T/f64/anticipato.fnx --cicli 300 $T/c64p/{k256-N2,k256-N4,k256-N8,k126-N4,k151-N8}-s1 > risultati/modello-c64.txt
# 6. lr10 vero (A3): FNX-IR, divisione su 8 FPGA e pezzi con i programmi di lr10-fnxir, com'è; poi una FPGA alla volta
L=$R/lr10-fnxir; LR=$T/lr10; mkdir -p $LR
[ -e $LR/dt.fnx ] || bash $L/converti.sh BigRocket10x10CoreMeshConfig $LR      # sha 7a69877a... in lr10-fnxir/risultati
$PY $L/misura_lr10.py $LR/dt.fnx --divisione $LR/d.pkl --uscita $LR/divisione.txt
$PY $L/pezzi_lr10.py prepara $LR/dt.fnx $LR/d.pkl $LR/pezzi
# da 420 core in su servono 7-8 GB per processo: uno alla volta
X="$PY lr10.py $LR/pezzi --o $T/r/lr10"
$X --proc 2 1:320:0:1 4:331:4:1 7:320:0:1 7:320:4:1 $(for s in 1 2 3; do echo 7:266:0:$s; for c in 266:0 320:0 320:4 320:8; do echo 4:$c:$s; done; done)
$X --proc 1 7:420:8:1 7:504:4:1 4:504:8:1 $(for s in 1 2 3; do echo 7:420:4:$s; for c in 420:4 420:8 504:4; do echo 4:$c:$s; done; done)
# 6b. lr10 senza lo stato morto (lr10-fnxir/togli_morti.py), tutte le 8 FPGA; senza O8 a 266 e 320 core è già misurato lì (noti-lr10.tsv)
SM=$T/lr10sm; mkdir -p $SM
[ -e $SM/dt.fnx ] || $PY $L/togli_morti.py $LR/dt.fnx $SM/dt.fnx
$PY $L/misura_lr10.py $SM/dt.fnx --divisione $SM/d.pkl --uscita $SM/divisione.txt
$PY $L/pezzi_lr10.py prepara $SM/dt.fnx $SM/d.pkl $SM/pezzi
$PY lr10.py $SM/pezzi --o $T/r/lr10sm --proc 1 6:266:0:1 5:320:0:1 5:320:4:1 5:320:8:1 5:420:0:1 6:420:0:1 \
  $(for c in 331:4 400:2 420:4 504:4; do for p in 0 1 2 3 4 5 6 7; do echo $p:$c:1; done; done) \
  $(for c in 266:0 331:4 420:4; do for p in 5 6; do echo $p:$c:2 $p:$c:3; done; done)
$PY lr10.py $SM/pezzi --o $T/r/lr10sm --proc 1 $(for p in 0 1 2 3 4 6 7; do echo $p:331:0:1; done) $(for c in 420:0 400:2; do echo 5:$c:2 5:$c:3; done) $(for c in 331:0 331:2; do for s in 1 2 3; do echo 5:$c:$s; done; done) 5:420:8:1
$PY minimo.py $SM/pezzi > risultati/minimo-lr10sm.txt
# 7. conti in due modi
mkdir -p risultati && cp -r $T/r/* risultati/
$PY conti.py risultati > risultati/conti.txt
bash conti.sh risultati > risultati/conti-awk.txt
bash confronta.sh risultati
{ printf '#chip\tforma\tposti\tcore_max\tcore_min\txsend_max\n'; $PY usati.py c64 $T/c64p; $PY usati.py gem $T/gemp; } > risultati/usati.tsv
