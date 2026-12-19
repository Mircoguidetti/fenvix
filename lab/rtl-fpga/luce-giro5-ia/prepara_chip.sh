#!/bin/bash
# Luce giro 5: da un FIRRTL già passato da gemmini/prepara_fir.py ai due simulatori da confrontare, con gli strumenti
# del repo usati da fuori e le stesse opzioni del giro 4 (docs/rtl-fpga/luce-giro4/RISULTATO.md §5):
#   1. FNX-IR con gemmini/converti_gemmini.py (senza mappa delle istanze, come il giro 4)
#   2. lotti con luce-giro4/lotti_grandi/genera_lotti_pezzi.py e fai.sh (B dato), banco banco_lotti_rocket.cpp
#   3. Verilog con firtool (stesse opzioni di n4-memoria/generati/LEGGIMI.md) e Verilator 5.054 -O3, -DSYNTHESIS,
#      --x-assign 0 --x-initial 0, C++ -O3 -march=native, banco banco_vl_rocket.cpp (come luce-giro3/lotti/prova_multi.sh)
# Tempi e memoria di ogni passo in CARTELLA/tempi.txt (tempo.py). Uso: bash prepara_chip.sh FIR ANNO CARTELLA [B] [PROCESSI]
set -euo pipefail
FIR=$1; ANNO=$2; C=$(realpath -m "$3"); B=${4:-8}; P=${5:-2}
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")" && pwd)
R=$QUI/..
LG=$R/luce-giro4/lotti_grandi
source "$DEST/ambiente.sh"
mkdir -p "$C"
T="$C/tempi.txt"
passo() { local nome=$1; shift; python3 -I "$QUI/tempo.py" "$T" "$nome" "$@"; }
if [ ! -f "$C/chip.fnx" ]; then
  passo converti python3 -I "$R/gemmini/converti_gemmini.py" firrtl "$FIR" --annotazioni "$ANNO" \
    --ignora-annotazioni-sconosciute -o "$C/chip.fnx"
fi
sha256sum "$C/chip.fnx" > "$C/chip.fnx.sha256"
if [ ! -x "$C/lotti/lotti_b$B" ]; then
  [ -f "$C/lotti/lotti.h" ] || passo genera_lotti python3 -I "$LG/genera_lotti_pezzi.py" "$C/chip.fnx" "$C/lotti"
  cp "$LG/banco_lotti_rocket.cpp" "$C/lotti/banco.cpp"
  (cd "$C/lotti" && passo "g++ lotti B=$B" bash "$LG/fai.sh" "$B" "$P")
fi
if [ ! -x "$C/vl/vl" ]; then
  [ -f "$C/chip.sv" ] || passo firtool firtool "$FIR" --annotation-file "$ANNO" --disable-annotation-unknown \
    --lowering-options=disallowPackedArrays -o "$C/chip.sv"
  passo verilator verilator --cc --exe -O3 --x-assign 0 --x-initial 0 --no-timing -Wno-fatal -Wno-lint -Wno-style \
    -DSYNTHESIS --top-module FnxRocketTop --Mdir "$C/vl" "$LG/banco_vl_rocket.cpp" "$C/chip.sv" -o vl > "$C/vl_build.log" 2>&1
  passo "g++ verilator" make -j "$P" -C "$C/vl" -f VFnxRocketTop.mk OPT_FAST="-O3 -march=native" \
    OPT_SLOW="-O3 -march=native" OPT_GLOBAL="-O3 -march=native" >> "$C/vl_build.log" 2>&1
fi
echo "# size (testo, dati, bss) dei due eseguibili" > "$C/dimensioni.txt"
size "$C/vl/vl" "$C/lotti/lotti_b$B" >> "$C/dimensioni.txt"
cat "$T" "$C/dimensioni.txt"
