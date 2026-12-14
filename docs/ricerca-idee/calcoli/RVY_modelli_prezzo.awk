# Revisione Y giro 1 - METODO 2 (indipendente): accumulo mese per mese invece delle formule chiuse.
# Uso: awk -f RVY_modelli_prezzo.awk < /dev/null > RVY_modelli_prezzo_awk.out
BEGIN {
  print "(1) Prezzo per GB risparmiato, sommando 60 mesi"
  n = split("1.05 1.10 1.15 1.20", R, " ")
  for (i = 1; i <= n; i++) { s = 0; for (m = 1; m <= 60; m++) s += 0.25 * 5.99 / 4 * R[i]; mx = 0; for (m = 1; m <= 60; m++) mx += 3.99 / 12
    printf "  cambio %.2f: modello Y2 su 5 anni %.1f $/GB, MEXT_B %.2f $/GB, rapporto %.2f\n", R[i], s, mx, s / mx }
  n = split("19.38 21.31 22.28 38.88 43.75", P, " ")
  for (i = 1; i <= n; i++) { m = 0; c = 0; while (c < 0.25 * P[i]) { c += 3.99 / 12; m++ }
    printf "  modello Y3 RAM %.2f $/GB: MEXT_B raggiunge il nostro 25%% dopo %d mesi (%.2f anni)\n", P[i], m, m / 12 }
  print "(2) Valore Y2 col modello Y3 (cambio 1,10), sommando server per server (90 server limitati)"
  n = split("2323 3151 3468 10809 11520 13687", G, " ")
  for (i = 1; i <= n; i++) { a = 0; b = 0; for (s = 1; s <= 90; s++) { a += G[i] / 90 * 0.25 * 17.97; b += G[i] / 90 * 0.25 * 21.31 / 5 / 1.10 }
    printf "  %6d GB: Y2 %8.0f euro/anno | modello Y3 a 21.31: %7.0f euro/anno (rapporto %.2f)\n", G[i], a, b, a / b }
  print "(3) Prezzo dicembre con 3Q26 e 4Q26, per passi percentuali"
  split("13 18", A, " "); split("10 15", B, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) { v = 1240; for (k = 1; k <= A[i]; k++) v += 1240 / 100
      w = v; for (k = 1; k <= B[j]; k++) w += v / 100
      m = 0; c = 0; while (c < 0.25 * w / 64) { c += 3.99 / 12; m++ }
      printf "  +%d%% +%d%%: %.1f $ = %.2f $/GB; pareggio MEXT_B dopo %d mesi\n", A[i], B[j], w, w / 64, m }
}
