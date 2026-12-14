# U1 - Calcolo 1, secondo metodo indipendente: somma esplicita azienda per azienda e
# mese per mese (invece della formula chiusa del .py). Stessi dati: Liander 2026 MS
# 2,29 + 3,57 EUR/kW/mese [U1022]; 20 aziende [U1016]; 400 kW ipotesi; fee 25%; 500 hub [U1028].
BEGIN {
  kc = 2.29; km = 3.57; n = 20; p = 400; fee = 0.25; hub = 500
  ind = 0
  for (m = 1; m <= 12; m++) for (i = 1; i <= n; i++) ind += p*kc + p*km
  printf "Costo individuale: %.0f EUR/anno\n", ind
  split("1.00 1.21", C, " "); split("0.50 0.60 0.70 0.80 0.83", F, " ")
  for (c = 1; c <= 2; c++) for (k = 1; k <= 5; k++) {
    grp = 0
    for (m = 1; m <= 12; m++) { pg = 0; for (i = 1; i <= n; i++) pg += p*F[k]; grp += pg*C[c]*kc + pg*C[c]*km }
    r = ind - grp; if (r < 0) r = 0
    printf "f=%s corr=%s gruppo=%.0f risparmio=%.0f (%.1f%%) fee/hub=%.0f fee500=%.0f\n", F[k], C[c], grp, r, 100*r/ind, r*fee, r*fee*hub
  }
}
