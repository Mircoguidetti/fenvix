#!/bin/bash
# Fase 3a: gira sulla f2.6xlarge come user-data (root). lancia.sh sostituisce i segnaposto __...__.
# Tetto: si spegne (e quindi si cancella, InstanceInitiatedShutdownBehavior=terminate) al più TETTO_MIN dopo l'avvio,
# con un secondo freno indipendente (poweroff -f); a fine prova si spegne DOPO_FINE_MIN dopo FNX|FINE (raccogli.sh la
# termina prima). Scrive righe "FNX|..." sulla console seriale, che raccogli.sh legge con get-console-output.
# Ordine (PIANO-3a.md sez. 4): M9, file, SDK AWS, immagine pubblica, bus master, pagine grandi, misure PCIM
# (riprova una volta), XDMA e M7, poi C1 (cl_sde) solo se le misure PCIM non sono riuscite.
TETTO_MIN=__TETTO__; DOPO_FINE_MIN=__DOPO__; FNX_SHA=__SHA__; IMPRONTE="__IMPRONTE__"
AGFI=agfi-09d63a981b83fa3ea        # cl_dram_hbm_dma, XDMA Shell 0x10052623 (cl_dram_hbm_dma/README.md r. 156)
AGFI_C1=agfi-0925b211f5a81b071     # cl_sde, Small Shell 0x10212415 (cl_sde/README.md r. 89)
AWS_COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063
export HOME=${HOME:-/root}
shutdown -h +$TETTO_MIN "fase3a: tetto"
nohup bash -c "sleep ${FNX_FRENO_S:-$((TETTO_MIN*60))}; poweroff -f" >/dev/null 2>&1 &   # FNX_FRENO_S solo per le prove
T0=$(date +%s)
CON=${FNX_CON:-/dev/ttyS0}; [ -w $CON ] || CON=/dev/console
D=${FNX_DIR:-/root/fnx}; mkdir -p $D; LOG=$D/macchina.log; cd $D
dice() { echo "FNX|$*" | tee -a $LOG >> $CON; }
minuti() { echo $(( ($(date +%s)-T0)/60 )); }
fine() { # $1 = motivo; riga di controllo: quante righe FNX sono uscite e quante di errore (raccogli.sh le conta)
  local r e; r=$(grep -c '^FNX|' $LOG); e=$(grep -c '^FNX|ERRORE' $LOG)
  dice "FINE|$(minuti)min|$1|righe=$((r+1))|errori=$e"
  shutdown -h +$DOPO_FINE_MIN "fase3a: fine prova"; exit 0; }
dice "INIZIO|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo ?)|commit=${FNX_SHA:0:12}"
# M9: topologia della macchina (processori, nodi NUMA)
dice "M9|$(lscpu 2>/dev/null | awk -F: '/^(Model name|Socket\(s\)|Core\(s\) per socket|Thread\(s\) per core|NUMA node\(s\))/{gsub(/^ +/,"",$2); printf "%s=%s;", $1, $2}')"
for n in /sys/devices/system/node/node[0-9]*; do [ -d $n ] && dice "M9|$(basename $n)|cpu=$(cat $n/cpulist)"; done
# 1. file della misura allo stesso commit, controllati con le impronte calcolate da lancia.sh
IFS=';' read -ra COPPIE <<<"$IMPRONTE"
for c in "${COPPIE[@]}"; do
  read -r h f <<<"$c"; [ -n "$f" ] || continue
  if [ -n "${FNX_SORGENTE:-}" ]; then cp "$FNX_SORGENTE/$f" $f   # solo per le prove su questa macchina
  else curl -fsSL --retry 3 -m 60 "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/fase3a/misura/$f" -o $f; fi
  [ "$(sha256sum $f 2>/dev/null | cut -c1-64)" = "$h" ] || { dice "ERRORE|file $f mancante o diverso dal commit"; fine file; }
done
dice "file|${#COPPIE[@]} file al commit, impronte giuste"
# 2. SDK di AWS al commit fissato, usato così com'è: si compilano solo gli strumenti (mkall_fpga_mgmt_tools.sh)
A=${FNX_AWS_FPGA:-$D/aws-fpga}
if [ -z "${FNX_AWS_FPGA:-}" ]; then
  ( git init -q $A && cd $A && git remote add origin https://github.com/aws/aws-fpga.git &&
    git sparse-checkout set --cone sdk shared developer_resources/runtime_ami_builder &&
    timeout 10m git fetch -q --depth 1 origin $AWS_COMMIT && git checkout -q FETCH_HEAD ) > $D/git.log 2>&1 \
    || { dice "ERRORE|aws-fpga non scaricato: $(tail -1 $D/git.log | cut -c1-150)"; fine rete; }
fi
[ "$(git -C $A rev-parse HEAD 2>/dev/null)" = $AWS_COMMIT ] || { dice "ERRORE|aws-fpga non al commit $AWS_COMMIT"; fine commit; }
if [ -z "${FNX_STRUMENTI:-}" ]; then
  (cd $A/sdk/userspace && timeout 10m ./mkall_fpga_mgmt_tools.sh) > $D/sdk.log 2>&1 \
    || { dice "ERRORE|strumenti SDK non compilati: $(tail -1 $D/sdk.log | cut -c1-150)"; fine sdk; }
fi
STR=${FNX_STRUMENTI:-$A/sdk/userspace/fpga_mgmt_tools/src}
# gli strumenti non si installano: fpga-load-local-image e gli altri sono script che chiamano fpga-local-cmd per nome,
# e fpga-local-cmd vuole libfpga_mgmt.so.1 da lib/so (provato dal revisore esterno del giro 3, prova rifatta in
# aws/test_macchina.sh con gli strumenti veri). FNX_CLI: lo strumento dei contatori per piattaforma_vera.c
export PATH=$STR:$PATH LD_LIBRARY_PATH=$A/sdk/userspace/lib/so${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} FNX_CLI=$STR/fpga-describe-local-image
P0=$($STR/fpga-describe-local-image -S 0 -H 2>&1); rc0=$?
dice "sdk|aws-fpga ${AWS_COMMIT:0:8}|$(minuti)min|strumenti codice=$rc0|$(grep -m1 -E '^AFI |rror|not found|cannot' <<<"$P0" | tr -s ' ' | cut -c1-120)"
grep -qE 'command not found|cannot open shared object|No such file' <<<"$P0" && { dice "ERRORE|strumenti SDK non utilizzabili"; fine strumenti; }
[ -n "${FNX_SOLO_STRUMENTI:-}" ] && fine solo_strumenti   # solo per le prove: si ferma prima di toccare la FPGA
# 3. programma di misura (misura.c + piattaforma_vera.c, contro la libreria dell'SDK). Senza -Werror: il gcc 8.5 di
# Rocky 8 può dare avvisi che quello di qui non dà, e un avviso non deve far perdere la corsa (qui resta -Werror)
gcc -O2 -Wall -Wextra -std=c11 -I$A/sdk/userspace/include -I$A/sdk/userspace/include/hal \
  misura.c piattaforma_vera.c -L$A/sdk/userspace/lib -lfpga_mgmt -lrt -lpthread -o misura > $D/gcc.log 2>&1 \
  || { dice "ERRORE|misura non compilata: $(grep -m1 error $D/gcc.log | cut -c1-150)"; fine gcc; }
MISURA=${FNX_MISURA:-$D/misura}
# 4. pagine grandi (2 MiB) per il buffer host
sysctl -q vm.nr_hugepages=8; dice "pagine_grandi|$(cat ${FNX_HUGE:-/proc/sys/vm/nr_hugepages})"
DBDF=""
carica() { # $1 agfi, $2 DeviceId atteso: carica l'immagine pubblica, controlla lo stato, legge DBDF, NUMA e bus master
  $STR/fpga-clear-local-image -S 0 -H > $D/pulisci.log 2>&1
  timeout 5m $STR/fpga-load-local-image -S 0 -I $1 -H > $D/carica.log 2>&1
  local d; d=$($STR/fpga-describe-local-image -S 0 -R -H 2>&1)
  grep -qE "^AFI +0 +$1 +loaded" <<<"$d" || { dice "ERRORE|immagine $1 non caricata: $(grep -m1 '^AFI ' <<<"$d" | tr -s ' ' | cut -c1-150)"; return 1; }
  DBDF=$(awk -v id=$2 '$1=="AFIDEVICE" && $4==id {print $5; exit}' <<<"$d")
  [ -n "$DBDF" ] || { dice "ERRORE|nessun AFIDEVICE con DeviceId $2"; return 1; }
  local l; l=$(lspci -vvs $DBDF 2>/dev/null)
  local bm=$(grep -o 'BusMaster[+-]' <<<"$l" | head -1)
  dice "immagine|$1|$DBDF|numa=$(sed -n 's/.*NUMA node: *//p' <<<"$l" | head -1)|$bm|$(grep -m1 '^AFI ' <<<"$d" | awk '{print $NF}')"
  if [ "$bm" != "BusMaster+" ]; then   # senza bus master PCIM risponde SLVERR (cl_sde/README.md r. 131-133)
    setpci -s $DBDF 4.w=6; bm=$(lspci -vvs $DBDF 2>/dev/null | grep -o 'BusMaster[+-]' | head -1)
    dice "bus_master|setpci 4.w=6|ora $bm"; [ "$bm" = "BusMaster+" ] || return 1
  fi
}
misura() { # $@ = argomenti di misura; righe FNX sulla console, tutta l'uscita in misura.log
  timeout ${FNX_TEMPO_MISURA:-20m} $MISURA "$@" > $D/uscita.txt 2>&1; local rc=$?
  cat $D/uscita.txt >> $D/misura.log
  # al più 6 righe di errore per corsa sulla console (le altre restano in misura.log): Mirco legge la console a schermo
  grep -a '^FNX|' $D/uscita.txt | cut -c1-300 | sed "s/^FNX|\(M[0-9]\)|/FNX|\1${FNX_NOME:-}|/" | awk '/^FNX\|ERRORE/ { if (++e > 6) next } { print }
    END { if (e > 6) print "FNX|ERRORE|altre " e - 6 " righe di errore in misura.log" }' | tee -a $LOG >> $CON
  [ $rc = 0 ] || dice "misura_uscita|codice=$rc|$*"
  return $rc; }
# 5. misure PCIM sull'immagine con l'XDMA Shell; se c'è un errore si ricarica l'immagine e si riprova una volta
# M8 e M6 non usano il generatore PCIM: vanno in una chiamata a parte, così un errore PCIM non le butta dal conto
# (otto.py e otto.awk usano solo le chiamate con errori=0) e restano anche per il piano C1
PCIM=no; ALTRE=no
for tentativo in 1 2; do
  carica $AGFI 0xf001 || continue
  [ $ALTRE = no ] && { misura --solo M8,M6; ALTRE=si; }
  misura --solo M5,M1,M2,M3,M4 && { PCIM=si; break; }
  dice "riprova|tentativo $tentativo fallito|$(minuti)min"
done
# 5b. M9 con due nodi NUMA: M1 e M2 col buffer sull'altro nodo (righe M1_ALTRO, M2_ALTRO); con un nodo resta STIMATO
NODI=$(ls -d ${FNX_NODI:-/sys/devices/system/node}/node[0-9]* 2>/dev/null | wc -l)
if [ $PCIM = si ] && [ "$NODI" -ge 2 ]; then
  NF=$(lspci -vvs $DBDF 2>/dev/null | sed -n 's/.*NUMA node: *//p' | head -1); case "$NF" in ''|*[!0-9]*) NF=0;; esac
  ALTRO=$(( NF == 0 ? 1 : 0 ))
  # immagine ricaricata prima: il generatore riparte dallo stato iniziale (0x14 = 31), come per le altre chiamate
  if command -v numactl >/dev/null && carica $AGFI 0xf001; then dice "M9|altro_nodo|fpga sul nodo $NF, buffer sul nodo $ALTRO"
    FNX_NOME=_ALTRO MISURA="numactl --cpunodebind=$NF --membind=$ALTRO $MISURA" misura --solo M1,M2 --campioni 2000
  else dice "salto|altro nodo|numactl assente o immagine non ricaricata"; fi
else dice "M9|nodi=$NODI|altro socket STIMATO"; fi
# 6. XDMA (driver di Xilinx con lo script di AWS, così com'è) e M7, sulla stessa immagine
if [ $(minuti) -le $((TETTO_MIN-40)) ] && carica $AGFI 0xf001; then
  if [ -n "${FNX_XDMA:-}" ]; then $FNX_XDMA > $D/xdma.log 2>&1; x=$?   # solo per le prove
  else (cd $A && timeout 15m developer_resources/runtime_ami_builder/scripts/install_xdma_driver.sh -d 0xf001) > $D/xdma.log 2>&1; x=$?; fi
  dice "xdma|codice=$x|$(lsmod 2>/dev/null | grep -c '^xdma ')_moduli|$(ls /dev/xdma0_h2c_0 /dev/xdma0_c2h_0 2>/dev/null | wc -l)_file|$(minuti)min"
  [ $x = 0 ] || tail -n 3 $D/xdma.log | cut -c1-200 | sed 's/^/FNX|xdma_log|/' | tee -a $LOG >> $CON
  misura --solo M7
else dice "salto|M7|tempo o immagine"; fi
# 7. piano C1: il generatore di cl_sde (Small Shell, base 0x1100, cfg_atg_en = OCL 0x2000 bit 3), solo se PCIM non va
if [ $PCIM = no ]; then
  if [ $(minuti) -le $((TETTO_MIN-30)) ] && carica $AGFI_C1 0xf002; then misura --base 0x1100 --ocl 0x2000=0x8 --solo M5,M1,M2,M3,M4
  else dice "salto|C1|tempo o immagine"; fi
fi
fine "pcim=$PCIM"
