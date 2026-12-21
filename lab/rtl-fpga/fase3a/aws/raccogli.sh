#!/bin/bash
# Fase 3a, corsa su f2.6xlarge. In AWS CloudShell, dopo lancia.sh (stesso FNX_SHA):
#   curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/fase3a/aws/raccogli.sh | bash
# Copia di lab/rtl-fpga/vivado-licenza/raccogli.sh (provato il 19/12) con i tempi letti da tetto.sh e la riga di
# controllo. Aspetta FNX|FINE al più 10 min (CloudShell chiude la sessione dopo 20-30 min senza tasti premuti). Se la
# prova è finita: salva la console, TERMINA la macchina e controlla che non resti né la macchina né un disco della
# prova. Se non è finita: non la tocca e dice di rilanciarlo, tranne in due casi in cui la termina comunque: nessun
# FNX|INIZIO dopo AVVIO_MIN+5 min dall'accensione (lo user-data non è partito, quindi non c'è il tetto sulla macchina)
# o accesa da AVVIO_MIN+TETTO_MIN min.
set -uo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell imposta AWS_REGION, che vince su AWS_DEFAULT_REGION
ETI=fnx-prova; VAL=fase3a
TT=$(mktemp)
if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/lab/rtl-fpga/fase3a/aws/tetto.sh" $TT   # solo per le prove su questa macchina
else curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:?manca FNX_SHA}/lab/rtl-fpga/fase3a/aws/tetto.sh" -o $TT; fi
grep -qE '^TETTO_MIN=[0-9]+$' $TT && grep -qE '^AVVIO_MIN=[0-9]+$' $TT || { echo "ERRORE: tetto.sh illeggibile"; exit 1; }
. $TT; rm -f $TT; MAI=$((AVVIO_MIN+5)); OLTRE=$((AVVIO_MIN+TETTO_MIN))
# cartella e macchina dell'ultimo lancia.sh che ha acceso una macchina (istanza.txt)
F=$(ls -t $HOME/fnx-3a-*/istanza.txt 2>/dev/null | head -1)
if [ -n "$F" ]; then W=$(dirname $F); IDS=$(cat $F)
else W=$HOME/fnx-3a-raccolta; mkdir -p $W
  IDS=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL --query 'Reservations[].Instances[].InstanceId' --output text); fi
echo "cartella: $W  macchine: ${IDS:-nessuna}"
stato() { aws ec2 describe-instances --instance-ids $1 --query 'Reservations[0].Instances[0].State.Name' --output text 2>/dev/null || echo sconosciuto; }
for ID in $IDS; do
  echo "== macchina $ID: attendo FNX|FINE (al più 10 min)"
  for i in $(seq 1 20); do
    C=$(aws ec2 get-console-output --instance-id $ID --latest --output text --query Output 2>/dev/null || true)
    [ -n "$C" ] && [ "$C" != None ] && printf '%s\n' "$C" > $W/console-$ID.txt   # "None": console non più disponibile, si tiene quella salvata
    grep -qF 'FNX|FINE|' <<<"$C" && break   # con la barra: FNX|FINE_MISURA esce a ogni chiamata di misura
    S=$(stato $ID); case $S in running|pending) ;; *) echo "  stato $S"; break;; esac
    echo "  ... $(( (i-1)/2 )) min, stato $S, $(grep -c 'FNX|' <<<"$C") righe FNX"; sleep 30
  done
  S=$(stato $ID)
  # minuti dall'accensione: se lo user-data non è partito (nessun FNX|INIZIO dopo MAI min) o si è oltre OLTRE min
  # (avvio + tetto), il freno sulla macchina non c'è o non ha funzionato: si termina comunque
  LT=$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].LaunchTime' --output text 2>/dev/null)
  # LaunchTime non letto (errore o vuoto): MIN=0, cioè non si forza niente (date -d "" darebbe la mezzanotte)
  if [ -n "$LT" ] && [ "$LT" != None ] && T_L=$(date -u -d "$LT" +%s 2>/dev/null); then MIN=$(( ($(date -u +%s) - T_L) / 60 )); else MIN=0; fi
  FORZA=""
  if [ "$S" = running ]; then
    if ! grep -qF 'FNX|INIZIO|' $W/console-$ID.txt 2>/dev/null && [ $MIN -ge $MAI ]; then FORZA="prova mai partita dopo $MIN min"
    elif [ $MIN -ge $OLTRE ]; then FORZA="accesa da $MIN min, oltre il tetto"; fi
  fi
  [ -n "$FORZA" ] && echo "== TERMINO COMUNQUE: $FORZA"
  if [ -z "$FORZA" ] && ! grep -qF 'FNX|FINE|' $W/console-$ID.txt 2>/dev/null && [ "$S" = running ]; then
    echo "== NON ANCORA FINITA: rilancia raccogli.sh fra 10 min. Righe arrivate finora:"
    grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | tail -20; continue
  fi
  if [ "$S" = sconosciuto ]; then echo "== STATO NON LETTO (errore di AWS, o macchina cancellata da tempo): non tocco niente, rilancia raccogli.sh fra qualche minuto"
    echo "== righe FNX salvate finora:"; grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | head -150; continue; fi
  aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].[InstanceType,LaunchTime]' --output text
  FINITA=no
  if [ "$S" != terminated ]; then
    echo "== termino $ID"; aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text
    aws ec2 wait instance-terminated --instance-ids $ID && [ "$(stato $ID)" = terminated ] && { echo "terminata"; FINITA=si; }
  else echo "già terminata"; FINITA=si; fi
  # l'allarme è il freno esterno: si toglie solo con la macchina terminata davvero
  if [ $FINITA = si ]; then
    aws cloudwatch delete-alarms --alarm-names fnx-fase3a-$ID && echo "allarme fnx-fase3a-$ID cancellato" \
      || echo "ATTENZIONE: allarme fnx-fase3a-$ID non cancellato (non costa nelle prime 10; si cancella da CloudWatch > Allarmi)"
  else echo "ATTENZIONE: terminazione NON confermata: allarme fnx-fase3a-$ID lasciato (la termina lui); rilancia raccogli.sh fra qualche minuto"; fi
  echo "== RIASSUNTO $ID (da incollare in chat)"
  grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | cut -c1-300 | head -150 || echo "console non disponibile"
  # riga di controllo: la macchina scrive in FNX|FINE quante righe FNX ha emesso; se ne mancano, la console è troncata
  ATTESE=$(grep -a 'FNX|FINE|' $W/console-$ID.txt 2>/dev/null | sed -n 's/.*|righe=\([0-9]*\)|.*/\1/p' | tail -1)
  VISTE=$(grep -a 'FNX|' $W/console-$ID.txt 2>/dev/null | sed 's/^.*FNX|/FNX|/' | wc -l)
  if [ -n "$ATTESE" ]; then [ "$VISTE" -ge "$ATTESE" ] && echo "CONTROLLO: righe FNX arrivate $VISTE di $ATTESE: complete" \
      || echo "CONTROLLO: righe FNX arrivate $VISTE di $ATTESE: MANCANO RIGHE (file completo in $W/console-$ID.txt)"
  else echo "CONTROLLO: riga FNX|FINE assente: la prova non è arrivata alla fine"; fi
done
echo "== controllo finale"
echo "macchine della prova non terminate: $(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down --query 'length(Reservations[].Instances[])' --output text)"
echo "allarmi della prova rimasti: $(aws cloudwatch describe-alarms --alarm-name-prefix fnx-fase3a- --query 'length(MetricAlarms)' --output text)"
echo "dischi della prova rimasti: $(aws ec2 describe-volumes --filters Name=tag:$ETI,Values=$VAL --query 'length(Volumes)' --output text)"
echo "file completi in $W (scaricabili da Actions > Download file)"
