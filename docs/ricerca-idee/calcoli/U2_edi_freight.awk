# Secondo modo per C: bolletta KC ricostruita dai caratteri: 250.000 caratteri = 250 KC a 0,20$ = 50$ [U2007];
# si scala a volumi: N documenti/mese * KC per documento * tariffa.
BEGIN {
  printf "Esempio Crisp: 250 KC * 0.20 = %.0f $/mese\n", 250*0.20
  split("1000 10000 40000", docs, " ")   # documenti/mese
  for (i = 1; i <= 3; i++) for (kc = 2; kc <= 8; kc += 6) for (t = 0.05; t <= 0.51; t += 0.45) {
    m = docs[i]*kc*t
    printf "docs/mese %6d, KC/doc %d, %.2f$/KC -> %9.0f $/mese = %10.0f $/anno\n", docs[i], kc, t, m, m*12
  }
  # Secondo modo per D: per fattura. 5M$ / 1.500$ medi = fatture (IPOTESI 1.500$); quota con errore 3-10% [U2017:83];
  # errore medio: 200$ (IPOTESI vecchia) e 138$ = 47.000$/340 spedizioni del caso letto in U2017:82 (rilievo R15;
  # caso di un venditore; se le 340 sono solo le spedizioni con errore, 138$ e' l'errore medio per fattura sbagliata).
  n = 5e6/1500
  for (q = 0.03; q <= 0.11; q += 0.07) printf "D: %d fatture, %.0f%% con errore da 200$ -> %8.0f $\n", n, q*100, n*q*200
  e = 47000/340
  for (q = 0.03; q <= 0.11; q += 0.07) printf "D: %d fatture, %.0f%% con errore da %.0f$ (U2017:82) -> %8.0f $; fee 25%% %6.0f $\n", n, q*100, e, n*q*e, n*q*e*0.25
  # Versione 3 (revisione giro 2, M3/R15): seconda lettura di U2017:82. Se le 340 spedizioni sono TUTTE quelle
  # controllate, 138$ e' l'errore medio per spedizione e vale per tutte le fatture. La fonte non dice quale lettura.
  printf "D lettura 2 (138$ su ogni fattura): %d x %.0f$ = %8.0f $ = %.1f%% della spesa; fee 25%% %6.0f $\n", n, e, n*e, n*e/5e6*100, n*e*0.25
}
