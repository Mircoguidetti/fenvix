#!/bin/bash
# Secondo modo di conti.py, scritto a parte: jq legge i JSON, sort e awk fanno mediane, costo di O8 ed effetto totale.
# Uso: bash conti.sh risultati > risultati/conti-awk.txt     (le tre sezioni con ## hanno gli stessi numeri di conti.txt)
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
  split("prudente prudente prudente prudente tetto tetto tetto tetto", K, " "); split("0 2 4 8 0 2 4 8", N, " ")
  split("266 400 420 420 320 480 504 504", C, " "); split("80 120 126 126 96 144 151 151", k, " ")
  for (i = 1; i <= 8; i++) { z = (i <= 4) ? 1 : 5; A = med["c64 " k[z] " 0"]; B = med["c64 " k[i] " " N[i]]
    if (A && B) printf "%s %d %d %d %g %.0f %.3f %.3f %.3f\n", K[i], N[i], C[i], k[i], B, 100 * (C[i] / C[z] - 1), A / B, (A / 250 + 2) / (B / 250 + 2), (A / 250 + 10) / (B / 250 + 10) }
}'
