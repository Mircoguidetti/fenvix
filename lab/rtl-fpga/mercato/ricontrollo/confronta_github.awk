# Secondo modo di confronta_github.py, scritto da capo. Per ogni ricerca (azienda;org;parola) confronta fra il file
# vecchio e il nuovo: lo stato del numero di risultati ("zero", "non zero" o "fallita" = -1 o vuoto), il totale,
# l'insieme dei repo dei primi 10 file (parte del campo 5 prima di ":") e l'insieme dei file. Le ricerche fallite
# si contano su tutte le chiavi del file nuovo; il totale si confronta solo se è "non zero" in tutti e due (come il .py).
# I nomi dei file non devono contenere spazi (nei dati veri: 0).
# Uso (da lab/rtl-fpga/mercato): awk -F';' -f ricontrollo/confronta_github.awk VECCHIO.csv NUOVO.csv
function stato(x) { return (x == "" || x == "-1") ? "fallita" : (x + 0 == 0 ? "zero" : "non zero") }
# insieme ordinato e senza doppi degli elementi di campo (separati da " | "); se solo_repo, tiene la parte prima di ":"
function insieme(campo, solo_repo,    n, p, i, j, t, u, out) {
  n = split(campo, p, / \| /); split("", u); m2 = 0
  for (i = 1; i <= n; i++) { if (p[i] == "") continue; t = p[i]; if (solo_repo) sub(/:.*/, "", t); if (!(t in u)) { u[t] = 1; q[++m2] = t } }
  for (i = 2; i <= m2; i++) { t = q[i]; for (j = i - 1; j >= 1 && q[j] > t; j--) q[j + 1] = q[j]; q[j + 1] = t }
  out = ""; for (i = 1; i <= m2; i++) out = out (i > 1 ? " " : "") q[i]
  return out
}
FNR == 1 { f++; next }
{ k = $1 ";" $2 ";" $3; r[f]++; if ((f, k) in s) d[f]++
  s[f, k] = stato($4); tot[f, k] = $4; rep[f, k] = insieme($5, 1); fil[f, k] = insieme($5, 0); if (f == 1) ord[++m] = k }
END {
  printf "righe: vecchie %d, nuove %d; chiavi doppie: vecchie %d, nuove %d\n", r[1], r[2], d[1] + 0, d[2] + 0
  for (i = 1; i <= m; i++) {
    k = ord[i]; if (!((2, k) in s)) { mancanti++; continue }
    if (s[1, k] != s[2, k]) { cambiate++; print "  stato cambiato: " k ": " s[1, k] " -> " s[2, k] }
    if (s[1, k] != "non zero" || s[2, k] != "non zero") continue
    if (tot[1, k] != tot[2, k]) { totali++; print "  totale cambiato: " k ": " tot[1, k] " -> " tot[2, k] }
    if (rep[1, k] != rep[2, k]) { repo++; print "  repo cambiati: " k }
    else if (fil[1, k] != fil[2, k]) { file++; print "  stessi repo, file cambiati: " k }
  }
  for (key in s) { split(key, p, SUBSEP); if (p[1] != 2) continue; if (!((1, p[2]) in s)) nuove++; if (s[key] == "fallita") fallite++ }
  printf "solo vecchie %d, solo nuove %d, fallite nella nuova %d, stato cambiato %d\n", mancanti + 0, nuove + 0, fallite + 0, cambiate + 0
  printf "con risultati in tutte e due: totale cambiato %d, repo dei primi 10 cambiati %d, stessi repo ma file cambiati %d\n", totali + 0, repo + 0, file + 0
}
