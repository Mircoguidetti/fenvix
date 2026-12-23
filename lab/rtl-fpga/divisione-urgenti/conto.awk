# Secondo modo di confronto.py: mediana e migliore da capo, dai file di testo. Uso: awk -f conto.awk risultati/{oggi,rc,c1,c2,c3}-a?/periodo-*.txt risultati/*/*-rtl.txt risultati/*/*-controllo.txt
FNR == 1 { n = split(FILENAME, f, "/"); d = f[n - 1]; q = f[n]; giro = 0 }
q ~ /^periodo/ && /^X [0-9]+: P/ { s = q; sub(/periodo-/, "", s); sub(/\.txt/, "", s); x = $2; sub(/:/, "", x); v = $4; sub(/;/, "", v)
    if (++giro <= 2) { t[d, s, giro] = v; quale[d, s, x] = giro; vista[d] = 1 } }
q ~ /-rtl\.txt$/ && /^RTL:/ { s = q; sub(/-X.*/, "", s); x = q; sub(/.*-X/, "", x); sub(/-rtl.*/, "", x); t[d, s, quale[d, s, x]] = $2 + 0 }
q ~ /-controllo\.txt$/ && /^CONTROLLO/ { s = q; sub(/-X.*/, "", s); x = q; sub(/.*-X/, "", x); sub(/-controllo.*/, "", x); if (!/OK/) fuori[d, s, quale[d, s, x]] = 1 }
END { for (d in vista) for (g = 1; g <= 2; g++) { a = t[d, "s1", g] + 0; b = t[d, "s2", g] + 0; c = t[d, "s3", g] + 0; m = t[d, "meglio", g] + 0
    if (!a || !b || !c || !m) continue
    basso = a < b ? a : b; alto = a > b ? a : b; mediana = c < basso ? basso : c > alto ? alto : c
    migliore = 1e9; k = split("s1 s2 s3 meglio", nomi, " ")
    for (i = 1; i <= k; i++) if (!((d, nomi[i], g) in fuori) && t[d, nomi[i], g] + 0 < migliore) migliore = t[d, nomi[i], g] + 0
    print d, (g == 1 ? "lento" : "veloce"), "mediana", mediana, "media", sprintf("%.0f", (a + b + c) / 3), "scelta", m, "migliore", migliore } }
