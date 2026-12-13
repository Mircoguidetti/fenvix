#!/bin/sh
# Metodo 2 (indipendente dal Python): prezzi ribattuti dalle fonti, calcolo per giorno con awk,
# tetto mensile applicato giorno per giorno (un "mese" = 730 ore = 30,4167 giorni), dischi a 0,10 $/GiB-mese.
awk 'BEGIN{
  # A) T5 GKE: costo di un giorno
  gn = (2*0.13402284 + 0.194236)*24          # nodi
  gd = 3*100*0.10/30.4167                     # dischi a 0,10 $/GiB-mese
  gg = 0.10*24                                # gestione lorda
  gc = 74.40/31                               # credito al giorno (mese di 744 ore = 31 giorni)
  for (s=1; s<=2; s++) { n=7*s; lib=0; usa=0
    for (i=1;i<=n;i++){ lib+=gn+gd+(gg>gc?gg-gc:0); usa+=gn+gd+gg }
    printf "A %d sett.: credito libero %.2f $, credito gia usato %.2f $\n", s, lib, usa }
  # B) due CCX23 e C) AX42: si somma giorno per giorno e si azzera il contatore del tetto ogni 30,4167 giorni
  split("6.5 10.5", sb, " "); split("3 5", sc, " ")
  for (k=1;k<=2;k++){ printf "B %s sett.: %.2f EUR\n", sb[k], 2*(tetto(0.1178, 86.49, sb[k]*7) + 0.50*sb[k]*7/30.4167) }
  for (k=1;k<=2;k++){ printf "C %s sett.: %.2f EUR\n", sc[k], tetto(0.1586, 99.00, sc[k]*7) + 49 }
}
function tetto(eh, cap, giorni,   tot, mese, g, quota, spesi, c){ tot=0; mese=0; g=0; spesi=0
  while (g < giorni) { quota = (giorni-g >= 1/24 ? 1/24 : giorni-g)   # passo di un ora
    if (mese >= 30.4167) { mese = 0; spesi = 0 }
    c = eh*24*quota; if (spesi + c > cap) c = (cap - spesi > 0 ? cap - spesi : 0)
    spesi += c; tot += c; mese += quota; g += quota }
  return tot }'
