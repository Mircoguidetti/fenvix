#!/bin/bash
# Turns on ONE f2.6xlarge for a long run (up to 20 hours), with the brakes of limits.sh. In AWS CloudShell, by Mirco. It spends: at most the
# amount it prints.
#   export FNX_SHA=<commit> FNX_PAYLOAD=<script in the repo> FNX_AGFI=agfi-... FNX_SPENDO=si;  curl -fsSL .../launch.sh | bash
# FNX_PAYLOAD: path from the root of the repo; on_machine.sh says what it must do. FNX_FILES: other files it needs, separated by spaces.
# FNX_AGFI: our FPGA image (make_afi.sh prints it); without it the payload loads what it wants.
# storage.sh create comes first: the machine has no doors open, its results go to that bucket.
# Creates only: the machine, its disk (both go away when it turns itself off), the alarm fnx-f2x-<machine> (collect.sh deletes it) and, if it is
# missing, the service role AWSServiceRoleForCloudWatchEvents, which AWS wants for alarms that terminate machines (free, it stays).
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
load() { T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; P=lab/rtl-fpga/f2-exchange-prep/aws
  fetch $P/common.sh && . "$T/common.sh" && fetch $P/limits.sh || { echo "ERRORE: file non scaricati: rilancia lo stesso comando"; exit 1; }; }
fetch() { curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$1" -o "$T/$(basename "$1")"; }
AMI=ami-00a9175da40155cbe      # FPGA Developer AMI 1.19.5, Rocky 8.10 (the one of the other runs)
TYPE=f2.6xlarge; DISK_GB=300

user_data() {
  local prints="" f h
  for f in $FILES; do prints+="$(sha256sum "$T/$(basename "$f")" | cut -c1-64) $f;"; done
  h=$(sha256sum "$T/on_machine.sh" | cut -c1-64)
  cat > "$T/user-data.sh" <<END
#!/bin/bash
# Long run on one F2: user data made by launch.sh (root). First the two brakes, then on_machine.sh at the commit, if its sha256 is right.
export CAP_MIN=$CAP_MIN FNX_SHA=$FNX_SHA FNX_T0=\$(date +%s) FNX_BUCKET=$BUCKET FNX_RUN=$RUN FNX_AGFI=${FNX_AGFI:-} FNX_PAYLOAD=$FNX_PAYLOAD
export FNX_PRINTS="$prints"
shutdown -h +$CAP_MIN "f2 exchange: cap"
nohup bash -c "sleep \${FNX_BRAKE_S:-$((CAP_MIN * 60))}; poweroff -f" >/dev/null 2>&1 &
D=\${FNX_DIR:-/root/fnx}; mkdir -p \$D; cd \$D
CON=\${FNX_CON:-/dev/ttyS0}; [ -w \$CON ] || CON=/dev/console
timeout -k 5 300 curl -fsSL --retry 5 -m 60 $RAW/on_machine.sh -o on_machine.sh
[ "\$(sha256sum on_machine.sh 2>/dev/null | cut -c1-64)" = $h ] && exec bash on_machine.sh
echo "FNX|START|\$(date -u +%FT%TZ)|user-data" >> \$CON
echo "FNX|END|ERRORE on_machine.sh mancante o diverso dal commit|non salvato" >> \$CON
shutdown -h +5
END
  [ "$(wc -c < "$T/user-data.sh")" -lt 16000 ] || die "user-data oltre 16 KB: troppi file in FNX_FILES"
}

service_role() {                                                              # an alarm that terminates a machine needs it
  ask iam get-role --role-name AWSServiceRoleForCloudWatchEvents && return
  if OUT=$(aws iam create-service-linked-role --aws-service-name events.amazonaws.com 2>&1); then echo "ruolo di servizio per l'allarme: creato (gratis)"
  else grep -q 'has been taken' <<<"$OUT" || die "ruolo di servizio per l'allarme non creato ($OUT): senza il freno esterno non accendo"; fi
}

turn_on() {                                                                   # ID: the machine
  local root gb name vpc zones z sub out i found
  must ec2 describe-images --image-ids $AMI --query 'Images[0].[Name,RootDeviceName]' --output text; IFS=$'\t' read -r name root <<<"$OUT"
  case "$name" in *[Ff][Pp][Gg][Aa]*[Dd]ev*) ;; *) die "immagine del disco inattesa: $name";; esac
  must ec2 describe-images --image-ids $AMI --query "Images[0].BlockDeviceMappings[?DeviceName=='$root'].Ebs.VolumeSize | [0]" --output text; gb=$OUT
  [[ "$gb" =~ ^[0-9]+$ ]] && [ "$gb" -le $DISK_GB ] || die "disco dell'immagine di $gb GB: il conto è fatto con $DISK_GB"
  must ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text; vpc=$OUT
  [ "$vpc" != None ] || die "nessuna rete predefinita (VPC) in us-east-1"
  must ec2 describe-instance-type-offerings --location-type availability-zone --filters Name=instance-type,Values=$TYPE --query 'InstanceTypeOfferings[].Location' --output text
  zones=$OUT; [ -n "$zones" ] && [ "$zones" != None ] || die "nessuna zona di us-east-1 offre la $TYPE"
  for z in $zones; do
    must ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" Name=default-for-az,Values=true "Name=availability-zone,Values=$z" --query 'Subnets[0].SubnetId' --output text
    sub=$OUT; [ -n "$sub" ] && [ "$sub" != None ] || { echo "  $z: nessuna sottorete predefinita, salto"; continue; }
    local args=(--image-id $AMI --instance-type $TYPE --count 1 --user-data "file://$T/user-data.sh" --subnet-id "$sub" --iam-instance-profile Name=$ROLE
      --instance-initiated-shutdown-behavior terminate --client-token "$RUN-$z"
      --block-device-mappings "[{\"DeviceName\":\"$root\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\",\"VolumeSize\":$DISK_GB}}]"
      --tag-specifications "ResourceType=instance,Tags=[{Key=$TAG,Value=$TAG_VALUE},{Key=fnx-run,Value=$RUN},{Key=fnx-bucket,Value=$BUCKET},{Key=Name,Value=fnx-f2-exchange}]"
                           "ResourceType=volume,Tags=[{Key=$TAG,Value=$TAG_VALUE}]")
    for i in 1 2 3 4 5 6; do                                                  # a profile made a moment ago is not known everywhere yet
      out=$(aws ec2 run-instances "${args[@]}" --dry-run 2>&1)
      case "$out" in *DryRunOperation*) break;; *"Invalid IAM Instance Profile"*) [ $i -lt 6 ] && { echo "  profilo $ROLE non ancora pronto, aspetto"; sleep "$WAIT_S"; continue; };; esac
      case "$out" in *OptInRequired*) die "manca l'abbonamento Marketplace all'immagine FPGA Developer";; *) die "prova a secco: $out";; esac
    done
    for i in 1 2 3 4; do                                                      # a lost answer: the same token gives back the same machine, never a second one
      out=$(aws ec2 run-instances "${args[@]}" --query 'Instances[0].InstanceId' --output text 2>"$T/err")
      [[ "$out" =~ ^i-[0-9a-f]+$ ]] && { ID=$out; echo "  $z: accesa"; return; }
      out="$out $(cat "$T/err")"
      case "$out" in *InsufficientInstanceCapacity*|*Unsupported*|*VcpuLimitExceeded*) break;; esac
      echo "  $z: AWS non ha risposto bene, richiedo la stessa macchina"; sleep "$WAIT_S"
    done
    case "$out" in
      *InsufficientInstanceCapacity*|*Unsupported*) echo "  $z: nessun posto, provo la zona seguente"; continue;;
      *VcpuLimitExceeded*) die "la quota delle macchine F non basta per una $TYPE (servono 24 vCPU)";;
    esac
    # any other answer: the machine may be on all the same, and a new one is not in the lists at once
    for i in 1 2 3 4; do
      found=$(ours 2>/dev/null; echo "$OUT")                                  # no answer here is not the end: the warning below must come out
      [ -z "$found" ] || { ID=$(head -1 <<<"$found"); echo "  $z: AWS ha risposto con un errore, ma la macchina c'è"; return; }
      sleep "$WAIT_S"
    done
    die "accensione: $out
LA MACCHINA POTREBBE ESSERE ACCESA LO STESSO, senza l'allarme. Fra 5 minuti, e di nuovo fra 30, controlla con questo comando (se c'è, le rimette l'allarme):
$(again collect.sh)"
  done
  die "nessuna zona ha posto per una $TYPE adesso: riprova più tardi (non si è speso niente)"
}
ours() { must ec2 describe-instances --filters Name=tag:$TAG,Values=$TAG_VALUE Name=instance-state-name,Values=pending,running,stopping,stopped --query 'Reservations[].Instances[].[InstanceId]' --output text
  OUT=$(grep '^i-' <<<"$OUT" || true); }

main() {
  load; read_limits "$T/limits.sh"
  local f; FNX_PAYLOAD=${FNX_PAYLOAD:-}; FNX_PAYLOAD=${FNX_PAYLOAD#./}
  [ -n "$FNX_PAYLOAD" ] || die "manca il programma da lanciare: export FNX_PAYLOAD=<percorso nel repository>"
  [[ "${FNX_AGFI:-agfi-0}" =~ ^agfi-[0-9a-f]+$ ]] || die "FNX_AGFI vuole un nome che comincia con agfi- (non afi-)"
  FILES="$P/limits.sh $P/save_dcp.sh $FNX_PAYLOAD ${FNX_FILES:-}"
  [[ "$FILES" =~ ^[A-Za-z0-9_./\ -]+$ ]] && [[ "$FILES" != *..* ]] || die "nomi di file non ammessi in FNX_PAYLOAD o FNX_FILES"
  [ -z "$(for f in $FILES; do basename "$f"; done | sort | uniq -d)" ] || die "due file con lo stesso nome in FNX_PAYLOAD o FNX_FILES"
  for f in $FILES $P/on_machine.sh $P/cost.awk; do fetch "$f" || die "il file $f non c'è al commit $FNX_SHA"; done
  awk -F= -f "$T/cost.awk" "$T/limits.sh"
  [ "${FNX_SPENDO:-}" = si ] || die "questo comando accende una macchina a pagamento, con i costi scritti qui sopra. Se va bene: export FNX_SPENDO=si, e rilancia."
  ours; [ -z "$OUT" ] || die "c'è già una nostra macchina ($(tr '\n' ' ' <<<"$OUT")). Prima:
$(again collect.sh)"
  find_bucket; [ -n "$BUCKET" ] || die "nessun deposito per i risultati: prima storage.sh create"
  ask iam get-instance-profile --instance-profile-name $ROLE --query 'InstanceProfile.Roles[].RoleName | [0]' --output text && [ "$OUT" = $ROLE ] || die "manca il profilo $ROLE: prima storage.sh create"
  RUN=$(date -u +%Y%m%d-%H%M%S)-$(head -c 2 /dev/urandom | od -An -tx1 | tr -d ' \n')
  service_role; user_data
  echo "== accendo una $TYPE (corsa $RUN)"
  turn_on
  echo "macchina: $ID"
  echo "Se questa pagina si chiude la corsa va avanti da sola. Si controlla e si raccoglie sempre con:"; again collect.sh
  if ! make_alarm "$ID"; then
    echo "ERRORE: allarme non creato: spengo la macchina (senza il freno esterno non si parte)"
    terminate "$ID" && die "macchina terminata, corsa non partita" || die "terminazione NON confermata. Subito: $(again collect.sh)"
  fi
  echo "allarme $ALARM_PREFIX$ID: la termina da fuori circa $CAP_MIN min dopo l'accensione"
  local i
  echo "== attendo la partenza (al più $START_MAX_MIN min)"
  for i in $(seq 1 $((START_MAX_MIN * 2))); do
    sleep "$WAIT_S"; signs "$ID" "$RUN" "$BUCKET"
    if grep -q '^FNX|END|' <<<"$SAID"; then echo "$SAID"; die "la corsa si è fermata subito. Adesso:
$(again collect.sh)"; fi
    if [ $STARTED = yes ]; then
      echo "== CORSA PARTITA. Finisce al più tardi il $(italian_time $(($(date +%s) + CAP_MIN * 60))) (ora italiana) e la macchina si cancella da sola."
      echo "I risultati restano nel deposito $BUCKET finché non lanci il comando qui sopra."; exit 0
    fi
  done
  [ $KNOWN = yes ] || die "AWS non risponde: non so se la corsa è partita. La macchina resta accesa, con l'allarme. Fra qualche minuto:
$(again collect.sh)"
  echo "ERRORE: la corsa non è partita in $START_MAX_MIN min: termino la macchina"
  terminate "$ID" && die "macchina terminata" || die "terminazione NON confermata. Subito: $(again collect.sh)"
}
main "$@"
