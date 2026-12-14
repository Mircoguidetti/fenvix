# T1 - CONTROLLO ARITMETICO di T1_valore.py (awk); dal giro 3 controlla A, B, C0, C1, C2 (per GB) e TUTTE le righe di R. NON e' un metodo indipendente: stesse formule e stessi
# ingressi, scritti in un altro ordine (giro 2 della revisione, rilievo B7). I secondi modi indipendenti sono
# T1_indipendente.awk (B, simulazione minuto per minuto) e T1_ritenzione.awk (A, tempo-GPU con costo della HBM).
# A) per mese (730 h) poi x12; KV in byte per token. B) GPU necessarie cercate con un ciclo, MENO la RAM.
# C0) per GB (250 EUR per GB l'anno = 250.000 EUR/TB) invece che per TB. R) regola delle GPU proprie.
BEGIN {
  print "== A (awk) =="
  bt = 62.5*1000/16*32                       # byte per token (KB decimali) [T1003], 32 layer [ipotesi]
  n = split("8000 32000 128000", c, " ")
  for (i=1;i<=n;i++) printf "  %d token -> %.1f GB\n", c[i], c[i]*bt/1e9
  np = split("1.17 3.00 3.38 3.90", p, " "); ns = split("0.10 0.25 0.50", s, " ")
  for (i=1;i<=np;i++) for (j=1;j<=ns;j++) {
    mese = p[i]*730*s[j]; anno = mese*12
    printf "  p=%s s=%s: %.0f $/anno, a noi %.0f\n", p[i], s[j], anno, anno/4
  }
  print "== B (awk) =="
  N = 10; nu = split("0.05 0.20 0.50", u, " "); ram = 10*16*(3066.99/64)/3   # RAM 160 GB in 3 anni [T4001]
  for (i=1;i<=nu;i++) {
    k = 1; while (k*0.60 < N*u[i] - 1e-9) k++
    for (q=1;q<=3;q++) { pr = (q==1)?1.17:((q==2)?3.00:3.90)
      v = (N-k)*pr*24*365 - ram
      printf "  u=%s p=%.2f: servono %d GPU, valore %.0f $/anno, a noi %.0f\n", u[i], pr, k, v, v/4 }
  }
  print "== C (awk) =="
  nt = split("2000 5000", g, " "); nr = split("0.10 0.25 0.30", r, " ")
  for (i=1;i<=nt;i++) for (j=1;j<=nr;j++) {
    gb = g[i]*r[j]; v = gb*250
    printf "  %d GB, tolto %s: %.0f GB, %.0f EUR/anno, a noi %.0f\n", g[i], r[j], gb, v, v/4 }
  for (x=1500;x<=1600;x+=100) printf "  licenza %d GB: %.0f $/GB, supporto %.0f $/GB/anno\n", x, 1500000/x, 1500000/x*0.22
  print "== R (awk): regola GPU proprie =="
  printf "  energia per GPU spenta: %.0f-%.0f $/anno [T5005, T5006]\n", 0.350*24*365*0.0952, 0.700*24*365*0.1427
  printf "  ora-H100 al costo per token B200: %.3f-%.3f $/h [T4007]\n", 1.17/6.3, 1.17/4.2
  for (lib=9; lib>=1; lib-=8) printf "  T1-B liberate %d: domanda che cresce %.0f (RTX PRO 6000) - %.0f (H100) $/anno\n", lib, lib*0.68*24*365-ram, lib*1.17*24*365-ram
  # (giro 3, rilievo B7) ora controlla TUTTE le righe di R e la sezione C1, non solo 2 righe
  elo = 0.350*24*365*0.0952; ehi = 0.700*24*365*0.1427
  for (j=1;j<=2;j++) { ss = (j==1)?0.10:0.50
    printf "  T1-A s=%.2f: ferma %.0f-%.0f (a noi %.0f-%.0f); cresce B200 %.0f-%.0f (a noi %.0f-%.0f); H100 %.0f (a noi %.0f)\n", ss, ss*elo, ss*ehi, ss*elo/4, ss*ehi/4, ss*8760*1.17/6.3, ss*8760*1.17/4.2, ss*8760*1.17/6.3/4, ss*8760*1.17/4.2/4, ss*8760*1.17, ss*8760*1.17/4 }
  nl = split("9 7 6 5 1 1", L, " ")
  for (j=1;j<=nl;j++) printf "  T1-B liberate %d: ferma %.0f / %.0f; cresce %.0f - %.0f, a noi %.0f - %.0f\n", L[j], L[j]*elo-ram, L[j]*ehi-ram, L[j]*0.68*8760-ram, L[j]*1.17*8760-ram, (L[j]*0.68*8760-ram)/4, (L[j]*1.17*8760-ram)/4
  print "== C1 (awk): cliente Runtime, RAM tolta / anni =="
  for (i=1;i<=2;i++) for (rr=1;rr<=2;rr++) for (a=3;a<=5;a+=2) { gb = g[i]*((rr==1)?0.10:0.30); v = gb*3066.99/64/a
    printf "  %d GB, tolto %d GB, %d anni: %.0f $/anno, a noi %.0f\n", g[i], gb, a, v, v/4 }
}
