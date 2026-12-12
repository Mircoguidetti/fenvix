#!/usr/bin/env bash
# Secondo modo per i conti dell'esperimento 1 (indipendente da analisi.py).
# Tempi: dai TSV di verifica_tempi.sh. RAM: somma per processo ricalcolata dai campi "per" dei JSON.
D="${1:-risultati}"
awk -F'\t' 'FNR>1 && $4=="ok"{print FILENAME": avvio "$2" ms, pronto "$3" ms"}' "$D"/verifica_tempi_caldo.tsv "$D"/verifica_tempi_freddo.tsv
for f in "$D"/caldo*.json "$D"/freddo*.json; do
  # somma i pss_kib e rss_kib delle righe dei singoli processi (quelle con "pid")
  tr -d ' \n' < "$f" | grep -o '{"pid":[^}]*}' | awk -v f="$f" -F'[:,}]' '{r+=$6; p+=$8} END{printf "%s: RSS %.1f MiB, PSS %.1f MiB (somma di %d processi)\n", f, r/1024, p/1024, NR}'
done
