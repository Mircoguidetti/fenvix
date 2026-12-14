#!/bin/sh
# Secondo modo per tetto_spesa.py: stesse ore, conto riga per riga con awk.
# colonne: fase tipo ore_base ore_tetto
awk 'BEGIN{p["s"]=0.8064;p["a"]=1.98;p["b"]=15.84;d=300*0.08/730}
{cb[$1]+=$3*(p[$2]+d); ct[$1]+=$4*(p[$2]+d)}
END{cb[6]+=20;ct[6]+=20; for(f=3;f<=6;f++){printf "fase %d base %.2f tetto %.2f\n",f,cb[f],ct[f]; B+=cb[f];T+=ct[f]}
s3=50*0.023*7; printf "TOTALE base %.2f TETTO %.2f\n",B+s3,T+s3}' <<'D'
3 s 180 360
3 a 60 90
3 b 2 4
4 s 160 320
4 b 30 45
5 a 40 60
5 b 5 8
6 b 10 15
D
