# Secondo modo di conta_d1_github.py. Uso (da lab/rtl-fpga/mercato):
# awk -F';' -f ricontrollo/conta_d1_github.awk dati/gruppi-per-azienda.csv dati/github-org.csv dati/github-org-2.csv dati/github-codice.csv dati/github-codice-2.csv
FNR == 1 { f++; next }
f == 1 && $11 == "D1" { d1[$1] = 1 }
(f == 2 || f == 3) { c[$1] = 1 }
(f == 4 || f == 5) && $4 != "0" && $4 != "" { r[$1] = 1 }
END { for (a in d1) if (a in c) { n++; if (a in r) m++ }; printf "D1 cercate su GitHub: %d; di queste con risultati non zero, scartati a mano: %d\n", n, m }
