#!/bin/bash
# G1, prova delle porte alla vecchia maniera, degli intervalli e del valore al tempo 1 (revisori del giro 2) sul chip di
# prova chip/vecchio.v: rtl = chip in Verilator; gus = guscio generato (intervalli letti dal sorgente); intervalli =
# guscio dello stesso FNX-IR con --nessun-segno (intervalli [w-1:0], il guscio di prima): rtl e gus devono dare la
# stessa traccia (banco/tb_vecchio.sv: uscite e bit letti con il nome gerarchico, anche al tempo 1 prima del primo
# fronte); intervalli deve dare una traccia diversa, se no il banco non vede gli intervalli.
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/prova_vecchio.txt.
# Uso: bash prova_vecchio.sh LAVORO [CICLI]
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
CICLI=${2:-3000}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
J=$(nproc)
"$PY" -I "$QUI/genera.py" --top vecchio --verilog "$QUI/chip/vecchio.v" -o "$LAV/gen" > "$LAV/genera.log" 2>&1 \
  || { cat "$LAV/genera.log"; exit 1; }
"$PY" -I "$QUI/genera.py" --top vecchio --fnx "$LAV/gen/vecchio.fnx" --nessun-segno -o "$LAV/gen-intervalli" \
  > "$LAV/genera-intervalli.log" 2>&1 || { cat "$LAV/genera-intervalli.log"; exit 1; }
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J --x-initial 0 --x-assign 0 --top-module tb"
gus() { echo "$LAV/$1/guscio_vecchio.sv $LAV/$1/guscio_vecchio.cpp $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI
     -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"; }
esito=0
for v in rtl gus intervalli; do
  case $v in
    rtl) C="$QUI/chip/vecchio.v";;
    gus) C=$(gus gen);;
    intervalli) C=$(gus gen-intervalli);;
  esac
  # shellcheck disable=SC2086
  $VL -Mdir "$LAV/obj-$v" "$QUI/banco/tb_vecchio.sv" $C > "$LAV/costruisci-$v.log" 2>&1 \
    || { echo "$v: costruzione fallita, $LAV/costruisci-$v.log"; exit 1; }
  "$LAV/obj-$v/Vtb" +CICLI="$CICLI" +TRACCIA="$LAV/traccia-$v.txt" > "$LAV/corsa-$v.log" 2>&1 || { echo "$v: corsa fallita"; esito=1; }
done
diversa() { cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-$1.txt" && echo "uguale" || echo "diversa, prima riga diversa: $(diff "$LAV/traccia-rtl.txt" "$LAV/traccia-$1.txt" | sed -n 2p | cut -c1-60)"; }
{
  echo "chip vecchio, $CICLI cicli: $(grep intervalli "$LAV/gen/guscio_vecchio.txt")"
  echo "rtl: $(wc -l < "$LAV/traccia-rtl.txt") righe, sha256 $(sha256sum "$LAV/traccia-rtl.txt" | cut -c1-16); tempo 1: $(head -1 "$LAV/traccia-rtl.txt")"
  for v in gus intervalli; do echo "$v: traccia $(diversa $v)"; done
} | tee "$LAV/prova_vecchio.txt"
[ "$(wc -l < "$LAV/traccia-rtl.txt")" -gt "$CICLI" ] || esito=1
head -1 "$LAV/traccia-rtl.txt" | grep -q '^t1 5a 81 3c ' || esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-gus.txt" || esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-intervalli.txt" && esito=1
echo "esito: $esito" | tee -a "$LAV/prova_vecchio.txt"
exit $esito
