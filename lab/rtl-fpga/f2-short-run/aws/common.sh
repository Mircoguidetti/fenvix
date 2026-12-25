# Shared by launch.sh and collect.sh, which run in AWS CloudShell. Sourced, never run. Messages are in Italian: Mirco reads them.
[ "${AWS_REGION:-us-east-1}" = us-east-1 ] || {                               # each region has its own CloudShell with its own home: what we know of the run would not be there
  echo "ERRORE: questa CloudShell è in $AWS_REGION. In alto a destra scegli \"US East (N. Virginia)\", apri CloudShell lì e rilancia lo stesso comando."; exit 1; }
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER="" AWS_DEFAULT_OUTPUT=json   # CloudShell sets AWS_REGION, which wins over AWS_DEFAULT_REGION
TAG=fnx-prova; TAG_VALUE=f2-short-run; ALARM_PREFIX=fnx-short-
WAIT_S=${FNX_WAIT_S:-30}                                                      # seconds between two looks; shorter only in the tests
RAW=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA

only_one() {                                                                  # only_one <command>: closing a page does not always stop what runs in it, and two copies would spoil the trial
  exec 9> "$HOME/.fnx-short-$1.lock"
  python3 -c 'import fcntl; fcntl.flock(9, fcntl.LOCK_EX | fcntl.LOCK_NB)' 2>/dev/null || { echo "ERRORE: $1 sta già girando in un'altra pagina di CloudShell. Aspetta che finisca (al più 45 minuti), poi rilancia."; exit 1; }
}
die() { echo "ERRORE: $*" >&2; exit 1; }
again() { echo "export FNX_SHA=$FNX_SHA${2:+ $2}; curl -fsSL $RAW/lab/rtl-fpga/f2-short-run/aws/$1 | bash"; }     # the line to paste
italian_time() { TZ=Europe/Rome date -d "@$1" +%H:%M; }
folder() { echo "$HOME/fnx-short-$1"; }                                       # what is known here of a machine; the home of CloudShell stays

read_limits() {                                                               # every name must be there, as a plain number
  local v
  for v in CAP_MIN START_MAX_MIN HOLD_MIN TEST_NEEDS_MIN WAIT_END_MIN ALARM_READY_MIN JUDGE_MIN; do grep -qE "^$v=[1-9][0-9]*$" "$1" || die "limits.sh illeggibile ($v)"; done
  . "$1"
  [ $((CAP_MIN % 5)) = 0 ] || die "tetto di $CAP_MIN min: l'allarme di AWS vuole un multiplo di 5"
}

# Runs an AWS command. 0: OUT is its output. 1: the thing asked for does not exist. Any other error ends the script: what AWS did not say is
# never taken for "nothing there".
ask() {
  local e rc
  e=$(mktemp); OUT=$(aws "$@" 2>"$e"); rc=$?
  ERR=$(cat "$e"); rm -f "$e"
  [ $rc = 0 ] && return 0
  grep -qE '\((NoSuchEntity|InvalidInstanceID\.NotFound)\)' <<<"$ERR" && { OUT=""; return 1; }
  die "AWS non ha risposto a: aws ${*:1:2}
$ERR
Si può rilanciare lo stesso comando."
}
must() { ask "$@" || die "aws ${*:1:2}: $ERR"; }                               # the thing must exist too
ours() {                                                                      # OUT: our machines that still exist, one per line
  must ec2 describe-instances --filters Name=tag:$TAG,Values=$TAG_VALUE Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down \
    --query 'Reservations[].Instances[].[InstanceId]' --output text
  OUT=$(grep '^i-' <<<"$OUT" || true)
}

# The outside brake: AWS measures CPUUtilization of the machine every 5 minutes; when CAP_MIN of points in a row are >= 0 (always true) it
# terminates the machine, even a frozen one. Missing points do not count ("breaching" would fire at once: there are none before the start).
make_alarm() { # make_alarm <machine>: 0 only if AWS shows it afterwards
  aws cloudwatch put-metric-alarm --alarm-name "$ALARM_PREFIX$1" --namespace AWS/EC2 --metric-name CPUUtilization --dimensions "Name=InstanceId,Value=$1" \
    --statistic Maximum --period 300 --evaluation-periods $((CAP_MIN / 5)) --datapoints-to-alarm $((CAP_MIN / 5)) --threshold 0 \
    --comparison-operator GreaterThanOrEqualToThreshold --treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate &&
    [ "$(aws cloudwatch describe-alarms --alarm-names "$ALARM_PREFIX$1" --query 'length(MetricAlarms)' --output text)" = 1 ]
}
drop_alarm() { aws cloudwatch delete-alarms --alarm-names "$ALARM_PREFIX$1" && echo "allarme $ALARM_PREFIX$1 cancellato" || echo "ATTENZIONE: allarme $ALARM_PREFIX$1 non cancellato: rilancia collect.sh"; }
terminate() { # terminate <machine>: 0 only if AWS says it is terminated; then its alarm goes too
  aws ec2 terminate-instances --instance-ids "$1" --query 'TerminatingInstances[0].CurrentState.Name' --output text && aws ec2 wait instance-terminated --instance-ids "$1" &&
    [ "$(aws ec2 describe-instances --instance-ids "$1" --query 'Reservations[0].Instances[0].State.Name' --output text)" = terminated ] || return 1
  drop_alarm "$1"
}
console() { # console <machine>: SAID = its FNX| lines; 1 if AWS did not answer
  local out
  out=$(aws ec2 get-console-output --instance-id "$1" --latest --query Output --output text 2>/dev/null | tr -d '\000\r'; exit "${PIPESTATUS[0]}") || { SAID=""; return 1; }
  SAID=$(LC_ALL=C grep -ao 'FNX|.*' <<<"$out" | cut -c1-300 || true)                       # no line yet is an answer too
}
