# Secondo modo: stesso scenario centrale di tetto_mercato.py, scritto da capo in awk,
# con le formule riscritte come prodotti di fattori (non copiate dal Python).
# Uso: awk -f tetto_mercato.awk
BEGIN {
  # M1: ricavi * (1-margine) * quota RAM * attesa * liberabile * commissione
  split("420e6 0.55 0.75 0.72 0.40", a, " ")
  prod = 1; for (i = 1; i <= 5; i++) prod *= a[i]
  printf "M1 centrale: risparmio %.2f M$/anno, incasso %.2f M$/anno\n", prod/1e6, prod*0.175/1e6

  # M2: avvii/giorno * ore di vita * GiB * giorni = GiB-ore/anno
  gibh = 33e6 * (10/60) * 1.0 * 365
  risp = gibh * 0.72 * 0.40 * 0.0078 * (420/120)
  printf "M2 centrale: GiB-ore %.2f mld, risparmio %.2f M$/anno, incasso %.2f M$/anno\n", gibh/1e9, risp/1e6, risp*0.175/1e6

  # Piccolo builder, 700 e 1250 $/mese
  n = split("700 1250", s, " ")
  for (i = 1; i <= n; i++) {
    r = s[i] * 0.77 * 0.72 * 0.40
    printf "Builder %d $/mese: risparmio %.0f $/mese, incasso %.0f $/mese\n", s[i], r, r*0.175
  }
}
