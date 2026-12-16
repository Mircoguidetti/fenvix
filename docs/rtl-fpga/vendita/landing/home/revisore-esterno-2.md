# Revisore esterno 2: Home Fenvix (`index.html`)

Domanda: la Home è pronta da mostrare al fondatore come landing page premium per sviluppatori (livello Linear, Vercel o Modal)?
Pagina non modificata, niente commit, niente push.

## Come ho controllato

- Playwright con Chromium. CDN serviti da copie locali: gsap 3.12.5 e ScrollTrigger, lucide 0.469.0, font da `/tmp/fonts.css`.
  Script in `/tmp/ext-review-2/`: `r.js` (giro completo), `m.js` (menu), `x.js` (controlli mirati).
- Larghezze: 1440x900, 720x900, 390x844, 360x780, con movimento normale e ridotto (`reduce`). Scorrimento 200 px ogni
  120 ms, poi attesa di 4,5 s.
- Screenshot: `/tmp/ext-review-2/full-*.png` (pagina intera), `c1440-*.png` e `c390-*.png` (pezzi), `menu-*.png`,
  `hero-60s.png`, `m360-debug.png`, `m360-hashes.png`.

## Cosa va bene (provato con `r.js`)

- Nessun errore né avviso in console e nessuna richiesta fallita, a tutte le 4 larghezze e nei due modi di movimento.
- `scrollWidth == clientWidth` a 1440, 720, 390, 360: nessuno scorrimento laterale. Nessun elemento esce dallo schermo
  (fuori dal `pre` del YAML, che scorre da solo). Nessun titolo tagliato.
- 67 icone Lucide disegnate, 0 `i[data-lucide]` rimasti. Nessuna emoji (`\p{Extended_Pictographic}`: 0), nessun form o
  campo (`form,input,textarea`: 0), nessuna sezione numerata, nessuna etichetta MEASURED/ESTIMATED o fase.
- Dopo lo scorrimento: tutti i `.rv` a opacità 1, i 4 passi di "How it works" visibili e accesi, terminale completo,
  gara `25% / 100% / 4`, bandierina "Passed" visibile, finestra hero `matrix(1,0,0,1,0,0)` opacità 1.
- Movimento ridotto: stessi stati finali, contatori fermi, animazioni CSS spente.
- Palette: `--paper #EEF1F0`, `--ink #0F1A1F`, `--blue2 #1D4ED8` usati come base.

## Stato dei rilievi del giro 1

| Rilievo giro 1 | Stato | Prova |
|---|---|---|
| R1 ALTO "FPGA speed" nel titolo | **Corretto** | h1 ora "Simulate your SoC 4x faster, on AWS FPGAs." (riga 316) |
| R2 ALTO YAML contro Security | **Corretto** | `runs-on: [self-hosted, aws]` + `aws-actions/configure-aws-credentials@v4` con ruolo (righe 467-473); testo CI: "runs on a CI runner in your own AWS account" |
| R3 ALTO menu su sezioni scure | **Corretto** | `m.js` a 390, 720, 360, menu aperto sopra `#speed` e `#security`: `cls:"solid open"`, `bg rgb(238,241,240)`, brand/menu `rgb(15,26,31)`, CTA nero con testo bianco. Screenshot `menu-390-speed.png`: barra chiara, logo, X e "Get started" leggibili. Chiudendo torna `inv` scuro con icona bianca. Clic su un link: menu chiuso e sezione a 80 px dal bordo |
| R4 MEDIO gara 31% | **Corretto** | stato finale `25% / 100% / 4` a tutte le larghezze |
| R5 MEDIO barre `.tl` | **Corretto** | `.tl>div`; barre `390/390` e `35/390` a 1440 (100% e 9%) |
| R6 MEDIO velocità incoerenti | **Corretto in parte** | contatore 38,4 kHz (riga 712) e ticker 42.000 cicli ogni 1,1 s = 38,2 kHz: ora coerenti. Resta la percentuale del job: vedi nuovo rilievo N1 |
| R7 MEDIO "Sign in" | **Corretto** | il link non c'è più nell'HTML |
| R8 BASSO etichetta cursore debug | **Corretto in parte** | etichetta ora dentro la card (a 390: 211..299 px, card 20..370). Restano nomi e valori tagliati: vedi N3 |
| R9 BASSO link interni | Per scelta | richiesto dal fondatore (solo Home) |
| Design F-01 (4x senza fonte) | Per scelta | requisito del fondatore |
| Design F-02 (link) | Per scelta / corretto | "Sign in" e "Talk to us" tolti; gli altri puntano a sezioni come richiesto |
| Design F-03 barre | **Corretto** | come R5 |
| Design F-04 pipeline invisibile | **Corretto** | `start:'top 92%'` (riga 813); nodi a opacità 1 dopo lo scorrimento |
| Design F-05 debug mobile | **Corretto in parte** | vedi N3 |
| Design F-06 aspetto da template | Gusto | le `.meter` vuote sono state tolte; kicker e riquadri icona restano (non è un errore provabile) |
| Design F-07 contrasto | **Corretto in parte** | commento YAML 5,81:1, footer 6,78:1, intestazione hash 6,18:1, cursore 5,53:1. Resta il testo `--dm2` nella finestra dell'eroe: vedi N4 |
| Design F-08 bersagli touch | Non corretto, BASSO | "Get started" nav 98x36, Copy 72x32, `irq_storm.fst` 127x34, copia comando 30x30, link footer 78x22. Sono sopra il minimo WCAG 2.2 AA (24x24 px, criterio 2.5.8); sotto i 44 px è una raccomandazione, non un errore AA |
| Design F-09 head/semantica | Corretto in parte, BASSO | aggiunta la `meta description`; mancano ancora `<main>`, favicon, `og:*`; titolo "Fenvix home". Non cambia quello che vede il fondatore |
| Design F-10 senza JS/CDN | Non corretto, BASSO | icone e animazioni dipendono dai CDN (scelta normale per una pagina con librerie) |
| Design F-13 "acme" | Non corretto, BASSO | `acme/soc-rtl` riga 328, visibile a 1440 (`hero-60s.png`) |

## Nuovi rilievi

### N1. MEDIO: la percentuale del job nell'eroe corre circa 300 volte più veloce del contatore dei cicli

- **Dove:** riga 714, `pct = Math.min(99, pct + dt*0.0006)`, contro riga 712, `cycles += Math.round(dt*38.4)`.
- **Prova (`x.js`, 1440, pagina ferma sull'eroe 60 s):** `t=0.5s ['1,284,405,966','61%']`, `t=60.5s ['1,286,704,214','97%']`.
  In 60 s i cicli crescono di 2,3 milioni (0,18% del totale), la percentuale di 36 punti. Con 1,284 miliardi di cicli
  al 62%, il job intero è circa 2,07 miliardi di cicli: il 36% sono circa 745 milioni di cicli, cioè 5,4 ore a 38,4 kHz,
  non 60 s. Dopo circa 62 s si blocca a 99% e non finisce mai. Screenshot `hero-60s.png`: "linux_boot 97%" accanto a
  "Cycles 1,286,706,133". È lo stesso pannello: un ingegnere di verifica che guarda la pagina lo vede.
- **Correzione:** calcolare la percentuale dai cicli (`pct = cycles / 2.07e9 * 100`, quindi resta a 62% e sale di
  0,002% al secondo), oppure non farla avanzare.

### N2. BASSO: "Replay" della gara non fa nulla con movimento ridotto

- **Dove:** il listener di `#replay` (riga 807) esiste solo nel ramo GSAP con movimento normale; il bottone resta visibile.
- **Prova (`x.js`, 1440, `reduce`):** prima del clic `['25%','25%']`, dopo clic e 1,5 s `['25%','25%','object']`
  (gsap caricato, nessun effetto).
- **Correzione:** nascondere `#replay` quando `reduce` è vero.

### N3. BASSO: su telefono il debug e la tabella bit-exact tagliano dati

- **Prova (`r.js` e `x.js`):** a 720, 390 e 360 `plic.irq_pending[7:0]` e `plic.claim_valid` hanno
  `scrollWidth > clientWidth`; a 360 la scritta `8000_2f14` finisce a 353 px, l'SVG a 339 px (`m360-debug.png`:
  "8000_2f" tagliato). Nella tabella bit-exact a 360 le celle dei cicli sono 77 px su 120 di testo
  (`cycle 52,126,000 77/120`): si legge "cycle 52,0..." e "52,1..." (`c390-1.png`), cioè proprio il ciclo sparisce.
- **Correzione:** sotto 760 px nomi corti (`irq_pending[7:0]`, `claim_valid`), etichette bus solo se `len*sx > 64`;
  nella tabella togliere la parola "cycle" o dare più spazio alla prima colonna.

### N4. BASSO: testo della finestra eroe sotto 4,5:1

- **Prova (`x.js`):** `.side h4` ("Regression, commit 4f2a9c1") e `.job em` (tempi) sono `#62747B` a 11,5 px su circa
  `#142630`: 3,19:1. I nomi dei segnali nel canvas `#5c6676` su `#0B1418`: 3,21:1 (il canvas ha `role="img"`, quindi
  è un'immagine).
- **Perché BASSO:** è testo secondario di una finestra d'esempio, non un'informazione di vendita.
- **Correzione:** `--dm2` circa `#7F9096` e 12 px.

## Cosa non ho trovato come errore

- Coerenza dei numeri: 4x nel titolo, "about 4x" nel sottotitolo, 4.1x nel pannello, gara 25% contro 100%, "a quarter of
  the wait": coerenti. 8 FPGA nel pannello, nel YAML e in "Up to 8 FPGAs on one instance" (f2.48xlarge). "Compile in
  minutes" e "done in 3m 52s": coerenti. Ciclo del guasto `48,213,907` uguale in intestazione e cursore, cursore sul
  segmento rosso (6+5+6+7 = 24 cicli su 34 = 72%).
- Sicurezza: runner self-hosted nel conto, compilatore "on your host", F2 nel conto, prezzo orario AMI su Marketplace
  (misurato da AWS, senza chiamate verso Fenvix): nessuna contraddizione con "No connection back to Fenvix".
- Durante la gara il numero grande conta da 1 a 4 mentre le barre corrono (es. 2,6x a metà): è un conteggio animato, gusto.

## Verdetto

**PULITO.** Zero CRITICO, zero ALTO provati. I 3 ALTI del giro 1 sono corretti.
Restano: 1 MEDIO nuovo (N1, percentuale del job), BASSI: N2, N3, N4 e i residui del design review (F-08, F-09, F-10, F-13).
