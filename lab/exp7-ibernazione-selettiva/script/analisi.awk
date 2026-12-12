# Controllo aritmetico della prova 4 da prove.csv (cond,W,rep,ram_pre,pronto,pezzi,gap,ram_tutta): medie per condizione
# e differenza S-H in % di N per W. Uso: awk -F, -f analisi.awk prove.csv
{ k = $1 "," $2; r[k] += $4; t[k] += $8; n[k]++ }
END {
  for (k in n) printf "%-6s n=%2d RAM_pre=%6.1f RAM_tutta=%6.1f\n", k, n[k], r[k] / n[k], t[k] / n[k]
  split("12 60", W, " ")
  for (i = 1; i <= 2; i++) { w = W[i]; if (n["N," w] && n["S," w] && n["H," w])
    printf "W=%s: H tiene %.1f%% di N in meno di S\n", w, 100 * (r["S," w] / n["S," w] - r["H," w] / n["H," w]) / (r["N," w] / n["N," w]) }
}
