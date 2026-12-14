#!/bin/sh
# Secondo modo per i numeri in EUR: rifà con awk + sort (senza Python) le mediane di
#  (a) frazione di kW risparmiati = (picco naturale - picco coordinato) / somma dei picchi
#  (b) EUR in bolletta per kW di somma dei picchi = (2,29x12 x dKW annuo + 3,57 x somma dKW mesi) / somma picchi
# per ogni caso di coord_gruppi.csv, e le confronta con coord_valore_hub.csv (taglia "KIT vere" -> per kW).
# Uso: ./verifica_valore.sh > verifica_valore.out
cd "$(dirname "$0")"
TMP=$(mktemp -d)
# un file per caso, poi mediana con sort
awk -F, -v D="$TMP" 'NR>1 { k=$1 ";" $2 ";" $3; f=k; gsub(/[^A-Za-z0-9]/, "_", f)
  nome[f]=k; print ($6-$7)/$5, (2.29*12*($6-$7) + 3.57*($9-$10))/$5 > (D "/" f) }
  END { for (f in nome) print f ";" nome[f] > (D "/indice") }' coord_gruppi.csv
printf "%-75s %12s %12s %12s %12s\n" "caso (N;leva;versione)" "fa awk" "fa python" "eur/kW awk" "eur/kW py"
while IFS=';' read F N LEVA VERS; do
  fa=$(cut -d' ' -f1 "$TMP/$F" | sort -g | awk '{v[NR]=$1} END{print (NR%2)? v[(NR+1)/2] : (v[NR/2]+v[NR/2+1])/2}')
  eb=$(cut -d' ' -f2 "$TMP/$F" | sort -g | awk '{v[NR]=$1} END{print (NR%2)? v[(NR+1)/2] : (v[NR/2]+v[NR/2+1])/2}')
  py=$(awk -F, -v N="$N" -v L="$LEVA" -v V="$VERS" '$1==N && $2==L && $3==V && $4=="KIT vere" {print $6/$5, $10/$5}' coord_valore_hub.csv)
  printf "%-75s %12.5f %12.5f %12.3f %12.3f\n" "$N;$LEVA;$VERS" "$fa" "${py% *}" "$eb" "${py#* }"
done < "$TMP/indice" | sort
rm -rf "$TMP"
