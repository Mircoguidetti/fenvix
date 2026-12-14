# Z2: secondo modo, scritto da capo in awk. I dati sono righe "gruppo valore";
# i conti sono fatti in un altro ordine (prima le quote, poi gli assoluti).
BEGIN {
  # 1. Mercor: netto = lordo - pagato ai contractor
  lordo = 2000; for (q = 60; q <= 70; q += 10) printf "Mercor netto (M$), contractor %d%%: %.2f\n", q, lordo - lordo*q/100
  printf "Mercor H1x2 (M$): %.2f ; quota OA+Anthropic H1 (M$): %.2f\n", 614+614, 614 - 614*9/100
  # 2. Handshake: contractor = lordo - netto
  printf "Handshake quota contractor (%%): %.2f\n", (1000-300)/1000*100
  # 3. licenze: News Corp per anno
  printf "News Corp per anno (M$): %.2f\n", 250/5
  # 4. editori libri: conto in numeri interi arrotondati e rapporto diretto
  printf "contattati: %.2f firmati: %.2f rapporto (%%): %.2f\n", 27.7*97/100, 3.7*97/100, 3.7*100/27.7
  # 5. Baselayer
  printf "estero/USA: %.2f x\n", 4/1
  # 6. Polyshares: somma con ciclo e media
  split("110000 275000 300000 450000", c, " "); s = 0; for (i in c) s += c[i]
  printf "Polyshares somma: %d media: %.2f\n", s, s/4
  # 7. Openapi
  printf "Openapi clienti x ARPU (M EUR): %.2f crescita ARPU (%%): %.2f\n", 125000*55.2/1000000, (55.2-39.4)/39.4*100
  # 8. venditori: conta le parole
  n = split("Brave DeepSeek Exa Firecrawl Keenable Linkup Nimble Octen OpenAI Parallel Perplexity Tavily TinyFish You.com", p, " ")
  printf "venditori ricerca: %d\n", n
}
