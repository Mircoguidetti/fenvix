# Secondo modo: costo per OTP in centesimi (5 + 0,83), poi spesa annua in dollari = OTP*12*cent/100.
BEGIN {
  c = 5 + 83/100
  split("100000 1000000 10000000", v, " ")
  for (i=1;i<=3;i++) {
    annoUSD = v[i]*12*c/100
    printf "OTP/mese=%d spesa annua=%.0f $  risparmio 30%%=%.0f $  nostro 20%%=%.0f $\n", v[i], annoUSD, annoUSD*0.3, annoUSD*0.3*0.2
  }
  # NHS: somma mese per mese di una rampa lineare 0 -> 6M in 24 mesi (metodo diverso dalla formula)
  tot = 0; for (m=1;m<=24;m++) tot += 6000000*m/24
  printf "NHS login cumulati (somma mensile)=%d  GBP/login=%.4f\n", tot, 1200000/tot
}
