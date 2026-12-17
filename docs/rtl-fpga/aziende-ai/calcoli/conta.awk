# Secondo modo per i punti 1-3 di conta.py. Uso: awk -f conta.awk aziende.csv
BEGIN { FS=";" }
NR==1 { for (i=1;i<=NF;i++) nome[i]=$i; next }
{ tot++; for (i=3;i<=NF;i++) if ($i=="1") c[i]++; if ($11=="1" || $12=="1") ef++; if ($2=="indipendente") ind++ }
END {
  print "aziende:", tot
  for (i=3;i<=15;i++) printf "%s: %d su %d\n", nome[i], c[i]+0, tot
  print "emulatore o prototipo FPGA:", ef, "su", tot
  print "indipendenti:", ind
  split("600000 1400000 2000000", fe, " ")
  for (k=1;k<=3;k++) printf "emulatore %.0f kHz / noi 27,8 kHz = %.1f volte\n", fe[k]/1000, fe[k]/27800
  split("2202 2711", cn, " ")
  for (k=1;k<=2;k++) printf "Cadence 140 Mporte/h: in %d s si compilano %.1f milioni di porte\n", cn[k], cn[k]/3600*140
  for (k=1;k<=2;k++) printf "Cadence Z2 1.000 Mporte/h: in %d s si compilano %.1f milioni di porte\n", cn[k], cn[k]/3600*1000
}
