#!/bin/bash
# Rifà i casi minimi delle fermate del convertitore di N5 (prove-d6/COME.md): converti2.py usato da fuori, non cambiato.
# fpga_ram_varianti1-3.v mostravano l'errore di conteggio di memorie_tolte (lab/rtl-fpga/fase1/fnxir/converti.py r.
# 1497-1535 al commit 87351feb, r. 1587-1625 a d5f512aa): la stessa RAM passava con 1 e 2 larghezze, si fermava con 3.
# N5 l'ha corretto nel commit 47210950 (22/12): ora passa anche con 3 (3 memorie), ed è l'esito atteso qui. Gli
# errori di conteggio sono due: la sonda dà una voce dell'array per ogni variante (3 voci uguali) e ogni variante le
# conta tutte; e la riga `seq.firmem.read_port` conta come memoria (r. 1518 a 87351feb, r. 1608 a d5f512aa: `seq\.firmem\b`), quindi ogni memoria
# valeva 2 e con 2 varianti passava (revisori del giro 6).
# Uso: bash rifai.sh CARTELLA_DI_LAVORO   (scrive CARTELLA/riassunto.txt; esce con 1 se un esito non è quello atteso)
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
[ $# -ge 1 ] || { echo "uso: $0 CARTELLA_DI_LAVORO"; exit 1; }
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
S=${FNX_STRUMENTI:-/home/claude/strumenti}
source "$S/ambiente.sh"
export PATH=$S/venv/bin:$PATH
C=$QUI/../../../../n5-clock/fnxir2/converti2.py
e=0
# caso: file, top, uscita attesa, parola che deve esserci nell'ultima riga del log (D6, il nome della memoria, o il
# numero di memorie del riassunto quando passa, preceduto da un carattere che non è una cifra; `+` sta per uno spazio)
for caso in "filo filo 2 D6" "sotto cima 0 0+memorie" "v95 v95 2 D6" "v01 v01 0 0+memorie" \
            "fpga_ram_varianti1 cima 0 1+memorie" "fpga_ram_varianti2 cima 0 2+memorie" \
            "fpga_ram_varianti3 cima 0 3+memorie" "regfile_due_blocchi rf2 0 1+memorie"; do
  set -- $caso
  F=$QUI/$1.v; [ -f "$F" ] || F=$QUI/$1.sv
  python -I "$C" verilog "$F" --top "$2" --clock clk=2 -o "$LAV/$1.fnx2" > "$LAV/$1.log" 2>&1; r=$?
  if [ "$r" = "$3" ] && tail -1 "$LAV/$1.log" | grep -qE "(^|[^0-9A-Za-z_])${4//+/ }"; then ok=atteso; else ok="NON ATTESO (attesa uscita $3 con \"$4\")"; e=1; fi
  echo "$1 (top $2): uscita $r, $ok; $(tail -1 "$LAV/$1.log" | cut -c1-150)"
done | tee "$LAV/riassunto.txt"
grep -q "NON ATTESO" "$LAV/riassunto.txt" && e=1
echo "esito: $e" | tee -a "$LAV/riassunto.txt"
exit $e
