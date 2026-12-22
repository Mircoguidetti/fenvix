#!/bin/sh
# python e awk danno le stesse righe, uguali a quelle salvate: conti interi e un caso per ogni scelta possibile. Uso: sh prova_casi.sh
cd "$(dirname "$0")" || exit 1
casi() {
  while read -r m; do "$@" "$m"; done <<'FINE'
250 250 60 40 0 0
225 250 40 40 0 5
250 250 60 60 0 5
250 250 80 80 0 0
230 250 100 100 0 0
150 170 100 100 0 10
150 150 40 20 0 0
154 200 40 20 0 0
FINE
}
py() { echo "$1: $(python3 conti_d4.py $1)"; }
aw() { echo "$1: $(awk -v misure="$1" -f conti_d4.awk)"; }
t=$(mktemp -d) || exit 1
trap 'rm -r "$t"' EXIT
casi py > "$t/py"; casi aw > "$t/awk"
python3 conti_d4.py > "$t/conti_py"; awk -f conti_d4.awk > "$t/conti_awk"
[ "$1" = salva ] && { cp "$t/py" casi.txt; cp "$t/conti_py" risultato.txt; }
diff "$t/py" "$t/awk" && diff casi.txt "$t/py" && diff "$t/conti_py" "$t/conti_awk" && diff risultato.txt "$t/conti_py" && echo "tutto uguale"
