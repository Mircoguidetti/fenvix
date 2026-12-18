# secondo modo: stessi file, letti con awk (campo 3 = giorni; le descrizioni con virgole sono fra virgolette ma stanno dopo il campo 4)
BEGIN { FS="," }
FNR>1 && $1 ~ /^C/ { s[FILENAME]+=$3 }
END { printf "aggiunte_g_basso,%.1f\naggiunte_g_alto,%.1f\n", s[ARGV[1]], s[ARGV[2]] }
