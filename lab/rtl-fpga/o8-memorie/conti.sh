#!/bin/bash
# Secondo modo di conti.py, scritto a parte: jq legge i JSON, sort e awk fanno mediane, costo di O8 ed effetto totale.
# Uso: bash conti.sh risultati > risultati/conti-awk.txt     (stessi numeri di conti.txt; per lr10 costo ed effetto totale)
set -euo pipefail
D=$1
{ for c in gem c64; do
    for f in "$D"/$c/k*.json; do [ -e "$f" ] || continue
      jq -r --arg c $c 'select(.N != "oggi" and .vcpl) | [$c, .k, .N, .seme, .vcpl] | @tsv' "$f"; done; done
  grep -v '^#' "$D/../noti.tsv" | cut -f1-5; } | sort -k1,1 -k2,2n -k3,3n -k5,5n | awk '
function chiudi() { if (n) { m = (n % 2) ? a[(n + 1) / 2] : (a[n / 2] + a[n / 2 + 1]) / 2
    med[c] = m; mn[c] = a[1]; mx[c] = a[n]; ord[++nf] = c; print c, n, m, a[1], a[n] } n = 0 }
BEGIN { print "## VCPL per forma: chip k N semi mediana minimo massimo" }
{ v[$1 " " $2 " " $3, $4] = $5; if ($3 != 0) coppie[$1 " " $2 " " $3] = coppie[$1 " " $2 " " $3] " " $4 }
{ q = $1 " " $2 " " $3; if (q != c) { chiudi(); c = q } a[++n] = $5 }
END { chiudi()
  print "## costo di O8 a pari core"
  for (i = 1; i <= nf; i++) { split(ord[i], p, " "); b = p[1] " " p[2] " 0"
    if (p[3] != 0 && b in med) printf "%s %+.1f %.1f\n", ord[i], 100 * (med[ord[i]] - med[b]) / med[b], 100 * (mx[b] - mn[b]) / med[b] }
  print "## costo di O8 seme per seme"
  for (i = 1; i <= nf; i++) { split(ord[i], p, " "); if (p[3] == 0) continue
    b = p[1] " " p[2] " 0"; ns = split(coppie[ord[i]], S, " "); u = 0
    for (j = 1; j <= ns; j++) if ((b, S[j]) in v) { x = 100 * (v[ord[i], S[j]] - v[b, S[j]]) / v[b, S[j]]
      for (h = ++u; h > 1 && r[h - 1] > x; h--) r[h] = r[h - 1]; r[h] = x }
    if (u) printf "%s %d %+.1f %+.1f %+.1f\n", ord[i], u, (u % 2) ? r[(u + 1) / 2] : (r[u / 2] + r[u / 2 + 1]) / 2, r[1], r[u] }
  print "## effetto totale al carico di lr10"
  split("prudente prudente prudente prudente tetto tetto tetto tetto prudente-LUT prudente-LUT tetto-LUT tetto-LUT tetto-LUT", K, " "); split("0 2 4 8 0 2 4 8 0 4 0 2 4", N, " ")
  split("266 400 420 420 320 480 504 504 266 331 320 398 398", C, " "); split("80 120 126 126 96 144 151 151 80 100 96 120 120", k, " ")
  for (i = 1; i <= 13; i++) { if (N[i] == 0) z = i; A = med["c64 " k[z] " 0"]; B = med["c64 " k[i] " " N[i]]
    if (A && B) printf "%s %d %d %d %g %.0f %.3f %.3f %.3f\n", K[i], N[i], C[i], k[i], B, 100 * (C[i] / C[z] - 1), A / B, (A / 250 + 2) / (B / 250 + 2), (A / 250 + 10) / (B / 250 + 10) }

  print "## tetti di core per FPGA: BRAM per core, RAM64M8 per core (48 del banco + buffer), N, prudente / tetto"
  nb = split("4 8 4 4.5 4", B4, " "); split("320 0 40 40 40", X, " "); split("2468 2468 2468 2468 545", LG, " "); split("0 2 4 8", NN, " ")
  for (i = 1; i <= nb; i++) for (j = 1; j <= 4; j++) { lm = 3045 - (320 - X[i]) * 8; uc = NN[j] ? (NN[j] + 2) / NN[j] : 3
    a1 = int(800 / uc + 1e-9); a2 = int(960 / uc + 1e-9); b1 = int(1680 / B4[i]); b2 = int(2016 / B4[i]); c1 = int(500800 / lm); c2 = int(600960 / lm); d1 = int(1086400 / (lm + LG[i])); d2 = int(1303680 / (lm + LG[i]))
    m1 = a1 < b1 ? a1 : b1; m1 = m1 < c1 ? m1 : c1; m1 = m1 < d1 ? m1 : d1; m2 = a2 < b2 ? a2 : b2; m2 = m2 < c2 ? m2 : c2; m2 = m2 < d2 ? m2 : d2
    print B4[i], 48 + X[i], NN[j], m1 " / " m2 }
}'
[ -d "$D/lr10" ] || exit 0
jq -r 'select(.vcpl) | [.fpga, .k, .N, .seme, .vcpl] | @tsv' "$D"/lr10/p*.json | sort -k1,1n -k2,2n -k3,3n -k5,5n | awk '
{ c = $1 " " $2 " " $3; if (!(c in n)) ord[++nf] = c; a[c, ++n[c]] = $5; v[c, $4] = $5; r[NR] = $0; fpga[$1] = 1 }
function med(c) { return n[c] ? (n[c] % 2 ? a[c, (n[c] + 1) / 2] : (a[c, n[c] / 2] + a[c, n[c] / 2 + 1]) / 2) : 0 }
END { print "## lr10: FPGA k N semi mediana minimo massimo"
  for (i = 1; i <= nf; i++) print ord[i], n[ord[i]], med(ord[i]), a[ord[i], 1], a[ord[i], n[ord[i]]]
  print "## lr10: costo di O8 a pari core"
  for (i = 1; i <= NR; i++) { split(r[i], p); b = p[1] " " p[2] " 0"
    if (p[3] && ((b, p[4]) in v)) printf "%s %d %d %+.1f\n", p[1] " " p[2] " " p[3] " " p[4], v[b, p[4]], p[5], 100 * (p[5] - v[b, p[4]]) / v[b, p[4]] }
  print "## lr10: effetto totale di una FPGA"
  m = split("266 420 4 266 420 8 320 504 4 320 504 8 266 331 4 320 398 4", w)
  for (q = 0; q < 8; q++) if (q in fpga) for (i = 1; i < m; i += 3) { A = med(q " " w[i] " 0"); B = med(q " " w[i + 1] " " w[i + 2])
    if (A && B) printf "%d %d %d %d %g %g %.3f %.3f %.3f\n", q, w[i], w[i + 1], w[i + 2], A, B, A / B, (A / 250 + 2) / (B / 250 + 2), (A / 250 + 10) / (B / 250 + 10) } }'
