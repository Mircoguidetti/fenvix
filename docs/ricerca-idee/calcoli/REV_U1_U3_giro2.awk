# Secondo modo (awk, interi in decimillesimi dove serve): stessi controlli di REV_U1_U3_giro2.py
BEGIN {
  kw = 0; for (m = 1; m <= 12; m++) kw += 229 + 357; kw /= 100      # somma mese per mese
  n = split("60 0 312.5 500", v, " "); v[2] = 8*312.5*0.6*0.125
  for (i = 1; i <= n; i++) printf "1) %6.1f EUR/kW -> %.2f volte\n", v[i], v[i]/kw
  printf "2) A con 0,856 e 5%%: %.0f ; con 0,856 e 5,2%%: %.0f\n", 1580*0.856*0.05*kw, 1580*0.856*0.052*kw
  b = 83 + (35+45+50+50+42)/5                       # decimillesimi di $
  cmin = 50*60/100; cmax = 80*90/100; dmin = 5*5/100; dmax = 10*10/100   # punti percentuali
  printf "4) Corbado %.0f-%.0f%%, fai-da-te %.2f-%.2f%%\n", cmin, cmax, dmin, dmax
  printf "   20%% a 1M OTP base B: %.0f - %.0f $\n", 12e6*b/10000*(cmin-dmax)/100*0.2, 12e6*b/10000*(cmax-dmin)/100*0.2
  printf "5) A con sovrapprezzi %.4f $\n", (500+b)/10000
}
