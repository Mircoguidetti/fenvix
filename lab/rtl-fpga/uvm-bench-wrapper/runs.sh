#!/bin/bash
# Runs a list on one build, with run.sh of the reference bench, not changed. Usage: bash runs.sh BUILD HEX < LIST     (PAR=runs at the same time)
#   LIST: "AGENTS SEED [plusargs]" for each run. BUILD/lines/ has one file per run with the line of run.sh, BUILD/logs/ the whole output.
#   stdbuf: the engine writes its last line on stderr, in the same file; with whole lines it cannot fall in the middle of another.
#   A run that already has its line is not repeated, unless it was stopped from outside (exit 124, 137, 143): a list goes on from where it was. SHOW=1 prints each line as
#   soon as its run ends.
source "$(dirname "$0")/common.sh"; B=$(cd "$1" && pwd); mkdir -p "$B/lines"
export B HEX=$2 BENCH LIMIT=${LIMIT:-14400}
xargs -P "${PAR:-4}" -L 1 bash -c 't=$(echo "$*" | tr -c "A-Za-z0-9\n" _); [ -s "$B/lines/$t" ] && ! grep -qE "exit (124|137|143)$" "$B/lines/$t" && exit 0
  stdbuf -oL bash "$BENCH/run.sh" "$B" "$HEX" "$@" > "$B/lines/$t.new"; mv "$B/lines/$t.new" "$B/lines/$t"; [ -z "${SHOW:-}" ] || cat "$B/lines/$t"; exit 0' run
