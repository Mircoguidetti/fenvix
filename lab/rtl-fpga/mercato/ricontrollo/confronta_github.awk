# Secondo modo di confronta_github.py: per ogni ricerca (azienda;org;parola) dice se il numero di risultati è
# "zero", "non zero" o "fallita" (-1 o vuoto) nel file vecchio e nel nuovo, e conta le ricerche in cui cambia.
# Uso (da lab/rtl-fpga/mercato): awk -F';' -f ricontrollo/confronta_github.awk VECCHIO.csv NUOVO.csv
function stato(x) { return (x == "" || x == "-1") ? "fallita" : (x + 0 == 0 ? "zero" : "non zero") }
FNR == 1 { f++; next }
{ k = $1 ";" $2 ";" $3; r[f]++; if ((f, k) in s) d[f]++; s[f, k] = stato($4); if (f == 1) ord[++m] = k }
END {
  printf "righe: vecchie %d, nuove %d; chiavi doppie: vecchie %d, nuove %d\n", r[1], r[2], d[1] + 0, d[2] + 0
  for (i = 1; i <= m; i++) {
    k = ord[i]; if (!((2, k) in s)) { mancanti++; continue }
    if (s[1, k] != s[2, k]) { cambiate++; print "  cambia: " k ": " s[1, k] " -> " s[2, k] }
    if (s[2, k] == "fallita") fallite++
  }
  for (key in s) { split(key, p, SUBSEP); if (p[1] == 2 && !((1, p[2]) in s)) nuove++ }
  printf "solo vecchie %d, solo nuove %d, fallite nella nuova %d, cambiate %d\n", mancanti + 0, nuove + 0, fallite + 0, cambiate + 0
}
