#!/bin/sh
# Secondo calcolo indipendente (awk) dei rapporti, sugli stessi gruppi salvati da picco_gruppo.py
cd "$(dirname "$0")"
awk -v POOL=KIT2016 -v FMT=kit -f verifica.awk campione_gruppi.csv dati/kit50/LoadProfile_20IPs_2016.csv
awk -v POOL=KIT2017 -v FMT=kit -v SALTA="LG 28" -f verifica.awk campione_gruppi.csv dati/kit50/LoadProfile_30IPs_2017.csv
awk -v POOL=BDG2_ -v FMT=bdg -f verifica.awk campione_gruppi.csv dati/bdg2_2017_pulito.csv
