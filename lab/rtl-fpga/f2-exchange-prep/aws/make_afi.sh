#!/bin/bash
# Makes our FPGA image (AFI) from a synthesis saved by save_dcp.sh, and waits for it. In AWS CloudShell, by Mirco:
#   export FNX_SHA=<commit>;  curl -fsSL .../make_afi.sh | bash
# Waits at most 15 minutes (CloudShell closes an idle session); run it again to go on waiting: it never makes a second image of the same file.
# FNX_DCP=<key>: which synthesis, when there are several. FNX_RIPROVA=si: a new attempt after a failure.
# FNX_FORZA=si: also a file with violated timing or in clear. The image stays in the account until delete_afi.sh.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
load() { T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/f2-exchange-prep/aws/common.sh" -o "$T/common.sh" && . "$T/common.sh" ||
    { echo "ERRORE: common.sh non scaricato: rilancia lo stesso comando"; exit 1; }; }
info() { sed -nE "s/^$1=(.*)$/\1/p" "$T/info" | head -1; }
state() { ask ec2 describe-fpga-images --fpga-image-ids "$1" --query 'FpgaImages[0].[State.Code,FpgaImageGlobalId,State.Message]' --output text ||
    if [ "${FNX_RIPROVA:-}" = si ]; then die "AWS ridà ancora l'immagine $1, che è stata cancellata. Rilancia lo stesso comando dopo le $(TZ=Europe/Rome date -d '+1 hour' +%H):00 (ora italiana)."
    else die "l'immagine $1 non esiste più (cancellata). Per rifarla dallo stesso file: export FNX_RIPROVA=si, e rilancia."; fi
  IFS=$'\t' read -r CODE AGFI MESSAGE <<<"$OUT"; }

choose() {                                                                    # DCP: the key of the package
  keys dcp/; local all=$OUT
  DCP=$(grep -E '\.tar$' <<<"$all" || true)
  if [ -n "${FNX_DCP:-}" ]; then grep -qxF "$FNX_DCP" <<<"$DCP" || die "la sintesi $FNX_DCP non c'è nel deposito"; DCP=$FNX_DCP; fi
  [ -n "$DCP" ] || die "nel deposito $BUCKET non c'è nessuna sintesi"
  [ "$(grep -c . <<<"$DCP")" = 1 ] || die "ci sono più sintesi. Scegli con export FNX_DCP=<una di queste>:
$DCP"
  grep -qxF "$DCP.info" <<<"$all" || die "la sintesi $DCP non ha il suo file .info: il salvataggio non è finito"
}

main() {
  load; find_bucket; [ -n "$BUCKET" ] || die "nessun deposito: prima storage.sh create"
  choose
  must s3api get-object --bucket "$BUCKET" --key "$DCP.info" "$T/info"
  local h size timing encrypted; h=$(info sha256); size=$(info size); timing=$(info timing); encrypted=$(info encrypted)
  [[ "$h" =~ ^[0-9a-f]{64}$ ]] || die "file $DCP.info illeggibile"
  must s3api head-object --bucket "$BUCKET" --key "$DCP" --query ContentLength --output text
  [ "$OUT" = "$size" ] || die "la sintesi nel deposito è di $OUT byte, doveva essere di $size"
  echo "sintesi: $DCP ($size byte, commit $(info commit))"
  if [ "$timing" != met ] || [ "$encrypted" != yes ]; then
    [ "${FNX_FORZA:-}" = si ] || die "questa sintesi non va bene per un'immagine: tempi=$timing, cifrata=$encrypted.
Con i tempi violati la FPGA può sbagliare i conti; in chiaro AWS non fa l'immagine. Per provare lo stesso: export FNX_FORZA=si"
    echo "ATTENZIONE: forzata con tempi=$timing, cifrata=$encrypted"
  fi
  # what has already been made from this file
  local id="" old="" failed=""
  must ec2 describe-fpga-images --owners self --filters "Name=tag:fnx-dcp,Values=${h:0:12}" --query 'FpgaImages[].[FpgaImageId,State.Code]' --output text
  while read -r a c; do case "$c" in available|pending) id=$a;; failed|unavailable) failed+="$a "; old=$a;; esac; done <<<"$OUT"
  if [ -z "$id" ] && [ -n "$failed" ] && [ "${FNX_RIPROVA:-}" != si ]; then failure "$old"; fi
  if [ -z "$id" ]; then
    # the same token gives back the same image: a lost answer does no harm. A new attempt needs a new one, or AWS would do nothing: the names of
    # the failed images (not how many: some may have been deleted) and, with FNX_RIPROVA, the hour
    local token now=""; [ "${FNX_RIPROVA:-}" != si ] || now=$(date -u +%Y%m%d%H)
    token=$(printf '%s|%s|%s|%s' "$h" "$BUCKET" "$failed" "$now" | sha256sum | cut -c1-64)
    must ec2 create-fpga-image --name "fnx-${h:0:12}" --description "f2 exchange, commit $(info commit | cut -c1-12), tag $(info tag)" \
      --input-storage-location "Bucket=$BUCKET,Key=$DCP" --logs-storage-location "Bucket=$BUCKET,Key=logs/" --client-token "$token" \
      --tag-specifications "ResourceType=fpga-image,Tags=[{Key=$TAG,Value=$TAG_VALUE},{Key=fnx-dcp,Value=${h:0:12}}]" --query FpgaImageId --output text
    id=$OUT; [[ "$id" =~ ^afi-[0-9a-f]+$ ]] || die "AWS non ha dato il nome dell'immagine ($id): rilancia lo stesso comando, non ne fa due"
    echo "immagine chiesta: $id"
  else echo "immagine già chiesta: $id"; fi
  local i
  for i in $(seq 1 $((900 / 30))); do
    state "$id"
    case "$CODE" in
      available) echo "== IMMAGINE PRONTA"; echo "AFI:  $id"; echo "AGFI: $AGFI   (questo si carica sulla FPGA)"
        echo "Resta nell'account finché non la si cancella con delete_afi.sh. Adesso si può cancellare il deposito:"; again storage.sh | sed 's/| bash$/| bash -s delete/'; exit 0;;
      failed|unavailable) failure "$id";;
      pending) ;;
      *) die "stato dell'immagine non riconosciuto: $CODE";;
    esac
    [ $((i % 4)) = 1 ] && echo "  ... in preparazione"
    sleep "$WAIT_S"
  done
  echo "== NON ANCORA PRONTA (può metterci ore, e non costa macchine accese). Rilancia più tardi, sempre questo:"; again make_afi.sh "${FNX_DCP:+FNX_DCP=$FNX_DCP}"
}
failure() {
  state "$1"
  echo "== AWS NON HA FATTO L'IMMAGINE $1: ${MESSAGE:-nessun motivo scritto}"
  local to; to=${FNX_FOLDER:-$HOME}/fnx-afi-$1; mkdir -p "$to"
  keys "logs/$1"
  if [ -n "$OUT" ]; then must s3 cp "s3://$BUCKET/logs/$1" "$to" --recursive --only-show-errors; echo "log scaricati in $to"; else echo "nessun log nel deposito"; fi
  echo "Per riprovare con lo stesso file: export FNX_RIPROVA=si, e rilancia."
  exit 1
}
main "$@"
