#!/bin/sh
# Secondo modo per tetto_euro.py: ore totali per tipo di macchina, poi un solo conto.
awk 'BEGIN{x=300*0.08/730+0.005
h["sint"]=3+360+320+120+60; h["f212"]=4; p["f212"]=3.96; h["f26"]=90+60+30+45; h["f248"]=4+45+8+15+15+10; h["r7i"]=60; h["g6"]=20
p["sint"]=0.8064; p["f26"]=1.98; p["f248"]=15.84; p["r7i"]=2.1168; p["g6"]=0.8048
for(k in h){u+=h[k]*(p[k]+x)}; u+=16+50*0.023*12
printf "totale senza IVA %.2f $; con IVA %.2f $; euro %.2f\n",u,u*1.22,u*1.22/1.0820}'
