#!/bin/bash
# Rifà tutte le compilazioni della prova UVM. Uso: bash esegui.sh /home/claude/uvmprova (dopo prepara.sh)
# Con un altro Verilator: LOG=/cartella/nuova FNX_VERILATOR_DIR=/cartella/bin bash esegui.sh ... (la cartella va davanti
# nel PATH; senza LOG i riassunti di Verilator 5.054 in log/ verrebbero sovrascritti)
# Ogni riga: cartella di uscita, libreria UVM, opzioni. I riassunti degli errori vanno in $LOG/<nome>.txt (di solito log/).
set -u; unset CDPATH   # CDPATH cambierebbe i cd relativi qui sotto
[ -n "${1:-}" ] || { echo "manca la cartella di lavoro (uso: bash esegui.sh /cartella)"; exit 2; }
W=$(cd -- "$1" 2>/dev/null && pwd) || { echo "cartella di lavoro $1 non trovata"; exit 2; }
case "$W" in *[!A-Za-z0-9/._+-]*) echo "la cartella di lavoro può contenere solo lettere, cifre e / . _ + -: $W"; exit 2;; esac
QUI=$(cd "$(dirname "$0")" && pwd); LOG=${LOG:-$QUI/log}
mkdir -p -- "$LOG" 2>/dev/null && LOG=$(cd -- "$LOG" && pwd) || { echo "cartella LOG non utilizzabile: $LOG"; exit 2; }
# la cartella del Verilator nuovo diventa assoluta una volta sola (il blocco di Antmicro fa cd ex); il nome non è
# VERILATOR_BIN, che Verilator legge già come nome del suo programma (bin/verilator, docs/guide/environment.rst)
if [ -n "${FNX_VERILATOR_DIR:-}" ]; then
  FNX_VERILATOR_DIR=$(cd "$FNX_VERILATOR_DIR" && pwd) || { echo "cartella FNX_VERILATOR_DIR non trovata"; exit 2; }
  [ -f "$FNX_VERILATOR_DIR/verilator" ] && [ -x "$FNX_VERILATOR_DIR/verilator" ] || { echo "in $FNX_VERILATOR_DIR non c'è il programma verilator (serve la cartella bin)"; exit 2; }
  export FNX_VERILATOR_DIR
fi
cd "$W" || exit 2
rm -f obj_*.log   # così un riassunto non legge mai un log di una corsa vecchia
cp "$QUI/prova1.sh" .
riassunto() { grep -E '^%Error|Internal Error|^uscita' "$1.log" | cut -c1-300 | sort | uniq -c | sort -rn > "$LOG/$1.txt"; }
# 0) controllo: esempio UVM di Antmicro con UVM 2020.3.1, comando del suo README (deve compilare e girare)
# Verilator usato: quello di installa.sh, o quello nella cartella FNX_VERILATOR_DIR (PIANO-v4, U5c parte 1); la versione va in $LOG/versione.txt
( source /home/claude/strumenti/ambiente.sh; if [ -n "${FNX_VERILATOR_DIR:-}" ]; then PATH=$FNX_VERILATOR_DIR:$PATH; fi; verilator --version > "$LOG/versione.txt" 2>&1 )
rm -rf obj_ex   # così il passo dopo non fa girare un eseguibile vecchio se la compilazione fallisce
( cd ex && source /home/claude/strumenti/ambiente.sh && if [ -n "${FNX_VERILATOR_DIR:-}" ]; then PATH=$FNX_VERILATOR_DIR:$PATH; fi && T0=$(date +%s) && \
  verilator -Wno-fatal --binary -j 4 --top-module tbench_top +incdir+$W/uvmcore/src +define+UVM_NO_DPI +incdir+$(pwd) \
  $W/uvmcore/src/uvm_pkg.sv $(pwd)/sig_pkg.sv $(pwd)/tb.sv --Mdir ../obj_ex > ../obj_ex.log 2>&1; \
  echo "uscita $? secondi $(( $(date +%s) - T0 ))" >> ../obj_ex.log )
./obj_ex/Vtbench_top +UVM_TESTNAME=sig_model_test > obj_ex_run.log 2>&1; echo "uscita $?" >> obj_ex_run.log
grep -E 'UVM_(ERROR|FATAL) *:|uscita' obj_ex_run.log > "$LOG/obj_ex_run.txt"
# 1) banco UART di OpenTitan così com'è
bash prova1.sh $W/uvmcore obj_core;            riassunto obj_core
bash prova1.sh $W/uvm12   obj_12a;             riassunto obj_12a
bash prova1.sh $W/uvm12   obj_12b -UVERILATOR; riassunto obj_12b
# 2) diagnosi (NON è "così com'è"): copie dei file di OpenTitan corrette in modo equivalente (diag1-diff/*.diff:
#    tolto "automatic" nei prototipi di metodo, REQ -> REQ_T nelle sequenze TL) messe davanti con +incdir,
#    in dv_base_reg_block.sv la macro interna di UVM 1.2 m_uvm_get_type_name_func -> uvm_type_name_decl (UVM 2020),
#    più +define+UVM (lo mette dvsim in common_sim_cfg.hjson) e +define+INC_ASSERT; libreria uvm-verilator 2020.3.2.
mkdir -p diag1
for d in "$QUI"/diag1-diff/*.diff; do
  orig=$(head -1 "$d" | awk '{print $2}'); f=diag1/$(basename "$d" .diff)
  cp "$orig" "$f"; patch -s "$f" < "$d"
done
DIAG=+incdir+$W/diag1 bash prova1.sh $W/uvmv obj_v1 -UVERILATOR +define+UVM +define+INC_ASSERT; riassunto obj_v1
