#!/bin/bash
# Prova della frequenza della corsia (19/12/2026), copiata da vivado-licenza/raccogli.sh e adattata. In AWS
# CloudShell, dopo lancia.sh:
#   curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/corsia-calendario/registri/vivado/raccogli.sh | bash
# Aspetta FNX|FINE al più 10 min (CloudShell chiude la sessione dopo 20-30 min senza tasti premuti). Se la prova è
# finita: salva la console, TERMINA la macchina e controlla che non resti né la macchina né un disco della prova. Se non
# è finita: non la tocca e dice di rilanciarlo, tranne in due casi in cui la termina comunque: nessun FNX|INIZIO dopo
# 20 min dall'accensione (lo user-data non è partito, quindi non c'è il tetto sulla macchina) o accesa da 115 min.
set -uo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell imposta AWS_REGION, che vince su AWS_DEFAULT_REGION
ETI=fnx-prova; VAL=corsia-registri
# cartella e macchina dell'ultimo lancia.sh che ha acceso una macchina (istanza.txt)
F=$(ls -t $HOME/fnx-corsia-*/istanza.txt 2>/dev/null | head -1)
if [ -n "$F" ]; then W=$(dirname $F); IDS=$(cat $F)
else W=$HOME/fnx-corsia-raccolta; mkdir -p $W
  IDS=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL --query 'Reservations[].Instances[].InstanceId' --output text); fi
echo "cartella: $W  macchine: ${IDS:-nessuna}"
stato() { aws ec2 describe-instances --instance-ids $1 --query 'Reservations[0].Instances[0].State.Name' --output text 2>/dev/null || echo sconosciuto; }
for ID in $IDS; do
  echo "== macchina $ID: attendo FNX|FINE (al più 10 min)"
  for i in $(seq 1 20); do
    C=$(aws ec2 get-console-output --instance-id $ID --latest --output text --query Output 2>/dev/null || true)
    [ -n "$C" ] && printf '%s\n' "$C" > $W/console-$ID.txt
    grep -q 'FNX|FINE' <<<"$C" && break
    S=$(stato $ID); case $S in running|pending) ;; *) echo "  stato $S"; break;; esac
    echo "  ... $(( (i-1)/2 )) min, stato $S, $(grep -c 'FNX|' <<<"$C") righe FNX"; sleep 30
  done
  S=$(stato $ID)
  # minuti dall'accensione: se lo user-data non è partito (nessun FNX|INIZIO dopo 20 min) o si è oltre i 115 min
  # (15 di avvio + 100 di tetto), il freno sulla macchina non c'è o non ha funzionato: si termina comunque
  LT=$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].LaunchTime' --output text 2>/dev/null)
  # LaunchTime non letto (errore o vuoto): MIN=0, cioè non si forza niente (date -d "" darebbe la mezzanotte)
  if [ -n "$LT" ] && [ "$LT" != None ] && T_L=$(date -u -d "$LT" +%s 2>/dev/null); then MIN=$(( ($(date -u +%s) - T_L) / 60 )); else MIN=0; fi
  FORZA=""
  if [ "$S" = running ]; then
    if ! grep -q 'FNX|INIZIO' $W/console-$ID.txt 2>/dev/null && [ $MIN -ge 20 ]; then FORZA="prova mai partita dopo $MIN min"
    elif [ $MIN -ge 115 ]; then FORZA="accesa da $MIN min, oltre il tetto"; fi
  fi
  [ -n "$FORZA" ] && echo "== TERMINO COMUNQUE: $FORZA"
  if [ -z "$FORZA" ] && ! grep -q 'FNX|FINE' $W/console-$ID.txt 2>/dev/null && [ "$S" = running ]; then
    echo "== NON ANCORA FINITA: rilancia raccogli.sh fra 10 min. Righe arrivate finora:"
    grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | tail -20; continue
  fi
  if [ "$S" = sconosciuto ]; then echo "== STATO NON LETTO (errore di AWS, o macchina cancellata da tempo): non tocco niente, rilancia raccogli.sh fra qualche minuto"
    echo "== righe FNX salvate finora:"; grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | head -150; continue; fi
  aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].[InstanceType,LaunchTime]' --output text
  if [ "$S" != terminated ]; then
    echo "== termino $ID"; aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text
    aws ec2 wait instance-terminated --instance-ids $ID && echo "terminata"
  else echo "già terminata"; fi
  echo "== RIASSUNTO $ID (da incollare in chat)"
  grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | head -150 || echo "console non disponibile"
done
echo "== controllo finale"
echo "macchine della prova non terminate: $(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down --query 'length(Reservations[].Instances[])' --output text)"
echo "dischi della prova rimasti: $(aws ec2 describe-volumes --filters Name=tag:$ETI,Values=$VAL --query 'length(Volumes)' --output text)"
echo "file completi in $W (scaricabili da Actions > Download file)"
