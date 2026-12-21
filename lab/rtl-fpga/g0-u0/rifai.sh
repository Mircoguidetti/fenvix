#!/bin/bash
# G0 e U0 da zero, in una cartella nuova: scarica l'esempio Antmicro e UVM 2020.3.1 a commit fissi, prepara PicoRV32 e
# reg_dut nel motore, costruisce tutte le varianti, fa le prove (anche quelle rotte, che devono fallire), le misure
# (RIPETIZIONI volte), l'analisi in due modi, P0 e P1. Strumenti: lab/rtl-fpga/installa.sh già lanciato.
# Spazio: circa 8-11 GB nella cartella (i file precompilati di Verilator per le varianti con UVM).
# Uso: bash rifai.sh CARTELLA_NUOVA [RIPETIZIONI=5]
# Spazio: 8-11 GB nella cartella (file precompilati di Verilator delle varianti con UVM), circa 30 minuti.
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
LAV=$1; R=${2:-5}
[ -e "$LAV" ] && { echo "$LAV esiste già: serve una cartella nuova"; exit 2; }
mkdir -p "$LAV/est"; LAV=$(cd "$LAV" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
prendi() { # cartella url commit
  mkdir -p "$LAV/est/$1"; git -C "$LAV/est/$1" init -q
  git -C "$LAV/est/$1" fetch -q --depth 1 "$2" "$3"; git -C "$LAV/est/$1" checkout -q FETCH_HEAD
  test "$(git -C "$LAV/est/$1" rev-parse HEAD)" = "$3"
}
prendi ex https://github.com/antmicro/verilator-uvm-example e2c9b49ab9a99298190dd1fb580bd59e2c0a7dd8
prendi uvmcore https://github.com/accellera-official/uvm-core 78c06547a2a0a29b3dc9dcafae62b75b2ff61544
export UVM20=$LAV/est/uvmcore/src
PY=$FNX_STRUMENTI/venv/bin/python
$PY -I "$QUI/guscio/prepara_pico.py" "$LAV"
$PY -I "$QUI/u0/prepara_reg.py" "$LAV"
bash "$QUI/costruisci.sh" "$LAV" rtl-base gus-base rtl-uvm17 gus-uvm17 rtl-uvm20 gus-uvm20 \
  rotto-base sottile-base rotto-uvm17 sottile-uvm17 rotto-uvm20 sottile-uvm20 rtl-traccia gus-traccia sottile-traccia \
  istr-traccia
VI=$FNX_STRUMENTI/inst/share/verilator/include
g++ -std=c++17 -O2 -I"$LAV" -I"$VI/vltstd" "$QUI/guscio/solo_motore.cpp" "$QUI/guscio/guscio_pico.cpp" \
  -L"$LAV" -lmotore -Wl,-rpath,"$LAV" -o "$LAV/solo_motore"
echo "== prove rotte (devono fallire tutte; se una passa, rifai.sh si ferma qui con 1)"
bash "$QUI/prove_rotte.sh" "$LAV" rotto-base sottile-base rotto-uvm17 sottile-uvm17 rotto-uvm20 sottile-uvm20
echo "== traccia completa delle 6 uscite (chip e guscio uguali, sottile fermato)"
bash "$QUI/traccia.sh" "$LAV"
echo "== misure"
bash "$QUI/misura.sh" "$LAV" "$R" rtl-base gus-base solo rtl-uvm17 gus-uvm17 rtl-uvm20 gus-uvm20 > /dev/null
echo "riassunti della prima ripetizione di ogni variante:"
for v in rtl-base gus-base solo rtl-uvm17 gus-uvm17 rtl-uvm20 gus-uvm20; do
  echo "  $v: $(grep -hoE 'cicli 621533.*impronta [0-9a-f]{16}' "$LAV/corsa-$v-1.log" | head -1)"
done
python3 -I "$QUI/analisi.py" "$LAV/misure.csv"
awk -F, -f "$QUI/analisi.awk" "$LAV/misure.csv"
echo "== U0"
bash "$QUI/u0/costruisci_u0.sh" "$LAV" "$LAV/est/ex" orig-17 orig-20 rtl-17 gus-17 rotto-17 rtl-20 gus-20 rotto-20
bash "$QUI/u0/esegui_u0.sh" "$LAV" orig-17 orig-20 rtl-17 gus-17 rotto-17 rtl-20 gus-20 rotto-20 | tee "$LAV/u0.txt"
# le varianti buone senza errori UVM, quelle rotte devono fermarsi (uscita diversa da 0)
for v in orig-17 orig-20 rtl-17 gus-17 rtl-20 gus-20; do grep -q "^$v: uscita 0, UVM_ERROR 0, UVM_FATAL 0" "$LAV/u0.txt"; done
for v in rotto-17 rotto-20; do grep -qE "^$v: uscita [1-9]" "$LAV/u0.txt"; done
# chip in Verilator e chip dietro il guscio: stessa lista di confronti dello scoreboard, uno per uno, e uguale
# all'esempio originale (revisioni del giro 2)
for u in 17 20; do
  for v in orig rtl gus; do grep -oE "Sent length: [0-9a-f]+ Received length: [0-9a-f]+ are" "$LAV/corsa-u0-$v-$u.log" > "$LAV/liste-$v-$u.txt"; done
  # due righe separate: con set -e un comando che fallisce prima di && non ferma lo script (revisioni del giro 3)
  cmp "$LAV/liste-orig-$u.txt" "$LAV/liste-rtl-$u.txt"
  cmp "$LAV/liste-rtl-$u.txt" "$LAV/liste-gus-$u.txt"
  echo "UVM $u: liste uguali fra orig, rtl e gus ($(wc -l < "$LAV/liste-gus-$u.txt") confronti)"
done
echo "== P0 (slang, se c'è /home/claude/venv-slang con pyslang 9.1.0)"
if [ -x /home/claude/venv-slang/bin/python ]; then
  /home/claude/venv-slang/bin/python -I "$QUI/../mercato/guscio-slang/prova.py" "$QUI/guscio/guscio_pico.sv" "$QUI/u0/guscio_reg.sv" 2>&1 | grep -- "->"
else echo "P0 saltato: manca /home/claude/venv-slang"; fi
echo "== P1 (simboli di Verilator nella libreria del guscio: deve essere 0)"
g++ -std=c++17 -O2 -shared -fPIC -I"$LAV" -I"$VI/vltstd" "$QUI/guscio/guscio_pico.cpp" -o "$LAV/libguscio_pico.so"
n=$(nm -D --undefined-only "$LAV/libguscio_pico.so" | c++filt | grep -ciE 'verilat|vl_' || true)
g++ -std=c++17 -shared -fPIC -I"$VI" -I"$VI/vltstd" "$QUI/guscio/p1_negativo.cpp" -o "$LAV/libp1_negativo.so"
neg=$(nm -D --undefined-only "$LAV/libp1_negativo.so" | c++filt | grep -ciE 'verilat|vl_' || true)
echo "guscio: $n simboli di Verilator (deve essere 0); controllo negativo p1_negativo.cpp: $neg (deve essere > 0)"
[ "$n" = 0 ] && [ "$neg" -gt 0 ]
