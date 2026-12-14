# T2 - secondo modo indipendente (awk). Uso: awk -f T2_calcoli.awk
# Idea A: risparmio per GPU-ora * ore, e conto per token con i $/Mtok arrotondati pubblicati [T2004].
# Idea B: fonte diversa (Accenture: >1 mld $ di ricavi rinviati per anno su 100 MW [T2035]).
# Idea C: parte dalla quota in dollari dichiarata (3.500 $/mese [T2016]), non dai minuti.
BEGIN {
  ore = 8760; u = 0.80; q = 0.20
  print "IDEA A (awk): risparmio = n * (prezzo*f) * ore * utilizzo"
  split("1.17 2.86 4.29", p, " "); split("0.10 0.25 0.39", f, " "); split("32 128 512", n, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 3; j++) for (k = 1; k <= 3; k++) {
    risp_ora = p[j] * f[k]                       # dollari risparmiati per GPU-ora
    tot = n[i] * risp_ora * ore * u
    printf "  %4d GPU, %.2f $/h, f=%.2f: %12.0f $/anno, nostro %10.0f\n", n[i], p[j], f[k], tot, tot*q
  }
  print "IDEA A (awk), conto per token con 0,89 e 0,54 $/Mtok pubblicati [T2004]:"
  for (i = 1; i <= 3; i++) {
    tok = n[i] * 800 * 3600 * ore * u           # 800 tok/s per H100 (3200/4) [T2004]
    risp = tok / 1e6 * (0.89 - 0.54)
    printf "  %4d GPU: risparmio %12.0f $, nostro %10.0f $\n", n[i], risp, risp*q
  }
  print "IDEA B (awk): Accenture >1 mld $/anno per 100 MW => >10 M$ per MW-anno [T2035]"
  split("5 20 100", mw, " "); split("6 24", mesi, " ")
  for (i = 1; i <= 3; i++) for (j = 1; j <= 2; j++)
    printf "  %4d MW, %2d mesi: ricavi rinviati > %8.1f M$\n", mw[i], mesi[j], mw[i] * 10 * mesi[j] / 12
  print "IDEA C (awk): quota GitHub 3.500 $/mese [T2016] * 12 * f"
  split("0.20 0.35 0.50", g, " ")
  for (i = 1; i <= 3; i++) printf "  evitati %.0f%%: %8.0f $/anno, nostro %6.0f\n", g[i]*100, 3500*12*g[i], 3500*12*g[i]*q
}
