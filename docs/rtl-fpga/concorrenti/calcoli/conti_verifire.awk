# Secondo modo: stessi conti scritti a parte in awk, con i numeri riscritti a mano (non letti dal .py).
BEGIN {
  printf "fattore dichiarato VeriFire / simulazione tradizionale: %.2f\n", 125000000/125
  printf "VeriFire 125 MHz / Verilator F1 1 kHz: %.2f\n", 125000/1
  printf "VeriFire 125 MHz / Verilator F1 300 Hz: %.2f\n", 125000000/300
  printf "riduzione tempo di costruzione F1->F2 (%%): %.2f\n", (150-30)/150*100
  printf "VeriFire 125 MHz / vecchio tetto Fenvix 47 kHz: %.2f\n", 125000/47
  printf "VeriFire 125 MHz / soglia Fenvix 3x 27,8 kHz: %.2f\n", 1250000/278
  printf "IPOTESI: VeriFire 'typically 10x' su Verilator a 1 kHz (Hz): %.2f\n", 10*1000
  printf "Aldec Cloud Edition $/h (730 h/mese): %.2f\n", 2359.5*12/8760
  printf "sintesi in piu su m7i.4xlarge, 11 h (EUR con IVA): %.2f\n", 8064*11*122/(10855*100)
  printf "sintesi in piu su m7i.4xlarge, 16 h (EUR con IVA): %.2f\n", 8064*16*122/(10855*100)
}
