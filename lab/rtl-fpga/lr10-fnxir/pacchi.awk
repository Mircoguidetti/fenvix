# Secondo modo dei conti di misura_lr10.py (parole e impacchettamento), dal suo --tsv: nome, larghezza, padrone, lettori.
# Uso: awk -F'\t' -f pacchi.awk att.tsv
function su(w) { return int((w + 15) / 16) }
{ n = split($4, q, ","); tot += n * su($2); if ($2 < 16) { ns++; st += n; G[$3 "|" $4] += $2; L[$3 "|" $4] = n
    for (i = 1; i <= n; i++) B[$3 "|" q[i]] += $2 } else { larghi += n * su($2) }
  for (i = 1; i <= n; i++) T[$3 "|" q[i]] += $2 }
END { a = b = larghi; for (g in G) a += L[g] * su(G[g]); for (p in B) b += su(B[p]); for (p in T) m += su(T[p])
  printf "valori %d, stretti %d, parole %d, parole stretti %d, pacchi a %d, pacchi b %d, minimo %d\n", NR, ns, tot, st, a, b, m }
