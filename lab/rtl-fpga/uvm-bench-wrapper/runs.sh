#!/bin/bash
# Runs a list on one build, with run.sh of the reference bench, not changed. Usage: bash runs.sh BUILD HEX < LIST     (PAR=runs at the same time)
#   LIST: "AGENTS SEED [plusargs]" for each run. BUILD/lines/ has one file per run with the line of run.sh, BUILD/logs/ the whole output.
#   A run that already has its line is not repeated: a list that was interrupted goes on from where it was. SHOW=1 prints each line as
#   soon as its run ends.
source "$(dirname "$0")/common.sh"; B=$(cd "$1" && pwd); mkdir -p "$B/lines"
export B HEX=$2 BENCH LIMIT=${LIMIT:-14400}
xargs -P "${PAR:-4}" -L 1 bash -c 't=$(echo "$*" | tr -c "A-Za-z0-9\n" _); [ -s "$B/lines/$t" ] && exit 0
  bash "$BENCH/run.sh" "$B" "$HEX" "$@" > "$B/lines/$t.new"; mv "$B/lines/$t.new" "$B/lines/$t"; [ -z "${SHOW:-}" ] || cat "$B/lines/$t"; exit 0' run
