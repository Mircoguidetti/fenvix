# Z3 - stessi numeri rifatti in un secondo modo: si parte dalle singole voci dei documenti, non dai totali.
# Uso: awk -f Z3_calcoli.awk
BEGIN {
  # 1. Prompt: somma delle voci del 10-Q (migliaia $): cassa, azioni, opzioni, trattenuta (Z3004 r.696-701)
  prompt = (133614 + 17196 + 854 + 7640) / 1000
  # Protect AI: cassa + premi sostitutivi (M$) (Z3011 r.3939-3947)
  pai = 607.4 + 27.1
  lak = 190
  printf "1. Prompt dalle voci: %.1f M$ (cassa %.1f%%)\n", prompt, 100*133.614/prompt
  printf "   Protect AI dalle voci: %.1f M$\n", pai
  printf "   Totale con Lakera: %.1f M$\n", prompt + pai + lak
  # Prompt: goodwill + intangibili + attivita nette = prezzo (controllo di quadratura)
  printf "   Quadratura Prompt (goodwill+intangibili+netto): %.1f M$\n", (130353 + 21600 + 7351)/1000
  printf "   Relazioni clienti / prezzo Prompt: %.2f%%\n", 100*1600/159304
  # 2. Vanta: crescita da 300 a 400 M$ in circa 7 mesi (Z3009) e ARR per cliente
  printf "2. Vanta: +%.0f M$ in 7 mesi = %.1f M$ al mese\n", 400-300, (400-300)/7
  printf "   ARR per cliente: apr %.0f $, dic %.0f $ (dic: clienti 'piu di 20.000', quindi tetto)\n", 300e6/16000, 400e6/20000
  # 3. ACN in mesi, contando i giorni uno per uno (art.19: 60 + 30 + 30; risposta del fornitore entro 15 per richiesta)
  base = 60; prog1 = 30; prog2 = 30
  printf "3. ACN: minimo %d giorni (%.1f mesi), massimo senza richieste %d giorni (%.1f mesi)\n", base, base/30.4, base+prog1+prog2, (base+prog1+prog2)/30.4
  printf "   ACN con 2 richieste di integrazione da 15 giorni: %d giorni (%.1f mesi)\n", base+prog1+prog2+30, (base+prog1+prog2+30)/30.4
  printf "   C5: Typ1 valido per i primi 18 mesi, Typ2 dal mese 19; Typ2 osservato >= 6 mesi\n"
  printf "   SecNumCloud: 18-30 mesi = %.1f-%.1f anni\n", 18/12, 30/12
  # 4. Costi C5 per voce (EUR), minimo e massimo (Z3015)
  split("5000 20000 40000", lo, " "); split("25000 60000 120000", hi, " ")
  slo = 0; shi = 0
  for (i = 1; i <= 3; i++) { slo += lo[i]; shi += hi[i] }
  printf "4. C5 tutto incluso: %d-%d EUR; senza consulenza: %d-%d EUR\n", slo, shi, lo[1]+lo[3], hi[1]+hi[3]
  printf "   Contratti da 175k per ripagarlo: %.2f-%.2f; da 80k: %.2f-%.2f (cambio non applicato)\n", (lo[1]+lo[3])/175000, shi/175000, (lo[1]+lo[3])/80000, shi/80000
  printf "   ISO 27001 primo anno: %d-%d EUR (certificato + audit annuale)\n", 10000+4000, 18000+7000
}
