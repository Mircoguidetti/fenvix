#!/bin/sh
# Secondo modo per memoria_core.py: per ogni clock e scambio, l'efficienza massima ammessa e i core.
awk 'BEGIN{T=1000/(3*9.27);tot=340.9*1024; split("250 375 450 500",F," "); split("2 5 10",S," ")
for(k=1;k<=4;k++) for(j=1;j<=3;j++){b=0;bn=0; for(N=50;N<800;N++){c=(tot-432*N)*1024/64; if(c<=0)break; I=N*F[k]*(T-S[j]); if(c<I)I=c; e=I*8/5.12e6; if(e>b){b=e;bn=N}}
printf "%d MHz, scambio %d us: %.2f con %d core\n",F[k],S[j],b,bn}}'
