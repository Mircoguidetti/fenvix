# Secondo modo dei conti di conti.py: niente formule chiuse. I pareggi si cercano per bisezione sui tempi totali,
# la ricerca della versione e gli avvii si simulano passo per passo. Uso: awk -f conti.awk
function tn(m, c, s) { return c + m * 1e6 / (s * V) }
function tv(m) { return CV + m * 1e6 / V }
function par_v(c, s,   lo, hi, k, x) { lo = 0; hi = 1e5; for (k = 0; k < 80; k++) { x = (lo + hi) / 2; if (tn(x, c, s) > tv(x)) lo = x; else hi = x } return lo }
function par_f(c, h, s,   lo, hi, k, x) { lo = 0; hi = 1e5; for (k = 0; k < 80; k++) { x = (lo + hi) / 2; if (tn(x, c, s) < h * 3600) lo = x; else hi = x } return lo }
function par_r(c, s, p,   lo, hi, k, x) { lo = 0; hi = 1e5; for (k = 0; k < 80; k++) { x = (lo + hi) / 2; if (p * tn(x, c, s) + 2 * tn(x, 0, s) > p * tv(x) + 2 * (tv(x) - CV)) lo = x; else hi = x } return lo }
function par_g(c, h, s, p,   lo, hi, k, x) { lo = 0; hi = 1e5; for (k = 0; k < 80; k++) { x = (lo + hi) / 2; if (p * tn(x, c, s) + 2 * tn(x, 0, s) < p * h * 3600) lo = x; else hi = x } return lo }
function cerca(nv, colp,   b, r, p, m) { b = 0; r = nv; p = 0; while (r - b > 1) { m = int((b + r) / 2); p++; if (m >= colp) r = m; else b = m } return p }
function lavoro(n, a, salva,   i, w) { w = 0; for (i = 1; i <= n; i++) { if (!salva || i == 1) w += a; w += 1 - a } return w }
BEGIN {
  V = 9270; CV = 377; nc = split("2202 2711", C, " "); ns = split("3 1.94", S, " ")
  print "A1"; for (i = 1; i <= nc; i++) for (j = 1; j <= ns; j++) { x = par_v(C[i], S[j]); printf "  %d %.2f: %.1f %.0f\n", C[i], S[j], x, x * 1e6 / V / 60 }
  print "A2"; for (i = 1; i <= nc; i++) for (h = 2; h <= 4; h += 2) for (j = 1; j <= ns; j++) printf "  %d %d %.2f: %.0f\n", C[i], h, S[j], par_f(C[i], h, S[j])
  mx = 0; for (k = 1; k <= 16; k++) { p = cerca(16, k); if (p > mx) mx = p }
  print "A3 passi " mx; nm = split("1 10 30 100 300 1000", M, " ")
  for (i = 1; i <= nm; i++) { a = b = f = 0; for (k = 1; k <= mx; k++) { a += tn(M[i], 2711, 3); b += tv(M[i]); f += 3 } printf "  %d: %.2f %.2f %.2f\n", M[i], a / 3600, b / 3600, f }
  print "A4"; for (i = 2; i <= 5; i++) { a = b = 0; for (k = 1; k <= mx; k++) { a += tn(M[i], 2711, 3); b += tv(M[i]) } for (k = 1; k <= 2; k++) { a += tn(M[i], 0, 3); b += tv(M[i]) - CV } printf "  %d: %.2f %.2f\n", M[i], a / 3600, b / 3600 }
  for (i = 1; i <= nc; i++) for (j = 1; j <= ns; j++) printf "  %d %.2f: %.1f\n", C[i], S[j], par_r(C[i], S[j], mx)
  print "A5"; for (i = 1; i <= nc; i++) for (h = 2; h <= 4; h += 2) for (j = 1; j <= ns; j++) printf "  %d %d %.2f: %.0f\n", C[i], h, S[j], par_g(C[i], h, S[j], mx)
  print "A6"; for (j = 1; j <= ns; j++) { lo = 0; hi = 1e5; for (k = 0; k < 80; k++) { x = (lo + hi) / 2; if (par_r(CV + x, S[j], mx) < 30) lo = x; else hi = x } printf "  %.2f: %.0f\n", S[j], lo }
  print "B1"; na = split("0.2 0.5 0.8 0.9", A, " "); for (n = 10; n <= 100; n *= 10) for (i = 1; i <= na; i++) printf "  %d %.0f%%: %.2f\n", n, A[i] * 100, lavoro(n, A[i], 0) / lavoro(n, A[i], 1)
  p = lavoro(1000, 0.2, 0) * 10 / 20; d = lavoro(1000, 0.2, 1) * 10 / 20; printf "B2 %.0f %.0f %.0f%%\n", p, d, 100 * (p - d) / p
  l0 = lavoro(100, 0.8, 0) * 10; l1 = lavoro(100, 0.8, 1) * 10
  printf "B3 Verilator %.2f %.2f noi %.2f %.2f\n", tv(l0) / 3600, tv(l1) / 3600, tn(l0, 2711, 3) / 3600, tn(l1, 2711, 3) / 3600
  r = 0; for (i = 1; i <= 100; i++) r += 60; printf "B3 ripristino 60 s: Verilator %.2f noi %.2f\n", (tv(l1) + r) / 3600, (tn(l1, 2711, 3) + r) / 3600
  printf "B4 %.1f %.1f\n", tv(l0) / tn(l1, 2711, 3), tv(l0) / (tn(l1, 2711, 3) + r)
}
