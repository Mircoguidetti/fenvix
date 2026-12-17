# Secondo modo: stessi conti con awk; N* riscritta come dC * f_noi * f_emu / (f_emu - f_noi), ore = N*/f_noi/3600
BEGIN { FS=";" }
NR==1 { for (i=1;i<=NF;i++) nome[i]=$i; next }
{ tot++; for (i=3;i<=NF;i++) if ($i=="1") c[i]++; if ($11=="1" || $12=="1") ef++; if ($2=="indipendente") ind++ }
END {
  print "aziende:", tot
  for (i=3;i<=15;i++) printf "%s: %d su %d\n", nome[i], c[i]+0, tot
  print "emulatore o prototipo FPGA:", ef, "su", tot
  print "indipendenti:", ind
  fn=27800
  split("600000 780000 1400000 2000000", fe, " ")
  for (k=1;k<=4;k++) printf "emulatore %.0f kHz / noi 27,8 kHz = %.1f volte\n", fe[k]/1000, fe[k]/fn
  split("18 12 8 18 13 24", ce, " "); split("600000 1100000 1400000 780000 1050000 2000000", fc, " ")
  split("0.0072222222 0.6666666667 0.6116666667 0.7530555556 8", cn, " ")
  for (b=1;b<=5;b++) for (a=1;a<=6;a++) {
    dc=(ce[a]-cn[b])*3600; n=dc*fn*fc[a]/(fc[a]-fn); if (n<0) n=0
    printf "comp noi %.4f h, emu %s h a %.0f kHz: N* = %.3e cicli = %.1f h di corsa nostra\n", cn[b], ce[a], fc[a]/1000, n, n/fn/3600
  }
}
