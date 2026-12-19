# Ricontrollo 19/12/2026: aziende C1 con e senza un emulatore o prototipi FPGA nominati, fuori e dentro la Cina.
# Uso (da lab/rtl-fpga/mercato): awk -F';' -f ricontrollo/c1_emulatore.awk dati/gruppi-per-azienda.csv | sort   (il for-in di awk non fissa l ordine)
NR > 1 && $11 == "C1" { k = $3 " " (($9 == "1" || $10 == "1") ? "con_emulatore_o_fpga" : "senza_emulatore_ne_fpga"); n[k]++ }
END { for (k in n) print k ";" n[k] }
