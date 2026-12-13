# Secondo modo: stessi conti, scritti in awk partendo da M EUR e punti base.
BEGIN {
  split("20 50 200", S, " ");
  split("5 10 25 35 50", BP, " ");   # punti base (0,05% ... 0,50%)
  split("Texas PRGX XelixB apex XelixA", N, " ");
  anni = 2;
  print "spesa_M nome bp recuperato_k quota20_k quota22.5_k quota30_k";
  for (i = 1; i <= 3; i++) for (j = 1; j <= 5; j++) {
    rec_k = S[i] * 1000 * BP[j] / 10000 * anni;
    printf "%d %s %d %.1f %.1f %.1f %.1f\n", S[i], N[j], BP[j], rec_k, rec_k*0.20, rec_k*0.225, rec_k*0.30;
  }
  printf "controllo Tellius: %.0f k e %.0f k\n", 1000000*10/10000*0.225, 1000000*35/10000*0.225;
}
