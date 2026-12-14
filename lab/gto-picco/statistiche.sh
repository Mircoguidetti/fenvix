#!/bin/sh
# Rifà media, mediana, 10° e 90° percentile dei rapporti con sort+awk (senza numpy),
# (le colonne si leggono dalla fine perché il nome del caso contiene virgole)
# leggendo tutti i gruppi salvati da picco_gruppo.py in dati/gruppi_tutti.csv.
cd "$(dirname "$0")"
for caso in "KIT (15 min" "BDG2 (1 ora"; do
 for N in 5 10 20 30; do
  for k in 4 5 6; do
   awk -F, -v c="$caso" -v N=$N -v k=$k 'index($0,"\"" c)==1 && $(NF-4)==N {print $(NF-6+k)}' dati/gruppi_tutti.csv | sort -g |
   awk -v c="$caso" -v N=$N -v k=$k '{v[NR]=$1; s+=$1}
     function q(p,  h,i){h=(NR-1)*p+1; i=int(h); return v[i]+(h-i)*(v[i+1]-v[i])}
     END{if(NR) printf "%-12s N=%-2d %-10s gruppi=%d media=%.3f mediana=%.3f p10=%.3f p90=%.3f\n", c, N, (k==4?"anno":k==5?"mese":"bolletta"), NR, s/NR, q(0.5), q(0.1), q(0.9)}'
  done
 done
done
