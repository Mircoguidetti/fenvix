#!/bin/bash
# Controesempi di Q5 trovati ai giri 3-8 dei revisori del codice N5 (kk, kl, qa, qe; fa, fi; g3, f10, g8; f1, e2, ee1, ee2; mx, me; k3): ogni file così com'è (niente
# variante r_o), conversione, e se il convertitore accetta, interprete FNX-IR contro Verilator (--timing, serve a qa e
# qe), 3 semi. CONV si può cambiare per provare un convertitore più vecchio.
# Uso (dalla radice del repo, dopo source $FNX_STRUMENTI/ambiente.sh): [CONV=.../converti.py] bash .../misura_q5_giro3.sh
set -u
C=$(cd "$(dirname "$0")" && pwd)
L=$(mktemp -d /tmp/n5_q5g3.XXXXXX)
CONV="${CONV:-$C/../../../fase1/fnxir/converti.py}"
[ -f "$CONV" ] || { echo "ERRORE: convertitore $CONV non trovato"; exit 1; }
errori=0
for f in kk kl qa qe fa fi g3 f10 g8 f1 e2 ee1 ee2 mx me k3; do
  python3 -I "$CONV" verilog "$C/$f.v" --top q -o "$L/$f.fnx" > "$L/$f.log" 2>&1
  cod=$?
  prima=$(head -1 "$L/$f.log")
  if [ $cod -eq 2 ] && [[ "$prima" == ERRORE:* ]] && grep -q "(Q5)" "$L/$f.log"; then
    echo "$f.v: FERMATO dal convertitore (Q5): $prima"; continue
  fi
  if [ $cod -ne 0 ] || [ ! -s "$L/$f.fnx" ]; then
    echo "$f.v: ERRORE del convertitore (uscita $cod): $(tail -1 "$L/$f.log")"; errori=1; continue
  fi
  verilator --cc --exe --build --timing -Wno-fatal -O2 --prefix Vq --Mdir "$L/o_$f" "$C/$f.v" "$C/banco_q.cpp" -o banco \
    >/dev/null 2>&1 || { echo "$f.v: ERRORE di Verilator"; errori=1; continue; }
  r=$(for s in 7 11 23; do python3 -I "$C/prova_q.py" "$L/o_$f/banco" "$L/$f.fnx" $s | grep -o "[0-9]*$"; done | paste -sd/)
  [[ "$r" =~ ^[0-9]+/[0-9]+/[0-9]+$ ]] || { echo "$f.v: ERRORE nella misura ($r)"; errori=1; continue; }
  echo "$f.v: ACCETTATO dal convertitore, differenze semi 7/11/23: $r"
done
[ $errori -eq 0 ] && rm -rf "$L"
exit $errori
