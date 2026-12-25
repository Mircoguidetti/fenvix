#!/bin/bash
# Runs on the rented machine (root, Ubuntu 24.04), started by the user-data of launch.sh, which has already set the two brakes (shutdown -h
# +CEILING_MIN and poweroff -f) and checked the sha256 of this file. Plan: docs/rtl-fpga/verilator-lr10/PIANO.md.
# Installs the tools, builds Verilator 5.054, downloads the chip, runs bench.sh stage by stage, each with its time limit. Writes lines "FNX|..."
# on the serial console, which collect.sh reads. After FNX|END it stays on until collect.sh or the ceiling.
# From the user-data: FNX_SHA, FNX_SUMS ("sha256 path;" of the files at the commit), FNX_EXTRA (the same for the files of the last stage, which may
# be missing: PIANO-97-CORE.md), FNX_T0 (start of the user-data).
# Only for the tests here (test_machine.sh): FNX_DIR, FNX_CON, FNX_SOURCE (root of the repository to copy from), FNX_MINUTE_S (seconds in a
# "minute" of the limits), FNX_GIT_VERILATOR and FNX_GIT_PARENDI (other addresses), FNX_KEEP_TOOLS (tools already there: folder with bin/, verilator in it;
# system services are not touched), FNX_APT (a fake apt-get), FNX_RETRY_S.
D=${FNX_DIR:-/root/fnx}; mkdir -p "$D/files"; cd "$D"
exec >> "$D/output.log" 2>&1   # only the FNX lines go to the console
set -u
export HOME=${HOME:-/root} DEBIAN_FRONTEND=noninteractive   # cloud-init does not set HOME
T0=${FNX_T0:-$(date +%s)}; MINUTE=${FNX_MINUTE_S:-60}
CON=${FNX_CON:-/dev/ttyS0}; [ -w "$CON" ] || CON=/dev/console
FNX_LINES=$D/lines.txt; : > "$FNX_LINES"
VERILATOR_COMMIT=bbb60a403932a9f695cb6ff001ceb73de6ad9234   # v5.054, as installa.sh
PARENDI_COMMIT=46cb8a77c078a2ff19369894f2f8b80c55cd0037
say() { echo "FNX|$*" | cut -c1-300 | tee -a "$FNX_LINES" >> "$CON"; }
minutes() { echo $(( ($(date +%s) - T0) / 60 )); }
left() { local s=$(( T0 + $1 * MINUTE - $(date +%s) )); [ $s -gt 0 ] || s=1; echo $s; }   # seconds to minute $1 of the run
end() { local n e; n=$(grep -c '^FNX|' "$FNX_LINES"); e=$(grep -c '^FNX|ERROR' "$FNX_LINES")   # collect.sh compares the number of lines
  say "END|$(minutes)min|$1|lines=$((n+1))|errors=$e|allcores_errors=$(grep -c '^FNX|ALLCORES|ERROR' "$FNX_LINES")"; exit 0; }
say "START|$(date -u +%FT%TZ)|$(curl -sf -m 2 http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null || echo '?')|commit=${FNX_SHA:0:12}"

# 1. files at the commit, checked with the sums of launch.sh
get() { # $1 sha256, $2 path: into files/
  local b; b=$D/files/$(basename "$2")
  if [ -n "${FNX_SOURCE:-}" ]; then cp "$FNX_SOURCE/$2" "$b"
  else timeout -k 5 100 curl -fsSL --retry 3 -m 30 "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$2" -o "$b"; fi
  [ "$(sha256sum "$b" 2>/dev/null | cut -c1-64)" = "$1" ]; }
N=0; IFS=';' read -ra PAIRS <<<"${FNX_SUMS:-}"
for pair in "${PAIRS[@]}"; do
  read -r h f <<<"$pair"; [ -n "${f:-}" ] || continue
  get "$h" "$f" || { say "ERROR|file $f missing or different from the commit"; end files; }
  N=$((N+1))
done
[ $N = 6 ] || { say "ERROR|$N files in the sums (6 expected)"; end files; }
for v in SETUP_END_MIN BUILD_END_MIN SCAN_END_MIN SELECT_END_MIN OPTIONS_END_MIN FINAL_END_MIN RUN_MAX_S; do
  grep -qE "^$v=[0-9]+$" files/limits.sh || { say "ERROR|limits.sh unreadable ($v)"; end files; }; done
. files/limits.sh
say "files|$N at the commit|$(minutes)min"

# 2. tools. Background services that could steal time from the runs are stopped first.
[ -n "${FNX_KEEP_TOOLS:-}" ] || systemctl stop unattended-upgrades.service apt-daily.timer apt-daily-upgrade.timer apt-daily.service snapd.service snapd.socket 2>/dev/null
fetch() { # $1 address, $2 commit, $3 folder: only that commit, without the history
  rm -rf "$3"; git init -q "$3" && timeout "$(left "$SETUP_END_MIN")" git -C "$3" fetch -q --depth 1 "$1" "$2" && git -C "$3" checkout -q FETCH_HEAD && [ "$(git -C "$3" rev-parse HEAD)" = "$2" ]; }
setup() {
  APT="${FNX_APT:-apt-get} -y -o DPkg::Lock::Timeout=300 -o Acquire::Retries=3"
  # "update" does not wait for the lock of another update, so it is tried again
  timeout "$(left "$SETUP_END_MIN")" bash -c "for i in 1 2 3 4 5 6; do $APT update && break; sleep ${FNX_RETRY_S:-10}; done; $APT install --no-install-recommends git make autoconf flex bison libfl-dev help2man perl python3 g++ clang-18 libclang-rt-18-dev llvm-18 numactl zlib1g-dev" > apt.log 2>&1 \
    || { say "ERROR|setup|packages not installed: $(grep -m1 '^E:' apt.log | cut -c1-150)"; return 1; }
  mkdir -p bin; ln -sf /usr/bin/clang++-18 bin/clang++; ln -sf /usr/bin/llvm-profdata-18 bin/llvm-profdata; export PATH=$D/bin:$PATH
  fetch "${FNX_GIT_PARENDI:-https://github.com/epfl-vlsc/parendi-paperspace-demo}" $PARENDI_COMMIT "$D/parendi" || { say "ERROR|setup|chip not downloaded"; return 1; }
  say "chip downloaded|$(minutes)min"
  if [ -n "${FNX_KEEP_TOOLS:-}" ]; then T=$FNX_KEEP_TOOLS; export PATH=$T/bin:$PATH; else T=$D/tools
    fetch "${FNX_GIT_VERILATOR:-https://github.com/verilator/verilator}" $VERILATOR_COMMIT "$D/verilator-src" || { say "ERROR|setup|Verilator not downloaded"; return 1; }
    ( cd verilator-src && autoconf && ./configure --prefix="$T" && timeout "$(left "$SETUP_END_MIN")" make -j "$(nproc)" && make install ) > verilator-build.log 2>&1 \
      || { say "ERROR|setup|Verilator not built: $(tail -1 verilator-build.log | cut -c1-120)"; return 1; }
  fi
  export VERILATOR=$T/bin/verilator; say "tools ready|$(minutes)min"; }
setup || end setup

# 3. the measurement. Every stage has its own end: what does not fit is stopped, so that the final runs always have their time.
export WORK=$D/work CHIP=${CHIP:-lr10} PARENDI=$D/parendi MEMORY_SV=$D/files/SimRAMLoadHex.sv RUN_MAX=${RUN_MAX:-$RUN_MAX_S} FNX_LINES CONSOLE=$CON
stage() { # $1 name, $2 minute when it must have ended
  # timeout makes a process group of its own: at the limit it stops the script, the builds and the runs under it
  timeout -k 20 "$(left "$2")" bash "$D/files/bench.sh" "$1"; local rc=$?
  if [ $rc = 124 ] || [ $rc = 137 ]; then say "ERROR|time|stage $1 stopped at its limit"; fi
  say "stage|$1|rc=$rc|$(minutes)min"; return $rc; }
stage prepare "$SETUP_END_MIN" || end prepare
stage build "$BUILD_END_MIN"; stage scan "$SCAN_END_MIN"; stage select "$SELECT_END_MIN"; stage options "$OPTIONS_END_MIN"; stage final "$FINAL_END_MIN"
grep -q '^FNX|NUMBER|' "$FNX_LINES" || stage report $((FINAL_END_MIN+2))   # "final" was stopped: what there is, and what is missing
grep -q '^FNX|NUMBER|[0-9]' "$FNX_LINES" || end no-number

# 4. the program where every core works, in the time that the final runs have left. The number is already on the console: nothing here can change it.
allcores() {
  local h f n=0 rc extra
  [ $(( T0 + FINAL_END_MIN * MINUTE )) -gt "$(date +%s)" ] || { say "ALLCORES|ERROR|time|none left"; return; }
  IFS=';' read -ra extra <<<"${FNX_EXTRA:-}"
  for pair in "${extra[@]}"; do
    read -r h f <<<"$pair"; [ -n "${f:-}" ] || continue
    get "$h" "$f" || { say "ALLCORES|ERROR|file $f missing or different from the commit"; return; }; n=$((n+1)); done
  [ $n = 3 ] || { say "ALLCORES|ERROR|$n files in the sums (3 expected)"; return; }
  # its runs stop at FINAL_END_MIN; two minutes more for its report, as for the report above
  ALL_END=$(( T0 + FINAL_END_MIN * MINUTE )) timeout -k 20 "$(left $((FINAL_END_MIN+2)))" bash "$D/files/bench.sh" allcores; rc=$?
  if [ $rc = 124 ] || [ $rc = 137 ]; then say "ALLCORES|ERROR|time|stopped at its limit"; fi
  say "ALLCORES|stage|rc=$rc|$(minutes)min"; }
allcores
grep -q '^FNX|ALLCORES|MISSING|' "$FNX_LINES" || say "ALLCORES|MISSING|everything"
end number
