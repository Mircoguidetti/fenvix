# gstack design-review, giro 3: Home Fenvix (sito compilato)

- Pagina: `http://localhost:8765/` = `/home/claude/fenvix-landing/dist/` (compilata con `npm run build` da `/home/claude/fenvix-landing/index.html`; `dist/index.html` è identico al sorgente, controllato con `cmp`).
- Data: 2026-12-16.
- Skill: gstack `design-review` v2.0.0, commit `c2a5f2ad6` (Update CI audit runner rates with historical schedules and marginal cost (#5461)). gstack 1.111.7.0 (c'è 1.112.0.0, non installato).
- Nessun file modificato, niente commit, niente push.
- Script e screenshot: `/tmp/gstack-dr3/` (script `p1.js` … `p18.js`, screenshot in `/tmp/gstack-dr3/shots/`). Browser: Playwright con Chromium headless; Google Fonts serviti dalle copie locali (`/tmp/fonts.css`, `/tmp/libs/node_modules`).

## In breve

- Le 7 richieste di Mirko di questo giro sono fatte. Due sono fatte solo in parte: **(1)** sezioni solo bianco e scuro: le sezioni sì, ma la barra di navigazione quando scorri è grigio chiaro `#EEF1F0` e in fondo alla hero e alla CTA c'è un alone azzurro (F-3, F-4); **(3)** il chip si costruisce a strati in hero e CTA, ma la CTA parte da un punto a caso del ciclo (F-11).
- Nessun errore in console, nessuna richiesta fallita, nessuno scorrimento laterale a 1440, 768, 390 e 360 px. Movimento ridotto corretto. L'animazione del chip ora si ferma davvero fuori schermo (il problema F-5 del giro 2 è risolto).
- Problemi più seri: **(F-1)** se nel commit manca la cartella `site/vendor/`, il build su Vercel si ferma con errore (provato); **(F-2)** tutti i bottoni "Get started" e "Start a pilot" portano alla sezione Pricing, e quelli dentro Pricing non portano da nessuna parte.

## Passi eseguiti e saltati

| Passo della skill | Stato | Perché |
|---|---|---|
| Preamble (`gstack-skill-start`) | Eseguito | `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, telemetria off |
| Upgrade 1.111.7.0 → 1.112.0.0 | Saltato | Il compito vieta upgrade e download |
| Domanda sulla telemetria | Saltata | Non posso fare domande all'utente. Lasciata off (deciso da Claude, da rivedere) |
| Prior learnings / domanda cross-project | Saltate | `LEARNINGS: 0`, nessun learning; domanda non fatta, impostazione lasciata com'è (deciso da Claude, da rivedere) |
| Controllo working tree pulito | Saltato | Non faccio commit. Il tree è sporco: `M 404.html`, `M index.html`, `M scripts/build.mjs`, `M vercel.json`, `?? site/vendor/` (vedi F-1) |
| Browser Aside | Non disponibile | `aside` non installato (container Linux) |
| Browser di riserva `$B` | Non disponibile | `browse/dist/browse` non compilato; il setup serve la rete. **Usato Playwright** |
| Designer `$D` (mockup) | Saltato | Non installato; la fase 8a.5 non serve (niente fix) |
| Detector impeccable / Fase 0 | Saltati | Probe: `IMPECCABLE_NOT_AVAILABLE` |
| DESIGN.md | Non trovato | Calibrato sui token `:root` della pagina (`--paper:#fff`, `--ink/--d0:#0F1A1F`, `--blue:#2F64F0`) e sulle richieste di Mirko |
| Fase 1 (prima impressione) | Eseguita | `shots/d-hero-0.8s.png`, `d-hero-9s.png`, `d-full.png` |
| Fase 2 (`gstack-design-measure.ts`) | Saltata | Vuole `--engine aside` o `browse`, assenti. Colori, sfondi e testo misurati con script Playwright (`p2.js`, `p8.js`, `p14.js`) |
| Fase 3 (audit pagina) | Eseguita | 1440/768/390/360, console, file mancanti, contrasto sopra il chip, logo, 404 |
| Craft audit: `gstack-design-lint` | Eseguito su `dist/index.html` | `blocks=21 ask=104 polish=4`. I 17 `pure-black-white` sono il bianco puro **chiesto da Mirko** ("un bianco pulito"): non li conto. `content-hidden-at-rest` su `.ddp` è giusto (è un menu a tendina); quello su `.term` è F-13. `vh-height` sulla hero: nessun difetto visto, non lo conto |
| Motion review (categoria 7) | Eseguita | Contro la tabella di `sections/motion-review.md` |
| Fase 4 (flussi) | Eseguita | Menu Product con mouse e tastiera, menu mobile, link e bottoni |
| Fase 5 (coerenza) | Eseguita | Home e 404 (le altre pagine non sono più pubblicate) |
| Outside voices (Codex e subagente Claude) | Saltati | `codex` non installato; da subagente non ho lo strumento Agent. `outside_status: unavailable`. **Secondo CLAUDE.md serve un revisore esterno nuovo (solo file e domanda), da lanciare dalla sessione principale** |
| Fasi 7-9 (fix, commit, re-test) | Saltate | Il compito vieta modifiche e commit. Tutti i rilievi sono "deferred" |
| Fase 10 (report nella state root) | Sostituita | Report scritto qui come richiesto |
| Fase 11, Capture learnings, telemetria di fine | Saltate | Niente TODOS.md; non scrivo nella state root; telemetria off |

Regola 4 della skill ("non leggere il codice durante l'audit"): giudicato sulla pagina renderizzata; il sorgente l'ho letto solo dopo, per dare le righe.

## Prima impressione (desktop 1440)

- Il sito comunica **uno strumento tecnico serio, pulito**. La hero ora è solo testo e chip: molto più calma del giro prima.
- I primi 3 punti dove va l'occhio: il titolo "Simulate your SoC 4x faster, on AWS FPGAs.", il bottone nero "Get started", poi le piste blu che si accendono ai lati.
- In una parola: **ingegneristico**.

## Le richieste di Mirko, una per una

| # | Richiesta | Esito | Prova |
|---|---|---|---|
| 1 | Sfondi delle sezioni: solo un bianco pulito e uno scuro `#0F1A1F` | **Sì per le sezioni, con due eccezioni (F-3, F-4)** | `p2.js`: body, hero e footer `rgb(255,255,255)`; `problem`, `how`, `ci`, `debug`, `pricing`, `final` trasparenti (quindi bianco); fascia `trust`, `speed`, `security` `rgb(15,26,31)`. Nessun altro sfondo di sezione. I colori `#14232A` e `#1A2C34` sono solo dentro le card delle sezioni scure |
| 2 | CTA finale e footer chiari | **Sì** | `p2.js`: `section.final` trasparente su body bianco, `footer` `rgb(255,255,255)`; `shots/full-part4.png` |
| 3 | Hero e CTA con sfondo in movimento, un chip che si costruisce a strati | **Sì** (nota F-11 sulla CTA) | `p3.js` + `shots/strip-h.png`, `shots/strip-c.png`: prima i blocchi, poi le piste strato per strato (pixel disegnati hero 14k→69k in 9 s), pausa, dissolvenza a circa 13,5-14,5 s, poi un chip nuovo (86k a 26 s). Stessa cosa nella CTA. 60 fps anche a 390 px con CPU rallentata 4 volte (`p15.js`: mediana 16,7 ms, massimo 16,8 ms) |
| 4 | Navbar con solo "Product" (tendina: Speed, How it works, CI integration, Debug, Pricing), "Security", "Docs" | **Sì** | `p5.js`: la nav contiene il bottone `Product` con 5 voci nell'ordine giusto, poi `Security` e `Docs`, più il bottone "Get started". `shots/dd-key-focus.png`, `shots/m-open-top.png` |
| 5 | Hero pulita, senza dashboard del prodotto | **Sì** | `shots/d-hero-0.8s.png`: titolo, sottotitolo, due bottoni, comando; nessun pannello |
| 6 | Logo FENVIX del repo | **Sì** | `p13.js`: il tracciato del logo in nav e footer è identico a quello di `favicon.svg`; id dei gradienti diversi (`mk0`, `mkF`), nessun id duplicato |
| 7 | Solo la Home pubblicata; le pagine vecchie vanno a `/` con `vercel.json`; 404 nuova e semplice | **Sì** (ma vedi F-1 prima del push) | `dist/` contiene solo `index.html`, `404.html`, `site/vendor/` (3 file) e le icone. `vercel.json` è JSON valido e manda a `/` (302) `/docs`, `/docs/*`, `/llms.txt`, `/llms-full.txt`, `/pricing`, `/security`, `/developers`, `/use-cases/*`, `/estimate`, `/product/*`, con e senza `/` finale: copre tutte le pagine che il build vecchio pubblicava (`git show HEAD:scripts/build.mjs`). La 404 è nuova (`shots/404-1440.png`): titolo, una riga, un bottone per tornare alla home. I redirect li ho controllati leggendo il file: un server locale non li applica, quindi vanno riprovati sul sito live |

Altri controlli chiesti:

- **File che mancano:** 0 risposte ≥400 e 0 richieste fallite sulla home a 1440, 768, 390, 360 (`p1.js`, `p8.js`); 404 senza richieste fallite (`p12.js`).
- **Errori in console:** 0 errori e 0 avvisi su tutte le prove.
- **Scorrimento laterale:** `scrollWidth == clientWidth` a 1440, 768, 390 e 360, e nessun elemento fuori dal bordo (`p8.js`).
- **Menu mobile:** si apre, `aria-expanded` passa a `true`, Esc lo chiude e rimette il focus sul bottone; sopra le sezioni scure il pannello è bianco pieno e si legge bene (`shots/m-open-speed.png`, `shots/m-open-security.png`). Nota F-8 sull'etichetta.
- **Tendina Product:** si apre con il mouse (hover) e con il click, si chiude cliccando fuori; da tastiera Enter la apre, Tab passa le 5 voci con anello di focus blu 2 px (`shots/dd-key-focus.png`), le voci portano alla sezione giusta. Problemi F-6 e F-7.
- **Movimento ridotto:** il chip è disegnato finito e fermo (0 chiamate di disegno in 2 s), nessun testo nascosto, i numeri della sezione Speed sono già al valore finale (`p10.js`, `shots/rm-hero.png`, `shots/rm-speed.png`).
- **Leggibilità sopra il chip** (chip completo, caso peggiore, `p14.js`): link della nav 6,05:1; sottotitolo hero 1° percentile 4,81:1, mediana 5,9:1; sottotitolo CTA 1° percentile 5,54:1. Sotto 4,5 vanno solo singoli pixel delle linee da 1 px.

## Rilievi

### F-1 · ALTO · Se nel commit manca `site/vendor/`, il build su Vercel si ferma

- **Dove:** `scripts/build.mjs` riga 228 copia `site/vendor` in `dist/`; `git status --porcelain` dà `?? site/vendor/` (cartella non in git, non ignorata da `.gitignore`).
- **Prova:** ho copiato in `/tmp/gstack-dr3/buildtest/` solo i file in git più i 4 file modificati (come sarebbe il repo su Vercel senza `site/vendor/`) e lanciato `node scripts/build.mjs`: `Error: ENOENT: no such file or directory, lstat '.../site/vendor'`, uscita 1. Nel giro 2 la stessa cartella mancante toglieva tutte le icone; ora il build fallisce del tutto.
- **Perché conta:** dopo il push su `main` Vercel non pubblica niente di nuovo.
- **Correzione:** nel commit aggiungere anche `site/vendor/` (`git add index.html 404.html vercel.json scripts/build.mjs site/vendor/`), poi controllare sul sito live che le tre richieste `/site/vendor/*.js` rispondano 200.

### F-2 · ALTO · I bottoni d'azione non portano da nessuna parte

- **Dove:** `index.html` righe 337, 352, 562, 572, 584: tutti i "Get started" e "Start a pilot" hanno `href="#pricing"`.
- **Prova (`p17.js`):** dentro la sezione Pricing, "Start a pilot" sposta la pagina di 258 px (6880 → 6622, solo per allineare la sezione) e "Get started" non la sposta per niente (6622 → 6622). Nessun modulo, mail o pagina dopo. `shots/pricing-after-Get-started.png`.
- **Perché conta:** l'azione principale della pagina finisce in un giro chiuso: hero → Pricing → stesso punto. Chi è pronto a provare non ha un passo successivo.
- **Correzione:** decisione di Mirko, perché il prodotto non è ancora in vendita: per esempio rinominare in "Talk to us" / "Join the pilot" e puntare a un indirizzo mail vero o a un modulo. Finché non c'è, almeno i due bottoni dentro Pricing non devono puntare a Pricing.

### F-3 · MEDIO · Quando scorri, la barra di navigazione è grigio chiaro, non bianca

- **Dove:** `index.html` riga 61: `nav.solid{background:rgba(238,241,240,.82)}` (cioè `#EEF1F0`, il grigio della versione vecchia).
- **Prova (`p4.js`):** a y = 400, 1200, 3500, 7700 (sopra sezioni bianche) il pixel della nav è `rgb(241,244,243)`, mentre la sezione sotto è `rgb(255,255,255)`. `shots/nav-1200.png`, `shots/c5-top.png`.
- **Perché conta:** è proprio la "variante di bianco" che Mirko ha chiesto di togliere, e si vede in cima allo schermo per quasi tutto lo scorrimento.
- **Correzione:** `nav.solid{background:rgba(255,255,255,.85)}`; la riga sotto con il bordo `var(--line)` basta a staccarla.

### F-4 · MEDIO · Alone azzurro in fondo alla hero e alla CTA

- **Dove:** `index.html` riga 97 (`.hero::after`, radial-gradient blu `.12`) e riga 300 (`.final::before`, radial-gradient blu `.16`).
- **Prova (pixel letti sugli screenshot):** hero a (720, 820) `rgb(232,238,253)`, ai lati `rgb(255,255,255)`; a 390 px `rgb(231,237,253)` su metà della parte bassa (`shots/r390-hero.png`). CTA a y = 8165 `rgb(227,234,253)` e 10 px sotto, nel footer, `rgb(255,255,255)`: si vede un taglio netto tra CTA azzurrina e footer bianco (`shots/full-part4.png`).
- **Perché conta:** è una seconda "variante di bianco" (azzurra) contro la richiesta 1; nel catalogo gstack è anche un segno tipico delle pagine fatte con l'AI (`[radial-halo]`); il chip basta già a dare profondità.
- **Correzione:** togliere `.hero::after` e `.final::before` (o portare l'opacità sotto `.04`) e riguardare a 1440 e 390.

### F-5 · MEDIO · "Docs" e "Read the docs" portano alla sezione CI (rimasto dal giro 2)

- **Dove:** `index.html` righe 334 (nav "Docs"), 353 e 585 ("Read the docs"), 595 (footer "Docs"): tutti `href="#ci"`.
- **Prova (`p5.js`):** elenco dei link; "Docs" porta allo stesso posto di Product → "CI integration".
- **Perché conta:** chi clicca "Docs" si aspetta una documentazione e trova un pezzo di YAML; la nav ha due voci per lo stesso punto.
- **Correzione:** Mirko vuole "Docs" in nav e una pagina nuova da pianificare: finché non c'è, rinominare i due bottoni in "See the CI setup"; la voce "Docs" della nav va collegata alla pagina nuova quando esiste.

### F-6 · MEDIO · Esc dentro la tendina Product fa perdere il focus

- **Dove:** `index.html` riga 618: su Escape chiama `setDD(false)` ma rimette il focus solo per il menu mobile.
- **Prova (`p7.js`):** Enter su Product, Tab su "Speed", Esc → la tendina si chiude e `document.activeElement` è `BODY`; nessun anello di focus visibile. Con Esc premuto sul bottone Product, invece, il focus resta sul bottone.
- **Perché conta:** chi usa la tastiera non vede più dove si trova.
- **Correzione:** nello stesso gestore, se il focus era dentro `#dd`, chiamare `ddb.focus()` dopo `setDD(false)`.

### F-7 · BASSO · Uscendo con Tab dalla tendina, resta aperta

- **Prova (`p7.js`):** dopo la quinta voce (Pricing) un altro Tab porta il focus su "Security" ma `aria-expanded` resta `true` e il pannello resta visibile sopra la hero.
- **Correzione:** su `focusout` di `#dd`, se il nuovo focus è fuori da `#dd`, chiudere la tendina.

### F-8 · BASSO · Il bottone del menu mobile dice sempre "Open menu"

- **Dove:** `index.html` riga 338, `aria-label="Open menu"`; nessuno script lo cambia.
- **Prova (`p9.js`):** a menu aperto `aria-expanded="true"` ma `aria-label` resta "Open menu" mentre l'icona mostra la X.
- **Correzione:** alla apertura `aria-label="Close menu"`, alla chiusura di nuovo "Open menu".

### F-9 · BASSO · L'etichetta sopra il titolo va a capo male su telefono

- **Dove:** `.pill` (righe 98-101 e 348).
- **Prova:** a 390 e 360 px "Built for AWS / F2" e "Runs in your own AWS / account" vanno su due righe ciascuno, con "F2" da solo (`shots/r390-hero.png`, `shots/r360-hero.png`).
- **Correzione:** sotto 480 px nascondere la seconda parte ("Runs in your own AWS account") o mettere `white-space:nowrap` sul badge e accorciare il testo.

### F-10 · BASSO · Dopo un salto a una sezione resta una striscia della sezione prima

- **Dove:** riga 29 `html{scroll-padding-top:80px}`, mentre la nav è alta 69 px.
- **Prova:** cliccando un link a `#pricing` la sezione parte a 80 px; tra 69 e 80 px si vede una striscia scura di 11 px della sezione Security (`shots/pricing-after-Get-started.png`).
- **Correzione:** `scroll-padding-top:69px` (la sezione ha già il suo spazio in alto).

### F-11 · BASSO · La CTA parte da un punto a caso del ciclo

- **Dove:** `index.html` circa riga 657 (`t0 = performance.now()` all'avvio della pagina) e riga 702 (fase = tempo dall'avvio modulo il ciclo).
- **Prova (`p3.js`):** arrivando alla CTA dopo 26 s, a 0,3 s il chip è già pieno (70.659 pixel), a 2 s è sparito (0 pixel) e poi si ricostruisce. Il primo sguardo alla CTA è un chip che svanisce, non uno che si costruisce.
- **Correzione:** alla prima entrata nello schermo (nell'`IntersectionObserver`) rimettere `t0 = performance.now()`.

### F-12 · BASSO · Il bottone "irq_storm.fst" sembra uno scaricamento ma non scarica niente

- **Dove:** riga 506, `<a class="btn btn-o" href="#debug">` con icona download.
- **Prova (`p17.js`):** `href="#debug"`, nessun attributo `download`; porta alla sezione in cui si trova già.
- **Correzione:** trasformarlo in un elemento non cliccabile (`span`) con lo stesso aspetto, perché è parte dell'illustrazione.

### F-13 · BASSO · Senza JavaScript il terminale della sezione CI è vuoto

- **Prova (`p18.js`, JavaScript spento):** 5 righe del terminale nascoste (`$ fenvix run --top soc`, `... done in 3m 52s`, `✓ linux_boot passed` …); lint `content-hidden-at-rest` su `.term div` (riga 238).
- **Correzione:** nasconderle solo sotto una classe messa dallo script (per esempio `.js .term div{opacity:0}`).

### F-14 · BASSO · La 404 non ha il logo

- **Prova:** `shots/404-1440.png`: titolo, riga, bottone; "Fenvix" appare solo nel testo del bottone e nel titolo della scheda. Al trunk test della skill ("che sito è?") la risposta non è immediata.
- **Correzione:** aggiungere in alto il logo (stesso SVG della home) con link a `/`.

### F-15 · BASSO · Manca il link "Skip to content"

- **Prova:** `grep -c skip dist/index.html` = 0; il primo Tab va al logo, poi alla nav (`p6.js`).
- **Correzione:** `<a class="skip" href="#main">Skip to content</a>` come primo elemento, visibile solo con il focus, e `id="main"` su `<main>`.

## Quick wins (meno di 30 minuti ciascuno)

1. Aggiungere `site/vendor/` al commit (F-1).
2. Nav bianca quando scorri (F-3) e togliere i due aloni azzurri (F-4): due righe CSS.
3. Focus sul bottone Product dopo Esc (F-6) ed etichetta del menu mobile (F-8).
4. `scroll-padding-top:69px` (F-10) e ripartenza del ciclo della CTA (F-11).

F-2 e F-5 non sono quick win: serve una decisione di Mirko su dove portano "Get started" e "Docs".

## Punteggi

- **Design score: B.** Gerarchia A, tipografia B (etichette da 11-11,5 px nell'illustrazione delle onde), colore B (F-3, F-4), spazi e layout B (F-9, F-10), stati di interazione C (F-2, F-6, F-7), responsive A, movimento A (tabella rispettata: solo disegno su canvas e `opacity`, movimento ridotto corretto, fermo fuori schermo), contenuti B (F-5), performance A (60 fps).
- **AI slop score: B.** La hero ora è pulita; restano l'alone radiale (F-4) e le icone in riquadro colorato sopra ogni titolo di card (Problem, How it works, Debug), che sono un tratto da template ma qui non danno fastidio.
- Rilievi per voto: CRITICO 0, ALTO 2 (F-1, F-2), MEDIO 4 (F-3, F-4, F-5, F-6), BASSO 9 (F-7 … F-15).
- Rispetto al giro 2: risolti F-1 (pagine vecchie online) e F-5 (ciclo fuori schermo); F-2 (`site/vendor/` fuori da git) è ancora aperto ed è peggiorato (ora ferma il build); F-3 ("Docs" → `#ci`) è ancora aperto; F-4 (blocchi del floorplan poco visibili) ora va bene: i blocchi si vedono nei primi secondi (`shots/d-hero-0.8s.png`).
- Revisore esterno: **non eseguito** in questo passo (vedi tabella). Serve un revisore nuovo dalla sessione principale.
