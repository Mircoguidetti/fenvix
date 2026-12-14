BEGIN {
  c = 122.5 + 122.5; printf "SFC valore contratti totale M$: %.1f\n", c
  printf "SFC valore contratti per anno M$: %.2f\n", c * 12 / 36
  r = 100000 * 25 / 100; printf "Rivendita: recupero cliente $: %.0f\n", r
  printf "Rivendita: incasso piattaforma su 100k di spesa $: %.0f (%.1f%% della spesa)\n", r / 10, r / 10 / 100000 * 100
  printf "Runpod crescita ARR gen->ott 2026 (volte): %.2f\n", 325 / 120
  printf "Scimplify quota USA: %.0f%%\n", 60 * 100 / 200
  printf "Scimplify valutazione / run rate: %.2f\n", 250 / 200
  a = 12300 / 1000; printf "H100 AWS Francoforte $/h: %.2f; rapporto con spot neocloud: %.2fx\n", a, a / 1.3
  k = 5 / 0.8; printf "USD.AI: costo minimo del cluster per un prestito da 5 M$ (M$): %.2f; capitale proprio minimo (M$): %.2f\n", k, k - 5
  printf "Broker trasformatori: su 1 M$ di fabbrica il broker incassa $ %.0f\n", 1000000 * 12 / 100
  printf "Broker trasformatori: su 1 M$ di fabbrica il broker incassa $ %.0f\n", 1000000 * 15 / 100
  printf "Epoka patrimonio M$: %.1f\n", 144454 / 6.5 / 1000
}
