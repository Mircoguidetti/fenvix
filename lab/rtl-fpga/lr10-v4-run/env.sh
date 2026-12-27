# to be sourced by the other scripts
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti} DEMO=${DEMO:-/home/claude/ext/demo} W=${W:-/tmp/lr10p}
export FERMO=$W/pinned S=$FNX_STRUMENTI
LAB=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd); PY="$S/venv-o8/bin/python -B"
mkdir -p "$W"; source "$S/ambiente.sh"
