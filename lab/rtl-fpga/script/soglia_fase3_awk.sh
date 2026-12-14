#!/bin/sh
# Secondo modo per soglia_fase3.py: stesse formule, scritte di nuovo in awk. Stampa e, t, MHz, core min, core max.
awk 'BEGIN{T=1000/(3*9.27); ne=split("1.71 2.27 3.42 4.14 4.81 5.5 6.29",E," "); split("2 5 10",S," "); split("250 375 450 500",F," ")
for(i=1;i<=ne;i++) for(j=1;j<=3;j++) for(k=1;k<=4;k++){I=5.12e6*E[i]/8; a=I/(F[k]*(T-S[j])); b=(340.9*1024-I*64/1024)/432
printf "%.2f %d %d %.0f %.0f %s\n",E[i],S[j],F[k],a,b,(a<=b?"si":"NO")}}'
