#!/bin/sh
# Secondo modo per quota_standard.py: giorni di macchina in piu delle sintesi (fase 3 330 h su 3 m7i, fase 4 220 h su 4).
awk 'BEGIN{for(m=3;m>=1;m--){m3=(m<3?m:3); e=(330/m3-330/3+220/m-220/4)/24; printf "%d macchine: +%.2f g\n",m,e}}'
