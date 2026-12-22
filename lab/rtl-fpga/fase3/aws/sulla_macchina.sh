#!/bin/bash
# Fase 3, P10: gira sulla m7i.4xlarge (root), lanciato dallo user-data di lancia.sh, che ha già messo i due freni
# (shutdown -h +TETTO_MIN e poweroff -f) e ha controllato lo sha256 di questo file. Piano:
# docs/rtl-fpga/fase3/P10-kit-sintesi-piano.md §4. Prima la simulazione della CL con il kit AWS (XSIM), poi la build
# di AWS (Vivado), poi i rapporti dei DCP. Scrive righe "FNX|..." sulla console seriale, che raccogli.sh legge con
# get-console-output. Dopo FNX|FINE resta accesa fino al tetto (o fino a raccogli.sh, che la termina).
# Dallo user-data: FNX_SHA, FNX_IMPRONTE ("sha256 percorso;" dei file al commit), FNX_T0 (avvio dello user-data),
# FNX_SOLO_SIM (1 = niente build, piano B della §7). Solo per le prove su questa macchina (test_macchina.sh):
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
  dice "FINE|$(minuti)min|$1|righe=$((r+1))|errori=$e"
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
[ $N -ge 11 ] || { dice "ERRORE|solo $N file nelle impronte (attesi 11)"; fine file; }
for v in TETTO_MIN KIT_MAX_MIN; do grep -qE "^$v=[0-9]+$" $D/file/tetto.sh || { dice "ERRORE|tetto.sh illeggibile ($v)"; fine file; }; done
for v in CL_MAX_MIN SIM_MAX_MIN BUILD_MAX_MIN RAPPORTI_MAX_MIN; do grep -qE "^$v=[0-9.]+$" $D/file/tetto.sh || { dice "ERRORE|tetto.sh illeggibile ($v)"; fine file; }; done
. $D/file/tetto.sh
dice "file|$N file al commit, impronte giuste|$(minuti)min"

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
SIM_OK=si; PYV=$(versione_py)
if ! py_buono "$PYV"; then
  scegli_py || { timeout $(resto2) dnf -y install python3.11 > $D/dnf-python.log 2>&1; scegli_py; }
  PYV2=$(versione_py)
  if py_buono "$PYV2"; then dice "python|$PYV troppo vecchio, uso $(readlink $D/bin/python3) ($PYV2)"; PYV=$PYV2
  else dice "ERRORE|python|nessun Python >= 3.10 (python3 = $PYV): simulazione saltata, la build va avanti"; SIM_OK=no; rm -f $D/bin/python3; fi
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
# (r. 257-259), che build_all.tcl vuole: né simulazione né build. Con i soli puntatori LFS la build va avanti
# (non legge i file delle IP), la simulazione no.
[ "$IPV" = 2025.2 ] || { dice "ERRORE|kit|IP della CL assenti o di un'altra versione ('$IPV'): hdk_setup.sh si ferma prima delle variabili delle IP, niente simulazione né build"; fine kit; }
if [ "$LFS" != 0 ] || [ "$LFS_TOT" = 0 ]; then
  dice "ERRORE|kit|IP della CL non scaricate ($LFS puntatori LFS su $LFS_TOT): simulazione saltata, la build va avanti (non legge i file delle IP)"; SIM_OK=no; fi
[ -s $SHELL_DCP ] || { dice "ERRORE|kit|manca $SHELL_DCP: niente build"; fine kit; }

# 3. la CL nuova, con lo strumento del kit (cerca il modello dalla radice git della cartella corrente)
timeout -k 1m ${CL_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A/hdk/cl/examples' && python3 create_new_cl.py --new_cl_name fnx_cl_f2" > $D/cl.log 2>&1
[ -f $CL/design/fnx_cl_f2.sv ] && [ -f $CL/verif/scripts/Makefile.tests ] && [ -f $CL/build/scripts/aws_build_dcp_from_cl.py ] \
  || { dice "ERRORE|cl|create_new_cl.py non ha creato la cartella: $(tail -1 $D/cl.log | cut -c1-150)"; fine cl; }
for f in fnx_cl_f2.sv fnx_cl_f2_defines.vh fnx_cl.sv fnx_macchina.sv fnx_nodo.sv fnx_core.sv rf_diviso_rete256_lutram.v; do
  cp $D/file/$f $CL/design/ || { dice "ERRORE|cl|copia di $f"; fine cl; }
done
cp $D/file/fnx_cl_f2_base_test.sv $CL/verif/tests/fnx_cl_f2_base_test.sv
printf 'run -all\nquit\n' > $CL/verif/scripts/waves.tcl   # quello copiato fa add_wave /: tutti i segnali dei 64 core
grep -q '^fnx_cl_f2_base_test: all' $CL/verif/scripts/Makefile.tests || { dice "ERRORE|cl|Makefile.tests senza fnx_cl_f2_base_test"; SIM_OK=no; }
# la traccia: il test la legge da /root/fnx/traccia.txt (percorso fisso nel test, FNX_TRACCIA)
zcat $D/file/traccia.txt.gz > $D/traccia.txt || { dice "ERRORE|cl|traccia non decompressa"; SIM_OK=no; }
dice "cl|$CL|design: $(cd $CL/design && ls | tr '\n' ' ')|traccia $(head -1 $D/traccia.txt)|$(minuti)min"

# avanzamento di un passo lungo: ogni FNX_PASSO_S secondi, se è cambiato, l'esito di un comando
sorveglia() { # $1 pid, $2 etichetta, $3 comando
  local ultimo="" s
  while kill -0 $1 2>/dev/null; do
    sleep ${FNX_PASSO_S:-300}
    s=$(eval "$3" 2>/dev/null | tail -1)
    [ -n "$s" ] && [ "$s" != "$ultimo" ] && { dice "$2|$(minuti)min|$s"; ultimo=$s; }
  done; }

# 4. simulazione: make del kit con XSIM, da $CL_DIR/verif/scripts (il kit controlla $(PWD), mai make -C)
SIM=saltata
if [ $SIM_OK = si ]; then
  dice "sim_inizio|$(minuti)min|massimo ${SIM_MAX_MIN}min"
  rm -f $D/avanzamento.txt
  timeout -k 2m ${SIM_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh -s >/dev/null 2>&1; export CL_DIR='$CL'; cd '$CL/verif/scripts' && make fnx_cl_f2_base_test AXI_MEMORY_MODEL=1" > $D/sim.log 2>&1 &
  P=$!; sorveglia $P sim_avanzamento "grep -E '^(INIZIO|AVANZAMENTO|FINE)' $D/avanzamento.txt" & SV=$!
  wait $P; rc=$?; kill $SV 2>/dev/null
  # l'esito si prende dal file del test: il codice di make non dice niente (xsim è in una pipe)
  F=$(grep -m1 '^FINE|' $D/avanzamento.txt 2>/dev/null)
  if [ -n "$F" ] && [[ "$F" == FINE\|errori=0\|* ]] && grep -q '\*\*\* TEST PASSED \*\*\*' $D/sim.log; then SIM=PASS
  elif [ -n "$F" ]; then SIM=FAIL
  elif [ $rc = 124 ] || [ $rc = 137 ]; then SIM=TEMPO_SCADUTO
  else SIM=NON_FINITA; fi
  dice "sim|esito=$SIM|codice=$rc|$(minuti)min|${F:-nessuna riga FINE}"
  copia <(grep -E '^(INIZIO|AVANZAMENTO)' $D/avanzamento.txt 2>/dev/null | tail -1) sim_ultima 1
  copia <(grep '^ERRORE|' $D/avanzamento.txt 2>/dev/null) sim_differenza 6
  copia <(grep -E '^(ERROR|FATAL|Fatal|CRITICAL WARNING)' $D/sim.log) sim_errore 15
  [ $SIM = PASS ] || copia <(tail -n 15 $D/sim.log) sim_uscita 15
else dice "salto|simulazione|python o IP"; fi

# 5. build di AWS, da $CL_DIR/build/scripts (aws_build_dcp_from_cl.py vuole la cartella corrente dentro CL_DIR e
# Vivado legge build_all.tcl dalla cartella corrente). Senza cifratura: gli errori di sintesi restano leggibili.
K=$CL/build/checkpoints; B=saltata
if [ "${FNX_SOLO_SIM:-0}" = 1 ]; then dice "salto|build|FNX_SOLO_SIM=1"
else
  dice "build_inizio|$(minuti)min|massimo ${BUILD_MAX_MIN}min"
  timeout -k 2m ${BUILD_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; export PATH='$D/bin':\$PATH; cd '$A' && source hdk_setup.sh -s >/dev/null 2>&1; export CL_DIR='$CL'; cd '$CL/build/scripts' && ./aws_build_dcp_from_cl.py -c fnx_cl_f2 -m xdma_shell --no-encrypt -t fnx" > $D/build.log 2>&1 &
  P=$!; sorveglia $P build_avanzamento "ls -t $K/*.dcp | head -1 | xargs -r basename" & SV=$!
  wait $P; rc=$?; kill $SV 2>/dev/null
  FATTI=$(for s in post_synth post_link post_opt post_place post_phys_opt post_route post_route.VIOLATED; do [ -f $K/fnx_cl_f2.fnx.$s.dcp ] && printf '%s ' $s; done)
  B=codice_$rc; [ $rc = 124 ] || [ $rc = 137 ] && B=tempo_scaduto
  dice "build|$B|$(minuti)min|dcp: ${FATTI:-nessuno}"
  copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $CL/build/scripts/fnx.vivado.log 2>/dev/null) build_errore 15
  [ $rc = 0 ] || copia <(tail -n 15 $D/build.log) build_uscita 15
fi

# 6. rapporti sui DCP che ci sono (anche se la build è stata fermata dal tempo massimo); mai due Vivado insieme
if ls $K/fnx_cl_f2.fnx.*.dcp >/dev/null 2>&1; then
  mkdir -p $D/rapporti
  timeout -k 2m ${RAPPORTI_MAX_MIN}m bash -lc "source '$S' >/dev/null 2>&1; cd '$D' && vivado -mode batch -nojournal -log '$D/rapporti.vivado.log' -source '$D/file/rapporti.tcl' -tclargs '$K' fnx_cl_f2 fnx '$D/rapporti'" > $D/rapporti.out 2>&1
  rc=$?
  grep -a '^FNX|' $D/rapporti.out | cut -c1-300 | tee -a $LOG >> $CON
  dice "rapporti|codice=$rc|$(minuti)min"
  for r in util_synth util_cl; do
    copia <(grep -E '^\| +(CLB LUTs|CLB Registers|LUT as Logic|LUT as Memory|Block RAM Tile|URAM|DSPs)' $D/rapporti/$r.rpt 2>/dev/null | tr -s ' ') $r 12
  done
  copia <(grep -h -E '^(ERROR|CRITICAL WARNING)' $D/rapporti.vivado.log 2>/dev/null) rapporti_errore 15
fi
# la riga Slack dei 10 percorsi peggiori che la build ha scritto
for r in $CL/build/reports/*_timing.rpt; do
  [ -f "$r" ] && copia <(grep -m1 -E '^Slack' "$r" | tr -s ' ') "slack|$(basename $r)" 1
done
fine "sim=$SIM|build=$B"
