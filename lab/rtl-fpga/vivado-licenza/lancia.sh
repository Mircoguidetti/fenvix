#!/bin/bash
# Prova licenza Vivado (19/12/2026). Da eseguire in AWS CloudShell (us-east-1) da Mirco, con i suoi permessi.
# Uso:  export FNX_SHA=<commit> FNX_EMAIL=<email per il budget, facoltativa>
#       curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/vivado-licenza/lancia.sh | bash
# Cosa fa: scarica i file della prova a quel commit, crea (se manca) un budget di 10 $/mese, accende una m7i.4xlarge con
# l'immagine FPGA Developer 1.19.5 che si cancella da sola allo spegnimento, e aspetta che la prova parta (max 15 min):
# se non parte, la termina. Non crea chiavi, utenti, porte aperte o altro.
set -euo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell imposta AWS_REGION, che vince su AWS_DEFAULT_REGION
AMI=ami-00a9175da40155cbe      # FPGA Developer AMI 1.19.5, Rocky 8.10, Vivado 2025.2 (aws/aws-fpga ramo f2, guida r. 221)
TIPO=m7i.4xlarge; ETI=fnx-prova; VAL=vivado-licenza
: "${FNX_SHA:?manca FNX_SHA}"
URL=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA
W=${FNX_CARTELLA:-$HOME}/fnx-vivado-$(date -u +%Y%m%d-%H%M%S); mkdir -p $W/carico; cd $W
echo "== 1. file della prova al commit $FNX_SHA"
for f in lab/rtl-fpga/vivado-licenza/sulla_macchina.sh lab/rtl-fpga/vivado-licenza/prova.tcl \
         lab/rtl-fpga/vivado-licenza/involucro_diviso.v lab/rtl-fpga/vivado-licenza/involucro_m8.v \
         lab/rtl-fpga/n4-memoria/a2/rf_2w4r_diviso.v lab/rtl-fpga/n4-memoria/a2/rf_2w4r_lvt_xor_m8.v; do
  # FNX_LOCALE=<radice del repo>: copia locale, solo per la prova su questa macchina (test_locale.sh)
  if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/$f" carico/; else curl -fsSL "$URL/$f" -o carico/$(basename $f); fi
done
sha256sum carico/*
echo "== 1b. user-data"
CARICO=$(tar czf - -C carico rf_2w4r_diviso.v rf_2w4r_lvt_xor_m8.v involucro_diviso.v involucro_m8.v prova.tcl | base64 -w0)
python3 -c 'import sys; s=open(sys.argv[1]).read(); assert s.count("__CARICO__")==1; open(sys.argv[2],"w").write(s.replace("__CARICO__", sys.argv[3]))' \
  carico/sulla_macchina.sh user-data.sh "$CARICO"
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
echo "== 3. budget (facoltativo)"
if [ -n "${FNX_EMAIL:-}" ]; then
  ACC=$(aws sts get-caller-identity --query Account --output text)
  if aws budgets describe-budget --account-id $ACC --budget-name fnx-10usd-mese >/dev/null 2>&1; then echo "budget già presente"
  else
    aws budgets create-budget --account-id $ACC \
      --budget '{"BudgetName":"fnx-10usd-mese","BudgetLimit":{"Amount":"10","Unit":"USD"},"TimeUnit":"MONTHLY","BudgetType":"COST"}' \
      --notifications-with-subscribers "[{\"Notification\":{\"NotificationType\":\"ACTUAL\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":80,\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$FNX_EMAIL\"}]},{\"Notification\":{\"NotificationType\":\"ACTUAL\",\"ComparisonOperator\":\"GREATER_THAN\",\"Threshold\":100,\"ThresholdType\":\"PERCENTAGE\"},\"Subscribers\":[{\"SubscriptionType\":\"EMAIL\",\"Address\":\"$FNX_EMAIL\"}]}]" \
      && echo "budget creato: 10 \$/mese, avviso all'80% e al 100%" || echo "ATTENZIONE: budget NON creato (la prova va avanti: il freno vero è il tetto di 100 min)"
  fi
else echo "FNX_EMAIL vuota: budget non creato"; fi
ARGS=(--image-id $AMI --instance-type $TIPO --count 1 --user-data file://user-data.sh
  --instance-initiated-shutdown-behavior terminate
  --block-device-mappings "[{\"DeviceName\":\"$RADICE\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\"}}]"
  --tag-specifications "ResourceType=instance,Tags=[{Key=$ETI,Value=$VAL},{Key=Name,Value=fnx-vivado-licenza}]"
                       "ResourceType=volume,Tags=[{Key=$ETI,Value=$VAL}]")
echo "== 4. prova a secco (non spende)"
if OUT=$(aws ec2 run-instances "${ARGS[@]}" --dry-run 2>&1); then :; fi
case "$OUT" in *DryRunOperation*) echo "ok";; *OptInRequired*) echo "ERRORE: manca l'abbonamento Marketplace all'immagine"; exit 1;;
  *) echo "ERRORE: $OUT"; exit 1;; esac
echo "== 5. accensione"
ID=$(aws ec2 run-instances "${ARGS[@]}" --query 'Instances[0].InstanceId' --output text)
echo "$ID" > $W/istanza.txt; echo "macchina: $ID  (cartella $W)"
echo "== 6. attendo FNX|INIZIO sulla console (max 15 min)"
for i in $(seq 1 30); do
  sleep 30
  C=$(aws ec2 get-console-output --instance-id $ID --latest --output text --query Output 2>/dev/null || true)
  if grep -q 'FNX|INIZIO' <<<"$C"; then
    echo "PROVA PARTITA dopo $((i/2)) min. Lancia raccogli.sh fra circa 40 min (stesso FNX_SHA): la macchina aspetta"
    echo "accesa fino al tetto ($(date -u -d '+100 min' +%H:%M) UTC circa), poi si cancella da sola."; exit 0; fi
  echo "  ... $((i*30/60)) min"
done
echo "ERRORE: la prova non è partita in 15 min: termino la macchina"
aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text \
  || echo "ERRORE: terminazione NON riuscita: lancia raccogli.sh (la termina) o console EC2 > $ID > Terminate"
aws ec2 get-console-output --instance-id $ID --latest --output text --query Output > $W/console.txt 2>&1 || true
echo "console salvata in $W/console.txt"; exit 1
