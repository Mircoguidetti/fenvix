#!/bin/bash
# Sintesi di prova del core v4 (fatto da fai_aws.py da fase3/aws/test_aws_finto.sh: non si cambia a mano): prova su questa macchina (gratis) delle parti AWS di lancia.sh e raccogli.sh con un `aws` finto (nessuna
# chiamata vera), con i casi in più
# del piano di P10: tetto oltre il limite dell'allarme, user-data sotto
# 16 KB e con le impronte giuste, disco da 200 GB, macchina già cancellata quando parte raccogli.sh, ore stampate da
# lancia.sh, corsa ferma subito.
# Uso: bash test_aws_finto.sh
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); RADICE=$(cd "$QUI/../../../.." && pwd)
T=$(mktemp -d); mkdir -p $T/bin $T/home; ok=1
printf '#!/bin/sh\nexit 0\n' > $T/bin/sleep; chmod +x $T/bin/sleep
cat > $T/bin/aws <<EOS
#!/bin/bash
echo "\$*" >> $T/chiamate.log
[ "\${AWS_REGION:-}" = us-east-1 ] || { echo "aws finto: regione \${AWS_REGION:-vuota}" >&2; exit 1; }
[ -f $T/avviso ] && echo "avviso finto del CLI su stderr" >&2
case "\$*" in
  *get-caller-identity*) echo 123456789012;;
  *describe-images*VolumeSize*) cat $T/gb 2>/dev/null || echo 120;;
  *describe-images*) printf '%s\t/dev/sda1\n' "\$(cat $T/nome 2>/dev/null || echo 'FPGA Developer AMI 1.19.5 (Rocky Linux 8.10)')";;
  *describe-vpcs*) [ -f $T/senza_vpc ] && echo None || echo vpc-1;;
  *describe-instance-type-offerings*) [ -f $T/senza_zone ] && echo None || printf 'us-east-1a\tus-east-1b\n';;
  *describe-subnets*us-east-1a*) echo subnet-a;;
  *describe-subnets*us-east-1b*) echo subnet-b;;
  *budgets*) exit 0;;
  *"iam get-role"*) [ -f $T/senza_ruolo ] && exit 254; echo ruolo;;
  *"iam create-service-linked-role"*) [ -f $T/ruolo_rifiutato ] && exit 254
     [ -f $T/ruolo_preso ] && { echo "An error occurred (InvalidInput): Service role name AWSServiceRoleForCloudWatchEvents has been taken in this account" >&2; exit 254; }; echo creato;;
  *"cloudwatch put-metric-alarm"*) [ -f $T/allarme_rifiutato ] && { echo "An error occurred (AccessDenied)" >&2; exit 254; }; touch $T/allarme;;
  *"cloudwatch describe-alarms --alarm-names"*) [ -f $T/allarme ] && echo 1 || echo 0;;
  *"cloudwatch describe-alarms --alarm-name-prefix"*) [ -f $T/allarme ] && echo 1 || echo 0;;
  *"cloudwatch delete-alarms"*) rm -f $T/allarme;;
  *run-instances*--dry-run*) [ -f $T/senza_abbonamento ] && { echo "An error occurred (OptInRequired)" >&2; exit 254; }
     echo "An error occurred (DryRunOperation) when calling the RunInstances operation" >&2; exit 254;;
  *run-instances*subnet-a*) [ -f $T/a_piena ] && { echo "An error occurred (InsufficientInstanceCapacity)" >&2; exit 254; }
     [ -f $T/quota ] && { echo "An error occurred (VcpuLimitExceeded)" >&2; exit 254; }
     echo running > $T/stato; echo i-0finto;;
  *run-instances*subnet-b*) [ -f $T/b_piena ] && { echo "An error occurred (InsufficientInstanceCapacity)" >&2; exit 254; }
     echo running > $T/stato; echo i-0finto;;
  *get-console-output*--latest*) [ -f $T/latest_fallisce ] && exit 255; if [ -f $T/console_latest ]; then cat $T/console_latest; else cat $T/console; fi;;
  *get-console-output*) if [ -f $T/console_salvata ]; then cat $T/console_salvata; else cat $T/console; fi;;
  *describe-instances*--instance-ids*State*) [ -f $T/stato_errore ] && exit 255
     [ -f $T/sparita ] && { echo "An error occurred (InvalidInstanceID.NotFound) when calling the DescribeInstances operation: The instance ID 'i-0finto' does not exist" >&2; exit 254; }
     cat $T/stato;;
  *"Instances[0].LaunchTime"*) cat $T/lancio 2>/dev/null || date -u +%Y-%m-%dT%H:%M:%SZ;;
  *describe-instances*--instance-ids*) [ -f $T/sparita ] && { echo "An error occurred (InvalidInstanceID.NotFound) when calling the DescribeInstances operation" >&2; exit 254; }
     printf 'm7i.4xlarge\t2026-12-23T08:00:00Z\n';;
  *describe-instances*length*) [ "\$(cat $T/stato 2>/dev/null)" = running ] && echo 1 || echo 0;;
  *describe-instances*) cat $T/stato >/dev/null 2>&1 && echo 2026-12-23T08:00:00+00:00 i-0finto \$(cat $T/stato); exit 0;;
  *terminate-instances*) [ -f $T/termina_fallisce ] && { echo "An error occurred (RequestLimitExceeded)" >&2; exit 254; }
     echo terminated > $T/stato; echo shutting-down;;
  *"wait instance-terminated"*) exit 0;;
  *describe-volumes*) echo 0;;
  *) echo "aws finto: comando inatteso \$*" >&2; exit 1;;
esac
EOS
chmod +x $T/bin/aws
export FNX_CORE_X=4 FNX_CORE_Y=2 FNX_PAROLE=32768 FNX_MASCHERA="2048'h41" FNX_MHZ=187.5 FNX_CODA=256 FNX_CASSETTA=lut FNX_STADI=5 FNX_CORSIA=1
corri() { AWS_REGION=eu-south-1 HOME=$T/home PATH=$T/bin:$PATH FNX_SHA=locale FNX_LOCALE=$RADICE "$@"; }
controlla() { grep -qF -- "$2" <<<"$1" || { echo "MANCA ($3): $2"; ok=0; }; }
# caso 1: abbonamento mancante -> si ferma prima di accendere
touch $T/senza_abbonamento; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "manca l'abbonamento Marketplace" abbonamento
grep -q "run-instances.*--image-id" $T/chiamate.log && ! grep -q -- "--dry-run" <(grep run-instances $T/chiamate.log | tail -1) && { echo "ERRATO: acceso senza abbonamento"; ok=0; }
rm -f $T/senza_abbonamento $T/chiamate.log; rm -rf $T/home/*
# caso 2: lancio normale
printf 'boot\nFNX|INIZIO|2026-12-23T08:01:00Z|m7i.4xlarge\n' > $T/console
O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "CORSA PARTITA" lancio; controlla "$O" "immagine: FPGA Developer AMI 1.19.5 (Rocky Linux 8.10)  disco dell'immagine: /dev/sda1 120 GB, portato a 200 GB" lancio
grep -q 'instance-type m7i.4xlarge' $T/chiamate.log || { echo "MANCA: m7i.4xlarge"; ok=0; }
grep -q 'Key=fnx-prova,Value=core-v4-sintesi' $T/chiamate.log || { echo "MANCA: etichetta core-v4-sintesi"; ok=0; }
grep -q 'put-metric-alarm --alarm-name fnx-v4-i-0finto --namespace AWS/EC2 --metric-name CPUUtilization --dimensions Name=InstanceId,Value=i-0finto --statistic Maximum --period 300 --evaluation-periods 220 --datapoints-to-alarm 220 --threshold 0 --comparison-operator GreaterThanOrEqualToThreshold --treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate' $T/chiamate.log \
  || { echo "MANCA: allarme che termina dopo 220 x 5 min"; ok=0; }
controlla "$O" "allarme fnx-v4-i-0finto: termina la macchina circa 1100 min dopo l'accensione" allarme
grep -q 'instance-initiated-shutdown-behavior terminate' $T/chiamate.log || { echo "MANCA: terminate allo spegnimento"; ok=0; }
grep -q '"DeleteOnTermination":true' $T/chiamate.log || { echo "MANCA: DeleteOnTermination"; ok=0; }
grep -qF 'ResourceType=volume,Tags=[{Key=fnx-prova,Value=core-v4-sintesi}]' $T/chiamate.log || { echo "MANCA: etichetta del disco"; ok=0; }
grep -q 'Name=instance-state-name,Values=pending,running,stopping,stopped' $T/chiamate.log || { echo "MANCA: stati della macchina già accesa"; ok=0; }
# caso 3: raccogli mentre la prova gira -> non termina
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" in-corso
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO: terminata prima della fine"; ok=0; }
# caso 4: prova finita -> riassunto, terminazione, controllo finale
printf 'FNX|INIZIO|x\nFNX|tempi|post_route|wns_ns=-0.2\nFNX|FINE|30min|sim=PASS|build=codice_0|righe=3|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "FNX|tempi|post_route|wns_ns=-0.2" fine
controlla "$O" "CONTROLLO: righe FNX arrivate 3 di 3: complete" fine
controlla "$O" "terminata" fine; controlla "$O" "macchine della corsa non terminate: 0" fine; controlla "$O" "dischi della corsa rimasti: 0" fine
controlla "$O" "allarme fnx-v4-i-0finto cancellato" fine; controlla "$O" "allarmi della corsa rimasti: 0" fine
mkdir -p $T/tmpd; TMPDIR=$T/tmpd corri bash $QUI/raccogli.sh >/dev/null 2>&1
[ -z "$(ls -A $T/tmpd)" ] || { echo "ERRATO: raccogli.sh lascia file temporanei: $(ls $T/tmpd)"; ok=0; }
# caso 5: macchina già terminata da sola -> legge comunque la console, non la ritermina
: > $T/chiamate.log; O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "già terminata" terminata; controlla "$O" "FNX|FINE|30min" terminata
# caso 5b: console troncata (righe=5 ma ne arrivano 3) -> lo dice
printf 'FNX|INIZIO|x\nFNX|M1|beat=1\nFNX|FINE|30min|sim=PASS|build=codice_0|righe=5|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "righe FNX arrivate 3 di 5: MANCANO RIGHE" troncata
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO: ritermina"; ok=0; }
# caso 6: disco oltre 300 GB -> si ferma prima di accendere
pulisci() { rm -rf $T/home/* $T/sparita $T/avviso $T/latest_fallisce $T/console_latest $T/console_salvata $T/stato $T/lancio $T/gb $T/termina_fallisce $T/nome $T/senza_vpc $T/stato_errore $T/a_piena $T/b_piena $T/quota $T/senza_zone $T/senza_ruolo $T/ruolo_rifiutato $T/allarme_rifiutato $T/allarme $T/ruolo_preso; : > $T/chiamate.log; }
# caso 6d: ruolo dell'allarme mancante -> lo crea; rifiutato -> si ferma prima di accendere
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; touch $T/senza_ruolo; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "ruolo per l'allarme: creato" ruolo
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; touch $T/senza_ruolo $T/ruolo_preso; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "ruolo per l'allarme: c'è (già creato)" ruolo-preso
controlla "$O" "CORSA PARTITA" ruolo-preso
pulisci; touch $T/senza_ruolo $T/ruolo_rifiutato; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "senza il freno esterno non accendo" ruolo-no
grep -q 'run-instances.*subnet' <(grep -v dry-run $T/chiamate.log) && { echo "ERRATO (ruolo-no): accesa"; ok=0; }
# caso 6e: allarme rifiutato dopo l'accensione -> termina la macchina ed esce con 1
pulisci; touch $T/allarme_rifiutato; O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "allarme non creato: termino la macchina" allarme-no
[ $rc = 1 ] && grep -q terminate-instances $T/chiamate.log || { echo "ERRATO (allarme-no): codice $rc o macchina non terminata"; ok=0; }
# caso 6a: la prima zona non ha posto -> accende nella seconda; tutte piene -> si ferma senza spendere; quota -> si ferma
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; touch $T/a_piena; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "us-east-1a: nessun posto" zona
controlla "$O" "us-east-1b: accesa" zona; controlla "$O" "CORSA PARTITA" zona
pulisci; touch $T/a_piena $T/b_piena; O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "nessuna zona ha posto" piene; [ $rc = 1 ] || { echo "ERRATO (piene): codice $rc"; ok=0; }
pulisci; touch $T/quota; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "quota delle macchine Standard insufficiente" quota
grep -q 'subnet-b' $T/chiamate.log && { echo "ERRATO (quota): prova un'altra zona"; ok=0; }
pulisci; touch $T/senza_zone; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "nessuna zona di us-east-1 offre" senza-zone
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (senza-zone): run-instances chiamato"; ok=0; }
# caso 6b: immagine con un nome inatteso -> si ferma; caso 6c: nessuna VPC predefinita -> si ferma
pulisci; echo "Altra immagine" > $T/nome; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "immagine inattesa" nome
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (nome): run-instances chiamato"; ok=0; }
pulisci; touch $T/senza_vpc; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "nessuna VPC predefinita" vpc
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (vpc): run-instances chiamato"; ok=0; }
pulisci; echo 400 > $T/gb; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "più grande dei 200 GB" disco
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (disco): run-instances chiamato"; ok=0; }
# caso 7: macchina della corsa già accesa -> si ferma
pulisci; echo running > $T/stato; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "c'è già una macchina della corsa" doppio
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (doppio): run-instances chiamato"; ok=0; }
# caso 8: lo user-data non parte -> lancia.sh termina dopo l'attesa ed esce con 1
pulisci; printf 'boot senza righe della corsa\n' > $T/console
O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "la corsa non è partita in 15 min" mai-partita
[ $rc = 1 ] || { echo "ERRATO (mai-partita): codice $rc"; ok=0; }; grep -q terminate-instances $T/chiamate.log || { echo "MANCA (mai-partita): terminate"; ok=0; }
ls $T/home/fnx-v4-*/console.txt >/dev/null 2>&1 || { echo "MANCA (mai-partita): console.txt"; ok=0; }
# caso 9: come l'8 ma la terminazione fallisce -> lo dice
pulisci; touch $T/termina_fallisce; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "terminazione NON riuscita" termina-fallita
# ... e l'allarme (unico freno: lo user-data non è partito) resta
[ -f $T/allarme ] && ! grep -q 'delete-alarms' $T/chiamate.log || { echo "ERRATO (termina-fallita): allarme tolto"; ok=0; }
controlla "$O" "l'allarme fnx-v4-i-0finto resta" termina-fallita
# caso 9b: raccogli a prova finita ma la terminazione fallisce -> allarme lasciato, lo dice
: > $T/chiamate.log; echo running > $T/stato; date -u +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|FINE|30min|sim=PASS|build=codice_0|righe=2|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "terminazione NON confermata: allarme fnx-v4-i-0finto lasciato" raccogli-termina-fallita
[ -f $T/allarme ] && ! grep -q 'delete-alarms' $T/chiamate.log || { echo "ERRATO (raccogli-termina-fallita): allarme tolto"; ok=0; }
controlla "$O" "allarmi della corsa rimasti: 1" raccogli-termina-fallita
# caso 9c: la console ha FINE solo dentro altre righe (FINE_MISURA, la riga FINE del test copiata in sim_avanzamento)
# -> NON termina
rm -f $T/termina_fallisce; : > $T/chiamate.log; echo running > $T/stato; date -u -d '-25 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|FINE_MISURA|errori=0\nFNX|sim_avanzamento|40min|FINE|errori=0|ops=8077/8077|protocollo=0|t=5945200 ns\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" solo-fine-misura
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (solo-fine-misura): terminata mentre misura"; ok=0; }
printf 'boot senza righe della corsa\n' > $T/console
# i casi 10 sono macchine nuove con lo stesso nome finto: il ricordo "partita" dei casi prima non vale
rm -f $T/home/*/partita-*
# caso 10: raccogli con macchina accesa da 30 min e mai partita -> termina comunque
rm -f $T/termina_fallisce; echo running > $T/stato; date -u -d '-30 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "TERMINO COMUNQUE: corsa mai partita" forza-inizio
grep -q terminate-instances $T/chiamate.log || { echo "MANCA (forza-inizio): terminate"; ok=0; }
# caso 10b: accesa da 5 min e non ancora partita -> NON la termina
echo running > $T/stato; date -u -d '-5 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf 'boot\n' > $T/console; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" giovane
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (giovane): terminata"; ok=0; }
# caso 10c: bordi delle soglie (da tetto.sh: avvio 15, tetto 1100): 19 min senza INIZIO non forza, 21 sì;
# 1114 min con INIZIO non forza, 1116 sì
for c in "19 boot no" "21 boot si" "1114 FNX|INIZIO|x no" "1116 FNX|INIZIO|x si"; do set -- $c
  rm -f $T/home/*/partita-*; echo running > $T/stato; date -u -d "-$1 min" +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf '%s\n' "$2" > $T/console; : > $T/chiamate.log
  O=$(corri bash $QUI/raccogli.sh 2>&1); if grep -q terminate-instances $T/chiamate.log; then r=si; else r=no; fi
  [ $r = $3 ] || { echo "ERRATO (bordo $1 min): terminata=$r, atteso $3"; ok=0; }; done
# caso 10d: LaunchTime non letto -> non forza
echo running > $T/stato; echo "" > $T/lancio; printf 'FNX|INIZIO|x\n' > $T/console; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" senza-lancio
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (senza-lancio): terminata"; ok=0; }
# caso 10e: stato non letto (errore di AWS) con prova in corso -> non termina
echo running > $T/stato; touch $T/stato_errore; date -u +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf 'FNX|INIZIO|x\n' > $T/console; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "STATO NON LETTO" stato-errore; controlla "$O" "FNX|INIZIO|x" stato-errore
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (stato-errore): terminata"; ok=0; }; rm -f $T/stato_errore
# caso 11: raccogli con corsa partita, non finita, accesa da 1120 min -> termina comunque
echo running > $T/stato; date -u -d '-1120 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf 'FNX|INIZIO|x\n' > $T/console; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "TERMINO COMUNQUE: accesa da 1120 min" forza-tetto
grep -q terminate-instances $T/chiamate.log || { echo "MANCA (forza-tetto): terminate"; ok=0; }
# --- casi in più della P10 ---
# caso 12: user-data: sotto 16 KB, freni prima di tutto, sha256 di sulla_macchina.sh e impronte dei file giuste
O=$(HOME=$T/home FNX_SHA=0123456789abcdef FNX_LOCALE=$RADICE FNX_SOLO_USERDATA=1 FNX_CARTELLA=$T bash $QUI/lancia.sh 2>&1)
UD=$(sed -n 's/^solo user-data: //p' <<<"$O")
if [ -f "$UD" ]; then
  [ $(wc -c < $UD) -lt 16000 ] || { echo "ERRATO: user-data oltre 16 KB"; ok=0; }
  grep -m1 -E 'shutdown -h|curl' $UD | grep -q 'shutdown -h +\$TETTO_MIN' || { echo "ERRATO: lo shutdown non viene prima del download"; ok=0; }
  grep -q 'poweroff -f' $UD || { echo "MANCA: poweroff -f nello user-data"; ok=0; }
  grep -qF 'sleep ${FNX_FRENO_S:-$((TETTO_MIN*60))}; poweroff -f' $UD || { echo "MANCA: secondo freno dopo TETTO_MIN minuti"; ok=0; }
  grep -q 'TETTO_MIN=1100 FNX_SHA=0123456789abcdef' $UD || { echo "MANCA: tetto e commit nello user-data"; ok=0; }
  grep -qF "= $(sha256sum $QUI/sulla_macchina.sh | cut -c1-64) ] && exec bash sulla_macchina.sh" $UD || { echo "ERRATO: sha256 di sulla_macchina.sh"; ok=0; }
  grep -qF "fenvix/0123456789abcdef/lab/rtl-fpga/core-v4-shell/aws/sulla_macchina.sh" $UD || { echo "ERRATO: indirizzo di sulla_macchina.sh"; ok=0; }
  IMP=$(sed -n 's/^export FNX_IMPRONTE="\(.*\)"$/\1/p' $UD); n=0
  IFS=';' read -ra CC <<<"$IMP"
  for c in "${CC[@]}"; do read -r h f <<<"$c"; [ -n "${f:-}" ] || continue; n=$((n+1))
    [ "$(sha256sum $RADICE/$f | cut -c1-64)" = "$h" ] || { echo "ERRATO: impronta di $f"; ok=0; }; done
  [ $n = 33 ] || { echo "ERRATO: $n impronte invece di 33"; ok=0; }
else echo "MANCA: user-data ($O)"; ok=0; fi
# caso 13: disco gp3 da 200 GB nella richiesta
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(corri bash $QUI/lancia.sh 2>&1)
grep -q '"VolumeType":"gp3","VolumeSize":200' $T/chiamate.log || { echo "MANCA: disco gp3 da 200 GB"; ok=0; }
# caso 14: ore stampate da lancia.sh, contate dall'accensione (23/12 08:00 UTC): presto 330 min, limite 1055, tetto 1115
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; echo 2026-12-23T08:00:00Z > $T/lancio; O=$(corri bash $QUI/lancia.sh 2>&1)
controlla "$O" "dal 23/12 alle 14:30 in poi" ore; controlla "$O" "Ora limite: 24/12 alle 02:35" ore
controlla "$O" "Il 24/12 alle 03:20 la macchina si cancella da sola" ore
FNX_SHA=locale; controlla "$O" "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh | bash" comando-raccolta
[ "$(grep -c "^export FNX_SHA=locale; curl .*raccogli.sh | bash$" <<<"$O")" = 2 ] || { echo "MANCA: comando di raccolta subito dopo il lancio"; ok=0; }
F=$(grep -m1 "^export FNX_SHA=" <<<"$O"); F=${F#*fenvix/locale/}; [ -f "$RADICE/${F% | bash}" ] || { echo "ERRATO: non è nel repo: ${F% | bash}"; ok=0; }
O2=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O2" "prima raccogli.sh, con questo comando" secondo-lancio; controlla "$O2" "$F" secondo-lancio
mkdir -p $T/home/fnx-v4-1; for I in $T/home/fnx-v4-*/istanza.txt; do echo i-0vecchia > $I; done; O2=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O2" "fnx-v4-raccolta-i-0finto  macchine: i-0finto" cartella-vecchia
echo terminated > $T/stato; printf "FNX|INIZIO|x|commit=0123456789ab|y\nFNX|FINE|9min|righe=2|errori=0\n" > $T/console; O2=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O2" "macchine: i-0finto" ultima-corsa
controlla "$O2" "ALTRA CORSA: queste righe sono della corsa con commit 0123456789ab, non di quella con commit locale" altra-corsa
head -1 $T/home/fnx-v4-raccolta-i-0finto/righe-i-0finto.txt | grep -q "ALTRA CORSA" || { echo "MANCA: altra corsa nel file da scaricare"; ok=0; }
O2=$(corri env FNX_LOCALE=$T bash $QUI/raccogli.sh 2>/dev/null); [ "$(tail -1 <<<"$O2" | cut -c1-23)" = "export FNX_SHA=locale; " ] || { echo "MANCA: comando se tetto.sh non arriva"; ok=0; }
O2=$(corri env FNX_SHA=0123456789abcdef bash $QUI/raccogli.sh 2>&1); grep -q "ALTRA CORSA" <<<"$O2" && { echo "ERRATO: stessa corsa detta altra"; ok=0; }
controlla "$O" "lancia raccogli.sh anche fra circa 2 ore (23/12 alle 11:00)" ore
# caso 15: la corsa si ferma subito (FINE già sulla console all'avvio) -> lo dice ed esce con 1
pulisci; printf 'FNX|INIZIO|x\nFNX|ERRORE|sulla_macchina.sh mancante o diverso dal commit\nFNX|FINE|0min|file|righe=3|errori=1\n' > $T/console
O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "la corsa si è fermata subito" ferma-subito
controlla "$O" "FNX|ERRORE|sulla_macchina.sh mancante" ferma-subito; [ $rc = 1 ] || { echo "ERRATO (ferma-subito): codice $rc"; ok=0; }
# caso 16: tetto oltre il limite dell'allarme -> si ferma prima di chiamare AWS (copia del repo con un altro tetto.sh)
R2=$T/repo; mkdir -p $R2; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R2
sed -i 's/^TETTO_MIN=.*/TETTO_MIN=1445/' $R2/lab/rtl-fpga/core-v4-shell/aws/tetto.sh
pulisci; O=$(AWS_REGION=eu-south-1 HOME=$T/home PATH=$T/bin:$PATH FNX_SHA=locale FNX_LOCALE=$R2 bash $QUI/lancia.sh 2>&1); rc=$?
controlla "$O" "oltre il limite dell'allarme" tetto-lungo; [ $rc = 1 ] || { echo "ERRATO (tetto-lungo): codice $rc"; ok=0; }
[ -s $T/chiamate.log ] && { echo "ERRATO (tetto-lungo): chiamato aws"; ok=0; }
# caso 16b: circuito senza lo scambio vero -> si ferma prima di chiamare AWS: il top vecchio, lo scambio in un commento (di riga e di
# blocco), l'involucro vecchio con l'anello, il ponte e il core vecchi, file vuoti. Con i file giusti la stessa copia parte
X=$RADICE/lab/rtl-fpga; S=lab/rtl-fpga/core-v4-shell; TOP=$S/rtl/fnx_cl_f2.sv
for c in giusto top-vecchio riga blocco anello ponte core vuoto skid crc top-fisso forma-fissa stadi-fissi cassetta-fissa taglia stadi-vuoti corsia-fissa corsia-vuota senza-passaggio passaggio-commento senza-generatore modello top-250 clock-vuoto make_clock; do
  rm -rf $R2/lab; (cd $RADICE && tar cf - lab/rtl-fpga/core-v4-shell/aws lab/rtl-fpga/core-v4-shell/rtl lab/rtl-fpga/core-v4/rtl lab/rtl-fpga/lane-circuit/rtl lab/rtl-fpga/fase3/f2 lab/rtl-fpga/fase3/rtl lab/rtl-fpga/scambio-pcim/rtl lab/rtl-fpga/exchange-shell/rtl lab/rtl-fpga/n4-memoria/banco-diviso/rf_diviso_rete256_lutram.v) | tar xf - -C $R2
  case $c in top-vecchio) cp $X/fase3/f2/fnx_cl_f2.sv $R2/$TOP;; riga) sed -i 's,^  exchange_shell u_exchange,  // &,' $R2/$TOP;; blocco) sed -i 's,^  exchange_shell u_exchange.*,  /* & */,' $R2/$TOP;;
    anello) cp $X/cl-v4-exchange/frozen/before/fnx4_per_cl.sv $R2/$S/rtl/;; ponte) cp $X/cl-v4-exchange/frozen/before/fnx4_cl.sv $R2/$S/rtl/;;
    core) cp $X/cl-v4-exchange/frozen/before/fnx4_core.sv $R2/lab/rtl-fpga/core-v4/rtl/;; vuoto) : > $R2/lab/rtl-fpga/scambio-pcim/rtl/fnxs_send.sv;;
    skid) : > $R2/lab/rtl-fpga/exchange-shell/rtl/exchange_skid.sv;; crc) : > $R2/lab/rtl-fpga/scambio-pcim/rtl/fnxs_crc.svh;;
    top-fisso) sed -i 's/int NY = `FNX4_NY/int NY = 8/' $R2/$TOP;; forma-fissa) sed -i 's/ XF = `FNX4_XF/ XF = 512/' $R2/$TOP;;
    stadi-fissi) sed -i 's/int L = `FNX4_L/int L = 14/' $R2/$TOP;; stadi-vuoti) sed -i 's/^`define FNX4_L .*//' $R2/$S/rtl/fnx4_sizes.vh;;
    corsia-fissa) sed -i 's/int LANE = `FNX4_LANE/int LANE = 0/' $R2/$TOP;; corsia-vuota) sed -i 's/^`define FNX4_LANE .*//' $R2/$S/rtl/fnx4_sizes.vh;;
    cassetta-fissa) sed -i 's/ram_style = CAS_STYLE/ram_style = "block"/' $R2/lab/rtl-fpga/core-v4/rtl/fnx4_core.sv;; taglia) sed -i 's/^`define FNX4_W .*//' $R2/$S/rtl/fnx4_sizes.vh;;
    senza-passaggio) : > $R2/$S/rtl/fnxk_crossing.sv;; passaggio-commento) sed -i 's,^  fnxk_crossing #,  // &,' $R2/$TOP;; senza-generatore) sed -i 's,^  fnxk_clock #,  // &,' $R2/$TOP;;
    modello) cat $X/cl-v4-clock/bench/netlist_stubs.sv >> $R2/$S/rtl/fnxk_clock.sv;; top-250) sed -i 's/.MULT(`FNXK_MULT)/.MULT(10.0)/' $R2/$TOP;;
    clock-vuoto) sed -i 's/^`define FNXK_DIV .*//' $R2/$S/rtl/fnxk_clock_cfg.vh;; make_clock) sed -i 's/^create_generated_clock/# &/' $R2/$S/aws/make_clock.py;; esac
  pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(AWS_REGION=eu-south-1 HOME=$T/home PATH=$T/bin:$PATH FNX_SHA=locale FNX_LOCALE=$R2 bash $QUI/lancia.sh 2>&1); rc=$?
  if [ $c = giusto ]; then controlla "$O" "lo scambio vero c'è, l'anello no, e i core hanno il loro clock" circuito-$c; controlla "$O" "clock of the cores: 187.5 MHz, crossing 1" circuito-$c; controlla "$O" "CORSA PARTITA" circuito-$c
  else controlla "$O" "non accendo niente" circuito-$c; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] || { echo "ERRATO (circuito-$c): codice $rc, o chiamato aws"; ok=0; }; fi
done
# caso 16c: la taglia. Manca una misura, o è scritta male, o non può esistere: si ferma prima di scaricare e di chiamare AWS. Quelle al limite partono
taglia() { # $1 = quello che deve dire, $2... = le misure cambiate
  local detto=$1; shift; pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(corri env "$@" bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "$detto" "taglia $*"
  case "$detto" in taglia:*) controlla "$O" "CORSA PARTITA" "taglia $*";;
    *) controlla "$O" "non accendo niente" "taglia $*"; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] && ! grep -q "== 1" <<<"$O" || { echo "ERRATO (taglia $*): codice $rc, o andato avanti"; ok=0; };; esac; }
for v in FNX_CORE_X FNX_CORE_Y FNX_PAROLE FNX_MASCHERA FNX_MHZ FNX_CODA FNX_CASSETTA FNX_STADI FNX_CORSIA; do taglia "manca $v (" -u $v; taglia "manca $v (" $v=; done
for v in 0 -4 08 4.0 4x '4 2' "'4'" '$(id)'; do for k in FNX_CORE_X FNX_CORE_Y FNX_PAROLE; do taglia "$k=$v: ci vuole un numero" "$k=$v"; done; done
for v in 41 0x41 "2048'h" "2048'h4G" "2048'hAB" "2048'b01" "2048'h41;" "2048'h$(printf 'f%.0s' $(seq 513))"; do taglia "ci vuole 2048'h e poi" "FNX_MASCHERA=$v"; done
for v in 0 128 255 1024 0256 '256 ' '256;' lut '$(id)'; do taglia "FNX_CODA=$v: ci vuole 256 o 512" "FNX_CODA=$v"; done
for v in LUT distributed block '"block"' 'lut ' 256 '$(id)'; do taglia "FNX_CASSETTA=$v: ci vuole lut o bram" "FNX_CASSETTA=$v"; done
for v in 0 2 15 05 5.0 -5 50 '5 ' '5;' cinque '$(id)'; do taglia "FNX_STADI=$v: ci vuole un numero da 3 a 14" "FNX_STADI=$v"; done
for v in 3 9 10 14; do taglia "taglia: 4 x 2 core" FNX_STADI=$v FNX_CORSIA=0; controlla "$O" "cassetta in lut; $v stadi; senza corsia;" "stadi $v"; done
for v in 2 01 si '1 ' '1;' true '$(id)'; do taglia "FNX_CORSIA=$v: ci vuole 0 o 1" "FNX_CORSIA=$v"; done
for v in 3 4; do taglia "$v stadi: con la corsia ce ne vogliono almeno 5" FNX_STADI=$v; done; taglia "64 x 32 core: con la corsia al massimo 2047" FNX_CORE_X=64 FNX_CORE_Y=32
taglia "taglia: 4 x 2 core, 2 con la memoria di 32768 parole; 20 URAM, circa 133.5 Block RAM (8 %) e 82820 LUT (8 %)"; controlla "$O" "5 stadi; con la corsia;" corsia
taglia "taglia: 4 x 2 core, 2 con la memoria di 32768 parole; 12 URAM, circa 133.5 Block RAM (8 %) e 53880 LUT (5 %)" FNX_CORSIA=0
taglia "servono 808 URAM" FNX_CORSIA=1 FNX_CORE_X=14 FNX_CORE_Y=23 "FNX_MASCHERA=2048'h7$(printf 'f%.0s' $(seq 59))"
for v in si true 2 01 ' 1' '$(id)'; do taglia "FNX_MMCM_CASCADE=$v: ci vuole 1" "FNX_MMCM_CASCADE=$v"; done
for v in 0 20 0200 200.0 187.55 200MHz 2e2 -200 '$(id)' 'off'; do taglia "FNX_MHZ=$v: ci vuole un numero" "FNX_MHZ=$v"; done
taglia "la maschera nomina il core 8, ma i core sono 8" "FNX_MASCHERA=2048'h141"; taglia "a nessun core" "FNX_MASCHERA=2048'h0"
taglia "256 x 2 core: al massimo 255 per lato" FNX_CORE_X=256; taglia "2 x 256 core" FNX_CORE_X=2 FNX_CORE_Y=256; taglia "46 x 45 core" FNX_CORE_X=46 FNX_CORE_Y=45
for v in 512 3000 65536; do taglia "$v parole per core: ci vuole una potenza di 2" FNX_PAROLE=$v; done
M239="2048'h7$(printf 'f%.0s' $(seq 59))"        # 239 core con la memoria
taglia "servono 801 URAM" FNX_CORSIA=0 FNX_CORE_X=17 FNX_CORE_Y=19 "FNX_MASCHERA=$M239"
taglia "taglia: 14 x 23 core, 239 con la memoria di 32768 parole; 800 URAM" FNX_CORSIA=0 FNX_CORE_X=14 FNX_CORE_Y=23 "FNX_MASCHERA=$M239"
# lo spazio segue la forma dei core: l'ultima taglia che passa e la prima che non passa, con ognuna
F="FNX_CORSIA=0 FNX_PAROLE=1024 FNX_MASCHERA=2048'h4"
taglia "servono circa 1645 Block RAM, e per noi il chip ne ha 1644: con la cassetta in bram al massimo 342 core" $F FNX_CORE_X=7 FNX_CORE_Y=49 FNX_CASSETTA=bram; taglia "servono circa 1901.5 Block RAM" $F FNX_CORE_X=20 FNX_CORE_Y=20 FNX_CASSETTA=bram
taglia "taglia: 18 x 19 core, 1 con la memoria di 1024 parole; 343 URAM, circa 1640.5 Block RAM (100 %) e 874320 LUT (85 %); coda degli invii 512, cassetta in bram" $F FNX_CORE_X=18 FNX_CORE_Y=19 FNX_CODA=512 FNX_CASSETTA=bram
taglia "servono circa 1645.5 Block RAM, e per noi il chip ne ha 1644: con la cassetta in lut al massimo 385 core" $F FNX_CORE_X=2 FNX_CORE_Y=193
# con la cassetta nelle LUT finiscono prima le LUT delle Block RAM, e con la corsia ancora prima
taglia "servono circa 1035240 LUT, e per noi il chip ne ha 1034432" $F FNX_CORE_X=6 FNX_CORE_Y=64
taglia "taglia: 2 x 191 core, 1 con la memoria di 1024 parole; 383 URAM, circa 1629.5 Block RAM (99 %) e 1030020 LUT (100 %); coda degli invii 256, cassetta in lut" $F FNX_CORE_X=2 FNX_CORE_Y=191
taglia "servono circa 1035350 LUT, e per noi il chip ne ha 1034432" $F FNX_CORSIA=1 FNX_CORE_X=5 FNX_CORE_Y=67 FNX_CODA=512
taglia "taglia: 2 x 167 core, 1 con la memoria di 1024 parole; 343 URAM, circa 1437.5 Block RAM (87 %) e 1032440 LUT (100 %); coda degli invii 512, cassetta in lut" $F FNX_CORSIA=1 FNX_CORE_X=2 FNX_CORE_Y=167 FNX_CODA=512
taglia "taglia: 4 x 2 core, 8 con la memoria di 32768 parole; 32 URAM" "FNX_MASCHERA=2048'hff"
# caso 16d: la frequenza che il generatore non sa fare: si ferma dopo aver scaricato make_clock.py e prima di chiamare AWS
for v in 169.9 250.1 300 211.3; do pulisci; printf 'FNX|INIZIO|x\n' > $T/console; O=$(corri env FNX_MHZ=$v bash $QUI/lancia.sh 2>&1); rc=$?
  controlla "$O" "il generatore del clock non sa fare $v MHz" "frequenza $v"; [ $rc = 1 ] && [ ! -s $T/chiamate.log ] || { echo "ERRATO (frequenza $v): codice $rc, o chiamato aws"; ok=0; }; done
for v in 170 225 250; do taglia "taglia: 4 x 2 core" FNX_MHZ=$v; controlla "$O" "clock of the cores: $v MHz, crossing 1" "frequenza $v"; done
# e arriva allo user-data come è stata scritta
for v in '' 0 1; do O=$(HOME=$T/home FNX_SHA=locale FNX_LOCALE=$RADICE FNX_SOLO_USERDATA=1 FNX_MMCM_CASCADE=$v FNX_CARTELLA=$T bash $QUI/lancia.sh 2>&1)
grep -qxF "export FNX_CORE_X=4 FNX_CORE_Y=2 FNX_PAROLE=32768 FNX_MASCHERA=\"2048'h41\" FNX_MHZ=187.5 FNX_CODA=256 FNX_CASSETTA=lut FNX_STADI=5 FNX_CORSIA=1 FNX_MMCM_CASCADE=${v:-0}" "$(sed -n 's/^solo user-data: //p' <<<"$O")" || { echo "MANCA: la taglia o la frequenza nello user-data (cascata <$v>)"; ok=0; }
  c=spento; [ "$v" = 1 ] && c=acceso; controlla "$O" "cassetta in lut; 5 stadi; con la corsia; FNX_MMCM_CASCADE $c" "cascata <$v>"; done
# caso 17: raccogli.sh con la macchina già cancellata: --latest non dà più niente, la console salvata sì -> riassunto
pulisci; echo terminated > $T/stato; echo None > $T/console_latest
printf 'FNX|INIZIO|x\nFNX|sim|esito=PASS\nFNX|FINE|700min|sim=PASS|build=codice_0|righe=3|errori=0\n' > $T/console_salvata
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "già terminata" cancellata; controlla "$O" "FNX|sim|esito=PASS" cancellata
controlla "$O" "righe FNX arrivate 3 di 3: complete" cancellata
grep -q 'get-console-output --instance-id i-0finto --output' $T/chiamate.log || { echo "MANCA (cancellata): console senza --latest"; ok=0; }
# ... e nemmeno la console salvata: lo dice, senza errori falsi
rm -f $T/home/fnx-v4-*/console-*.txt; echo None > $T/console_salvata
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "le righe della corsa sono perse" persa
grep -q "CONTROLLO:" <<<"$O" && { echo "ERRATO (persa): riga di controllo con la console assente"; ok=0; }
rm -f $T/console_latest $T/console_salvata
# caso 18: non finita, oltre l'ora limite -> dice di rilanciarlo subito
pulisci; echo running > $T/stato; date -u -d '-1070 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|build_inizio|300min|massimo 960min\nFNX|build_avanzamento|900min|fnx_cl_f2.fnx.post_place.dcp\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "oltre l'ora limite: rilancia subito questo comando" limite
controlla "$O" "FNX|build_avanzamento|900min|fnx_cl_f2.fnx.post_place.dcp" limite
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (limite): terminata"; ok=0; }
# caso 19: non finita, prima dell'ora limite -> dice fra quanto è l'ora limite
date -u -d '-600 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; O=$(corri bash $QUI/raccogli.sh 2>&1)
controlla "$O" "Rilancia questo comando il " prima-limite; controlla "$O" "export FNX_SHA=${FNX_SHA:-}; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/${FNX_SHA:-}/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh | bash" comando-raccolta-2
# caso 20: macchina che AWS non conosce più (terminata da tempo): vale come terminata, l'allarme si cancella
pulisci; touch $T/sparita $T/allarme; printf 'FNX|INIZIO|x\nFNX|FINE|700min|sim=PASS|build=codice_0|righe=2|errori=0\n' > $T/console_salvata
echo None > $T/console_latest; mkdir -p $T/home/fnx-v4-1; echo i-0finto > $T/home/fnx-v4-1/istanza.txt
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "già terminata" sparita; controlla "$O" "allarme fnx-v4-i-0finto cancellato" sparita
controlla "$O" "allarmi della corsa rimasti: 0" sparita; grep -q "STATO NON LETTO" <<<"$O" && { echo "ERRATO (sparita): stato non letto"; ok=0; }
grep -q "InvalidInstanceID" <<<"$O" && { echo "ERRATO (sparita): errore di AWS nel riassunto"; ok=0; }
rm -f $T/sparita
# caso 21: il CLI scrive un avviso su stderr anche quando riesce -> lo stato resta running, la build a metà non si tocca
pulisci; touch $T/avviso; echo running > $T/stato; date -u -d '-300 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|build_inizio|60min|massimo 960min\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA (accesa da 300 min)" avviso
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (avviso): terminata una corsa a metà"; ok=0; }
# caso 22: avviso su stderr anche da run-instances -> il nome della macchina resta pulito
pulisci; touch $T/avviso; rm -f $T/stato $T/lancio; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "macchina: i-0finto  (cartella" avviso-lancio
[ "$(cat $T/home/fnx-v4-*/istanza.txt 2>/dev/null)" = i-0finto ] || { echo "ERRATO (avviso-lancio): istanza.txt '$(cat $T/home/fnx-v4-*/istanza.txt 2>/dev/null)'"; ok=0; }
# caso 23: console salvata da un raccogli.sh di prima (corsa a metà), poi la macchina sparisce e AWS non dà più la
# console -> dice che le righe dopo sono perse, non che la corsa non è arrivata alla fine
pulisci; echo running > $T/stato; date -u -d '-600 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|sim|esito=PASS\nFNX|build_inizio|200min|massimo 960min\n' > $T/console
mkdir -p $T/home/fnx-v4-1; echo i-0finto > $T/home/fnx-v4-1/istanza.txt; O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" vecchia
touch $T/sparita; echo None > $T/console_latest; echo None > $T/console_salvata; O=$(corri bash $QUI/raccogli.sh 2>&1)
controlla "$O" "ATTENZIONE: AWS non dà più la console: sotto ci sono solo le righe salvate da un raccogli.sh di prima" vecchia
controlla "$O" "CONTROLLO: console vecchia e parziale" vecchia; controlla "$O" "FNX|build_inizio|200min" vecchia
grep -q "non è arrivata alla fine" <<<"$O" && { echo "ERRATO (vecchia): dice che la corsa non è arrivata alla fine"; ok=0; }
rm -f $T/sparita $T/console_latest $T/console_salvata $T/avviso
# caso 24: corsa viva da 300 min, console salvata da un raccogli.sh di prima; poi --latest fallisce e senza --latest
# AWS dà la console dell'accensione (senza righe FNX) -> non la sostituisce e non termina la corsa
pulisci; echo running > $T/stato; date -u -d '-300 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|build_inizio|60min|massimo 960min\n' > $T/console
mkdir -p $T/home/fnx-v4-1; echo i-0finto > $T/home/fnx-v4-1/istanza.txt; O=$(corri bash $QUI/raccogli.sh 2>&1)
touch $T/latest_fallisce; printf '[    0.000000] Linux version 4.18\ncloud-init avvio\n' > $T/console_salvata
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA (accesa da 300 min)" accensione
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (accensione): terminata una corsa viva"; ok=0; }
grep -q 'FNX|INIZIO' $T/home/fnx-v4-1/console-i-0finto.txt || { echo "ERRATO (accensione): console salvata sostituita"; ok=0; }
# caso 25: dopo ore FNX|INIZIO è uscito dagli ultimi 64 KB ma restano altre righe FNX -> non è "mai partita"
pulisci; echo running > $T/stato; date -u -d '-300 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf 'kernel: x\nFNX|build_avanzamento|500min|fnx_cl_f2.fnx.post_place.dcp\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" uscita-inizio
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (uscita-inizio): terminata una corsa viva"; ok=0; }
rm -f $T/console_salvata $T/latest_fallisce
# caso 26: console oltre i 64 KB: un raccogli.sh di prima ha salvato 4 righe; poi la macchina è terminata, --latest non
# risponde e senza --latest restano solo le ultime 3, con FNX|FINE -> la tiene, dice quante mancano e dove sono le altre
pulisci; echo running > $T/stato; date -u -d '-600 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|sim|esito=PASS\nFNX|build_inizio|200min|massimo 960min\nFNX|build_avanzamento|500min|x\n' > $T/console
mkdir -p $T/home/fnx-v4-1; echo i-0finto > $T/home/fnx-v4-1/istanza.txt; O=$(corri bash $QUI/raccogli.sh 2>&1)
echo terminated > $T/stato; touch $T/latest_fallisce
printf 'FNX|build_avanzamento|500min|x\nFNX|build|codice_0\nFNX|FINE|700min|sim=PASS|build=codice_0|righe=6|errori=0\n' > $T/console_salvata
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "FNX|FINE|700min" troncata
controlla "$O" "righe FNX arrivate 3 di 6: MANCANO RIGHE" troncata; controlla "$O" "ne ha salvate 4 in" troncata
grep -q "AWS non dà più la console" <<<"$O" && { echo "ERRATO (troncata): dice che la console non c'è"; ok=0; }
rm -f $T/console_salvata $T/latest_fallisce
[ $ok = 1 ] && echo "TEST AWS FINTO: OK" || { echo "TEST AWS FINTO: FALLITO"; echo "$O" | tail -20; exit 1; }
rm -rf $T
