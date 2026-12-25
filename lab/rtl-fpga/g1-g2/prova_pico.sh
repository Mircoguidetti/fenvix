#!/bin/bash
# G1, prova del guscio generato su PicoRV32 con i banchi di G0 (g0-u0/uvm-pico, usati così come sono) e con
# banco/tb_pico_porte.sv (copia del banco della traccia di G0 con in più le 7 uscite che G0 non riproduce).
# Varianti: rtl-porte (picorv32.v in Verilator), gus-porte (guscio generato), gus2-porte (guscio generato con il chip
# diviso su 2 FPGA, --F 2: deve avere scambi), ritardo-porte (guscio con le uscite un ciclo in ritardo, -DFNXG_RITARDO:
# il banco deve fermarsi sul suo controllo, "G0 base: ERRORE"), rotto-porte (guscio con un bit invertito al Vcycle 5,
# -DFNXG_ROTTO: il banco controlla l'impronta da dopo il reset, quindi qui la corsa deve finire e `tutto` o `altre`
# devono cambiare), gus-base (tb_base.sv di G0), gus-uvm17 (banco UVM di G0 con UVM 2017 di Verilator 5.054).
# The 5 outputs of PicoRV32 that are logic (mem_la_*) are computed in the wrapper (G3, cone.py): `logic` and `changes`.
# pcpi_insn ed eoi sono costanti nel FNX-IR (ENABLE_PCPI e ENABLE_IRQ a 0): il guscio le dà esatte.
# Esce con 1 se una cosa attesa non è vera. Scrive LAVORO/prova_pico.txt.
# Uso: bash prova_pico.sh LAVORO
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd)
G0=$QUI/../g0-u0
mkdir -p "$1"; LAV=$(cd "$1" && pwd)
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
S=${FNX_STRUMENTI:-/home/claude/strumenti}
PY=$S/venv/bin/python
MOTORE=$QUI/../fase2/modello/motore.cpp
UVM17=$S/src-verilator/test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh
J=$(nproc)
for F in 1 2; do
  G=$LAV/gen; [ $F = 2 ] && G=$LAV/gen2
  [ -f "$G/guscio_picorv32.txt" ] || "$PY" -I "$QUI/genera.py" --top picorv32 --verilog "$S/src-picorv32/picorv32.v" -o "$G" \
    --F $F > "$LAV/genera-F$F.log" 2>&1 || { cat "$LAV/genera-F$F.log"; exit 1; }
done
# firmware della fase 1 in esadecimale, come g0-u0/guscio/prepara_pico.py
bash "$QUI/../fase1/banco/firmware/compila.sh" "$LAV/fw" > "$LAV/fw.log" 2>&1 || { echo "firmware: compilazione fallita"; tail -5 "$LAV/fw.log"; exit 1; }
"$PY" -I "$QUI/esadecimale.py" "$LAV/fw/firmware.bin" "$LAV/firmware.hex"
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MOTORE" | cut -d' ' -f1)\"" "$MOTORE" -o "$LAV/libmotore.so"
VL="verilator -Wno-fatal -Wno-lint -Wno-style --binary -j $J --top-module tb"
gus() { echo "$1/guscio_picorv32.sv $1/guscio_picorv32.cpp $QUI/guscio_comune.cpp $QUI/nomi.cpp -CFLAGS -I$QUI
     -CFLAGS -std=c++17 -LDFLAGS -L$LAV -LDFLAGS -lmotore -LDFLAGS -Wl,-rpath,$LAV"; }
GUS=$(gus "$LAV/gen"); GUS2=$(gus "$LAV/gen2")
UVM="$UVM17 $G0/uvm-pico/pico_if.sv $G0/uvm-pico/pico_pkg.sv $G0/uvm-pico/tb.sv"
rm -f "$LAV/uscite.txt"
for v in rtl-porte gus-porte gus2-porte ritardo-porte rotto-porte gus-base gus-uvm17; do
  case $v in
    rtl-porte) A="$QUI/banco/tb_pico_porte.sv $S/src-picorv32/picorv32.v";;
    gus-porte) A="$QUI/banco/tb_pico_porte.sv $GUS";;
    gus2-porte) A="$QUI/banco/tb_pico_porte.sv $GUS2";;
    ritardo-porte) A="$QUI/banco/tb_pico_porte.sv $GUS -CFLAGS -DFNXG_RITARDO";;
    rotto-porte) A="$QUI/banco/tb_pico_porte.sv $GUS -CFLAGS -DFNXG_ROTTO";;
    gus-base) A="$G0/uvm-pico/tb_base.sv $GUS";;
    gus-uvm17) A="$UVM $GUS";;
  esac
  t0=$(date +%s)
  # shellcheck disable=SC2086
  $VL -Mdir "$LAV/obj-$v" $A > "$LAV/costruisci-$v.log" 2>&1 || { echo "$v: costruzione fallita, $LAV/costruisci-$v.log"; exit 1; }
  "$LAV/obj-$v/Vtb" +FIRMWARE="$LAV/firmware.hex" > "$LAV/corsa-$v.log" 2>&1
  echo "$v rc=$? costruito in $(( $(date +%s) - t0 )) s" >> "$LAV/uscite.txt"
done
imp() { grep -oE "$2 [0-9a-f]{16}" "$LAV/corsa-$1.log" | head -1 | cut -d' ' -f2; }
rc() { grep "^$1 rc=" "$LAV/uscite.txt" | tail -1 | sed 's/.*rc=\([0-9]*\).*/\1/'; }
{
  cat "$LAV/gen/guscio_picorv32.txt"; head -1 "$LAV/gen2/guscio_picorv32.txt"
  for v in rtl-porte gus-porte gus2-porte ritardo-porte rotto-porte; do
    echo "$v: uscita $(rc $v), $(grep -oE 'G0 base: (OK|ERRORE)' "$LAV/corsa-$v.log" | head -1), tutto $(imp $v tutto), altre $(imp $v altre), logic $(imp $v logic), changes $(imp $v changes); $(grep -h 'guscio picorv32' "$LAV/corsa-$v.log" | head -1)"
  done
  echo "gus-base: uscita $(rc gus-base), $(grep -oE 'G0 base: (OK|ERRORE).*' "$LAV/corsa-gus-base.log" | head -1)"
  echo "gus-uvm17: uscita $(rc gus-uvm17), $(grep -E 'UVM_ERROR :|UVM_FATAL :' "$LAV/corsa-gus-uvm17.log" | tr -s ' ' | tr '\n' ' ') $(grep -oE '\[G0\] cicli.*' "$LAV/corsa-gus-uvm17.log" | head -1)"
} | tee "$LAV/prova_pico.txt"
e=0
[ "$(rc rtl-porte)" = 0 ] && [ -n "$(imp rtl-porte tutto)" ] && [ -n "$(imp rtl-porte altre)" ] && [ -n "$(imp rtl-porte logic)" ] || e=1
for v in gus-porte gus2-porte; do
  [ "$(rc $v)" = 0 ] && [ "$(imp rtl-porte tutto)" = "$(imp $v tutto)" ] && [ "$(imp rtl-porte altre)" = "$(imp $v altre)" ] || e=1
  [ "$(imp rtl-porte logic)/$(imp rtl-porte changes)" = "$(imp $v logic)/$(imp $v changes)" ] || e=1
  grep -q "guscio picorv32: 621533 Vcycle" "$LAV/corsa-$v.log" || e=1
done
scambi=$(head -1 "$LAV/gen2/guscio_picorv32.txt" | grep -oE 'scambi [0-9]+' | cut -d' ' -f2)
[ "${scambi:-0}" -gt 0 ] || e=1
# ritardo: fermato dal controllo del banco, non da un altro errore
[ "$(rc ritardo-porte)" != 0 ] && grep -q "G0 base: ERRORE" "$LAV/corsa-ritardo-porte.log" || e=1
# rotto: la corsa finisce (il bit rotto è in trace_data, che `impronta` e `tutto` non leggono) e `tutto` o `altre` cambia
[ "$(rc rotto-porte)" = 0 ] && [ -n "$(imp rotto-porte tutto)" ] && [ -n "$(imp rotto-porte altre)" ] || e=1
[ "$(imp rtl-porte tutto)/$(imp rtl-porte altre)" != "$(imp rotto-porte tutto)/$(imp rotto-porte altre)" ] || e=1
[ "$(rc gus-base)" = 0 ] && grep -q "G0 base: OK" "$LAV/corsa-gus-base.log" || e=1
[ "$(rc gus-uvm17)" = 0 ] && grep -qE "UVM_ERROR : +0$" "$LAV/corsa-gus-uvm17.log" && grep -qE "UVM_FATAL : +0$" "$LAV/corsa-gus-uvm17.log" || e=1
echo "esito: $e" | tee -a "$LAV/prova_pico.txt"
exit $e
