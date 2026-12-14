#!/usr/bin/awk -f
# Q4 - secondo metodo, indipendente da Q4_costo_prova.py:
#  - prezzi riscritti a mano dal file prezzi AWS [Q4026] (US East N. Virginia, Linux, on-demand, 2026-12-11);
#  - il costo si ottiene sommando ORA PER ORA il costo di ogni singola istanza accesa (non ore x prezzo per fase);
#  - il valore per cliente si ottiene sommando MESE PER MESE (730 h) e GPU per GPU, partendo dal prezzo per GPU
#    ricavato da p5.4xlarge (1 H100), non da p5.48xlarge/8 come nel Python.
# Uso: awk -f Q4_costo_prova.awk
BEGIN {
  P["p5.4xlarge"]   = 6.88
  P["p5.48xlarge"]  = 55.04
  P["g6e.xlarge"]   = 1.861
  P["g6e.12xlarge"] = 10.49264
  P["g5.xlarge"]    = 1.006

  # Prova 1: elenco delle istanze accese, una riga per istanza: nome, ora di inizio, ora di fine (orologio di prova).
  # Le fasi sono una dopo l'altra: 0-8 messa a punto, 8-12 base H100, 12-16 base L40S, 16-20 misto A, 20-24 misto B.
  n = 0
  n++; I[n] = "p5.4xlarge"; A[n] = 0;  B[n] = 8
  n++; I[n] = "g6e.xlarge"; A[n] = 0;  B[n] = 8
  n++; I[n] = "p5.4xlarge"; A[n] = 8;  B[n] = 12
  n++; I[n] = "p5.4xlarge"; A[n] = 8;  B[n] = 12
  n++; I[n] = "g6e.xlarge"; A[n] = 12; B[n] = 16
  n++; I[n] = "g6e.xlarge"; A[n] = 12; B[n] = 16
  n++; I[n] = "p5.4xlarge"; A[n] = 16; B[n] = 20
  n++; I[n] = "g6e.xlarge"; A[n] = 16; B[n] = 20
  n++; I[n] = "g6e.xlarge"; A[n] = 16; B[n] = 20
  n++; I[n] = "p5.4xlarge"; A[n] = 20; B[n] = 24
  n++; I[n] = "g5.xlarge";  A[n] = 20; B[n] = 24
  n++; I[n] = "g5.xlarge";  A[n] = 20; B[n] = 24
  tot1 = 0
  for (h = 0; h < 24; h++)
    for (k = 1; k <= n; k++)
      if (h >= A[k] && h < B[k]) tot1 += P[I[k]]
  printf "PROVA 1 (somma ora per ora): %.2f $ ; con margine x1.5: %.2f $\n", tot1, tot1 * 1.5

  # Prova 2: 0-4 misto 70B (p5.48xlarge + g6e.12xlarge), 4-8 base 70B (p5.48xlarge).
  m = 0
  m++; J[m] = "p5.48xlarge";  C[m] = 0; D[m] = 8
  m++; J[m] = "g6e.12xlarge"; C[m] = 0; D[m] = 4
  tot2 = 0
  for (h = 0; h < 8; h++)
    for (k = 1; k <= m; k++)
      if (h >= C[k] && h < D[k]) tot2 += P[J[k]]
  printf "PROVA 2 (somma ora per ora): %.2f $ ; con margine x1.5: %.2f $\n", tot2, tot2 * 1.5
  printf "PROVA 1 + 2 con margine: %.2f $\n", (tot1 + tot2) * 1.5

  # Valore cliente: somma per 12 mesi da 730 h, GPU per GPU, prezzo per GPU = p5.4xlarge.
  split("16 64 256", parco, " ")
  split("0 0.10 0.25", risp, " ")
  for (i = 1; i <= 3; i++) {
    spesa = 0
    for (mese = 1; mese <= 12; mese++)
      for (g = 1; g <= parco[i]; g++)
        spesa += P["p5.4xlarge"] * 730
    printf "%d H100: spesa %.3f M$/anno", parco[i], spesa / 1e6
    for (j = 1; j <= 3; j++)
      printf " | risp %d%%: cliente %.1f k$, noi %.1f k$", risp[j] * 100, spesa * risp[j] / 1000, spesa * risp[j] * 0.25 / 1000
    printf "\n"
  }
}
