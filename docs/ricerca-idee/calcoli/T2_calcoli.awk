# T2 - secondo modo (awk). Uso: awk -f T2_calcoli.awk
# Cosa e' davvero indipendente e cosa no (rilievo M1 della revisione):
# - Idea A, spesa x quota: SOLO controllo aritmetico di T2_calcoli.py (stessa formula).
# - Idea A, parco gia' pagato: CONTROLLO dell'integrazione nel tempo, NON metodo indipendente (giro 2 della
#   revisione, rilievo M4): stesso modello della formula Python (capacita' x (1+k), stessi k, g e prezzi), qui
#   simulato mese per mese per 3 anni. Un metodo davvero indipendente richiede un ingresso diverso per k (una
#   misura del guadagno del mix sul traffico vero): non esiste nelle fonti (Spheron e' illustrativo [T2004],
#   HMA-Serve e' "fino a" su modelli 4-32B [T2005]). Con g <= k il valore non dipende da k: decidono g (ipotesi)
#   e il prezzo della capacita' evitata. Dichiarato: NON indipendente.
# - Idea B: FONTE DIVERSA (Accenture: >1 mld $ rinviati per un anno su 100 MW [T2035]) contro Occam in Python.
# - Idea C: stessa formula di Python (minuti x prezzo al minuto); l'ingresso diverso e' solo il listino [T4005].
#   Un metodo davvero indipendente richiede i minuti per job del cliente: non li ho. Dichiarato.
BEGIN {
  ore = 8760; u = 0.80; q = 0.25
  print "IDEA A (awk), controllo aritmetico: risparmio = n * (prezzo*f) * ore * utilizzo"
  split("1.17 2.86 4.29", p, " "); split("0.10 0.25 0.39", f, " "); split("32 128 512", n, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) for (k = 1; k <= 3; k++) {
    tot = n[i] * p[j] * f[k] * ore * u
    printf "  %4d GPU, %.2f $/h, f=%.2f: %12.0f $/anno, nostro %10.0f\n", n[i], p[j], f[k], tot, tot*q
  }
  print "IDEA A (awk), parco gia' pagato: simulazione mensile 36 mesi, 128 H100 all'inizio"
  print "  la domanda cresce g all'anno (composto mese per mese); quando supera la capacita' si aggiungono H100."
  print "  Con il mix la capacita' e' (1+k) volte. Si conta la media annua delle GPU-ora aggiunte evitate."
  split("0.10 0.25 0.64", kk, " "); split("0 0.20 0.50", gg, " ")
  for (a = 1; a <= 3; a++) for (b = 1; b <= 3; b++) {
    k = kk[a]; g = gg[b]; N = 128; dom = N; agg0 = 0; agg1 = 0; ev = 0
    for (m = 1; m <= 36; m++) {
      dom = dom * (1+g)^(1/12)
      x0 = dom - N; if (x0 < 0) x0 = 0                 # H100 da aggiungere senza mix
      x1 = dom - N*(1+k); if (x1 < 0) x1 = 0           # con mix
      x0 = int(x0 + 0.999); x1 = int(x1 + 0.999)
      ev += (x0 - x1) * 730 * u                        # GPU-ora evitate nel mese
    }
    ev = ev / 3                                        # media per anno
    printf "  k=%.2f g=%.2f: GPU-ora evitate %8.0f/anno -> %9.0f $ (TCO 1,17) - %9.0f $ (affitto 2,86), nostro %8.0f - %8.0f\n", k, g, ev, ev*1.17, ev*2.86, ev*1.17*q, ev*2.86*q
    printf "           regola GPU proprie, capacita' nuova al costo per token B200 (H100/6,3 - H100/4,2 [T4007]): %8.0f - %8.0f $, nostro %7.0f - %7.0f\n", ev*1.17/6.3, ev*1.17/4.2, ev*1.17/6.3*q, ev*1.17/4.2*q
  }
  print "IDEA B (awk): Accenture >1 mld $/anno per 100 MW => >10 M$ per MW-anno [T2035] (ricavi lordi)"
  split("5 20 100", mw, " "); split("6 24", mesi, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++)
    printf "  %4d MW, %2d mesi%s: ricavi rinviati > %8.1f M$\n", mw[i], mesi[j], (mesi[j]==24?" (con batteria)":""), mw[i] * 10 * mesi[j] / 12
  print "IDEA C (awk): 1,75 M min/mese [T2016] x listino runner Linux GitHub [T4005] x quota evitata"
  split("0.002 0.006 0.012 0.022", pm, " "); split("1 2 4 8", co, " "); split("0.20 0.50", e, " ")
  for (i = 1; i <= 4; i++) for (j = 1; j <= 2; j++) {
    v = 1750000 * 12 * pm[i] * e[j]
    printf "  %d core, evitati %.0f%%: %9.0f $/anno, nostro %8.0f\n", co[i], e[j]*100, v, v*q }
}
