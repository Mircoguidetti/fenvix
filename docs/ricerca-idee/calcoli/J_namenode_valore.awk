# Secondo modo: stessi GB (nodo per nodo, sommando in GiB), ma prezzi da una fonte diversa e indipendente:
# listino AWS, prezzo della RAM ricavato dalle istanze r/m (W1_valore_gb_v2.out, metodo C): on-demand 2,74-2,87 $/GiB-mese,
# riservata 3 anni 1,23-1,32 $/GiB-mese.
BEGIN {
  n = 0
  # nodi del primario: 3 volumi; il volume piu' grande ha 1,1e9 oggetti, gli altri si dividono 0,5e9 (proporzione)
  split("1.1e9 0.25e9 0.25e9", vol, " ")
  for (v = 1; v <= 3; v++) for (k = 1; k <= 3; k++) { heap += vol[v] * 380 / 1.1e9; n++ }
  for (k = 1; k <= 3; k++) { heap += 380; n++ }          # satellite
  gib = heap * 0.213 * 1e9 / 1073741824
  printf "Nodi: %d; GiB liberabili: %.0f\n", n, gib
  printf "AWS on-demand, all'anno: %.0f - %.0f $\n", gib*2.74*12, gib*2.87*12
  printf "AWS riservata 3 anni, all'anno: %.0f - %.0f $\n", gib*1.23*12, gib*1.32*12
  printf "Nostra quota 30%%, intervallo totale: %.0f - %.0f $/anno\n", 0.3*gib*1.23*12, 0.3*gib*2.87*12
}
