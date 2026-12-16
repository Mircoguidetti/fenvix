# Revisore esterno 5: push della nuova Home su `main` di fenvix-landing (16/12/2026)

Domanda: la modifica (`index.html`, `404.html`, `scripts/build.mjs`, `vercel.json`, nuovo `site/vendor/`) è sicura e
corretta per andare in produzione su fenvix.dev? Nessuna modifica, nessun commit, nessun push da parte mia.
Script e screenshot in `/tmp/ext-review-5/`.

## Cosa ho controllato e risultato

| Controllo | Esito | Prova |
|---|---|---|
| Build su copia pulita (`git ls-files` + modifiche + `site/vendor`), `npm ci && npm run build` | OK | "Built the Home into dist/"; `diff -r` con il `dist` servito: identico. 9 file: index, 404, 4 icone, 3 script |
| Build senza `site/vendor/` | **fallisce** | `ENOENT ... lstat '/tmp/ext-review-5/novendor/site/vendor'`. `site/vendor/` è ancora non tracciato: il commit deve includerlo (condizione del push, non un rilievo) |
| `vercel.json` è JSON valido e compila | OK | `JSON.parse` ok; `@vercel/routing-utils` `getTransformedRoutes` senza errori, 19 regole |
| Cicli di redirect | nessuno | simulazione con le regole compilate (`vu/t.js`): ogni catena finisce in 200 o 404 in al più 2 passi |
| Redirect degli indirizzi vecchi | **in parte rotti** | vedi rilievo 3 |
| File caricati da Home e 404 | tutti presenti | Playwright: 0 risposte >= 400, 0 richieste fallite, a 1440/720/390/360, movimento normale e ridotto |
| Script vendor = npm | OK | sha256 identici a `gsap@3.12.5/dist/gsap.min.js`, `ScrollTrigger.min.js`, `lucide@0.469.0/dist/umd/lucide.min.js` |
| Intestazioni di licenza | intatte | GSAP/ScrollTrigger "@license Copyright 2024, GreenSock ... standard-license"; lucide "@license lucide v0.469.0 - ISC" |
| Segreti nel diff | nessuno | grep di key/secret/token/AKIA/ghp_/sk-: solo righe CSS e testo della pagina vecchia rimossa; l'ARN usa l'ID d'esempio AWS 123456789012 |
| Errori JS / avvisi console | 0 | `r.js`, tutte le larghezze e i due modi |
| Scorrimento laterale | nessuno | `scrollWidth == clientWidth` a 1440/720/390/360; gli unici elementi oltre il bordo sono nel `pre` del YAML con `overflow-x:auto` |
| Movimento ridotto | OK | `rm.js`: con `reduce` i due canvas (`hchip`, `fchip`) non cambiano in 2 s; con movimento normale cambiano. Screenshot `hero-reduce.png` |
| Menu mobile (390/360/720) | OK | apre, 7 voci (5 di Product, Security, Docs), Esc chiude e rimette il fuoco sul bottone, clic su una voce chiude e porta la sezione a 80 px |
| Dropdown Product a 1440 | OK salvo rilievo 5 | hover apre/chiude; Enter apre (`aria-expanded=true`); Esc chiude e il fuoco resta su `#ddb`; clic fuori chiude |
| Logo | è quello del repo | stesso `path` di `favicon.svg` |
| 404 | OK | `full-no-preference-360-404.png`: titolo, frase, bottone verso `/` |

## Rilievi

### 1. ALTO: la pagina dice che il prodotto si compra e si usa oggi

- **Dove:** `index.html` riga 528 "Fenvix is installed from AWS Marketplace and runs on instances you launch."; riga 552
  "Billed by the hour through AWS Marketplace."; riga 532 "Usage appears on your existing AWS invoice."; riga 559-560
  "From AWS Marketplace, in your account" / "Stop any time, nothing to return"; riga 330 "Hourly, billed through AWS
  Marketplace"; riga 366 "AWS Marketplace billing"; bottoni "Get started" (337, 352, 562, 584) e "Start a pilot" (572).
- **Prova:** `grep -n -E "Marketplace|Get started|Stop any time|invoice|installed from" index.html` (output nel giro).
  Tutte frasi all'indicativo presente. Il risultato atteso della domanda dice: "the product is not on sale yet, so
  the page must not say it can be bought or launched today". `docs/rtl-fpga/vendita/landing/TESTI.md` righe 99-102:
  prezzo e modello "da decidere"; "Fenvix non è ancora disponibile". Il motore su FPGA arriva in fase 3
  (`TESTI.md`, sezione 2). Il giro 4 aveva tolto "Now on AWS" e "this week", ma queste frasi sono rimaste.
- **Correzione:** al futuro o come intenzione ("Will be available on AWS Marketplace", "Planned: hourly billing through
  AWS Marketplace", "Designed to install from AWS Marketplace"); "Get started"/"Start a pilot" diventano per esempio
  "See how it works" o spariscono finché non c'è un'offerta.

### 2. ALTO: "4x faster" presentato come fatto, ma non è misurato ed è il numero di un altro sistema

- **Dove:** titolo riga 349 "Simulate your SoC 4x faster", righe 7, 11, 12 (meta e og), 326, 350; gara animata
  (riga 788, numero che sale a "4" con "Passed" su "Linux boot on a 64-core RISC-V SoC"); "3.9x" nella sezione Speed
  (`small-1440.png`).
- **Prova:** `docs/rtl-fpga/PIANO.md` righe 42-43: obiettivo "almeno 3× il miglior Verilator multithread"; il "4,13×"
  è di **Parendi su IPU** (38,24 contro 9,27 kHz), non di Fenvix. `TESTI.md`: "I numeri su Fenvix sono obiettivi: il
  numero vero arriva con la fase 4"; il motore su FPGA non esiste ancora. Nessun documento in `docs/rtl-fpga/`
  riporta un 4x misurato per Fenvix (`grep -rn "4x\|4×\|4 volte"`: solo voci non pertinenti). La pagina mostra quindi
  il risultato di un altro progetto come risultato di Fenvix, su un sito pubblico.
- **Correzione:** formulare come obiettivo ("Built to run long tests several times faster than multithreaded
  Verilator"; se si vuole un numero: "Target: 3x"), e togliere "Passed"/"4" dalla gara o dichiararla illustrativa.

### 3. MEDIO: con `trailingSlash: true` i redirect `/docs/...`, `/product/...`, `/use-cases/...` non scattano: 404

- **Dove:** `vercel.json`, sorgenti `/docs/:path*`, `/use-cases/:path*`, `/product/:path*`.
- **Prova:** regole compilate con `@vercel/routing-utils` (la libreria che compila `vercel.json`): `/docs/:path*`
  diventa `^/docs(?:/((?:[^/]+?)(?:/(?:[^/]+?))*))?$`, che non accetta la barra finale. Con `trailingSlash: true`
  ogni indirizzo senza barra riceve prima un 308 verso la versione con barra. Simulazione (`vu/t.js`):
  `/docs -> 308 /docs/ => 404`, `/product/flaky-tests/ => 404`, `/product/skip-with-proof/ => 404`,
  `/product/integrations/ => 404`, `/use-cases/ => 404`, `/use-cases/agent-apps/ => 404`, `/product/history -> 308 => 404`.
  Funzionano invece `/pricing(/)`, `/security(/)`, `/developers(/)`, `/estimate(/)`, `/llms.txt`, `/llms-full.txt`.
  Limite: simulato con la libreria ufficiale, non provato su un deploy Vercel reale.
- **Correzione:** usare la sorgente con barra finale: `/docs/:path*/`, `/product/:path*/`, `/use-cases/:path*/`
  (`vu/f.js`: `^/product(?:/(...))?/$` accetta `/product/`, `/product/flaky-tests/`, `/product/a/b/`, non `/`).
  Le regole senza barra possono restare o sparire (il 308 le porta comunque alla forma con barra).
- Impatto limitato: il 404 nuovo ha il bottone verso la Home.

### 4. BASSO: i bottoni d'azione non portano da nessuna parte utile

- **Dove:** "Get started" e "Start a pilot" puntano a `#pricing`, anche quelli dentro la sezione Pricing (righe 562,
  572: il link porta alla sezione in cui si è già); "Read the docs" e "Docs" puntano a `#ci` (righe 334, 353, 585, 595),
  non a una documentazione.
- **Prova:** `grep -oE '<a [^>]*>' index.html`: nessun link esterno né contatto.
- **Correzione:** si lega al rilievo 1; finché non ci sono pagine Docs/Pricing, rinominare ("See the CI setup") o
  togliere i bottoni circolari.

### 5. BASSO: il dropdown Product resta aperto quando il fuoco da tastiera esce

- **Prova:** `m.js` a 1440: Enter su `#ddb`, poi 6 Tab fino a "Security": `visible/1 exp=true`.
- **Correzione:** `dd.addEventListener('focusout', e => { if (!dd.contains(e.relatedTarget)) setDD(false); });`

## Verdetto

**NON PULITO.** 2 ALTO (1, 2), 1 MEDIO (3), 2 BASSI (4, 5), 0 CRITICO. Build, file, licenze, segreti, errori JS,
larghezze, movimento ridotto e menu sono a posto. Condizione del push: `site/vendor/` va incluso nel commit, altrimenti
la build su Vercel fallisce (provato).
