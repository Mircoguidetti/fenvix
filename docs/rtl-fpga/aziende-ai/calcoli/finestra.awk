# Secondo modo per il punto 5 di conta.py, formule riscritte: N_min = dC * f_v * f_n / (f_n - f_v); ore = N / f_n / 3600
BEGIN {
  fv=9270; cv=754.9/2
  split("18 12 8 18 13", ce, " "); split("600000 1100000 1400000 780000 1050000", fe, " ")
  split("3 2.3 2 1.4 1.25", rr, " "); split("2202 2711", cn, " ")
  for (k=1;k<=5;k++) {
    r=rr[k]; fn=r*fv; a=1e18; b=0; c=1e18; d=0
    for (j=1;j<=2;j++) {
      t=((cn[j]-cv)*fv*fn/(fn-fv))/fn/3600; if (t<a) a=t; if (t>b) b=t
      for (i=1;i<=5;i++) { n=(ce[i]*3600-cn[j])*fn*fe[i]/(fe[i]-fn); if (n<0) n=0; t=n/fn/3600; if (t<c) c=t; if (t>d) d=t }
    }
    printf "finestra r=%s: battiamo Verilator sopra %.2f-%.2f h di corsa nostra, l'emulatore sotto %.1f-%.1f h\n", (r==int(r)? sprintf("%.1f",r) : r), a, b, c, d
  }
}
