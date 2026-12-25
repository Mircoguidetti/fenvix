#!/bin/bash
# Runs on the f2.6xlarge (root), started by the user data of launch.sh, which has already set the two brakes at CAP_MIN and checked this file.
# First every measure of December 21, the same and in the same order (lab/rtl-fpga/fase3a/aws/sulla_macchina.sh, of which this is a copy); then the
# four new things: a failure there cannot lose the others. Every step has its own time limit (limits.sh).
# Prints FNX|... lines on the console of the machine, which launch.sh and collect.sh read. The names of the lines of the measures stay the Italian
# ones of that day: conto/otto.py reads them. At the end the machine stays on for HOLD_MIN, never past the cap: collect.sh tries the alarm on it.
PATH0=$PATH                                                                   # the PATH a program started by user data gets: the 20-hour run will have this one
D=${FNX_DIR:-/root/fnx}; mkdir -p "$D"; cd "$D" || exit 1
exec >> "$D/on_machine.log" 2>&1
set -u
export HOME=${HOME:-/root}
AGFI=agfi-09d63a981b83fa3ea        # cl_dram_hbm_dma, XDMA Shell 0x10052623 (cl_dram_hbm_dma/README.md l. 156)
AGFI_C1=agfi-0925b211f5a81b071     # cl_sde, Small Shell 0x10212415 (cl_sde/README.md l. 89)
AWS_COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063
T0=${FNX_T0:-$(date +%s)}; LOG=$D/lines.log; : > "$LOG"
CON=${FNX_CON:-/dev/ttyS0}; [ -w "$CON" ] || CON=/dev/console
REPO=$D/repo; LAB=$REPO/lab/rtl-fpga; A=$D/aws-fpga
MIN_S=60; HUGE=/proc/sys/vm/nr_hugepages; NODES=/sys/devices/system/node; RINGS=/run/fnx-rings
MEASURE=$D/misura; BARRIERS=100000; BARRIER_ARGS="8 $BARRIERS"

say() { echo "FNX|$*" | cut -c1-300 | tee -a "$LOG" >> "$CON"; }
minutes() { echo $((($(date +%s) - T0) / 60)); }
limit() { local m=$1; shift; timeout -k 10 $((m * MIN_S)) "$@"; }             # limit <minutes> <command>
end() { # end <why>: the control line (how many lines, how many errors, when the machine goes off by itself), then the machine waits for collect.sh
  local off=$(($(date +%s) + HOLD_MIN * 60)) cap=$((T0 + CAP_MIN * 60))
  if [ $off -lt $cap ]; then shutdown -h +$HOLD_MIN "short run: done"; else off=$cap; fi       # a new order replaces the one at the cap: never a later one
  say "END|$(minutes)min|$1|rows=$(($(grep -c '^FNX|' "$LOG") + 1))|errors=$(grep -c '^FNX|ERRORE' "$LOG")|off=$off"
  exit 0
}

# ------------------------------------------------------------------ what the tests replace (there is no FPGA there)
get_sdk() {
  git init -q "$A" && cd "$A" && git remote add origin https://github.com/aws/aws-fpga.git &&
    git sparse-checkout set --cone sdk shared developer_resources/runtime_ami_builder && limit "$GIT_MIN" git fetch -q --depth 1 origin $AWS_COMMIT && git checkout -q FETCH_HEAD
}
build_tools() { cd "$A/sdk/userspace" && limit "$SDK_MIN" ./mkall_fpga_mgmt_tools.sh; }
xdma_driver() { cd "$A" && limit "$XDMA_MIN" developer_resources/runtime_ami_builder/scripts/install_xdma_driver.sh -d 0xf001; }

# ------------------------------------------------------------------ the measures of December 21
load() { # load <agfi> <device id>: loads the public image, checks it, reads its address, node and bus master
  "$TOOLS/fpga-clear-local-image" -S 0 -H > "$D/clear.log" 2>&1
  limit "$IMAGE_MIN" "$TOOLS/fpga-load-local-image" -S 0 -I "$1" -H > "$D/load.log" 2>&1
  local d l bm; d=$("$TOOLS/fpga-describe-local-image" -S 0 -R -H 2>&1)
  grep -qE "^AFI +0 +$1 +loaded" <<<"$d" || { say "ERRORE|immagine $1 non caricata: $(grep -m1 '^AFI ' <<<"$d" | tr -s ' ' | cut -c1-150)"; return 1; }
  DBDF=$(awk -v id="$2" '$1=="AFIDEVICE" && $4==id {print $5; exit}' <<<"$d")
  [ -n "$DBDF" ] || { say "ERRORE|nessun AFIDEVICE con DeviceId $2"; return 1; }
  l=$(lspci -vvs "$DBDF" 2>/dev/null); bm=$(grep -o 'BusMaster[+-]' <<<"$l" | head -1)
  say "immagine|$1|$DBDF|numa=$(sed -n 's/.*NUMA node: *//p' <<<"$l" | head -1)|$bm|$(grep -m1 '^AFI ' <<<"$d" | awk '{print $NF}')"
  if [ "$bm" != "BusMaster+" ]; then                                          # without it PCIM answers SLVERR (cl_sde/README.md l. 131-133)
    setpci -s "$DBDF" 4.w=6; bm=$(lspci -vvs "$DBDF" 2>/dev/null | grep -o 'BusMaster[+-]' | head -1)
    say "bus_master|setpci 4.w=6|ora $bm"; [ "$bm" = "BusMaster+" ] || return 1
  fi
}
measure() { # measure <arguments of misura>: its FNX lines on the console (at most 6 errors for each call), everything in misura.log
  local rc; limit "$MEASURE_MIN" stdbuf -oL $MEASURE "$@" > "$D/out.txt" 2>&1; rc=$?
  cat "$D/out.txt" >> "$D/misura.log"
  grep -a '^FNX|' "$D/out.txt" | cut -c1-300 | sed "s/^FNX|\(M[0-9]\)|/FNX|\1${SUFFIX:-}|/" | awk '/^FNX\|ERRORE/ { if (++e > 6) next } { print }
    END { if (e > 6) print "FNX|ERRORE|altre " e - 6 " righe di errore in misura.log" }' | tee -a "$LOG" >> "$CON"
  case $rc in 0) ;; 124|137) say "ERRORE|misura fermata dopo $MEASURE_MIN min|$*";; *) say "misura_uscita|codice=$rc|$*";; esac
  return $rc
}
old_measures() {
  local try pcim=no others=no nodes nf other x
  for try in 1 2; do
    load $AGFI 0xf001 || continue
    [ $others = no ] && { measure --solo M8,M6; others=yes; }                 # they do not use the PCIM generator: an error of it must not throw them away
    measure --solo M5,M1,M2,M3,M4 && { pcim=si; break; }
    say "riprova|tentativo $try fallito|$(minutes)min"
  done
  nodes=$(ls -d "$NODES"/node[0-9]* 2>/dev/null | wc -l)
  if [ $pcim = si ] && [ "$nodes" -ge 2 ]; then                               # M1 and M2 with the buffer on the other node
    nf=$(lspci -vvs "$DBDF" 2>/dev/null | sed -n 's/.*NUMA node: *//p' | head -1); case "$nf" in ''|*[!0-9]*) nf=0;; esac
    other=$((nf == 0 ? 1 : 0))
    if command -v numactl >/dev/null && load $AGFI 0xf001; then say "M9|altro_nodo|fpga sul nodo $nf, buffer sul nodo $other"
      SUFFIX=_ALTRO MEASURE="numactl --cpunodebind=$nf --membind=$other $MEASURE" measure --solo M1,M2 --campioni 2000
    else say "salto|altro nodo|numactl assente o immagine non ricaricata"; fi
  else say "M9|nodi=$nodes|altro socket STIMATO"; fi
  if load $AGFI 0xf001; then
    (xdma_driver) > "$D/xdma.log" 2>&1; x=$?
    say "xdma|codice=$x|$(lsmod 2>/dev/null | grep -c '^xdma ')_moduli|$(ls /dev/xdma0_h2c_0 /dev/xdma0_c2h_0 2>/dev/null | wc -l)_file|$(minutes)min"
    [ $x = 0 ] || tail -n 3 "$D/xdma.log" | cut -c1-200 | sed 's/^/FNX|xdma_log|/' | tee -a "$LOG" >> "$CON"
    measure --solo M7
  else say "salto|M7|immagine"; fi
  if [ $pcim = no ]; then                                                     # plan C1 of December 21: the generator of cl_sde
    if load $AGFI_C1 0xf002; then measure --base 0x1100 --ocl 0x2000=0x8 --solo M5,M1,M2,M3,M4; else say "salto|C1|immagine"; fi
  fi
  PCIM=$pcim
}

# ------------------------------------------------------------------ the new things
barrier_good() { # barrier_good <file>: both barriers, among 8 threads, all the rounds. Without arguments barriera.c uses 4 threads: refused
  [ "$(grep -c '^FNX|BARRIERA|' "$1")" = 2 ] || return 1
  local k; for k in pthread attiva; do grep -qxE "FNX\|BARRIERA\|tipo=$k\|thread=8\|barriere=$BARRIERS\|ns_per_barriera=[1-9][0-9]*" "$1" || return 1; done
}
barrier() {
  local i stop=$(($(date +%s) + BARRIER_MIN * MIN_S)) left rc
  limit "$GCC_MIN" gcc -O2 -pthread -o "$D/barriera" "$LAB/fase3a/banco/barriera.c" > "$D/barriera.log" 2>&1 || { say "ERRORE|barriera non compilata: $(grep -m1 error "$D/barriera.log" | cut -c1-150)"; return; }
  for i in 1 2 3; do
    left=$((stop - $(date +%s))); [ $left -gt 0 ] || { say "ERRORE|barriera $i: tempo finito"; return; }
    timeout -k 5 $left stdbuf -oL "$D/barriera" $BARRIER_ARGS > "$D/barriera-$i.txt" 2>&1; rc=$?      # line by line: a run cut short keeps the first number
    if barrier_good "$D/barriera-$i.txt"; then grep -a '^FNX|' "$D/barriera-$i.txt" | tee -a "$LOG" >> "$CON"
    else say "ERRORE|barriera $i: uscita rifiutata, codice $rc: $(tr '\n|' ' /' < "$D/barriera-$i.txt" | cut -c1-200)"; fi
  done
}
awscli() {                                                                    # the 20-hour run saves its results with `aws s3api put-object --checksum-sha256`
  local p v o knows
  p=$(PATH=$PATH0 type -P aws) || { say "AWSCLI|manca|PATH=$PATH0|altrove=$(ls /usr/local/bin/aws /usr/local/aws-cli/v2/current/bin/aws /opt/aws/bin/aws "$HOME/.local/bin/aws" 2>/dev/null | tr '\n' ' ')"; return; }
  v=$(limit "$AWSCLI_MIN" "$p" --version 2>&1 | head -1 | cut -c1-80)
  echo probe > "$D/probe"                                                     # no credentials, no metadata, a proxy that does not exist: nothing can leave the machine
  o=$(limit "$AWSCLI_MIN" env -u AWS_ACCESS_KEY_ID -u AWS_SECRET_ACCESS_KEY -u AWS_SESSION_TOKEN -u AWS_PROFILE PATH="$PATH0" AWS_EC2_METADATA_DISABLED=true AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null \
    AWS_DEFAULT_REGION=us-east-1 AWS_MAX_ATTEMPTS=1 HTTPS_PROXY=http://127.0.0.1:9 https_proxy=http://127.0.0.1:9 \
    "$p" s3api put-object --bucket fnx-probe --key probe --body "$D/probe" --checksum-sha256 "$(printf '%044d' 0)" 2>&1)
  case "$o" in *"Unknown options"*) knows=no;; *redentials*) knows=si;; *) knows="non so: $(tr '\n|' ' /' <<<"$o" | cut -c1-120)";; esac
  say "AWSCLI|$p|$v|checksum-sha256=$knows|python3=$(PATH=$PATH0 type -P python3 || echo manca)"
}
pages() {                                                                     # from zero, as right after a boot: the measures had reserved 8
  local rc n; sysctl -q vm.nr_hugepages=0
  limit "$PAGES_MIN" bash "$LAB/exchange-shell/host/prepare_machine.sh" "$RINGS" > "$D/pages.log" 2>&1; rc=$?
  n=$(sed -nE 's/^node[0-9]+: ([0-9]+) huge pages.*/\1/p' "$D/pages.log" | awk '{ s += $1 } END { print s + 0 }')
  say "PAGINE|codice=$rc|riservate=$n|$(stat -f -c '%T %s' "$RINGS" 2>/dev/null || echo 'cartella assente')"
  [ $rc = 0 ] && [ "$n" -ge 9 ] || say "ERRORE|pagine grandi: $(tail -1 "$D/pages.log" | cut -c1-200)"
}
link_host() {                                                                 # the host files of the 20-hour run, against the real library of AWS
  local s=$A/sdk/userspace f o=(); mkdir -p "$D/link"; echo 'int main(void) { return 0; }' > "$D/link/main.c"
  for f in exchange-shell/host/exchange_platform f2-exchange-prep/host/mixed_platform f2-exchange-prep/host/peers f2-exchange-prep/host/replay; do
    limit 1 gcc -std=c11 -O2 -msse4.2 -Wall -Wextra -I"$s/include" -c "$LAB/$f.c" -o "$D/link/${f##*/}.o" || return 1; o+=("$D/link/${f##*/}.o")
  done
  limit 1 gcc "$D/link/main.c" "${o[@]}" -L"$s/lib" -lfpga_mgmt -lrt -lpthread -o "$D/link/host"
}
fakes() {
  local a b; limit "$FAKES_MIN" bash "$LAB/f2-exchange-prep/tests/huge_pages.sh" "$A" --build-only > "$D/fakes.log" 2>&1; a=$?
  (link_host) > "$D/link.log" 2>&1; b=$?
  say "FINTE|prova delle pagine: codice=$a|programmi host: codice=$b|$(gcc --version | head -1 | cut -c1-80)"
  [ $a = 0 ] || say "ERRORE|FPGA finte non compilate: $(grep -m1 -E 'error|No such' "$D/fakes.log" | cut -c1-200)"
  [ $b = 0 ] || say "ERRORE|programmi host non compilati: $(grep -m1 -E 'error|undefined|No such' "$D/link.log" | cut -c1-200)"
}

# ------------------------------------------------------------------ the run
say "START|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo '?')|commit=${FNX_SHA:0:12}"
HOLD_MIN=90                                                                   # until limits.sh is here
IFS=';' read -ra PRINTS <<<"${FNX_PRINTS:-}"; N=0; STOP=$(($(date +%s) + 300))
for c in "${PRINTS[@]}"; do
  read -r h f <<<"$c"; [ -n "${f:-}" ] || continue
  mkdir -p "$REPO/$(dirname "$f")"; LEFT=$((STOP - $(date +%s)))
  [ $LEFT -gt 0 ] && timeout -k 5 $LEFT curl -fsSL --retry 3 -m 60 "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$f" -o "$REPO/$f"
  [ "$(sha256sum "$REPO/$f" 2>/dev/null | cut -c1-64)" = "$h" ] || { say "ERRORE|file $f mancante o diverso dal commit"; end file; }
  N=$((N + 1))
done
[ $N -gt 0 ] || { say "ERRORE|nessun file da scaricare"; end file; }
. "$LAB/f2-short-run/aws/limits.sh"
[ -n "${FNX_TEST:-}" ] && . "$FNX_TEST"                                       # tests only: replaces the functions and the names above
say "M9|$(lscpu 2>/dev/null | awk -F: '/^(Model name|Socket\(s\)|Core\(s\) per socket|Thread\(s\) per core|NUMA node\(s\))/{gsub(/^ +/,"",$2); printf "%s=%s;", $1, $2}')"
for n in "$NODES"/node[0-9]*; do [ -d "$n" ] && say "M9|$(basename "$n")|cpu=$(cat "$n/cpulist")"; done
say "M9|vicini di cpu0=$(cat /sys/devices/system/cpu/cpu0/topology/thread_siblings_list 2>/dev/null)"      # are CPUs 0-7 eight cores or four?
say "file|$N file al commit, impronte giuste"
SDK=no
if ! (get_sdk) > "$D/git.log" 2>&1; then say "ERRORE|aws-fpga non scaricato: $(tail -1 "$D/git.log" | cut -c1-150)"
elif [ "$(git -C "$A" rev-parse HEAD 2>/dev/null)" != $AWS_COMMIT ]; then say "ERRORE|aws-fpga non al commit $AWS_COMMIT"
elif ! (build_tools) > "$D/sdk.log" 2>&1; then say "ERRORE|strumenti SDK non compilati: $(tail -1 "$D/sdk.log" | cut -c1-150)"
else
  TOOLS=${TOOLS:-$A/sdk/userspace/fpga_mgmt_tools/src}                        # not installed: they call each other by name and want their library
  export PATH=$TOOLS:$PATH LD_LIBRARY_PATH=$A/sdk/userspace/lib/so${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} FNX_CLI=$TOOLS/fpga-describe-local-image
  O=$("$TOOLS/fpga-describe-local-image" -S 0 -H 2>&1); RC=$?
  say "sdk|aws-fpga ${AWS_COMMIT:0:8}|$(minutes)min|strumenti codice=$RC|$(grep -m1 -E '^AFI |rror|not found|cannot' <<<"$O" | tr -s ' ' | cut -c1-120)"
  if grep -qE 'command not found|cannot open shared object|No such file' <<<"$O"; then say "ERRORE|strumenti SDK non utilizzabili"; else SDK=si; fi
fi
PCIM=no
if [ $SDK = si ]; then
  # no -Werror: gcc 8.5 of Rocky 8 may warn where the one here does not
  if limit "$GCC_MIN" gcc -O2 -Wall -Wextra -std=c11 -I"$A/sdk/userspace/include" -I"$A/sdk/userspace/include/hal" "$LAB/fase3a/misura/misura.c" "$LAB/fase3a/misura/piattaforma_vera.c" \
      -L"$A/sdk/userspace/lib" -lfpga_mgmt -lrt -lpthread -o "$D/misura" > "$D/gcc.log" 2>&1; then
    sysctl -q vm.nr_hugepages=8; say "pagine_grandi|$(cat "$HUGE")"
    old_measures
  else say "ERRORE|misura non compilata: $(grep -m1 error "$D/gcc.log" | cut -c1-150)"; fi
fi
barrier; awscli; pages; fakes
end "pcim=$PCIM"
