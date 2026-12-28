#!/bin/bash
# Made by small-cl/aws/make_commands.py from core-v4-shell/aws/sulla_macchina.sh: not to be changed by hand.
# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/sulla_macchina.sh: non si cambia a mano): gira sulla m7i.4xlarge (root), lanciato dallo user-data di lancia.sh, che ha già messo i due freni
# (shutdown -h +TETTO_MIN e poweroff -f) e ha controllato lo sha256 di questo file. Piano:
# docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md §5. La build
# di AWS (Vivado), poi i rapporti dei DCP. Scrive righe "FNX|..." sulla console seriale, che raccogli.sh legge con
# get-console-output. Dopo FNX|FINE resta accesa fino al tetto (o fino a raccogli.sh, che la termina).
# Dallo user-data: FNX_SHA, FNX_IMPRONTE ("sha256 percorso;" dei file al commit), FNX_T0 (avvio dello user-data),
# Solo per le prove su questa macchina (test_macchina.sh):
# FNX_DIR, FNX_CON, FNX_SORGENTE (radice del repo da cui copiare i file), FNX_AWS_FPGA (clone già pronto),
# FNX_SETTINGS (settings64.sh), FNX_PASSO_S (secondi fra due righe di avanzamento).
mkdir -p "${FNX_DIR:-/root/fnx}"
exec >> "${FNX_DIR:-/root/fnx}/uscita-script.log" 2>&1   # sulla console vanno solo le righe FNX
set -u
export HOME=${HOME:-/root}   # cloud-init non imposta HOME: Vivado e la licenza possono cercarlo
AWS_COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063   # aws/aws-fpga ramo f2, lo stesso di P9 e della 3a
IP_ATTESO=6d32be972e6da854e61a8d3d6ec0466ab491c1b3    # punta di Vivado_2025.2-hdk/common/ip il 22/12, = sottomodulo
T0=${FNX_T0:-$(date +%s)}
CON=${FNX_CON:-/dev/ttyS0}; [ -w "$CON" ] || CON=/dev/console
D=${FNX_DIR:-/root/fnx}; mkdir -p $D/file $D/bin; LOG=$D/macchina.log; cd $D
dice() { echo "FNX|$*" | cut -c1-300 | tee -a $LOG >> $CON; }
minuti() { echo $(( ($(date +%s)-T0)/60 )); }
# righe di un file sulla console, al più $3, con il prefisso $2
copia() { [ -r "$1" ] && head -n "$3" "$1" | cut -c1-250 | sed "s/^/FNX|$2|/" | tee -a $LOG >> $CON; }
fine() { # $1 = esito; riga di controllo: quante righe FNX sono uscite e quante di errore (raccogli.sh le conta)
  local r e; r=$(grep -c '^FNX|' $LOG); e=$(grep -c '^FNX|ERRORE' $LOG)
  dice "FINE|$(minuti)min|$1|righe=$((r+1))|errori=$e|impronta=$(grep -a '^FNX|' $LOG | LC_ALL=C tr -s '\t ' ' ' | LC_ALL=C sed 's/[^ -~]//g; s/ *$//' | tr -d '\n' | md5sum | cut -c1-12)"
  exit 0; }   # resta accesa fino al tetto: i freni dello user-data sono già programmati
dice "INIZIO|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo ?)|commit=${FNX_SHA:0:12}|$(nproc) cpu|$(free -g | awk '/^Mem:/{print $2}') GB"

# 1. file al commit, controllati con le impronte di lancia.sh
URL=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA
IFS=';' read -ra COPPIE <<<"${FNX_IMPRONTE:-}"; N=0
# tempo massimo del passo: 5 min (FILE_MAX_MIN di tetto.sh, che qui non è ancora scaricato), contati da qui
# 5 min per tutto il passo 1 (FNX_FILE_S solo per le prove su questa macchina)
F0=$(date +%s); resto1() { echo $(( ${FNX_FILE_S:-300} - ($(date +%s) - F0) )); }
for c in "${COPPIE[@]}"; do
  read -r h f <<<"$c"; [ -n "${f:-}" ] || continue
  b=$D/file/$(basename $f)
  [ $(resto1) -gt 5 ] || { dice "ERRORE|file|tempo massimo del passo (5 min) finito prima di $f"; fine file; }
  if [ -n "${FNX_SORGENTE:-}" ]; then cp "$FNX_SORGENTE/$f" $b
  # timeout su tutto: curl -m vale per ogni tentativo, non per la somma (rilievo B2, giro 3)
  else timeout -k 5 $(resto1) curl -fsSL --retry 3 -m 60 "$URL/$f" -o $b; fi
  [ "$(sha256sum $b 2>/dev/null | cut -c1-64)" = "$h" ] || { dice "ERRORE|file $f mancante o diverso dal commit"; fine file; }
  N=$((N+1))
done
[ $N -ge 33 ] || { dice "ERRORE|solo $N file nelle impronte (attesi 33)"; fine file; }
for v in TETTO_MIN KIT_MAX_MIN AFI_MIN; do grep -qE "^$v=[0-9]+$" $D/file/tetto.sh || { dice "ERRORE|tetto.sh illeggibile ($v)"; fine file; }; done
for v in CL_MAX_MIN BUILD_MAX_MIN RAPPORTI_MAX_MIN; do grep -qE "^$v=[0-9.]+$" $D/file/tetto.sh || { dice "ERRORE|tetto.sh illeggibile ($v)"; fine file; }; done
. $D/file/tetto.sh
dice "file|$N file al commit, impronte giuste|$(minuti)min"
M=${FNX_MASCHERA:-}; M=${M#*h}; TAGLIA="${FNX_CORE_X:-} ${FNX_CORE_Y:-} ${FNX_PAROLE:-} $M"
[[ "$TAGLIA" =~ ^[1-9][0-9]*\ [1-9][0-9]*\ [1-9][0-9]*\ [0-9a-f]+$ ]] || { dice "ERRORE|taglia non arrivata: $TAGLIA"; fine file; }
for c in "NX $FNX_CORE_X" "NY $FNX_CORE_Y" "W $FNX_PAROLE" "MEM_MASK 2048'h$M"; do
  sed -i "s/^\`define FNX4_${c% *} .*/\`define FNX4_$c/" $D/file/fnx4_sizes.vh
  [ "$(grep -cxF "\`define FNX4_$c" $D/file/fnx4_sizes.vh)" = 1 ] || { dice "ERRORE|taglia non scritta: $c"; fine file; }
done
dice "taglia|$FNX_CORE_X x $FNX_CORE_Y core|$FNX_PAROLE parole|maschera $M"
case "${FNX_CASSETTA:-}" in lut) STILE='"distributed"';; bram) STILE='"block"';; *) STILE="";; esac
[[ "${FNX_CODA:-}" =~ ^(256|512)$ && -n "$STILE" ]] && [[ "${FNX_STADI:-}" =~ ^([3-9]|1[0-4])$ && "${FNX_CORSIA:-}" =~ ^[01]$ ]] || { dice "ERRORE|forma dei core non arrivata: coda ${FNX_CODA:-}, cassetta ${FNX_CASSETTA:-}, stadi ${FNX_STADI:-}, corsia ${FNX_CORSIA:-}"; fine file; }
for c in "XF $FNX_CODA" "CAS_STYLE $STILE" "L $FNX_STADI" "LANE $FNX_CORSIA"; do
  sed -i "s/^\`define FNX4_${c% *} .*/\`define FNX4_$c/" $D/file/fnx4_sizes.vh
  [ "$(grep -cxF "\`define FNX4_$c" $D/file/fnx4_sizes.vh)" = 1 ] || { dice "ERRORE|forma non scritta: $c"; fine file; }
done
dice "forma|coda $FNX_CODA|cassetta $FNX_CASSETTA|stadi $FNX_STADI|corsia $FNX_CORSIA"
# la frequenza: un programma solo scrive il file che legge il circuito e i vincoli che legge Vivado
[[ "${FNX_MHZ:-}" =~ ^[1-9][0-9.]*$ ]] || { dice "ERRORE|frequenza dei core non arrivata: ${FNX_MHZ:-}"; fine file; }
{ python3 $D/file/make_clock.py --mhz $FNX_MHZ --out $D/file && python3 $D/file/make_clock.py --check --out $D/file; } > $D/clock.log 2>&1 || { dice "ERRORE|frequenza dei core non scritta: $(tail -1 $D/clock.log)"; fine file; }
dice "clock|chiesti $FNX_MHZ MHz per i core|$(grep -o 'FNXK_[A-Z0-9]* [0-9.]*' $D/file/fnxk_clock_cfg.vh | tr '\n' ' ')"

# solo con FNX_AFI: il file della sintesi va nel deposito. Che si possa scrivere si prova adesso, prima di pagare la build
AFI_BUILD=--no-encrypt
if [ -n "${FNX_AFI:-}" ]; then . $D/file/afi_on_machine.sh && afi_start || { dice "ERRORE|afi|manca afi_on_machine.sh"; fine afi; }; fi

# 2. Vivado, Python, kit AWS: tutto il passo (dnf, clone, hdk_setup.sh) sta in KIT_MAX_MIN
K0=$(date +%s); resto2() { local r=$(( KIT_MAX_MIN*60 - ($(date +%s) - K0) )); [ $r -gt 600 ] && r=600; [ $r -gt 0 ] || r=1; echo ${r}s; }
resto2_tutto() { local r=$(( KIT_MAX_MIN*60 - ($(date +%s) - K0) )); [ $r -gt 0 ] || r=1; echo ${r}s; }
S=${FNX_SETTINGS:-}; [ -n "$S" ] || S=$(ls -d /tools/Xilinx/*/Vivado/settings64.sh /tools/Xilinx/Vivado/*/settings64.sh /opt/Xilinx/*/Vivado/settings64.sh \
      /opt/Xilinx/Vivado/*/settings64.sh /opt/xilinx/*/Vivado/settings64.sh /opt/Xilinx/Vivado/settings64.sh 2>/dev/null | tail -1)
[ -n "$S" ] || S=$(find / -xdev -maxdepth 6 -name settings64.sh -path '*Vivado*' 2>/dev/null | sort | tail -1)
[ -n "$S" ] || { dice "ERRORE|settings64.sh di Vivado non trovato"; fine vivado; }
dice "vivado_settings|$S"
A=${FNX_AWS_FPGA:-$D/aws-fpga}; CL=$A/hdk/cl/examples/fnx_cl_f2
# un comando nell'ambiente del kit, come nella guida: Vivado, il Python scelto qui sotto, le variabili di
# hdk_setup.sh (che vale solo con source; -s = senza download), CL_DIR
# amb: solo letture brevi (versioni), dentro il tempo del passo 2: hdk_setup.sh può chiamare dnf (rilievo aperto 3, giro 2)
amb() { timeout -k 10 $(resto2) bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh -s >/dev/null 2>&1; export CL_DIR='$CL'; $1"; }
versione_py() { bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; python3 -c 'import sys; print(\"%d.%d\" % sys.version_info[:2])'" 2>/dev/null; }
py_buono() { case "$1" in 3.1[0-9]|3.[2-9][0-9]) return 0;; *) return 1;; esac; }
# gli script del kit vogliono Python >= 3.10 (User_Guide_AWS_EC2_FPGA_Development_Kit.md r. 201-205)
scegli_py() { local p q v
  for p in python3.13 python3.12 python3.11 python3.10; do
    q=$(bash -lc "source '$S' >/dev/null 2>&1; command -v $p" 2>/dev/null) || continue
    [ -n "$q" ] || continue
    v=$("$q" -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null)
    py_buono "$v" && { ln -sf "$q" $D/bin/python3; return 0; }
  done; return 1; }
PYV=$(versione_py)
if ! py_buono "$PYV"; then
  scegli_py || { timeout $(resto2) dnf -y install python3.11 > $D/dnf-python.log 2>&1; scegli_py; }
  PYV2=$(versione_py)
  if py_buono "$PYV2"; then dice "python|$PYV troppo vecchio, uso $(readlink $D/bin/python3) ($PYV2)"; PYV=$PYV2
  else dice "ERRORE|python|nessun Python >= 3.10 (python3 = $PYV): la build va avanti"; rm -f $D/bin/python3; fi
fi
command -v wget >/dev/null || { timeout $(resto2) dnf -y install wget > $D/dnf-wget.log 2>&1; command -v wget >/dev/null || dice "ERRORE|wget mancante e non installato: hdk_setup.sh non scarica i file della shell"; }
if [ -z "${FNX_AWS_FPGA:-}" ]; then
  ( git init -q $A && cd $A && git remote add origin https://github.com/aws/aws-fpga.git &&
    git sparse-checkout set --cone hdk shared sdk &&
    timeout $(resto2) git fetch -q --depth 1 origin $AWS_COMMIT && git checkout -q FETCH_HEAD ) > $D/git.log 2>&1 \
    || { dice "ERRORE|aws-fpga non scaricato: $(tail -1 $D/git.log | cut -c1-150)"; fine rete; }
fi
[ "$(git -C $A rev-parse HEAD 2>/dev/null)" = $AWS_COMMIT ] || { dice "ERRORE|aws-fpga non al commit $AWS_COMMIT"; fine commit; }
# hdk_setup.sh con i download: file della shell da S3, IP e HLx con git LFS
timeout -k 2m $(resto2_tutto) bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh; echo FNX_RC=\$?" > $D/kit.log 2>&1
grep -q 'AWS HDK setup PASSED' $D/kit.log || { dice "ERRORE|kit|hdk_setup.sh non passato ($(grep -m1 -o 'FNX_RC=[0-9]*' $D/kit.log || echo 'tempo scaduto'))"; copia <(grep -E 'ERROR|rror:' $D/kit.log) kit_log 6; }
IP=$A/hdk/common/ip
IPC=$(git -C $IP rev-parse HEAD 2>/dev/null || echo assente); IPV=$(cat $IP/VIVADO_VERSION 2>/dev/null | xargs)
# hdk_setup.sh non controlla l'esito di git lfs pull: i file rimasti puntatori ("-" in git lfs ls-files) si contano qui
LFS=$(git -C $IP lfs ls-files 2>/dev/null | awk '$2 == "-"' | wc -l); LFS_TOT=$(git -C $IP lfs ls-files 2>/dev/null | wc -l)
SHELL_DCP=$A/hdk/common/shell_stable/build/checkpoints/from_aws/cl_bb_routed.xdma_shell.dcp
dice "kit|ip=${IPC:0:12}$([ "$IPC" = $IP_ATTESO ] && echo ' (quello fissato)' || echo ' (DIVERSO da 6d32be97)')|ip_vivado=$IPV|lfs_puntatori=$LFS/$LFS_TOT|shell_dcp=$(du -m $SHELL_DCP 2>/dev/null | cut -f1)MB|$(amb 'vivado -version' 2>/dev/null | head -1 | cut -c1-40)|python=$(amb 'python3 --version' 2>&1 | tail -1)|disco_libero=$(df -h --output=avail / | tail -1 | xargs)|$(minuti)min"
# senza il file VIVADO_VERSION giusto hdk_setup.sh esce (r. 242-249) prima di esportare HDK_IP_SRC_DIR e HDK_BD_*
# (r. 257-259), che build_all.tcl vuole: niente build. Con i soli puntatori LFS la build va avanti
# (non legge i file delle IP).
[ "$IPV" = 2025.2 ] || { dice "ERRORE|kit|IP della CL assenti o di un'altra versione ('$IPV'): hdk_setup.sh si ferma prima delle variabili delle IP, niente build"; fine kit; }
if [ "$LFS" != 0 ] || [ "$LFS_TOT" = 0 ]; then
  dice "ERRORE|kit|IP della CL non scaricate ($LFS puntatori LFS su $LFS_TOT): la build va avanti (non legge i file delle IP)"; fi
[ -s $SHELL_DCP ] || { dice "ERRORE|kit|manca $SHELL_DCP: niente build"; fine kit; }

# 3. la CL nuova, con lo strumento del kit (cerca il modello dalla radice git della cartella corrente)
timeout -k 1m ${CL_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A/hdk/cl/examples' && python3 create_new_cl.py --new_cl_name fnx_cl_f2" > $D/cl.log 2>&1
[ -f $CL/design/fnx_cl_f2.sv ] && [ -f $CL/build/scripts/aws_build_dcp_from_cl.py ] \
  || { dice "ERRORE|cl|create_new_cl.py non ha creato la cartella: $(tail -1 $D/cl.log | cut -c1-150)"; fine cl; }
for f in exchange_ocl_tap.sv exchange_shell.sv exchange_skid.sv fnx4_alu.sv fnx4_cl.sv fnx4_consegna.sv fnx4_core.sv fnx4_macchina.sv fnx4_passo.sv fnx4_per_cl.sv fnx4_raccolta.sv fnx4_sizes.vh fnx5_crossing.sv fnx5_lane.sv fnx_cl_f2.sv fnx_cl_f2_defines.vh fnx_nodo.sv fnxk_clock.sv fnxk_clock_cfg.vh fnxk_control.sv fnxk_cross.sv fnxk_crossing.sv fnxk_flush.sv fnxs_crc.svh fnxs_exchange.sv fnxs_receive.sv fnxs_send.sv rf_diviso_rete256_lutram.v; do
  cp $D/file/$f $CL/design/ || { dice "ERRORE|cl|copia di $f"; fine cl; }
done
dice "cl|$CL|$(minuti)min"
(cd $CL/design && ls | tr '\n' ' ' | fold -sw 240; echo) | while read -r r; do dice "design|$r"; done

# la memoria: quanta ne resta libera al minimo, il picco che Vivado scrive nel suo log, e i programmi che il sistema ha fermato perché era finita
uccisi() { dmesg 2>/dev/null | grep -aiE 'out of memory: killed process'; }
UCCISI=$(uccisi | wc -l)
libera() { local a m=""; while :; do
  a=$(awk '/^MemAvailable:/{print int($2/1024)}' /proc/meminfo); [ -z "$m" ] || [ "$a" -lt "$m" ] && { m=$a; echo $m > $D/libera.txt; }
  sleep 5; done; }
memoria() { # $1 passo, $2 log di Vivado; esce con 0 se in questo passo il sistema ha fermato un programma per la memoria
  local p n; p=$(grep -aho 'Memory (MB): peak = [0-9]*' "$2" 2>/dev/null | awk '$5 + 0 > m {m = $5 + 0} END {print m ? m : "non letto"}')
  dice "memoria_vivado|$1|picco scritto da Vivado, MB: $p|libera al minimo durante la build, MB: $(cat $D/libera.txt 2>/dev/null || echo non letta)|totale, MB: $(awk '/^MemTotal:/{print int($2/1024)}' /proc/meminfo)"
  n=$(uccisi | wc -l); [ $n -gt $UCCISI ] || return 1
  copia <(uccisi | tail -n +$((UCCISI+1))) "memoria_finita|$1" 3; UCCISI=$n; }

# i vincoli del clock dei core dove il kit li legge, e il controllo dentro i suoi script: se manca qualcosa Vivado si ferma, prima di piazzare
python3 $D/file/kit_clock.py $A $CL $D/file $FNX_MHZ $([ "${FNX_MMCM_CASCADE:-0}" = 1 ] && echo cascade) > $D/kit_clock.log 2>&1 || { dice "ERRORE|clock_kit|kit_clock.py: $(tail -1 $D/kit_clock.log)"; fine cl; }
dice "clock_kit|$(tail -1 $D/kit_clock.log)"
[ -z "${FNX_AFI:-}" ] || afi_key

# avanzamento di un passo lungo: ogni FNX_PASSO_S secondi, se è cambiato, l'esito di un comando
sorveglia() { # $1 pid, $2 etichetta, $3 comando
  local ultimo="" s
  while kill -0 $1 2>/dev/null; do
    sleep ${FNX_PASSO_S:-300}
    s=$(eval "$3" 2>/dev/null | tail -1)
    [ -n "$s" ] && [ "$s" != "$ultimo" ] && { dice "$2|$(minuti)min|$s"; ultimo=$s; }
  done; }

# 4. build di AWS, da $CL_DIR/build/scripts (aws_build_dcp_from_cl.py vuole la cartella corrente dentro CL_DIR e
# Vivado legge build_all.tcl dalla cartella corrente). Senza cifratura (tranne FNX_AFI=cifrato): gli errori di sintesi restano leggibili.
K=$CL/build/checkpoints; B=saltata
if true; then
  dice "build_inizio|$(minuti)min|massimo ${BUILD_MAX_MIN}min"
  libera & LV=$!
  timeout -k 2m ${BUILD_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh -s >/dev/null 2>&1; export CL_DIR='$CL'; cd '$CL/build/scripts' && ./aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell $AFI_BUILD -t fnx" > $D/build.log 2>&1 &
  P=$!; sorveglia $P build_avanzamento "ls -t $K/*.dcp | head -1 | xargs -r basename" & SV=$!
  wait $P; rc=$?; kill $SV 2>/dev/null
  FATTI=$(for s in post_synth post_link post_opt post_place post_phys_opt post_route post_route.VIOLATED; do [ -f $K/fnx_cl_f2.fnx.$s.dcp ] && printf '%s ' $s; done)
  kill $LV 2>/dev/null; B=codice_$rc; [ $rc = 124 ] || [ $rc = 137 ] && B=tempo_scaduto
  memoria build $CL/build/scripts/fnx.vivado.log && [ $rc != 0 ] && [ $B != tempo_scaduto ] && B=memoria_finita
  dice "build|$B|$(minuti)min|dcp: ${FATTI:-nessuno}"
  copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $CL/build/scripts/fnx.vivado.log 2>/dev/null | awk '/^ERROR/{print; next} /\[(Route|Place) /{a[m++] = $0; next} {r[n++] = $0} END {for (i = 0; i < m; i++) print a[i]; for (i = 0; i < n; i++) print r[i]}') build_errore 15
  copia <(grep -ah '^FNXK CROSSING' $CL/build/scripts/fnx.vivado.log 2>/dev/null) passaggio 12
  [ $rc = 0 ] || copia <(tail -n 15 $D/build.log) build_uscita 15
  [ -z "${FNX_AFI:-}" ] || afi_saved $rc
fi

# 5. rapporti sui DCP che ci sono (anche se la build è stata fermata dal tempo massimo); mai due Vivado insieme
if ls $K/fnx_cl_f2.fnx.*.dcp >/dev/null 2>&1; then
  mkdir -p $D/rapporti
  timeout -k 2m ${RAPPORTI_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; cd '$D' && vivado -mode batch -nojournal -log '$D/rapporti.vivado.log' -source '$D/file/rapporti.tcl' -tclargs '$K' fnx_cl_f2 fnx '$D/rapporti' $TAGLIA $FNX_MHZ $FNX_CODA $FNX_CASSETTA $FNX_STADI $FNX_CORSIA" > $D/rapporti.out 2>&1
  rc=$?
  grep -a '^FNX|' $D/rapporti.out | cut -c1-300 | tee -a $LOG >> $CON
  dice "rapporti|codice=$rc|$(minuti)min"
  for r in util_synth util_cl; do
    copia <(grep -E '^\| +(CLB LUTs|CLB Registers|LUT as Logic|LUT as Memory|Block RAM Tile|URAM|DSPs)' $D/rapporti/$r.rpt 2>/dev/null | tr -s ' ') $r 12
  done
  memoria rapporti $D/rapporti.vivado.log
  copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $D/rapporti.vivado.log 2>/dev/null) rapporti_errore 15
fi
# le risorse pezzo per pezzo, dalla gerarchia: nome | modulo | LUT | logica | LUTRAM | SRL | FF | RAMB36 | RAMB18 | ...; dei 64 core uno solo
copia <(awk -F'|' '{ n = $2; gsub(/ /, "", n) } n ~ /^(Instance|u_exchange|u_fnx|u_m|u_m4|u_passo|u_raccolta|u_consegna|g_lane\.u_lane|u_crossing|g_core\[0\]\.u_core|u_rf|u_alu|g_core\[0\]\.u_nodo)$/ && !v[n]++' $D/rapporti/util_pezzi.rpt 2>/dev/null | tr -s ' ') util_pezzi 20
# la riga Slack dei 10 percorsi peggiori che la build ha scritto
for r in $CL/build/reports/*_timing.rpt; do
  [ -f "$r" ] && copia <(grep -m1 -E '^Slack' "$r" | tr -s ' ') "slack|$(basename $r)" 1
done
[ -z "${FNX_AFI:-}" ] || { afi_prove; afi_copy; }
fine "build=$B"
