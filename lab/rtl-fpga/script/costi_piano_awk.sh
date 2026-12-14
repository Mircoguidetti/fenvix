#!/bin/sh
# Secondo modo per costi_piano.py: stesse ore, scritte come coppie "risorsa ore", somma con awk.
printf 'grande 60\nsintesi 180 f2.6 60\nsintesi 160 f2.48 30\nf2.6 40 f2.48 5\nf2.48 10\n' | awk 'BEGIN{p["grande"]=2.1168;p["sintesi"]=0.8064;p["f2.6"]=1.98;p["f2.48"]=15.84}{c=0;for(i=1;i<NF;i+=2)c+=p[$i]*$(i+1);t+=c;printf "riga %d %.2f\n",NR,c}END{printf "totale %.2f\n",t}'
