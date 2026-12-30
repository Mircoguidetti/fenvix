#!/bin/bash
# Runs on the F2 machine (root), started by the user data of run.sh, which has already set the two brakes at CAP_MIN and checked this file.
# Loads the public image of AWS on every FPGA, repeats three measures of December 21 on the first one, then trip.c on one FPGA and between every two.
# Prints FNX|... lines on the console, which run.sh reads. At the end it stays on for HOLD_MIN (never past the cap): run.sh terminates it before.
D=${FNX_DIR:-/root/fnx}; mkdir -p "$D"; cd "$D" || exit 1
exec >> "$D/on_machine.log" 2>&1
set -u
export HOME=${HOME:-/root}
AGFI=agfi-09d63a981b83fa3ea        # cl_dram_hbm_dma, XDMA Shell 0x10052623 (cl_dram_hbm_dma/README.md l. 156), the image of December 21
AWS_COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063
T0=${FNX_T0:-$(date +%s)}; LOG=$D/lines.log; : > "$LOG"
CON=${FNX_CON:-/dev/ttyS0}; [ -w "$CON" ] || CON=/dev/console
REPO=$D/repo; LAB=$REPO/lab/rtl-fpga; A=$D/aws-fpga; N=${FNX_FPGA:?}
MEASURE=$D/misura; TRIP=$D/trip; HOLD_MIN=25; NODES=/sys/devices/system/node; MIN_S=60

say() { echo "FNX|$*" | cut -c1-300 | tee -a "$LOG" >> "$CON"; }
minutes() { echo $((($(date +%s) - T0) / 60)); }
limit() { local m=$1; shift; timeout -k 10 $((m * MIN_S)) "$@"; }
end() {
  [ $(($(date +%s) + HOLD_MIN * 60)) -ge $((T0 + CAP_MIN * 60)) ] || shutdown -h +$HOLD_MIN "trip: done"          # never later than the cap
  say "END|$(minutes)min|$1|rows=$(($(grep -c '^FNX|' "$LOG") + 1))|errors=$(grep -c '^FNX|ERRORE' "$LOG")"
  exit 0
}
get_sdk() {
  git init -q "$A" && cd "$A" && git remote add origin https://github.com/aws/aws-fpga.git && git sparse-checkout set --cone sdk shared &&
    limit "$GIT_MIN" git fetch -q --depth 1 origin $AWS_COMMIT && git checkout -q FETCH_HEAD
}
build_tools() { cd "$A/sdk/userspace" && limit "$SDK_MIN" ./mkall_fpga_mgmt_tools.sh; }
load() { # load <slot>
  local d l dbdf bm
  "$TOOLS/fpga-clear-local-image" -S "$1" -H > "$D/clear$1.log" 2>&1
  limit "$IMAGE_MIN" "$TOOLS/fpga-load-local-image" -S "$1" -I $AGFI -H > "$D/load$1.log" 2>&1
  d=$("$TOOLS/fpga-describe-local-image" -S "$1" -R -H 2>&1)
  grep -qE "^AFI +$1 +$AGFI +loaded" <<<"$d" || { say "ERRORE|slot $1: immagine non caricata: $(grep -m1 '^AFI ' <<<"$d" | tr -s ' ' | cut -c1-150)"; return 1; }
  dbdf=$(awk '$1=="AFIDEVICE" && $4=="0xf001" {print $5; exit}' <<<"$d")
  [ -n "$dbdf" ] || { say "ERRORE|slot $1: nessun AFIDEVICE 0xf001"; return 1; }
  setpci -s "$dbdf" 4.w=6                                                     # bus master: off after a load (seen on December 21)
  l=$(lspci -vvs "$dbdf" 2>/dev/null); bm=$(grep -o 'BusMaster[+-]' <<<"$l" | head -1)
  say "immagine|slot=$1|$dbdf|numa=$(sed -n 's/.*NUMA node: *//p' <<<"$l" | head -1)|$bm|$(grep -m1 '^AFI ' <<<"$d" | awk '{print $NF}')"
  [ "$bm" = "BusMaster+" ] || { say "ERRORE|slot $1: bus master spento"; return 1; }
}
lines_of() { # lines_of <minutes> <command>: its FNX lines on the console, all of its output in out.log; at most 6 errors
  local m=$1 rc; shift
  limit "$m" stdbuf -oL "$@" > "$D/out.txt" 2>&1; rc=$?
  cat "$D/out.txt" >> "$D/out.log"
  grep -a '^FNX|' "$D/out.txt" | cut -c1-300 | awk '/^FNX\|ERRORE/ { if (++e > 6) next } { print }' | tee -a "$LOG" >> "$CON"
  [ $rc = 0 ] || say "ERRORE|codice=$rc (124: tempo finito)|${*: -4}"
  return $rc
}

say "START|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo '?')|fpga=$N|commit=${FNX_SHA:0:12}"
IFS=';' read -ra PRINTS <<<"${FNX_PRINTS:-}"; K=0
for c in "${PRINTS[@]}"; do
  read -r h f <<<"$c"; [ -n "${f:-}" ] || continue
  mkdir -p "$REPO/$(dirname "$f")"; curl -fsSL --retry 3 -m 20 "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$f" -o "$REPO/$f"
  [ "$(sha256sum "$REPO/$f" 2>/dev/null | cut -c1-64)" = "$h" ] || { say "ERRORE|file $f mancante o diverso dal commit"; end file; }
  K=$((K + 1))
done
[ $K -gt 0 ] || { say "ERRORE|nessun file da scaricare"; end file; }
. "$LAB/fpga-trip/aws/limits.sh"
[ -n "${FNX_TEST:-}" ] && . "$FNX_TEST"                                       # tests only
say "macchina|$(lscpu 2>/dev/null | awk -F: '/^(Model name|Socket\(s\)|NUMA node\(s\))/{gsub(/^ +/,"",$2); printf "%s=%s;", $1, $2}')"
if ! (get_sdk) > "$D/git.log" 2>&1; then say "ERRORE|aws-fpga non scaricato: $(tail -1 "$D/git.log" | cut -c1-150)"; end sdk; fi
[ "$(git -C "$A" rev-parse HEAD 2>/dev/null)" = $AWS_COMMIT ] || { say "ERRORE|aws-fpga non al commit $AWS_COMMIT"; end sdk; }
(build_tools) > "$D/sdk.log" 2>&1 || { say "ERRORE|strumenti SDK non compilati: $(tail -1 "$D/sdk.log" | cut -c1-150)"; end sdk; }
TOOLS=${TOOLS:-$A/sdk/userspace/fpga_mgmt_tools/src}
export PATH=$TOOLS:$PATH LD_LIBRARY_PATH=$A/sdk/userspace/lib/so${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} FNX_CLI=$TOOLS/fpga-describe-local-image
build() { # build <output> <sources>; no -Werror: gcc 8.5 of Rocky 8 may warn where the one here does not
  local o=$1; shift
  limit "$GCC_MIN" gcc -O2 -Wall -Wextra -std=gnu11 -I"$A/sdk/userspace/include" -I"$A/sdk/userspace/include/hal" "$@" -L"$A/sdk/userspace/lib" -lfpga_mgmt -lrt -lpthread -o "$o" > "$o.log" 2>&1 ||
    { say "ERRORE|$(basename "$o") non compilato: $(grep -m1 error "$o.log" | cut -c1-150)"; return 1; }
}
build "$D/misura" "$LAB/fase3a/misura/misura.c" "$LAB/fase3a/misura/piattaforma_vera.c"
build "$D/trip" "$LAB/fpga-trip/trip.c" "$LAB/fpga-trip/boards_real.c" || end build
sysctl -q vm.nr_hugepages=16
for ((s = 0; s < N; s++)); do load "$s" || { load "$s" || end image; }; done  # one more try
[ -x "$MEASURE" ] && lines_of "$MEASURE_MIN" "$MEASURE" --campioni 5000 --solo M5,M1,M2
nodes=$(ls -d "$NODES"/node[0-9]* 2>/dev/null | wc -l); BIND=(); [ "$nodes" -lt 2 ] || ! command -v numactl >/dev/null || BIND=(numactl --cpunodebind=0 --membind=0)
say "processori|nodi=$nodes|programma e memoria: $([ ${#BIND[@]} -gt 0 ] && echo "sul nodo 0" || { [ "$nodes" -lt 2 ] && echo "un nodo solo" || echo "NON LEGATI, manca numactl"; })"
case $N in
  1) lines_of "$TRIP_MIN" "${BIND[@]}" "$TRIP" --boards 1 --samples 200000;;
  2) lines_of "$TRIP_MIN" "${BIND[@]}" "$TRIP" --boards 2 --samples 50000 --load;;
  *) lines_of "$TRIP_MIN" "${BIND[@]}" "$TRIP" --boards "$N" --samples 5000 --inflight 1,64 --load;;                 # 28 pairs; buffer on node 0, FPGAs on both
esac
end done
