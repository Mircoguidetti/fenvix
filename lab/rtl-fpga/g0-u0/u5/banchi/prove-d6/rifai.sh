#!/bin/bash
# Rifà i casi minimi delle fermate del convertitore di N5 (prove-d6/COME.md): converti2.py usato da fuori, non cambiato.
# Per chi lavora su N5: fpga_ram_varianti1-3.v mostrano l'errore di conteggio di memorie_tolte
# (lab/rtl-fpga/fase1/fnxir/converti.py r. 1497-1535): la stessa RAM passa con 1 e 2 larghezze, si ferma con 3.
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
for caso in "filo filo 2" "sotto cima 0" "v95 v95 2" "v01 v01 0" "fpga_ram_varianti1 cima 0" "fpga_ram_varianti2 cima 0" \
            "fpga_ram_varianti3 cima 2"; do
  set -- $caso
  python -I "$C" verilog "$QUI/$1.v" --top "$2" --clock clk=2 -o "$LAV/$1.fnx2" > "$LAV/$1.log" 2>&1; r=$?
  [ "$r" = "$3" ] && ok=atteso || { ok="NON ATTESO (atteso $3)"; e=1; }
  echo "$1 (top $2): uscita $r, $ok; $(tail -1 "$LAV/$1.log" | cut -c1-150)"
done | tee "$LAV/riassunto.txt"
grep -q "NON ATTESO" "$LAV/riassunto.txt" && e=1
echo "esito: $e" | tee -a "$LAV/riassunto.txt"
exit $e
