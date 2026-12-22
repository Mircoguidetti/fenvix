# Secondo modo di analisi_alterna.py: stessa domanda, calcolo separato (mediane con ordinamento a mano). Toglie le
# ripetizioni dove manca una delle 6 corse valide e lo scrive. Con il CSV della prima CPU come secondo file stampa
# anche la velocità con T_VER cresciuto come rtl-base. Per il rumore: ripetizioni con B3/B1 sotto 1, guadagno di
# velocità del modo 3 con RT 0 dalla mediana dei rapporti e con le mediane, intervallo al 95% con un bootstrap
# (20.000 ricampionamenti, generatore Park-Miller scritto qui con seme 1, perché srand() di mawk non fissa i numeri:
# valori vicini a quelli di analisi_alterna.py, che usa il generatore di Python, non uguali).
# Uso: awk -F, -f analisi_alterna.awk misure_alterna.csv [misure_agenti.csv]
function med(s,   a, n, i, j, x) { n = split(s, a, " ");
  for (i = 2; i <= n; i++) { x = a[i] + 0; for (j = i - 1; j >= 1 && a[j] + 0 > x; j--) a[j + 1] = a[j]; a[j + 1] = x }
  return (n % 2) ? a[(n + 1) / 2] : (a[n / 2] + a[n / 2 + 1]) / 2 }
function ordina(A, lo, hi,   i, j, p, x) { if (lo >= hi) return; p = A[int((lo + hi) / 2)]; i = lo; j = hi
  while (i <= j) { while (A[i] < p) i++; while (A[j] > p) j--; if (i <= j) { x = A[i]; A[i] = A[j]; A[j] = x; i++; j-- } }
  ordina(A, lo, j); ordina(A, i, hi) }
function caso() { SEME = (16807 * SEME) % 2147483647; return (SEME - 1) / 2147483646 }
function v(tv, b1, b3) { return sprintf("%.2f / %.2f / %.2f", (tv + b1) / (TN + b3), (tv + b1) / (TN + b3 + 2), (tv + b1) / (TN + b3 + 10)) }
BEGIN { TV = 1000000 / 9270; TN = 1000000 / 27800
  ATT[1] = "25f95a66e5a3a271"; ATT[2] = "a666c9a5ed8bef9d"; ATT[4] = "d6cefb2d1a029775"; ATT[8] = "00ef9d4098959b85"
  split("rtl-base rtl-uvm17 rtl-uvm20 rip-base rip-uvm17 rip-uvm20", VV, " ") }
FNR == 1 { file++; next }
file == 1 { r[$1 "," $3] = 1; n[$1] = 1
  if ($6 == "OK" && $5 == 621533 && $7 == ATT[$1]) t[$1 "," $2 "," $3] = $4 / 621533 * 1000000 }
file == 2 && $2 == "rtl-base" && $6 == "OK" && $5 == 621533 && $7 == ATT[$1] { pb[$1] = pb[$1] " " $4 / 621533 * 1000000 }
END {
  split("uvm17 uvm20", U, " ")
  for (a in n) {
    for (k in r) { split(k, p, ","); if (p[1] != a) continue
      for (i = 1; i <= 6; i++) if (!((a "," VV[i] "," p[2]) in t)) { tolta[k] = 1; printf "N=%d: ripetizione %d tolta (manca %s)\n", a, p[2], VV[i]; break } }
    resta = 0; for (k in r) { split(k, p, ","); if (p[1] == a && !(k in tolta)) resta++ }
    if (!resta) { printf "N=%d: nessuna ripetizione con tutte le 6 corse valide, N saltato\n", a; continue }
    for (q = 1; q <= 2; q++) {
      s1 = ""; s3 = ""; sq = ""; sd = ""; sp = ""; sb = ""
      for (k in r) { split(k, p, ","); if (p[1] != a || (k in tolta)) continue
        b1 = t[a ",rtl-" U[q] "," p[2]] - t[a ",rtl-base," p[2]]; b3 = t[a ",rip-" U[q] "," p[2]] - t[a ",rip-base," p[2]]
        s1 = s1 " " b1; s3 = s3 " " b3; sq = sq " " b3 / b1; sb = sb " " t[a ",rtl-base," p[2]]
        if (p[2] % 2) sd = sd " " b3 / b1; else sp = sp " " b3 / b1 }
      m1 = med(s1); m3 = med(s3)
      printf "N=%d %s: B modo 1 %.2f us, B modo 3 %.2f us, rapporto delle mediane %.3f, mediana dei rapporti %.3f", a, U[q], m1, m3, m3 / m1, med(sq)
      if (sd != "" && sp != "") printf " (dispari %.3f, pari %.3f)", med(sd), med(sp)
      nq = split(sq, QQ, " "); split(s1, X1, " "); split(s3, X3, " "); sotto = 0
      for (i = 1; i <= nq; i++) if (QQ[i] + 0 < 1) sotto++
      SEME = 1; for (b = 1; b <= 20000; b++) { c1 = ""; c3 = ""
        for (i = 1; i <= nq; i++) { j = int(caso() * nq) + 1; if (j > nq) j = nq; c1 = c1 " " X1[j]; c3 = c3 " " X3[j] }
        G[b] = (TN + med(c1)) / (TN + med(c3)) - 1 }
      ordina(G, 1, 20000)
      printf "; sotto 1 in %d su %d; guadagno RT 0: %+.1f%% (mediana dei rapporti), %+.1f%% (mediane), al 95%% da %+.1f%% a %+.1f%%",
        sotto, nq, 100 * ((TN + m1) / (TN + med(sq) * m1) - 1), 100 * ((TN + m1) / (TN + m3) - 1), 100 * G[500], 100 * G[19500]
      printf "; velocità lr10 RT 0/2/10 modo 3: %s, modo 1: %s", v(TV, m1, m3), v(TV, m1, m1)
      if (a in pb) { f = med(sb) / med(pb[a]); printf "; con T_VER x %.3f: modo 3 %s, modo 1 %s", f, v(TV * f, m1, m3), v(TV * f, m1, m1) }
      printf "\n"
    }
  }
}
