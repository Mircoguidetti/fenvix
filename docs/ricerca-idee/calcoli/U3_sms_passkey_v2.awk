# Secondo modo: costo in decimi di millesimo di $ (interi), poi somma mese per mese (12 mesi)
# invece della formula otp*12*costo. Stessi dati del .py [U3015, U5023, U3018, U3019].
BEGIN {
  a = 500 + 83                                  # 0,0583 $ = 583 decimi di millesimo
  b = 83 + (35 + 45 + 50 + 50 + 42) / 5        # 0,0083 + media sovrapprezzi
  c = 83
  split("100000 1000000 10000000", v, " "); split("20 50 85", pt, " ")
  for (i = 1; i <= 3; i++) {
    sa = 0; sb = 0; sc = 0
    for (m = 1; m <= 12; m++) { sa += v[i]*a; sb += v[i]*b; sc += v[i]*c }
    printf "OTP/mese=%d spesa A=%.0f B=%.0f C=%.0f $\n", v[i], sa/10000, sb/10000, sc/10000
    for (k = 1; k <= 3; k++)
      printf "  %d pt: nostro 20%% A=%.0f B=%.0f C=%.0f $\n", pt[k], sa/10000*pt[k]/100*0.2, sb/10000*pt[k]/100*0.2, sc/10000*pt[k]/100*0.2
  }
}
