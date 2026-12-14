# Secondo modo, indipendente da analisi.py: legge esito.txt e driver.out di ogni giro (passati come argomenti, da
# `find <dir> -name esito.txt -o -name driver.out`), ricava per ogni variante (conf/T/H) la mediana dei tempi solo se
# tutti i giri sono "esito=ok", il rapporto con la mediana di A e il tetto minimo entro +10% per G1 (A,B) e TeraHeap (C).
function chiave(f,   n, p) { n = split(f, p, "/"); return p[n-4] "/" p[n-3] "/" p[n-2] SUBSEP p[n-1] }
function mediana(lista,   n, v, i, j, t) {
  n = split(lista, v, " ")
  for (i = 1; i <= n; i++) for (j = i + 1; j <= n; j++) if (v[j] + 0 < v[i] + 0) { t = v[i]; v[i] = v[j]; v[j] = t }
  return (n % 2) ? v[(n + 1) / 2] : (v[n / 2] + v[n / 2 + 1]) / 2
}
FILENAME ~ /esito\.txt$/ && /^esito=/ { k = chiave(FILENAME); split($1, e, "="); esito[k] = e[2] }
FILENAME ~ /driver\.out$/ && /^PR_TEMPO_S / { k = chiave(FILENAME); tempo[k] = $2 }
END {
  for (k in esito) {
    split(k, kk, SUBSEP); v = kk[1]; giri[v]++
    if (esito[k] == "ok" && (k in tempo)) { buoni[v]++; lista[v] = lista[v] " " tempo[k] }
  }
  for (v in giri) if (v ~ /^A\//) { a = mediana(lista[v]) }
  printf "A_mediana %.3f\n", a
  for (v in giri) {
    split(v, p, "/"); T = substr(p[2], 2) + 0; conf = p[1]
    if (buoni[v] == giri[v]) { m = mediana(lista[v]); r = m / a; ok = (r <= 1.10) } else { m = -1; r = -1; ok = 0 }
    printf "%s\t%d/%d\t%.3f\t%.3f\t%s\n", v, buoni[v] + 0, giri[v], m, r, ok ? "entro" : "fuori"
    fam = (conf == "A" || conf == "B") ? "G1" : (conf == "C" ? "TeraHeap" : conf)
    if (ok && (!(fam in minT) || T < minT[fam])) minT[fam] = T
  }
  for (f in minT) printf "MIN %s %.2f GiB\n", f, minT[f] / 1073741824
  if (("G1" in minT) && ("TeraHeap" in minT)) printf "RISPARMIO %.1f%%\n", (1 - minT["TeraHeap"] / minT["G1"]) * 100
}
