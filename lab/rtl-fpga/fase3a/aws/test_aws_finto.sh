#!/bin/bash
# Prova su questa macchina (gratis) delle parti AWS di lancia.sh e raccogli.sh con un `aws` finto (nessuna chiamata
# vera). Copia di lab/rtl-fpga/vivado-licenza/test_aws_finto.sh con i casi della fase 3a: zone senza posto, quota F,
# soglie lette da tetto.sh, riga di controllo delle righe FNX.
# Uso: bash test_aws_finto.sh
set -uo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); RADICE=$(cd "$QUI/../../../.." && pwd)
T=$(mktemp -d); mkdir -p $T/bin $T/home; ok=1
printf '#!/bin/sh\nexit 0\n' > $T/bin/sleep; chmod +x $T/bin/sleep
cat > $T/bin/aws <<EOS
#!/bin/bash
echo "\$*" >> $T/chiamate.log
[ "\${AWS_REGION:-}" = us-east-1 ] || { echo "aws finto: regione \${AWS_REGION:-vuota}" >&2; exit 1; }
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
  *get-console-output*) cat $T/console;;
  *describe-instances*--instance-ids*State*) [ -f $T/stato_errore ] && exit 255; cat $T/stato;;
  *"Instances[0].LaunchTime"*) cat $T/lancio 2>/dev/null || date -u +%Y-%m-%dT%H:%M:%SZ;;
  *describe-instances*--instance-ids*) printf 'f2.6xlarge\t2026-12-21T09:00:00Z\n';;
  *describe-instances*length*) [ "\$(cat $T/stato 2>/dev/null)" = running ] && echo 1 || echo 0;;
  *describe-instances*) cat $T/stato >/dev/null 2>&1 && echo i-0finto;;
  *terminate-instances*) [ -f $T/termina_fallisce ] && { echo "An error occurred (RequestLimitExceeded)" >&2; exit 254; }
     echo terminated > $T/stato; echo shutting-down;;
  *"wait instance-terminated"*) exit 0;;
  *describe-volumes*) echo 0;;
  *) echo "aws finto: comando inatteso \$*" >&2; exit 1;;
esac
EOS
chmod +x $T/bin/aws
corri() { AWS_REGION=eu-south-1 HOME=$T/home PATH=$T/bin:$PATH FNX_SHA=locale FNX_LOCALE=$RADICE "$@"; }
controlla() { grep -qF -- "$2" <<<"$1" || { echo "MANCA ($3): $2"; ok=0; }; }
# caso 1: abbonamento mancante -> si ferma prima di accendere
touch $T/senza_abbonamento; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "manca l'abbonamento Marketplace" abbonamento
grep -q "run-instances.*--image-id" $T/chiamate.log && ! grep -q -- "--dry-run" <(grep run-instances $T/chiamate.log | tail -1) && { echo "ERRATO: acceso senza abbonamento"; ok=0; }
rm -f $T/senza_abbonamento $T/chiamate.log; rm -rf $T/home/*
# caso 2: lancio normale
printf 'boot\nFNX|INIZIO|2026-12-21T09:01:00Z|f2.6xlarge\n' > $T/console
O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "PROVA PARTITA" lancio; controlla "$O" "immagine: FPGA Developer AMI 1.19.5 (Rocky Linux 8.10)  disco: /dev/sda1 120 GB" lancio
grep -q 'instance-type f2.6xlarge' $T/chiamate.log || { echo "MANCA: f2.6xlarge"; ok=0; }
grep -q 'Key=fnx-prova,Value=fase3a' $T/chiamate.log || { echo "MANCA: etichetta fase3a"; ok=0; }
grep -q 'put-metric-alarm --alarm-name fnx-fase3a-i-0finto .*--evaluation-periods 24 --datapoints-to-alarm 24 .*--treat-missing-data notBreaching --alarm-actions arn:aws:automate:us-east-1:ec2:terminate' $T/chiamate.log \
  || { echo "MANCA: allarme che termina dopo 24 x 5 min"; ok=0; }
controlla "$O" "allarme fnx-fase3a-i-0finto: termina la macchina dopo circa 120 min" allarme
grep -q 'instance-initiated-shutdown-behavior terminate' $T/chiamate.log || { echo "MANCA: terminate allo spegnimento"; ok=0; }
grep -q '"DeleteOnTermination":true' $T/chiamate.log || { echo "MANCA: DeleteOnTermination"; ok=0; }
# caso 3: raccogli mentre la prova gira -> non termina
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" in-corso
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO: terminata prima della fine"; ok=0; }
# caso 4: prova finita -> riassunto, terminazione, controllo finale
printf 'FNX|INIZIO|x\nFNX|M1|beat=1|p50=300\nFNX|FINE|30min|pcim=si|righe=3|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "FNX|M1|beat=1|p50=300" fine
controlla "$O" "CONTROLLO: righe FNX arrivate 3 di 3: complete" fine
controlla "$O" "terminata" fine; controlla "$O" "macchine della prova non terminate: 0" fine; controlla "$O" "dischi della prova rimasti: 0" fine
controlla "$O" "allarme fnx-fase3a-i-0finto cancellato" fine; controlla "$O" "allarmi della prova rimasti: 0" fine
mkdir -p $T/tmpd; TMPDIR=$T/tmpd corri bash $QUI/raccogli.sh >/dev/null 2>&1
[ -z "$(ls -A $T/tmpd)" ] || { echo "ERRATO: raccogli.sh lascia file temporanei: $(ls $T/tmpd)"; ok=0; }
# caso 5: macchina già terminata da sola -> legge comunque la console, non la ritermina
: > $T/chiamate.log; O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "già terminata" terminata; controlla "$O" "FNX|FINE|30min" terminata
# caso 5b: console troncata (righe=5 ma ne arrivano 3) -> lo dice
printf 'FNX|INIZIO|x\nFNX|M1|beat=1\nFNX|FINE|30min|pcim=si|righe=5|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "righe FNX arrivate 3 di 5: MANCANO RIGHE" troncata
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO: ritermina"; ok=0; }
# caso 6: disco oltre 300 GB -> si ferma prima di accendere
pulisci() { rm -rf $T/home/* $T/stato $T/lancio $T/gb $T/termina_fallisce $T/nome $T/senza_vpc $T/stato_errore $T/a_piena $T/b_piena $T/quota $T/senza_zone $T/senza_ruolo $T/ruolo_rifiutato $T/allarme_rifiutato $T/allarme $T/ruolo_preso; : > $T/chiamate.log; }
# caso 6d: ruolo dell'allarme mancante -> lo crea; rifiutato -> si ferma prima di accendere
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; touch $T/senza_ruolo; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "ruolo per l'allarme: creato" ruolo
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; touch $T/senza_ruolo $T/ruolo_preso; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "ruolo per l'allarme: c'è (già creato)" ruolo-preso
controlla "$O" "PROVA PARTITA" ruolo-preso
pulisci; touch $T/senza_ruolo $T/ruolo_rifiutato; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "senza il freno esterno non accendo" ruolo-no
grep -q 'run-instances.*subnet' <(grep -v dry-run $T/chiamate.log) && { echo "ERRATO (ruolo-no): accesa"; ok=0; }
# caso 6e: allarme rifiutato dopo l'accensione -> termina la macchina ed esce con 1
pulisci; touch $T/allarme_rifiutato; O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "allarme non creato: termino la macchina" allarme-no
[ $rc = 1 ] && grep -q terminate-instances $T/chiamate.log || { echo "ERRATO (allarme-no): codice $rc o macchina non terminata"; ok=0; }
# caso 6a: la prima zona non ha posto -> accende nella seconda; tutte piene -> si ferma senza spendere; quota -> si ferma
pulisci; printf 'FNX|INIZIO|x\n' > $T/console; touch $T/a_piena; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "us-east-1a: nessun posto" zona
controlla "$O" "us-east-1b: accesa" zona; controlla "$O" "PROVA PARTITA" zona
pulisci; touch $T/a_piena $T/b_piena; O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "nessuna zona ha posto" piene; [ $rc = 1 ] || { echo "ERRATO (piene): codice $rc"; ok=0; }
pulisci; touch $T/quota; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "quota F insufficiente" quota
grep -q 'subnet-b' $T/chiamate.log && { echo "ERRATO (quota): prova un'altra zona"; ok=0; }
pulisci; touch $T/senza_zone; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "nessuna zona di us-east-1 offre" senza-zone
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (senza-zone): run-instances chiamato"; ok=0; }
# caso 6b: immagine con un nome inatteso -> si ferma; caso 6c: nessuna VPC predefinita -> si ferma
pulisci; echo "Altra immagine" > $T/nome; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "immagine inattesa" nome
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (nome): run-instances chiamato"; ok=0; }
pulisci; touch $T/senza_vpc; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "nessuna VPC predefinita" vpc
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (vpc): run-instances chiamato"; ok=0; }
pulisci; echo 400 > $T/gb; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "oltre i 300 del conto" disco
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (disco): run-instances chiamato"; ok=0; }
# caso 7: macchina della prova già accesa -> si ferma
pulisci; echo running > $T/stato; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "c'è già una macchina della prova" doppio
grep -q 'run-instances' $T/chiamate.log && { echo "ERRATO (doppio): run-instances chiamato"; ok=0; }
# caso 8: lo user-data non parte -> lancia.sh termina dopo l'attesa ed esce con 1
pulisci; printf 'boot senza righe della prova\n' > $T/console
O=$(corri bash $QUI/lancia.sh 2>&1); rc=$?; controlla "$O" "la prova non è partita in 15 min" mai-partita
[ $rc = 1 ] || { echo "ERRATO (mai-partita): codice $rc"; ok=0; }; grep -q terminate-instances $T/chiamate.log || { echo "MANCA (mai-partita): terminate"; ok=0; }
ls $T/home/fnx-3a-*/console.txt >/dev/null 2>&1 || { echo "MANCA (mai-partita): console.txt"; ok=0; }
# caso 9: come l'8 ma la terminazione fallisce -> lo dice
pulisci; touch $T/termina_fallisce; O=$(corri bash $QUI/lancia.sh 2>&1); controlla "$O" "terminazione NON riuscita" termina-fallita
# ... e l'allarme (unico freno: lo user-data non è partito) resta
[ -f $T/allarme ] && ! grep -q 'delete-alarms' $T/chiamate.log || { echo "ERRATO (termina-fallita): allarme tolto"; ok=0; }
controlla "$O" "l'allarme fnx-fase3a-i-0finto resta" termina-fallita
# caso 9b: raccogli a prova finita ma la terminazione fallisce -> allarme lasciato, lo dice
: > $T/chiamate.log; echo running > $T/stato; date -u +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|FINE|30min|pcim=si|righe=2|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "terminazione NON confermata: allarme fnx-fase3a-i-0finto lasciato" raccogli-termina-fallita
[ -f $T/allarme ] && ! grep -q 'delete-alarms' $T/chiamate.log || { echo "ERRATO (raccogli-termina-fallita): allarme tolto"; ok=0; }
controlla "$O" "allarmi della prova rimasti: 1" raccogli-termina-fallita
# caso 9c: la console ha solo FNX|FINE_MISURA (una chiamata di misura finita, la prova no) -> NON termina
rm -f $T/termina_fallisce; : > $T/chiamate.log; echo running > $T/stato; date -u -d '-25 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio
printf 'FNX|INIZIO|x\nFNX|INIZIO_MISURA|vera\nFNX|M1|beat=1|p50=300\nFNX|FINE_MISURA|errori=0\n' > $T/console
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" solo-fine-misura
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (solo-fine-misura): terminata mentre misura"; ok=0; }
printf 'boot senza righe della prova\n' > $T/console
# caso 10: raccogli con macchina accesa da 30 min e mai partita -> termina comunque
rm -f $T/termina_fallisce; echo running > $T/stato; date -u -d '-30 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "TERMINO COMUNQUE: prova mai partita" forza-inizio
grep -q terminate-instances $T/chiamate.log || { echo "MANCA (forza-inizio): terminate"; ok=0; }
# caso 10b: accesa da 5 min e non ancora partita -> NON la termina
echo running > $T/stato; date -u -d '-5 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf 'boot\n' > $T/console; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "NON ANCORA FINITA" giovane
grep -q terminate-instances $T/chiamate.log && { echo "ERRATO (giovane): terminata"; ok=0; }
# caso 10c: bordi delle soglie (da tetto.sh: avvio 15, tetto 120): 19 min senza INIZIO non forza, 21 sì;
# 134 min con INIZIO non forza, 136 sì
for c in "19 boot no" "21 boot si" "134 FNX|INIZIO|x no" "136 FNX|INIZIO|x si"; do set -- $c
  echo running > $T/stato; date -u -d "-$1 min" +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf '%s\n' "$2" > $T/console; : > $T/chiamate.log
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
# caso 11: raccogli con prova partita, non finita, accesa da 140 min -> termina comunque
echo running > $T/stato; date -u -d '-140 min' +%Y-%m-%dT%H:%M:%SZ > $T/lancio; printf 'FNX|INIZIO|x\n' > $T/console; : > $T/chiamate.log
O=$(corri bash $QUI/raccogli.sh 2>&1); controlla "$O" "TERMINO COMUNQUE: accesa da 140 min" forza-tetto
grep -q terminate-instances $T/chiamate.log || { echo "MANCA (forza-tetto): terminate"; ok=0; }
[ $ok = 1 ] && echo "TEST AWS FINTO: OK" || { echo "TEST AWS FINTO: FALLITO"; echo "$O" | tail -20; exit 1; }
rm -rf $T
