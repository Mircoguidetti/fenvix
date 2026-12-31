#!/bin/bash
# How long it takes to rebuild one changed piece with Vivado, on ONE ordinary machine (no FPGA). In AWS CloudShell (us-east-1), by Mirco. It spends.
#   export FNX_SHA=<commit> FNX_SPENDO=si; curl -fsSL .../run.sh | bash
# Turns the machine on with its brakes, waits, saves the results, terminates it, checks that nothing is left. If the page closes, the same command goes on
# from there: it never turns on a second machine, not even after the end (FNX_ANCORA=<the machine of the last run>: one new run, paid again, at most
# MAX_RUNS in all). Without FNX_SPENDO=si it prints the cost and stops. From lab/rtl-fpga/fpga-trip/aws/run.sh, which has the same way of working.
# Creates only: the machine, its disk, the alarm fnx-ripartenza-<machine>, and, if it is missing, the free service role of AWS for alarms. No keys, no buckets.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
TYPE=m7i.4xlarge VCPU=16
P=lab/rtl-fpga/ripartenza/aws; COMMON=lab/rtl-fpga/f2-short-run/aws/common.sh
AMI=ami-00a9175da40155cbe      # FPGA Developer AMI 1.19.5, Rocky 8.10, Vivado 2025.2 (the one of December 19)
DISK_GB=200
fetch() { mkdir -p "$T/$(dirname "$1")"; curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/$1" -o "$T/$1"; }

user_data() {                                                                 # the brakes first, then on_machine.sh at the commit, if its sha256 is right
  local prints="" f h
  for f in $FILES; do prints+="$(sha256sum "$T/$f" | cut -c1-64) $f;"; done
  h=$(sha256sum "$T/$P/on_machine.sh" | cut -c1-64)
  cat > "$T/user-data.sh" <<END
#!/bin/bash
export CAP_MIN=$CAP_MIN FNX_SHA=$FNX_SHA FNX_T0=\$(date +%s)
export FNX_PRINTS="$prints"
shutdown -h +$CAP_MIN "ripartenza: cap"
nohup bash -c "sleep $((CAP_MIN * 60)); poweroff -f" >/dev/null 2>&1 &
D=\${FNX_DIR:-/root/fnx}; mkdir -p \$D; cd \$D
CON=\${FNX_CON:-/dev/ttyS0}; [ -w \$CON ] || CON=/dev/console
timeout -k 5 300 curl -fsSL --retry 5 -m 60 $RAW/$P/on_machine.sh -o on_machine.sh
[ "\$(sha256sum on_machine.sh 2>/dev/null | cut -c1-64)" = $h ] && exec bash on_machine.sh
echo "FNX|START|\$(date -u +%FT%TZ)|user-data" >> \$CON
echo "FNX|ERRORE|on_machine.sh mancante o diverso dal commit" >> \$CON
echo "FNX|END|0min|file|rows=3|errors=1" >> \$CON
shutdown -h +$HOLD_MIN
END
  [ "$(wc -c < "$T/user-data.sh")" -lt 16000 ] || die "user-data oltre 16 KB"
}
service_role() {
  ask iam get-role --role-name AWSServiceRoleForCloudWatchEvents && return
  OUT=$(aws iam create-service-linked-role --aws-service-name events.amazonaws.com 2>&1) || grep -q 'has been taken' <<<"$OUT" || die "ruolo di servizio per l'allarme non creato ($OUT): senza il freno esterno non accendo"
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
  for z in ${ZONE:-} $zones; do                                               # after a closed page: first the zone where the machine may already be
    must ec2 describe-subnets --filters "Name=vpc-id,Values=$vpc" Name=default-for-az,Values=true "Name=availability-zone,Values=$z" --query 'Subnets[0].SubnetId' --output text
    sub=$OUT; [ -n "$sub" ] && [ "$sub" != None ] || continue
    local args=(--image-id $AMI --instance-type $TYPE --count 1 --user-data "file://$T/user-data.sh" --subnet-id "$sub"
      --instance-initiated-shutdown-behavior terminate --client-token "$RUN-$z"
      --block-device-mappings "[{\"DeviceName\":\"$root\",\"Ebs\":{\"DeleteOnTermination\":true,\"VolumeType\":\"gp3\"}}]"
      --tag-specifications "ResourceType=instance,Tags=[{Key=$TAG,Value=$TAG_VALUE},{Key=Name,Value=fnx-ripartenza}]" "ResourceType=volume,Tags=[{Key=$TAG,Value=$TAG_VALUE}]")
    out=$(aws ec2 run-instances "${args[@]}" --dry-run 2>&1)                  # does not spend
    case "$out" in *DryRunOperation*) ;; *OptInRequired*) die "manca l'abbonamento Marketplace all'immagine FPGA Developer";; *) die "prova a secco: $out";; esac
    count "$RUN"; echo "$FNX_SHA $RUN $z" > "$TOKEN"                           # counted before it is asked for: a machine whose name never came back was paid too
    for i in 1 2 3 4; do                                                      # a lost answer: the same token gives back the same machine, never a second one
      out=$(aws ec2 run-instances "${args[@]}" --query 'Instances[0].InstanceId' --output text 2>"$T/err")
      [[ "$out" =~ ^i-[0-9a-f]+$ ]] && { ID=$out; echo "  $z: accesa"; return; }
      out="$out $(cat "$T/err")"
      case "$out" in *InsufficientInstanceCapacity*|*Unsupported*|*VcpuLimitExceeded*) break;;
        *IdempotentInstanceTerminated*)                                       # the page had closed at the launch, and that machine has already ended: its results
          must ec2 describe-instances --filters "Name=client-token,Values=$RUN-$z" --query 'Reservations[0].Instances[0].InstanceId' --output text
          [[ "$OUT" =~ ^i- ]] && { ID=$OUT; echo "  $z: la macchina $ID di questo lancio ha già finito"; return; }
          rm -f "$TOKEN"; die "la macchina di questo lancio ha già finito e AWS non la conosce più: i risultati sono persi. Rilanciando se ne accende, e si paga, una nuova";; esac
      echo "  $z: AWS non ha risposto bene, richiedo la stessa macchina"; sleep "$WAIT_S"
    done
    case "$out" in
      *InsufficientInstanceCapacity*|*Unsupported*) echo "  $z: nessun posto, provo la zona seguente"; continue;;
      *VcpuLimitExceeded*) uncount "$RUN"; die "la quota delle macchine Standard non basta per una $TYPE: servono $VCPU vCPU (non si è speso niente)";;
    esac
    die "accensione: $out
LA MACCHINA POTREBBE ESSERE ACCESA LO STESSO, senza allarme. Rilancia lo stesso comando fra 2 minuti: se c'è, la riprende."
  done
  uncount "$RUN"; die "nessuna zona ha posto per una $TYPE adesso: riprova più tardi (non si è speso niente)"
}
field() { grep '^FNX|END|' "$W/console.txt" 2>/dev/null | tail -1 | tr '|' '\n' | sed -n "s/^$1=//p"; }
rows() { grep -c '^FNX|' "$W/console.txt" 2>/dev/null || true; }
save() {                                                                      # the fullest answer of the console stays, on the disk of CloudShell
  console "$ID" || return
  printf '%s\n' "$SAID" > "$W/new"; [ "$(grep -c '^FNX|' "$W/new")" -lt "$(rows)" ] 2>/dev/null || mv "$W/new" "$W/console.txt"
}
is_on() {                                                                     # an answer missing now and then is not a machine that is off
  local s; s=$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].State.Name' --output text 2>"$T/err") || {
    MISSED=$((MISSED + 1)); [ $MISSED -lt 6 ] || die "AWS non risponde ($(tail -1 "$T/err")). La macchina può essere ancora accesa, con i suoi freni: rilancia lo stesso comando"; return 0; }
  MISSED=0; [ "$s" = running ] || [ "$s" = pending ]
}

alarm_or_off() {                                                              # no machine stays on without the outside brake
  make_alarm "$ID" && return
  terminate "$ID" && die "allarme non creato: macchina terminata"
  die "allarme non creato e terminazione NON confermata: rilancia SUBITO lo stesso comando"
}
finish() {                                                                    # ID terminated for sure, its alarm away, results on the screen, a look at what is left
  local want
  echo "== termino la macchina"
  if ask ec2 describe-instances --instance-ids "$ID" --query 'length(Reservations)' --output text && [ "$OUT" != 0 ]; then terminate "$ID" || return 1; else drop_alarm "$ID"; fi
  echo "== DA INCOLLARE IN CHAT, da qui"; cat "$W/console.txt" 2>/dev/null; want=$(field rows)
  [ "$(rows)" -ge "${want:-999999}" ] 2>/dev/null && echo "RISULTATI: completi" || echo "RISULTATI: INCOMPLETI, $(rows) righe su ${want:-?}"
  echo "== fino a qui"
  must ec2 describe-volumes --filters Name=tag:$TAG,Values=$TAG_VALUE --query 'length(Volumes)' --output text
  echo "dischi rimasti: $OUT (se non è 0, ricontrolla fra 5 minuti)"
  ours; [ -z "$OUT" ] || echo "ATTENZIONE: è ancora accesa la macchina $OUT. Rilancia lo stesso comando"
}

count() { grep -qsx "$1" "$RUNS" || echo "$1" >> "$RUNS"; }
uncount() { sed -i "/^$1\$/d" "$RUNS"; rm -f "$TOKEN"; }                          # only when AWS said that nothing was turned on
price() {                                                                     # before every new machine: the price of today, and the ceiling of all the runs together
  local h n
  must pricing get-products --region us-east-1 --service-code AmazonEC2 --filters Type=TERM_MATCH,Field=regionCode,Value=us-east-1 Type=TERM_MATCH,Field=instanceType,Value=$TYPE \
    Type=TERM_MATCH,Field=operatingSystem,Value=Linux Type=TERM_MATCH,Field=tenancy,Value=Shared Type=TERM_MATCH,Field=preInstalledSw,Value=NA Type=TERM_MATCH,Field=capacitystatus,Value=Used --output json
  h=$(python3 -c '
import json, sys
p = {float(d["pricePerUnit"]["USD"]) for x in json.load(sys.stdin)["PriceList"] for t in json.loads(x)["terms"].get("OnDemand", {}).values() for d in t["priceDimensions"].values() if d["unit"] == "Hrs"}
print(max(p) if p else "")' <<<"$OUT" 2>/dev/null)
  [[ "$h" =~ ^0\.[0-9]+$|^[1-9][0-9]*\.[0-9]+$ ]] || die "prezzo di oggi della $TYPE non letto: non accendo niente"
  n=$(cat "$RUNS" 2>/dev/null | wc -l)
  # worst case of one run: machine, 200 GB of disk (0.08 $/GB a month) and address (0.005 $/h) until the cap, plus 22 % of taxes
  awk -v h="$h" -v n="$n" -v m=$(((CAP_MIN + START_MAX_MIN))) -v c="$MAX_CENTS_HOUR" -v tot="$TOTAL_DOLLARS" -v type=$TYPE 'BEGIN {
    one = (h + 0.08 * 200 / 730 + 0.005) * m / 60 * 1.22
    printf "prezzo di oggi della %s: %.4f $/ora. Questa corsa: al massimo %.2f $ tasse comprese. Corse già fatte: %d. Totale al massimo %.2f $ su %d $\n", type, h, one, n, one * (n + 1), tot
    exit !(h * 100 <= c && one * (n + 1) <= tot) }' || die "prezzo o totale oltre il tetto deciso: non accendo niente"
  [ "$n" -lt "$MAX_RUNS" ] || die "già fatte $n corse, il massimo deciso è $MAX_RUNS: non accendo niente"
}

main() {
  T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  fetch $COMMON && sed -i 's/al più 45 minuti/al più 5 ore/; s/rilancia collect.sh/rilancia lo stesso comando/' "$T/$COMMON" && . "$T/$COMMON" && fetch $P/limits.sh && fetch $P/files.txt && fetch $P/on_machine.sh || { echo "ERRORE: file non scaricati: rilancia lo stesso comando"; exit 1; }
  TAG_VALUE=ripartenza; ALARM_PREFIX=fnx-ripartenza-                              # everything else in common.sh as it is
  local v f end want sha; for v in CAP_MIN START_MAX_MIN HOLD_MIN MAX_RUNS MAX_CENTS_HOUR TOTAL_DOLLARS; do grep -qE "^$v=[1-9][0-9]*$" "$T/$P/limits.sh" || die "limits.sh illeggibile ($v)"; done
  . "$T/$P/limits.sh"; only_one ripartenza; FILES=$(cat "$T/$P/files.txt")
  for f in $FILES; do fetch "$f" || die "il file $f non c'è al commit $FNX_SHA"; done
  RUNS=$HOME/.fnx-ripartenza-runs                                              # one line per launch ever asked for: the ceiling is for all of them together
  LAST=$HOME/.fnx-ripartenza-last                                         # the machine of the last run: the same command, pasted once more, must not pay for another one
  TOKEN=$HOME/.fnx-ripartenza-token                                       # written before the machine, removed once its name is in LAST: if it is there, a machine was
                                                                              # asked for and nobody knows how it went; the same request gives back the same machine
  ours; local on
  if [ -z "$OUT" ] && [ -n "$(find "$TOKEN" "$LAST" -mmin -10 2>/dev/null)" ]; then      # AWS may list a new machine only after some seconds
    echo "== c'è stata una corsa da poco: aspetto un minuto e guardo se la macchina è accesa"; sleep 60; ours
  fi
  on=$(head -1 <<<"$OUT")
  if [ -z "$on" ] && [ -s "$TOKEN" ] && read -r sha RUN ZONE < "$TOKEN"; then   # the page had closed at the launch: did that request give a machine, on or already ended?
    must ec2 describe-instances --filters "Name=client-token,Values=$RUN-$ZONE" --query 'Reservations[0].Instances[0].[InstanceId,State.Name]' --output text
    read -r ID v <<<"$OUT"
    case "$ID $v" in i-*" running"|i-*" pending") on=$ID;; i-*) echo "$ID $sha" > "$LAST"; rm -f "$TOKEN";;
      *) [ "$sha" = "$FNX_SHA" ] && [ -z "$(find "$TOKEN" -mmin +60)" ] ||     # too late to ask for the same machine again
           { rm -f "$TOKEN"; die "un lancio di prima si è interrotto e AWS non conosce più la sua macchina: se era partita, i risultati sono persi. Nel conto resta segnato. Rilanciando se ne accende, e si paga, una nuova."; };;
    esac
  fi
  ID=$on
  if [ -n "$ID" ]; then
    must ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].InstanceType' --output text
    [ "$OUT" = $TYPE ] || die "è ancora accesa, o si sta spegnendo, la macchina $ID di un'altra corsa (una $OUT, non una $TYPE). Rilancia il comando di quella corsa, poi questo"
  fi
  if [ -z "$ID" ] && ! grep -qs "^$FNX_SHA " "$TOKEN" && [ -s "$LAST" ] && read -r ID sha < "$LAST" && [ "${FNX_ANCORA:-}" != "$ID" ]; then
    W=$HOME/fnx-ripartenza-$ID; echo "== questa corsa è già stata fatta, dalla macchina $ID al commit ${sha:0:12}: non ne accendo un'altra (per rifarla, e ripagarla: export FNX_ANCORA=$ID)"
    mkdir -p "$W"; save                                                       # the page may have closed before the results were in: AWS keeps them for a while
    finish || { echo "ERRORE: TERMINAZIONE NON CONFERMATA: rilancia lo stesso comando"; exit 1; }
    return
  fi
  ID=$on
  if [ -n "$ID" ]; then echo "== riprendo la macchina già accesa $ID"; sha=$(cut -d" " -f1 "$TOKEN" 2>/dev/null); grep -qs "^$ID " "$LAST" || echo "$ID ${sha:-$FNX_SHA}" > "$LAST"; rm -f "$TOKEN"
    alarm_or_off
  else
    price
    [ "${FNX_SPENDO:-}" = si ] || die "questo comando accende una macchina a pagamento, con i costi scritti qui sopra. Se va bene: export FNX_SPENDO=si, e rilancia."
    read -r sha RUN ZONE < <(cat "$TOKEN" 2>/dev/null; echo) || true; [ "$sha" = "$FNX_SHA" ] || ZONE="" RUN=ripartenza-$(date -u +%Y%m%d-%H%M%S)-$(head -c 2 /dev/urandom | od -An -tx1 | tr -d ' \n')
    service_role; user_data
    echo "== accendo una $TYPE"; turn_on; echo "$ID $FNX_SHA" > "$LAST"; rm -f "$TOKEN"
    alarm_or_off
    echo "macchina $ID, con l'allarme che la termina da fuori. CORSA PARTITA. Se la pagina si chiude la corsa va avanti da sola: rilancia lo stesso comando fra un'ora e mezza, al più tardi entro le $(italian_time $(($(date +%s) + 9000))) ora italiana, se no i risultati si possono perdere. Non ne accende un'altra."
  fi
  W=$HOME/fnx-ripartenza-$ID; mkdir -p "$W"; MISSED=0; end=$(($(date +%s) + (START_MAX_MIN + CAP_MIN) * 60))
  while [ "$(date +%s)" -lt $end ]; do                                        # the fullest answer stays; done when no line is missing
    save
    want=$(field rows); [[ "$want" =~ ^[0-9]+$ ]] && [ "$(rows)" -ge "$want" ] && break
    is_on || { echo "la macchina si è spenta"; break; }
    echo "   va avanti, $(rows) righe"; sleep "$WAIT_S"
  done
  finish || { echo "ERRORE: TERMINAZIONE NON CONFERMATA (l'allarme resta): rilancia lo stesso comando"; exit 1; }
}
main "$@"
