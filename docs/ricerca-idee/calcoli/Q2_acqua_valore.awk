# Q2 - secondo modo (indipendente dal .py): stessi dati, scritti di nuovo a mano, calcolo in awk.
# Spesa implicita = risparmio / percentuale; quota = q * risparmio. Fonti: Q2028 (Suez), Q2005 (Xylem), Q2025 (Derceto).
BEGIN {
  n=split("EMWD:300000:USD:0.11 ElPaso:620000:USD:0.10 Peel:1600000:$CAD?:0.10 EssexSuffolk:372000:GBP:0.15 Tarragona:830000:EUR:0.15", c, " ")
  print "1) spesa implicita e quote (valuta locale/anno)"
  for (i=1;i<=n;i++) { split(c[i], f, ":"); s=f[2]/f[4];
    printf "  %-14s spesa=%12.0f %s risparmio=%9.0f q20=%9.0f q30=%9.0f q50=%9.0f\n", f[1], s, f[3], f[2], 0.2*f[2], 0.3*f[2], 0.5*f[2] }
  print "3) aerazione Cuxhaven 1.1 GWh"
  split("0.10 0.15 0.20", p, " "); for (j=1;j<=3;j++) printf "  prezzo %.2f -> %.0f/anno, quota30 %.0f\n", p[j], 1.1e6*p[j], 0.3*1.1e6*p[j]
  print "4) USA 4.0 mld $ acqua+reflue"
  split("0.90 0.95", qp, " "); split("0.06 0.10 0.15", r, " ")
  for (a=1;a<=2;a++) for (b=1;b<=3;b++) { pm=4.0e9*qp[a]; printf "  pompe %.0f%% risparmio %.0f%% = %.0f M$, quota30 %.0f M$\n", qp[a]*100, r[b]*100, pm*r[b]/1e6, pm*r[b]*0.3/1e6 }
}
