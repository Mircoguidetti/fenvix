#!/bin/bash
# G1, prova dei valori X e Z e dei bit di avanzo sulle porte di ingresso (revisione gstack del giro 1, M2): costruisce
# prove/prova_x.cpp sul guscio generato di chip/largo.v e lo fa girare; poi lo rifà con due copie rotte di
# guscio_comune.cpp (in LAVORO, mai il file vero): senza `& ~b` (X e Z non scritti come 0) e senza la maschera della
# larghezza: tutte e due devono fallire, se no la prova non vede niente.
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/prova_x.txt.
# Uso: bash prova_x.sh LAVORO [CICLI]
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
CICLI=${2:-3000}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
ST=${FNX_STRUMENTI:-/home/claude/strumenti}
PY=$ST/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
"$PY" -I "$QUI/genera.py" --top largo --verilog "$QUI/chip/largo.v" -o "$LAV/gen" --senza comb > "$LAV/genera.log" 2>&1 \
  || { cat "$LAV/genera.log"; exit 1; }
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
riga='g->parole\[(size_t)j\] = (uint16_t)(a & ~b & mask);'
grep -q "$riga" "$QUI/guscio_comune.cpp" || { echo "riga della maschera non trovata in guscio_comune.cpp"; exit 1; }
sed "s/$riga/g->parole[(size_t)j] = (uint16_t)(a \& mask);/" "$QUI/guscio_comune.cpp" > "$LAV/comune-senza-x.cpp"
sed "s/$riga/g->parole[(size_t)j] = (uint16_t)(a \& ~b);/" "$QUI/guscio_comune.cpp" > "$LAV/comune-senza-maschera.cpp"
esito=0
for v in giusto senza-x senza-maschera; do
  [ $v = giusto ] && C=$QUI/guscio_comune.cpp || C=$LAV/comune-$v.cpp
  g++ -std=c++17 -O2 -Wall -I"$LAV/gen" -I"$QUI" -I"$ST/inst/share/verilator/include/vltstd" "$QUI/prove/prova_x.cpp" "$C" \
    "$QUI/nomi.cpp" -L"$LAV" -lmotore -Wl,-rpath,"$LAV" -o "$LAV/prova_x-$v" || { echo "$v: costruzione fallita"; exit 1; }
  "$LAV/prova_x-$v" "$LAV/gen/largo.fnxm" "$CICLI" > "$LAV/corsa-$v.log" 2>&1; r=$?
  echo "$v: uscita $r; $(head -2 "$LAV/corsa-$v.log" | tr '\n' ' ' | cut -c1-300)"
  if [ $v = giusto ]; then [ $r = 0 ] || esito=1; else [ $r != 0 ] || esito=1; fi
done > "$LAV/prova_x.txt"   # senza pipe: il ciclo non gira in una sotto-shell, così esito e exit valgono (revisore
cat "$LAV/prova_x.txt"      # esterno del giro 8); e servono le tre righe, le due copie rotte fallite
grep -q '^giusto: uscita 0;' "$LAV/prova_x.txt" && [ "$(grep -c '^senza-[a-z]*: uscita [1-9][0-9]*;' "$LAV/prova_x.txt")" -eq 2 ] \
  || esito=1
grep -h 'ingressi con X o Z' "$LAV/corsa-giusto.log" | tee -a "$LAV/prova_x.txt"
echo "esito: $esito" | tee -a "$LAV/prova_x.txt"
exit $esito
