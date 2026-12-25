#!/bin/bash
# Made by small-cl/aws/make_commands.py from core-v4-shell/aws/raccogli.sh: not to be changed by hand.
# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/raccogli.sh: non si cambia a mano). In AWS CloudShell, dopo lancia.sh (stesso FNX_SHA, anche in una sessione nuova):
#   export FNX_SHA=<commit>
#   curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash
# Aspetta FNX|FINE al
# più 10 min (CloudShell chiude la sessione dopo 20-30 min senza tasti premuti). Se la corsa è finita: salva la
# console, TERMINA la macchina e controlla che non resti né la macchina né un disco della corsa. Se non è finita: non
# la tocca, mostra a che punto è e dice quando rilanciarlo, tranne in due casi in cui la termina comunque: nessun
# riga FNX nella console di adesso dopo AVVIO_MIN+5 min dall'accensione (lo user-data non è partito, quindi non c'è il tetto sulla
# macchina) o accesa da AVVIO_MIN+TETTO_MIN min.
set -uo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER=""   # CloudShell imposta AWS_REGION, che vince su AWS_DEFAULT_REGION
ETI=fnx-prova; VAL=core-v4-sintesi
TT=$(mktemp)
if [ -n "${FNX_LOCALE:-}" ]; then cp "$FNX_LOCALE/lab/rtl-fpga/small-cl/aws/tetto.sh" $TT   # solo per le prove su questa macchina
else curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}/lab/rtl-fpga/small-cl/aws/tetto.sh" -o $TT; fi
for v in TETTO_MIN AVVIO_MIN LIMITE_MIN AFI_MIN; do grep -qE "^$v=[0-9]+$" $TT || { echo "ERRORE: tetto.sh non scaricato o illeggibile ($v). Rilancia questo comando fra 10 minuti:"; echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"; exit 1; }; done
. $TT; rm -f $TT; MAI=$((AVVIO_MIN+5)); OLTRE=$((AVVIO_MIN+TETTO_MIN)); TETTO0=$TETTO_MIN LIMITE0=$LIMITE_MIN
# cartella e macchina dell'ultimo lancia.sh che ha acceso una macchina (istanza.txt)
for i in 1 2 3; do
  L=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL --query 'Reservations[].Instances[].[LaunchTime,InstanceId,State.Name]' --output text) && break
  L=errore; sleep ${FNX_ATTESA_S:-30}; done
[ "$L" = errore ] && { echo "== ELENCO DELLE MACCHINE NON LETTO (errore di AWS): non tocco niente. Rilancia questo comando fra 10 minuti:"
  echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"; exit 1; }
IDS=$(sort <<<"$L" | awk '$2 ~ /^i-/{x = $2; if ($3 !~ /^(terminated|shutting-down)$/) on = $2} END {print on ? on : x}')   # one that is still on comes first
if [ -n "$IDS" ]; then F=$(grep -lxF "$IDS" $HOME/fnx-v4-*/istanza.txt 2>/dev/null | head -1)
  [ -n "$F" ] || { F=$HOME/fnx-v4-raccolta-$IDS/istanza.txt; mkdir -p ${F%/*}; echo "$IDS" > $F; }
else F=$(ls -t $HOME/fnx-v4-*/istanza.txt 2>/dev/null | head -1); fi
if [ -n "$F" ]; then W=$(dirname $F); IDS=$(cat $F); else W=$HOME; fi
[ -n "$IDS" ] || echo "== AWS non elenca nessuna macchina di questa corsa e qui non c'è la sua cartella. Se il lancio è stato fatto da un'altra regione di CloudShell, si rilancia questo comando da lì. Se il lancio non ha mai scritto \"macchina: i-…\", non è partito niente e si può rifare; se no, non si rilancia la sintesi."
echo "cartella: $W  macchine: ${IDS:-nessuna}"
# stato della macchina; una macchina terminata da più di un'ora AWS non la conosce più (InvalidInstanceID.NotFound):
# vale come terminata, così l'allarme si cancella e non si chiede di rilanciare per sempre
# stderr a parte (un avviso del CLI non deve cambiare lo stato) e solo uno stato noto vale (rilievo M1, giro 2)
stato() { local o e r; e=$(mktemp); o=$(aws ec2 describe-instances --instance-ids $1 --query 'Reservations[0].Instances[0].State.Name' --output text 2>$e); r=$?
  if [ $r = 0 ]; then case "$o" in pending|running|shutting-down|terminated|stopping|stopped) echo "$o";; *) echo sconosciuto;; esac
  elif grep -q 'InvalidInstanceID.NotFound' $e; then echo terminated; else echo sconosciuto; fi; rm -f $e; }
console() { # $1 macchina; salva la console se c'è ("None" o vuota: non più disponibile, si tiene quella salvata)
  local c; c=$(aws ec2 get-console-output --instance-id $1 --latest --output text --query Output 2>/dev/null || true)
  if [ -n "$c" ] && [ "$c" != None ]; then ATTUALE=si
  else
    # senza --latest AWS dà l'ultima console salvata a un cambio di stato (fino a 64 KB): a macchina accesa può essere
    # quella dell'accensione, quindi non sostituisce una console salvata prima con più righe FNX (rilievo M1, giro 3)
    c=$(aws ec2 get-console-output --instance-id $1 --output text --query Output 2>/dev/null || true)
    # una console con FNX|FINE invece vale sempre: ha la fine della corsa (rilievo B1 di gstack, giro 4)
    if [ -n "$c" ] && [ "$c" != None ] && [ -s $W/console-$1.txt ] && ! grep -qF 'FNX|FINE|' <<<"$c" \
       && [ "$(grep -ac 'FNX|' <<<"$c")" -lt "$(grep -ac 'FNX|' $W/console-$1.txt)" ]; then c=""; fi
  fi
  if [ -n "$c" ] && [ "$c" != None ]; then
    # oltre i 64 KB AWS perde le righe più vecchie: la console salvata con più righe FNX si tiene a parte
    # (rilievo B3 del revisore esterno, giro 4)
    [ -s $W/console-$1.txt ] && [ "$(grep -ac 'FNX|' <<<"$c")" -lt "$(grep -ac 'FNX|' $W/console-$1.txt)" ] \
      && [ "$(grep -ac 'FNX|' $W/console-$1.txt)" -gt "$(grep -ac 'FNX|' $W/console-$1-prima.txt 2>/dev/null || echo 0)" ] \
      && cp $W/console-$1.txt $W/console-$1-prima.txt
    printf '%s\n' "$c" > $W/console-$1.txt; LETTA=si
    # una riga FNX vuol dire che lo script è partito: lo si ricorda, anche se FNX|INIZIO esce poi dai 64 KB
    grep -qa 'FNX|' $W/console-$1.txt && touch $W/partita-$1; fi; }
righe() { LC_ALL=C grep -ao 'FNX|.*' $W/console-$1.txt 2>/dev/null | cut -c1-300; }
for ID in $IDS; do
  LETTA=no   # diventa si se in questo giro AWS ha dato la console; se no resta quella di un raccogli.sh di prima
  ATTUALE=no # diventa si se in questo giro AWS ha dato la console di adesso (--latest)
  echo "== macchina $ID: attendo FNX|FINE (al più 10 min)"
  for i in $(seq 1 20); do
    console $ID
    grep -qF 'FNX|FINE|' $W/console-$ID.txt 2>/dev/null && break
    S=$(stato $ID); case $S in running|pending) ;; *) echo "  stato $S"; break;; esac
    echo "  ... $(( (i-1)/2 )) min, stato $S, $(righe $ID | wc -l) righe FNX"; sleep ${FNX_ATTESA_S:-30}
  done
  S=$(stato $ID)
  # minuti dall'accensione: se lo user-data non è partito (nessun FNX|INIZIO dopo MAI min) o si è oltre OLTRE min
  # (avvio + tetto), il freno sulla macchina non c'è o non ha funzionato: si termina comunque
  LT=$(aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].LaunchTime' --output text 2>/dev/null)
  # LaunchTime non letto (errore o vuoto): MIN=0, cioè non si forza niente (date -d "" darebbe la mezzanotte)
  if [ -n "$LT" ] && [ "$LT" != None ] && T_L=$(date -u -d "$LT" +%s 2>/dev/null); then MIN=$(( ($(date -u +%s) - T_L) / 60 )); else MIN=0; fi
  # una sintesi per un'immagine FPGA (etichetta fnx-afi di lancia.sh) ha AFI_MIN minuti in più. Se AWS non risponde vale il tetto più lungo: non si
  # spegne una macchina che sta ancora salvando il suo file
  PIU=0; AFI=$(aws ec2 describe-instances --instance-ids $ID --query "Reservations[0].Instances[0].Tags[?Key=='fnx-afi'].Value | [0]" --output text 2>/dev/null) || AFI='?'
  case "$AFI" in chiaro|cifrato|'?') PIU=$AFI_MIN;; esac
  TETTO_MIN=$((TETTO0+PIU)) LIMITE_MIN=$((LIMITE0+PIU)) OLTRE=$((AVVIO_MIN+TETTO0+PIU))
  FORZA=""
  if [ "$S" = running ]; then
    # "mai partita" solo se la console di adesso non ha mai avuto righe FNX (nemmeno in un raccogli.sh di prima)
    if [ $ATTUALE = si ] && [ ! -f $W/partita-$ID ] && [ $MIN -ge $MAI ]; then FORZA="corsa mai partita dopo $MIN min"
    elif [ $MIN -ge $OLTRE ]; then FORZA="accesa da $MIN min, oltre il tetto"; fi
  fi
  [ -n "$FORZA" ] && echo "== TERMINO COMUNQUE: $FORZA"
  if [ -z "$FORZA" ] && ! grep -qF 'FNX|FINE|' $W/console-$ID.txt 2>/dev/null && [ "$S" = running ]; then
    echo "== NON ANCORA FINITA (accesa da $MIN min). A che punto è:"
    righe $ID | grep -E 'FNX\|(INIZIO|kit|build_inizio|build_avanzamento|build|ERRORE)\|' | tail -12
    NEXT=$((MIN + 90)); [ $NEXT -lt $PRESTO_MIN ] && NEXT=$PRESTO_MIN; [ $NEXT -gt $LIMITE_MIN ] && NEXT=$LIMITE_MIN
    ora() { TZ=Europe/Rome date -d @$((T_L + $1*60)) '+%d/%m alle %H:%M'; }
    if [ $LETTA = no ] && [ $MIN -lt $LIMITE_MIN ]; then echo "== AWS non dà la console, quindi non si sa se è finita: rilancia questo comando fra 10 minuti."
    elif [ $MIN = 0 ]; then echo "== Ora di accensione non letta: rilancia questo comando fra 10 minuti."
    elif [ $MIN -ge $LIMITE_MIN ]; then echo "== Siamo oltre l'ora limite: rilancia subito questo comando, finché non finisce."
    else echo "== Rilancia questo comando il $(ora $NEXT). Ora limite: $(ora $LIMITE_MIN)."; fi
    [ $MIN = 0 ] || [ $MIN -ge $TETTO_MIN ] || echo "Il $(ora $TETTO_MIN) la macchina si cancella da sola e le righe si perdono. Tutte le ore sono italiane."
    continue
  fi
  if [ "$S" = sconosciuto ]; then echo "== STATO NON LETTO (errore di AWS, o macchina cancellata da tempo): non tocco niente, rilancia raccogli.sh fra qualche minuto"
    echo "== righe FNX salvate finora:"; righe $ID; continue; fi
  aws ec2 describe-instances --instance-ids $ID --query 'Reservations[0].Instances[0].[InstanceType,LaunchTime]' --output text 2>/dev/null
  FINITA=no
  if [ "$S" != terminated ]; then
    echo "== termino $ID"; aws ec2 terminate-instances --instance-ids $ID --query 'TerminatingInstances[0].CurrentState.Name' --output text
    aws ec2 wait instance-terminated --instance-ids $ID && [ "$(stato $ID)" = terminated ] && { echo "terminata"; FINITA=si; }
  else echo "già terminata"; FINITA=si; fi
  # l'allarme è il freno esterno: si toglie solo con la macchina terminata davvero
  if [ $FINITA = si ]; then
    aws cloudwatch delete-alarms --alarm-names fnx-v4-$ID && echo "allarme fnx-v4-$ID cancellato" \
      || echo "ATTENZIONE: allarme fnx-v4-$ID non cancellato (non costa nelle prime 10; si cancella da CloudWatch > Allarmi)"
  else echo "ATTENZIONE: terminazione NON confermata: allarme fnx-v4-$ID lasciato (la termina lui); rilancia raccogli.sh fra qualche minuto"; fi
  echo "== RIASSUNTO $ID (da incollare in chat)"
  RC=$(righe $ID | sed -n 's/^FNX|INIZIO|.*|commit=\([0-9a-f]*\).*/\1/p' | head -1); C12=${FNX_SHA:-}; C12=${C12:0:12}
  [ -n "$RC" ] && [ -n "$C12" ] && [[ "$RC" != "$C12"* && "$C12" != "$RC"* ]] && echo "ATTENZIONE: ALTRA CORSA: queste righe sono della corsa con commit $RC, non di quella con commit $C12" | tee $W/altra-$ID.txt || : > $W/altra-$ID.txt
  { cat $W/altra-$ID.txt; righe $ID; } > $W/righe-$ID.txt; rm -f $W/altra-$ID.txt   # the file to download says it too
  VECCHIA=no; [ $LETTA = no ] && [ -s $W/console-$ID.txt ] && ! grep -qF 'FNX|FINE|' $W/console-$ID.txt && VECCHIA=si
  [ $VECCHIA = si ] && echo "ATTENZIONE: AWS non dà più la console: sotto ci sono solo le righe salvate da un raccogli.sh di prima ($(date -u -r $W/console-$ID.txt '+%d/%m %H:%M UTC')), quando la corsa era a metà; le righe della corsa dopo quell'ora sono perse"
  if [ -s $W/console-$ID.txt ]; then righe $ID   # tutte: le ultime sono i risultati
  else echo "console non disponibile: la macchina era già cancellata e AWS non dà più la console, le righe della corsa sono perse. Se sono già state raccolte da un'altra regione di CloudShell, il file righe-$ID.txt è lì. Non si rilancia la sintesi"; fi
  # riga di controllo: la macchina scrive in FNX|FINE quante righe FNX ha emesso; se ne mancano, la console è troncata
  ATTESE=$(grep -a 'FNX|FINE|' $W/console-$ID.txt 2>/dev/null | sed -n 's/.*|righe=\([0-9]*\)|.*/\1/p' | tail -1)
  VISTE=$(righe $ID | wc -l)
  if [ -n "$ATTESE" ]; then [ "$VISTE" -ge "$ATTESE" ] && echo "CONTROLLO: righe FNX arrivate $VISTE di $ATTESE: complete" \
      || echo "CONTROLLO: righe FNX arrivate $VISTE di $ATTESE: MANCANO RIGHE (AWS tiene solo gli ultimi 64 KB della console: le righe più vecchie sono perse$([ -s $W/console-$ID-prima.txt ] && echo ", ma un raccogli.sh di prima ne ha salvate $(grep -ac 'FNX|' $W/console-$ID-prima.txt) in $W/console-$ID-prima.txt"))"
  elif [ $VECCHIA = si ]; then echo "CONTROLLO: console vecchia e parziale: non si sa come è finita la corsa (righe perse, non un errore della corsa)"
  elif [ -s $W/console-$ID.txt ]; then echo "CONTROLLO: riga FNX|FINE assente: la corsa non è arrivata alla fine"; fi
done
echo "== controllo finale"
N=$(aws ec2 describe-instances --filters Name=tag:$ETI,Values=$VAL Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down --query 'length(Reservations[].Instances[])' --output text)
echo "macchine della corsa non terminate: ${N:-non letto}"
echo "allarmi della corsa rimasti: $(aws cloudwatch describe-alarms --alarm-name-prefix fnx-v4- --query 'length(MetricAlarms)' --output text)"
echo "dischi della corsa rimasti: $(aws ec2 describe-volumes --filters Name=tag:$ETI,Values=$VAL --query 'length(Volumes)' --output text)"
[ -z "$IDS" ] || echo "file completi in $W (scaricabili da Actions > Download file; per regola.py: righe-<macchina>.txt)"
[ "$N" = 0 ] || { echo "== Una macchina è ancora accesa, o AWS non ha risposto. Il comando da rilanciare, sempre questo:"; echo "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/small-cl/aws/raccogli.sh | bash"; }
