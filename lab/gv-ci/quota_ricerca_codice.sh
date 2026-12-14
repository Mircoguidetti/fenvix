#!/bin/bash
# Modo 1: conteggi della ricerca codice di GitHub (total_count, approssimato da GitHub).
# Cosa si conta: FILE di workflow (.github/workflows) che contengono una parola. Non job, non minuti.
# Uscita: quota_ricerca_codice.tsv (query, total_count, data)
out=quota_ricerca_codice.tsv; echo -e "query\ttotal_count\tdata_utc" > $out
q=( 'runs-on'
    'runs-on services:'
    'runs-on container:'
    'runs-on "docker build"'
    'runs-on docker/build-push-action'
    'runs-on "docker compose"'
    'runs-on "docker-compose"'
    'runs-on "docker run"'
    'runs-on docker/setup-buildx-action'
    'runs-on testcontainers'
    'runs-on --privileged'
    'runs-on kind'
    'runs-on helm/kind-action' )
for x in "${q[@]}"; do
  n=$(gh api -X GET search/code -f q="path:.github/workflows $x" -f per_page=1 --jq .total_count 2>&1)
  echo -e "$x\t$n\t$(date -u +%FT%TZ)" | tee -a $out
  sleep 7
done
