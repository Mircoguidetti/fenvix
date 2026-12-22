#!/bin/bash
# G1, prova del segno delle porte e delle uscite costanti (revisione gstack del giro 1, A1; revisore esterno, M3) sul
# chip di prova chip/segno.v: rtl = chip in Verilator; gus = guscio generato (segno letto dal sorgente con Verilator
# --json-only); nosegno = guscio generato dallo stesso FNX-IR con --nessun-segno (porte senza segno, cioè il guscio di
# prima della correzione). rtl e gus devono dare la stessa traccia (banco/tb_segno.sv collega le uscite a fili più
# larghi: il valore arriva esteso con il segno della porta); nosegno deve dare una traccia diversa, se no il banco non
# vede il segno. Controlla anche che `k` sia nel guscio un'uscita costante (valore nella dichiarazione e controllo a ogni fronte), non un registro, e che la porta
# `g` (il nome del chandle del guscio di prima) vada. Infine (revisione gstack del giro 1, M1) un chip scritto a mano
# nel FNX-IR con il nome del registro di uscita pieno di caratteri speciali (`"`, `\`, `?`, un byte di controllo),
# generato in una cartella con spazio e virgolette: il guscio si deve costruire e dare q = d del ciclo prima
# (banco/tb_strano.sv). E un chip scritto a mano con due registri `a.b` e `a/b` su due uscite (banco/tb_amb.sv): il
# guscio cerca i nomi esatti, quindi si deve aprire e dare tutte e due le uscite giuste (revisione gstack del giro 2).
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/prova_segno.txt.
# Uso: bash prova_segno.sh LAVORO [CICLI]
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
CICLI=${2:-5000}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
J=$(nproc)
"$PY" -I "$QUI/genera.py" --top segno --verilog "$QUI/chip/segno.v" -o "$LAV/gen" > "$LAV/genera.log" 2>&1 \
  || { cat "$LAV/genera.log"; exit 1; }
"$PY" -I "$QUI/genera.py" --top segno --fnx "$LAV/gen/segno.fnx" --nessun-segno -o "$LAV/gen-nosegno" \
  > "$LAV/genera-nosegno.log" 2>&1 || { cat "$LAV/genera-nosegno.log"; exit 1; }
# con il solo --fnx e senza --nessun-segno il generatore si deve fermare (il segno non si conosce)
"$PY" -I "$QUI/genera.py" --top segno --fnx "$LAV/gen/segno.fnx" -o "$LAV/gen-no" > "$LAV/genera-no.log" 2>&1 \
  && { echo "genera.py con il solo --fnx non si è fermato"; exit 1; }
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J --x-initial 0 --x-assign 0 --top-module tb"
gus() { echo "$LAV/$1/guscio_segno.sv $LAV/$1/guscio_segno.cpp $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI
     -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"; }
esito=0
for v in rtl gus nosegno; do
  case $v in
    rtl) C="$QUI/chip/segno.v";;
    gus) C=$(gus gen);;
    nosegno) C=$(gus gen-nosegno);;
  esac
  # shellcheck disable=SC2086
  $VL -Mdir "$LAV/obj-$v" "$QUI/banco/tb_segno.sv" $C > "$LAV/costruisci-$v.log" 2>&1 \
    || { echo "$v: costruzione fallita, $LAV/costruisci-$v.log"; exit 1; }
  "$LAV/obj-$v/Vtb" +CICLI="$CICLI" +TRACCIA="$LAV/traccia-$v.txt" > "$LAV/corsa-$v.log" 2>&1 || { echo "$v: corsa fallita"; esito=1; }
done
# chip con nomi strani in una cartella con spazio e virgolette
ST="$LAV/cartella \"strana\""
mkdir -p "$ST"
printf 'fnxir 0\nmodulo strano\nclock clk\nin %%0 d 8\nreg %%1 a"b\\c?\001 8 0\nnext %%1 %%0\nout q %%1\n' > "$ST/strano.fnx"
"$PY" -I "$QUI/genera.py" --top strano --fnx "$ST/strano.fnx" --nessun-segno -o "$ST/gen" > "$LAV/genera-strano.log" 2>&1 \
  || { cat "$LAV/genera-strano.log"; exit 1; }
# Verilator non accetta un file sorgente con le virgolette nel percorso (direttive `line): i due file generati si
# copiano in una cartella semplice, il .fnxm resta nella cartella strana (il suo percorso è scritto nel modulo)
mkdir -p "$LAV/strano-src"; cp "$ST/gen/guscio_strano.sv" "$ST/gen/guscio_strano.cpp" "$LAV/strano-src/"
# shellcheck disable=SC2086
$VL -Mdir "$LAV/obj-strano" "$QUI/banco/tb_strano.sv" "$LAV/strano-src/guscio_strano.sv" "$LAV/strano-src/guscio_strano.cpp" \
  $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore \
  -LDFLAGS -Wl,-rpath,$LAV > "$LAV/costruisci-strano.log" 2>&1 || { echo "strano: costruzione fallita"; esito=1; }
"$LAV/obj-strano/Vtb" > "$LAV/corsa-strano.log" 2>&1 || esito=1
# chip con due registri `a.b` e `a/b`
mkdir -p "$LAV/amb"
printf 'fnxir 0\nmodulo amb\nclock clk\nin %%0 d 8\nreg %%1 a.b 8 0\nreg %%2 a/b 8 0\n%%3 = const 8 #1\n%%4 = add 8 %%2 %%3\nnext %%1 %%0\nnext %%2 %%4\nout o %%1\nout p %%2\n' > "$LAV/amb/amb.fnx"
"$PY" -I "$QUI/genera.py" --top amb --fnx "$LAV/amb/amb.fnx" --nessun-segno -o "$LAV/amb/gen" > "$LAV/genera-amb.log" 2>&1 \
  || { cat "$LAV/genera-amb.log"; exit 1; }
# shellcheck disable=SC2086
$VL -Mdir "$LAV/obj-amb" "$QUI/banco/tb_amb.sv" "$LAV/amb/gen/guscio_amb.sv" "$LAV/amb/gen/guscio_amb.cpp" \
  $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore \
  -LDFLAGS -Wl,-rpath,$LAV > "$LAV/costruisci-amb.log" 2>&1 || { echo "amb: costruzione fallita"; esito=1; }
"$LAV/obj-amb/Vtb" > "$LAV/corsa-amb.log" 2>&1 || esito=1
diversa() { cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-$1.txt" && echo "uguale" || echo "diversa, prima riga diversa: $(diff "$LAV/traccia-rtl.txt" "$LAV/traccia-$1.txt" | sed -n 2p | cut -c1-60)"; }
costante=$(( $(grep -c "output reg signed \[15:0\] k = 16'hbeef" "$LAV/gen/guscio_segno.sv") + $(grep -c "if (k !== 16'hbeef)" "$LAV/gen/guscio_segno.sv") ))
{
  echo "chip segno, $CICLI cicli: $(grep 'porte signed' "$LAV/gen/guscio_segno.txt"); $(grep costanti "$LAV/gen/guscio_segno.txt")"
  echo "rtl: $(wc -l < "$LAV/traccia-rtl.txt") righe, sha256 $(sha256sum "$LAV/traccia-rtl.txt" | cut -c1-16); prima riga dopo il reset: $(sed -n 5p "$LAV/traccia-rtl.txt")"
  for v in gus nosegno; do echo "$v: traccia $(diversa $v)"; done
  echo "nomi strani: $(grep -m1 NOMI_OUT "$ST/gen/guscio_strano.cpp"); percorso nel modulo: $(grep -m1 -o 'fnx_file = .*;' "$ST/gen/guscio_strano.sv"); $(grep -h 'tb_strano' "$LAV/corsa-strano.log" | head -1)"
  echo "registri a.b e a/b: $(grep -h 'tb_amb\|guscio amb' "$LAV/corsa-amb.log" | head -2 | tr '\n' ' ')"
  echo "uscita k costante nel guscio (dichiarazione e controllo, attese 2 righe): $costante; solo --fnx senza --nessun-segno: $(tail -1 "$LAV/genera-no.log")"
} | tee "$LAV/prova_segno.txt"
[ "$(wc -l < "$LAV/traccia-rtl.txt")" -ge "$CICLI" ] || esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-gus.txt" || esito=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-nosegno.txt" && esito=1
[ "$costante" = 2 ] || esito=1
grep -q "tb_strano: 200 cicli, 0 errori" "$LAV/corsa-strano.log" || esito=1
grep -q "tb_amb: 200 cicli, 0 errori" "$LAV/corsa-amb.log" || esito=1
echo "esito: $esito" | tee -a "$LAV/prova_segno.txt"
exit $esito
