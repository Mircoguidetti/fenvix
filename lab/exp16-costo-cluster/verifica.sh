#!/bin/sh
# Metodo 2 (indipendente dal Python): prezzi ribattuti dalle fonti, awk, ora per ora con contatori interi.
# Tetto di Hetzner per mese di calendario: si prova ogni ora di partenza nel mese (0-729, mese = 730 ore)
# e si tengono la spesa minima e massima. GKE: costo di un giorno moltiplicato, con il credito di gestione al giorno.
awk 'BEGIN{
  gn = (2*0.13402284 + 0.194236)*24; gd = 3*100*0.10/30.4167; gg = 0.10*24; gc = 74.40/31
  for (s=1; s<=2; s++) { n=7*s; lib=0; usa=0
    for (i=1;i<=n;i++){ lib+=gn+gd+(gg>gc?gg-gc:0); usa+=gn+gd+gg }
    printf "A %d sett.: credito libero %.2f $, credito gia usato %.2f $\n", s, lib, usa }
  split("1092 1764", hb, " "); split("504 840", hc, " "); split("504 840", hd, " ")
  for (k=1;k<=2;k++){ intervallo(0.1178, 86.49, hb[k]); printf "B %d ore: %.2f / %.2f EUR\n", hb[k], 2*(LO+0.50*hb[k]/730), 2*(HI+0.50*hb[k]/730); T[k]+= (k==1? 2*(LO+0.50*hb[k]/730) : 2*(HI+0.50*hb[k]/730)) }
  for (k=1;k<=2;k++){ intervallo(0.1586, 99.00, hc[k]); printf "C %d ore: %.2f / %.2f EUR\n", hc[k], LO+49, HI+49; T[k]+= (k==1? LO+49 : HI+49) }
  for (k=1;k<=2;k++){ intervallo(0.1178, 86.49, hd[k]); printf "D %d ore: %.2f / %.2f EUR\n", hd[k], LO+0.50*hd[k]/730, HI+0.50*hd[k]/730; T[k]+= (k==1? LO+0.50*hd[k]/730 : HI+0.50*hd[k]/730) }
  printf "Totale B+C+D: %.2f-%.2f EUR\n", T[1], T[2]
}
function intervallo(eh, cap, ore,   p, h, pos, mese, tot){ LO=1e9; HI=0
  for (p=0; p<730; p++) { tot=0; mese=0; pos=p
    for (h=0; h<ore; h++) { if (pos==730) { tot+= (mese*eh<cap? mese*eh : cap); mese=0; pos=0 }
      mese++; pos++ }
    tot += (mese*eh<cap? mese*eh : cap)
    if (tot<LO) LO=tot; if (tot>HI) HI=tot } }'
