# 16 · Review gstack prima della pubblicazione (commit `1429f0b` di fenvix-landing)

Skill gstack `review`, solo rapporto. Base `f12e1f1` (= `main` su GitHub, letto con `git ls-remote`). Tipo: application.
Checklist completa più le voci sicurezza, prestazioni e manutenzione che riguardano un sito statico, applicate da un solo revisore.

**Verdetto: PULITO** (0 critici, 0 alti, 0 medi, 2 bassi). Si può pubblicare.

## Cosa ho provato
- **Build da zero** (clone in `/tmp/rev16a/src`, `npm ci`, `npm run build`, Node 22): riesce. `dist` ha 13 file, identici a quelli serviti sulla 8102. Niente README, note, screenshot, `explore/` o pagine vecchie.
- **Copia di lavoro**: `css`, `js`, `img`, `vendor` identici (`diff -r`). In `index.html` cambiano solo titolo, icone e percorsi, e manca il meta interno `claude:search`, giustamente.
- **Pagina in Chromium** (1440, 390 e senza JavaScript): tutte le risposte 200, nessun errore in console, chip 3D acceso, nessuno scorrimento orizzontale, nessun id doppio, nessun link o icona senza bersaglio.
- **Ancore della home vecchia**: tutte quelle che aveva nei link (`ci debug how main pricing security speed top`) esistono ancora e portano alla sezione giusta. `#problem` non c'è più, ma non era in nessun link: apre la home dall'inizio.
- **`vercel.json`**: non cambiato rispetto a `main`. Regole emulate in locale, non su Vercel: i vecchi indirizzi (`/docs/...`, `/pricing`, `/product/...` ecc.) vanno alla home e nessuna regola prende i file di `/site/home/`.
- **404**: si apre senza errori e il link torna a `/`. Non usa `/site/vendor/`, che esce da `dist`; nemmeno la home nuova lo usa.
- **Segreti e riferimenti interni** in `dist`: nessuno (ricerca di chiavi, token, nomi, cartelle private, note, artifact, localhost, sourcemap).
- **Librerie**: Three.js r170 (MIT) e GSAP 3.12.5 hanno l'intestazione di licenza. GSAP è identico al file già online.

## Rilievi
1. **BASSO · `index.html:22`** · Le icone Lucide sono copiate nella pagina con la sola scritta "Lucide 0.469.0 (ISC)". La licenza ISC chiede di tenere avviso di copyright e testo del permesso in ogni copia, e in `dist` non ci sono. Correzione: mettere il file LICENSE di Lucide 0.469.0 in `site/home/vendor/` (finisce in `dist` da solo) e citarlo nel commento.
2. **BASSO · `index.html:8-10`** · Mancano `og:image` e `og:url`: chi condivide il link non ha un'immagine scelta da noi. Era già così nella home online, quindi non è un peggioramento. Correzione: un'immagine 1200×630 con indirizzo assoluto `https://fenvix.dev/...`, più `og:url` e `twitter:card`.

## Non verificato
- La build e i reindirizzamenti sui server di Vercel: si vedono solo dopo il push. Subito dopo conviene aprire `/`, `/pricing` e un indirizzo inventato.

## Dopo la revisione (nota di chi ha pubblicato)
- I 2 bassi di `16` e il n. 1 di `16b` sono corretti (licenza Lucide in `site/home/vendor/`, `og:image`, `og:url`, `twitter:card`); build e 21 link rifatti: a posto.
- Online alle 16:49 UTC del 23/12/2026. Letti dal sito vero: titolo e testi a 5.5x, `page.js` con `SPEED = 5.5`, `chip.js`, `site.css`, three.js; `/pricing/` porta alla home.
- Aperto, decisione di Mirco: `16b` n. 2, nella pagina non c'è un contatto.
