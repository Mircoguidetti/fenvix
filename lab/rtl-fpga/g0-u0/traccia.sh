#!/bin/bash
# G0, prova della traccia completa (revisioni del giro 3): chip in Verilator e chip dietro il guscio devono dare la
# stessa impronta `tutto` (tutti i bit delle 6 uscite a ogni ciclo, reset compreso, uvm-pico/tb_traccia.sv); il
# guscio `sottile` deve fallire, e il guscio `istr` (errore su un bit che il banco non legge) deve passare il controllo
# del banco ma dare un'altra impronta `tutto`. Varianti costruite da costruisci.sh: rtl-traccia gus-traccia
# sottile-traccia istr-traccia.
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/traccia.txt.
# Uso: bash traccia.sh LAVORO
set -uo pipefail
LAV=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
corri() { "$LAV/obj-$1/Vtb" +FIRMWARE="$LAV/firmware.hex" +FNXM="$LAV/pico.fnxm" > "$LAV/traccia-$1.log" 2>&1; }
corri rtl-traccia; r1=$?; corri gus-traccia; r2=$?; corri sottile-traccia; r3=$?; corri istr-traccia; r4=$?
a=$(grep -oE "tutto [0-9a-f]{16}" "$LAV/traccia-rtl-traccia.log" | cut -d' ' -f2)
b=$(grep -oE "tutto [0-9a-f]{16}" "$LAV/traccia-gus-traccia.log" | cut -d' ' -f2)
c=$(grep -oE "tutto [0-9a-f]{16}" "$LAV/traccia-istr-traccia.log" | cut -d' ' -f2)
{
  echo "rtl-traccia: uscita $r1, tutto ${a:-nessuna}"
  echo "gus-traccia: uscita $r2, tutto ${b:-nessuna}"
  echo "sottile-traccia: uscita $r3 (deve essere diversa da 0); $(grep -oE 'G0 base: ERRORE' "$LAV/traccia-sottile-traccia.log" | head -1)"
  echo "istr-traccia: uscita $r4, $(grep -oE 'G0 base: OK' "$LAV/traccia-istr-traccia.log" | head -1), tutto ${c:-nessuna} (deve essere diversa da quella del chip)"
} | tee "$LAV/traccia.txt"
[ $r1 -eq 0 ] && [ $r2 -eq 0 ] && [ -n "$a" ] && [ "$a" = "$b" ] && [ $r3 -ne 0 ] && grep -q "G0 base: ERRORE" "$LAV/traccia-sottile-traccia.log" \
  && [ $r4 -eq 0 ] && grep -q "G0 base: OK" "$LAV/traccia-istr-traccia.log" && [ -n "$c" ] && [ "$c" != "$a" ]
