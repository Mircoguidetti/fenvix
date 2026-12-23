#!/bin/bash
# Rifà le corse della corsia su lr10. Prima servono i pezzi senza stato morto (`o8-memorie/esegui.sh`, passo 6b).
# Una corsa già in risultati/ e con il suo calendario in $DISEGNI non si rifà. Uso: bash esegui.sh "PEZZI" "PROCESSI" CONF ... ; i calendari finali in $DISEGNI.
set -euo pipefail
cd "$(dirname "$0")"
PY="${FNX_STRUMENTI:?}/venv-o8/bin/python -I"
DISEGNI=${DISEGNI:-/tmp/corsia-lr10}
PEZZI=$1 PROC=$2; shift 2
manca=()
for c in "$@"; do
  IFS=: read -r p k N s <<< "$c"
  nome=p$p-k$k-N$N-s$s${SENZA:+-senza}
  [ -e "risultati/$nome.json" ] && [ -e "$DISEGNI/$nome.pkl" ] || manca+=("$c")    # senza calendario non si può ricontrollare
done
[ ${#manca[@]} = 0 ] || $PY corsia_lr10.py "$PEZZI" --o risultati --disegno "$DISEGNI" --proc "$PROC" ${SENZA:+--senza} "${manca[@]}"
$PY ricontrolla.py "$PEZZI" $(for c in "$@"; do IFS=: read -r p k N s <<< "$c"; echo "$DISEGNI/p$p-k$k-N$N-s$s${SENZA:+-senza}.pkl"; done)
