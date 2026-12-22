#!/bin/bash
# lr10-fnxir, punto 4: da un'uscita di misura_lr10.py (matrici) e una di pezzi_lr10.py riassumi (VCPL) al t_x e ai margini di
# fase3a/conto (otto.py e otto.awk, da fuori), con la corsa AWS del 21/12 e la taratura salvate in fase3a/risultati.
# Uso: matrice_otto.sh ATT.txt VCPL.txt MATRICE USCITA.txt      MATRICE = coppie (oggi) | pacchi_a (stretti impacchettati)
set -e
QUI=$(cd "$(dirname "$0")" && pwd); R=$QUI/../fase3a
T=$(mktemp -d)
{ grep -E '^vcpl(_senza_sposta)? ' "$2"; sed -n "s/^$3_da_/coppie_da_/p" "$1"; } > $T/in.txt
{ echo "# $3 di $(basename "$1"), VCPL di $(basename "$2")"
  python3 $R/conto/otto.py $R/risultati/corsa-21-12.txt $R/risultati/taratura.txt --matrice $T/in.txt | grep -v 'lr10'; } > "$4"
rm -r $T
grep -E 'PCIM diretto: t_x|questa compilazione.*PCIM' "$4"
