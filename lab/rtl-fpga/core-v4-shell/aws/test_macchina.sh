#!/bin/bash
# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/test_macchina.sh: non si cambia a mano): prova su questa macchina (gratis) dello user-data di lancia.sh e di sulla_macchina.sh, senza AWS e senza
# Vivado . Veri: il kit AWS al commit c0671419 (hdk_setup.sh,
# create_new_cl.py, Makefile della simulazione, generate_sim_file_list.py, cl_ports_gen.pl, aws_build_dcp_from_cl.py),
# git e i sottomoduli delle IP (rete), rapporti.tcl (in tclsh 8.6 con i comandi di Vivado finti). Finti: vivado, xsc,
# xvlog, xelab, xsim, compile_cl_ips.py (qui le IP sono puntatori LFS), wget (i file della shell da S3), git-lfs pull e
# ls-files, dnf, shutdown, poweroff. I finti scrivono DCP e rapporti finti secondo il caso.
# Uso: bash test_macchina.sh [caso ...]   (senza argomenti tutti i casi)
set -uo pipefail
read -r CX CY PAROLE MASCHERA MHZ CODA CASSETTA STADI CORSIA <<<"${TAGLIA:-4 2 32768 41}"; MHZ=${MHZ:-187.5}; CODA=${CODA:-256}; CASSETTA=${CASSETTA:-lut}; STADI=${STADI:-5}; CORSIA=${CORSIA:-1}; MASCHERA="2048'h$MASCHERA"
QUI=$(cd "$(dirname "$0")" && pwd); RADICE=$(cd "$QUI/../../../.." && pwd)
COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063
BASE=${FNX_KIT_BASE:-/tmp/p10/af-p10}
TCLSH=${FNX_TCLSH:-/home/claude/strumenti/inst-tcl/bin/tclsh8.6}
[ -x $TCLSH ] || { echo "manca tclsh 8.6 ($TCLSH)"; exit 1; }
if [ ! -d $BASE ]; then   # clone del kit al commit con i due sottomoduli, una volta sola (senza LFS)
  ( set -e; git init -q $BASE; cd $BASE; git remote add origin https://github.com/aws/aws-fpga.git
    git sparse-checkout set --cone hdk shared sdk; git fetch -q --depth 1 origin $COMMIT; git checkout -q FETCH_HEAD
    GIT_LFS_SKIP_SMUDGE=1 git submodule update --init hdk/common/ip hdk/common/shell_stable/hlx ) || { echo "clone del kit fallito"; exit 1; }
fi
[ "$(git -C $BASE rev-parse HEAD)" = $COMMIT ] || { echo "kit in $BASE non al commit"; exit 1; }
T=$(mktemp -d /tmp/v4-macchina.XXXX); ok=1
[ -n "${FNX_TIENI:-}" ] && echo "cartella della prova: $T" || trap 'rm -rf "$T"' EXIT
VERA_LFS=$(command -v git-lfs)

# --- finti comuni (in $T/bin, primi nel PATH anche dentro bash -lc, perché il settings64.sh finto li rimette primi;
# wget a parte in $T/wgetbin, che il caso "senza wget" toglie dal PATH) ---
mkdir -p $T/bin $T/wgetbin $T/viv/bin $T/viv/data/xsim $T/vecchio
echo "; xsim.ini finto" > $T/viv/data/xsim/xsim.ini
printf '#!/bin/sh\necho "[    1.0] Out of memory: Killed process 1 (prima) total-vm:1kB"; cat %s/dmesg.log 2>/dev/null; exit 0\n' $T > $T/bin/dmesg
for c in shutdown poweroff; do printf '#!/bin/sh\necho "%s $*" >> %s/freni.log\n' $c $T > $T/bin/$c; done
cat > $T/bin/curl <<EOS
#!/bin/bash
case "\$*" in *meta-data*) echo m7i.4xlarge;;
  *aws/sulla_macchina.sh*) o=""; while [ \$# -gt 0 ]; do [ "\$1" = -o ] && o=\$2; shift; done
     cp "\$(cat $T/repo_curl)/lab/rtl-fpga/core-v4-shell/aws/sulla_macchina.sh" "\$o";;
  *raw.githubusercontent.com*) [ -f $T/curl_lento ] && { sleep 600 & echo \$! >> $T/pid_finti; wait; }; exit 22;;
  *) echo "curl finto: \$*" >&2; exit 1;; esac
EOS
cat > $T/bin/dnf <<EOS
#!/bin/bash
echo "dnf \$*" >> $T/dnf.log
[ -f $T/dnf_fallisce ] && exit 1
[ -f $T/dnf_lento ] && { sleep 600 & echo \$! >> $T/pid_finti; wait; }
case "\$*" in *python3.11*) ln -sf /usr/bin/python3.11 $T/vecchio/python3.11;;
  *wget*) printf '#!/bin/sh\nexec $T/wgetbin/wget "\$@"\n' > $T/sistema/wget; chmod +x $T/sistema/wget;; esac
EOS
python3 - "$QUI/../../core-v4-shell/aws/shell_clocks.txt" $T/shell.dcp <<'EOP'
import sys, zipfile
names = [x for x in open(sys.argv[1], encoding='utf-8').read().split('\n') if x and x[0] != '#']
with zipfile.ZipFile(sys.argv[2], 'w') as z:
    z.writestr('top_late.xdc', ''.join(f'create_generated_clock -name {x} -source [get_pins x/I] [get_pins x/O]\n' for x in names))
    z.writestr('top.xn', bytes(1990000))
EOP
cat > $T/wgetbin/wget <<EOS
#!/bin/bash
# file della shell "da S3": un DCP finto e il suo sha256
while [ \$# -gt 0 ]; do [ "\$1" = -O ] && O=\$2; shift; done
case "\$O" in *.sha256) sha256sum "\${O%.sha256}" > "\$O";; *) cp $T/shell.dcp "\$O";; esac
EOS
cat > $T/bin/git-lfs <<EOS
#!/bin/bash
case "\$1" in
  pull) [ -f $T/lfs_puntatori ] && exit 2; exit 0;;
  ls-files) $VERA_LFS ls-files | head -5 | if [ -f $T/lfs_puntatori ]; then cat; else sed 's/ - / * /'; fi;;
  *) exec $VERA_LFS "\$@";;
esac
EOS
# Vivado finto: settings64.sh, vivado, xsc, xvlog, xelab, xsim
cat > $T/viv/settings64.sh <<EOS
export XILINX_VIVADO=$T/viv
export PATH=$T/bin:$T/viv/bin:\$PATH
[ -f $T/py_vecchio ] && export PATH=$T/vecchio:\$PATH
EOS
cat > $T/viv/bin/vivado <<'EOS'
#!/bin/bash
T=__T__
[ "$1" = -version ] && { echo "vivado v2025.2 (64-bit)"; echo "Tool Version Limit: 2025.11"; exit 0; }
echo "vivado $* | pwd=$PWD | shell=${SHELL_MODE:-} encrypt=${ENCRYPT:-} cl=${CL:-}" >> $T/vivado.log
SRC=""; LOGF=""; while [ $# -gt 0 ]; do case $1 in -source) SRC=$2; shift;; -log) LOGF=$2; shift;; -tclargs) shift; break;; esac; shift; done
case "$SRC" in
  build_all.tcl)
    [ -f ./build_all.tcl ] || { echo "ERROR: [Common 17-69] Command failed: File 'build_all.tcl' does not exist"; exit 1; }
    [ -n "${CL_DIR:-}" ] && [ -n "${BUILD_TAG:-}" ] || { echo "ERROR: CL_DIR o BUILD_TAG mancanti"; exit 1; }
    { for k in $(seq 20); do echo "CRITICAL WARNING: [Constraints 18-1056] finto"; done; echo "CRITICAL WARNING: [Route 35-7] finto"; } > $LOGF
    for k in 9000.500 41234.567 40000.1; do echo "x_design: Time (s): cpu = 00:00:01 ; elapsed = 00:00:01 . Memory (MB): peak = $k ; gain = 0.000 ; free physical = 9 ; free virtual = 9"; done >> $LOGF
    [ -f $T/vincoli_sbagliati ] && { echo "FNXK CROSSING WRONG (after the synthesis): the cores have 0 clocks" >> $LOGF; echo "ERROR: [Common 17-39] finto"; exit 1; }
    sed -n "s/^fnxk_check_or_stop \([0-9.]*\) {\(.*\)}$/FNXK CROSSING OK (\2): cores at \1 MHz/p" synth_fnx_cl_f2.tcl build_level_1_cl.tcl >> $LOGF
    K=$CL_DIR/build/checkpoints; R=$CL_DIR/build/reports; mkdir -p $K $R
    M=$(cat $T/modo_build 2>/dev/null || echo intera)
    for s in post_synth post_link post_opt post_place post_phys_opt; do
      echo "DCP $s" > $K/fnx_cl_f2.$BUILD_TAG.$s.dcp
      [ $s = post_opt ] && printf 'Slack (VIOLATED) :        -0.312ns  (required time - arrival time)\n' > $R/fnx_cl_f2.$BUILD_TAG.post_opt_timing.rpt
      [ $M = lenta ] && [ $s = post_place ] && { echo "[ 9999.2] Out of memory: Killed process 2 (altro) total-vm:1kB" >> $T/dmesg.log; sleep 600 & echo $! >> $T/pid_finti; wait; }
      [ $M = memoria ] && [ $s = post_opt ] && echo "[ 9999.1] Out of memory: Killed process $$ (vivado) total-vm:70000000kB, anon-rss:62000000kB" >> $T/dmesg.log
      [ $M = memoria ] || [ $M = uccisa ] && [ $s = post_opt ] && kill -9 $$
      [ $M = fino_opt ] && [ $s = post_opt ] && { echo "ERROR: [Place 30-487] finto" >> $LOGF; exit 1; }
      [ $M = mmcm ] && [ $s = post_opt ] && { echo "ERROR: [Place 30-718] Sub-optimal placement for an MMCM/PLL-BUFGCE-MMCM/PLL cascade pair" >> $LOGF; exit 1; }
      [ $M = fino_phys_opt ] && [ $s = post_phys_opt ] && { echo "ERROR: [Route 35-1] finto" >> $LOGF; exit 1; }
    done
    case $M in violata) echo "DCP" > $K/fnx_cl_f2.$BUILD_TAG.post_route.VIOLATED.dcp;;
      rotta) echo "ROTTO" > $K/fnx_cl_f2.$BUILD_TAG.post_route.dcp;;
      *) echo "DCP" > $K/fnx_cl_f2.$BUILD_TAG.post_route.dcp;; esac
    printf 'Slack (MET) :        0.051ns  (required time - arrival time)\n' > $R/fnx_cl_f2.$BUILD_TAG.post_route_timing.rpt
    exit 0;;
  */rapporti.tcl)
    [ -f $T/rapporti_lento ] && { sleep 600 & echo $! >> $T/pid_finti; wait; }
    { echo "set argv [list $*]"; echo "set T $T; set DESIGN $T/af/hdk/cl/examples/fnx_cl_f2/design"; echo "source $T/stub.tcl"; echo "source $SRC"; } > $T/rapporti_avvio.tcl
    exec __TCLSH__ $T/rapporti_avvio.tcl;;
  *) echo "vivado finto: -source $SRC inatteso"; exit 1;;
esac
EOS
sed -i "s|__T__|$T|; s|__TCLSH__|$TCLSH|" $T/viv/bin/vivado
cat > $T/stub.tcl <<'EOS'
proc version {args} { return "v2025.2 (finto)" }
proc open_checkpoint {f} { set fd [open $f]; set c [read $fd]; close $fd
  if {[string match *ROTTO* $c]} { error "ERROR: \[Project 1-581\] checkpoint finto rotto" }; set ::aperto [file tail $f] }
proc close_design {} {}
proc close_project {} {}
proc report_utilization {args} {
  if {[lsearch $args -hierarchical] >= 0} { set fd [open [lindex $args end] w]; set r {fnx_cl_f2 WRAPPER/CL u_exchange u_fnx u_m u_m4}
    for {set k 0} {$k < 64} {incr k} { lappend r "g_core\[$k\].u_core" u_alu u_rf cp0 "g_core\[$k\].u_nodo" }; lappend r u_consegna u_passo u_raccolta g_lane.u_lane u_crossing
    foreach n $r { puts $fd "|         $n |  mod |  1271 |" }; close $fd; return }
  set f [lindex $args [expr {[lsearch $args -file] + 1}]]; set fd [open $f w]
  if {[lsearch $args -pblocks] >= 0} { puts $fd "| CLB LUTs | 0 | 0 | 353000 | 0 | 0 | 0 | 1000000 | 35.30 |" } else {
    puts $fd "| CLB LUTs* | 341312 | 0 | 0 | 1303680 | 26.18 |"; puts $fd "| Block RAM Tile | 1280 | 0 | 0 | 2016 | 63.49 |" }
  close $fd }
proc get_pblocks {args} { return pblock_CL }
proc report_timing_summary {args} { set fd [open [lindex $args [expr {[lsearch $args -file] + 1}]] w]; puts $fd finto; close $fd }
# il circuito finto ha i core scritti nel file della cartella design/, come quello vero
proc misura {n} { set fd [open $::DESIGN/fnx4_sizes.vh]; set t [read $fd]; close $fd; regexp -line "^`define FNX4_$n (?:2048'h)?(.*)$" $t -> v; return $v }
proc report_route_status {args} {
  if {[set i [lsearch $args -file]] >= 0} { set fd [open [lindex $args $i+1] w]; puts $fd "  # of routable nets... : 9 :"; close $fd; return }
  return [expr {[lindex $args end] eq "ROUTED_FULLY"}] }
proc get_cells {args} { set r {}
  foreach n [list u_passo/t_reg u_raccolta/riga_reg {g_core[0].u_core/cas_q_reg} "g_core\[0\].u_core/st_val_reg\[[expr {[misura L] < 5 ? 2 : 3}]\]"] { lappend r WRAPPER/CL/u_fnx/u_m/u_m4/$n }
  set m 0x[misura MEM_MASK]; set dati [expr {max(1, [misura W] / 16384)}]
  for {set k 0} {$k < [misura NX] * [misura NY]} {incr k} {
    lappend r "WRAPPER/CL/u_fnx/u_m/u_m4/g_core\[$k\].u_core/im_reg_uram_0"
    set c "WRAPPER/CL/u_fnx/u_m/u_m4/g_core\[$k\].u_core"; lappend r $c/cas_reg_[expr {([misura CAS_STYLE] eq {"block"}) != [file exists $::T/forma_sbagliata] ? {bram} : {lutram}}]_0 $c/xf_reg_lutram_0 "$c/x_w_reg\[[expr {[misura XF] == 256 ? 8 : 9}]\]"
    set u [expr {[misura L] - 1}]; lappend r [expr {$u == 2 ? "$c/st_val_reg\[2\]\[3\]" : "$c/g_st\[$u\].st_val_reg\[$u\]\[3\]"}]
    for {set j 0} {(($m >> $k) & 1) && $j < $dati} {incr j} { lappend r "WRAPPER/CL/u_fnx/u_m/u_m4/g_core\[$k\].u_core/g_mem.mem_reg_uram_$j" } }
  if {[misura LANE] != [file exists $::T/corsia_sbagliata]} { lappend r WRAPPER/CL/u_fnx/u_m/u_m4/g_lane.u_lane/left_reg; for {set j 0} {$j < 8} {incr j} { lappend r "WRAPPER/CL/u_fnx/u_m/u_m4/g_lane.u_lane/g_slot\[$j\].im_reg_uram_0" } }
  return [linsert $r 0 WRAPPER/CL/u_exchange/u_x/u_send/st_reg WRAPPER/IO_SHIM/x_reg] }
proc get_pins {args} { return pin }
proc get_timing_paths {args} { return [expr {[lindex $args [expr {[lsearch $args -from] + 1}]] eq {clk_main_a0} ? {s2} : {s1}}] }
rename source source_vero
proc source {f} { if {[file tail $f] ne {check_crossings.tcl}} { return [uplevel 1 [list source_vero $f]] }; if {![file exists $f]} { error "manca $f" }
  set fd [open $f]; set testo [read $fd]; close $fd; regexp -line {^set fnxk_clock (\S+)} $testo -> ::fnxk_clock
  proc fnxk_check {mhz} { puts "FNX|finto|controllo a $mhz MHz" }; proc fnxk_late {} {} }
proc get_clocks {args} { return [lindex $args end] }
proc get_property {p o} {
  if {$p eq "NAME"} { return $o }
  if {$p eq "REF_NAME"} { return [expr {[string match *_uram_* $o] ? "URAM288" : [string match *_bram_* $o] ? "RAMB18E2" : [string match *_lutram_* $o] ? "RAM64M8" : "FDRE"}] }
  if {$p eq "LOGIC_VALUE"} { return zero }
  switch $p { SLACK {if {$o eq "s2"} {return 0.100}; return -0.250} REQUIREMENT {return [expr {$o eq "s2" ? 4.000 : 5.333}]} GROUP {return clk_main_a0} LOGIC_LEVELS {return 12}
    DATAPATH_DELAY {return 4.100} STARTPOINT_PIN {return WRAPPER/CL/u_fnx/u_m/u_m4/u_passo/t_reg/C} ENDPOINT_PIN {return WRAPPER/CL/u_fnx/u_m/u_m4/u_raccolta/riga_reg/D} } }
EOS
for x in xsc xelab; do printf '#!/bin/sh\necho "%s $* | pwd=$PWD" >> %s/xsim_strumenti.log\n' $x $T > $T/viv/bin/$x; done
cat > $T/viv/bin/xvlog <<EOS
#!/bin/bash
echo "xvlog \$* | pwd=\$PWD | TEST_NAME=\$TEST_NAME" >> $T/xsim_strumenti.log
[ -f "\$TEST_NAME" ] || { echo "ERROR: [VRFC 10-2989] test \$TEST_NAME mancante"; exit 1; }
while [ \$# -gt 0 ]; do [ "\$1" = -f ] && cp "\$2" $T/top.xsim.f; shift; done
EOS
cat > $T/viv/bin/xsim <<EOS
#!/bin/bash
echo "xsim \$* | pwd=\$PWD" >> $T/xsim_strumenti.log
W=""; while [ \$# -gt 0 ]; do [ "\$1" = -tclbatch ] && W=\$2; shift; done; cp "\$W" $T/waves_usato.tcl
A=\$FNX_DIR/avanzamento.txt; M=\$(cat $T/modo_sim 2>/dev/null || echo passa)
echo "INIZIO|ops=8077|t=0.000 ns" > \$A; echo "AVANZAMENTO|ops=403/8077|errori=0|t=1510642.000 ns" >> \$A
case \$M in
  passa) sleep 3; echo "FINE|errori=0|ops=8077/8077|protocollo=0|t=5945200.000 ns" >> \$A; echo "*** TEST PASSED ***";;
  fallisce) echo "ERRORE|op=12|OCL 0000000000000048: 00000000 invece di 00000001" >> \$A
    echo "FINE|errori=1|ops=8077/8077|protocollo=0|t=5945200.000 ns" >> \$A; echo "*** TEST FAILED ***";;
  lenta) sleep 600 & echo \$! >> $T/pid_finti; wait;;
esac
EOS
chmod +x $T/bin/* $T/wgetbin/* $T/viv/bin/*
# Python vecchio: python3 e python3.1x che dicono 3.6 (per tutto il resto fanno da python3 vero)
for p in python3 python3.13 python3.12 python3.11 python3.10; do
  printf '#!/bin/bash\ncase "$*" in *version_info*) echo 3.6; exit 0;; esac\nexec /usr/bin/python3 "$@"\n' > $T/vecchio/$p; chmod +x $T/vecchio/$p
done
# sistema senza wget: collegamenti a /usr/bin e /bin tranne wget (solo per il caso wget)
mkdir -p $T/sistema; for d in /usr/local/bin /usr/bin /bin; do for f in $d/*; do n=$(basename $f); [ $n = wget ] || [ -e $T/sistema/$n ] || ln -s $f $T/sistema/$n; done; done

# --- un caso: file del repo (o una copia cambiata), user-data di lancia.sh, sulla_macchina.sh fino a FNX|FINE ---
# $1 nome; variabili: REPO (radice da cui copiare i file), MODO_SIM, MODO_BUILD, PY (nuovo|vecchio), LFS (ok|puntatori),
# DNF (ok|fallisce), SENZA_WGET (0|1), SOLO_SIM (0|1), SHA_SBAGLIATO (0|1)
corri() {
  local n=$1; C=$T/caso-$n; okc=1; rm -rf $C $T/af $T/*.log $T/modo_* $T/py_vecchio $T/lfs_puntatori $T/dnf_fallisce $T/dnf_lento $T/curl_lento $T/rapporti_lento $T/vincoli_sbagliati $T/forma_sbagliata $T/corsia_sbagliata $T/pid_finti $T/top.xsim.f $T/waves_usato.tcl
  rm -f $T/vecchio/python3.11; printf '#!/bin/bash\ncase "$*" in *version_info*) echo 3.6; exit 0;; esac\nexec /usr/bin/python3 "$@"\n' > $T/vecchio/python3.11; chmod +x $T/vecchio/python3.11
  rm -f $T/sistema/wget
  mkdir -p $C/fnx; cp -a $BASE $T/af
  # il finto di compile_cl_ips.py (le IP qui sono puntatori LFS): segna fatto e basta
  printf '#!/bin/sh\necho "compile_cl_ips finto $*" >> %s/xsim_strumenti.log\nwhile [ $# -gt 0 ]; do [ "$1" = --compile_cl_ip_dir ] && mkdir -p "$2" && touch "$2/done"; shift; done\n' $T > $T/af/hdk/common/verif/scripts/compile_cl_ips.py
  echo ${MODO_SIM:-passa} > $T/modo_sim; echo ${MODO_BUILD:-intera} > $T/modo_build
  [ "${PY:-nuovo}" = vecchio ] && touch $T/py_vecchio
  [ "${LFS:-ok}" = puntatori ] && touch $T/lfs_puntatori
  [ "${DNF:-ok}" = fallisce ] && touch $T/dnf_fallisce
  [ "${DNF:-ok}" = lento ] && touch $T/dnf_lento
  [ "${IP_ASSENTI:-0}" = 1 ] && rm -f $T/af/hdk/common/ip/VIVADO_VERSION
  [ "${VINCOLI:-}" = sbagliati ] && touch $T/vincoli_sbagliati
  [ "${FORMA:-}" = sbagliata ] && touch $T/forma_sbagliata
  [ "${CORSIA_FINTA:-}" = sbagliata ] && touch $T/corsia_sbagliata
  [ "${RAPPORTI:-}" = lento ] && touch $T/rapporti_lento
  local R=${REPO:-$RADICE}
  local SORG=$R; [ "${CURL:-}" = lento ] && { touch $T/curl_lento; SORG=""; echo $R > $T/repo_curl; }
  HOME=$C/home FNX_CORE_X=$CX FNX_CORE_Y=$CY FNX_PAROLE=$PAROLE FNX_MASCHERA=$MASCHERA FNX_MHZ=$MHZ FNX_CODA=$CODA FNX_CASSETTA=$CASSETTA FNX_STADI=$STADI FNX_CORSIA=$CORSIA FNX_SHA=0123456789abcdef FNX_LOCALE=$R FNX_SOLO_USERDATA=1 FNX_CARTELLA=$C \
    bash $R/lab/rtl-fpga/core-v4-shell/aws/lancia.sh > $C/lancia.out 2>&1 || { echo "FALLITO ($n): lancia.sh: $(tail -2 $C/lancia.out)"; ok=0; okc=0; return; }
  local UD=$(sed -n 's/^solo user-data: //p' $C/lancia.out)
  [ -n "${REPO:-}" ] && [ "${SHA_SBAGLIATO:-0}" = 1 ] && echo "# cambiato dopo lancia.sh" >> $R/lab/rtl-fpga/core-v4-shell/aws/sulla_macchina.sh
  [ -n "${REPO:-}" ] && [ "${FILE_SBAGLIATO:-0}" = 1 ] && echo "// cambiato dopo lancia.sh" >> $R/lab/rtl-fpga/core-v4/rtl/fnx4_core.sv
  local P0=$T/wgetbin:$PATH; [ "${SENZA_WGET:-0}" = 1 ] && P0=$T/sistema
  touch $C/console
  ( cd $C && PATH=$T/bin:$P0 FNX_DIR=$C/fnx FNX_CON=$C/console FNX_SORGENTE=$SORG FNX_FILE_S=${FILE_S:-300} FNX_AWS_FPGA=$T/af FNX_SETTINGS=$T/viv/settings64.sh \
      FNX_PASSO_S=1 FNX_FRENO_S=100000 timeout 900 bash $UD ) > $C/userdata.out 2>&1
  # il secondo freno finto: solo il nostro (bash -c "sleep 100000; poweroff -f") e il suo sleep
  for p in $(pgrep -f "sleep 100000; poweroff -f"); do pkill -P $p 2>/dev/null; kill $p 2>/dev/null; done
  CONS=$(cat $C/console)
}
ha() { grep -qF -- "$2" <<<"$CONS" || { echo "MANCA ($1): $2"; ok=0; okc=0; }; }
non_ha() { grep -qF -- "$2" <<<"$CONS" && { echo "ERRATO ($1): c'è $2"; ok=0; okc=0; }; }
righe_giuste() { local a v; a=$(grep -a 'FNX|FINE|' <<<"$CONS" | sed -n 's/.*|righe=\([0-9]*\)|.*/\1/p'); v=$(grep -c '^FNX|' <<<"$CONS")
  [ -n "$a" ] && [ "$a" = "$v" ] || { echo "ERRATO ($1): righe=$a nella riga FINE, $v sulla console"; ok=0; okc=0; }; }
verdict() { local want A=$RADICE/lab/rtl-fpga/core-v4-shell
  case $1 in tempi|fino_opt|fino_phys_opt) want='NON RIESCE';; ip_assenti|wget_no|sha|file_tempo|file|vincoli|mmcm|memoria|uccisa) want='SENZA NUMERI';; rapporti_tempo|rotta|mmcm_cascata|forma|corsia) want='NON SI DECIDE NIENTE';; *) want=V4;; esac
  cp $C/console $C/console-x.txt
  got=$(W=$C; eval "$(grep '^righe()' $A/aws/raccogli.sh)"; righe x > $C/run.txt; python3 $A/regola.py --corsa $C/run.txt 2>&1)
  # the table of regola.py is for 64 cores: with another number only the clocks, even when Vivado stops before there is a circuit to count
  [ $((CX*CY)) != 64 ] && [[ $want = V4 || $want = 'NON RIESCE' ]] && want='NON SI DECIDE NIENTE CON LA TABELLA'
  grep -q "^$want: " <<<"$got" || { echo "WRONG ($1): expected $want, regola.py says: $got"; ok=0; okc=0; }; }
fatto() { verdict $1; [ $okc = 1 ] && echo "caso $1: ok" || echo "caso $1: FALLITO"; }
VUOLE=" ${*:-tutto passa tempi rapporti_tempo violata fino_phys_opt fino_opt rotta vincoli memoria uccisa forma corsia mmcm mmcm_cascata py_collegamento py_dnf py_nessuno lfs ip_assenti kit_tempo wget wget_no sha file_tempo file} "
vuole() { [[ "$VUOLE" == *" $1 "* || "$VUOLE" == *" tutto "* ]] && [ "$1" != tutto ]; }

if vuole passa; then corri passa
  ha passa "FNX|INIZIO|"; ha passa "|m7i.4xlarge|commit=0123456789ab"; ha passa "FNX|file|33 file al commit, impronte giuste"
  ha passa "FNX|vivado_settings|$T/viv/settings64.sh"
  ha passa "|ip=6d32be972e6d (quello fissato)|ip_vivado=2025.2|lfs_puntatori=0/5|shell_dcp=2MB|vivado v2025.2 (64-bit)|python=Python 3."
  [ "$(grep '^FNX|design|' <<<"$CONS")" = "$(printf '%s\n' cl_id_defines.vh exchange_ocl_tap.sv exchange_shell.sv exchange_skid.sv fnx4_alu.sv fnx4_cl.sv fnx4_consegna.sv fnx4_core.sv fnx4_macchina.sv fnx4_passo.sv fnx4_per_cl.sv fnx4_raccolta.sv fnx4_sizes.vh fnx5_crossing.sv fnx5_lane.sv fnx_cl_f2.sv fnx_cl_f2_defines.vh fnx_nodo.sv fnxk_clock.sv fnxk_clock_cfg.vh fnxk_control.sv fnxk_cross.sv fnxk_crossing.sv fnxk_flush.sv fnxs_crc.svh fnxs_exchange.sv fnxs_receive.sv fnxs_send.sv rf_diviso_rete256_lutram.v | tr '\n' ' ' | fold -sw 240 | sed 's/ *$//; s/^/FNX|design|/')" ] || { echo "ERRATO (passa): file del circuito"; ok=0; okc=0; }
  non_ha passa "FNX|sim"
  ha passa "FNX|build|codice_0|"; ha passa "dcp: post_synth post_link post_opt post_place post_phys_opt post_route"
  ha passa "FNX|build_errore|CRITICAL WARNING: [Constraints 18-1056] finto"
  ha passa "FNX|rapporti|v2025.2 (finto)"; ha passa "FNX|tempi|post_route"
  ha passa "FNX|percorso|solo_v4 -> raccolta|slack_ns=-0.250|richiesto_ns=5.333|mhz=179.1|livelli=12|dati_ns=4.100"
  ha passa "FNX|clock|chiesti $MHZ MHz per i core|"; ha passa "FNX|clock_kit|constraints in cl_timing_user.xdc"; ha passa "FNX|finto|controllo a $MHZ MHz"
  for s in "after the synthesis" "before the placement"; do ha passa "FNX|passaggio|FNXK CROSSING OK ($s): cores at $MHZ MHz"; done
  ha passa "FNX|da_a|solo_v4 -> raccolta|u_m/u_m4/u_passo/t_reg/C -> u_m/u_m4/u_raccolta/riga_reg/D"
  read -r N CON D <<<"$(python3 -c 'import sys; x, y, w = map(int, sys.argv[1:4]); print(x * y, bin(int(sys.argv[4][6:], 16)).count("1"), max(1, w // 16384))' $CX $CY $PAROLE $MASCHERA)"
  ha passa "FNX|taglia|$CX x $CY core|$PAROLE parole|maschera ${MASCHERA#*h}"
  ha passa "FNX|taglia_costruita|chiesti $N core, $CON con la memoria di $PAROLE parole|contati $N core, $CON con la memoria, $((N + CON*D)) URAM"
  ha passa "FNX|forma|coda $CODA|cassetta $CASSETTA|stadi $STADI|corsia $CORSIA"; f="coda $CODA in lut, cassetta in $CASSETTA, $STADI stadi"; ha passa "FNX|forma_costruita|chiesta: $f|contati: $N core con $f"
  ha passa "FNX|corsia_costruita|chiesta: $CORSIA|contati: $((8*CORSIA)) URAM, $((9*CORSIA)) registri e memorie"
  ha passa "FNX|memoria_vivado|build|picco scritto da Vivado, MB: 41234|libera al minimo durante la build, MB: "; non_ha passa "non letta|"; non_ha passa "memoria_finita"
  ULTIMI=(alu=1 " stadi=$N"); [ $STADI = 3 ] && ULTIMI=(alu=$((N+1)) "")      # the last stage of a core that has 3 is the end of the ALU
  ha passa "FNX|pezzi|${ULTIMI[0]} cassetta=$((N+1)) coda=$((2*N))$([ $CORSIA = 0 ] || echo " corsia=1") memoria=$((CON*D)) passo=1 programma=$((N + 8*CORSIA)) raccolta=1${ULTIMI[1]}"; ha passa "FNX|generale|solo_v4|1 arrivi|"; ha passa "FNX|regola|finale|clock=$(LC_ALL=C printf %.1f $MHZ)|S=179.1|oggi=179.1|scambio=179.1|memoria=179.1|host=?|aws=250.0|passaggio=ok|conto_pezzi=100.00%|conto_severo=100.00%|errori=0|post_route: collegato tutto"
  ha passa "FNX|build_errore|CRITICAL WARNING: [Route 35-7] finto"
  ha passa "FNX|util_pezzi|| g_core[0].u_core | mod | 1271 |"; non_ha passa "g_core[1].u_core"
  [ "$(grep -c "^FNX|util_pezzi|" <<<"$CONS")" = 13 ] && for p in u_rf u_alu u_passo u_raccolta u_consegna u_exchange g_lane.u_lane u_crossing; do ha passa "FNX|util_pezzi|| $p |"; done || { echo "ERRATO (passa): righe util_pezzi"; ok=0; okc=0; }
  ha passa "FNX|rapporti_fine"
  ha passa "FNX|util_synth|| CLB LUTs* | 341312 | 0 | 0 | 1303680 | 26.18 |"; ha passa "FNX|util_cl|| CLB LUTs | 0 | 0 | 353000 |"
  ha passa "FNX|slack|fnx_cl_f2.fnx.post_route_timing.rpt|Slack (MET) : 0.051ns"
  ha passa "min|build=codice_0|"; righe_giuste passa; non_ha passa "FNX|ERRORE"
  grep -q "^vivado -mode batch -source build_all.tcl .*pwd=$T/af/hdk/cl/examples/fnx_cl_f2/build/scripts | shell=xdma_shell encrypt=0 cl=fnx_cl_f2$" $T/vivado.log || { echo "MANCA (passa): build da build/scripts, con xdma_shell e senza cifratura"; ok=0; okc=0; }
  # freni: solo quelli dello user-data, prima di sulla_macchina.sh; niente spegnimento dopo FINE
  [ "$(grep -c '^shutdown' $T/freni.log)" = 1 ] && grep -q '^shutdown -h +1100' $T/freni.log || { echo "ERRATO (passa): freni $(cat $T/freni.log)"; ok=0; okc=0; }
  # sulla console solo righe FNX
  grep -qv '^FNX|' $C/console && { echo "ERRATO (passa): righe non FNX sulla console: $(grep -v '^FNX|' $C/console | head -2)"; ok=0; okc=0; }
  fatto passa; fi

if vuole tempi; then   # tempi massimi brevi (copia del repo con un altro tetto.sh): build fermata
  R2=$T/repo; rm -rf $R2; mkdir -p $R2; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R2
  sed -i 's/^BUILD_MAX_MIN=.*/BUILD_MAX_MIN=0.4/' $R2/lab/rtl-fpga/core-v4-shell/aws/tetto.sh
  REPO=$R2 MODO_BUILD=lenta corri tempi
  ha tempi "FNX|build|tempo_scaduto|"; ha tempi "dcp: post_synth post_link post_opt post_place"
  ha tempi "FNX|tempi|post_place"; ha tempi "FNX|memoria_finita|build|"; non_ha tempi "build|memoria_finita"; non_ha tempi "rapporti_manca|post_synth"
  ha tempi "FNX|slack|fnx_cl_f2.fnx.post_opt_timing.rpt|Slack (VIOLATED) : -0.312ns"
  # solo i processi finti di questa prova (pid in pid_finti), mai altri (rilievo B1, giro 2)
  vivi=$(for p in $(cat $T/pid_finti 2>/dev/null); do ps -o stat= -p $p 2>/dev/null | grep -qv Z && echo $p; done)   # gli zombie (già morti) non contano
  [ -n "$vivi" ] && { echo "ERRATO (tempi): processi finti rimasti accesi"; kill $vivi; ok=0; okc=0; }
  righe_giuste tempi; fatto tempi; fi

if vuole rapporti_tempo; then   # Vivado dei rapporti che non finisce: il passo 6 resta nel suo massimo (qui 6 s)
  R6=${REPO_RT:-$T/repo6}; [ -n "${REPO_RT:-}" ] || { rm -rf $R6; mkdir -p $R6; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R6; }
  sed -i 's/^RAPPORTI_MAX_MIN=.*/RAPPORTI_MAX_MIN=0.1/' $R6/lab/rtl-fpga/core-v4-shell/aws/tetto.sh
  t0=$(date +%s); REPO=$R6 RAPPORTI=lento corri rapporti_tempo; dt=$(( $(date +%s) - t0 ))
  [ $dt -lt 300 ] || { echo "ERRATO (rapporti_tempo): la corsa è durata $dt s"; ok=0; okc=0; }
  ha rapporti_tempo "FNX|rapporti|codice=124|"; ha rapporti_tempo "min|build=codice_0|"; righe_giuste rapporti_tempo
  for p in $(cat $T/pid_finti 2>/dev/null); do kill $p 2>/dev/null; done; fatto rapporti_tempo; fi
if vuole violata; then MODO_BUILD=violata corri violata
  ha violata "dcp: post_synth post_link post_opt post_place post_phys_opt post_route.VIOLATED"; ha violata "FNX|tempi|post_route.VIOLATED"
  righe_giuste violata; fatto violata; fi

if vuole memoria; then MODO_BUILD=memoria corri memoria   # il sistema ferma Vivado per la memoria, sotto il programma vero del kit, che esce con 1 come per ogni errore
  ha memoria "FNX|build|memoria_finita|"; ha memoria "FNX|memoria_finita|build|[ 9999.1] Out of memory: Killed process"; non_ha memoria "(prima)"; ha memoria "FNX|build_uscita|"; ha memoria "Vivado exited with status "
  ha memoria "FNX|memoria_vivado|build|picco scritto da Vivado, MB: 41234|"; righe_giuste memoria; fatto memoria
  grep -qF "la memoria della macchina è finita" <<<"$got" || { echo "WRONG (memoria): $got"; ok=0; }; fi
if vuole uccisa; then MODO_BUILD=uccisa corri uccisa   # ucciso da altro: non è la memoria
  ha uccisa "FNX|build|codice_1|"; ha uccisa "Vivado exited with status "; non_ha uccisa "memoria_finita"; righe_giuste uccisa; fatto uccisa; fi
if vuole forma; then FORMA=sbagliata corri forma   # Vivado non segue il consiglio e mette la cassetta altrove
  ha forma "FNX|rapporti_errore|forma|il circuito non ha la forma chiesta, $((CX*CY)) core: core 0: coda $CODA in lut, cassetta in "; righe_giuste forma; fatto forma; fi
if vuole corsia; then CORSIA_FINTA=sbagliata corri corsia   # il circuito finito ha la corsia quando non è chiesta, o non ce l'ha quando è chiesta
  ha corsia "FNX|rapporti_errore|corsia|il circuito non ha la corsia chiesta: "; non_ha corsia "FNX|rapporti_errore|forma|"; righe_giuste corsia; fatto corsia; fi
if vuole vincoli; then VINCOLI=sbagliati corri vincoli   # il controllo dei due clock ferma Vivado: si legge perché, e non conta come tentativo
  ha vincoli "FNX|passaggio|FNXK CROSSING WRONG (after the synthesis): the cores have 0 clocks"; ha vincoli "FNX|build|codice_1|"; righe_giuste vincoli; fatto vincoli; fi
if vuole mmcm; then MODO_BUILD=mmcm corri mmcm   # il generatore del clock che non si piazza non dice niente sul core
  ha mmcm "FNX|build_errore|ERROR: [Place 30-718]"; non_ha mmcm "cascade of the MMCM on"; righe_giuste mmcm; fatto mmcm; fi
if vuole mmcm_cascata; then FNX_MMCM_CASCADE=1 MODO_BUILD=mmcm corri mmcm_cascata   # la stessa corsa con la cascata già accesa: non si rilancia uguale
  ha mmcm_cascata ", cascade of the MMCM on"; ha mmcm_cascata "FNX|build_errore|ERROR: [Place 30-718]"; righe_giuste mmcm_cascata; fatto mmcm_cascata
  grep -qF "FNX_MMCM_CASCADE=1 c'era già" <<<"$got" && [[ $got != *"si rilancia con"* ]] || { echo "WRONG (mmcm_cascata): $got"; ok=0; }; fi
if vuole fino_opt; then MODO_BUILD=fino_opt corri fino_opt
  ha fino_opt "FNX|build_errore|ERROR: [Place 30-487] finto"; ha fino_opt "FNX|taglia|$CX x $CY core|"; non_ha fino_opt "FNX|taglia_costruita|"; righe_giuste fino_opt; fatto fino_opt; fi
if vuole fino_phys_opt; then MODO_BUILD=fino_phys_opt corri fino_phys_opt
  ha fino_phys_opt "FNX|build|codice_1|"; ha fino_phys_opt "FNX|tempi|post_phys_opt"; ha fino_phys_opt "FNX|build_uscita|"
  ha fino_phys_opt "FNX|build_errore|ERROR: [Route 35-1] finto"; righe_giuste fino_phys_opt; fatto fino_phys_opt; fi

if vuole rotta; then MODO_BUILD=rotta corri rotta
  ha rotta "FNX|rapporti_non_aperto|post_route|ERROR: [Project 1-581] checkpoint finto rotto"; ha rotta "FNX|tempi|post_phys_opt"
  righe_giuste rotta; fatto rotta; fi

if vuole py_collegamento; then   # python3 dice 3.6, ma un python3.1x vero c'è nel PATH: collegamento in fnx/bin
  rm -f $T/vecchio/python3.13 $T/vecchio/python3.12 $T/vecchio/python3.10
  PY=vecchio corri py_collegamento
  ha py_collegamento "FNX|python|3.6 troppo vecchio, uso /usr/"; ha py_collegamento "FNX|build|codice_0|"
  [ -f $T/dnf.log ] && { echo "ERRATO (py_collegamento): dnf chiamato"; ok=0; okc=0; }; righe_giuste py_collegamento; fatto py_collegamento
  for p in python3.13 python3.12 python3.10; do printf '#!/bin/bash\ncase "$*" in *version_info*) echo 3.6; exit 0;; esac\nexec /usr/bin/python3 "$@"\n' > $T/vecchio/$p; chmod +x $T/vecchio/$p; done
fi
if vuole py_dnf; then PY=vecchio corri py_dnf   # nessun Python buono finché dnf non mette python3.11
  ha py_dnf "FNX|python|3.6 troppo vecchio, uso $T/vecchio/python3.11 (3.11)"; ha py_dnf "FNX|build|codice_0|"
  grep -q 'install python3.11' $T/dnf.log || { echo "MANCA (py_dnf): dnf install python3.11"; ok=0; okc=0; }; righe_giuste py_dnf; fatto py_dnf; fi
if vuole py_nessuno; then PY=vecchio DNF=fallisce corri py_nessuno
  ha py_nessuno "FNX|ERRORE|python|nessun Python >= 3.10 (python3 = 3.6): la build va avanti"
  ha py_nessuno "FNX|build|"; ha py_nessuno "FNX|tempi|post_route"; righe_giuste py_nessuno; fatto py_nessuno; fi
if vuole lfs; then LFS=puntatori corri lfs
  ha lfs "lfs_puntatori=5/5"; ha lfs "FNX|ERRORE|kit|IP della CL non scaricate (5 puntatori LFS su 5)"
  ha lfs "FNX|build|codice_0"; righe_giuste lfs; fatto lfs; fi
if vuole ip_assenti; then IP_ASSENTI=1 corri ip_assenti   # senza VIVADO_VERSION hdk_setup.sh non esporta le variabili delle IP
  ha ip_assenti "FNX|ERRORE|kit|IP della CL assenti o di un'altra versione (''): hdk_setup.sh si ferma prima delle variabili delle IP"
  non_ha ip_assenti "FNX|build_inizio"; ha ip_assenti "|kit|righe="; righe_giuste ip_assenti; fatto ip_assenti; fi
if vuole kit_tempo; then   # dnf che non risponde con KIT_MAX_MIN=1: tutto il passo 2 resta dentro il minuto
  R5=$T/repo5; rm -rf $R5; mkdir -p $R5; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R5
  sed -i 's/^KIT_MAX_MIN=.*/KIT_MAX_MIN=1/' $R5/lab/rtl-fpga/core-v4-shell/aws/tetto.sh
  t0=$(date +%s); REPO=$R5 PY=vecchio DNF=lento corri kit_tempo; dt=$(( $(date +%s) - t0 ))
  [ $dt -lt 150 ] || { echo "ERRATO (kit_tempo): il passo 2 è durato più del suo massimo ($dt s)"; ok=0; okc=0; }
  ha kit_tempo "FNX|ERRORE|kit|hdk_setup.sh non passato (tempo scaduto)"; ha kit_tempo "|1min"; non_ha kit_tempo "|2min"; righe_giuste kit_tempo
  for p in $(cat $T/pid_finti 2>/dev/null); do kill $p 2>/dev/null; done; fatto kit_tempo; fi
if vuole wget; then SENZA_WGET=1 corri wget
  grep -q 'install wget' $T/dnf.log || { echo "MANCA (wget): dnf install wget"; ok=0; okc=0; }
  non_ha wget "wget mancante"; ha wget "FNX|build|codice_0|"; righe_giuste wget; fatto wget; fi
if vuole wget_no; then SENZA_WGET=1 DNF=fallisce corri wget_no
  ha wget_no "FNX|ERRORE|wget mancante e non installato"; righe_giuste wget_no; fatto wget_no; fi
if vuole sha; then   # sulla_macchina.sh cambiato dopo lancia.sh: lo user-data non lo lancia
  R3=$T/repo3; rm -rf $R3; mkdir -p $R3; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R3
  REPO=$R3 SHA_SBAGLIATO=1 corri sha
  ha sha "FNX|ERRORE|sulla_macchina.sh mancante o diverso dal commit"; ha sha "FNX|FINE|0min|file|righe=3|errori=1"; righe_giuste sha
  fatto sha; fi
if vuole file_tempo; then   # GitHub che non risponde (il curl finto non rispetta -m): il passo 1 resta dentro il suo massimo (qui 20 s) per un timeout esterno
  t0=$(date +%s); REPO=${REPO_FT:-} CURL=lento FILE_S=20 corri file_tempo; dt=$(( $(date +%s) - t0 ))
  [ $dt -lt 60 ] || { echo "ERRATO (file_tempo): il passo 1 è durato $dt s, più del suo massimo"; ok=0; okc=0; }
  ha file_tempo "FNX|ERRORE|file"; ha file_tempo "|file|righe="; righe_giuste file_tempo
  for p in $(cat $T/pid_finti 2>/dev/null); do kill $p 2>/dev/null; done; fatto file_tempo; fi
if vuole file; then   # un file della CL cambiato dopo lancia.sh: si ferma al passo 1
  R4=$T/repo4; rm -rf $R4; mkdir -p $R4; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R4
  REPO=$R4 FILE_SBAGLIATO=1 corri file
  ha file "FNX|ERRORE|file lab/rtl-fpga/core-v4/rtl/fnx4_core.sv mancante o diverso dal commit"; ha file "|file|righe="; righe_giuste file
  non_ha file "FNX|vivado_settings"; fatto file; fi

[ $ok = 1 ] && echo "TEST MACCHINA: OK" || { echo "TEST MACCHINA: FALLITO"; exit 1; }
