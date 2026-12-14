# Y1 rifatto in awk, per un'altra strada: tempi in giorni (non mesi), prezzi per vCPU-minuto
# (non per vCPU-mese), tetto illustrativo come prodotto unico. Stesse fonti di Y1_calcoli.py.
function giorni(a,m,g){ # giorni dal 1/1/2000, mesi da 30,44 giorni
  return (a-2000)*365.25 + (m-1)*30.4375 + g }
BEGIN{
  print "== 1. Tempi (in giorni, poi /30,44) =="
  f = giorni(2024,1,1)
  printf "Blacksmith -> sticky disk: %.0f giorni = %.1f mesi\n", giorni(2024,11,1)-f, (giorni(2024,11,1)-f)/30.4375
  printf "Blacksmith -> 1 M$ ARR: %.1f mesi\n", (giorni(2025,2,1)-f)/30.4375
  printf "Blacksmith -> 3,5 M$ ARR: %.1f mesi\n", (giorni(2025,9,1)-f)/30.4375
  printf "Blacksmith -> ~40 dipendenti: %.1f mesi\n", (giorni(2026,10,1)-f)/30.4375
  printf "Depot lancio -> runner GHA: %.1f mesi\n", (giorni(2024,8,1)-giorni(2022,7,1))/30.4375
  print ""
  print "== 2. Booking =="
  printf "job/mese per sviluppatore: %.0f\n", 1e7/3000
  printf "compute prima (CPU-ore/mese): %.0f\n", 11700/0.17
  print ""
  print "== 3. Prezzi per vCPU-minuto (USD) =="
  eur=1.0820; gbp=1.0820/0.83505;  # BCE 11/12/2026 [W4053 r.15, r.19]
  mm=30*24*60
  printf "GitLab hosted: %.6f\n", 0.010/2
  printf "RocketRunner small (tetto): %.6f\n", 14.58/2/mm
  printf "Stackhero 32 vCPU: %.6f\n", 399*gbp/32/mm
  printf "Hetzner AX102 per thread: %.6f\n", (259+129/24)*eur/32/mm
  printf "rapporto GitLab / Hetzner (a uso pieno): %.1f volte\n", (0.010/2)/((259+129/24)*eur/32/mm)
  print ""
  print "== 4. Tetto illustrativo (M$/anno) =="
  split("0.01 0.05 0.10",q," "); split("5000 10000",s," ")
  for(i=1;i<=3;i++) for(j=1;j<=2;j++) printf "%.2f x 10682 x %d = %.2f\n", q[i], s[j], q[i]*10682*s[j]/1e6
  printf "ricavo/cliente Blacksmith: %.0f - %.0f $/anno\n", 50e6/10000, 50e6/5000
  print ""
  print "== 5. Server prima versione =="
  printf "4 AX102: %d EUR/mese, %d attivazione\n", 4*259, 4*129
  printf "pareggio solo server: %.2f%% d'uso (96 vCPU a 0,005 $/min)\n", 4*259*eur/(96*0.005*mm)*100
  print ""
  print "== 6. Prova piu' piccola =="
  printf "AX102 1 settimana: %.2f EUR; AX42: %.2f EUR\n", 129+0.415*168, 49+0.1586*168
}
