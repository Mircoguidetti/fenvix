# Shared by the commands of this folder that run in AWS CloudShell. Sourced, never run. Messages are in Italian: Mirco reads them.
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""        # CloudShell sets AWS_REGION, which wins over AWS_DEFAULT_REGION
TAG=fnx-prova; TAG_VALUE=f2-exchange                                          # on everything these commands create
ROLE=fnx-afi-writer; BUCKET_PREFIX=fnx-afi-; ALARM_PREFIX=fnx-f2x-
WAIT_S=${FNX_WAIT_S:-30}                                                      # seconds between two looks; shorter only in the tests
RAW=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/f2-exchange-prep/aws

die() { echo "ERRORE: $*" >&2; exit 1; }
again() { echo "export FNX_SHA=$FNX_SHA${2:+ $2}; curl -fsSL $RAW/$1 | bash"; }     # the line to paste to run a command (again)

read_limits() {                                                               # read_limits <file>: every name must be there, as a plain number
  local v
  for v in CAP_MIN START_MAX_MIN PREP_MAX_MIN RUN_MAX_MIN SAVE_MAX_MIN STALL_MIN PARTIAL_EVERY_MIN OFF_AFTER_MIN HOLD_MIN; do
    grep -qE "^$v=[1-9][0-9]*$" "$1" || die "limits.sh illeggibile ($v)"
  done
  . "$1"
  [ $((CAP_MIN % 5)) = 0 ] && [ "$CAP_MIN" -le 1440 ] || die "tetto di $CAP_MIN min: l'allarme di AWS vuole un multiplo di 5, al più 1440"
  [ "$CAP_MIN" -ge $((PREP_MAX_MIN + RUN_MAX_MIN + SAVE_MAX_MIN + HOLD_MIN + 15)) ] || die "tetto di $CAP_MIN min più corto della somma dei passi"
}

# Runs an AWS command. 0: OUT is its output. 1: the thing asked for does not exist. Any other error ends the script: what AWS did not say is
# never taken for "nothing there".
ask() {
  local e rc
  e=$(mktemp); OUT=$(aws "$@" 2>"$e"); rc=$?
  ERR=$(cat "$e"); rm -f "$e"
  [ $rc = 0 ] && return 0
  grep -qE '\((NoSuchBucket|NoSuchKey|404|NoSuchEntity|NoSuchTagSet|InvalidInstanceID\.NotFound|InvalidFpgaImageID\.NotFound)\)' <<<"$ERR" && { OUT=""; return 1; }
  die "AWS non ha risposto a: aws ${*:1:2}
$ERR
Non è stato cambiato altro: si può rilanciare lo stesso comando."
}
must() { ask "$@" || die "aws ${*:1:2}: $ERR"; }                               # the thing must exist too

# BUCKET: ours, or empty. A name made by storage.sh AND our tag. Without any tag it is ours only if it is empty: storage.sh was stopped between
# making it and tagging it. More than one is an error (FNX_BUCKET chooses).
find_bucket() {
  must s3api list-buckets --query "Buckets[?starts_with(Name, '$BUCKET_PREFIX')].[Name]" --output text
  local b names; names=$(grep -xE "$BUCKET_PREFIX[a-z0-9]{12}" <<<"$OUT" || true); BUCKET=""
  for b in $names; do
    if ask s3api get-bucket-tagging --bucket "$b" --query "TagSet[?Key=='$TAG'].Value | [0]" --output text; then [ "$OUT" = $TAG_VALUE ] || continue
    elif ask s3api list-objects-v2 --bucket "$b" --max-keys 1 --query 'length(Contents || `[]`)' --output text; then [ "$OUT" = 0 ] || continue
    else continue; fi                                                         # just deleted: AWS may go on listing it for a while
    BUCKET+=${BUCKET:+$'\n'}$b
  done
  if [ -n "${FNX_BUCKET:-}" ]; then grep -qxF "$FNX_BUCKET" <<<"$BUCKET" || die "il deposito $FNX_BUCKET non c'è, o non è di questi comandi"; BUCKET=$FNX_BUCKET; fi
  [ "$(grep -c . <<<"$BUCKET")" -le 1 ] || die "c'è più di un deposito: $(tr '\n' ' ' <<<"$BUCKET"). Scegli con: export FNX_BUCKET=<nome>"
}
keys() { must s3api list-objects-v2 --bucket "$BUCKET" --prefix "$1" --query 'Contents[].[Key]' --output text; OUT=$(grep -vx None <<<"$OUT" || true); }

# Machines with our role, in any state in which they exist. The profile has the name of the role.
machines_with_role() {
  must ec2 describe-instances --filters Name=instance-state-name,Values=pending,running,shutting-down,stopping,stopped \
    --query "Reservations[].Instances[?IamInstanceProfile && ends_with(IamInstanceProfile.Arn, '/$ROLE')][].[InstanceId]" --output text
  OUT=$(grep -E '^i-' <<<"$OUT" || true)
}

# The outside brake: AWS measures CPUUtilization of the machine every 5 minutes; when CAP_MIN of points in a row are >= 0 (always true) it
# terminates the machine, even a frozen one. Missing points do not count ("breaching" would fire at once: there are none before the start).
make_alarm() { # make_alarm <machine>: 0 only if AWS shows it afterwards
  aws cloudwatch put-metric-alarm --alarm-name "$ALARM_PREFIX$1" --namespace AWS/EC2 --metric-name CPUUtilization --dimensions "Name=InstanceId,Value=$1" \
    --statistic Maximum --period 300 --evaluation-periods $((CAP_MIN / 5)) --datapoints-to-alarm $((CAP_MIN / 5)) --threshold 0 \
    --comparison-operator GreaterThanOrEqualToThreshold --treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate &&
    [ "$(aws cloudwatch describe-alarms --alarm-names "$ALARM_PREFIX$1" --query 'length(MetricAlarms)' --output text)" = 1 ]
}
terminate() { # terminate <machine>: 0 only if AWS says it is terminated; then its alarm goes too
  aws ec2 terminate-instances --instance-ids "$1" --query 'TerminatingInstances[0].CurrentState.Name' --output text && aws ec2 wait instance-terminated --instance-ids "$1" &&
    [ "$(aws ec2 describe-instances --instance-ids "$1" --query 'Reservations[0].Instances[0].State.Name' --output text)" = terminated ] || return 1
  aws cloudwatch delete-alarms --alarm-names "$ALARM_PREFIX$1" || echo "ATTENZIONE: allarme $ALARM_PREFIX$1 non cancellato: lo cancella collect.sh"
}
# What is known of a run without asking the machine. SAID: its FNX| lines still on the console (AWS keeps only the last 64 KB, so none does not
# mean never started). FILES: what the run has on S3; LISTED=no: S3 did not answer. STARTED=yes: a line, or the file that on_machine.sh leaves on S3 when
# it starts. KNOWN=no: AWS did not answer something. The bucket is the one the machine writes to, not one that somebody chooses.
signs() { # signs <machine> <run> <bucket>
  local out
  KNOWN=yes; STARTED=no; LISTED=no; FILES=""
  out=$(aws ec2 get-console-output --instance-id "$1" --latest --query Output --output text 2>/dev/null | tr -d '\000') || KNOWN=no
  SAID=$(LC_ALL=C grep -ao 'FNX|.*' <<<"$out" | cut -c1-300)
  if FILES=$(aws s3api list-objects-v2 --bucket "$3" --prefix "results/$2/" --query 'Contents[].[Key]' --output text 2>/dev/null); then LISTED=yes; else KNOWN=no; fi
  if [ -n "$SAID" ] || grep -qF "results/$2/" <<<"$FILES"; then STARTED=yes; fi
}
italian_time() { TZ=Europe/Rome date -d "@$1" '+%d/%m alle %H:%M'; }
