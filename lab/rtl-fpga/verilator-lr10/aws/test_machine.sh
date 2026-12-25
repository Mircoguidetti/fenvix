#!/bin/bash
# on_machine.sh run for real on this computer, without AWS, on the small 3x3 chip and with the fake tools of ../fake_tools.sh. Free.
# The two lines of the user-data that switch the machine off are NEVER executed here: they are checked as text, and taken out of the copy that runs.
# apt-get is a fake given by its full path; system services are not touched (FNX_KEEP_TOOLS). So the first run on AWS is also the first of:
# the brakes, the real packages, the build of Verilator on that machine.
# Needs the clone of parendi-paperspace-demo at the pinned commit (PARENDI). Usage: bash test_machine.sh [case ...]
# Cases (default: all, about five minutes because of "late" and "stopped"): brakes sums user-data packages chip full extra program late final stopped
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../../../.." && pwd)
PARENDI=${PARENDI:-/tmp/ext/parendi-paperspace-demo}
SHA=$(git -C "$ROOT" rev-parse HEAD); bad=0
T=$(mktemp -d /tmp/verilator-machine.XXXX); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/home"; TOOLS=$T/tools; bash "$HERE/../fake_tools.sh" "$TOOLS/bin"; export FAULTS=$T/faults; : > "$FAULTS"
printf '#!/bin/sh\nexit 0\n' > "$T/apt-good"; printf '#!/bin/sh\necho "E: fake failure" >&2\nexit 100\n' > "$T/apt-bad"; chmod +x "$T"/apt-*
FNX_LOCALE=$ROOT FNX_SHA=$SHA FNX_TIPO=c7i.16xlarge FNX_SOLO_USERDATA=1 HOME=$T/home bash "$HERE/launch.sh" > "$T/launch.txt" || { cat "$T/launch.txt"; exit 1; }
DATA=$(sed -n 's/^solo user-data: //p' "$T/launch.txt")
grep -vE 'shutdown|poweroff' "$DATA" > "$T/safe.sh"
! grep -qE 'shutdown|poweroff|reboot|halt|apt-get|systemctl' "$T/safe.sh" || { echo "the copy to run still has dangerous lines"; exit 1; }
go() { # $1 case, $2 script, then VAR=value ...: console in $T/$1/console
  local d=$T/$1 s=$2; shift 2; mkdir -p "$d"; : > "$d/console"
  env FNX_APT="$T/apt-good" FNX_RETRY_S=0 FNX_DIR="$d/fnx" FNX_CON="$d/console" FNX_SOURCE="$ROOT" FNX_KEEP_TOOLS="$TOOLS" FNX_GIT_PARENDI="file://$PARENDI" CHIP=3x3 THREADS=2 ALL_PROGRAM="$HERE/../all-cores-6.hex" "$@" \
    bash "$s" > "$d/out" 2>&1; }
want() { # $1 case, $2 text on the console (or !text: must not be there)
  local f=$T/$1/console
  case "$2" in !*) ! grep -qF -- "${2#!}" "$f";; *) grep -qF -- "$2" "$f";; esac || { echo "WRONG ($1): $2"; cat "$f"; bad=1; }; }
lines() { local w g; w=$(sed -n 's/^FNX|END|.*|lines=\([0-9]*\)|.*/\1/p' "$T/$1/console"); g=$(grep -c '^FNX|' "$T/$1/console"); [ "$w" = "$g" ] || { echo "WRONG ($1): END says $w lines, there are $g"; bad=1; }; }
quiet() { sleep 1; ! pgrep -f "$T/$1/fnx" > /dev/null || { echo "WRONG ($1): processes left:"; pgrep -af "$T/$1/fnx" | cut -c1-200; bad=1; }; }
[ $# -gt 0 ] || set -- brakes sums user-data packages chip full extra program late final stopped
other() { # $1 name, $2 sed on limits.sh: a copy of the files in $T/$1-repo and its user-data in $T/$1.sh
  local R=$T/$1-repo L=lab/rtl-fpga/verilator-lr10/aws/limits.sh f; mkdir -p "$R"
  for f in $(sed -n 's/^export FNX_\(SUMS\|EXTRA\)="\(.*\)"$/\2/p' "$DATA" | tr ';' '\n' | awk '{print $2}') lab/rtl-fpga/verilator-lr10/aws/on_machine.sh; do mkdir -p "$R/$(dirname "$f")"; cp "$ROOT/$f" "$R/$f"; done
  sed -i "$2" "$R/$L"; sed "s/$(sha256sum "$ROOT/$L" | cut -c1-64)/$(sha256sum "$R/$L" | cut -c1-64)/" "$T/safe.sh" > "$T/$1.sh"; }
for c in "$@"; do
  case $c in
    brakes) # as text: both present, with the ceiling of limits.sh, before anything is downloaded
      C=$(sed -n 's/^CEILING_MIN=//p' "$HERE/limits.sh"); grep -v '^#' "$DATA" > "$T/code"
      [ "$(sed -n 2p "$T/code" | cut -c1-6)" = export ] && grep -qF "export CEILING_MIN=$C " "$T/code" && [ "$(sed -n 3p "$T/code" | cut -c1-16)" = "export FNX_EXTRA" ] && [ "$(sed -n '4p' "$T/code")" = "shutdown -h +\$CEILING_MIN \"verilator-lr10: ceiling\"" ] \
        && [ "$(sed -n '5p' "$T/code")" = 'nohup bash -c "sleep ${FNX_BRAKE_S:-$((CEILING_MIN*60))}; poweroff -f" >/dev/null 2>&1 &' ] || { echo "WRONG (brakes)"; head -6 "$T/code" | cut -c1-200; bad=1; };;
    sums) sed 's/^export FNX_SUMS="[0-9a-f]\{8\}/export FNX_SUMS="00000000/' "$T/safe.sh" > "$T/sums.sh"; go sums "$T/sums.sh"; want sums "ERROR|file"; want sums "|files|lines=";;
    user-data) sed 's/= [0-9a-f]\{64\} \]/= 0000 ]/' "$T/safe.sh" > "$T/wrong.sh"; go user-data "$T/wrong.sh"
      want user-data "ERROR|on_machine.sh missing or different"; want user-data "FNX|END|0min|files|lines=3";;
    packages) go packages "$T/safe.sh" FNX_APT="$T/apt-bad"; want packages "ERROR|setup|packages not installed: E: fake failure"; want packages "|setup|lines=";;
    chip) go chip "$T/safe.sh" FNX_GIT_PARENDI="file://$T/nothing"; want chip "ERROR|setup|chip not downloaded"; want chip "|setup|lines=";;
    stopped) echo "guide-4 wait" > "$T/wait"; # "minutes" of one second: the build is stopped at its limit, nothing goes on beside the next stages, the number comes from what was built
      go stopped "$T/safe.sh" FNX_MINUTE_S=1 VJOBS=2 THREADS="2 4" FAULTS="$T/wait"; want stopped "ERROR|time|stage build stopped"; want stopped "FNX|NUMBER|"; want stopped "|2|pinned|"; want stopped "|number|lines="; quiet stopped;;
    full) go full "$T/safe.sh"; want full "FNX|NUMBER|"; want full "|number|lines="; want full "FNX|MISSING|nothing"; want full "!ERROR|"; want full "FNX|ALLCORES|MISSING|nothing"; want full "|errors=0|allcores_errors=0"; quiet full;;
    extra) # a file of the last stage is not the right one: the number arrives whole, only the case with every core is missing
      sed 's/^export FNX_EXTRA="[0-9a-f]\{8\}/export FNX_EXTRA="00000000/' "$T/safe.sh" > "$T/extra.sh"; go extra "$T/extra.sh"
      want extra "FNX|NUMBER|"; want extra "FNX|MISSING|nothing"; want extra "ALLCORES|ERROR|file"; want extra "ALLCORES|MISSING|everything"; want extra "|number|lines="; want extra "|errors=0|allcores_errors=1"; want extra "!ALLCORES|PAIR"; quiet extra;;
    program) go program "$T/safe.sh" ALL_PROGRAM="$HERE/limits.sh"; want program "FNX|NUMBER|"; want program "FNX|MISSING|nothing"; want program "not the expected one"; want program "ALLCORES|MISSING|everything"; want program "|errors=0|allcores_errors=1"; quiet program;;
    late) # a run of the last stage never ends: it is stopped at the limit of the final runs, and what was measured is reported. "Minutes" of one second
      other late 's/^FINAL_END_MIN=.*/FINAL_END_MIN=110/; s/^\(SCAN\|SELECT\|OPTIONS\)_END_MIN=.*/\1_END_MIN=105/; s/^BUILD_END_MIN=.*/BUILD_END_MIN=60/'; echo "full-pgo-2 12 hang" > "$T/never"
      go late "$T/late.sh" FNX_SOURCE="$T/late-repo" FNX_MINUTE_S=1 FAULTS="$T/never"; want late "FNX|NUMBER|"; want late "FNX|MISSING|nothing"; want late "|late|stopped after"; want late "NO ANSWER: 1 whole pairs of 5"
      want late "ERROR|time|pair 1 of guide"; want late "ALLCORES|MISSING|full-pgo-2-pinned guide-2-pinned"; want late "|errors=0|allcores_errors=2"; want late "!stopped at its limit"; quiet late;;
    final) # the last stage is stopped at its limit: the report comes out all the same. The limits are only shorter, in a copy of the files
      other final 's/^FINAL_END_MIN=.*/FINAL_END_MIN=40/; s/^\(SCAN\|SELECT\|OPTIONS\)_END_MIN=.*/\1_END_MIN=38/'; echo "guide-2 9 hang" > "$T/hang"; for x in guide-gcc thread-pgo full-pgo paper; do echo "$x-2 3 hang" >> "$T/hang"; done
      go final "$T/final.sh" FNX_SOURCE="$T/final-repo" FNX_MINUTE_S=1 FAULTS="$T/hang"; want final "ERROR|time|stage"; want final "FNX|NUMBER|none"; want final "FNX|MISSING|"; want final "|no-number|lines="; want final "!ALLCORES|PAIR"; quiet final;;
    *) echo "unknown case $c"; exit 2;;
  esac
  [ $c = brakes ] || lines "$c"; echo "case $c done"
done
[ $bad = 0 ] && echo "machine: all the cases hold" || { echo "machine: SOMETHING IS WRONG"; exit 1; }
