# O2 — stesso conteggio di O2_provider_medi.py rifatto in awk, leggendo direttamente i file di O2_dati/.
# Uso: awk -f O2_provider_medi.awk O2_dati/eurostat_ue27_2023.tsv O2_dati/peeringdb_hosting_ue27.tsv \
#        O2_dati/peeringdb_campione_precisione.tsv O2_dati/richiamo_esito.tsv O2_dati/peeringdb_org_country.json
BEGIN { FS = "\t"; v = 0.61 }
FILENAME ~ /eurostat/   { e[$1] = $2 + 0; next }
FILENAME ~ /hosting_ue27/ { K++; next }
FILENAME ~ /campione/   { n++; if ($5 == "SI") si++; next }
FILENAME ~ /richiamo/   { if ($2 == "presente_UE27") { pres++; if ($3 == "SI") ok++ } ; next }
FILENAME ~ /org_country/ {
    s = $0
    tot += gsub(/"country": *"[^"]*"/, "&", s)
    s2 = $0
    vuote += gsub(/"country": *""/, "&", s2)
    next
}
END {
    medi = e["20-49"] + e["50-249"]
    printf "Modo A: imprese 20-249 addetti = %d\n", medi
    printf "  provider medi: %.0f - %.0f\n", medi * 0.25 * v * 0.60, medi * 0.50 * v * 0.90
    con10 = medi + e["10-19"]
    printf "  sensibilita con 10-19 addetti: %.0f - %.0f\n", con10 * 0.25 * v * 0.60, con10 * 0.50 * v * 0.90
    p = si / n; r = ok / pres; q = vuote / tot
    H = K * p / r / (1 - q)
    printf "Modo B: K=%d p=%.2f r=%.2f q=%.3f H=%.0f\n", K, p, r, q, H
    printf "  provider con VPS e flotta >50 server: %.0f - %.0f\n", H * v * 0.33, H * v * 0.50
}
