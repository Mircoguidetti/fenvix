# gstack design-review, giro 2: Home Fenvix (sito compilato)

- Pagina: `http://localhost:8765/` = `/home/claude/fenvix-landing/dist/` (compilata da `/home/claude/fenvix-landing/index.html`; `dist/index.html` è identico al sorgente, controllato con `cmp`).
- Data: 2026-12-16.
- Skill: gstack `design-review` v2.0.0, commit `c2a5f2ad6` (Update CI audit runner rates with historical schedules and marginal cost (#5461)). gstack 1.111.7.0 (c'è 1.112.0.0, non installato).
- Nessun file modificato, niente commit, niente push.
- Script e screenshot: `/tmp/gstack-dr2/` (screenshot in `/tmp/gstack-dr2/shots/`). Browser: Playwright con Chromium headless; Google Fonts serviti dalle copie locali (`/tmp/fonts.css`, `/tmp/libs/node_modules`).

## In breve

- L'animazione nuova funziona: ogni ciclo (circa 14 s) mostra prima i blocchi del floorplan, poi 4 strati di piste che si tracciano uno sopra l'altro (direzioni alternate, colore e spessore diversi per strato, via quadrate alle estremità), poi resta ferma, sfuma in 1,4 s e riparte con un chip nuovo. Gira a 60 fps (anche a 390 px con CPU rallentata 4 volte), smette di disegnare fuori schermo, con il movimento ridotto mostra il chip finito fermo, e non rovina la leggibilità del testo.
- Il logo è quello del repo: stesso tracciato di `favicon.svg`, in nav e footer.
- Nessun errore in console, nessuna richiesta fallita, nessuno scorrimento laterale a 1440, 768, 390 e 360 px.
- I problemi seri non sono nella home ma in quello che va online con lei: **(1)** il sito compilato contiene ancora le pagine del prodotto vecchio (test flaky) e **(2)** i file `site/vendor/` di cui la home ha bisogno non sono in git.

## Passi eseguiti e saltati

| Passo della skill | Stato | Perché |
|---|---|---|
| Preamble (`gstack-skill-start`) | Eseguito | `SKILL_START_PROTO: 1`, telemetria off |
| Upgrade 1.111.7.0 → 1.112.0.0 | Saltato | Serve la rete; il compito vieta installazioni |
| Domanda sulla telemetria, onboarding | Saltati | Non posso fare domande all'utente. Lasciata off (deciso da Claude, da rivedere) |
| Ricerca learnings / domanda cross-project | Saltate | Nessun learning nel progetto (`LEARNINGS: 0`); domanda non fatta, lasciato com'è (deciso da Claude, da rivedere) |
| Controllo working tree pulito | Saltato | Non faccio commit. Il tree è sporco: `M index.html`, `?? site/vendor/` (vedi F-2) |
| Browser Aside | Non disponibile | `aside` non installato (container Linux) |
| Browser di riserva `$B` | Non disponibile | `browse/dist/browse` non compilato; il setup serve la rete. **Usato Playwright** |
| Designer `$D` (mockup) | Saltato | Non installato; fase 8a.5 non serve (niente fix) |
| Detector impeccable / Fase 0 | Saltati | Probe: `IMPECCABLE_NOT_AVAILABLE`. Detector: non installato |
| DESIGN.md | Non trovato | Calibrato sulla palette di Mirko (#EEF1F0 / #0F1A1F / #1D4ED8) e sui token `:root` |
| Fase 1 (prima impressione) | Eseguita | `shots/d-hero-0.6s.png`, `d-hero-3s.png`, `d-hero-8s.png` |
| Fase 2 (`gstack-design-measure.ts`) | Saltata | Vuole `--engine aside` o `browse`, assenti. Misure fatte con script Playwright propri |
| Fase 3 (audit pagina) | Eseguita, concentrata sui punti chiesti | Animazione, logo, file mancanti, console, 390/360, scorrimento laterale |
| Craft audit: `gstack-design-lint` | Eseguito su `dist/index.html` | `blocks=18 ask=92 polish=5` (giro 1: 18/95/6). I rilievi sono quasi tutti quelli già visti al giro 1 (bianco puro, altezze dei controlli, spaziature fuori scala). Il `low-contrast 3.62:1 su .trust` riguarda solo le icone (`#62747B` su `#0F1A1F`): per un'icona basta 3:1, quindi passa; il testo della fascia è `#93A3A9`, circa 6,6:1 |
| Motion review (categoria 7) | Eseguita | Contro la tabella di `sections/motion-review.md` |
| Fase 4 (flussi) | Eseguita in parte | Link e ancore controllati; menu e Tab già provati nei giri prima |
| Fase 5 (coerenza tra pagine) | Eseguita | Ha trovato F-1 |
| Outside voices (Codex e subagente Claude) | Saltati | `codex` non installato; da subagente non ho lo strumento Agent. `outside_status: unavailable`. **Secondo CLAUDE.md serve un revisore esterno nuovo (solo file e domanda), da lanciare dalla sessione principale** |
| Fasi 7-9 (fix, commit, re-test) | Saltate | Il compito vieta modifiche e commit. Tutti i rilievi sono "deferred" |
| Fase 10 (report nella state root) | Sostituita | Report scritto qui come richiesto |
| Fase 11, Capture learnings, telemetria di fine | Saltate | Niente TODOS.md; non scrivo nella state root; telemetria off |

Regola 4 della skill ("non leggere il codice durante l'audit"): giudicato sulla pagina renderizzata; il sorgente l'ho letto solo dopo, per dare le righe.

## Prima impressione (desktop 1440)

- Il sito comunica **uno strumento tecnico serio**. Le linee che si costruiscono dietro il titolo danno vita alla hero senza rubare la scena.
- I primi 3 punti dove va l'occhio: il titolo "Simulate your SoC 4x faster", il pannello scuro con i cicli che corrono, poi le piste blu che si accendono ai lati.
- In una parola: **ingegneristico**.

## L'animazione del chip (la richiesta di Mirko)

Cosa ho misurato (script `p3.js`, `p4.js`, `p5.js`, `p6.js`, `p7.js`, `p14-16.js`):

| Domanda | Risposta | Prova |
|---|---|---|
| Sembra un chip che si costruisce? | **Sì, in buona parte.** Prima i blocchi tratteggiati (floorplan), poi 4 strati di piste che partono uno dopo l'altro, con la punta luminosa che avanza e le via alle estremità; dopo circa 9 s resta ferma, a 12,5-13,8 s sfuma, poi ricomincia con un chip diverso | `shots/build-strip.png` (0,2 / 0,7 / 1,5 / 3 / 5 / 9 s); `p4.js`: pixel disegnati 44k→97k in 9 s, alpha media 12→1 tra 12,4 e 13,8 s, poi di nuovo 20k. Il primo passo (blocchi) però si vede appena: vedi F-4 |
| Disturba la lettura? | **No.** Le linee sono tenui e c'è una maschera che le spegne al centro | `p6.js`, contrasto testo/sfondo misurato pixel per pixel sotto il testo nascosto, nel momento più pieno: sottotitolo hero 1° percentile 4,94:1 (mediana 5,33); titolo hero 14,4:1; titolo CTA 9,8:1 (mediana 17,7); sottotitolo CTA 6,4:1. Con movimento ridotto (chip completo fermo) sottotitolo CTA 1° percentile 5,1:1. Sotto 4,5 vanno solo singoli pixel di linee da 1 px |
| È fluido? | **Sì.** 60 fps | `p5.js`: desktop hero e CTA p95 16,7 ms, max 16,8 ms; 390 px con CPU 4x: media 59,3 fps, max 33,4 ms, 0 frame sopra 50 ms |
| Si ferma fuori schermo? | **Il disegno sì, il ciclo no** | `p3.js`: a y=3500 zero chiamate di disegno su `hchip` e `fchip`; quando si vede la CTA, `hchip` resta a 0 e viceversa. Ma il `requestAnimationFrame` gira sempre: vedi F-5 |
| Movimento ridotto? | **Corretto.** Il chip finito resta fermo, 0 chiamate di disegno al secondo | `p3.js reduce`; `shots/r-hero-8s.png`, `shots/r-cta-1s.png` |
| Schermi Retina | Nitido: canvas 2880×2399 a dpr 2 (tetto a 2) | `p8.js` |
| Ridimensionamento | Si rigenera alla misura giusta (900×1077, backing 900×1076), nessun errore | `p12.js`, `shots/resize-900.png` |

## Logo

- Nav e footer usano lo stesso tracciato SVG di `/home/claude/fenvix-landing/favicon.svg` (stringa `d` identica, controllata in `p9.js`), con il gradiente `currentColor` → 30% come nelle altre pagine del repo (`dist/pricing/index.html`), 20×20 px, scritta "FENVIX". Nessun id duplicato nella pagina. Favicon SVG, PNG 32 e apple-touch-icon rispondono 200.

## Cose rotte nel sito compilato

- Console: 0 errori, 0 avvisi della pagina (l'unico avviso visto viene dal mio `getImageData`), 0 richieste fallite, a 1440, 768, 390 e 360.
- Scorrimento laterale: `scrollWidth == clientWidth` a 768, 390 e 360; nessun elemento fuori dal bordo (`p8.js`).
- Tutte le ancore interne (`#speed`, `#how`, `#debug`, `#security`, `#pricing`, `#ci`, `#top`) esistono.

## Rilievi

### F-1 · ALTO · Con la home nuova vanno online anche le pagine del prodotto vecchio

- **Dove:** `scripts/build.mjs` righe 223-247 copia in `dist/` anche `pricing/`, `security/`, `developers/`, `use-cases/`, `estimate/`, `product/flaky-tests/`, `404.html`, `llms.txt`, `llms-full.txt`; `vercel.json` e `_redirects` mandano `/docs` a `docs.fenvix.dev`.
- **Prova (`p11.js` e `grep` sui file in `dist/`):**
  - `/pricing/` → "Pay per run. Not per minute." (piani per numero di run di CI), `shots/page-pricing_.jpg`.
  - `/security/` → "Your code runs on our machines only for the test job." (in contraddizione con la home: "inside your own AWS account").
  - `/product/flaky-tests/`, `/developers/`, `/use-cases/` → test flaky, pytest.
  - `404.html` → "Your tests, your runs and your defects are right where you left them" con link a Flaky tests, Skip with proof, Integrations, `shots/page-404_html.jpg`. Su Vercel questa è la pagina di ogni indirizzo sbagliato.
  - `llms.txt` → "FENVIX is a test runner for CI that makes test runs deterministic…".
  - Font e stile diversi dalla home (Schibsted Grotesk, sfondo bianco).
- **Perché conta:** dopo il push su main, fenvix.dev mostrerà due prodotti diversi con lo stesso logo. Chi sbaglia indirizzo, chi arriva da Google sulle pagine vecchie, o un assistente AI che legge `llms.txt` trova un prodotto che non è quello della home, e la pagina Security dice il contrario della home.
- **Correzione:** decisione di Mirko (tocca il sito live): togliere le pagine vecchie dal build (o reindirizzarle a `/`), rifare `404.html` con lo stile e i link della home, riscrivere `llms.txt` per il simulatore RTL, e decidere cosa fare di `/docs`.

### F-2 · ALTO · I file `site/vendor/` di cui la home ha bisogno non sono in git

- **Dove:** `index.html` righe 605-607 caricano `/site/vendor/gsap.min.js`, `ScrollTrigger.min.js`, `lucide.min.js`; `git status --porcelain` nel repo dà `?? site/vendor/` (non tracciata, non ignorata da `.gitignore`).
- **Prova (`p12.js`, con `/site/vendor/*` forzati a 404 come succederebbe su Vercel senza quei file):** 3 richieste 404, **67 icone Lucide non disegnate** (0 `svg.lucide`), animazioni GSAP assenti. Il testo resta visibile (0 elementi nascosti su 69).
- **Perché conta:** Vercel compila dal repo. Se il commit include solo `index.html`, il sito live perde tutte le icone e le animazioni di GSAP.
- **Correzione:** nel commit includere `site/vendor/` (`git add index.html site/vendor/`), poi controllare sul sito live che le tre richieste rispondano 200.

### F-3 · MEDIO · "Docs" e "Read the docs" portano alla sezione CI, non a una documentazione (residuo di F-02 del giro 1)

- **Dove:** nav "Docs", hero "Read the docs", CTA finale "Read the docs", footer "Docs": tutti `href="#ci"` (`p10.js`).
- **Prova:** elenco link in `p10.js`; nessun link esce dalla pagina.
- **Perché conta:** chi clicca "Read the docs" si aspetta una documentazione e trova un pezzo di YAML. In più `/docs` sullo stesso dominio porta alla documentazione del prodotto vecchio (F-1).
- **Correzione:** rinominare in "See the CI setup" finché non c'è una documentazione RTL, oppure puntare alla documentazione vera quando esiste.

### F-4 · BASSO · Il primo passo del chip (i blocchi del floorplan) quasi non si vede

- **Dove:** `index.html` righe 843-853, `block:'rgba(15,26,31,.16)'`, `blockFill:'rgba(15,26,31,.025)'` (hero), `block:'rgba(141,179,255,.18)'`, `blockFill:'rgba(141,179,255,.03)'` (CTA); in più la maschera della hero (riga 78).
- **Prova:** pixel letti su `shots/d-hero-0.6s.png`: bordo tratteggiato (223,226,226) su sfondo (238,241,240) = **1,14:1**; riempimento (232,236,235). Nella CTA (`shots/d-cta-12s.png`) bordo (22,34,44) su (15,26,31), circa 1,1:1. Nella sequenza `shots/build-strip.png` i primi 1,4 s sembrano una pagina vuota.
- **Perché conta:** la richiesta di Mirko è proprio "si costruisce a strati": senza il floorplan visibile la storia parte direttamente dalle piste e sembra più un circuito stampato che un chip.
- **Correzione:** alzare un po' blocchi e riempimento, per esempio hero `.16→.26` e `.025→.05`, CTA `.18→.30` e `.03→.06`, e rimisurare con `p6.js` che il sottotitolo resti sopra 4,5:1 al 1° percentile.

### F-5 · BASSO · Fuori schermo il ciclo dell'animazione continua a girare

- **Dove:** `index.html` righe 832-839: `loop` chiama `requestAnimationFrame` a ogni frame anche quando `on` è falso.
- **Prova (`p16.js`, pagina ferma a y=3500, nessun chip visibile):** i due loop del chip chiedono 358 frame in 3 s (60 al secondo ciascuno). Tempo occupato del thread principale: 17,1 / 19,4 / 20,2% con i due canvas nella pagina, 11,5 / 10,2 / 10,0% togliendoli (3 prove per lato). Nota: il numero di frame chiesti resta uguale anche togliendo i canvas, quindi la differenza di CPU viene dai canvas presenti e non solo dal loop; la causa precisa non l'ho isolata. Misura in Chromium headless con rendering software: indicativa, non uguale a un telefono vero.
- **Perché conta:** batteria sui portatili e sui telefoni mentre si legge il resto della pagina.
- **Correzione:** fermare il loop quando `on` diventa falso (salvare l'id di `requestAnimationFrame` e chiamare `cancelAnimationFrame`) e ripartire nell'`IntersectionObserver`; come prova in più, nascondere il canvas fuori schermo (`visibility:hidden`) e rimisurare con `p16.js`.

## Quick wins (meno di 30 minuti ciascuno)

1. Aggiungere `site/vendor/` al commit (F-2).
2. Rinominare "Docs" / "Read the docs" (F-3).
3. Alzare l'opacità dei blocchi del floorplan (F-4).
4. `cancelAnimationFrame` fuori schermo (F-5).

F-1 non è un quick win: serve una decisione di Mirko su cosa resta online.

## Punteggi

- Non ho rifatto per intero tutte e 10 le categorie (il giro era mirato su animazione, logo e cose rotte). Categoria 7 (movimento): **A-** (rispetta la tabella: solo `opacity` e disegno su canvas, movimento ridotto corretto, si ferma fuori schermo nel disegno; manca solo lo stop del loop, F-5).
- Rilievi per voto: CRITICO 0, ALTO 2 (F-1, F-2), MEDIO 1 (F-3), BASSO 2 (F-4, F-5).
- Revisore esterno: **non eseguito** in questo passo (vedi tabella). Serve un revisore nuovo dalla sessione principale.
