#!/bin/bash
# Conti della prova mirata del 22/12/2026 (docs/rtl-fpga/n5-clock/PROVA-MIRATA.md) dagli esiti salvati in esiti/
# (pm_<corsa>.jsonl.xz; corse fatte con prova_mirata.py, seme 1) e dai conteggi di conta_firmem.py.
# Convertitori: nuovo = ramo claude/agenti 7065644b; vecchio = c4d21662 (prima delle correzioni della revisione unica);
# fix = 7065644b + la prima parte della correzione preparata (giro 1); fix3 = con la correzione del giro 3; fix4 = con la
# correzione finale (giro 4,
# patch docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch, non nel ramo).
# Uso (dalla cartella fuzz): bash risultato_prova_mirata.sh > risultato_prova_mirata.txt
set -u
cd "$(dirname "$0")"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
for x in esiti/pm_*.jsonl.xz; do
  n=$(basename "$x" .jsonl.xz); n=${n#pm_}
  mkdir -p "$T/$n"; xz -dc "$x" > "$T/$n/esiti.jsonl"
done
echo "# Prova mirata del 22/12/2026: conti (MISURATO; programma analisi_mirata.py)"
echo
echo "##### Punto 1: famiglie mem e firmem"
python3 -I analisi_mirata.py nuovo_mem="$T/nuovo_mem" fix_mem="$T/fix_mem" nuovo_fm="$T/nuovo_fm" fix_fm="$T/fix_fm" \
  --confronta nuovo_mem fix_mem --confronta nuovo_fm fix_fm
echo
echo "# conta_firmem.py (memoria tenuta intera da circt-verilog nei casi accettati del convertitore di oggi)"
cat esiti/pm_conta_firmem.txt
echo
echo "##### Punto 2: famiglie vicine, bersaglio e bersaglio2"
python3 -I analisi_mirata.py nuovo_vic="$T/nuovo_vic" vecchio_vic="$T/vecchio_vic" fix_vic="$T/fix_vic" \
  nuovo_ber="$T/nuovo_ber" vecchio_ber="$T/vecchio_ber" fix_ber="$T/fix_ber" \
  nuovo_b2="$T/nuovo_b2" fix_b2="$T/fix_b2" \
  --confronta vecchio_vic nuovo_vic --confronta nuovo_vic fix_vic \
  --confronta vecchio_ber nuovo_ber --confronta nuovo_ber fix_ber --confronta nuovo_b2 fix_b2
echo
echo "##### Corse rifatte con la correzione del giro 3 della revisione (esiti fix3_*)"
python3 -I analisi_mirata.py fix_b2="$T/fix_b2" fix3_b2="$T/fix3_b2" fix_mem="$T/fix_mem" fix3_mem="$T/fix3_mem" \
  fix_vic="$T/fix_vic" fix3_vic="$T/fix3_vic" \
  --confronta fix_b2 fix3_b2 --confronta fix_mem fix3_mem --confronta fix_vic fix3_vic
echo
echo "##### Corse rifatte con la correzione finale (giro 4 della revisione; esiti fix4_*)"
python3 -I analisi_mirata.py fix3_b2="$T/fix3_b2" fix4_b2="$T/fix4_b2" fix3_mem="$T/fix3_mem" fix4_mem="$T/fix4_mem" \
  fix3_vic="$T/fix3_vic" fix4_vic="$T/fix4_vic" \
  --confronta fix3_b2 fix4_b2 --confronta fix3_mem fix4_mem --confronta fix3_vic fix4_vic
