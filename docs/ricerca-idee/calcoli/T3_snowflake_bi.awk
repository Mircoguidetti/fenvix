# T3 idea 1, controllo indipendente in awk (stessi dati di T3_snowflake_bi.py, scritto da capo).
# Conta: (1) a noi per cliente con spesa 100k (estremi), (2) metodo dal basso estremi,
# (3) tetto mondiale dai ricavi prodotto Snowflake [T3033].
BEGIN {
  fee = 0.25
  # (1) estremi metodo A con spesa 100000: minimo = 0.30*0.54*0.80, massimo = 0.50*0.85*0.95
  lo = 100000*0.30*0.54*0.80*fee; hi = 100000*0.50*0.85*0.95*fee
  printf "A spesa 100k: a noi %.0f - %.0f $/anno\n", lo, hi
  # (2) metodo B: caso peggiore 1 warehouse 176 h a 2$ = 4224 < 6480 di VM -> 0
  #     caso migliore 4 warehouse 720 h a 3$
  vm = 0.75*24*30*12
  best = (4*720*3*12 - vm)*fee
  worst = 1*176*2*12 - vm; if (worst < 0) worst = 0
  printf "B: a noi %.0f - %.0f $/anno (VM %.0f $/anno)\n", worst*fee, best, vm
  # (3) tetto mondiale
  r = 6.232e9
  printf "tetto: al 25%% %.2f - %.2f mld $\n", r*0.30*0.54*0.80*fee/1e9, r*0.50*0.85*0.95*fee/1e9
  # quanti clienti servono per 1 M$/anno a noi, con spesa 100k
  printf "clienti per 1 M$/anno: %.0f - %.0f\n", 1e6/hi, 1e6/lo
}
