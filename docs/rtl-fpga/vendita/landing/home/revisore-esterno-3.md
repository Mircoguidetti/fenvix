# Revisore esterno 3: Home Fenvix (`index.html`)

Domanda: i rilievi del giro 2 (N1 MEDIO, N2, N3, N4 e i BASSI residui) sono corretti? Le modifiche hanno introdotto
nuovi errori (JS, scorrimento laterale a 360/390, layout rotto, numeri in contraddizione)?
Pagina non modificata, niente commit.

## Come ho controllato

- Playwright con Chromium, CDN serviti da copie locali (gsap, ScrollTrigger, lucide, font da `/tmp/fonts.css`).
- Script in `/tmp/ext-review-3/`: `r.js` (giro completo), `m.js` (menu), `x3.js` (controlli mirati, 60 s sull'eroe),
  `n.js` (numeri nel testo della pagina).
- Larghezze 1440x900, 720x900, 390x844, 360x780, movimento normale e ridotto.
- Screenshot: `/tmp/ext-review-3/full-*.png`, `hero-60s.png`, `m390-debug.png`, `m360-debug.png`, `m390-hashes.png`,
  `m360-hashes.png`, `menu-*.png`.

## Nessun errore nuovo (provato con `r.js`, `m.js`, `n.js`)

- Console: 0 errori, 0 avvisi, 0 richieste fallite, a tutte le 4 larghezze e nei due modi di movimento.
- `scrollWidth == clientWidth` a 1440, 720, 390, 360: nessuno scorrimento laterale. Nessun elemento fuori schermo
  (escluso il `pre` del YAML che scorre da solo). Nessun titolo tagliato.
- Stati finali dopo lo scorrimento: tutti i `.rv` visibili, 4 nodi pipeline accesi, terminale completo, gara
  `25% / 100% / 4` con bandierina, barre `.tl` 100% e 9%, 67 icone, finestra eroe `matrix(1,0,0,1,0,0)` opacità 1.
- Menu (`m.js`, 390/720/360): aperto sopra ogni sezione resta chiaro e leggibile; clic su un link porta la sezione a
  80 px dal bordo. Come nel giro 2.
- Numeri (`n.js`): "4x" titolo, "about 4x" sottotitolo, "4.1x" pannello, gara 25%/100%/4, "8 FPGAs" pannello e
  "Up to 8 FPGAs on one instance": coerenti. Nessuna contraddizione nuova.
- Ora c'è `<main>` (riga 313).

## Stato dei rilievi del giro 2

| Rilievo | Stato | Prova |
|---|---|---|
| N1 MEDIO percentuale job | **Corretto** | riga 717: `pct = floor(cycles/2.07e9*100)`. `x3.js`: `t=0.5s ['1,284,405,590','62%']`, `t=60.5s ['1,286,704,471','62%']`; screenshot `hero-60s.png`: "linux_boot 62%" accanto a "Cycles 1,286,707,031". Coerente con 38,4 kHz |
| N2 BASSO Replay con movimento ridotto | **Corretto** | riga 287: `.replay{display:none!important}` sotto `reduce`. `x3.js`: `display 'none'`, gara ferma a `25%`. Con movimento normale il Replay funziona: a metà `['5%','18%']`, alla fine `['25%','100%','4']` |
| N3 BASSO dati tagliati su telefono | **Corretto in parte** | Tabella bit-exact corretta: ora "52.126M", 0 celle tagliate a 390 e 360 (`m360-hashes.png`). Debug ancora tagliato: vedi R1 qui sotto |
| N4 BASSO contrasto finestra eroe | **Corretto** | `.side h4` e `.job em` ora `#93A3A9` a 12 px: 5,97:1. Nomi segnali nel canvas ora `#8796a0` su `#0B1418`: 6,12:1 |
| F-08 bersagli touch | Invariato, BASSO | 98x36, 72x32, 127x34, 30x30: sopra il minimo WCAG 2.2 AA (24x24) |
| F-09 head | Corretto in parte, BASSO | `<main>` aggiunto; mancano ancora favicon e `og:*`, titolo "Fenvix home" |
| F-10 dipendenza da CDN | Invariato, BASSO | scelta normale |
| F-13 "acme" | Invariato, BASSO | `acme/soc-rtl` riga 330, visibile a 1440 (`hero-60s.png`) |

## Rilievi aperti

### R1. BASSO: nel debug su telefono restano tagliati i nomi dei segnali e un valore del bus (residuo di N3)

- **Dove:** righe 509 (nomi) e 734/739 (etichette bus, soglia `len*sx>54`); CSS riga 237 (colonna nomi 120 px).
- **Prova (`x3.js` e `r.js`):** a 720, 390 e 360 `plic.irq_pending[7:0]` 119/165 px e `plic.claim_valid` 119/130 px.
  Etichetta `8000_2f14` finisce a 374 px con SVG a 369 (390) e a 353 con SVG a 339 (360).
  Screenshot `m390-debug.png`: si legge "plic.irq_pend…", "plic.claim_va…" e "8000_2f1". Il segnale tagliato è
  proprio quello dell'asserzione che fallisce ("assertion plic_claim_valid").
- **Perché BASSO:** non rompe il layout, la pagina non scorre di lato, si capisce comunque la scena.
- **Correzione:** sotto 760 px nomi corti (`irq_pending[7:0]`, `claim_valid`) e soglia etichette bus a circa
  `len*sx > 66` (9 caratteri x 6,9 px + 4 px di margine).

## Falsi allarmi controllati

- `.trust` ha colore `--dm2` (3,62:1), ma il testo è negli `span` con `--dm` (6,78:1); `--dm2` colora solo le icone,
  sopra il minimo 3:1 per elementi grafici.
- "04" nel testo della pagina è l'etichetta del bus `irq_pending` nel debug, non una sezione numerata.
- "sources" è una chiave del YAML, non un'etichetta di fonte.

## Verdetto

**PULITO.** Zero CRITICO, zero ALTO, zero MEDIO provati. N1 (MEDIO), N2 e N4 corretti; N3 corretto in parte.
Restano solo BASSI: R1 (debug tagliato su telefono), F-08, F-09 (favicon, og), F-10, F-13.
Nessun errore nuovo introdotto dalle modifiche.
