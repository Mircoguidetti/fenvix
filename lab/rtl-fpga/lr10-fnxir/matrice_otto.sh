#!/bin/bash
# lr10-fnxir, punto 4: da un'uscita di misura_lr10.py (matrici) e una di pezzi_lr10.py riassumi (VCPL) al t_x e ai margini di
# fase3a/conto, da fuori, nei due modi (otto.py e otto.awk: devono dare gli stessi t_x e margini), con la corsa AWS del
# 21/12 e la taratura salvate in fase3a/risultati. Le righe "lr10" di otto.py (byte del 64 core x 3,32) si tolgono: qui i
# byte sono di lr10 davvero.
# Uso: matrice_otto.sh ATT.txt VCPL.txt MATRICE USCITA.txt      MATRICE = coppie (oggi) | pacchi_a (stretti impacchettati)
set -e
QUI=$(cd "$(dirname "$0")" && pwd); R=$QUI/../fase3a; T=$(mktemp -d); trap 'rm -r $T' EXIT
{ grep -E '^vcpl(_senza_sposta)? ' "$2"; sed -n "s/^$3_da_/coppie_da_/p" "$1"; } > $T/in.txt
python3 $R/conto/otto.py $R/risultati/corsa-21-12.txt $R/risultati/taratura.txt --matrice $T/in.txt | grep -v 'lr10' > $T/py.txt
awk -v dati=$QUI/../fase2/numeri/dati.txt -v matrice=$T/in.txt -f $R/conto/otto.awk $R/risultati/taratura.txt \
  $R/risultati/corsa-21-12.txt > $T/awk.txt
righe() { grep -E '^(PCIM diretto|con l.host|  questa compilazione)' $1 | sed 's/ (STIMATO.*//; s/ \[.*//'; }
diff <(righe $T/py.txt) <(righe $T/awk.txt) > $T/diff.txt || { echo "otto.py e otto.awk DIVERSI:"; cat $T/diff.txt; exit 1; }
{ echo "# $3 di $(basename "$1"), VCPL di $(basename "$2"); otto.awk: $(righe $T/awk.txt | wc -l) righe uguali"
  if grep -q '^spostamento_non_fatto' "$2" && [ "$(sed -n 's/^vcpl //p' "$2")" = "$(sed -n 's/^vcpl_senza_sposta //p' "$2")" ]; then
    echo "# lo spostamento non è stato fatto: le righe 'con lo spostamento' hanno lo stesso VCPL di quelle senza"; fi
  cat $T/py.txt; } > "$4"
grep -E '^#|PCIM diretto: t_x|questa compilazione.*PCIM' "$4"
