# W4 - rifacimento indipendente in awk (via diversa: costo per vCPU-minuto invece che per slot).
# Fonti come in W4_calcoli.py: W4016 W4020 W4001 W4022 W4003 W4033 W4034 W4042 W4052 W4053 W4017
BEGIN {
  fx = 1.0820; m = 43200
  print "== 1. ARR implicito ottobre 2026 (17x da gennaio) =="
  n = split("3.5 7.0", b, " ")
  for (i = 1; i <= n; i++) printf "base %.1f M$ -> %.1f M$ ; cent/job (90M job/sett) = %.2f\n", b[i], b[i]*17, b[i]*17e6/52/90e6*100
  printf "Sacra 50 M$ -> cent/job = %.2f\n", 50e6/52/90e6*100
  print "== 2. Prezzo per vCPU-minuto (USD) =="
  printf "GitHub 2 vCPU %.5f | 32 vCPU %.5f\n", 0.006/2, 0.082/32
  printf "Blacksmith    %.5f | %.5f\n", 0.004/2, 0.064/32
  printf "GitLab.com    %.5f | %.5f\n", 10/1000/2, 10/1000*12/32
  print "== 3. Hetzner AX102: costo per vCPU-minuto venduto =="
  c = (259 + 129/24) * fx            # $/mese
  cv = c / (32 * m)                   # $ per vCPU-minuto a uso pieno
  p = 0.004/2                         # prezzo Blacksmith per vCPU-minuto
  printf "costo/mese %.1f $ ; costo per vCPU-min a uso pieno %.6f $ ; pareggio %.1f%%\n", c, cv, cv/p*100
  split("0.10 0.20 0.35", u, " ")
  for (i = 1; i <= 3; i++) printf "uso %.0f%% -> margine %.1f%%\n", u[i]*100, (1 - cv/u[i]/p)*100
  printf "listino GitLab (0.005/vCPU-min): pareggio %.1f%%\n", cv/0.005*100
  print "== 4. GPU GEX45 contro GitHub GPU 0.052 $/min =="
  g = (214 + 209/24) * fx
  printf "pareggio %.1f%% d'uso (costo al minuto %.5f $)\n", g/m/0.052*100, g/m
  print "== 5. Bolletta d'esempio GitLab, 100k minuti =="
  printf "small %.0f | large %.0f | 2xlarge %.0f $/mese\n", 100000*0.01, 100000*0.03, 100000*0.12
}
