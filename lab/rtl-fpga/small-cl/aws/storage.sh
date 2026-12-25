#!/bin/bash
# Made by small-cl/aws/make_commands.py from f2-exchange-prep/aws/storage.sh: not to be changed by hand.
# The S3 bucket and the IAM role that carry a synthesis (and the results of a long run) off a machine that deletes itself.
# In AWS CloudShell, by Mirco. The role needs his separate yes: FNX_SI=si.
#   export FNX_SHA=<commit> FNX_SI=si;  curl -fsSL .../storage.sh | bash -s create
#   export FNX_SHA=<commit>;            curl -fsSL .../storage.sh | bash -s delete
# create: bucket fnx-afi-<12 random characters> (private; what is under dcp/ expires after 30 days) and role + instance profile fnx-afi-writer,
#   which can only WRITE under dcp/ and results/ of that bucket. Run again it completes what is missing.
# delete: the files, the bucket, the role, the profile. It stops if something would be lost or is still in use. It never touches the AFI.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
load() { T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/f2-exchange-prep/aws/common.sh" -o "$T/common.sh" && . "$T/common.sh" ||
    { echo "ERRORE: common.sh non scaricato: rilancia lo stesso comando"; exit 1; }; }

role_is_ours() {                                                              # 0 ours, 1 there is none; somebody else's: stop
  ask iam get-role --role-name $ROLE --query "Role.Tags[?Key=='$TAG'].Value | [0]" --output text || return 1
  [ "$OUT" = $TAG_VALUE ] || die "esiste già un ruolo $ROLE che non è di questi comandi: non lo tocco"
}

profile_is_ours() {                                                           # the same for the instance profile
  ask iam get-instance-profile --instance-profile-name $ROLE --query "InstanceProfile.Tags[?Key=='$TAG'].Value | [0]" --output text || return 1
  [ "$OUT" = $TAG_VALUE ] || die "esiste già un profilo $ROLE che non è di questi comandi: non lo tocco"
}

create() {
  [ "${FNX_SI:-}" = si ] || die "questo comando crea un deposito S3 (pochi centesimi al mese) e un ruolo IAM nel tuo account.
Il ruolo permette solo di scrivere file in quel deposito. Se va bene: export FNX_SI=si, e rilancia."
  role_is_ours || true; profile_is_ours || true
  find_bucket
  if [ -z "$BUCKET" ]; then
    BUCKET=$BUCKET_PREFIX$(LC_ALL=C tr -dc a-z0-9 < <(head -c 4096 /dev/urandom) | cut -c1-12)
    must s3api create-bucket --bucket "$BUCKET"
    echo "deposito creato: $BUCKET"
  else echo "deposito già presente: $BUCKET"; fi
  must s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  must s3api put-bucket-tagging --bucket "$BUCKET" --tagging "TagSet=[{Key=$TAG,Value=$TAG_VALUE}]"
  must s3api put-bucket-lifecycle-configuration --bucket "$BUCKET" --lifecycle-configuration \
    '{"Rules":[{"ID":"dcp-30-days","Status":"Enabled","Filter":{"Prefix":"dcp/"},"Expiration":{"Days":30}}]}'
  if ! role_is_ours; then
    must iam create-role --role-name $ROLE --tags Key=$TAG,Value=$TAG_VALUE --description "write-only access of a synthesis machine to one bucket" \
      --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"ec2.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
    echo "ruolo creato: $ROLE"
  else echo "ruolo già presente: $ROLE"; fi
  must iam put-role-policy --role-name $ROLE --policy-name write-one-bucket --policy-document \
    "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:PutObject\",\"Resource\":[\"arn:aws:s3:::$BUCKET/dcp/*\",\"arn:aws:s3:::$BUCKET/results/*\"]}]}"
  if ! ask iam get-instance-profile --instance-profile-name $ROLE --query 'InstanceProfile.Roles[].RoleName | [0]' --output text; then
    must iam create-instance-profile --instance-profile-name $ROLE --tags Key=$TAG,Value=$TAG_VALUE; OUT=None
  fi
  case "$OUT" in $ROLE) ;; None|"") must iam add-role-to-instance-profile --instance-profile-name $ROLE --role-name $ROLE;;
    *) die "il profilo $ROLE ha un altro ruolo ($OUT): non lo tocco";; esac
  must iam wait instance-profile-exists --instance-profile-name $ROLE
  echo "== PRONTO. Creati: deposito $BUCKET, ruolo $ROLE, profilo $ROLE. Niente altro."
  echo "Quando l'immagine FPGA è pronta e i risultati sono scaricati, si cancellano con:"; again storage.sh | sed 's/| bash$/| bash -s delete/'
}

nothing_lost() {                                                              # stops if a file that cost money is only here; names all of them
  local k d runs="" builds="" stop=0
  keys results/
  for d in $(sed -nE 's|^(results/[^/]+)/.*|\1|p' <<<"$OUT" | sort -u); do
    grep -qE "^$d/(results|partial)\.tar\.gz$" <<<"$OUT" || continue           # a run that left nothing
    grep -qxF "$d/COLLECTED" <<<"$OUT" || runs+="   $d"$'\n'
  done
  keys dcp/
  for k in $(grep -E '\.tar$' <<<"$OUT"); do
    d=$(sed -nE 's|^dcp/(unproved/)?[^/]*-([0-9a-f]{12})/.*|\2|p' <<<"$k")
    must ec2 describe-fpga-images --owners self --filters "Name=tag:fnx-dcp,Values=${d:-none}" Name=state,Values=available --query 'length(FpgaImages)' --output text
    [ "$OUT" != 0 ] || builds+="   $k$(grep -q ^dcp/unproved/ <<<"$k" && echo "   (vincoli o tempi non provati: non se ne può fare un'immagine)")"$'\n'
  done
  if [ -n "$runs" ]; then
    echo "== risultati di corse che non sono mai stati scaricati (una corsa di 20 ore costa circa 45 euro):"; printf %s "$runs"
    [ "${FNX_BUTTA_RISULTATI:-}" = si ] && echo "   FNX_BUTTA_RISULTATI=si: li butto TUTTI" || { stop=1; echo "Per scaricarli:"; again collect.sh; echo "Se non ne serve NESSUNO: export FNX_BUTTA_RISULTATI=si, e rilancia."; }
  fi
  if [ -n "$builds" ]; then
    echo "== sintesi che non è ancora diventata un'immagine FPGA (rifarne una costa 9-20 euro):"; printf %s "$builds"
    [ "${FNX_BUTTA_SINTESI:-}" = si ] && echo "   FNX_BUTTA_SINTESI=si: le butto TUTTE" || { stop=1; echo "Per farne un'immagine:"; RAW=https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/small-cl/aws again make_afi.sh; echo "Se non ne serve NESSUNA: export FNX_BUTTA_SINTESI=si, e rilancia."; }
  fi
  [ $stop = 0 ] || die "non ho cancellato niente: qui sopra c'è quello che andrebbe perso"
}

delete() {
  local bad=0 role=no
  role_is_ours && role=yes; profile_is_ours || true
  find_bucket
  machines_with_role
  [ -z "$OUT" ] || die "una macchina con il ruolo $ROLE esiste ancora ($(tr '\n' ' ' <<<"$OUT")): prima va raccolta e spenta"
  must ec2 describe-fpga-images --owners self --filters Name=tag:$TAG,Values=$TAG_VALUE Name=state,Values=pending --query 'FpgaImages[].[FpgaImageId]' --output text
  ! grep -q '^afi-' <<<"$OUT" || die "AWS sta ancora preparando l'immagine $(tr '\n' ' ' <<<"$OUT")e legge il file dal deposito: prima make_afi.sh fino alla fine"
  if [ -n "$BUCKET" ]; then
    nothing_lost
    must s3 rm "s3://$BUCKET" --recursive --only-show-errors
    must s3api delete-bucket --bucket "$BUCKET"
    echo "deposito cancellato: $BUCKET"
  else echo "nessun deposito"; fi
  if [ $role = yes ]; then
    ask iam remove-role-from-instance-profile --instance-profile-name $ROLE --role-name $ROLE
    ask iam delete-instance-profile --instance-profile-name $ROLE
    ask iam delete-role-policy --role-name $ROLE --policy-name write-one-bucket
    ask iam delete-role --role-name $ROLE
    echo "ruolo e profilo cancellati: $ROLE"
  else
    ask iam delete-instance-profile --instance-profile-name $ROLE && echo "profilo cancellato: $ROLE" || echo "nessun ruolo"
  fi
  echo "== controllo finale, riletto da AWS"
  local gone=$BUCKET; unset FNX_BUCKET; find_bucket
  if [ -n "$BUCKET" ]; then echo "RESTA il deposito $BUCKET"; bad=1; else echo "depositi: 0"; fi
  if ask iam get-role --role-name $ROLE; then echo "RESTA il ruolo $ROLE"; bad=1; else echo "ruoli: 0"; fi
  if ask iam get-instance-profile --instance-profile-name $ROLE; then echo "RESTA il profilo $ROLE"; bad=1; else echo "profili: 0"; fi
  must ec2 describe-fpga-images --owners self --filters Name=tag:$TAG,Values=$TAG_VALUE --query 'FpgaImages[].[FpgaImageId,State.Code]' --output text
  echo "immagini FPGA nostre (restano, si tolgono con delete_afi.sh): $(grep '^afi-' <<<"$OUT" | tr '\t\n' '  ' || true)"
  [ $bad = 0 ] && echo "== CANCELLATO TUTTO${gone:+ (deposito $gone)}." || die "qualcosa resta: rilancia lo stesso comando"
}

main() { load; case "${1:-}" in create) create;; delete) delete;; *) die "uso: storage.sh create | delete";; esac; }
main "$@"
