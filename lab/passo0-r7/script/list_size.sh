#!/bin/bash
# Secondo modo per la codifica c) di list_size.py, in awk: pagina, bersaglio ordinati; varint delle differenze.
f=$1
awk 'BEGIN{P=2097152;pg=0;u=0} $1=="O"{if(u+$3>P){pg++;u=0};u+=$3;next} $1=="R"{print pg, $2}' "$f" | sort -u -k1,1n -k2,2n -S 2G > /tmp/ls.$$
base=$(sort -k2,2n /tmp/ls.$$ | head -1 | awk '{printf "%.0f", int($2/2097152)*2097152}')
awk -v base="$base" '
function vl(x,  n){n=1; while(x>=128){x=int(x/128); n++}; return n}
{ if($1!=pg || NR==1){prev=base; pg=$1}; d=int(($2-prev)/8); tot+=vl(d); prev=$2; n++ }
END{printf "voci %d byte_varint %d byte_per_voce %.3f\n", n, tot, tot/n}' /tmp/ls.$$
rm -f /tmp/ls.$$
