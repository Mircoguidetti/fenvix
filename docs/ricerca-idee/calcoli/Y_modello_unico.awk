# Risposta revisione Y giro 1 - modello unico di prezzo. METODO 2 (indipendente dalle formule del .py):
#  - prezzo: catena di moltiplicazioni sul MODULO da 64 GB, poi diviso per modulo;
#  - nostro prezzo: somma MESE PER MESE per 60 mesi del 25% della quota mensile di acquisto, poi /5 anni;
#  - GB liberati: per ogni server si cerca con bisezione la domanda D di RAM delle VM tale che (1-K)*D = R,
#    poi GB = D - R, sommato server per server (90 server su 100);
#  - mediana: ordinamento a inserzione.
# Uso: awk -f Y_modello_unico.awk > Y_modello_unico_awk.out
# Cosa vendiamo e a chi: software sugli host KVM/Proxmox dei provider VPS che sposta la memoria fredda delle VM;
# lo compra il provider che paga i server.
function fee_anno(pmod,    m, tot) { tot = 0; for (m = 1; m <= 60; m++) tot += 0.25 * (pmod / 64) / 60; return tot / 5 }
function liberati(R, K,    lo, hi, mid, i) { lo = R; hi = 100 * R
  for (i = 0; i < 200; i++) { mid = (lo + hi) / 2; if ((1 - K) * mid > R) hi = mid; else lo = mid }
  return lo - R }
BEGIN {
  n = 0; q3[1] = 13; q3[2] = 18; q4[1] = 10; q4[2] = 15
  fmin = 1e9; fmax = 0
  for (a = 1; a <= 2; a++) for (b = 1; b <= 2; b++) {
    pmod = 1240; pmod = pmod + pmod * q3[a] / 100; pmod = pmod + pmod * q4[b] / 100
    f = fee_anno(pmod); if (f < fmin) { fmin = f; pmn = pmod / 64 } if (f > fmax) { fmax = f; pmx = pmod / 64 }
    printf "(1) modulo 64 GB = %8.2f $ -> %6.2f $/GB -> noi %5.3f $/GB/anno\n", pmod, pmod / 64, f }
  printf "    NOI %.3f-%.3f; MEXT_B/noi = %.2f-%.2f\n", fmin, fmax, 3.99 / fmax, 3.99 / fmin
  split("0.10 0.20 0.30 0.50", S, " ")
  for (i = 1; i <= 4; i++) printf "    s=%s MEXT_A/noi = %.1f-%.1f\n", S[i], 3.99 / S[i] / fmax, 3.99 / S[i] / fmin
  split("256 512 768", RR, " "); split("0.048 0.064 0.07 0.19 0.20 0.229", KK, " ")
  mn = 1e18; mx = 0
  for (r = 1; r <= 3; r++) for (k = 1; k <= 6; k++) {
    g = 0; for (srv = 1; srv <= 90; srv++) g += liberati(RR[r] + 0, KK[k] + 0)
    lo = g * fmin; hi = g * fmax; if (lo < mn) mn = lo; if (hi > mx) mx = hi
    printf "(3) R=%s K=%s: %9.0f GB -> %8.0f-%8.0f $/anno\n", RR[r], KK[k], g, lo, hi }
  printf "    INTERVALLO UNICO (tetto, 100 server): %.0f-%.0f $/anno\n", mn, mx
  for (nn = 100; nn <= 1000; nn *= 10) { s1 = 0; s2 = 0
    for (srv = 1; srv <= nn; srv++) { s1 += 256 / 64 * pmn * 64; s2 += 768 / 64 * pmx * 64 }
    printf "(4) N=%d: RAM %.0f-%.0f $, per anno %.0f-%.0f $\n", nn, s1, s2, s1 / 5, s2 / 5 }
  split("99 158 78 34 155.5 49.5 87 16 16 24 41 16 7 2", V, " "); m = 14
  for (i = 2; i <= m; i++) { x = V[i] + 0; j = i - 1; while (j >= 1 && V[j] + 0 > x) { V[j + 1] = V[j]; j-- } V[j + 1] = x }
  printf "(5) %d voci; mediana = %.1f%%; quartili %.1f-%.1f%%\n", m, (V[m / 2] + V[m / 2 + 1]) / 2, V[int(m / 4) + 1], V[int(3 * m / 4) + 1]
  for (w = 1; w <= 2; w++) { pp = (w == 1) ? pmn : pmx; ann = 0; for (m = 1; m <= 60; m++) ann += pp / 60; ann = ann / 5
    printf "(6) p=%.2f: risparmio %.3f $/GB/anno; con MEXT_B resta %.1f%%; con noi 75%%\n", pp, ann, 100 * (ann - 3.99) / ann }
}
