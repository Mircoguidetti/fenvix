# Stesso controllo con un altro procedimento: mesi (18) invece di giorni, e quote invece di rapporti.
BEGIN {
  mesi = 18; usd = 2000; n = 35000; ch = 1250.507327; pra = 50836
  printf "GAO dollari/anno %.0f M$; quota sul chiesto 2018 %.0f%%\n", usd/mesi*12, 100*(usd/mesi*12)/ch
  printf "GAO pratiche/anno %.0f; PRA ne conta %.0f%% in piu'\n", n/mesi*12, 100*(pra/(n/mesi*12)-1)
}
