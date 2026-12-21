#!/bin/bash
# Fase 3a: corsa di misura su una f2.6xlarge (1 FPGA). Da eseguire in AWS CloudShell (us-east-1) da Mirco, con i suoi
# permessi, solo dopo il suo sì. Piano: docs/rtl-fpga/fase3a/PIANO-3a.md.
# Uso:  export FNX_SHA=<commit> FNX_EMAIL=<email per il budget, facoltativa>
#       curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/fase3a/aws/lancia.sh | bash
# Cosa fa: legge i tempi da tetto.sh, prepara lo user-data (sulla_macchina.sh con il commit e le impronte sha256 dei
# file di misura), crea (se manca) un budget di 10 $/mese, accende una f2.6xlarge con l'immagine FPGA Developer 1.19.5
# che si cancella da sola allo spegnimento, mette un allarme CloudWatch che la termina da fuori dopo TETTO_MIN (freno
# che non dipende dalla macchina), e aspetta che la prova parta (max AVVIO_MIN): se non parte, la termina.
# Crea solo: la macchina, il suo disco, l'allarme fnx-fase3a-<macchina> (raccogli.sh lo cancella) e, se manca, il
# ruolo di servizio AWSServiceRoleForCloudWatchEvents che AWS chiede per le azioni EC2 degli allarmi (gratis).
# Non crea chiavi, utenti, porte aperte, bucket o immagini FPGA: l'immagine FPGA è quella pubblica di AWS.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell imposta AWS_REGION, che vince su AWS_DEFAULT_REGION
AMI=ami-00a9175da40155cbe      # FPGA Developer AMI 1.19.5, Rocky 8.10 (la stessa della prova vivado-licenza del 19/12)
TIPO=f2.6xlarge; ETI=fnx-prova; VAL=fase3a
: "${FNX_SHA:?manca FNX_SHA}"
URL=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA
P=lab/rtl-fpga/fase3a
W=${FNX_CARTELLA:-$HOME}/fnx-3a-$(date -u +%Y%m%d-%H%M%S); mkdir -p $W/carico; cd $W
echo "== 1. file della prova al commit $FNX_SHA"
FILE="aws/tetto.sh aws/sulla_macchina.sh misura/misura.c misura/piattaforma.h misura/atg_registri.h misura/piattaforma_vera.c"
for f in $FILE; do
  # FNX_LOCALE=<radice del repo>: copia locale, solo per le prove su questa macchina (test_aws_finto.sh)
  if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/$P/$f" carico/; else curl -fsSL "$URL/$P/$f" -o carico/$(basename $f); fi
done
grep -qE '^TETTO_MIN=[0-9]+$' carico/tetto.sh && grep -qE '^AVVIO_MIN=[0-9]+$' carico/tetto.sh || { echo "ERRORE: tetto.sh illeggibile"; exit 1; }
. carico/tetto.sh
echo "tetto $TETTO_MIN min dall'avvio, avvio al più $AVVIO_MIN min"
echo "== 1b. user-data"
# le impronte dei file che la macchina scaricherà allo stesso commit: se un file arriva diverso, la macchina si ferma
IMPRONTE=$(cd carico && sha256sum misura.c piattaforma.h atg_registri.h piattaforma_vera.c | awk '{printf "%s %s;", $1, $2}')
python3 -c '
import sys
s = open(sys.argv[1]).read()
for k, v in (("__SHA__", sys.argv[3]), ("__TETTO__", sys.argv[4]), ("__DOPO__", sys.argv[5]), ("__IMPRONTE__", sys.argv[6])):
    assert s.count(k) == 1, k
    s = s.replace(k, v)
open(sys.argv[2], "w").write(s)' carico/sulla_macchina.sh user-data.sh "$FNX_SHA" "$TETTO_MIN" "$DOPO_FINE_MIN" "$IMPRONTE"
B=$(wc -c < user-data.sh); echo "user-data: $B byte"; [ "$B" -lt 16000 ] || { echo "ERRORE: user-data oltre 16 KB"; exit 1; }
[ "${FNX_SOLO_USERDATA:-0}" = 1 ] && { echo "solo user-data: $W/user-data.sh"; exit 0; }
echo "== 2. account e immagine"
aws sts get-caller-identity --query Account --output text
IFS=$'\t' read -r NOME RADICE <<<"$(aws ec2 describe-images --image-ids $AMI --query 'Images[0].[Name,RootDeviceName]' --output text)"
GB=$(aws ec2 describe-images --image-ids $AMI --query "Images[0].BlockDeviceMappings[?DeviceName=='$RADICE'].Ebs.VolumeSize | [0]" --output text)
case "$GB" in ''|*[!0-9]*) echo "ERRORE: dimensione del disco non letta ($GB)"; exit 1;; esac
echo "immagine: $NOME  disco: $RADICE $GB GB"
case "$NOME" in *FPGA*Developer*|*FPGA*Dev*|*fpga*dev*) ;; *) echo "ERRORE: immagine inattesa"; exit 1;; esac
[ "$GB" -le 300 ] || { echo "ERRORE: disco di $GB GB, oltre i 300 del conto del costo"; exit 1; }
ATTIVE=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped \
  --query 'length(Reservations[].Instances[])' --output text)
[ "$ATTIVE" = 0 ] || { echo "ERRORE: c'è già una macchina della prova ($ATTIVE): prima raccogli.sh"; exit 1; }
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
[ "$VPC" != None ] || { echo "ERRORE: nessuna VPC predefinita (si crea con 'aws ec2 create-default-vpc', gratis: chiedere prima)"; exit 1; }
# zone che offrono la f2.6xlarge e la sottorete predefinita di ognuna: se una zona non ha posto, si prova la seguente
ZONE=$(aws ec2 describe-instance-type-offerings --location-type availability-zone --filters Name=instance-type,Values=$TIPO \
  --query 'InstanceTypeOfferings[].Location' --output text)
[ -n "$ZONE" ] && [ "$ZONE" != None ] || { echo "ERRORE: nessuna zona di us-east-1 offre la $TIPO"; exit 1; }
echo "zone con la $TIPO: $ZONE"
# l'allarme che termina la macchina da fuori chiede il ruolo di servizio di CloudWatch Events (guida CloudWatch,
# "Stop, terminate, reboot, or recover an EC2 instance"): se manca si crea ora, prima di spendere
if aws iam get-role --role-name AWSServiceRoleForCloudWatchEvents >/dev/null 2>&1; then echo "ruolo per l'allarme: c'è"
elif OUT=$(aws iam create-service-linked-role --aws-service-name events.amazonaws.com 2>&1); then
  echo "ruolo per l'allarme: creato (AWSServiceRoleForCloudWatchEvents, gratis)"
elif grep -q 'has been taken' <<<"$OUT"; then echo "ruolo per l'allarme: c'è (già creato)"
else echo "ERRORE: ruolo per l'allarme non creato ($OUT): senza il freno esterno non accendo"; exit 1; fi
echo "== 3. budget (facoltativo)"
if [ -n "${FNX_EMAIL:-}" ]; then
  ACC=$(aws sts get-caller-identity --query Account --output text)
  if aws budgets describe-budget --account-id $ACC --budget-name fnx-10usd-mese >/dev/null 2>&1; then echo "budget già presente"
  else
    aws budgets create-budget --account-id $ACC \
      --budget '{"BudgetName":"fnx-10usd-mese","BudgetLimit":{"Amount":"10","Unit":"USD"},"TimeUnit":"MONTHLY","BudgetType":"COST"}' \
      --notifications-with-subscribers "[{\"Notification\":{\"NotificationType\":\"ACTUAL\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":80,\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$FNX_EMAIL\"}]},{\"Notification\":{\"NotificationType\":\"ACTUAL\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":100,\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$FNX_EMAIL\"}]}]" \
      && echo "budget creato: 10 \$/mese, avviso all'80% e al 100%" || echo "ATTENZIONE: budget NON creato (la prova va avanti: il freno vero è il tetto di $TETTO_MIN min)"
  fi
else echo "FNX_EMAIL vuota: budget non creato"; fi
args() { # $1 = sottorete
  ARGS=(--image-id $AMI --instance-type $TIPO --count 1 --user-data file://user-data.sh --subnet-id $1
    --instance-initiated-shutdown-behavior terminate
    --block-device-mappings "[{\"DeviceName\":\"$RADICE\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\"}}]"
    --tag-specifications "ResourceType=instance,Tags=[{Key=$ETI,Value=$VAL},{Key=Name,Value=fnx-fase3a}]"
                         "ResourceType=volume,Tags=[{Key=$ETI,Value=$VAL}]"); }
echo "== 4. prova a secco (non spende) e accensione, zona per zona"
ID=""
for Z in $ZONE; do
  SUB=$(aws ec2 describe-subnets --filters Name=vpc-id,Values=$VPC Name=default-for-az,Values=true Name=availability-zone,Values=$Z \
    --query 'Subnets[0].SubnetId' --output text)
  [ -n "$SUB" ] && [ "$SUB" != None ] || { echo "  $Z: nessuna sottorete predefinita, salto"; continue; }
  args $SUB
  if OUT=$(aws ec2 run-instances "${ARGS[@]}" --dry-run 2>&1); then :; fi
  case "$OUT" in *DryRunOperation*) ;; *OptInRequired*) echo "ERRORE: manca l'abbonamento Marketplace all'immagine"; exit 1;;
    *) echo "ERRORE (prova a secco, $Z): $OUT"; exit 1;; esac
  if OUT=$(aws ec2 run-instances "${ARGS[@]}" --query 'Instances[0].InstanceId' --output text 2>&1); then ID=$OUT; echo "  $Z: accesa"; break; fi
  case "$OUT" in *InsufficientInstanceCapacity*|*Unsupported*) echo "  $Z: nessun posto ($OUT), provo la zona seguente";;
    *VcpuLimitExceeded*) echo "ERRORE: quota F insufficiente (servono 24 vCPU, quota 32: c'è già un'altra macchina F accesa?)"; exit 1;;
    *) echo "ERRORE: $OUT"; exit 1;; esac
done
[ -n "$ID" ] || { echo "ERRORE: nessuna zona ha posto per la $TIPO adesso: riprova più tardi (non si è speso niente)"; exit 1; }
echo "$ID" > $W/istanza.txt; echo "macchina: $ID  (cartella $W)"
# freno esterno: CPUUtilization (misurata da AWS fuori dalla macchina, ogni 5 min) >= 0 per TETTO_MIN/5 punti di
# fila: l'allarme scatta circa TETTO_MIN dopo l'accensione anche se la macchina è bloccata, e la termina. Punti
# mancanti = non scatta (con "breaching" scatterebbe subito, perché prima dell'accensione non ci sono punti).
if aws cloudwatch put-metric-alarm --alarm-name fnx-fase3a-$ID --namespace AWS/EC2 --metric-name CPUUtilization \
     --dimensions Name=InstanceId,Value=$ID --statistic Maximum --period 300 --evaluation-periods $((TETTO_MIN/5)) \
     --datapoints-to-alarm $((TETTO_MIN/5)) --threshold 0 --comparison-operator GreaterThanOrEqualToThreshold \
     --treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate \
   && [ "$(aws cloudwatch describe-alarms --alarm-names fnx-fase3a-$ID --query 'length(MetricAlarms)' --output text)" = 1 ]; then
  echo "allarme fnx-fase3a-$ID: termina la macchina dopo circa $TETTO_MIN min"
else
  echo "ERRORE: allarme non creato: termino la macchina (senza il freno esterno non si misura)"
  aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text \
    || echo "ERRORE: terminazione NON riuscita: lancia raccogli.sh o console EC2 > $ID > Terminate"
  exit 1
fi
echo "== 5. attendo FNX|INIZIO sulla console (max $AVVIO_MIN min)"
for i in $(seq 1 $((AVVIO_MIN*2))); do
  sleep 30
  C=$(aws ec2 get-console-output --instance-id $ID --latest --output text --query Output 2>/dev/null || true)
  if grep -qF 'FNX|INIZIO|' <<<"$C"; then
    echo "PROVA PARTITA dopo $((i/2)) min. Lancia raccogli.sh fra circa 25 min (stesso FNX_SHA). Senza raccogli.sh la"
    echo "macchina si spegne (e si cancella) da sola $DOPO_FINE_MIN min dopo la fine, e comunque al tetto ($(date -u -d "+$TETTO_MIN min" +%H:%M) UTC circa)."; exit 0; fi
  echo "  ... $((i*30/60)) min"
done
echo "ERRORE: la prova non è partita in $AVVIO_MIN min: termino la macchina"
aws ec2 get-console-output --instance-id $ID --latest --output text --query Output > $W/console.txt 2>&1 || true
# qui lo user-data non è partito: sulla macchina non ci sono freni, l'allarme si toglie solo a terminazione confermata
if aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text \
   && aws ec2 wait instance-terminated --instance-ids $ID \
   && [ "$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].State.Name' --output text)" = terminated ]; then
  echo "terminata"
  aws cloudwatch delete-alarms --alarm-names fnx-fase3a-$ID || echo "ATTENZIONE: allarme fnx-fase3a-$ID non cancellato: lo cancella raccogli.sh"
else echo "ERRORE: terminazione NON riuscita: l'allarme fnx-fase3a-$ID resta e la termina dopo circa $TETTO_MIN min; lancia raccogli.sh (la termina) o console EC2 > $ID > Terminate"; fi
echo "console salvata in $W/console.txt"; exit 1
