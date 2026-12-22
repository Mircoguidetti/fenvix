#!/bin/bash
# Mutanti di a2/controllo_verdetto.awk: ognuno deve far fallire a2/prova_controllo.sh. Gira su una copia in una
# cartella temporanea; il file vero non si tocca. Righe della lista: nome, testo da cambiare, testo nuovo (tab). Uso, dalla cartella fase3a: bash a2/mutanti_controllo.sh
# La copia ha la stessa forma del repo (fase3a/a2, fase3a/risultati, fase2/numeri/dati.txt), perché verdetto.py legge
# l'obiettivo da fase2/numeri/dati.txt; prima dei mutanti la prova deve passare sulla copia non cambiata (altrimenti
# ogni mutante sembrerebbe preso: errore del giro 6, 19b/19c ALTO 1).
QUI=$(cd "$(dirname "$0")" && pwd); M=$(mktemp -d); C=$M/fase3a
mkdir -p $C/a2 $C/risultati $M/fase2/numeri
cp $QUI/prova_controllo.sh $QUI/verdetto.py $QUI/controllo_verdetto.awk $C/a2/
cp $QUI/../risultati/a2-ingresso-verdetto.txt $QUI/../risultati/a2-verdetto-controllo.txt $C/risultati/
cp $QUI/../../fase2/numeri/dati.txt $M/fase2/numeri/
bash $C/a2/prova_controllo.sh > $M/base.txt 2>&1 || { echo "FERMO: la prova non passa sulla copia non cambiata:"; cat $M/base.txt; rm -r -- "$M"; exit 2; }
echo "copia non cambiata: $(tail -1 $M/base.txt)"
presi=0; tot=0
while IFS=$'\t' read -r nome da a; do
  [ -z "$nome" ] && continue; tot=$((tot+1))
  python3 - "$QUI/controllo_verdetto.awk" "$C/a2/controllo_verdetto.awk" "$da" "$a" <<'PY' || { echo "NON APPLICATO: $nome"; continue; }
import sys
s = open(sys.argv[1]).read(); da, a = sys.argv[3], sys.argv[4]
if s.count(da) != 1 or s.replace(da, a, 1) == s:     # il testo c'è una volta sola e il mutante cambia il file
    sys.exit(1)
open(sys.argv[2], 'w').write(s.replace(da, a, 1))
PY
  if bash $C/a2/prova_controllo.sh > /dev/null 2>&1; then echo "SFUGGE $nome"; else echo "PRESO  $nome"; presi=$((presi+1)); fi
done <<'LISTA'
senza righe doppie	 || (id in vista)	
senza leggero	if (cp == "meglio" && cl != "peggio")	if (cp == "meglio")
leggero meglio	if (cp == "meglio" && cl != "peggio")	if (cp == "meglio" && cl == "meglio")
maggiore o uguale	return amin > omax ?	return amin >= omax ?
minore o uguale	amax < omin ? "peggio"	amax <= omin ? "peggio"
scelta rovesciata	if (pmin[ga] > bpmin	if (pmin[ga] < bpmin
scelta col massimo	if (pmin[ga] > bpmin || (pmin[ga] == bpmin && pmax[ga] >= bpmax))	if (pmax[ga] > bpmax || (pmax[ga] == bpmax && pmin[ga] >= bpmin))
scelta col leggero	if (pmin[ga] > bpmin || (pmin[ga] == bpmin && pmax[ga] >= bpmax))	if (lmin[ga] > blmin || (lmin[ga] == blmin && lmax[ga] >= blmax))
senza leggero <= pesante	 || $7 + 0 < $6 + 0	
tiene sempre	print tiene ?	tiene = 1; print tiene ?
END senza fermo	  if (fermo) exit 2	
senza forma dei numeri	$6 !~ num || $7 !~ num || 	
VCPL 0 accettato	if ($5 !~ /^[1-9][0-9]*$/	if ($5 !~ /^[0-9]+$/
a0 tolto dal minimo pesante	bpmin = (a0p[k] < pmin[gb]) ? a0p[k] : pmin[gb]	bpmin = pmin[gb]
a0 tolto dal minimo leggero	blmin = (a0l[k] < lmin[gb]) ? a0l[k] : lmin[gb]	blmin = lmin[gb]
solo k 80	if (!passa) tiene = 0	if (!passa && k == 80) tiene = 0
solo k 96	if (!passa) tiene = 0	if (!passa && k == 96) tiene = 0
solo divisione (a)	for (di = 1; di <= 2; di++)	for (di = 1; di <= 1; di++)
LISTA
echo "mutanti presi: $presi su $tot"
rm -r -- "$M"
[ $presi = $tot ]
