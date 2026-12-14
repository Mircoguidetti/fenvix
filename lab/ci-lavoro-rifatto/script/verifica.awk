# Modo 2 (awk), scritto a parte: stessa definizione del modo 1, altro programma.
# Il tempo del job si ricalcola come somma delle 4 categorie. Due passate sullo stesso file:
# la prima trova i nomi ripetuti nello stesso run, la seconda (file ordinato per inizio del job) conta.
# Chiave: col=10 (albero dei file, predefinita) o col=9 (commit).
# Uso: tail -n +2 jobs2.tsv | LC_ALL=C sort -t$'\t' -k1,1g > jobs2_ord.tsv
#      awk -F'\t' -v col=10 -f verifica.awk jobs2_ord.tsv jobs2_ord.tsv
BEGIN { if (col == "") col = 10 }
FNR == NR { conta[$5 SUBSEP $6 SUBSEP $12]++; next }
$col != "" && $col != "None" {
  s = $14 + $15 + $16 + $17; tt += s
  if ($7 != "schedule") ts += s
  if (conta[$5 SUBSEP $6 SUBSEP $12] > 1 || $1 == "None") next
  k = $3 SUBSEP $4 SUBSEP $12 SUBSEP $col
  if ((k in fine) && fine[k] <= $1 + 0) { rr += s; if ($7 != "schedule") rs += s }
  if ($8 == "success" && $2 != "None") { if (!(k in fine) || $2 + 0 < fine[k]) fine[k] = $2 + 0 }
}
END {
  printf "chiave col %s: ore totali %.0f\n", col, tt/3600
  printf "rifatto dopo un successo gia finito: %.1f%% del tempo\n", 100*rr/tt
  printf "senza schedule: %.1f%%\n", 100*rs/ts
}
