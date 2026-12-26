#!/bin/bash
# Runs on the f2.6xlarge (root), started by the user data of launch.sh, which has already set the two brakes at CAP_MIN and checked this file.
# Steps, each with its own time limit (limits.sh): files -> can we write on S3? -> payload prepare -> payload run -> results on S3 -> off.
# The payload is a bash script of the repo, started in the folder of the files:
#   <payload> prepare      drivers, huge pages, FPGA image $FNX_AGFI. Exit code not 0: no run
#   <payload> run          the run. It must add something to $FNX_OUT/progress.txt at least every STALL_MIN minutes, or it is stopped.
#   everything it leaves in $FNX_OUT goes to S3: a copy every PARTIAL_EVERY_MIN, if it is under 5 GB and 3 minutes are enough to compress it, and one at the end, however the run ends.
#   S3 takes 5 GB in one file: when the last archive is bigger, or there is no time to compress it all, the biggest files stay out and are lost with the machine (their names go in
#   left-out.txt). A payload must keep its results under 5 GB in all, compressed.
#   To stop it: SIGTERM to all its processes, SIGKILL 60 s later. On SIGTERM it should turn the exchange off (contract, rule 8).
# Prints FNX|... lines on the console of the machine, which launch.sh and collect.sh read.
D=${FNX_DIR:-/root/fnx}; mkdir -p "$D/files" "$D/out"; exec >> "$D/on_machine.log" 2>&1
set -u
export HOME=${HOME:-/root} FNX_OUT=$D/out FNX_LOG=$D/lines.log FNX_CON=${FNX_CON:-/dev/ttyS0}
[ -w "$FNX_CON" ] || FNX_CON=/dev/console
MIN_S=${FNX_MIN_S:-60}                                                        # seconds in a minute: less only in the tests
T0=${FNX_T0:-$(date +%s)}
now() { echo $(($(date +%s) - T0)); }
say() { echo "FNX|$*" | cut -c1-300 | tee -a "$FNX_LOG" >> "$FNX_CON"; }
s3() { FNX_SAVE_MAX_S=$1 bash "$D/files/save_dcp.sh" "${@:2}"; }              # s3 <max seconds> check|put ...

S3_LIMIT=${FNX_S3_LIMIT:-5000000000}                                          # another value only in the tests
zip() { # zip <second of the run when the packing must be over> <arguments of tar>: half of the time left, so that another try, and the way to S3, still fit. 2: there was not enough
  local start=$(now) max; max=$((($1 - start) / 2)); [ $max -ge 1 ] || max=1
  timeout -k 5 $max tar -czf "${@:2}"; [ $? -le 1 ] && return                  # 1: a file changed while it was read; the archive is there
  [ "$(now)" -lt $((start + max)) ] || return 2
  return 1
}
pack() { # pack <archive> <second of the run when it must be over> last|hourly. If it is too big for S3 the biggest files stay out: chosen by how much the whole compressed, then, if not enough by plain size.
  # If there was no time for the whole, by plain size at once. The hourly archive has everything or is given up: a poorer one would replace the good one that is already on S3
  local full=0 way ways="compressed plain"
  : > "$D/left-out.txt"; rm -f "$FNX_OUT/left-out.txt"
  zip "$2" "$1" -C "$D" out
  case $? in
    0) full=$(stat -c %s "$1"); [ "$full" -ge "$S3_LIMIT" ] || return 0;;
    2) ways=plain;;                                                           # what is under the limit without compression takes minutes
    *) return 1;;
  esac
  [ "$3" = last ] || return 1
  for way in $ways; do
    (cd "$D" && find out -type f -printf '%s %p\n' | sort -n) | awk -v limit="$S3_LIMIT" -v full="$full" -v way=$way '
      { size[NR] = $1 + 1024; all += $1 + 1024; sub(/^[0-9]+ /, ""); name[NR] = $0 }
      END { rate = 1.1 * full / all; if (way == "plain" || rate > 1) rate = 1
            for (i = 1; i <= NR; i++) { sum += size[i] * rate; if (sum > 0.98 * limit) print name[i] } }' > "$D/left-out.txt"
    [ ! -s "$D/left-out.txt" ] || cp "$D/left-out.txt" "$FNX_OUT/"
    zip "$2" "$1" -C "$D" --anchored --no-wildcards --exclude-from="$D/left-out.txt" out || { [ $? = 2 ] && continue; return 1; }
    [ "$(stat -c %s "$1")" -lt "$S3_LIMIT" ] || continue
    [ ! -s "$D/left-out.txt" ] || say "ERRORE|risultati troppo grandi per S3 o per il tempo rimasto|restano fuori $(grep -c . "$D/left-out.txt") file, i più grandi: elenco in left-out.txt"; return 0
  done
  return 1
}

finish() { # finish <outcome>: results on S3, then off. If S3 does not take them: try again for HOLD_MIN, never past the cap
  local outcome=$1 saved=no hold end=$((OFF_AFTER_MIN * MIN_S))
  say "SAVE|$(now)s|$1"
  cp "$FNX_LOG" "$D/on_machine.log" "$FNX_OUT/" 2>/dev/null
  save() { # save <seconds for each file>: what is already done is not done again
    if [ ! -s "$D/DONE" ]; then
      pack "$D/results.tar.gz" $(((CAP_MIN - 5) * MIN_S)) last || { say "ERRORE|archivio dei risultati non riuscito"; : > "$D/partial.tar.gz"; return 1; }          # room on the disk for the next time
      printf 'sha256=%s\nsize=%s\noutcome=%s\nseconds=%s\ncommit=%s\nagfi=%s\nleft_out=%s\n' "$(sha256sum "$D/results.tar.gz" | cut -c1-64)" "$(stat -c %s "$D/results.tar.gz")" "$outcome" "$(now)" "$FNX_SHA" "${FNX_AGFI:-}" "$(grep -c . "$D/left-out.txt")" > "$D/DONE"
    fi
    s3 "$1" put "$FNX_BUCKET" "$D/results.tar.gz" "results/$FNX_RUN/results.tar.gz" && s3 "$1" put "$FNX_BUCKET" "$D/DONE" "results/$FNX_RUN/DONE"
  }
  save $((SAVE_MAX_MIN * MIN_S / 2)) && saved=yes
  hold=$(($(now) + HOLD_MIN * MIN_S)); [ $hold -lt $(((CAP_MIN - 5) * MIN_S)) ] || hold=$(((CAP_MIN - 5) * MIN_S))
  while [ $saved = no ] && [ "$(now)" -lt $hold ]; do say "ERRORE|risultati non salvati, riprovo"; sleep $((5 * MIN_S)); save $((5 * MIN_S)) && saved=yes; done
  [ $saved = yes ] && say "END|$1|salvato in results/$FNX_RUN" || say "END|$1|non salvato"
  # a new order replaces the one at the cap, so never a later one; poweroff -f at the cap stays anyway
  [ $(($(now) + end)) -lt $((CAP_MIN * MIN_S)) ] && shutdown -h +$OFF_AFTER_MIN "f2 exchange: done"
  exit 0
}

stop_group() { # stop_group <pid = group>: SIGTERM, up to 60 s, SIGKILL
  local i; kill -TERM -- "-$1" 2>/dev/null
  for i in $(seq 1 60); do kill -0 -- "-$1" 2>/dev/null || return; sleep "$(awk "BEGIN {print $MIN_S / 60}")"; done
  kill -KILL -- "-$1" 2>/dev/null
}
strays() { # what the payload left running outside its group (setsid, daemons): they all have FNX_STEP in their environment
  local p
  for p in /proc/[0-9]*; do tr '\0' '\n' 2>/dev/null < "$p/environ" | grep -qxF "FNX_STEP=$1" && kill -KILL "${p#/proc/}" 2>/dev/null; done
}
size() { stat -c %s "$FNX_OUT/progress.txt" 2>/dev/null || echo 0; }

step() { # step prepare|run <max minutes>: RESULT = ok | code N | time | stalled
  local pid start last seen partial rc
  ( cd "$D/files" && export FNX_STEP=$FNX_RUN-$1 && exec setsid bash "$PAYLOAD" "$1" ) > "$FNX_OUT/$1.log" 2>&1 & pid=$!
  start=$(now); last=$start; seen=$(size); partial=$start; RESULT=""
  while kill -0 $pid 2>/dev/null; do
    sleep "$(awk "BEGIN {print $MIN_S / 6}")"
    [ $(($(now) - start)) -lt $(($2 * MIN_S)) ] || { RESULT=time; break; }
    [ "$1" = run ] || continue
    if [ "$(size)" != "$seen" ]; then seen=$(size); last=$(now); fi
    [ $(($(now) - last)) -lt $((STALL_MIN * MIN_S)) ] || { RESULT=stalled; break; }
    if [ $(($(now) - partial)) -ge $((PARTIAL_EVERY_MIN * MIN_S)) ]; then partial=$(now)
      say "PROGRESS|$(now)s|$(tail -n 1 "$FNX_OUT/progress.txt" 2>/dev/null | tr -cd ' -~' | cut -c1-200)"
      pack "$D/partial.tar.gz" $(($(now) + 6 * MIN_S)) hourly && s3 $((3 * MIN_S)) put "$FNX_BUCKET" "$D/partial.tar.gz" "results/$FNX_RUN/partial.tar.gz" || say "ERRORE|copia di ogni ora saltata"
    fi
  done
  if [ -n "$RESULT" ]; then stop_group $pid; wait $pid 2>/dev/null
  else wait $pid; rc=$?; [ $rc = 0 ] && RESULT=ok || RESULT="code $rc"; kill -KILL -- "-$pid" 2>/dev/null; fi             # nothing it left running stays
  [ "$1" = prepare ] || strays "$FNX_RUN-$1"                                 # what `prepare` leaves running may be a service of the run
  say "$1|$(now)s|$RESULT"
}

say "START|$(date -u +%FT%TZ)|commit=${FNX_SHA:0:12}|run=$FNX_RUN"
IFS=';' read -ra PRINTS <<<"${FNX_PRINTS:-}"; N=0
for c in "${PRINTS[@]}"; do
  read -r h f <<<"$c"; [ -n "${f:-}" ] || continue
  b=$D/files/$(basename "$f")
  timeout -k 5 300 curl -fsSL --retry 3 -m 60 "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$f" -o "$b"
  [ "$(sha256sum "$b" 2>/dev/null | cut -c1-64)" = "$h" ] || { say "END|ERRORE file $f mancante o diverso dal commit|non salvato"; shutdown -h +5; exit 1; }
  N=$((N + 1))
done
[ $N -ge 3 ] || { say "END|ERRORE solo $N file|non salvato"; shutdown -h +5; exit 1; }
. "$D/files/limits.sh"
[ -n "${FNX_LIMITS:-}" ] && . "$FNX_LIMITS"                                                                                # tests only
PAYLOAD=$(basename "$FNX_PAYLOAD")
# without a place for the results 20 hours would be thrown away: stop now. STARTED tells collect.sh that the run is alive when the console does not
date -u +%FT%TZ > "$D/STARTED"
s3 $((5 * MIN_S)) check "$FNX_BUCKET" && s3 $((5 * MIN_S)) put "$FNX_BUCKET" "$D/STARTED" "results/$FNX_RUN/STARTED" || { say "END|ERRORE questa macchina non scrive nel deposito|non salvato"; shutdown -h +5; exit 1; }
: > "$FNX_OUT/progress.txt"
step prepare "$PREP_MAX_MIN"; [ "$RESULT" = ok ] || finish "ERRORE preparazione: $RESULT"
step run "$RUN_MAX_MIN"
case "$RESULT" in ok) finish ok;; time) finish "tempo massimo";; stalled) finish "ERRORE ferma da $STALL_MIN minuti";; *) finish "ERRORE corsa: $RESULT";; esac
