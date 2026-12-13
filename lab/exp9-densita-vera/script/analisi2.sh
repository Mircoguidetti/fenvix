#!/bin/sh
# Prova 6, controllo indipendente (metodo 2): dal file lavori.csv scritto da analisi.py (cond,K,tipo,ritardo,ok)
# rifà con sort e awk numero di lavori, errori, p50 e p99 con l'interpolazione lineare (metodo diverso dal
# "rango più vicino" di analisi.py), anche per tipo di lavoro. Uso: sh analisi2.sh CARTELLA
D=$1
for g in $(cut -d, -f1,2 "$D/lavori.csv" | sort -u); do
  grep "^$g," "$D/lavori.csv" | cut -d, -f4,5 | sort -t, -k1,1g | awk -F, -v g="$g" '
    { v[NR]=$1; if ($2==0) e++ }
    function q(p,  h,i) { h=(NR-1)*p+1; i=int(h); return (i>=NR)? v[NR] : v[i]+(h-i)*(v[i+1]-v[i]) }
    END { printf "%-8s n=%5d errori=%3d p50=%.3f p99=%.3f max=%.3f\n", g, NR, e+0, q(.5), q(.99), v[NR] }'
done
