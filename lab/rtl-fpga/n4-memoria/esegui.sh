#!/bin/bash
# N4 (O7, O8, O5): tutti i passi, in ordine, come sono stati fatti il 18/12/2026 (0 €, questa macchina, 4 core, 15 GB).
# Strumenti alle versioni fissate dagli script del repo, fuori dal repo (DEST predefinito /home/claude/strumenti).
# Nessun file del motore, del compilatore, dell'interprete o della fase 3 cambia: si usano da fuori.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); R=$QUI/..; S=${FNX_STRUMENTI:-/home/claude/strumenti}; T=${N4:-/tmp/n4}
PY=$S/venv/bin/python
# 0. strumenti (installa.sh, installa-rocket.sh, gemmini/installa-gemmini.sh)
bash $R/installa.sh && bash $R/installa-rocket.sh && bash $R/gemmini/installa-gemmini.sh
source $S/ambiente.sh
# 1. O7: Verilog di lr10 pubblicato da Parendi (non si compila niente, si legge)
mkdir -p $T/ext && [ -d $T/ext/demo ] || git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo $T/ext/demo
git -C $T/ext/demo checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037
V=$T/ext/demo/workloads/src/rocket/BigRocket10x10CoreMeshConfig
python3 -I $QUI/memorie_verilog.py $V --quante 15
bash $QUI/memorie_verilog.sh $V
# 2. FNX-IR del Rocket a 64 core (come rocket/misura_core.sh 64, passi "elaborazione" e "conversione", più la mappa delle istanze)
mkdir -p $T/c64/el
(cd $S/src-rocket/rc && PATH=$S/src-dtc/dtc:$PATH LD_LIBRARY_PATH=$S/inst/lib FNX_CORE=64 FNX_BOOTROM=$S/src-rocket/rom-prova64/rom.img \
  $S/jdk17/jdk-17.0.13+11/bin/java -Xmx8g -cp $S/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar:$S/src-rocket/fnx-classi \
  freechips.rocketchip.diplomacy.Main --dir $T/c64/el --top fenvix.FnxRocketTop --config fenvix.FnxMultiProvaConfig)
(cd $R/fase1/fnxir && python3 -I converti.py firrtl $T/c64/el/FnxRocketTop.fir --annotazioni $T/c64/el/FnxRocketTop.anno.json \
  --ignora-annotazioni-sconosciute --mappa-istanze $T/c64/rocket.ist.json -o $T/c64/rocket.fnx)
# 3. FNX-IR di Gemmini 16×16 + Rocket (FIRRTL già fatto da installa-gemmini.sh)
mkdir -p $T/gem
(cd $R/gemmini && python3 -I converti_gemmini.py firrtl $S/src-gemmini/gen-serie/p.fir --annotazioni $S/src-gemmini/gen-serie/p.anno.json \
  --ignora-annotazioni-sconosciute --mappa-istanze $T/gem/serie.ist.json -o $T/gem/serie.fnx)
# 4. compilazioni con il compilatore di oggi (le stesse corse dei risultati della fase 2: 64 core F 8 k 256, Gemmini k 80)
(ulimit -v 14000000; $PY -I $QUI/compila_e_misura.py $T/c64/rocket.fnx --F 8 --k 256 -o $QUI/risultati/c64-f8-k256)
$PY -I $QUI/compila_e_misura.py $T/gem/serie.fnx --F 1 --k 80 -o $QUI/risultati/gemmini16-k80
# 5. quota ripetuta (O5) e conti (O8, O5), ognuno in due modi: vedi i comandi in testa ai file di risultati/
