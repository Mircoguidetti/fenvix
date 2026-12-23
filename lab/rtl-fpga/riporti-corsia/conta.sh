#!/bin/bash
# Secondo conto, senza Python: legge i .tsv di `conta_riporti.py --tsv` (istruzione, nome, rd, a, c, core, primo core della corsia) e conta
# legami, legami spezzati e catene spezzate. Una riga per calendario: nome legami legami_spezzati catene_spezzate.
# Uso: bash conta.sh CARTELLA_TSV
set -euo pipefail
for f in "$1"/*.tsv; do
  awk -F'\t' -v n="$(basename "$f" .tsv)" '
    { nome[$1] = $2; core[$1] = $6; if ($3 != "None") fa[$3] = $1; r[$1] = ($2 == "ADDC" || $2 == "SUBB") ? $5 : $2 == "GETC" ? $4 : ""; ultimo = $1 }
    END { for (k = 0; k <= ultimo; k++) { cat[k] = k; if (r[k] == "") continue
            p = fa[r[k]]; if (nome[p] == "SET") continue
            leg++; if (p > k) { print "ordine" > "/dev/stderr"; exit 1 }
            cat[k] = cat[p]                      # la catena si chiama come la sua prima istruzione
            if (core[k] != core[p]) { rot++; spez[cat[k]] = 1 } }
          for (x in spez) c++; print n, leg + 0, rot + 0, c + 0 }' "$f"
done
