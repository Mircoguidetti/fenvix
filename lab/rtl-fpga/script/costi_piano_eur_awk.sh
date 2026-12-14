#!/bin/sh
# Secondo modo indipendente: stesso conto in awk, ore scritte a mano riga per riga; poi i tetti.
F="$(dirname "$0")/../dati/listino-14-12/prezzi_price_list_api.csv"
awk -F, 'NR>1{p[$1]=$2} END{
 c=1.0855; iva=1.22
 u[3]=183*p["m7i.4xlarge"]+60*p["f2.6xlarge"]+4*p["f2.48xlarge"]
 u[4]=160*p["m7i.4xlarge"]+30*p["f2.48xlarge"]+60*p["r7i.8xlarge"]
 u[5]=40*p["f2.6xlarge"]+5*p["f2.48xlarge"]
 u[6]=10*p["f2.48xlarge"]
 for(i=3;i<=6;i++){e=u[i]*iva/c; printf "%d,%.2f,%.2f\n",i,u[i],e; su+=u[i]; se+=e}
 printf "totale,%.2f,%.2f\n",su,se
 n=split("551.59 1113.95 248.10 254.17 13.80",t," ")
 for(i=1;i<=n;i++){e=t[i]*iva/c; st+=e; printf "tetto %d: %.2f\n",i,e}
 # riserva: voci delle catene di alternative, ore scritte a mano (f2.12xlarge 3,96 $/h RIPORTATO dal listino 14/12)
 r=(10*p["r7i.8xlarge"]+4*3.96+(60+60+120)*p["m7i.4xlarge"]+15*p["f2.48xlarge"]+45*p["f2.6xlarge"]+10*p["f2.48xlarge"])*iva/c
 printf "riserva: %.2f\ntetto totale: %.2f\n",r,st+r}' "$F"
