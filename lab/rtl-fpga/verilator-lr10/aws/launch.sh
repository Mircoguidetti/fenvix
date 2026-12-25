#!/bin/bash
# Speed of Verilator on lr10 on a rented machine with 64 vCPU. Mirco runs it in AWS CloudShell (us-east-1), with his permissions, only after his
# yes to the cost. Plan: docs/rtl-fpga/verilator-lr10/PIANO.md. Adapted from core-v4-shell/aws/lancia.sh, which stays as it is.
# Usage: export FNX_SHA=<commit> FNX_TIPO=<machine>   (one of TYPES in limits.sh; there is no default, because it changes the cost)
#        "| FNX_ANCORA=si bash" only for a second measurement, already agreed: without it launch.sh stops if one has already been started from here.
#        Never with export: it would stay on for the launches after that
#        curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/verilator-lr10/aws/launch.sh | bash
# What it does: downloads the files of the run at the commit, prepares a small user-data (two brakes first, then on_machine.sh if its sha256 is
# right), starts one machine with Ubuntu 24.04 that is deleted when it shuts down, sets a CloudWatch alarm that terminates it from outside after
# CEILING_MIN, waits for the run to start (START_MIN at most): if it does not, terminates it. Then prints when to run collect.sh.
# It creates only: the machine, its disk, the alarm fnx-vl-<machine> (collect.sh deletes it) and, if missing, the free service role
# AWSServiceRoleForCloudWatchEvents that AWS wants for alarms acting on machines. No keys, users, open ports or buckets.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell sets AWS_REGION, which wins over AWS_DEFAULT_REGION
AMI=ami-0bc61800db4b2b4d5      # Ubuntu 24.04 LTS amd64, 2026-12-18, us-east-1 (cloud-images.ubuntu.com/locator/ec2)
CANONICAL=099720109477         # the account that publishes it
TAG=fnx-prova; VALUE=verilator-lr10
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}" "${FNX_TIPO:?manca FNX_TIPO (export FNX_TIPO=<macchina>)}"
URL=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA
P=lab/rtl-fpga/verilator-lr10
COLLECT="export FNX_SHA=$FNX_SHA; curl -fsSL $URL/$P/aws/collect.sh | bash"
# one measurement only: Mirco's yes is for one. The folder of CloudShell remembers it, also after the machine is gone and also if it failed at once
# (machine.txt, or unknown.txt when a start was asked and AWS never said clearly how it ended)
OLD=$(ls -t "${FNX_CARTELLA:-$HOME}"/fnx-vl-*/{machine,unknown}.txt 2>/dev/null | head -1 || true)
if [ -n "$OLD" ] && [ "${FNX_ANCORA:-}" != si ]; then
  S=$(sed -n 's/^export CEILING_MIN=.* FNX_SHA=\([0-9a-f]*\) .*/\1/p' "${OLD%/*}/user-data.sh" 2>/dev/null || true); S=${S:-$FNX_SHA}
  echo "FERMO: una misura c'è già stata (macchina $(cat "$OLD"), cartella ${OLD%/*}). Non ho acceso niente e non ho speso niente."
  echo "Se non l'hai ancora raccolta, può essere accesa e costare: lancia questo comando, che mostra i risultati e la spegne:"
  echo "export FNX_SHA=$S; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$S/$P/aws/collect.sh | bash"
  echo "Se l'hai già raccolta, copia questo messaggio nella chat con Claude. Una seconda misura è una seconda spesa: si decide lì."
  exit 1; fi
W=${FNX_CARTELLA:-$HOME}/fnx-vl-$(date -u +%Y%m%d-%H%M%S); mkdir -p "$W/files"; cd "$W"
echo "== 1. file della corsa al commit $FNX_SHA"
# files the machine downloads and checks (paths from the root of the repository); on_machine.sh is checked by the user-data
FILES="$P/aws/limits.sh $P/bench.sh $P/harness.cpp $P/choose.py $P/choose.awk lab/rtl-fpga/n4-memoria/a4/SimRAMLoadHex.sv"
# the files of the last stage: if they do not arrive on the machine, the rest is measured all the same
EXTRA="$P/all-cores-97.hex $P/allcores.py $P/allcores.awk"
for f in $FILES $EXTRA $P/aws/on_machine.sh; do
  # FNX_LOCALE=<root of the repository>: local copy, only for the tests (test_fake_aws.py, test_machine.sh)
  if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/$f" files/; else curl -fsSL "$URL/$f" -o "files/$(basename "$f")"; fi
done
for v in CEILING_MIN START_MIN SETUP_END_MIN EARLY_MIN LAST_MIN DISK_GB; do
  grep -qE "^$v=[0-9]+$" files/limits.sh || { echo "ERRORE: limits.sh illeggibile ($v)"; exit 1; }
done
. files/limits.sh
case "$FNX_TIPO" in *,*) FNX_TIPO="$FNX_TIPO (una sola)";; esac   # one machine, not a list
case ",$TYPES," in *",$FNX_TIPO,"*) ;; *) echo "ERRORE: macchina $FNX_TIPO non ammessa (ammesse: $TYPES). Non ho acceso niente"; exit 1;; esac
# the alarm has CEILING_MIN/5 periods of 300 s; CloudWatch wants periods x length <= 1 day
[ $((CEILING_MIN % 5)) = 0 ] && [ $((CEILING_MIN * 60)) -le 86400 ] || { echo "ERRORE: tetto di $CEILING_MIN min non valido per l'allarme"; exit 1; }
echo "macchina $FNX_TIPO, tetto $CEILING_MIN min dall'avvio, avvio al più $START_MIN min"
sums() { for f in "$@"; do printf '%s %s;' "$(sha256sum "files/$(basename "$f")" | cut -c1-64)" "$f"; done; }
SUMS=$(sums $FILES); XSUMS=$(sums $EXTRA)
H=$(sha256sum files/on_machine.sh | cut -c1-64)
cat > user-data.sh <<EOF
#!/bin/bash
# Verilator on lr10: user-data written by launch.sh (root). First the two brakes, then on_machine.sh at the commit, if its sha256 is right.
export CEILING_MIN=$CEILING_MIN FNX_SHA=$FNX_SHA FNX_T0=\$(date +%s)
export FNX_SUMS="$SUMS"
export FNX_EXTRA="$XSUMS"
shutdown -h +\$CEILING_MIN "verilator-lr10: ceiling"
nohup bash -c "sleep \${FNX_BRAKE_S:-\$((CEILING_MIN*60))}; poweroff -f" >/dev/null 2>&1 &
D=\${FNX_DIR:-/root/fnx}; mkdir -p \$D; cd \$D
CON=\${FNX_CON:-/dev/ttyS0}; [ -w \$CON ] || CON=/dev/console
if [ -n "\${FNX_SOURCE:-}" ]; then cp "\$FNX_SOURCE/$P/aws/on_machine.sh" on_machine.sh
else timeout -k 5 300 curl -fsSL --retry 5 -m 60 $URL/$P/aws/on_machine.sh -o on_machine.sh; fi
[ "\$(sha256sum on_machine.sh 2>/dev/null | cut -c1-64)" = $H ] && exec bash on_machine.sh
{ echo "FNX|START|\$(date -u +%FT%TZ)|user-data"; echo "FNX|ERROR|on_machine.sh missing or different from the commit"; echo "FNX|END|0min|files|lines=3|errors=1"; } >> \$CON
EOF
B=$(wc -c < user-data.sh); [ "$B" -lt 16000 ] || { echo "ERRORE: user-data di $B byte, oltre 16 KB"; exit 1; }
[ "${FNX_SOLO_USERDATA:-0}" = 1 ] && { echo "solo user-data: $W/user-data.sh"; exit 0; }
echo "== 2. account, immagine, altre macchine"
aws sts get-caller-identity --query Account --output text
IFS=$'\t' read -r OWNER NAME ROOTDEV <<<"$(aws ec2 describe-images --image-ids $AMI --query 'Images[0].[OwnerId,Name,RootDeviceName]' --output text)"
echo "immagine: $NAME"
[ "$OWNER" = $CANONICAL ] && [[ "$NAME" == *ubuntu-noble-24.04-amd64-server* ]] || { echo "ERRORE: immagine inattesa ($OWNER $NAME)"; exit 1; }
# every machine of the project has the tag fnx-prova: never together with a synthesis (the quota is 64 vCPU, and the roadmap forbids it)
ON=$(aws ec2 describe-instances --filters Name=tag-key,Values=$TAG Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down \
  --query "Reservations[].Instances[].[InstanceId,Tags[?Key=='$TAG'].Value|[0]]" --output text)
if [ -n "$ON" ] && [ "$ON" != None ]; then
  echo "ERRORE: c'è già una macchina del progetto accesa. Non ho acceso niente. Macchine:"; echo "$ON"
  case "$ON" in *$VALUE*) echo "È di questa misura: prima si raccoglie, con questo comando:"; echo "$COLLECT";; *) echo "Si rilancia quando quella ha finito ed è stata raccolta.";; esac
  exit 1; fi
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
[ -n "$VPC" ] && [ "$VPC" != None ] || { echo "ERRORE: nessuna VPC predefinita (si crea con 'aws ec2 create-default-vpc', gratis: chiedere prima)"; exit 1; }
ZONES=$(aws ec2 describe-instance-type-offerings --location-type availability-zone --filters "Name=instance-type,Values=$FNX_TIPO" \
  --query 'InstanceTypeOfferings[].Location' --output text)
[ -n "$ZONES" ] && [ "$ZONES" != None ] || { echo "ERRORE: nessuna zona di us-east-1 offre la $FNX_TIPO"; exit 1; }
if aws iam get-role --role-name AWSServiceRoleForCloudWatchEvents >/dev/null 2>&1; then echo "ruolo per l'allarme: c'è"
elif OUT=$(aws iam create-service-linked-role --aws-service-name events.amazonaws.com 2>&1); then echo "ruolo per l'allarme: creato (gratis)"
elif grep -q 'has been taken' <<<"$OUT"; then echo "ruolo per l'allarme: c'è (già creato)"
else echo "ERRORE: ruolo per l'allarme non creato ($OUT): senza il freno esterno non accendo"; exit 1; fi
args() { # $1 = subnet
  ARGS=(--image-id $AMI --instance-type "$FNX_TIPO" --count 1 --user-data file://user-data.sh --subnet-id "$1"
    --instance-initiated-shutdown-behavior terminate
    --block-device-mappings "[{\"DeviceName\":\"$ROOTDEV\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\",\"VolumeSize\":$DISK_GB}}]"
    --tag-specifications "ResourceType=instance,Tags=[{Key=$TAG,Value=$VALUE},{Key=Name,Value=fnx-$VALUE}]" "ResourceType=volume,Tags=[{Key=$TAG,Value=$VALUE}]"); }
echo "== 3. prova a secco (non spende) e accensione, zona per zona"
ID=""
for Z in $ZONES; do
  SUB=$(aws ec2 describe-subnets --filters Name=vpc-id,Values="$VPC" Name=default-for-az,Values=true Name=availability-zone,Values="$Z" --query 'Subnets[0].SubnetId' --output text)
  [ -n "$SUB" ] && [ "$SUB" != None ] || { echo "  $Z: nessuna sottorete predefinita, salto"; continue; }
  args "$SUB"
  OUT=$(aws ec2 run-instances "${ARGS[@]}" --dry-run 2>&1) || true
  case "$OUT" in *DryRunOperation*) ;; *) echo "ERRORE (prova a secco, $Z): $OUT"; exit 1;; esac
  E=$(mktemp); echo "nome non letto" > unknown.txt   # before asking: it stays if the page closes now or the answer is lost
  # one attempt only: the CLI tries again by itself and shows just the last answer, so a refusal could hide a start
  if OUT=$(AWS_MAX_ATTEMPTS=1 aws ec2 run-instances "${ARGS[@]}" --query 'Instances[0].InstanceId' --output text 2>"$E"); then rm -f "$E"
    [[ "$OUT" =~ ^i-[0-9a-zA-Z]+$ ]] || { echo "ERRORE: AWS ha acceso una macchina ma il suo nome non si legge ('$OUT'): cercala in EC2 > Istanze con l'etichetta $TAG=$VALUE e terminala, oppure lancia fra 5 minuti questo comando:"; echo "$COLLECT"; exit 1; }
    ID=$OUT; echo "$ID" > machine.txt; rm -f unknown.txt; echo "  $Z: accesa"; break; fi
  OUT="$OUT $(cat "$E")"; rm -f "$E"
  # only the refusals listed here say that nothing was started; any other answer (none, 5xx, a name never seen) leaves unknown.txt
  C=$(sed -n 's/.*An error occurred (\([A-Za-z.]*\)).*/\1/p' <<<"$OUT" | head -1)
  case "$C" in InsufficientInstanceCapacity|Unsupported|UnsupportedOperation|VcpuLimitExceeded|InstanceLimitExceeded|VolumeLimitExceeded|UnauthorizedOperation|AuthFailure|OptInRequired|PendingVerification|Blocked|InvalidParameter*|InvalidSubnet*|InvalidAMI*|InvalidInput) rm -f unknown.txt;; esac
  [ ! -f unknown.txt ] || { echo "ERRORE: AWS non ha detto com'è finita l'accensione ($OUT)"
    echo "Una macchina può essere accesa e costare, senza allarme. Non rilanciare. Fra 5 minuti lancia questo comando, che la cerca:"; echo "$COLLECT"; exit 1; }
  case "$OUT" in *InsufficientInstanceCapacity*|*Unsupported*) echo "  $Z: nessun posto, provo la zona seguente";;
    *VcpuLimitExceeded*) echo "ERRORE: quota insufficiente: servono 64 vCPU libere (c'è un'altra macchina accesa?). Non si è speso niente"; exit 1;;
    *) echo "ERRORE: $OUT"; exit 1;; esac
done
[ -n "$ID" ] || { echo "ERRORE: nessuna zona ha posto per la $FNX_TIPO adesso: riprova più tardi (non si è speso niente)"; exit 1; }
echo "macchina: $ID"
echo "se questa pagina si chiude, la corsa va avanti da sola: si controlla e si raccoglie con questo comando"; echo "$COLLECT"
# outer brake: CPUUtilization (measured by AWS outside the machine, every 5 min) >= 0 for CEILING_MIN/5 points in a row fires about CEILING_MIN
# after the start even if the machine is stuck. Missing points do not fire ("breaching" would fire at once: before the start there are none).
if aws cloudwatch put-metric-alarm --alarm-name "fnx-vl-$ID" --namespace AWS/EC2 --metric-name CPUUtilization \
     --dimensions Name=InstanceId,Value="$ID" --statistic Maximum --period 300 --evaluation-periods $((CEILING_MIN/5)) \
     --datapoints-to-alarm $((CEILING_MIN/5)) --threshold 0 --comparison-operator GreaterThanOrEqualToThreshold \
     --treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate \
   && [ "$(aws cloudwatch describe-alarms --alarm-names "fnx-vl-$ID" --query 'length(MetricAlarms)' --output text)" = 1 ]; then
  echo "allarme fnx-vl-$ID: termina la macchina circa $CEILING_MIN min dopo l'accensione"
else
  echo "ERRORE: allarme non creato: termino la macchina (senza il freno esterno non si parte)"
  aws ec2 terminate-instances --instance-ids "$ID" --query 'TerminatingInstances[0].CurrentState.Name' --output text \
    || { echo "ERRORE: terminazione NON riuscita. Lancia questo comando:"; echo "$COLLECT"; }
  exit 1
fi
LT=$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].LaunchTime' --output text 2>/dev/null || true)
T_L=$(date -u -d "$LT" +%s 2>/dev/null || true); [ -n "$LT" ] && [ -n "$T_L" ] || T_L=$(date -u +%s)
at() { TZ=Europe/Rome date -d @$((T_L + $1*60)) '+%d/%m alle %H:%M'; }   # always Italian time
echo "== 4. attendo che la corsa parta (max $START_MIN min)"
for i in $(seq 1 $((START_MIN*2))); do
  sleep "${FNX_ATTESA_S:-30}"
  C=$(aws ec2 get-console-output --instance-id "$ID" --latest --output text --query Output 2>/dev/null || true)
  if grep -qF 'FNX|START|' <<<"$C"; then
    if grep -qF 'FNX|END|' <<<"$C"; then echo "ERRORE: la corsa si è fermata subito:"; grep -a 'FNX|' <<<"$C" | sed 's/^.*FNX|/FNX|/'
      echo "Lancia adesso questo comando, che spegne la macchina:"; echo "$COLLECT"; exit 1; fi
    echo "CORSA PARTITA dopo $((i/2)) min."
    echo "Il comando qui sotto va lanciato una prima volta il $(at $((SETUP_END_MIN+10))): se la preparazione è fallita spegne subito la macchina, così non si paga per niente."
    echo "Poi dal $(at $EARLY_MIN) in poi, quando la misura può essere finita. Se non ha finito non tocca niente e dice quando rilanciarlo."
    echo "Dopo la fine la macchina resta accesa e si paga finché non la raccogli. Ora limite per raccogliere: $(at $LAST_MIN)."
    echo "Il $(at $CEILING_MIN) la macchina si cancella da sola e i risultati si possono perdere. Tutte le ore sono italiane."
    echo "$COLLECT"; exit 0; fi
  echo "  ... $((i*30/60)) min"
done
echo "ERRORE: la corsa non è partita in $START_MIN min: termino la macchina"
aws ec2 get-console-output --instance-id "$ID" --latest --output text --query Output > "$W/console.txt" 2>&1 || true
# the user-data never ran, so there are no brakes on the machine: the alarm goes only when the termination is confirmed
if aws ec2 terminate-instances --instance-ids "$ID" --query 'TerminatingInstances[0].CurrentState.Name' --output text \
   && aws ec2 wait instance-terminated --instance-ids "$ID" \
   && [ "$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].State.Name' --output text)" = terminated ]; then
  echo "terminata"
  aws cloudwatch delete-alarms --alarm-names "fnx-vl-$ID" || echo "ATTENZIONE: allarme fnx-vl-$ID non cancellato: lo cancella il comando di raccolta"
else echo "ERRORE: terminazione NON riuscita: l'allarme resta e la termina dopo circa $CEILING_MIN min. Lancia questo comando:"; echo "$COLLECT"; fi
exit 1
