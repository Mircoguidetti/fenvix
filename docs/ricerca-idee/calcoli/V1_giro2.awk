# V1 giro 2 - secondo modo (awk). Uso: awk -f V1_giro2.awk
# E bis: valore EU-28 per un'altra strada: NUMERO di domande EU-28 ricavato dalla quota delle agenzie sul numero
#   (30.000 / 4,4%, V1006 r.7447, r.4889) x una media per domanda presa da un'altra tabella (media EU-24 5.900 EUR,
#   V1006 r.3941-3942; media approvata EU-25 7.000, r.6535-6536). Se la fonte fosse coerente, darebbe ~3,1 mld come
#   la strada "71,7 M / 2,3%" del .py. Stessa fonte (V1006), procedimento diverso.
# F (peso del minimo VAT IT): e' una definizione (importo / percentuale): UN SOLO METODO, nessun secondo modo.
BEGIN {
  n28 = 30000 / 0.044
  split("5900 7000", m, " ")
  for (i = 1; i <= 2; i++) printf "E bis %d domande EU-28 x %d EUR = %.2f mld EUR (contro 3,12 da 71,7 M / 2,3%%)\n", n28, m[i], n28*m[i]/1e9
  printf "E bis media implicita delle domande delle 3 agenzie: %.0f EUR (V1006 r.3598-3605 dice ~2.400)\n", 71700000/30000
}
