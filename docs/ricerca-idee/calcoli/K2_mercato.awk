# K2 - secondo metodo indipendente ("dal basso"), da lanciare con: awk -f K2_mercato.awk
# A: per host invece che per totale (58 TB / 86 host; DRAM e MEXT per host, poi per GB).
# B: per server invece che per capex: quanti server compra OVH con la quota server del capex di
#    crescita, a un costo server stimato dalla DRAM per server; risparmio = server x GB tolti x prezzo.
#    Deve dare lo stesso risultato del metodo 1 se le ipotesi coincidono (controllo di coerenza).
BEGIN {
  # A
  hosts = 86; tb = 58; dram = 3300000; mext = 601000
  gbh = tb * 1024 / hosts
  printf "A. per host: %.0f GB aggiunti/host; DRAM %.0f $/host; MEXT %.0f $/host; DRAM %.2f $/GB; MEXT %.2f $/GB\n", \
    gbh, dram/hosts, mext/hosts, (dram/hosts)/gbh, (mext/hosts)/gbh
  # B: server da 1 TB logico tutto DRAM, prezzo DRAM 47 EUR/GB (Hostinger [K2062]).
  rev = 1145.1e6; gcap = rev * 0.299; ni = 9.4e6; eurgb = 3000/64; gbsrv = 1024
  split("0.5 0.7", ss, " "); split("0.6 0.75", ds, " "); split("0.2 0.375", cs, " ")
  for (i = 1; i <= 2; i++) for (j = 1; j <= 2; j++) for (k = 1; k <= 2; k++) {
    dram_srv = gbsrv * eurgb               # costo DRAM per server
    srv_cost = dram_srv / ds[j]            # costo server se la DRAM ne e' la quota ds
    n = gcap * ss[i] / srv_cost            # server comprati in un anno
    saved = n * gbsrv * cs[k] * eurgb      # GB tolti per server x prezzo GB
    printf "B. server %d%% dram %d%% taglio %.1f%%: %.0f server/anno, %.1f M EUR = %.1fx utile netto\n", \
      ss[i]*100, ds[j]*100, cs[k]*100, n, saved/1e6, saved/ni
  }
}
