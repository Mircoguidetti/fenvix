#!/bin/bash
# lr10-fnxir: pezzi_lr10.py dà gli stessi VCPL di compila_fpga.py intero (misura_lr10.py --k)? Uso: bash prova_pezzi.sh FNX DIV.pkl K
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY="$FNX_STRUMENTI/venv/bin/python -I"; T=$(mktemp -d)
$PY "$QUI/misura_lr10.py" "$1" --divisione "$2" --uscita "$T/intero.txt" --k "$3" > /dev/null &
i=$!
$PY "$QUI/pezzi_lr10.py" prepara "$1" "$2" "$T/pezzi"
for p in 0 1 2 3 4 5 6 7; do echo $p; done | xargs -P 2 -I{} $PY "$QUI/pezzi_lr10.py" compila "$T/pezzi" {} "$3" > "$T/pezzi.log"
wait $i
$PY "$QUI/pezzi_lr10.py" riassumi "$T/pezzi" "$3" "$T/intero.txt" "$T/pezzi.txt" > /dev/null
e=0
for c in vcpl vcpl_senza_sposta vcpl_fpga istruzioni istruzioni_core_piu_pieno compilazione_fermata; do
  a=$(grep "^$c " "$T/intero.txt" || true); b=$(grep "^$c " "$T/pezzi.txt" || true)
  if [ "$a" = "$b" ]; then echo "uguale: ${a:-$c assente in tutti e due}"; else echo "DIVERSO: intero [$a] pezzi [$b]"; e=1; fi
done
exit $e
