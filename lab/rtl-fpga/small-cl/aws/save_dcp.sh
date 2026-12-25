#!/bin/bash
# Made by small-cl/aws/make_commands.py from f2-exchange-prep/aws/save_dcp.sh: not to be changed by hand.
# Runs on the synthesis machine (root) and puts the package made by the AWS build scripts on S3, before the machine deletes itself.
#   save_dcp.sh check <bucket>                          before the build: can this machine write there? Seconds, and it saves a 9-20 euro synthesis
#   save_dcp.sh save  <bucket> <CL_DIR> <build tag> unproved|proved no|yes|checkpoint     after the build
#        unproved: goes to dcp/unproved/ and has no .info. proved: the constraints have been checked on the finished circuit, and timing is met
#        no|yes|checkpoint: the encryption that was asked for; checkpoint: sources in clear, the finished circuit encrypted afterwards
#   save_dcp.sh put   <bucket> <file> <key>             any file (used by on_machine.sh for the results of a run)
# The machine needs the instance profile fnx-afi-writer (storage.sh). Prints one line FNX|... per fact, on the console of the machine too.
# Writes dcp/<tag>-<first 12 characters of the sha256>/<tag>.Developer_CL.tar and, last, <same name>.info with what the package does not say:
# whether timing is met and whether the sources were encrypted. No .info: the upload did not finish.
# Exit code 0 only if everything is on S3 with the right sha256 (S3 itself compares it); 3: S3 has not taken it, trying again later can help.
set -uo pipefail
export AWS_DEFAULT_REGION=us-east-1 AWS_REGION=us-east-1 AWS_PAGER="" AWS_MAX_ATTEMPTS=5
CON=${FNX_CON:-/dev/ttyS0}; [ -w "$CON" ] || CON=/dev/null
MAX_S=${FNX_SAVE_MAX_S:-900}; T0=$(date +%s)
say() { echo "FNX|$*" | cut -c1-300 | tee -a "${FNX_LOG:-/dev/null}" "$CON"; }
fail() { say "ERRORE|dcp|$*"; exit 1; }
left() { local r=$((MAX_S - ($(date +%s) - T0))); [ $r -gt 0 ] && echo $r || echo 1; }
base64_sha() { python3 -c 'import base64, sys; print(base64.b64encode(bytes.fromhex(sys.argv[1])).decode())' "$1"; }
sha() { sha256sum "$@" | cut -c1-64; }
put() { # put <file> <key> <sha256>: again and again, as long as there is time: the file has been paid for
  local i out
  for ((i = 1; ; i++)); do
    out=$(timeout -k 5 "$(left)" aws s3api put-object --bucket "$B" --key "$2" --body "$1" --checksum-sha256 "$(base64_sha "$3")" 2>&1) && return 0
    [ $i -gt 3 ] && [ $((i % 20)) != 0 ] || say "dcp_riprova|$i|$(tr '\n' ' ' <<<"$out" | cut -c1-200)"
    [ "$(left)" -gt 5 ] || break
    sleep "${FNX_WAIT_S:-10}"
  done
  return 1
}

case "${1:-}/$#" in check/2|save/6|put/4) ;; *) echo "usage: save_dcp.sh check <bucket> | save <bucket> <CL_DIR> <tag> unproved|proved no|yes|checkpoint | put <bucket> <file> <key>" >&2; exit 2;; esac
B=$2
command -v aws >/dev/null || fail "manca il comando aws"
command -v python3 >/dev/null || fail "manca python3"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
case $1 in
check)
  date -u +%FT%TZ > "$W/probe"
  put "$W/probe" "dcp/probe" "$(sha "$W/probe")" || fail "questa macchina non riesce a scrivere nel deposito $B: niente sintesi, l'immagine FPGA non si potrebbe fare"
  say "dcp_prova|il deposito $B si può scrivere";;
save)
  [[ "$5 $6" =~ ^(unproved|proved)\ (no|yes|checkpoint)$ ]] || fail "save: $5 $6"
  CL=$3; TAG=$4; CL_NAME=$(basename "$CL"); TAR=$CL/build/checkpoints/$TAG.Developer_CL.tar
  [ -s "$TAR" ] || fail "manca il pacchetto $TAR: la build non è arrivata in fondo"
  tar -xOf "$TAR" "./to_aws/$TAG.manifest.txt" > "$W/manifest" 2>/dev/null || fail "nel pacchetto manca il manifesto"
  value() { sed -nE "s/^$1=(.*)$/\1/p" "$W/manifest" | head -1; }
  DCP=$(value dcp_file_name); WANT=$(value dcp_hash)
  [ -n "$DCP" ] && [ -n "$WANT" ] || fail "manifesto incompleto"
  GOT=$(tar -xOf "$TAR" "./to_aws/$DCP" 2>/dev/null | sha)
  [ "$GOT" = "$WANT" ] || fail "il file della sintesi nel pacchetto non ha l'impronta del manifesto"
  TIMING=met; [ -e "$CL/build/checkpoints/$CL_NAME.$TAG.post_route.VIOLATED.dcp" ] && TIMING=violated       # the build scripts prefer that one too
  # the kit encrypts .v .sv .vh .inc (and VHDL, which we do not have), never .svh: encrypt.tcl l. 38
  ENCRYPTED=no; N=0; PLAIN=0
  for f in "$CL"/build/src_post_encryption/*.v "$CL"/build/src_post_encryption/*.sv "$CL"/build/src_post_encryption/*.vh "$CL"/build/src_post_encryption/*.inc; do
    [ -e "$f" ] || continue
    N=$((N + 1)); grep -qa 'pragma protect begin_protected' "$f" || PLAIN=$((PLAIN + 1))
  done
  [ $N -gt 0 ] && [ $PLAIN = 0 ] && ENCRYPTED=yes
  SIZE=$(stat -c %s "$TAR")
  [ "$SIZE" -lt 5000000000 ] || fail "pacchetto di $SIZE byte: oltre il limite di S3 per un file solo (5 GB)"
  H=$(sha "$TAR"); KEY=dcp/$TAG-${H:0:12}/$TAG.Developer_CL.tar; [ "$5" = proved ] || KEY=dcp/unproved/${KEY#dcp/}
  # a file that is not what was asked for has been paid for anyway: it is saved among those that are not proved, and cannot leave them
  if [ $ENCRYPTED = "${6/checkpoint/no}" ]; then ENCRYPTED=$6
  else w="cifratura diversa da quella scelta: chiesta $6, trovata $ENCRYPTED ($PLAIN sorgenti in chiaro su $N)"; [ "$5" = unproved ] || fail "$w"; say "ERRORE|dcp|$w"; fi
  [ "$5" = unproved ] || [ $TIMING = met ] || fail "tempi violati: il file non si può dare per provato"
  say "dcp|$SIZE byte|sha256=${H:0:12}|timing=$TIMING|$5|encrypted=$ENCRYPTED ($PLAIN sorgenti in chiaro su $N)|shell=$(value shell_version)"
  [ $TIMING = met ] || say "ERRORE|dcp|tempi violati: non se ne fa un'immagine"
  printf 'sha256=%s\nsize=%s\ntiming=%s\nencrypted=%s\nconstraints=proved\ncl=%s\ntag=%s\ncommit=%s\n' "$H" "$SIZE" $TIMING $ENCRYPTED "$CL_NAME" "$TAG" "${FNX_SHA:-unknown}" > "$W/info"
  if [ "$5" = unproved ]; then put "$TAR" "$KEY" "$H" || { say "ERRORE|dcp|pacchetto NON salvato su S3"; exit 3; }; say "dcp_salvato|s3://$B/$KEY|$(( $(date +%s) - T0 )) s"; exit 0; fi
  put "$TAR" "$KEY" "$H" && put "$W/info" "$KEY.info" "$(sha "$W/info")" || { say "ERRORE|dcp|pacchetto NON salvato su S3"; exit 3; }
  say "dcp_salvato|s3://$B/$KEY|$(( $(date +%s) - T0 )) s";;
put)
  [ -f "$3" ] || fail "manca il file $3"
  [ "$(stat -c %s "$3")" -lt 5000000000 ] || fail "$3 oltre il limite di S3 per un file solo (5 GB)"
  put "$3" "$4" "$(sha "$3")" || fail "$(basename "$3") NON salvato su S3";;
esac
