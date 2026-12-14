#!/bin/bash
# Modo 2: campione di repository pubblici attivi. Per 8 linguaggi, i 25 repo con piu' stelle
# (stelle>2000, push dopo 2026-09-01). Scarica solo .github/workflows (clone sparse, profondita' 1).
# Uscita: campione/<owner>__<repo>/ con i file; elenco in campione_repo.txt
set -u
mkdir -p campione; : > campione_repo.txt
for L in Go Python TypeScript JavaScript Java Rust Ruby PHP; do
  gh api -X GET search/repositories -f q="language:$L stars:>2000 pushed:>2026-09-01 archived:false" -f sort=stars -f per_page=25 --jq '.items[].full_name' >> campione_repo.txt
  sleep 3
done
sort -u campione_repo.txt -o campione_repo.txt
while read r; do
  d=campione/${r/\//__}
  [ -d "$d" ] && continue
  tmp=$(mktemp -d)
  if timeout 60 git clone -q --depth 1 --filter=blob:none --sparse "https://github.com/$r.git" "$tmp/r" 2>/dev/null; then
    (cd "$tmp/r" && git sparse-checkout set .github/workflows >/dev/null 2>&1)
    mkdir -p "$d"; cp "$tmp"/r/.github/workflows/*.y*ml "$d"/ 2>/dev/null
  else echo "ERRORE $r" >&2; fi
  rm -rf "$tmp"
done < campione_repo.txt
