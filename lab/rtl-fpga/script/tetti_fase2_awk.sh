#!/bin/sh
# Secondo modo per tetti_fase2.py, con awk: efficienza via logaritmi decimali, soglia scritta come prezzo netto per kHz.
grep -v '^#' "$1" | awk -F, '
NR>1 && $1=="manticore" { c=225*475e6/($4*1e3)/($3*1e3); L+=log(c)/log(10); n++; if (min==""||c<min) min=c }
NR>1 && $1=="soc" { I[$2]=$3*1e6 }
END {
  e["media"]=10^(L/n); e["migliore"]=min; uno["lr10"]=0.45; uno["sr15"]=0.43; ch=0.714/8
  split("1 1 8", nf, " "); split("225 398 398", nc, " "); split("1.98 1.98 15.84", pr, " "); split("12 12 96", ho, " ")
  for (s in I) for (j=1;j<=3;j++) for (k in e) {
    ist=I[s]*e[k]; soglia=uno[s]*(pr[j]-ho[j]*ch)/ch; calc=nf[j]*nc[j]*475e6/ist/1e3
    fuori=ist*8-nf[j]*340.9e6/8; hbm=(fuori<=0)?1e9:nf[j]*460e9/fuori/1e3
    printf "%s %dx%d %s soglia %.2f calcolo %.2f hbm %.2f istrM %.1f com_e %.2f %s\n", s, nf[j], nc[j], k, soglia, calc, (hbm>=1e9?-1:hbm), ist/1e6, nf[j]*nc[j]*4096/1e6, ((calc<hbm?calc:hbm)>=soglia?"passa":"NO") }
}' | sort
