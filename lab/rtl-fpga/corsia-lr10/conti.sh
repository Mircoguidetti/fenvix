#!/bin/bash
# Secondo modo per le tabelle di conti.py: jq e awk, senza Python. Stampa le stesse righe `vcpl`, `velocita`, `prudente`, `da2570`, `margine`, `corsia`, `lut`, `lut_tutti`, `registri`.
# Uso: bash conti.sh risultati      Confronto: diff <(grep -v '^#' conti.txt) conti-awk.txt
set -euo pipefail
jq -r '[.k, (if .corsia then "con" else "senza" end), .seme, .fpga, .vcpl, .limite, .istruzioni_corsia, .ricontrollo.send_corsia, .ricontrollo.arrivi_corsia,
  .ricontrollo.xsend_corsia, .ricontrollo.mandano, .ricontrollo.ricevono, .ricontrollo.registri_max_banco, .ricontrollo.pipeline_max, .ricontrollo.rete_max,
  .ricontrollo.core_oltre_v2] | @tsv' "$1"/p*.json | awk -F'\t' '
function max(a, b) { return a > b ? a : b }
function vel(a, b, t) { return (a / 250 + t) / (b / 250 + t) }
function med3(a, b, c) { return a > b ? (b > c ? b : (a > c ? c : a)) : (a > c ? a : (b > c ? c : b)) }
function su(x) { return x == int(x) ? x : int(x) + 1 }
{ f = $1 " " $2; v[f, $3, $4] = $5; n[f, $3]++; m[f, $3] = max(m[f, $3], $5); corse[f]++
  li[f, $3] = max(li[f, $3], $6)
  for (i = 7; i <= 16; i++) g[f, i] = max(g[f, i], $i)
  e = 100 * ($5 / $6 - 1); if (!(f in emin) || e < emin[f]) emin[f] = e; if (!(f in emax) || e > emax[f]) emax[f] = e
  l = 26716 + 200 * su(($11 - 1) / 3) + 84 * $12; lut[f] = max(lut[f], l) }
END {
  split("331 senza,315 con,420 con,420 senza", F, ",")
  for (i = 1; i <= 4; i++) for (s = 1; s <= 3; s++) { r = "vcpl " F[i] " " s
    for (p = 0; p < 8; p++) r = r " " (((F[i], s, p) in v) ? v[F[i], s, p] : "-")
    print r, (n[F[i], s] == 8 ? m[F[i], s] : "-") }
  split("1 2 2 3 1 3 1 4 4 3", C, " "); split("0 2.74 6.38", X, " ")
  for (i = 1; i < 10; i += 2) { a = F[C[i]]; b = F[C[i + 1]]; split(a, A, " "); split(b, B, " "); q = 0
    for (s = 1; s <= 3; s++) if (n[a, s] == 8 && n[b, s] == 8) { q++; r = "velocita " A[1] A[2] " " B[1] B[2] " " s
      for (t = 1; t <= 3; t++) { w[s, t] = vel(m[a, s], m[b, s], X[t]); r = r sprintf(" %.3f", w[s, t]) } print r }
    if (q == 3) { r = "velocita " A[1] A[2] " " B[1] B[2] " mediana"; for (t = 1; t <= 3; t++) r = r sprintf(" %.3f", med3(w[1, t], w[2, t], w[3, t])); print r } }
  for (i = 1; i < 5; i += 2) { a = F[C[i]]; b = F[C[i + 1]]; split(a, A, " "); split(b, B, " ")
    for (s = 1; s <= 3; s++) if (n[a, s] == 8 && n[b, s] == 8) printf "prudente %s %s %d %d %.3f %.3f %.3f\n", A[1], B[1], s, li[a, s],
      vel(li[a, s], m[b, s], 0), vel(li[a, s], m[b, s], 2.74), vel(li[a, s], m[b, s], 6.38) }
  for (i = 2; i <= 3; i++) { f = F[i]; if (n[f, 1] == 8 && n[f, 2] == 8 && n[f, 3] == 8) { split(f, A, " "); M = med3(m[f, 1], m[f, 2], m[f, 3])
    printf "da2570 %s %s %.3f %.3f %.3f\n", A[1], M, vel(2570, M, 0), vel(2570, M, 2.74), vel(2570, M, 6.38) } }
  for (i = 1; i <= 4; i++) { f = F[i]; if (n[f, 1] == 8 && n[f, 2] == 8 && n[f, 3] == 8) { M = med3(m[f, 1], m[f, 2], m[f, 3])
    printf "margine %s %.2f %.2f\n", f, 250 * 33.22 / M, 250 * 29.58 / M } }
  for (i = 2; i <= 3; i++) { f = F[i]; if (!(f in corse)) continue; split(f, A, " "); r = "corsia " A[1]
    for (j = 7; j <= 13; j++) r = r " " g[f, j]
    printf "%s %.1f %.1f\n", r, emin[f], emax[f]
    print "lut", A[1], lut[f], int((1086400 - lut[f]) / 3273), int((1086400 - lut[f]) / A[1])
    x = 26716 + 200 * su((A[1] - 1) / 3) + 84 * A[1]; print "lut_tutti", A[1], x, int((1086400 - x) / 3273), int((1086400 - x) / A[1]) }
  for (i = 1; i <= 4; i++) { f = F[i]; if (f in corse) print "registri", f, g[f, 14], g[f, 15], g[f, 16] } }'
