#!/bin/bash
# After launch.sh, as many times as one likes (it never stops a run that is going). In AWS CloudShell, by Mirco:
#   export FNX_SHA=<commit>;  curl -fsSL .../collect.sh | bash
# Downloads the results that are on S3, checks their sha256 and marks them as collected; terminates a machine that has finished, that never
# started or that is past the cap; deletes the alarm of a machine only when it is terminated; says what is left.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
load() { T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; local f
  for f in common.sh limits.sh; do
    curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/f2-exchange-prep/aws/$f" -o "$T/$f" ||
      { echo "ERRORE: $f non scaricato: rilancia lo stesso comando"; exit 1; }
  done; . "$T/common.sh"; read_limits "$T/limits.sh"; }
room() { # room <key> <folder>: does it fit there? If not, says what to do: the results stay in the bucket
  must s3api head-object --bucket "$BUCKET" --key "$1" --query ContentLength --output text
  local free old; free=$(df --output=avail -B1 "$2" | tail -1)
  old=$(stat -c %s "$2/${1##*/}" 2>/dev/null) && free=$((free + old))          # one already here is written over
  [ $((free)) -le $((OUT + 1000000)) ] || return 0
  echo "== risultati $1: NON scaricati: pesano $((OUT / 1000000)) MB e in $2 ci sono $((free / 1000000)) MB liberi (CloudShell ne dà 1.000 nella cartella personale)."
  echo "   Restano nel deposito. Fai posto, oppure scegli un'altra cartella (export FNX_FOLDER=<cartella>), e rilancia."
  BAD=1; return 1
}
value() { sed -nE "s/^$1=(.*)$/\1/p" "$2" | head -1; }

results() {                                                                   # OPEN: runs whose machine is still on, nothing is marked for them unless DONE
  local dir run to file
  find_bucket; [ -n "$BUCKET" ] || { echo "== risultati: nessun deposito"; return; }
  keys results/; local all=$OUT; [ -n "$all" ] || echo "== risultati: nessuno nel deposito $BUCKET"
  for run in $(sed -nE 's|^results/([^/]+)/.*|\1|p' <<<"$all" | sort -u); do
    dir=results/$run; to=${FNX_FOLDER:-$HOME}/fnx-f2x-$run
    if grep -qxF "$dir/COLLECTED" <<<"$all" && [ "${FNX_RISCARICA:-}" != "$run" ]; then
      echo "== risultati $run: già scaricati (per averli di nuovo: export FNX_RISCARICA=$run)"; continue; fi
    if grep -qxF "$dir/COLLECTED" <<<"$all"; then must s3api delete-object --bucket "$BUCKET" --key "$dir/COLLECTED"; fi      # wanted again: the copy in the bucket may be the only one
    if [ "${FNX_PRESI:-}" = "$run" ] && [ "${FNX_RISCARICA:-}" != "$run" ]; then
      must s3api put-object --bucket "$BUCKET" --key "$dir/COLLECTED"; echo "== risultati $run: segnati come presi, perché lo dici tu (FNX_PRESI)"; continue; fi
    mkdir -p "$to"
    if grep -qxF "$dir/DONE" <<<"$all"; then
      room "$dir/results.tar.gz" "$to" || continue
      must s3api get-object --bucket "$BUCKET" --key "$dir/DONE" "$to/DONE"; must s3api get-object --bucket "$BUCKET" --key "$dir/results.tar.gz" "$to/results.tar.gz"; file=results.tar.gz
      [ "$(sha256sum "$to/$file" | cut -c1-64)" = "$(value sha256 "$to/DONE")" ] || { echo "== risultati $run: ROVINATI nello scaricarli, non li segno: rilancia"; BAD=1; continue; }
      echo "== risultati $run: esito \"$(value outcome "$to/DONE")\", $(($(value seconds "$to/DONE") / 60)) min, impronta giusta"
      [ "$(value left_out "$to/DONE")" = 0 ] || echo "   ATTENZIONE: $(value left_out "$to/DONE") file troppo grandi NON sono stati salvati: i nomi sono in out/left-out.txt"
    elif grep -qxF "$run" <<<"$OPEN"; then echo "== risultati $run: la corsa non è finita"; continue
    elif grep -qxF "$dir/results.tar.gz" <<<"$all"; then                     # the machine died between the results and DONE: they are whole all the same
      room "$dir/results.tar.gz" "$to" || continue
      must s3api get-object --bucket "$BUCKET" --key "$dir/results.tar.gz" "$to/results.tar.gz"; file=results.tar.gz
      gzip -t "$to/$file" || { echo "== risultati $run: ROVINATI nello scaricarli, non li segno: rilancia"; BAD=1; continue; }
      echo "== risultati $run: c'è l'archivio finale, ma la macchina si è fermata prima di scrivere l'esito"
      ! tar -tzf "$to/$file" out/left-out.txt > /dev/null 2>&1 || echo "   ATTENZIONE: alcuni file troppo grandi NON sono stati salvati: i nomi sono in out/left-out.txt"
    elif grep -qxF "$dir/partial.tar.gz" <<<"$all"; then
      room "$dir/partial.tar.gz" "$to" || continue
      must s3api get-object --bucket "$BUCKET" --key "$dir/partial.tar.gz" "$to/partial.tar.gz"; file=partial.tar.gz
      gzip -t "$to/$file" || { echo "== risultati $run: copia parziale rovinata, non la segno: rilancia"; BAD=1; continue; }
      echo "== risultati $run: SOLO UNA COPIA PARZIALE (la corsa non è arrivata a salvare tutto)"
    else echo "== risultati $run: niente di utile"; continue; fi
    echo "   in $to/$file (Actions > Download file)"
    if [ -n "${FNX_FOLDER:-}" ]; then                                         # only the home folder of CloudShell outlives the session
      echo "   ATTENZIONE: CloudShell tiene solo la cartella personale, questa sparisce a fine sessione. Porta SUBITO il file sul tuo computer,"
      echo "   poi: unset FNX_RISCARICA; export FNX_PRESI=$run, e rilancia. Fino ad allora per storage.sh delete non sono stati scaricati."; BAD=1; continue; fi
    must s3api put-object --bucket "$BUCKET" --key "$dir/COLLECTED"
  done
}

machine() { # machine <id> <launch time> <state> <run> <its bucket>
  local id=$1 state=$3 run=$4 age why="" t
  t=$(date -u -d "$2" +%s) || die "ora di accensione di $id illeggibile ($2)"
  age=$((($(date +%s) - t) / 60)); signs "$id" "$run" "$5"
  echo "== macchina $id: $state, accesa da $age min"
  if grep -qxF "results/$run/DONE" <<<"$FILES"; then why="ha finito e i risultati sono nel deposito"; fi
  if [ -z "$why" ]; then
    # no sign on the console nor on S3, and AWS answered both: the user data never started, so there is no brake inside the machine
    if [ $STARTED = no ] && [ $KNOWN = yes ] && [ $age -ge $((START_MAX_MIN + 5)) ]; then why="mai partita"
    elif [ $age -ge $((CAP_MIN + START_MAX_MIN)) ]; then why="oltre il tetto"
    elif [ "$state" = stopped ]; then why="ferma ma non cancellata"; fi
  fi
  if [ -n "$why" ]; then
    echo "   la termino: $why"
    terminate "$id" && { echo "   terminata"; return 0; } || { echo "   ERRORE: TERMINAZIONE NON CONFERMATA (l'allarme resta): rilancia questo comando"; BAD=1; }
  else
    must cloudwatch describe-alarms --alarm-names "$ALARM_PREFIX$id" --query 'length(MetricAlarms)' --output text
    [ "$OUT" = 1 ] || { echo "   mancava l'allarme: lo rifaccio"; make_alarm "$id" || { echo "   ERRORE: allarme non creato"; BAD=1; }; }
    tail -n 4 <<<"$SAID" | sed 's/^/   /'
    if [ $LISTED = no ]; then echo "   ERRORE: il deposito della corsa non ha risposto: non so se ha finito. Rilancia adesso."; BAD=1; OPEN+="$run"$'\n'; return; fi
    [ $STARTED = yes ] || echo "   Non c'è ancora un segno che sia partita: rilancia fra 20 minuti."
    echo "   Non ancora finita. Finisce al più tardi il $(italian_time $((t + (CAP_MIN + 5) * 60))) (ora italiana) e si cancella da sola: rilancia da quell'ora."
  fi
  OPEN+="$run"$'\n'
}

main() {
  load; BAD=0; OPEN=""
  # the machines first, each with the bucket written on it: a problem with the buckets (two of them, no answer) must not leave one on
  must ec2 describe-instances --filters Name=tag:$TAG,Values=$TAG_VALUE Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down \
    --query "Reservations[].Instances[].[InstanceId,LaunchTime,State.Name,Tags[?Key=='fnx-run'].Value | [0],Tags[?Key=='fnx-bucket'].Value | [0]]" --output text
  local list; list=$(grep '^i-' <<<"$OUT" || true)
  [ -n "$list" ] || echo "== macchine: nessuna accesa"
  local id when state run bucket
  while read -r id when state run bucket <&3; do [ -z "$id" ] || machine "$id" "$when" "$state" "$run" "$bucket"; done 3<<<"$list"
  results
  echo "== controllo finale"
  # alarms of machines that are no longer there
  must ec2 describe-instances --filters Name=tag:$TAG,Values=$TAG_VALUE Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down --query 'Reservations[].Instances[].[InstanceId]' --output text
  local on; on=$(grep '^i-' <<<"$OUT" || true)
  must cloudwatch describe-alarms --alarm-name-prefix $ALARM_PREFIX --query 'MetricAlarms[].[AlarmName]' --output text
  local a left=0
  for a in $(grep "^$ALARM_PREFIX" <<<"$OUT"); do
    if grep -qxF "${a#"$ALARM_PREFIX"}" <<<"$on"; then left=$((left + 1)); else must cloudwatch delete-alarms --alarm-names "$a"; echo "allarme $a cancellato"; fi
  done
  must ec2 describe-volumes --filters Name=tag:$TAG,Values=$TAG_VALUE --query 'length(Volumes)' --output text
  echo "macchine nostre: $(grep -c . <<<"$on")   allarmi: $left   dischi: $OUT"
  if [ -n "$on" ] || [ $BAD = 1 ]; then echo "Il comando da rilanciare, sempre questo:"; again collect.sh; else echo "Il deposito resta finché non lanci storage.sh delete."; fi
  exit $BAD
}
main "$@"
