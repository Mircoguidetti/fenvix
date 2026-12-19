#!/bin/bash
# Prova licenza Vivado (19/12/2026). In AWS CloudShell, dopo lancia.sh:
#   curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/vivado-licenza/raccogli.sh | bash
# Aspetta FNX|FINE (max 20 min), salva la console, TERMINA la macchina e controlla che non resti né la macchina né
# un disco della prova. Stampa il riassunto da incollare in chat.
set -uo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_PAGER=""
ETI=fnx-prova; VAL=vivado-licenza
IDS=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down \
  --query 'Reservations[].Instances[].InstanceId' --output text)
W=$(ls -dt $HOME/fnx-vivado-* 2>/dev/null | head -1); W=${W:-$HOME/fnx-vivado-raccolta}; mkdir -p $W
for ID in $IDS; do
  echo "== macchina $ID: attendo FNX|FINE (max 20 min)"
  for i in $(seq 1 40); do
    aws ec2 get-console-output --instance-id $ID --latest --output text --query Output > $W/console-$ID.txt 2>/dev/null
    grep -q 'FNX|FINE' $W/console-$ID.txt && break
    STATO=$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].State.Name' --output text)
    case $STATO in running|pending) echo "  ... $((i*30/60)) min ($(grep -c 'FNX|' $W/console-$ID.txt) righe FNX)"; sleep 30;; *) echo "  stato $STATO"; break;; esac
  done
  aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].[InstanceType,LaunchTime]' --output text
  echo "== termino $ID"; aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text
  aws ec2 wait instance-terminated --instance-ids $ID && echo "terminata"
  echo "== RIASSUNTO $ID (da incollare in chat)"; grep -a 'FNX|' $W/console-$ID.txt | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | head -150
done
[ -n "$IDS" ] || echo "nessuna macchina della prova accesa"
echo "== controllo finale"
echo "macchine della prova non terminate: $(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down --query 'length(Reservations[].Instances[])' --output text)"
echo "dischi della prova rimasti: $(aws ec2 describe-volumes --filters Name=tag:$ETI,Values=$VAL --query 'length(Volumes)' --output text)"
echo "file completi in $W (scaricabili da Actions > Download file)"
