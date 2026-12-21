#!/bin/bash
# Parole strette: prepara un chip a N tile per le prove e le misure, con gli strumenti del repo usati da fuori.
#   1. FNX-IR e mappa delle istanze dal FIRRTL già nel repo (generati/NgM.fir.xz), con gemmini/converti_gemmini.py
#   2. lotti con il codice dei tile condiviso di oggi (tile/genera_tile.py), riferimento: CARTELLA/tile
#   3. lotti a parole strette (strette/genera_strette.py): CARTELLA/strette
#   4. Verilog (firtool, opzioni di prepara_chip.sh) e Verilator con vl_grande.sh (stessa ricetta per 4, 8 e 16 tile)
# Tempi e memoria in CARTELLA/tempi.txt (tempo.py), size in CARTELLA/dimensioni.txt.
# Uso: bash prepara.sh NOME CARTELLA [PROCESSI]     (NOME: 4g16, 8g16 o 16g16)
set -euo pipefail
N=$1; C=$(realpath -m "$2"); P=${3:-2}
DEST=${DEST:-/home/claude/strumenti}
QUI=$(cd "$(dirname "$0")" && pwd)
G5=$QUI/..
R=$G5/..
LG=$R/luce-giro4/lotti_grandi
source "$DEST/ambiente.sh"
mkdir -p "$C"
T="$C/tempi.txt"
passo() { local nome=$1; shift; python3 -I "$G5/tempo.py" "$T" "$nome" "$@"; }
[ -f "$C/chip.fir" ] || xz -dc "$G5/generati/$N.fir.xz" > "$C/chip.fir"
[ -f "$C/chip.anno.json" ] || xz -dc "$G5/generati/$N.anno.json.xz" > "$C/chip.anno.json"
if [ ! -f "$C/chip.fnx" ]; then
  passo converti python3 -I "$R/gemmini/converti_gemmini.py" firrtl "$C/chip.fir" --annotazioni "$C/chip.anno.json" \
    --ignora-annotazioni-sconosciute --mappa-istanze "$C/chip.ist.json" -o "$C/chip.fnx"
fi
sha256sum "$C/chip.fnx" > "$C/chip.fnx.sha256"
for tipo in tile strette; do
  if [ ! -x "$C/$tipo/lotti_b8" ]; then
    if [ "$tipo" = tile ]; then gen=$G5/tile/genera_tile.py; else gen=$QUI/genera_strette.py; fi
    [ -f "$C/$tipo/lotti.h" ] || passo "genera $tipo" python3 -I "$gen" "$C/chip.fnx" "$C/chip.ist.json" "$C/$tipo"
    (cd "$C/$tipo" && passo "g++ lotti $tipo B=8" bash "$LG/fai.sh" 8 "$P")
  fi
done
if [ ! -x "$C/vl3/vl" ]; then
  [ -f "$C/chip.sv" ] || passo firtool firtool "$C/chip.fir" --annotation-file "$C/chip.anno.json" \
    --disable-annotation-unknown --lowering-options=disallowPackedArrays -o "$C/chip.sv"
  bash "$G5/vl_grande.sh" "$C" "$P"
fi
{ echo "# size (testo, dati, bss)"; size "$C/vl3/vl" "$C/tile/lotti_b8" "$C/strette/lotti_b8"; } > "$C/dimensioni.txt"
cat "$T" "$C/dimensioni.txt"
