#!/bin/bash
# Misura con N agenti da zero, in una cartella nuova: firmware della fase 1, chip con N copie nel motore, tutte le
# varianti, prove rotte (devono essere prese), misure (RIPETIZIONI volte) e analisi in due modi.
# Strumenti: lab/rtl-fpga/installa.sh già lanciato; UVM 2020.3.1 in UVM20 (come ../rifai.sh, commit 78c06547).
# Spazio: circa 6-8 GB (file precompilati di Verilator); tempo: circa 40 min di costruzione, 31-34 min per ogni
# ripetizione completa e 2,2-2,7 min per ogni ripetizione in più delle varianti senza guscio (schema di RISULTATI.md: 3 e 10).
# Con 8 copie fra gli N: GUS8 (di default 5) ripetizioni in più, alternate, delle varianti dietro il guscio, come nel
# CSV di RISULTATI.md (circa 17 min l'una).
# Modo 3 (guscio senza motore sulla CPU, uscite registrate e rilette): per gli N in MODO3 (di default quelli fra 1 e 8
# che sono negli N, vuoto per saltarlo), 10 ripetizioni; per N = 1 e 8 circa 6 min di costruzione, 5 min di
# registrazione e 12 min di corse, circa 22 min in tutto.
# Uso: [GUS8=5] [MODO3="1 8"] bash rifai_agenti.sh CARTELLA_NUOVA [RIPETIZIONI=3] ["N..."="1 2 4 8"] [RIPETIZIONI_SENZA_GUSCIO=10]
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
LAV=$1; R=${2:-3}; NN=${3:-1 2 4 8}; RR=${4:-10}
[ -e "$LAV" ] && { echo "$LAV esiste già: serve una cartella nuova"; exit 2; }
mkdir -p "$LAV/est"; LAV=$(cd "$LAV" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
if [ -z "${UVM20:-}" ]; then
  mkdir -p "$LAV/est/uvmcore"; git -C "$LAV/est/uvmcore" init -q
  git -C "$LAV/est/uvmcore" fetch -q --depth 1 https://github.com/accellera-official/uvm-core 78c06547a2a0a29b3dc9dcafae62b75b2ff61544
  git -C "$LAV/est/uvmcore" checkout -q FETCH_HEAD
  export UVM20=$LAV/est/uvmcore/src
fi
PY=$FNX_STRUMENTI/venv/bin/python
# firmware: come ../guscio/prepara_pico.py (stesso compila.sh della fase 1, stessa conversione in esadecimale)
bash "$QUI/../../fase1/banco/firmware/compila.sh" "$LAV/fw" > /dev/null
python3 -I - "$LAV/fw/firmware.bin" "$LAV/firmware.hex" <<'EOF'
import sys
fw = open(sys.argv[1], 'rb').read()
fw += b'\0' * (-len(fw) % 4)
with open(sys.argv[2], 'w') as f:
    for i in range(0, len(fw), 4):
        f.write(f'{int.from_bytes(fw[i:i + 4], "little"):08x}\n')
EOF
for n in $NN; do
  python3 -I "$QUI/genera.py" "$n" "$LAV/n$n"
  $PY -I "$QUI/prepara_multi.py" "$n" "$LAV/n$n" 2> "$LAV/n$n/prepara.err"
  bash "$QUI/costruisci_agenti.sh" "$LAV" "$n" rtl-base rtl-uvm17 rtl-uvm20 gus-base gus-uvm17 gus-uvm20 rotto-base rotto-uvm17
done
echo "== prove rotte (devono essere prese tutte, solo sull'ultima copia; se no rifai_agenti.sh si ferma qui con 1)"
bash "$QUI/prove_rotte_agenti.sh" "$LAV" "$NN"
echo "== misure"
bash "$QUI/misura_agenti.sh" "$LAV" "$R" "$NN" rtl-base rtl-uvm17 rtl-uvm20 gus-base gus-uvm17 gus-uvm20 > /dev/null
if [ "$RR" -gt "$R" ]; then
  PRIMA=$((R + 1)) bash "$QUI/misura_agenti.sh" "$LAV" "$RR" "$NN" rtl-base rtl-uvm17 rtl-uvm20 > /dev/null
fi
if [[ " $NN " == *" 8 "* ]] && [ "${GUS8:-5}" -gt 0 ]; then
  PRIMA=$((R + 1)) bash "$QUI/misura_agenti.sh" "$LAV" "$((R + ${GUS8:-5}))" 8 gus-base gus-uvm17 gus-uvm20 > /dev/null
fi
M3=""; for n in $NN; do [ "$n" = 1 ] || [ "$n" = 8 ] && M3="$M3 $n"; done
for n in ${MODO3-$M3}; do
  bash "$QUI/costruisci_agenti.sh" "$LAV" "$n" reg-base rip-base rip-uvm17 rip-uvm20
  # registra le uscite del motore con il banco semplice (deve finire con "G0 base: OK"), poi le rilegge senza motore
  FNX_TRACCIA="$LAV/n$n/uscite.bin" "$LAV/n$n/obj-reg-base/Vtb" +FIRMWARE="$LAV/firmware.hex" +FNXM="$LAV/n$n/multi.fnxm" \
    > "$LAV/n$n/registra.log" 2>&1
  grep -q "G0 base: OK" "$LAV/n$n/registra.log" || { echo "registrazione del modo 3 con $n copie non riuscita"; exit 1; }
  FNX_TRACCIA="$LAV/n$n/uscite.bin" bash "$QUI/misura_agenti.sh" "$LAV" 10 "$n" rip-base rip-uvm17 rip-uvm20 > /dev/null
done
python3 -I "$QUI/analisi_agenti.py" "$LAV/misure_agenti.csv"
awk -F, -f "$QUI/analisi_agenti.awk" "$LAV/misure_agenti.csv"
