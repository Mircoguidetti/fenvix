#!/bin/bash
# K0 da zero, in una cartella nuova fuori dal ramo: copia dei file al commit fissato, PicoRV32, cocotb 2.0.1,
# costruzione, prove P1-P10, misura (rifatta una volta se le corse sono sparse), conti. Si ferma al primo errore.
# Uso: bash lab/rtl-fpga/installa.sh   poi   bash lab/rtl-fpga/cocotb-k0/rifai.sh CARTELLA_NUOVA [senza-misura]
# Le prove usano tutti i core per 4-5 minuti; la misura dura 15 minuti a serie e vuole la macchina libera.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
COMMIT=7e39d9e0
PROGRAMMA=924658ef9f2808830ca0c0b5378d15547c93b2cc52e7508752c1250b1c0f08d0
[ ! -e "$1" ] || { echo "$1 esiste già"; exit 1; }
mkdir -p "$1/fissato"; W=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"

RAMO=$(git -C "$QUI" rev-parse --show-toplevel)
git -C "$RAMO" archive "$COMMIT" lab/rtl-fpga/g0-u0 lab/rtl-fpga/fase1 lab/rtl-fpga/fase2 docs/rtl-fpga/contratti | tar x -C "$W/fissato"
"$FNX_STRUMENTI/venv/bin/python" -I "$W/fissato/lab/rtl-fpga/g0-u0/guscio/prepara_pico.py" "$W/lav"
echo "$PROGRAMMA  $W/lav/pico.fnxm" | sha256sum -c -

python3 -m venv "$W/venv"
"$W/venv/bin/pip" -q install --only-binary :all: cocotb==2.0.1 find_libpython==0.5.1
P=$W/venv/bin/python
"$P" "$QUI/k0.py" costruisci "$W/lav" "$W/fissato"
"$P" "$QUI/k0.py" prove "$W/lav"
{ date -u; grep -m1 'model name' /proc/cpuinfo; verilator --version; "$W/venv/bin/pip" freeze; "$P" --version; } > "$W/lav/macchina.txt"
[ "${2:-}" != senza-misura ] || exit 0
if "$P" "$QUI/k0.py" misura "$W/lav"; then :; else
  rc=$?; [ $rc -eq 3 ] || exit $rc
  echo "corse sparse: rifaccio la serie una volta"
  mv "$W/lav/misure.csv" "$W/lav/misure-prima.csv"
  "$P" "$QUI/k0.py" misura "$W/lav" || [ $? -eq 3 ]
fi
python3 -I "$QUI/analisi.py" "$W/lav/misure.csv" | tee "$W/lav/analisi.txt"
awk -f "$QUI/analisi.awk" "$W/lav/misure.csv" | tee "$W/lav/analisi_awk.txt"
