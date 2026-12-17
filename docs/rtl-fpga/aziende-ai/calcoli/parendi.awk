# Secondo modo per il punto 5 di conta.py: rapporto Parendi / miglior Verilator, uso: awk -F, -f parendi.awk parendi_tab3.csv
/^#/ { next }
NF >= 6 { m=$2; for (i=3;i<=5;i++) if ($i+0 > m+0) m=$i; n=substr($1,3)+0; printf "parendi %s (%d core): %.2f / %.2f = %.2f\n", $1, n*n-3, $6, m, $6/m }
