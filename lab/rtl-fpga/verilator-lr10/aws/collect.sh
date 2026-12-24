#!/bin/bash
# Speed of Verilator on lr10: collects the results and switches the machine off. In AWS CloudShell, after launch.sh (same FNX_SHA, also from a
# new session): the command is the one printed by launch.sh. Adapted from core-v4-shell/aws/raccogli.sh, which stays as it is.
# Waits for FNX|END at most 10 min (CloudShell closes the session after 20-30 min without keys). If the run is over: saves the console,
# TERMINATES the machine and checks that no machine, disk or alarm is left. If not: leaves it alone and says when to come back, except in two
# cases in which it terminates anyway: no FNX line in the console of now after START_MIN+5 min (the user-data never ran, so the machine has no
# brakes), or a machine older than START_MIN+CEILING_MIN.
set -uo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""
TAG=fnx-prova; VALUE=verilator-lr10
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
URL=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/verilator-lr10/aws
COLLECT="export FNX_SHA=$FNX_SHA; curl -fsSL $URL/collect.sh | bash"
again() { echo "$1"; echo "$COLLECT"; }
L=$(mktemp)
if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/lab/rtl-fpga/verilator-lr10/aws/limits.sh" "$L"; else curl -fsSL "$URL/limits.sh" -o "$L"; fi
for v in CEILING_MIN START_MIN EARLY_MIN LAST_MIN; do grep -qE "^$v=[0-9]+$" "$L" || { rm -f "$L"; again "ERRORE: limits.sh non scaricato o illeggibile ($v). Non tocco niente. Rilancia questo comando fra 10 minuti:"; exit 1; }; done
. "$L"; rm -f "$L"
for i in 1 2 3; do
  LIST=$(aws ec2 describe-instances --filters Name=tag:$TAG,Values=$VALUE --query 'Reservations[].Instances[].[LaunchTime,InstanceId,State.Name]' --output text) && break
  LIST=error; sleep "${FNX_ATTESA_S:-30}"; done
[ "$LIST" = error ] && { again "== ELENCO DELLE MACCHINE NON LETTO (errore di AWS): non tocco niente. Rilancia questo comando fra 10 minuti:"; exit 1; }
# the machine still on comes first, otherwise the last one started; when AWS has forgotten it, the one written by launch.sh
ID=$(sort <<<"$LIST" | awk '$2 ~ /^i-/ {x = $2; if ($3 !~ /^(terminated|shutting-down)$/) on = $2} END {print on ? on : x}')
if [ -n "$ID" ]; then F=$(grep -lxF "$ID" "$HOME"/fnx-vl-*/machine.txt 2>/dev/null | head -1)
  [ -n "$F" ] || { F=$HOME/fnx-vl-collect-$ID/machine.txt; mkdir -p "${F%/*}"; echo "$ID" > "$F"; }
else F=$(ls -t "$HOME"/fnx-vl-*/machine.txt 2>/dev/null | head -1); [ -z "$F" ] || ID=$(cat "$F"); fi
[ -n "$ID" ] || { echo "== AWS non elenca nessuna macchina di questa misura e qui non c'è la sua cartella: o non è mai partita, o è stata raccolta da un'altra pagina. Non c'è niente da spegnere."; exit 0; }
W=$(dirname "$F"); SAVED=$W/console-$ID.txt; echo "cartella: $W  macchina: $ID"
# a machine terminated for a long time is unknown to AWS: it counts as terminated. Warnings on stderr do not count as a state.
state() { local o e r; e=$(mktemp); o=$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].State.Name' --output text 2>"$e"); r=$?
  if [ $r = 0 ]; then case "$o" in pending|running|shutting-down|terminated|stopping|stopped) echo "$o";; *) echo unknown;; esac
  elif grep -q 'InvalidInstanceID.NotFound' "$e"; then echo terminated; else echo unknown; fi; rm -f "$e"; }
count() { grep -ac 'FNX|' "$1" 2>/dev/null || true; }
CURRENT=no   # yes when AWS gave the console of now (--latest), not the one kept at the last change of state
console() { local c n=$W/console-new.txt
  c=$(aws ec2 get-console-output --instance-id "$ID" --latest --output text --query Output 2>/dev/null || true)
  if [ -n "$c" ] && [ "$c" != None ]; then CURRENT=yes; else c=$(aws ec2 get-console-output --instance-id "$ID" --output text --query Output 2>/dev/null || true); fi
  [ -n "$c" ] && [ "$c" != None ] || return 0
  printf '%s\n' "$c" > "$n"
  # the copy with more FNX lines wins: an old console of AWS, or one that lost its first lines (64 KB kept), never replaces a richer one
  if [ ! -s "$SAVED" ] || [ "$(count "$n")" -ge "$(count "$SAVED")" ]; then mv "$n" "$SAVED"; else rm -f "$n"; fi; }
lines() { grep -ao 'FNX|.*' "$SAVED" 2>/dev/null | tr -d '\r' | cut -c1-300; }
over() { lines | grep -q '^FNX|END|'; }
echo "== attendo la fine della corsa (al più 10 min)"
for i in $(seq 1 20); do
  console; over && break
  S=$(state); case $S in running|pending) ;; *) break;; esac
  echo "  ... $(( (i-1)/2 )) min, $(lines | wc -l) righe"; sleep "${FNX_ATTESA_S:-30}"
done
S=$(state)
LT=$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].LaunchTime' --output text 2>/dev/null)
if [ -n "$LT" ] && [ "$LT" != None ] && T_L=$(date -u -d "$LT" +%s 2>/dev/null); then MIN=$(( ($(date -u +%s) - T_L) / 60 )); else MIN=-1; fi   # -1: not read, nothing is forced
at() { TZ=Europe/Rome date -d @$((T_L + $1*60)) '+%d/%m alle %H:%M'; }
[ "$S" = unknown ] && { echo "== righe salvate finora:"; lines; again "== STATO DELLA MACCHINA NON LETTO (errore di AWS): non tocco niente. Rilancia questo comando fra 10 minuti:"; exit 1; }
FORCE=""
if [ "$S" = running ] || [ "$S" = pending ]; then
  if [ $CURRENT = yes ] && [ "$(count "$SAVED")" = 0 ] && [ $MIN -ge $((START_MIN+5)) ]; then FORCE="la corsa non è mai partita, dopo $MIN min"
  elif [ $MIN -ge $((START_MIN+CEILING_MIN)) ]; then FORCE="accesa da $MIN min, oltre il tetto"; fi
fi
if [ -n "$FORCE" ]; then echo "== SPENGO COMUNQUE: $FORCE"
elif ! over && { [ "$S" = running ] || [ "$S" = pending ]; }; then
  echo "== NON ANCORA FINITA$([ $MIN -ge 0 ] && echo " (accesa da $MIN min)"). Non tocco niente. A che punto è:"; lines | tail -8
  if [ $MIN -lt 0 ]; then again "== Rilancia questo comando fra 10 minuti:"
  elif [ $MIN -ge $LAST_MIN ]; then again "== Siamo oltre l'ora limite: rilancia subito questo comando, finché non finisce:"
  else NEXT=$((MIN+30)); [ $NEXT -ge $EARLY_MIN ] || NEXT=$EARLY_MIN; [ $NEXT -le $LAST_MIN ] || NEXT=$LAST_MIN
    again "== Rilancia questo comando il $(at $NEXT). Ora limite: $(at $LAST_MIN):"; fi
  [ $MIN -lt 0 ] || echo "Il $(at $CEILING_MIN) la macchina si cancella da sola e i risultati si possono perdere. Tutte le ore sono italiane."
  exit 0
fi
OFF=no
if [ "$S" != terminated ]; then
  echo "== spengo e cancello $ID"; aws ec2 terminate-instances --instance-ids "$ID" --query 'TerminatingInstances[0].CurrentState.Name' --output text
  aws ec2 wait instance-terminated --instance-ids "$ID" && [ "$(state)" = terminated ] && { echo "terminata"; OFF=yes; }
else echo "già terminata"; OFF=yes; fi
# the alarm is the outer brake: it goes only when the machine is really gone
if [ $OFF = yes ]; then aws cloudwatch delete-alarms --alarm-names "fnx-vl-$ID" && echo "allarme cancellato" || echo "ATTENZIONE: allarme fnx-vl-$ID non cancellato (gratis; si cancella da CloudWatch > Allarmi)"; fi
echo "== RISULTATI (da incollare in chat)"
RUN=$(lines | sed -n 's/^FNX|START|.*|commit=\([0-9a-f]*\).*/\1/p' | head -1)
[ -z "$RUN" ] || [ "$RUN" = "${FNX_SHA:0:12}" ] || echo "ATTENZIONE: ALTRA CORSA: queste righe sono del commit $RUN, non di ${FNX_SHA:0:12}"
lines | tee "$W/lines-$ID.txt"
WANT=$(lines | sed -n 's/^FNX|END|.*|lines=\([0-9]*\)|.*/\1/p' | tail -1); GOT=$(lines | wc -l)
if [ -z "$WANT" ]; then echo "CONTROLLO: la corsa non è arrivata alla fine ($GOT righe)"
elif [ "$GOT" = "$WANT" ]; then echo "CONTROLLO: righe arrivate $GOT di $WANT: complete"
else echo "CONTROLLO: righe arrivate $GOT di $WANT: NON TORNANO"; fi
echo "== controllo finale"
N=$(aws ec2 describe-instances --filters Name=tag:$TAG,Values=$VALUE Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down --query 'length(Reservations[].Instances[])' --output text)
echo "macchine della misura ancora accese: ${N:-non letto}"
echo "allarmi rimasti: $(aws cloudwatch describe-alarms --alarm-name-prefix fnx-vl- --query 'length(MetricAlarms)' --output text)"
echo "dischi rimasti: $(aws ec2 describe-volumes --filters Name=tag:$TAG,Values=$VALUE --query 'length(Volumes)' --output text)"
echo "file completo: $W/lines-$ID.txt"
[ "$N" = 0 ] && [ $OFF = yes ] || { again "== ATTENZIONE: una macchina può essere ancora accesa e costare. Rilancia subito questo comando:"; exit 1; }
