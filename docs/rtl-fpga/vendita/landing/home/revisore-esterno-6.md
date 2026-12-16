# Revisore esterno 6: push della nuova Home su `main` di fenvix-landing (16/12/2026)

Domanda: le correzioni del giro precedente sono fatte, e la modifica (`index.html`, `404.html`, `scripts/build.mjs`,
`vercel.json`, nuovo `site/vendor/`) è corretta per andare su fenvix.dev? Nessuna modifica, nessun commit, nessun push
da parte mia. Script e screenshot in `/tmp/ext-review-6/`.

Decisioni di Mirko trattate come requisiti, non come errori: prodotto al presente, "about 4x multithreaded Verilator",
fatturazione oraria AWS Marketplace senza etichette; "Get started", "Start a pilot", "Docs", "Read the docs" verso
sezioni della pagina; niente moduli o raccolta mail.

## Correzioni del giro precedente

| Correzione | Esito | Prova |
|---|---|---|
| Redirect con `trailingSlash: true` | **OK** | `vu/t.js` con `@vercel/routing-utils` 5.3.3 (`getTransformedRoutes`, 19 regole, nessun errore). `/docs`, `/docs/quickstart`, `/product/flaky-tests`, `/product/history`, `/use-cases/agent-apps` → 308 alla forma con barra → 307 → `/` 200. `/docs/`, `/docs/a/b/`, `/product/`, `/product/skip-with-proof/`, `/product/integrations/`, `/use-cases/`, `/pricing(/)`, `/security(/)`, `/developers(/)`, `/estimate(/)`, `/llms.txt`, `/llms-full.txt` → `/`. Nessun ciclo (ogni catena ≤ 2 passi). `/nope` → 404. Limite: simulato con la libreria che compila `vercel.json`, non su un deploy reale |
| Nav bianca quando scorri | **OK** | `t.js`: sopra `problem`, `how`, `ci`, `debug`, `pricing`, `final` la nav è `solid` con `rgba(255,255,255,0.86)` (riga 62); `nav-final.png` |
| Niente aloni blu | **OK** | `t.js`: nessun `::before`/`::after` con sfondo su hero, sezioni, trust, footer; `.hero::after` e `.final::before` tolti |
| Esc nel dropdown Product | **OK** | Enter su `#ddb`, 2 Tab ("How it works"), Esc → `activeElement = ddb`, `aria-expanded=false`, pannello `hidden`. Esc sul bottone: fuoco resta su `ddb` |
| Dropdown si chiude quando il fuoco esce | **OK** | Enter, 6 Tab → fuoco su "Security", `aria-expanded=false`, `hidden`. Shift+Tab dal bottone → fuoco sul logo, chiuso |
| `aria-label` del menu mobile | **In parte** (rilievo 1) | Bottone e Esc: "Open menu" → "Close menu" → "Open menu" a 390 e 360. Chiudendo con un link del menu resta "Close menu" |
| CTA finale riparte dall'inizio | **OK** | `c.js`: dopo 14 s in cima, entrata nella CTA: pixel disegnati 48k (0,15 s) → 164k (0,6 s) → 216k → 225k → 243k → 252k (9 s), cioè costruzione da capo. Rientrata dopo 5 s: 37k → 164k → 216k, riparte di nuovo |
| Skip link | **Presente** (nota, rilievo 2) | Primo Tab: "Skip to content", visibile a `top=12`, `skip.png` |
| Etichetta pill su telefono | **OK** | `hero-360.png`, `hero-390.png`: "Built for AWS F2" su una riga (`b` alto 25 px, `nowrap`); la seconda parte va su due righe centrate, niente "F2" da solo |

## Controllo completo

| Controllo | Esito | Prova |
|---|---|---|
| Build pulita (`git ls-files` + `site/vendor`, `npm ci && npm run build`) | OK | "Built the Home into dist/"; `diff -r` con il `dist` servito: identico. 9 file |
| `site/vendor/` = npm | OK | sha256 uguali a `gsap@3.12.5/dist/gsap.min.js`, `ScrollTrigger.min.js`, `lucide@0.469.0/dist/umd/lucide.min.js`; `site/vendor` non è ignorato da `.gitignore` |
| File mancanti / errori JS | 0 | `r.js`: 0 risposte ≥ 400, 0 richieste fallite, 0 errori e avvisi console su Home e 404, 1440/720/390/360, movimento normale e ridotto; 62 icone, nessuna `i[data-lucide]` non disegnata |
| Ancore interne | tutte esistono | `#ci #debug #how #pricing #problem #security #speed #top`; nessun `id` duplicato |
| Scorrimento laterale | nessuno | `scrollWidth == clientWidth` a tutte le larghezze; gli unici elementi oltre il bordo a 390/360 sono `span` del YAML dentro `PRE` con `overflow-x:auto` |
| Movimento ridotto | OK | `c.js`: canvas hero e CTA fermi (311.775 e 252.126 pixel costanti per 8-9 s); nessun `.rv` nascosto |
| Sfondi delle sezioni | solo `#fff` e `#0F1A1F` | `t.js`: body, hero, footer `rgb(255,255,255)`; problem, how, ci, debug, pricing, final trasparenti su bianco; trust, speed, security `rgb(15,26,31)` |
| CTA finale e footer chiari | OK | `bottom-no-preference.png` |
| Segreti nel diff | nessuno | grep di key/secret/token/AKIA/ghp_/sk-/password sul diff e su `site/vendor` |

## Rilievi

### 1. BASSO: chiudendo il menu mobile con una voce, il bottone resta "Close menu"

- **Dove:** `index.html` riga 625, gestore `click` di `nav .links a`: rimette `aria-expanded=false` e l'icona, ma non
  `aria-label`.
- **Prova:** `t.js` a 390 e 360: apri il menu, clic su "Security" → `aria-label="Close menu"`, `aria-expanded="false"`,
  nav chiusa. Stesso risultato con la voce "Debug" del Product (`labDDLink`).
- **Correzione:** nel gestore chiamare `closeMenu()` (che già rimette "Open menu"), oppure aggiungere
  `menu.setAttribute('aria-label','Open menu')`.

### 2. BASSO: lo skip link salta anche il titolo della pagina

- **Dove:** riga 314, `href="#problem"`.
- **Prova:** in `<main>` l'`header.hero` con l'`h1` e i due bottoni viene prima di `#problem`; dopo Enter sullo skip
  link il Tab successivo va a "Replay" nella sezione Speed (`t.js`, `skip2`): chi usa lo skip link non passa da `h1` e
  "Get started".
- **Correzione:** `href="#top"` (l'`header` della hero ha già `id="top"`) o `id="main"` su `<main>`.

### 3. BASSO: senza JavaScript il terminale della sezione CI resta vuoto (aperto dal giro gstack 3, F-13)

- **Prova:** `nj.js` con JavaScript spento: le 5 righe di `#term` hanno `opacity 0`.
- **Correzione:** `.js .term div{opacity:0;...}` con la classe `js` messa dallo script.

### 4. BASSO: la linea della pipeline continua oltre l'ultimo passo

- **Dove:** riga 444, `#wireOn` `x2="900"` su `viewBox` 1000, mentre l'ultimo nodo (92 px) parte al 75% della larghezza.
- **Prova:** `sh-pipe.png` a 1440: la linea blu esce a destra del quarto riquadro e finisce nel vuoto.
- **Correzione:** `x2` al centro dell'ultimo nodo (circa 75% + 46 px) o fermarla al bordo sinistro dell'ultimo nodo.

## Verdetto

**PULITO.** 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSI. Tutte le correzioni chieste sono fatte, tranne l'`aria-label` quando si
chiude il menu con una voce (rilievo 1). Build pulita, file, librerie, errori JS, larghezze, movimento ridotto, sfondi
(solo bianco e `#0F1A1F`), CTA e footer chiari sono a posto. Condizione del push: `site/vendor/` va nel commit.
