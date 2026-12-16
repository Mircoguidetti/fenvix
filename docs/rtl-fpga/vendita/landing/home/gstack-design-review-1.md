# gstack design-review, giro 1: Home Fenvix

- Pagina: `docs/rtl-fpga/vendita/landing/home/index.html` (file locale, nessun URL)
- Data: 2026-12-16
- Skill: gstack `design-review` v2.0.0, commit `c2a5f2ad6` (Update CI audit runner rates with historical schedules and marginal cost (#5461)). gstack installato: 1.111.7.0 (c'è un aggiornamento 1.112.0.0, non installato).
- Pagina non modificata, niente commit, niente push.
- Screenshot e script in `/tmp/gstack-dr/` (screenshot in `/tmp/gstack-dr/shots/`). Le copie locali di GSAP, Lucide e font sono servite con Playwright al posto dei CDN bloccati.

## In breve

- **Design Score: B**, **AI Slop Score: B**.
- La pagina è solida: gerarchia chiara, palette rispettata (#EEF1F0, #0F1A1F, #1D4ED8), due font (Archivo e JetBrains Mono), animazioni vere che rispettano `prefers-reduced-motion`, focus visibile, nessuno scroll orizzontale a 375, 390 e 768 px, nessun errore in console.
- Problemi principali: il numero "4x" non ha una prova sulla pagina, molti link non portano da nessuna parte, un bug CSS rompe le barre "FPGA prototype / Fenvix", i passi di "How it works" restano invisibili mentre sono già sullo schermo, e su mobile la waveform del Debug è tagliata.

## Passi eseguiti e saltati

| Passo della skill | Stato | Perché |
|---|---|---|
| Preamble (`gstack-skill-start`) | Eseguito | `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, telemetria off |
| Flusso di upgrade (1.111.7.0 → 1.112.0.0) | Saltato | Servirebbe la rete, e il compito vieta installazioni |
| Messaggi di onboarding (lake-intro, first-run-tip) | Saltati | Sono per l'utente in una sessione interattiva. Ho solo creato i file marker locali |
| Ricerca learnings | Eseguita | Nessun learning trovato |
| Domanda sui learnings tra progetti | Saltata | Non posso fare domande all'utente. Lasciato com'è (deciso da Claude, da rivedere) |
| Controllo working tree pulito | Saltato | Non faccio commit. Il tree ha `landing/home/` non tracciato |
| Browser Aside | Non disponibile | `aside` non è installato (Linux, container) |
| Browser di riserva `$B` (gstack browse) | Non disponibile | `browse/dist` non è compilato. Il setup serve la rete ed è vietato. **Al suo posto ho usato Playwright (Chromium headless)** |
| Designer `$D` (mockup) | Non disponibile | `design/dist` non è installato. Fase 8a.5 saltata |
| Detector impeccable | Saltato | Probe: `IMPECCABLE_NOT_AVAILABLE` più offerta di installazione. La skill raccomanda A (installare), ma il compito vieta di scaricare binari. Scelto "Not now" (deciso da Claude, da rivedere). Detector: "non installato" |
| Fase 0 (scansione meccanica) | Saltata | Serve impeccable |
| DESIGN.md | Non trovato | Calibrato sui token `:root` della pagina e sulla palette di Mirko |
| Fase 1 (prima impressione) | Eseguita | Con Playwright |
| Fase 2 (`gstack-design-measure.ts`) | Saltata | Vuole `--engine aside` o `browse`, e nessuno dei due c'è. Ho estratto font, colori, scala e variabili con il mio script `/tmp/gstack-dr/measure.js` |
| Offerta di salvare DESIGN.md | Non fatta | Scelta: no (deciso da Claude, da rivedere) |
| Fase 3 (audit visivo e checklist) | Eseguita | Desktop 1440, mobile 390, 375 e 768, menu mobile, reduced-motion, senza JS, senza CDN |
| Craft audit (pagina Persuade): `gstack-design-lint` | Eseguito | Sul file HTML: `blocks=18 ask=95 polish=6`. Ho tenuto solo i risultati confermati nella pagina renderizzata |
| Motion review (categoria 7) | Eseguita | Contro la tabella in `sections/motion-review.md` |
| Fase 4 (flussi) | Eseguita in parte | Click sul menu mobile, hover sulle card, Tab da tastiera. Nessun form |
| Fase 5 (coerenza tra pagine) | Saltata | C'è una sola pagina |
| Outside voices (Codex e subagente Claude) | Saltati | `codex` non è installato. Da subagente non ho lo strumento Agent, quindi non posso lanciare un'altra istanza di Claude. `outside_status: unavailable`. **Secondo CLAUDE.md, questo report non è finito finché un revisore esterno nuovo (solo file e domanda) non lo rilegge: deve lanciarlo la sessione principale** |
| Fasi 7-9 (fix loop, commit, re-test) | Saltate | Il compito vieta di modificare la pagina e di fare commit. Tutti i finding sono "deferred" |
| Fase 10 (report nella state root gstack) | Sostituita | Report scritto qui come richiesto. Baseline in `/tmp/gstack-dr/design-baseline.json` |
| Fase 11 (TODOS.md), Capture learnings, telemetria di fine | Saltate | Non c'è TODOS.md. Non scrivo nella state root di gstack. Telemetria off |

Nota sulla regola 4 della skill ("non leggere il codice durante l'audit"): l'ho rispettata per giudicare. Ho letto il sorgente solo dopo, per dare selettore e riga di ogni finding, come chiesto.

## Fase 1: prima impressione (desktop 1440, `/tmp/gstack-dr/shots/d-hero.png`)

- Il sito comunica **competenza tecnica seria**: sembra uno strumento per ingegneri, non una brochure.
- Noto che **il pannello scuro con la waveform animata** sotto il titolo mostra il prodotto vero (regressione, cicli, segnali) e non una foto stock.
- Le prime 3 cose che guardo sono: **1)** il titolo "Simulate your chip at FPGA speed.", **2)** il pannello scuro con la waveform, **3)** il bottone nero "Get started". È l'ordine giusto.
- In una parola: **credibile**.
- Test delle aree: nav, hero, striscia "trust" (linguaggi, F2, CI, Marketplace), Problem, Speed, How it works, CI, Debug, Security, Pricing, CTA finale, footer. Tutte hanno uno scopo chiaro in 2 secondi.
- Trunk test: **PARZIALE (4-5 su 6)**. Si capiscono sito, sezioni e opzioni. Manca la ricerca (normale per una home) e la nav non segna dove sei.
- Modo (classificatore): **PERSUADE**, landing page.

## Fase 2: sistema di design (misurato)

- Font: Archivo (580 elementi) e JetBrains Mono (102 elementi). Due famiglie: ok.
- Scala: h1 84px / interlinea 0.98 / tracking -2.52px, h2 58px, corpo lede 20px. `text-wrap: balance` su h1 e h2: ok.
- Colori: variabili `:root` definite (`--paper #EEF1F0`, `--ink #0F1A1F`, `--blue2 #1D4ED8`, `--blue #2F64F0`, `--sky #8DB3FF`, `--ok`, `--err`, `--amber`). Palette fredda e coerente, sotto le 12 tinte.
- Accento: `.kick` e i link usano `--blue2 #1D4ED8` (contrasto 5.9:1 su #EEF1F0, ok). `--blue #2F64F0` è usato solo per focus e barre.

## Litmus

| # | Domanda | Risposta |
|---|---|---|
| 1 | Marchio e prodotto chiari nel primo schermo? | Sì |
| 2 | Un'ancora visiva forte? | Sì (pannello waveform) |
| 3 | Si capisce leggendo solo i titoli? | Sì |
| 4 | Ogni sezione ha un solo compito? | Sì |
| 5 | Le card servono davvero? | **No** (le 3 card "Problem" e i riquadri con icone sono decorativi) |
| 6 | Il movimento aiuta la gerarchia? | Sì (corsa, waveform, cursore Debug) |
| 7 | Resta premium senza ombre decorative? | Sì |

Criteri di rifiuto immediato: nessuno applicabile.

## Finding

Formato: gravità, dove si trova, prova, correzione. Stato di tutti: **deferred** (non posso modificare la pagina).

### F-01 · ALTO · Il "4x" non ha una prova sulla pagina
- **Dove:** riga 317 (`.lede`: "about 4x faster than multithreaded Verilator"), riga 413 (`.big` 4x), pannello hero "vs Verilator 4.1x", barre della corsa 23% e 94%.
- **Prova:** il lint dà `invented-proof: the metric "4x faster" has no source on the page`. Nella pagina non c'è nessun link, nota o metodo vicino al numero. Screenshot `dv03.png` (il 4x gigante senza fonte).
- **Perché conta:** per un ingegnere di verifica il 4x è l'affermazione principale. Senza metodo (quale design, quanti thread, quale istanza) non ci crede. Craft audit, regola Persuade 3: "prova accanto a ogni affermazione". Questa revisione non controlla se il numero è vero: per farlo serve un benchmark, che è fuori da questo passo.
- **Correzione:** sotto il 4x mettere una riga piccola con design, cicli, Verilator a N thread su quale istanza, e un link "How we measured". Finché la misura non esiste, segnare il numero come `[Needs proof]` o toglierlo.

### F-02 · ALTO · Molti link non portano dove dicono
- **Dove:** riga 305 `Sign in → #top`, righe 302, 320 e 581 `Docs` / `Read the docs → #ci`, riga 568 `Talk to us → #pricing` (porta alla sezione in cui si trova già), riga 502 `irq_storm.fst → #debug` (stessa sezione).
- **Prova:** elenco link estratto da `measure.js`. Nessun link porta a una pagina esterna o a un form.
- **Perché conta:** "Read the docs" che finisce su un pezzo di YAML, o "Talk to us" che non fa niente, consumano fiducia. La regola della skill dice che ogni link deve andare in un posto reale.
- **Correzione:** `Talk to us` → `mailto:` o un form di contatto. `Docs` → la pagina docs vera, o rinominarlo "See CI setup". `Sign in` → toglierlo finché non c'è una console. `irq_storm.fst` → `<span>` non cliccabile, oppure un file d'esempio scaricabile.

### F-03 · MEDIO · Bug CSS: la barra "FPGA prototype" non arriva al 100%
- **Dove:** riga 176 `.tl div{display:grid;grid-template-columns:110px minmax(0,1fr)}`. Il selettore prende anche il `.bar` interno, che diventa una griglia con prima colonna di 110px.
- **Prova:** misura (`/tmp/gstack-dr/tl.js`): con `style="width:100%"` la barra è larga **110px su una pista di 390px**. Fenvix è 10px su 390. Screenshot `tl-reduce.png` e `dv03.png`: la barra grigia si ferma a circa 28% della pista.
- **Correzione:** `.tl>div{...}` al posto di `.tl div{...}`. Aggiungere anche un'etichetta con unità alla fine di ogni barra (per esempio "~hours" / "minutes"). Oggi le barre non dicono cosa misurano (vedi F-06).

### F-04 · MEDIO · I passi di "How it works" restano invisibili mentre sono sullo schermo
- **Dove:** riga 813 `scrollTrigger:{trigger:'#pipe', start:'top 75%'}` con `pt.from(n,{opacity:0,...})` sui `.node`.
- **Prova:** con `#pipe` al 78% dell'altezza, dopo 3 secondi i 4 `.node` sono a y=726 su 900 con **opacity 0** (`/tmp/gstack-dr/pipe.js`, `pipe-78.png`). In `dv04.png` si vede una banda vuota di circa 250px sotto la linea.
- **Perché conta:** tabella motion: "content never hides behind animation timing". L'utente vede spazio vuoto e pensa che la pagina sia rotta.
- **Correzione:** `start:'top 92%'` (come gli altri `.rv` a 88%), oppure animare da visibile (y:24 e opacity 0.4 → 1).

### F-05 · MEDIO · Su mobile la waveform del Debug è tagliata
- **Dove:** `.dbg` a 390px.
- **Prova:** `mv10.png`. "plic.irq_pending" è tagliato. L'etichetta del cursore "48,213," esce dal bordo. "8000_2f1" è tagliato. I primi 4 valori dei bus sono vuoti (le forme sono troppo strette per il testo).
- **Correzione:** sotto i 600px mostrare solo gli ultimi circa 30 cicli attorno al cursore (zoom), mettere i nomi su 100px con `text-overflow:ellipsis`, e ancorare l'etichetta del cursore a destra (`right:0; left:auto`) quando è vicino al bordo.

### F-06 · MEDIO · Elementi da template AI
- **Dove:**
  - `.pain` (righe 370-390): 3 card uguali con icona in un riquadro colorato, titolo e 2 righe.
  - `.meter` (righe 377, 383, 389): barre al 92%, 74% e 84% senza etichetta né significato.
  - Icone in riquadri anche in Debug (3) e Security (3).
  - `.kick` con icona sopra **ogni** h2 (7 volte: "The problem", "Speed", "How it works", "Drops into your CI", "Debug", "Security", "Pricing").
- **Prova:** `dv02.png` (3 card con barre), `dv07.png`, `dv08.png`. Il lint dà `kicker-above-heading` su "How it works" e "Pricing", cioè etichette che ripetono il titolo. La skill elenca "3-column feature grid" e "sparklines/progress filling space" tra i segni AI. Le barre `.meter` sembrano dati ma non sono dati.
- **Correzione:** togliere le `.meter` o dar loro un valore vero con unità (per esempio "8 h per run"). Trasformare le 3 card Problem in una lista con un numero concreto per riga, senza riquadri icona. Tenere il kicker solo dove il titolo è figurato (Speed, Debug) e toglierlo da "How it works" e "Pricing".

### F-07 · MEDIO · Contrasto sotto AA e testo troppo piccolo
- **Dove e misure** (rapporto calcolato sui colori calcolati dal browser):
  - Link e testo del footer, riga 279: `#62747B` su `#0F1A1F` = **3.62:1** (serve 4.5).
  - Commento YAML `.c`, riga 473: `#5C6676` su `#0F1A1F` = **3.05:1**.
  - "State at / Verilator / Fenvix" (intestazione tabella bit-exact): `#62747B` su `#14232A` = **3.30:1**.
  - Etichetta del cursore `.cursor span`, riga 229: bianco su `#E5484D` a 12px = **3.91:1**.
  - Etichette a **11.5px** (`h4`, `em`, `small` del pannello hero), sotto il minimo di 12px.
- **Correzione:** `--dm2` → circa `#7F9096` (circa 5:1 su #0F1A1F). Commento → `#7A8596`. Cursore → `#C9302C` o testo `#0F1A1F`. Etichette → 12px.

### F-08 · MEDIO · Bersagli touch sotto i 44px su mobile
- **Dove (misurato a 390px):** link del footer **22px** di altezza, "Get started" nella nav **36px**, menu **40×40**, "Copy" **32px**, "irq_storm.fst" **34px**, "Replay" **38px**.
- **Prova:** `/tmp/gstack-dr/mt.js`. Il lint dà anche `control-height` sulle righe 62, 83 e 222.
- **Correzione:** `min-height:44px` su `.btn` e `#menu`, e `padding-block:11px` sui link del footer.

### F-09 · MEDIO · Requisiti minimi per una pagina pubblica mancanti
- **Dove:** `<head>` (righe 3-6) e `<body>`.
- **Prova:** misurato in `measure.js`. Non c'è `<main>`, né link "Skip to content", né `meta description`, né favicon, né `og:title` / `og:description`. Il titolo è "Fenvix home". C'è un `h4` ("Regression, commit 4f2a9c1", riga 333) prima del primo `h2`.
- **Correzione:** avvolgere le sezioni in `<main id="main">` e aggiungere uno skip link come primo elemento focusabile. Titolo: "Fenvix: cycle-accurate RTL simulation on AWS FPGAs". Aggiungere meta description, og tags e un favicon SVG dal logo. Cambiare l'`h4` del pannello in `<div>` o `<p>`.

### F-10 · MEDIO · Senza JS o CDN la pagina perde pezzi importanti
- **Dove:** icone Lucide da unpkg, animazioni da GSAP, contenuti costruiti da JS (`.term div` e `.flag` con opacity 0, riga 160 e 212).
- **Prova:**
  - `nocdn-full-s.png` (CDN bloccati): tutte le icone spariscono e i 4 riquadri di "How it works" sono vuoti.
  - `nojs-full-s.png` (JS spento): waveform hero vuota, barre della corsa vuote, terminale CI vuoto, tabella bit-exact vuota, waveform Debug vuota.
  - Il lint dà `content-hidden-at-rest` su `.flag` e `.term div`.
- **Correzione:** mettere le icone come SVG inline (sono poche). Rendere visibile di default lo stato finale (terminale scritto, barre piene) e nasconderlo solo sotto una classe `.js` aggiunta dallo script.

### F-11 · BASSO · Sfondi decorativi
- **Dove:** riga 71 `.hero::before` (griglia a quadretti), riga 72 `.hero::after` (alone), riga 274 `.final::before` (alone blu radiale) e le linee di sfondo della CTA finale.
- **Prova:** `d-hero.png` (griglia leggera), `dv10.png` (alone blu in basso). La skill li elenca come segni AI (`codex-grid-background`, `radial-halo`).
- **Correzione:** togliere la griglia dell'hero. Nella CTA finale tenere le linee a forma di segnale (sono del brand) e togliere l'alone.

### F-12 · BASSO · Stati di interazione incompleti
- **Prova:**
  - 0 regole `:active` e nessun `::selection` (misurato).
  - L'hover sposta l'icona dei bottoni senza `@media (hover:hover)` (lint `ungated-hover-motion`, riga 39).
  - Il focus c'è ed è corretto: outline 2px blu su tutti i link testati con Tab.
- **Correzione:**
  - `.btn:active{transform:translateY(1px)}`.
  - `::selection{background:#1D4ED8;color:#EEF1F0}`.
  - Mettere gli hover che muovono qualcosa sotto `@media (hover:hover) and (pointer:fine)`.

### F-13 · BASSO · Nome segnaposto "acme" nel pannello hero
- **Dove:** riga 328 `acme/soc-rtl`.
- **Prova:** `d-hero.png`, in alto a sinistra del pannello. La skill vieta nomi segnaposto (Acme) nei dati d'esempio.
- **Correzione:** un nome credibile e neutro, per esempio `riscv-soc/rtl`.

### F-14 · BASSO · Footer povero
- **Dove:** riga 586 `<footer>`.
- **Prova:** il testo del footer è solo "FENVIX | Fast RTL simulation on AWS FPGAs | How it works | Debug | Security | Pricing | Docs". Non ci sono contatto, privacy, termini né ©.
- **Correzione:** aggiungere contatto (email), privacy, termini, © 2026, quando gli URL esistono.

### F-15 · BASSO · Testo lungo
- **Prova:** 960 parole visibili (il lint consiglia al massimo 450). Il paragrafo hero ha 27 parole su 3 righe (`d-hero.png`).
- **Correzione:** hero in una frase, per esempio "Cycle-accurate RTL simulation on AWS FPGAs, about 4x faster than Verilator.". Il resto va nelle sezioni sotto.

Note (polish, non contano nel voto):
- Spaziature fuori dalla scala di 4px (28 valori, per esempio `gap:14px`, `padding:30px`).
- 3 gap di colonna diversi (64px, `clamp(28px,5vw,64px)`, `clamp(32px,6vw,80px)`).
- Bordo sottile più ombra larga su `.app`.

## Voti

| Categoria | Voto | Motivo |
|---|---|---|
| Gerarchia visiva | A | Focus chiaro, CTA unica per vista |
| Tipografia | B+ | Etichette a 11.5px |
| Colore e contrasto | B+ | F-07 |
| Spaziatura e layout | A | Solo note polish |
| Stati di interazione | C+ | F-02, F-08 |
| Responsive | B+ | F-05 |
| Contenuto | C+ | F-01, F-09 |
| AI slop | B | F-06 |
| Movimento | B+ | F-04 (reduced-motion rispettato: 0 animazioni attive e stati finali mostrati, `reduced-speed.png`) |
| Performance percepita | B+ | F-10 |

**Design Score: B · AI Slop Score: B** ("prodotto vero in primo piano, ma card con icone ed etichette sopra ogni titolo tradiscono il template"). Detector: non installato.

## Quick wins (meno di 30 minuti ciascuno)
1. `.tl div` → `.tl>div` (F-03): una riga.
2. `start:'top 75%'` → `'top 92%'` su `#pipe` (F-04): una riga.
3. Sistemare i link `Talk to us`, `Docs`, `Sign in` (F-02).
4. `--dm2` più chiaro e `min-height:44px` sui bottoni (F-07, F-08).
5. Title, meta description, favicon, `<main>` e skip link (F-09).

## Riga per la PR
"Design review found 15 issues, fixed 0 (review only). Design score B, AI slop score B."
