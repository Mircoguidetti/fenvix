#!/bin/bash
# After launch.sh, as many times as one likes (it never stops a run that is going). In AWS CloudShell, by Mirco:
#   export FNX_SHA=<commit>; curl -fsSL .../collect.sh | bash
# For each of our machines: saves the results here, then tries the alarm on the machine (does it really terminate it?), writes the verdict, terminates
# what is still on, deletes the alarm of a machine only when it is terminated, says what is left.
# The verdict is written BEFORE any termination of ours and never computed again: ours leaves the same traces as that of the alarm (PIANO.md, section 3).
# In ~/fnx-short-<machine>/: console.txt, results.txt (complete), fired (code and time of the trial), verdict, *.json (what AWS said), closed.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
P=lab/rtl-fpga/f2-short-run/aws

look() { sleep "$WAIT_S"; }
save_json() { aws "${@:2}" --output json > "$W/$1.new" 2>/dev/null && mv "$W/$1.new" "$W/$1.json" || : > "$W/$1.json"; }      # empty: AWS did not answer
write_verdict() { [ -s "$W/verdict" ] || echo "$1" > "$W/verdict"; }
state() {                                                                     # STATE, SINCE (epoch of the start)
  local when
  if ask ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].[State.Name,LaunchTime]' --output text; then
    read -r STATE when <<<"$OUT"; : > "$W/seen"; SINCE=$(date -u -d "$when" +%s) || die "ora di accensione illeggibile: $when"
  else                                                                        # AWS forgets a terminated machine after about an hour, and may not know a new one yet
    STATE=gone; SINCE=0; [ -e "$W/seen" ] || [ $(($(date +%s) - $(stat -c %Y "$W"))) -gt 10800 ] || STATE=unknown
  fi
}
rows() { cat "$1" 2>/dev/null | grep -c '^FNX|'; }                              # 0 too when the file is not there
field() { grep '^FNX|END|' "$W/console.txt" 2>/dev/null | tail -1 | tr '|' '\n' | sed -n "s/^$1=//p"; }

read_console() {                                                              # KNOWN=no: AWS did not answer. Keeps the fullest answer
  KNOWN=no; console "$ID" || return
  KNOWN=yes; printf '%s\n' "$SAID" > "$W/console.new"
  [ "$(rows "$W/console.new")" -ge "$(rows "$W/console.txt")" ] && mv "$W/console.new" "$W/console.txt"
}
complete() { local want; want=$(field rows); [[ "$want" =~ ^[0-9]+$ ]] && [ "$(rows "$W/console.txt")" -ge "$want" ]; }

close_machine() { # close_machine <verdict if there is none yet>: terminates what is on; the alarm goes only after that
  write_verdict "$1"
  state
  case $STATE in
    gone|terminated) drop_alarm "$ID";;
    *) echo "   termino la macchina"; terminate "$ID" || { echo "   ERRORE: TERMINAZIONE NON CONFERMATA (l'allarme resta): rilancia questo comando"; BAD=1; return; };;
  esac
  : > "$W/closed"
}

ask_history() {
  save_json history cloudwatch describe-alarm-history --alarm-name "$ALARM_PREFIX$ID"
  save_json instances ec2 describe-instances --instance-ids "$ID"
}
judge() {                                                                     # looks at the trial written in `fired`. 0: verdict written. 3: never fired. 4: AWS did not say
  local code at end rc text last
  read -r code at < "$W/fired"; end=$((at + JUDGE_MIN * 60)); [ $end -ge $(($(date +%s) + 2 * WAIT_S)) ] || end=$(($(date +%s) + 2 * WAIT_S))      # later: three looks
  while :; do
    last=""; [ "$(date +%s)" -lt $end ] || last=--last
    ask_history
    text=$(python3 "$T/$P/judge.py" verdict "$W/history.json" "$W/instances.json" "$code" "$at" "$JUDGE_MIN" $last); rc=$?
    echo "   $text"
    [ $rc != 0 ] || { write_verdict "$text"; return 0; }
    [ -z "$last" ] || return $rc
    look
  done
}

try_alarm() {                                                                 # the results are safe and the machine is on
  local off code end text rc try at
  if [ -s "$W/fired" ]; then
    echo "== la prova dell'allarme era già cominciata: la giudico"
    judge; rc=$?
    [ $rc != 0 ] || return 0
    if [ $rc = 4 ] && [ $STATE = gone ] && [ -s "$W/history.json" ]; then       # an hour after the end AWS does not know the machine any more
      write_verdict "DA LEGGERE: AWS ha già dimenticato la macchina e non dice come si è spenta; la storia dell'allarme è qui sotto"; return 0; fi
    [ $rc = 3 ] || return 1
    echo "   non era mai partita: la rifaccio"; rm -f "$W/fired"
  fi
  off=$(field off)
  if ! [[ "$off" =~ ^[0-9]+$ ]] || [ $((off - $(date +%s))) -lt $((TEST_NEEDS_MIN * 60)) ]; then
    write_verdict "NON FATTA: la macchina si spegne da sola fra meno di $TEST_NEEDS_MIN minuti, la prova non direbbe niente"; return 0; fi
  echo "== prova dell'allarme: può spegnere davvero la macchina? (fino a $((ALARM_READY_MIN + JUDGE_MIN)) min; premi un tasto ogni tanto; se la pagina si chiude rilancia lo stesso comando entro un'ora; NON spegnere la macchina a mano)"
  end=$(($(date +%s) + ALARM_READY_MIN * 60))
  while :; do
    save_json alarms cloudwatch describe-alarms --alarm-names "$ALARM_PREFIX$ID"
    ! grep -q '"MetricAlarms": \[\]' "$W/alarms.json" || { echo "   manca l'allarme: lo faccio adesso"; make_alarm "$ID" || echo "   AWS non lo ha fatto: riprovo"; }      # launch.sh stopped before it
    save_json stats cloudwatch get-metric-statistics --namespace AWS/EC2 --metric-name CPUUtilization --dimensions "Name=InstanceId,Value=$ID" --statistics Maximum --period 300 \
      --start-time "$(date -u -d "@$((SINCE - 300))" +%FT%TZ)" --end-time "$(date -u -d "@$(($(date +%s) + 300))" +%FT%TZ)"
    save_json history cloudwatch describe-alarm-history --alarm-name "$ALARM_PREFIX$ID"
    text=$(python3 "$T/$P/judge.py" ready "$W/alarms.json" "$W/stats.json" "$W/history.json" "$ID" "$CAP_MIN"); rc=$?
    echo "   $text"
    [ $rc != 0 ] || break
    [ $rc = 1 ] && [ "$(date +%s)" -lt $end ] || { write_verdict "NON FATTA: $text"; return 0; }
    look
  done
  code=fnx-trial-$(head -c 6 /dev/urandom | od -An -tx1 | tr -d ' \n')
  for try in 1 2 3; do                                                        # an error may be a lost answer: again only if the history does not have it
    at=$(date +%s); echo "$code $at" > "$W/fired"
    aws cloudwatch set-alarm-state --alarm-name "$ALARM_PREFIX$ID" --state-value ALARM --state-reason "$code: does this alarm really terminate the machine?" && break
    echo "   AWS non ha confermato lo scatto: guardo la storia"; look
    ask_history; python3 "$T/$P/judge.py" verdict "$W/history.json" "$W/instances.json" "$code" "$at" "$JUDGE_MIN" --last > /dev/null; [ $? = 3 ] || break
  done
  judge; rc=$?
  case $rc in 0) return 0;; 3) write_verdict "NON FATTA: AWS non ha fatto scattare l'allarme"; return 0;; esac
  return 1
}

machine() {
  local i age why="" looks=$((WAIT_END_MIN * 60 / WAIT_S))
  W=$(folder "$ID"); mkdir -p "$W"; state
  echo "== macchina $ID: $STATE"
  [ $STATE != unknown ] || { echo "   AWS non la vede. Se è stata accesa da poco, rilancia fra 2 minuti. Se è passata più di un'ora si è già spenta: rilancia dopo 3 ore dall'accensione, per chiudere."; UNKNOWN+=" $ID"; BAD=1; return; }
  if [ ! -s "$W/results.txt" ]; then                                          # first the results
    for i in $(seq 0 $looks); do
      read_console; [ -z "$(field rows)" ] || ! complete || break
      case $STATE in running|pending) ;; *) break;; esac
      [ $i -lt $looks ] || break
      [ -z "$(field rows)" ] || [ $((i * WAIT_S)) -lt 180 ] || break                         # finished, but lines are missing: they do not come later
      echo "   la prova va avanti, $(rows "$W/console.txt") righe"; look; state
    done
    if complete; then cp "$W/console.txt" "$W/results.txt"; echo "   risultati completi, salvati in $W/results.txt"; fi
  fi
  if [ -s "$W/verdict" ]; then close_machine "-"                              # stopped after the verdict: only the end is left
  elif [ -s "$W/fired" ] || { [ -s "$W/results.txt" ] && [ "$STATE" = running ]; }; then
    if try_alarm; then close_machine "NON FATTA"
    else echo "   ERRORE: non si sa ancora com'è andata la prova dell'allarme (il motivo è la riga qui sopra). Non tocco niente: rilancia questo comando fra 5 minuti."; BAD=1; return; fi
  else
    age=$((($(date +%s) - SINCE) / 60))
    case $STATE in
      gone|terminated|shutting-down) why="la macchina non è più accesa";;
      stopped|stopping) why="macchina ferma ma non cancellata";;
      *)
        if [ -n "$(field rows)" ]; then
          [ "${FNX_COMUNQUE:-}" = si ] && why="risultati incompleti"
        elif ! grep -q '^FNX|START|' "$W/console.txt" && [ $KNOWN = yes ] && [ $age -ge $((START_MAX_MIN + 5)) ]; then why="la corsa non è mai partita"
        elif [ $age -ge $((CAP_MIN + START_MAX_MIN)) ]; then why="macchina accesa oltre il tetto"; fi;;
    esac
    if [ -z "$why" ]; then
      if [ -n "$(field rows)" ]; then
        echo "   ERRORE: la corsa è finita ma sono arrivate $(rows "$W/console.txt") righe su $(field rows). Non tocco niente: rilancia fra 2 minuti."
        echo "   Se succede di nuovo, per terminarla lo stesso (senza provare l'allarme): export FNX_COMUNQUE=si, e rilancia."; BAD=1
      else echo "   NON ANCORA FINITA (accesa da $age min). Rilancia fra 5 minuti."; fi
      [ "$STATE" != running ] || [ "$(aws cloudwatch describe-alarms --alarm-names "$ALARM_PREFIX$ID" --query 'length(MetricAlarms)' --output text)" != 0 ] ||
        { echo "   mancava l'allarme: lo rifaccio"; make_alarm "$ID" || { echo "   ERRORE: allarme non creato: rilancia"; BAD=1; }; }
      return
    fi
    echo "   $why"; close_machine "NON FATTA: $why"
  fi
  [ -s "$W/history.json" ] || save_json history cloudwatch describe-alarm-history --alarm-name "$ALARM_PREFIX$ID"                                     # the alarm may have fired without us
  report | tee "$W/report.txt"
}

report() {
  echo "== DA INCOLLARE IN CHAT, da qui"
  echo "macchina $ID, commit ${FNX_SHA:0:12}"
  cat "$W/console.txt" 2>/dev/null
  if [ -s "$W/results.txt" ]; then echo "RISULTATI: completi, $(rows "$W/results.txt") righe, $(field errors) errori"
  else echo "RISULTATI: INCOMPLETI, $(rows "$W/console.txt") righe su $(field rows | grep . || echo '?')"; fi
  echo "PROVA DELL'ALLARME: $(cat "$W/verdict")"
  python3 - "$W/history.json" "$W/instances.json" <<'PY'
import json, os, sys
try:
    for i in json.load(open(sys.argv[1])).get('AlarmHistoryItems', []):
        print('STORIA', i.get('Timestamp'), i.get('HistoryItemType'), i.get('HistorySummary'), ' '.join((i.get('HistoryData') or '').split())[:600])
    if not os.path.exists(sys.argv[2]):                                       # written only by the trial: before any termination of ours
        sys.exit()
    m = json.load(open(sys.argv[2]))['Reservations'][0]['Instances'][0]
    print('MACCHINA', m['State']['Name'], m.get('StateReason'), m.get('StateTransitionReason'))
except (OSError, ValueError, KeyError, IndexError) as e:
    print('STORIA non letta:', e)
PY
  echo "== fino a qui"
}

main() {
  T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; mkdir -p "$T/$P"
  local f a on left=0 ids
  for f in common.sh limits.sh judge.py; do
    curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$P/$f" -o "$T/$P/$f" || { echo "ERRORE: $f non scaricato: rilancia lo stesso comando"; exit 1; }
  done
  . "$T/$P/common.sh"; read_limits "$T/$P/limits.sh"; only_one collect.sh; BAD=0; UNKNOWN=
  ours; ids=$OUT
  for f in "$HOME"/fnx-short-i-*; do [ -d "$f" ] && [ ! -e "$f/closed" ] && ids+=$'\n'${f##*/fnx-short-}; done
  ids=$(sort -u <<<"$ids" | grep . || true)
  if [ -z "$ids" ]; then
    echo "== nessuna macchina da raccogliere"; f=$(ls -t "$HOME"/fnx-short-i-*/report.txt 2>/dev/null | head -1)
    [ -z "$f" ] || { echo "Per rivedere il testo dell'ultima raccolta:"; echo "cat $f"; }
  fi
  for ID in $ids; do machine; done
  echo "== controllo finale"
  ours; on=$OUT
  must cloudwatch describe-alarms --alarm-name-prefix $ALARM_PREFIX --query 'MetricAlarms[].[AlarmName]' --output text
  for a in $(grep "^$ALARM_PREFIX" <<<"$OUT"); do                             # alarms of machines that are no longer there
    if grep -qxF "${a#"$ALARM_PREFIX"}" <<<"$on" || [[ "$UNKNOWN " == *" ${a#"$ALARM_PREFIX"} "* ]]; then left=$((left + 1)); else drop_alarm "${a#"$ALARM_PREFIX"}"; fi
  done
  must ec2 describe-volumes --filters Name=tag:$TAG,Values=$TAG_VALUE --query 'length(Volumes)' --output text
  echo "macchine nostre: $(grep -c . <<<"$on")   allarmi: $left   dischi: $OUT"
  [ -n "$on" ] || [ "$OUT" = 0 ] || { echo "ERRORE: $OUT dischi nostri ci sono ancora, e si pagano. Se fra 5 minuti ce n'è ancora uno, scrivilo in chat."; BAD=1; }
  if [ -n "$on" ] || [ $BAD = 1 ]; then echo "Il comando da rilanciare, sempre questo:"; again collect.sh; else echo "Non resta niente acceso."; fi
  exit $BAD
}
main "$@"
