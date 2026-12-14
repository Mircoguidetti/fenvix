# T1 - secondo metodo indipendente (awk): stessi conti di T1_valore.py fatti in un altro modo.
# A) per mese (730 h) poi x12; KV in byte per token. B) GPU necessarie cercate con un ciclo.
# C) per GB (250 EUR per GB l'anno = 250.000 EUR/TB) invece che per TB.
BEGIN {
  print "== A (awk) =="
  bt = 62.5*1000/16*32                       # byte per token (KB decimali) [T1003], 32 layer [ipotesi]
  n = split("8000 32000 128000", c, " ")
  for (i=1;i<=n;i++) printf "  %d token -> %.1f GB\n", c[i], c[i]*bt/1e9
  np = split("3.00 3.38 3.90", p, " "); ns = split("0.10 0.25 0.50", s, " ")
  for (i=1;i<=np;i++) for (j=1;j<=ns;j++) {
    mese = p[i]*730*s[j]; anno = mese*12
    printf "  p=%s s=%s: %.0f $/anno, a noi %.0f\n", p[i], s[j], anno, anno/4
  }
  print "== B (awk) =="
  N = 10; nu = split("0.05 0.20 0.50", u, " ")
  for (i=1;i<=nu;i++) {
    k = 1; while (k*0.60 < N*u[i] - 1e-9) k++
    for (q=1;q<=2;q++) { pr = (q==1)?3.00:3.90
      v = (N-k)*pr*24*365
      printf "  u=%s p=%.2f: servono %d GPU, valore %.0f $/anno, a noi %.0f\n", u[i], pr, k, v, v/4 }
  }
  print "== C (awk) =="
  nt = split("2000 5000", g, " "); nr = split("0.10 0.25 0.30", r, " ")
  for (i=1;i<=nt;i++) for (j=1;j<=nr;j++) {
    gb = g[i]*r[j]; v = gb*250
    printf "  %d GB, tolto %s: %.0f GB, %.0f EUR/anno, a noi %.0f\n", g[i], r[j], gb, v, v/4 }
  for (x=1500;x<=1600;x+=100) printf "  licenza %d GB: %.0f $/GB, supporto %.0f $/GB/anno\n", x, 1500000/x, 1500000/x*0.22
}
