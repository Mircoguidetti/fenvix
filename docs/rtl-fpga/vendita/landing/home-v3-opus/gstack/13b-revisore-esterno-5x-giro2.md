# Revisore esterno, giro 2: sezioni con i numeri a 5x (23/12/2026)

**Verdetto: NON PULITO.** 0 critici, 0 alti, 1 medio, 4 bassi. Con il testo a grandezza normale numeri e lettura sono a posto; il medio esce solo ingrandendo il testo sul telefono.

## Rilievi provati

1. **MEDIO. Sezione CI, telefono con testo ingrandito: i tempi si accavallano.** `css/site.css:151`, `:270`, `:281` (righe alte 50px fisse, colonne 68/58px fisse).
   Prova (Chromium in modo telefono, `text-size-adjust`): 390 px al 150%, i tempi vanno a capo e le righe si coprono di 11 px; 390 px al 200%, 32 px, con "linux_boot" sopra "7h 52m" per 17 px; 320 px già al 130%, nome sopra tempo di 8 px. Al 100% nessun problema. Non provato su un iPhone vero. Con lo zoom di tutta la pagina non succede.
   Correzione provata: `.tests{display:grid;grid-template-columns:minmax(0,1fr) auto auto;column-gap:12px;row-gap:14px}`, `.tests>div{display:contents}`, `.tests .t,.tests .t2{white-space:nowrap}`, `.tests .nm{overflow-wrap:anywhere}`, togliendo le altezze e le colonne fisse: zero accavallamenti da 320 a 390 px fino al 150%, e a 390 px al 200% (i nomi dei test vanno a capo a metà parola).
2. **BASSO. "Still running" tocca il bordo a 901-920 px, con le 8 h di partenza.** `js/page.js:50` (soglia in percentuale, non in larghezza vera).
   Prova: spazio a destra -0,3 px a 901, 0,3 a 905, 2,3 a 920, 7,8 a 960 (a sinistra sono 14). Si legge ancora. Correzione: nascondere la scritta con una regola sulla larghezza vera, come già per i blocchi blu.
3. **BASSO. A 2 h sui telefoni i blocchi blu sono più larghi del loro tempo.** `css/site.css:120`, `:268` (il margine interno impone almeno 18 px, 28 sopra i 600).
   Prova: 24 minuti a 320 px devono essere 11,2 px e sono 18 (come 39 minuti); la pausa di 30 minuti scende da 14 a 7,2 px. A 390: 18 invece di 14. I conteggi restano giusti. Correzione: margine laterale 0 ai blocchi sotto l'8% (provato: 11,2 px).
4. **BASSO. Durante l'animazione numero e testo non concordano.** `js/page.js:65-66` contro `:73` (il testo è calcolato sul totale finale, il numero cambia).
   Prova a 8 h: per circa 4,8 secondi "0 full run in a working day"; alle 11:10 "1 full runs ... with a fix between them". Alla fine è giusto. Correzione: aggiornare i due testi dentro `setDay`.
5. **BASSO. Senza JavaScript la sezione della giornata resta con il solo titolo.** `css/site.css:279`.
   Prova: a 1280 px un riquadro scuro con il titolo e nient'altro, nessun numero. Correzione: lasciare visibile una frase fissa in `<noscript>` (esempio 8 h → 1 h 36 min).

## Controllato e a posto

- **Conti rifatti con un programma separato** (formula diversa): 23 ore su 23 uguali, per numero di prove e per primo risultato, anche "the next day" dalle 15 h in poi. A 8 h: 1 contro 5, 17:00 contro 10:36.
- **CI:** 7h52→1h34 (94,4 min), 5h12→1h02 (62,4), 3h20→40m. Nessun "4x" rimasto in HTML, JS e CSS.
- **Larghezze:** 29 da 320 a 1920 px per tutte le 23 ore: nessuno scorrimento laterale della pagina, nessun numero tagliato, tempo e spunta mai sovrapposti; unico testo oltre il bordo quello del punto 2.
- **Animazioni dall'inizio alla fine:** giornata (320, 375, 1280 px) e CI (375, 1280 px, un giro intero e l’inizio del secondo) arrivano ai valori giusti; i contatori cambiano all'ora giusta.
- **Tastiera** (frecce, Pag, Inizio, Fine), bordo di selezione visibile, valore letto dai lettori di schermo; **"riduci movimento"** mostra subito il finale.
- **Dito:** uno scorrimento verticale partito dal cursore lascia 8 h; il trascinamento funziona.

Limiti: solo Chromium, niente Safari o Firefox; 3D bloccato (`track.js`). Prove in `/tmp/rev12b`.
