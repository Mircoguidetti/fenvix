# Secondo modo: tutto per utente prima, poi confronto; soglia ricavata cercando il pareggio passo passo.
BEGIN {
  ri = 9324/3127; rw = 6508/3113
  for (a=30; a>=15; a-=15) {
    ni = ri*(100-a)/100; nw = rw*94/100
    printf "Apple %d%%: netto/utente IAP=%.3f web=%.3f\n", a, ni, nw
    for (x=0; x<=100; x+=0.1) if (ri*x/100*0.94 >= ni) { printf "  pareggio a %.1f%% del ricavo IAP\n", x; break }
  }
  printf "osservato web/IAP = %.1f%%\n", rw/ri*100
}
