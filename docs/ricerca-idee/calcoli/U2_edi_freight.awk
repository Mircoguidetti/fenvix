# Secondo modo per C: bolletta KC ricostruita dai caratteri: 250.000 caratteri = 250 KC a 0,20$ = 50$ [U2007];
# si scala a volumi: N documenti/mese * KC per documento * tariffa.
BEGIN {
  printf "Esempio Crisp: 250 KC * 0.20 = %.0f $/mese\n", 250*0.20
  split("1000 10000 40000", docs, " ")   # documenti/mese
  for (i = 1; i <= 3; i++) for (kc = 2; kc <= 8; kc += 6) for (t = 0.05; t <= 0.51; t += 0.45) {
    m = docs[i]*kc*t
    printf "docs/mese %6d, KC/doc %d, %.2f$/KC -> %9.0f $/mese = %10.0f $/anno\n", docs[i], kc, t, m, m*12
  }
  # Secondo modo per D: per fattura. 5M$ / 1.500$ medi = fatture; quota con errore; errore medio 200$
  n = 5e6/1500; for (q = 0.03; q <= 0.11; q += 0.07) printf "D: %d fatture, %.0f%% con errore da 200$ -> %8.0f $\n", n, q*100, n*q*200
}
