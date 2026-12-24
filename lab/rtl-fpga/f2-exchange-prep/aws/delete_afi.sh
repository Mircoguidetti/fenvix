#!/bin/bash
# Deletes one FPGA image (AFI) of ours, for good, after the run that uses it. In AWS CloudShell, by Mirco:
#   export FNX_SHA=<commit> FNX_AFI=afi-...;  curl -fsSL .../delete_afi.sh | bash
# Only an image of this account, with our tag. To make it again a synthesis (or its file on S3) is needed.
set -uo pipefail
: "${FNX_SHA:?manca FNX_SHA (export FNX_SHA=<commit>)}"
load() { T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  curl -fsSL "https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/f2-exchange-prep/aws/common.sh" -o "$T/common.sh" && . "$T/common.sh" ||
    { echo "ERRORE: common.sh non scaricato: rilancia lo stesso comando"; exit 1; }; }
ours() { must ec2 describe-fpga-images --owners self --filters Name=tag:$TAG,Values=$TAG_VALUE --query 'FpgaImages[].[FpgaImageId,State.Code,Name,CreateTime]' --output text
  OUT=$(grep '^afi-' <<<"$OUT" || true); }
main() {
  load; ours
  [[ "${FNX_AFI:-}" =~ ^afi-[0-9a-f]+$ ]] || die "scrivi quale immagine cancellare: export FNX_AFI=afi-... Le nostre sono:
${OUT:-nessuna}"
  local code; code=$(awk -v a="$FNX_AFI" '$1 == a {print $2}' <<<"$OUT")
  if [ -z "$code" ] || [ "$code" = unavailable ]; then
    local list=$OUT                                                           # an answer lost the time before: it may be gone already
    if [ "$code" = unavailable ] || ! ask ec2 describe-fpga-images --fpga-image-ids "$FNX_AFI"; then
      echo "== $FNX_AFI NON ESISTE (già cancellata, o nome sbagliato). Le nostre immagini sono:"; echo "${list:-nessuna}"; exit 0
    fi
    die "$FNX_AFI non è fra le nostre immagini: non la tocco. Le nostre sono:
${list:-nessuna}"
  fi
  [ "$code" != pending ] || die "$FNX_AFI è ancora in preparazione: aspetta che finisca (make_afi.sh)"
  machines_with_role
  [ -z "$OUT" ] || die "una nostra macchina è ancora accesa ($(tr '\n' ' ' <<<"$OUT")): l'immagine può servirle"
  must ec2 delete-fpga-image --fpga-image-id "$FNX_AFI"
  ours
  ! awk '{print $1, $2}' <<<"$OUT" | grep -E "^$FNX_AFI " | grep -qv unavailable || die "l'immagine $FNX_AFI risulta ancora: ricontrolla fra qualche minuto"
  echo "== IMMAGINE CANCELLATA: $FNX_AFI. Immagini nostre rimaste: $(grep -cv unavailable <<<"$OUT" | sed 's/^$/0/')"
}
main "$@"
