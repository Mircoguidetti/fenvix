#!/bin/bash
# G1, prova del guscio generato sul chip di prova chip/largo.v (porte di 1-200 bit, memoria da 130 bit):
#   rtl     = chip in Verilator; gus = guscio generato + motore; rotto = guscio con il bit più alto dell'uscita più
#   larga invertito al Vcycle 5 (-DFNXG_ROTTO); ritardo = uscite un ciclo in ritardo (-DFNXG_RITARDO).
# rtl e gus devono dare la stessa traccia (banco/tb_largo.sv, tutte le uscite a registro a ogni ciclo); rotto e
# ritardo devono dare una traccia diversa. Verilator con --x-initial 0 --x-assign 0 (come il banco della fase 1), così
# la memoria del chip in Verilator parte a 0 come nel FNX-IR.
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/prova_largo.txt.
# Uso: bash prova_largo.sh LAVORO [CICLI]
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
CICLI=${2:-5000}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
J=$(nproc)
"$PY" -I "$QUI/genera.py" --top largo --verilog "$QUI/chip/largo.v" -o "$LAV/gen" --senza comb > "$LAV/genera.log" 2>&1 \
  || { cat "$LAV/genera.log"; exit 1; }
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J --x-initial 0 --x-assign 0 --top-module tb"
GUS="$LAV/gen/guscio_largo.sv $LAV/gen/guscio_largo.cpp $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI
     -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"
esito=0
for v in rtl gus rotto ritardo; do
  case $v in
    rtl) C="$QUI/chip/largo.v";;
    gus) C="$GUS";;
    rotto) C="$GUS -CFLAGS -DFNXG_ROTTO";;
    ritardo) C="$GUS -CFLAGS -DFNXG_RITARDO";;
  esac
  # shellcheck disable=SC2086
  $VL -Mdir "$LAV/obj-$v" "$QUI/banco/tb_largo.sv" $C > "$LAV/costruisci-$v.log" 2>&1 \
    || { echo "$v: costruzione fallita, $LAV/costruisci-$v.log"; exit 1; }
  "$LAV/obj-$v/Vtb" +CICLI="$CICLI" +TRACCIA="$LAV/traccia-$v.txt" > "$LAV/corsa-$v.log" 2>&1 || { echo "$v: corsa fallita"; esito=1; }
done
diversa() { cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-$1.txt" && echo "uguale" || echo "diversa, prima riga diversa: $(diff "$LAV/traccia-rtl.txt" "$LAV/traccia-$1.txt" | sed -n 2p | cut -c1-60)"; }
{
  echo "chip largo, $CICLI cicli: $(grep larghezze "$LAV/gen/guscio_largo.txt")"
  echo "rtl: $(wc -l < "$LAV/traccia-rtl.txt") righe, sha256 $(sha256sum "$LAV/traccia-rtl.txt" | cut -c1-16)"
  for v in gus rotto ritardo; do echo "$v: traccia $(diversa $v); $(grep -h "guscio largo" "$LAV/corsa-$v.log" | head -1)"; done
} | tee "$LAV/prova_largo.txt"
[ "$(wc -l < "$LAV/traccia-rtl.txt")" -ge "$CICLI" ] || esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-gus.txt" || esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-rotto.txt" && esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-ritardo.txt" && esito=1
echo "esito: $esito" | tee -a "$LAV/prova_largo.txt"
exit $esito
