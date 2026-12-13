# M4 (giro 8): secondo modo, indipendente dal Python. Dati in righe "chiave valore..." nel BEGIN.
BEGIN {
  # 1) NXP/Timesys [M4044]: totale per numero di schede, poi per scheda
  split("1 3 5", n, " "); split("90000 150000 215000", c, " ")
  for (i=1;i<=3;i++) printf "1) fai-da-te %d schede: per scheda %d $\n", n[i], c[i]/n[i]
  s=75000; printf "1) servizio 3 schede: per scheda %d $; rapporto servizio/fai-da-te %.2f; differenza %d $\n", s/3, s/150000, 150000-s
  # 2) SIGMA [M4069]: euro/ora
  split("4 8 16 32 64 128 256 512", h, " "); split("1580 2360 3600 6080 10240 17280 30720 57600", p, " ")
  for (i=1;i<=8;i++) printf "2) SIGMA %d ore: %.1f EUR/ora\n", h[i], p[i]/h[i]
  printf "2) Canonical: %.0f $/ora\n", 2400/8
  # 3) studi: rapporti
  printf "3) PortGPT 146: %.3f (4o) %.3f (5); 6.1: %.3f; regressioni %.3f; Ubuntu %.3f\n", 91/146, 92/146, 9/18, 2/18, 10/16
  m=(14.15+10.89+12.51)/3; printf "3) MigGPT: %.4f e %.4f del tempo umano; media dei due %.4f\n", 0.25/m, 0.27/m, (0.25/m+0.27/m)/2
  printf "3) GKH: giuste %d su 60\n", int(60*2/3+0.5)
  printf "3) Snyk: %d %d %d su 307\n", int(307*0.902+0.5), int(307*0.775+0.5), int(307*0.596+0.5)
  # 4) costo API: prodotto dei minimi e dei massimi
  lo=460*0.1*0.19; hi=1750*0.5*1.90
  printf "4) costo modello: %.0f - %.0f $/anno; su 25000 $: %.4f - %.4f\n", lo, hi, lo/25000, hi/25000
}
