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
B=$T/ext/demo/workloads/src/chipyard-common/bench/mt-mm   # programma di prova del Makefile di Parendi (dump e hex)
O=$T/rifatti; mkdir -p $O   # le uscite rifatte vanno qui: si confrontano con risultati/ (diff senza le righe che iniziano con #;
#   in o7-lr10-awk.txt cambia anche la riga del percorso del dump, che dipende da $T: i numeri sono gli stessi)
N4_LISTA=$O/o7-lr10-lista.tsv python3 -I $QUI/memorie_verilog.py $V --quante 15 > $O/o7-lr10.txt
bash $QUI/memorie_verilog.sh $V $B/mt-mm_32.dump $B/mt-mm_32.hex > $O/o7-lr10-awk.txt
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
# 5. O5, quota in copie uguali, in due modi (risultati/o5-quota.txt e o5-quota-jq.txt)
C=$T/c64; G=$T/gem
$PY -I $QUI/quota_ripetuta.py $C/rocket.fnx $C/rocket.ist.json '/ldut/tile_prci_domain(_[0-9]+|)/' --scrivi-w $C/w.tsv > $O/o5-quota.txt
$PY -I $QUI/quota_ripetuta.py $G/serie.fnx $G/serie.ist.json '/mesh/mesh/mesh_[0-9]+_[0-9]+/' --scrivi-w $G/w.tsv >> $O/o5-quota.txt
$PY -I $QUI/quota_ripetuta.py $G/serie.fnx $G/serie.ist.json '/acc_scale_unit/activated_data_e_scaled_(?:muladder|in_to_rec_fn|rec_fn_to_in)(_[0-9]+|)/' >> $O/o5-quota.txt
$PY -I $QUI/quota_ripetuta.py $G/serie.fnx $G/serie.ist.json '(/mesh/mesh/mesh_[0-9]+_[0-9]+/|/acc_scale_unit/activated_data_e_scaled_)' >> $O/o5-quota.txt
# secondo modo: jq per le operazioni (quota_ripetuta.sh), jq + awk per le istruzioni (quota_w.sh, sull'elenco w.tsv scritto sopra)
{ bash $QUI/quota_ripetuta.sh $C/rocket.ist.json '^ldut/tile_prci_domain(_[0-9]+)?/'
  bash $QUI/quota_ripetuta.sh $G/serie.ist.json '/mesh/mesh/mesh_[0-9]+_[0-9]+(/|$)'
  bash $QUI/quota_ripetuta.sh $G/serie.ist.json '/acc_scale_unit/activated_data_e_scaled_(muladder|in_to_rec_fn|rec_fn_to_in)(_[0-9]+)?(/|$)' '(muladder|in_to_rec_fn|rec_fn_to_in)|/$'
  bash $QUI/quota_ripetuta.sh $G/serie.ist.json '(/mesh/mesh/mesh_[0-9]+_[0-9]+|/acc_scale_unit/activated_data_e_scaled_[a-z_0-9]+)(/|$)'
  echo "# istruzioni FNX-W"
  bash $QUI/quota_w.sh $C/w.tsv $C/rocket.ist.json '/ldut/tile_prci_domain(_[0-9]+)?/'
  bash $QUI/quota_w.sh $G/w.tsv $G/serie.ist.json '/mesh/mesh/mesh_[0-9]+_[0-9]+/'
  bash $QUI/quota_w.sh $G/w.tsv $G/serie.ist.json '/acc_scale_unit/activated_data_e_scaled_(muladder|in_to_rec_fn|rec_fn_to_in)(_[0-9]+)?/' '(muladder|in_to_rec_fn|rec_fn_to_in)'
  bash $QUI/quota_w.sh $G/w.tsv $G/serie.ist.json '(/mesh/mesh/mesh_[0-9]+_[0-9]+/|/acc_scale_unit/activated_data_e_scaled_)'
} > $O/o5-quota-jq.txt
# 6. O8 e O5, conti in due modi, con 4, 3 e 2 BRAM per core (risultati/o8-o5-conti.txt e o8-o5-conti-awk.txt)
P=$QUI/risultati
for b in 4 3 2; do
  $PY -I $QUI/conti_n4.py $P/c64-f8-k256 --s 0.9452 --G 2 --s 0.9452 --G 4 --s 0.9452 --G 8 --s 0.9583 --G 2 --s 0.9583 --G 4 --s 0.9583 --G 8 --bram $b
  $PY -I $QUI/conti_n4.py $P/gemmini16-k80 --s 0.2391 --G 32 --s 0.3851 --G 32 --s 0.4760 --G 8 --bram $b
done > $O/o8-o5-conti.txt
for b in 4 3 2; do
  awk -v W=32768 -v BR=$b -v S="0.9452 0.9452 0.9452 0.9583 0.9583 0.9583" -v G="2 4 8 2 4 8" -f $QUI/conti_n4.awk $P/c64-f8-k256.core.tsv $P/c64-f8-k256.memorie.tsv
  awk -v W=32768 -v BR=$b -v S="0.2391 0.3851 0.4760" -v G="32 32 8" -f $QUI/conti_n4.awk $P/gemmini16-k80.core.tsv $P/gemmini16-k80.memorie.tsv
done > $O/o8-o5-conti-awk.txt
# 7. due conti piccoli del documento (43,8 URAM di Gemmini; 8,8 memorie per core con memoria di lr10), in due modi
bash $QUI/conti_extra.sh > $O/conti-extra.txt
