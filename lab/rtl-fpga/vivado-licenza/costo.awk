# Secondo modo (awk, al minuto): somma minuto per minuto il costo di macchina, disco e IPv4 fino a 115 min (15 di avvio massimo + 100 di tetto).
BEGIN { per_min = (0.8064 + 300*0.08/730 + 0.005) / 60
  for (m = 1; m <= 115; m++) { tot += per_min; if (m == 45) t45 = tot }
  printf "totale massimo %.4f $ = %.2f EUR con IVA\n", tot, tot/1.0855*1.22
  printf "caso tipico 45 min: %.4f $ = %.2f EUR con IVA\n", t45, t45/1.0855*1.22 }
