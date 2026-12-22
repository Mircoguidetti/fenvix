# Conto finale dai file di risultati/, a parte dal Python. Uso: awk -f conto.awk risultati/periodo-a?.txt risultati/rtl-a?-X*.txt
# trasporto della tabella: 1878 cicli (lento) quando X = 2666, 890 (veloce) quando X = 1700. Il periodo quando lo scambio non pesa è il più piccolo fra X = 0 e X = 1700.
FNR == 1 { match(FILENAME, /a[0-2]/); o = substr(FILENAME, RSTART, 2) }
/^calcolo senza scambio/ { v[o] = $5 + 0; nuovo[o] = $9 + 0 }
/^X [0-9]+: P/ { x = $2 + 0; P[o, x] = $4 + 0 }
/^P [0-9]+, trasporto/ { split($0, q, "X usato nel calendario "); x = q[2] + 0 }
/^RTL:/ { rtl[o, x] = $2 + 0; split($0, q, "scambio più lungo "); lungo[o, x] = q[2] + 0 }
END {
    print "compilazione | trasporto | solo calcolo oggi (A2) | niente nascosto, consegna gratis | niente nascosto, scambio intero | P con il rimedio | RTL | scambio più lungo RTL | recuperato del trasporto % | velocità contro consegna gratis | contro solo calcolo % || STESSA DIVISIONE NUOVA: periodo se lo scambio non pesa | scambio nascosto % | resta perso % | velocità contro consegna gratis"
    for (i = 0; i < 3; i++) for (j = 0; j < 2; j++) {
        o = "a" i; x = j ? 1700 : 2666; T = j ? 890 : 1878; p = P[o, x]; c = P[o, 0] < P[o, 1700] ? P[o, 0] : P[o, 1700]
        printf "%s | %d | %d | %d | %d | %d | %.1f | %d | %.1f | %.2f | %+.1f || %d | %.1f | %.1f | %.2f\n", o, T, v[o], v[o] + T, v[o] + x, p, rtl[o, x], lungo[o, x], 100 * (v[o] + T - p) / T, (v[o] + T) / p, 100 * (v[o] / p - 1), c, 100 * (1 - (p - c) / x), 100 * (p / c - 1), (nuovo[o] + T) / p
        if (rtl[o, x] != p) { print "NON TORNA"; male = 1 }
    }
    exit male
}
