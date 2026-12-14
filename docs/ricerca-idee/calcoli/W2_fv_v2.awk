# W2 idea D - METODO 2 (altra fonte, altro venditore): Graph AI, "da oltre 3 ore a meno di 10 minuti" (W2011 r.35).
# Stessa grandezza (risparmio per caso), fonte indipendente da Capgemini.
BEGIN { prima=3; dopo=10/60
  for (c=30;c<=60;c+=30) printf "Graph AI (min): risparmio oltre %.2f h/caso x %d EUR/h = oltre %.0f EUR/caso\n", prima-dopo, c, (prima-dopo)*c
  printf "Intervallo per caso (due venditori): %.1f - %.1f h risparmiate\n", prima-dopo, 8-0.5 }
