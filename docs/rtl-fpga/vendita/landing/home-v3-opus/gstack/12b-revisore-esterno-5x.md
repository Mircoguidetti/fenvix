# 12b. Revisore esterno: numeri della home e "5x" (23/12/2026)

**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 1.

Revisore indipendente: ho letto `index.html`, `css/site.css`, `js/page.js`, `js/track.js` e `README.md`; la cartella
`gstack/` non l'ho letta. Il valore 5x e i testi non sono stati giudicati (decisi dal proprietario).

## Rilievo

**BASSO: a 320 px di larghezza due nomi di test finiscono sopra il tempo di Verilator** (`css/site.css:266-267`).
- Prova (Chromium, 320 px): "linux_boot" e "dma_stress" coprono la prima cifra del tempo di Verilator per 6 px ("7h 52m", "3h 20m").
  A 330 px restano 4 px di spazio, a 360 px 34 px: succede solo sui telefoni più stretti. I numeri sono giusti.
- Correzione (provata a 320 px: 16 px di spazio, niente tagliato): colonne più strette,
  `@media(max-width:330px){.tests>div{grid-template-columns:minmax(0,1fr) 58px 58px;gap:6px}}`.

## Conti rifatti

- **5x nei testi**: titolo, sottotitolo, menu, `description`, `og:title`, `og:description`, nota sotto la giornata,
  "in a fifth of the time" (testo per lettori di schermo) e `SPEED = 5` dicono tutti la stessa cosa. Nessun "4x" rimasto
  nella pagina; nel README c'è solo come storia.
- **Giornata, ore da 2 a 24** (23 posizioni, a 1440, 820 e 375 px): prove complete, ora del primo risultato e testo per
  lettori di schermo uguali a un conto scritto a parte. A 8 h: Verilator 1 (fine 17:00); Fenvix 5, da 1 h 36 min, fine
  10:36, 12:42, 14:48, 16:54, 19:00. Singolare, plurale, "with a fix between them" e "the next day" (da 15 h) corretti.
- **Valori scritti nell'HTML** prima dello script (8 h, 17:00, 10:36, 1, 5, 19:00): uguali a quelli calcolati.
- **CI**: 472/5 = 94,4 → 1h 34m; 312/5 = 62,4 → 1h 02m; 200/5 = 40 → 40m. I minuti sono troncati.
- **Registro sicurezza**: somma 1177 MB = 1,15 GB, come scritto; 8 FPGA (da 0 a 7), come nel testo.
- **Debug**: ciclo 48,213,907 e 36 cicli uguali nel disegno e nel testo per lettori di schermo.

## Prove fatte

- Animazione della giornata, 1440 e 375 px: Fenvix sale 0→5 e Verilator 0→1 agli orari giusti; finisce su 1 e 5 alle 19:00.
  Il cursore mosso a metà animazione (9 h) la ferma e mostra subito i valori finali giusti (1 e 4).
- Animazione CI, 1440 e 375 px: da 3 a 2 a 1 prove in corso, poi "All checks have passed" con 1h 34m, 1h 02m, 40m; riparte bene.
- Registro sicurezza (1440 px): un giro intero, il totale torna a 1.15 GB.
- "Riduci movimento": giornata, CI, debug e registro mostrano subito i valori finali.
- Senza JavaScript: cursore, giornata, punteggi, CI e registro sono nascosti; nessun numero sbagliato o vuoto visibile.
- 17 larghezze da 320 a 1920 px, con tutte le ore: nessuna scritta tagliata nelle barre, nessuno scorrimento laterale.
  Unica eccezione: il rilievo sopra.
- Limite: provato solo con Chromium, non con Safari o Firefox.
