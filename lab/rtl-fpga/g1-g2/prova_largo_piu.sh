#!/bin/bash
# G1, altre prove sul chip di prova chip/largo.v:
#   due istanze (banco/tb_largo2.sv): chip in Verilator contro guscio generato, stessa traccia (ogni istanza ha il suo
#   modello del motore);
#   programma diviso su 2 FPGA (genera.py --F 2): stessa traccia del chip in Verilator con banco/tb_largo.sv;
#   file .fnxm sbagliato: il guscio di F = 1 con +FNXM_largo= il file di F = 2 si deve fermare (sha256 diverso) con
#   uscita diversa da 0 e il messaggio "non è il file .fnxm".
# Esce con 1 se una di queste cose non è vera. Scrive LAVORO/prova_largo_piu.txt.
# Uso: bash prova_largo_piu.sh LAVORO [CICLI]
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
CICLI=${2:-3000}
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
PY=${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
J=$(nproc)
for F in 1 2; do
  "$PY" -I "$QUI/genera.py" --top largo --verilog "$QUI/chip/largo.v" -o "$LAV/gen$F" --senza comb --F $F \
    > "$LAV/genera$F.log" 2>&1 || { cat "$LAV/genera$F.log"; exit 1; }
done
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J --x-initial 0 --x-assign 0 --top-module tb"
gus() { echo "$LAV/gen$1/guscio_largo.sv $LAV/gen$1/guscio_largo.cpp $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI
     -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"; }
costruisci() {   # costruisci NOME BANCO FILE...
  local v=$1 b=$2; shift 2
  # shellcheck disable=SC2068
  $VL -Mdir "$LAV/obj-$v" "$QUI/banco/$b" $@ > "$LAV/costruisci-$v.log" 2>&1 || { echo "$v: costruzione fallita"; exit 1; }
}
costruisci rtl2 tb_largo2.sv "$QUI/chip/largo.v"
costruisci gus2 tb_largo2.sv $(gus 1)
costruisci rtl tb_largo.sv "$QUI/chip/largo.v"
costruisci gusF2 tb_largo.sv $(gus 2)
costruisci gusF1 tb_largo.sv $(gus 1)
e=0
for v in rtl2 gus2 rtl gusF2; do
  "$LAV/obj-$v/Vtb" +CICLI="$CICLI" +TRACCIA="$LAV/traccia-$v.txt" > "$LAV/corsa-$v.log" 2>&1 || { echo "$v: corsa fallita"; e=1; }
done
"$LAV/obj-gusF1/Vtb" +CICLI=10 +TRACCIA="$LAV/traccia-sbagliato.txt" +FNXM_largo="$LAV/gen2/largo.fnxm" > "$LAV/corsa-sbagliato.log" 2>&1
rc_sb=$?
{
  echo "due istanze, $CICLI cicli: traccia del guscio $(cmp -s "$LAV/traccia-rtl2.txt" "$LAV/traccia-gus2.txt" && echo "uguale a" || echo "DIVERSA da") quella del chip ($(wc -l < "$LAV/traccia-rtl2.txt") righe); $(grep -h 'guscio largo' "$LAV/corsa-gus2.log" | tr '\n' ' ')"
  echo "programma su 2 FPGA ($(head -1 "$LAV/gen2/guscio_largo.txt")), $CICLI cicli: traccia $(cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-gusF2.txt" && echo "uguale a" || echo "DIVERSA da") quella del chip"
  echo "file .fnxm sbagliato: uscita $rc_sb, $(grep -o 'non è il file .fnxm[^(]*' "$LAV/corsa-sbagliato.log" | head -1)"
} | tee "$LAV/prova_largo_piu.txt"
cmp -s "$LAV/traccia-rtl2.txt" "$LAV/traccia-gus2.txt" || e=1
cmp -s "$LAV/traccia-rtl.txt" "$LAV/traccia-gusF2.txt" || e=1
[ "$(wc -l < "$LAV/traccia-rtl2.txt")" -ge "$CICLI" ] || e=1
[ $rc_sb -ne 0 ] && grep -q "non è il file .fnxm" "$LAV/corsa-sbagliato.log" || e=1
echo "esito: $e" | tee -a "$LAV/prova_largo_piu.txt"
exit $e
