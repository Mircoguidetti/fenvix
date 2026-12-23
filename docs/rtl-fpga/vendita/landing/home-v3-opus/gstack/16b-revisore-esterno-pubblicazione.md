# 16b. Revisore esterno: il sito è pronto per andare online? (23/12/2026)

**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 2. Un visitatore non trova niente di rotto.
Provato sul sito costruito (`dist`, commit `1429f0b`), con Chromium. Dopo le prove, una ricerca di "contatt" e "og:image" nelle note
mi ha mostrato righe di vecchie revisioni della home precedente; le cartelle `gstack/` non le ho lette.
## Rilievi
1. **BASSO: il link condiviso non ha un'immagine.** `index.html:8-10` ha solo `og:title`, `og:description` e `og:type`
   (`grep -c 'og:image\|twitter' dist/index.html` → 0). Su Slack o LinkedIn escono titolo e descrizione, senza figura.
   Anche la home su `main` è così. Correzione: un PNG 1200x630 copiato in `dist` da `build.mjs`, `og:image` con indirizzo
   completo, `og:url` e `twitter:card=summary_large_image`.
2. **BASSO: "Get started" finisce nei prezzi, e lì non si può fare niente.** Nella sezione `#pricing` ci sono 0 link,
   0 pulsanti e 0 moduli; in tutta la pagina nessun link porta fuori e non c'è un contatto. Il pulsante in fondo riporta
   in su. Resta basso perché il link funziona, su `main` è già così e l'assenza di contatti è una scelta scritta
   (`TESTI.md:101`). Però `TESTI.md:127` dice di aggiungere il contatto quando la pagina diventa pubblica: decide il
   proprietario. Correzione: un indirizzo email o un link nella scheda "Team pilot".
## Cosa ho provato e funziona
- **Link:** tutti quelli di menu, pagina e fondo, cliccati a 1440, 820 e 390 px: arrivano alla sezione giusta, con il
  titolo visibile sotto la barra. Il menu si chiude dopo il clic e con Esc.
- **Scorrimento completo** a 1440 e 390 px, e sezioni principali a 820: nessun riquadro vuoto o testo tagliato. Nessuno
  scorrimento laterale a 320, 360, 768, 901, 1024 e 1920 px.
- **Cursore delle ore:** 2, 5, 8, 12 e 24 h danno numeri coerenti con 5.5x; funziona anche con le frecce.
- **Tastiera:** "Skip to content", ordine giusto, ogni elemento raggiunto è visibile.
- **Console:** 0 errori e 0 file mancanti. Titolo della scheda, icone e caratteri a posto.
- **Senza 3D, senza JavaScript e con "riduci movimento":** la pagina si legge, con l'immagine ferma del chip.
- **404:** `/404.html` si vede bene e il pulsante riporta alla home.
- **Peso:** circa 230 KB compressi (three.js 171), più i caratteri di Google; `chip.webp` (83 KB) è la riserva.
- **Costruzione:** `npm ci && npm run build` su una copia pulita del commit dà una cartella identica a `dist`.
## Cosa non ho potuto provare
- Vercel: i reindirizzamenti di `vercel.json` e la 404 su un indirizzo inesistente (fenvix.dev è bloccato da qui).
- Safari, Firefox e telefoni veri; la fluidità del 3D.
