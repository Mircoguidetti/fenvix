#!/bin/bash
# Tutto il conto. Uso: bash corri.sh CARTELLA_TSV [PROCESSI]    Chip in /tmp/multi1/multi.fnx e /tmp/sr1/dt.fnx (vedi README.md). Una riga per corsa.
# Tempo STIMATO: circa un'ora con 4 CPU, 0,3 GB per processo. Una corsa già in risultati/ e con i suoi .tsv nella cartella non si rifà.
set -euo pipefail
cd "$(dirname "$0")"
. "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
export T=$1 PY="$FNX_STRUMENTI/venv-o8/bin/python -I -B"
una() { set -euo pipefail; local f="risultati/$1$(case "${2:-}" in --vincolo) echo "-$3-n${5:-4}";; --da-capo) echo -dacapo;; esac).json"
  [ -e "$f" ] && compgen -G "$T/$(basename "$f" .json)-[0-9]*.tsv" > /dev/null || $PY conta_riporti.py "$@" --o risultati --tsv "$T" | { grep -v '^{' || :; }; }
export -f una
xargs -P "${2:-4}" -L 1 bash -c 'una "$@"' _ <<L
m1_k16_Lf2_s2
m1_k16_Lf2_s2 --vincolo gruppo
m1_k16_Lf2_s2 --vincolo gruppo --ncop 2
m1_k16_Lf2_s2 --vincolo gruppi2
m1_k16_Lf2_s2 --da-capo
m1_k4_Lf2_s2
sr1_k64_Lf2_s2
sr1_k64_Lf4_s4
sr1_k64_Lf2_s2_nf16
sr1_k64_Lf2_s2_dagruppo
sr1_k64_Lf2_s2 --vincolo gruppo
sr1_k64_Lf2_s2 --vincolo gruppi2
sr1_k64_Lf2_s2 --da-capo
sr1_k64_Lf4_s4 --da-capo
L
bash conta.sh "$T" > risultati/conto-awk.txt
# il conto di Python e quello di awk devono essere uguali, calendario per calendario, e le corse devono esserci tutte
jq -r '.corsa as $c | .calendari | to_entries[] | "\($c)-\(.key) \(.value.legami) \(.value.legami_spezzati) \(.value.catene_spezzate)"' risultati/*.json | sort > "$T/python.txt"
[ "$(ls risultati/*.json | wc -l)" = 14 ] || { echo "corse mancanti"; exit 1; }
diff "$T/python.txt" <(sort risultati/conto-awk.txt) && echo "i due conti sono uguali: $(wc -l < "$T/python.txt") calendari"
