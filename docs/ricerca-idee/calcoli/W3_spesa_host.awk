# W3 - stesso conto di W3_spesa_host.py rifatto in un altro modo: tutto al MESE e per GB,
# prima in dollari, conversione in euro solo alla fine; RAM come costo per GB-mese.
BEGIN {
  eur = 1.1836                      # $ per EUR (K2005)
  gbm_acq = (3000/64)/60            # EUR per GB-mese, acquisto ammortizzato in 60 mesi (O2012)
  gbm_aff = 134/96                  # EUR per GB-mese, opzione OVH (O2012)
  print "== A (al mese, 512 GB) =="
  ram_a = 512*gbm_acq; ram_f = 512*gbm_aff
  printf "RAM: %.1f EUR/mese (acquisto), %.1f (affitto)\n", ram_a, ram_f
  n=split("ProxCommunity:20 ProxPremium:183.333 VirtMin$:7.9167 VirtMax$:16.25 Solus$:11.0417", v, " ")
  for (i=1;i<=n;i++) { split(v[i], p, ":"); x=p[2]; if (p[1] ~ /\$/) x = x/eur;
    printf "  %-14s %7.1f EUR/mese = %5.1f%% (acq) %5.1f%% (aff)\n", p[1], x, 100*x/ram_a, 100*x/ram_f }
  print "== B (al mese, 200 account, 128 GB) =="
  lo_usd = 69.99 + 0.49*(200-100) + 13 + 36
  hi_usd = 69.99 + 0.49*(200-100) + 18 + 46
  lo = lo_usd/eur; hi = hi_usd/eur
  r_a = 128*gbm_acq; r_f = 128*gbm_aff
  printf "Software %.1f-%.1f EUR/mese; RAM %.1f (acq) %.1f (aff)\n", lo, hi, r_a, r_f
  printf "Software/RAM: %.0f-%.0f%% (acq), %.0f-%.0f%% (aff)\n", 100*lo/r_a, 100*hi/r_a, 100*lo/r_f, 100*hi/r_f
  printf "Annuo: software %.0f-%.0f EUR\n", 12*lo, 12*hi
  print "== C (per account) =="
  printf "RAM/account %.2f EUR (acq) %.2f (aff); software/account %.2f-%.2f EUR\n", 0.64*gbm_acq, 0.64*gbm_aff, lo/200, hi/200
  print "== D (ricavi impliciti, deduzione) =="
  printf "CloudLinux %.1f-%.1f M$/anno\n", 0.6*4*12, 0.6*18*12
  printf "WebPros %.0f-%.0f M$/anno\n", 0.815*15.57*(1-0.45)*12, 0.815*69.99*12
}
