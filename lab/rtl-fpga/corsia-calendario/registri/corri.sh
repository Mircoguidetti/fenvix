#!/usr/bin/env bash
# Corse dei passi 1 e 4 (porte.py, vincolo.py). Uso: ./corri.sh PROCESSI < elenco   (una riga: programma argomenti)
# Ogni corsa scrive risultati/<programma>-<argomenti>.log con "# fine 0" se è andata bene.
cd "$(dirname "$0")"
PY=/home/claude/strumenti/venv/bin/python
uno() { local nome; nome=$(echo "$*" | tr ' ' '_' | tr -d '-'); echo "# $(date -Is) $*" > "risultati/$nome.log"
  "$PY" "$@" >> "risultati/$nome.log" 2>&1; echo "# fine $? $(date -Is)" >> "risultati/$nome.log"; }
export -f uno; export PY
xargs -P "${1:-3}" -L 1 bash -c 'uno "$@"' _
