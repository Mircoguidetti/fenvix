# Q2 - secondo calcolo indipendente (awk) dello stesso valore per negozio.
# Stesse fonti e ipotesi di Q2_valore_negozio.py; struttura diversa: prima i kg persi
# per negozio, poi la frazione recuperata, poi gli euro; min/max calcolati a parte.
BEGIN {
  # soglie: kg = t / GWP * 1000
  split("3922 1397", gwp, " "); split("R404A R449A", nome, " ")
  for (i = 1; i <= 2; i++) printf "soglia 500 t %s = %.1f kg; 50 t = %.1f kg\n", nome[i], 500000/gwp[i], 50000/gwp[i]
  # quote: rapporto diretto
  printf "quote 2027-29 / 2025-26 = %.3f (taglio %.1f%%)\n", 21665691/42874410, 100 - 100*21665691/42874410
  # prezzi in centesimi per evitare arrotondamenti
  p[1] = 61900/1000; p[2] = 81900/1000
  split("150 300 600", car, " "); split("0.08 0.15", per, " "); split("0.28 0.40", rid, " ")
  mn = 1e12; mx = 0
  for (c in car) for (l in per) { persi = car[c]*per[l]
    for (r in rid) for (k = 1; k <= 2; k++) { e = persi*rid[r]*p[k]; if (e < mn) mn = e; if (e > mx) mx = e } }
  printf "metodo A gas: min %.0f max %.0f EUR/negozio/anno; nostra quota %.0f-%.0f\n", mn, mx, mn/4, mx/4
  # metodo B: kg persi per negozio dalle 2.500 t
  n = 17440 + 946
  split("0.5 1.0", qh, " ")
  for (q = 1; q <= 2; q++) { kgn = 2500000/(n*qh[q])
    printf "metodo B quota_HFC=%.1f kg_persi=%.0f gas_EUR %.0f-%.0f\n", qh[q], kgn, kgn*0.28*p[1], kgn*0.40*p[2] }
  # caso medio
  g = 300*0.15*0.28*p[1]; v = 2*150; t = g + v
  printf "caso medio: gas %.0f + visite %d = %.0f; nostra quota %.0f; catena 300: %.0f\n", g, v, t, t*0.25, t*0.25*300
}
