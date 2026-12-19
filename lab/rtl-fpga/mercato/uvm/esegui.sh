#!/bin/bash
# Rifà tutte le compilazioni della prova UVM. Uso: bash esegui.sh /home/claude/uvmprova (dopo prepara.sh)
# Con un altro Verilator: VERILATOR_BIN=/cartella/bin bash esegui.sh ... (la cartella va davanti nel PATH)
# Ogni riga: cartella di uscita, libreria UVM, opzioni. I riassunti degli errori vanno in log/<nome>.txt.
set -u; W=$1; QUI=$(cd "$(dirname "$0")" && pwd); LOG=${LOG:-$QUI/log}; mkdir -p "$LOG"; cd "$W"
cp "$QUI/prova1.sh" .
riassunto() { grep -E '^%Error|Internal Error|^uscita' "$1.log" | cut -c1-300 | sort | uniq -c | sort -rn > "$LOG/$1.txt"; }
# 0) controllo: esempio UVM di Antmicro con UVM 2020.3.1, comando del suo README (deve compilare e girare)
# Verilator usato: quello di installa.sh, o quello nella cartella VERILATOR_BIN (PIANO-v4, U5c parte 1); la versione va in log/versione.txt
( source /home/claude/strumenti/ambiente.sh; if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi; verilator --version > "$LOG/versione.txt" )
( cd ex && source /home/claude/strumenti/ambiente.sh && if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi && T0=$(date +%s) && \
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
