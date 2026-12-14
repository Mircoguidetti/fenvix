# Y3 - secondo modo indipendente: conta le aziende per livello (numeri interi) e lavora in mesi.
BEGIN {
  # 1. RunsOn: aziende per livello = arrotondamento di 1200 * quota [Y3013 r.55-78, Y3009 r.249-250]
  n["Starter"]=int(1200*0.79+0.5); p["Starter"]=25      # 300/12 EUR al mese
  n["Growth"]=int(1200*0.14+0.5);  p["Growth"]=75       # 900/12
  n["Scale"]=int(1200*0.06+0.5);   p["Scale"]=150       # 1800/12
  n["Enterprise"]=int(1200*0.01+0.5); p["Enterprise"]=300 # 3600/12
  tot=0; az=0
  for (k in n) { tot += n[k]*p[k]; az += n[k] }
  printf "1. RunsOn: %d aziende, %d EUR/mese -> %d EUR/anno\n", az, tot, tot*12
  printf "   medio per azienda = %.1f EUR/mese\n", tot/az
  # 2. Europa: 22%% di 24,4 M job a settimana, in job al giorno [Y3011 r.48-49]
  printf "2. Europa: %.2f M job/giorno (=%.2f M/settimana)\n", 24.4*0.22/7, 24.4*0.22
  # 3. crescita mensile composta del picco giornaliero gen->nov (10 mesi)
  g = exp(log(7.17/0.99)/10)
  printf "3. crescita picco: %.1f%% al mese per 10 mesi -> %.2f volte\n", (g-1)*100, g^10
  # 4. GPU scikit-learn in secondi: 50 $ / (0.052/60) $/s
  printf "4. scikit-learn: < %.0f secondi GPU/mese (= %.0f minuti)\n", 50/(0.052/60), 50/(0.052/60)/60
  # 5. Thoughtworks: risparmio mensile e spesa mensile prima
  printf "5. risparmio %.0f $/mese, spesa prima %.0f $/mese\n", 7800/12, (7800/12)/0.66
  # 6. rapporto ricavo per cliente Blacksmith/RunsOn in mesi e dollari (BCE 1,0820)
  printf "6. RunsOn %.1f $/mese; Blacksmith 417-833 $/mese; rapporto %.1f-%.1f\n", tot/az*1.082, (5000/12)/(tot/az*1.082), (10000/12)/(tot/az*1.082)
}
