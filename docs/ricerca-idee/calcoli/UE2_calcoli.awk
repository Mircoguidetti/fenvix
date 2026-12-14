# UE2 - secondo modo indipendente (awk) per gli stessi numeri.
# Uso: awk -F'\t' -f UE2_calcoli.awk UE2_dati/catalogo_acn_saas_csp.tsv
BEGIN {
  printf "1) ARR medio per cliente (USD/anno)\n"
  printf "   Vanta dic-2026 %10.0f\n", 400000000/20000
  printf "   Vanta apr-2026 %10.0f\n", 300000000/16000
  printf "   Drata feb-2025 %10.0f\n", 100000000/7000
  printf "   OneTrust 2024  %10.0f\n", 500000000/14000
  seg = 300 + 200; nis = 21800
  printf "2) segmento >= %d su %d = %.1f%%\n", seg, nis, 100*seg/nis
  printf "   spesa teorica segmento: %d - %d EUR/anno\n", seg*5000, seg*40000
  printf "   quota 5%%: %d clienti -> %d - %d EUR/anno\n", seg*0.05, seg*0.05*5000, seg*0.05*40000
  printf "   tutti i soggetti NIS: %d - %d EUR/anno\n", nis*5000, nis*40000
  printf "3) multa PA importante: %.0f - %.0f EUR\n", 25000*2/3, 125000*2/3
  printf "4) ACN: 30 - %d giorni\n", 60
}
NR > 1 {
  n++; lv[$2]++
  f = tolower($3); gsub(/^ +| +$/, "", f); if (!(f in seen)) { seen[f] = 1; nf++ }
  fine[substr($6, 7, 4)]++; ini[substr($5, 7, 4)]++
  s = tolower($4 " " $3)
  if (s ~ /grc|nis2|nis 2|compliance|risk|rischi|governance|privacy|gdpr|dpo/) g++
}
END {
  printf "5) schede: %d; livello1 %d livello2 %d; fornitori distinti %d; media %.2f\n", n, lv[1], lv[2], nf, n/nf
  for (a in ini) printf "   inizio %s: %d\n", a, ini[a]
  for (a in fine) printf "   fine %s: %d\n", a, fine[a]
  printf "   schede GRC/compliance/privacy: %d\n", g
}
