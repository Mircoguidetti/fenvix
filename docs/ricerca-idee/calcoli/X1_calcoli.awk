# Rifatto in un secondo modo: EBITDA da sottrazione ripetuta e quote da prodotto incrociato
BEGIN {
  p = 1450; n = 0; while (p >= 13) { p -= 13; n++ }   # quante volte 13 sta in 1450 (parte intera)
  printf "A1' EBITDA 2027 (M$, parte intera + resto): %d + %.1f/13 = %.1f\n", n, p, n + p/13
  printf "B1' %% richieste avanzate: %.2f\n", 15 * 100 / 531
  printf "B2' %% GW avanzati: %.2f\n", 1.88 * 100 / 95.38
  printf "B3' MW medi: %.0f\n", 95380 / 531
  printf "B4' %% con contratto: %.1f\n", 600 / 30000 * 100
}
