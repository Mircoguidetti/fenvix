#!/bin/bash
# Second short run on ONE f2.6xlarge with the public FPGA image of AWS: turns the machine on, with its brakes, and waits until the run has started.
# In AWS CloudShell, by Mirco, after his yes. It spends: at most the amount it prints. Without FNX_SPENDO=si it only prints it.
#   export FNX_SHA=<commit> FNX_SPENDO=si; curl -fsSL .../launch.sh | bash
# Creates only: the machine, its disk (both go away when it turns itself off), the alarm fnx-short-<machine> (collect.sh deletes it) and, if it is
# missing, the service role AWSServiceRoleForCloudWatchEvents, which AWS wants for alarms that terminate machines (free, it stays; the run of
# December 21 has already made it). No bucket, no other role, no FPGA image of ours, no keys, no open doors.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
P=lab/rtl-fpga/f2-short-run/aws
fetch() { mkdir -p "$T/$(dirname "$1")"; curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$1" -o "$T/$1"; }
AMI=ami-00a9175da40155cbe      # FPGA Developer AMI 1.19.5, Rocky 8.10 (the one of December 21)
TYPE=f2.6xlarge; DISK_GB=300

user_data() {                                                                 # the brakes first, then on_machine.sh at the commit, if its sha256 is right
  local prints="" f h
  for f in $FILES; do prints+="$(sha256sum "$T/$f" | cut -c1-64) $f;"; done
  h=$(sha256sum "$T/$P/on_machine.sh" | cut -c1-64)
  cat > "$T/user-data.sh" <<END
#!/bin/bash
export CAP_MIN=$CAP_MIN FNX_SHA=$FNX_SHA FNX_T0=\$(date +%s)
export FNX_PRINTS="$prints"
shutdown -h +$CAP_MIN "short run: cap"
nohup bash -c "sleep \${FNX_BRAKE_S:-$((CAP_MIN * 60))}; poweroff -f" >/dev/null 2>&1 &
D=\${FNX_DIR:-/root/fnx}; mkdir -p \$D; cd \$D
CON=\${FNX_CON:-/dev/ttyS0}; [ -w \$CON ] || CON=/dev/console
timeout -k 5 300 curl -fsSL --retry 5 -m 60 $RAW/$P/on_machine.sh -o on_machine.sh
[ "\$(sha256sum on_machine.sh 2>/dev/null | cut -c1-64)" = $h ] && exec bash on_machine.sh
echo "FNX|START|\$(date -u +%FT%TZ)|user-data" >> \$CON
echo "FNX|ERRORE|on_machine.sh mancante o diverso dal commit" >> \$CON
echo "FNX|END|0min|file|rows=3|errors=1|off=\$((\$(date +%s) + $((HOLD_MIN * 60))))" >> \$CON
shutdown -h +$HOLD_MIN
END
  [ "$(wc -c < "$T/user-data.sh")" -lt 16000 ] || die "user-data oltre 16 KB: troppi file in files.txt"
}

service_role() {                                                              # an alarm that terminates a machine needs it
  ask iam get-role --role-name AWSServiceRoleForCloudWatchEvents && return
  if OUT=$(aws iam create-service-linked-role --aws-service-name events.amazonaws.com 2>&1); then echo "ruolo di servizio per l'allarme: creato (gratis)"
  else grep -q 'has been taken' <<<"$OUT" || die "ruolo di servizio per l'allarme non creato ($OUT): senza il freno esterno non accendo"; fi
}

turn_on() {                                                                   # ID: the machine
  local root gb name vpc zones z sub out i
  must ec2 describe-images --image-ids $AMI --query 'Images[0].[Name,RootDeviceName]' --output text; IFS=$'\t' read -r name root <<<"$OUT"
  case "$name" in *[Ff][Pp][Gg][Aa]*[Dd]ev*) ;; *) die "immagine del disco inattesa: $name";; esac
  must ec2 describe-images --image-ids $AMI --query "Images[0].BlockDeviceMappings[?DeviceName=='$root'].Ebs.VolumeSize | [0]" --output text; gb=$OUT
  [[ "$gb" =~ ^[0-9]+$ ]] && [ "$gb" -le $DISK_GB ] || die "disco dell'immagine di $gb GB: il costo è calcolato fino a $DISK_GB"
  must ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text; vpc=$OUT
  [ "$vpc" != None ] || die "nessuna rete predefinita (VPC) in us-east-1"
  must ec2 describe-instance-type-offerings --location-type availability-zone --filters Name=instance-type,Values=$TYPE --query 'InstanceTypeOfferings[].Location' --output text
  zones=$OUT; [ -n "$zones" ] && [ "$zones" != None ] || die "nessuna zona di us-east-1 offre la $TYPE"
  for z in $zones; do
    must ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" Name=default-for-az,Values=true "Name=availability-zone,Values=$z" --query 'Subnets[0].SubnetId' --output text
    sub=$OUT; [ -n "$sub" ] && [ "$sub" != None ] || { echo "  $z: nessuna sottorete predefinita, salto"; continue; }
    local args=(--image-id $AMI --instance-type $TYPE --count 1 --user-data "file://$T/user-data.sh" --subnet-id "$sub"
      --instance-initiated-shutdown-behavior terminate --client-token "$RUN-$z"
      --block-device-mappings "[{\"DeviceName\":\"$root\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\"}}]"
      --tag-specifications "ResourceType=instance,Tags=[{Key=$TAG,Value=$TAG_VALUE},{Key=Name,Value=fnx-f2-short-run}]"
                           "ResourceType=volume,Tags=[{Key=$TAG,Value=$TAG_VALUE}]")
    out=$(aws ec2 run-instances "${args[@]}" --dry-run 2>&1)                  # does not spend
    case "$out" in *DryRunOperation*) ;; *OptInRequired*) die "manca l'abbonamento Marketplace all'immagine FPGA Developer";; *) die "prova a secco: $out";; esac
    for i in 1 2 3 4; do                                                      # a lost answer: the same token gives back the same machine, never a second one
      out=$(aws ec2 run-instances "${args[@]}" --query 'Instances[0].InstanceId' --output text 2>"$T/err")
      [[ "$out" =~ ^i-[0-9a-f]+$ ]] && { ID=$out; echo "  $z: accesa"; return; }
      out="$out $(cat "$T/err")"
      case "$out" in *InsufficientInstanceCapacity*|*Unsupported*|*VcpuLimitExceeded*) break;; esac
      echo "  $z: AWS non ha risposto bene, richiedo la stessa macchina"; sleep "$WAIT_S"
    done
    case "$out" in
      *InsufficientInstanceCapacity*|*Unsupported*) echo "  $z: nessun posto, provo la zona seguente"; continue;;
      *VcpuLimitExceeded*) die "la quota delle macchine F non basta per una $TYPE (servono 24 vCPU): c'è un'altra macchina F accesa?";;
    esac
    for i in 1 2 3 4; do                                                      # it may be on all the same, and a new one is not in the lists at once
      out+=$'\n'$(ours 2>/dev/null; echo "$OUT")
      ID=$(grep -m1 -xE 'i-[0-9a-f]+' <<<"$out") && { echo "  $z: AWS ha risposto con un errore, ma la macchina c'è"; return; }
      sleep "$WAIT_S"
    done
    die "accensione: $out
LA MACCHINA POTREBBE ESSERE ACCESA LO STESSO, senza l'allarme. Fra 5 minuti, e di nuovo fra 30, controlla con questo comando (se c'è, le rimette l'allarme):
$(again collect.sh)"
  done
  die "nessuna zona ha posto per una $TYPE adesso: riprova più tardi (non si è speso niente)"
}

main() {
  T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  fetch $P/common.sh && . "$T/$P/common.sh" && fetch $P/limits.sh && fetch $P/files.txt && fetch $P/on_machine.sh && fetch $P/cost.awk ||
    { echo "ERRORE: file non scaricati: rilancia lo stesso comando"; exit 1; }
  read_limits "$T/$P/limits.sh"; only_one launch.sh
  local f i; FILES=$(cat "$T/$P/files.txt")
  [ -n "$FILES" ] || die "files.txt vuoto"
  for f in $FILES; do fetch "$f" || die "il file $f non c'è al commit $FNX_SHA"; done
  awk -F= -f "$T/$P/cost.awk" "$T/$P/limits.sh"
  [ "${FNX_SPENDO:-}" = si ] || die "questo comando accende una macchina a pagamento, con i costi scritti qui sopra. Se va bene: export FNX_SPENDO=si, e rilancia."
  ours; [ -z "$OUT" ] || die "c'è già una nostra macchina ($(tr '\n' ' ' <<<"$OUT")). Prima:
$(again collect.sh)"
  RUN=short-$(date -u +%Y%m%d-%H%M%S)-$(head -c 2 /dev/urandom | od -An -tx1 | tr -d ' \n')
  service_role; user_data
  echo "== accendo una $TYPE"
  turn_on
  mkdir -p "$(folder "$ID")"
  echo "macchina: $ID"
  if ! make_alarm "$ID"; then
    echo "ERRORE: allarme non creato: spengo la macchina (senza il freno esterno non si parte)"
    terminate "$ID" && die "macchina terminata, corsa non partita" || die "terminazione NON confermata. Subito: $(again collect.sh)"
  fi
  echo "allarme $ALARM_PREFIX$ID: la termina da fuori circa $CAP_MIN min dopo l'accensione"
  echo "Se questa pagina si chiude la corsa va avanti da sola. Si raccoglie sempre con:"; again collect.sh
  echo "== attendo la partenza (al più $START_MAX_MIN min)"
  local known=no
  for i in $(seq 1 $((START_MAX_MIN * 60 / WAIT_S))); do
    sleep "$WAIT_S"; console "$ID" && known=yes || known=no
    if grep -q '^FNX|START|' <<<"$SAID"; then
      echo "== CORSA PARTITA. Fra circa 10 minuti, e NON DOPO LE $(italian_time $(($(date +%s) + (HOLD_MIN - TEST_NEEDS_MIN) * 60))) (ora italiana), lancia:"
      again collect.sh
      echo "Dopo quell'ora l'allarme non si può più provare. Dopo le $(italian_time $(($(date +%s) + HOLD_MIN * 60))) si possono perdere anche i risultati. La macchina si cancella comunque da sola."; exit 0
    fi
  done
  [ $known = yes ] || die "AWS non risponde: non so se la corsa è partita. La macchina resta accesa, con l'allarme. Fra qualche minuto:
$(again collect.sh)"
  echo "ERRORE: la corsa non è partita in $START_MAX_MIN min: termino la macchina"
  terminate "$ID" && { echo "NON FATTA: la corsa non è mai partita" > "$(folder "$ID")/verdict"; die "macchina terminata"; } || die "terminazione NON confermata. Subito: $(again collect.sh)"
}
main "$@"
