# Revisore esterno indipendente: home v3 Opus, filigrana nella prima schermata (23/12/2026)

**Verdetto: NON PULITO.** Critici 0, alti 0, medi 1, bassi 4. Il rilievo medio si corregge con una riga.

Provata la versione su disco (con le modifiche a `chip.js` non ancora nel commit), con Chromium e 3D via software.
Non ho letto gli altri rapporti in `gstack/`. Prove e immagini in `/tmp/rev10c`.

### 1. MEDIO: su telefono e tablet, toccando il disegno del chip si finisce su Pricing
- **Dove:** `js/track.js:46`, `css/site.css:231` (`.hero` sta sopra il chip con `z-index:4`).
- **Cosa succede:** scorrendo, il testo della prima schermata diventa trasparente (`opacity:0`), ma i suoi due pulsanti
  restano cliccabili. Su telefono passano, invisibili e a tutta larghezza, proprio sopra il chip a colori.
- **Prova:** aperto `#how`, tocco sul chip nel punto del pulsante invisibile. In tutti e quattro i casi la pagina salta a `#pricing`:

| Schermo | Opacità del testo | Pulsante invisibile (y) | Riquadro del chip (y) |
|---|---|---|---|
| 360x640 | 0 | 138-192 | 68-346 |
| 390x780 | 0 | 143-197 | 68-421 |
| 390x844 | 0 | 146-200 | 68-456 |
| 820x1180 | 0 | 164-218 | 68-637 |

  A 390x780 il pulsante "Read the docs" resta invisibile e cliccabile da circa 200 a 520 px di scorrimento. Immagini
  `e-tap0.png` (prima) e `e-tap1.png` (dopo). Su computer a 1000x640 succede solo di passaggio, fra circa 330 e 400 px.
- **Correzione:** in `paint()`, dopo la riga 46: `hero.style.pointerEvents = +hero.style.opacity ? '' : 'none';`
  Provato a mano a 390x844 con `pointer-events:none`: lo stesso tocco resta su `#how`.

### 2. BASSO: tornando indietro con la tastiera si arriva su un pulsante invisibile
- **Dove:** `js/track.js:46`.
- **Prova:** 390x844, dal cursore delle ore Maiusc+Tab: il fuoco va su "Read the docs", che sta dentro lo schermo (y 395)
  con opacità 0. Non si vede dove si è. La correzione del punto 1 non basta, perché riguarda solo tocco e mouse.
- **Correzione:** in `site.css`: `.hero:has(:focus-visible){opacity:1!important}` (provato: il pulsante torna visibile, opacità 1).

### 3. BASSO: se `page.js` non si scarica, il menu del telefono non si apre e tre riquadri restano vuoti
- **Dove:** `index.html:237` (`track.js`, alla riga 238, ha già un `onerror`; `page.js` no).
- **Prova:** `page.js` bloccato, 390x780: dopo il tocco sul menu i link restano `display:none`; il disegno del debug è vuoto
  (150 px bianchi), le barre della giornata sono vuote, il registro dice "0 GB".
- **Correzione:** `onerror="document.documentElement.classList.remove('js')"` su quello script. Provato togliendo la classe a mano:
  menu, giornata e debug vuoti spariscono, come nella versione senza JavaScript.

### 4. BASSO: a 320 px di larghezza il logo è schiacciato a metà
- **Dove:** `css/site.css:51` e `56`.
- **Prova:** il simbolo misura 10x20 px invece di 20x20 (18 px a 340; giusto da 350 in su). Immagine `d-w320.png`.
- **Correzione:** `.brand svg{flex:none}` e, sotto i 600 px, `nav .wrap{gap:12px}`. Provato: 20 px, nessuno scorrimento laterale.

### 5. BASSO: un commento non è più vero
- **Dove:** `css/site.css:74` dice che le linee `.lines` stanno "behind the hero and the last section". In `index.html` c'è un
  solo elemento `.lines`, quello della CTA (riga 216); nella hero le linee sono dentro il 3D.
- **Correzione:** togliere "the hero and".

## Cosa ho provato e regge
- Apertura a 1000x640 (immagini da 0,4 a 12 s), 1600x900, 390x780, 360 e 320 px: linee, blocchi, 8 parti; testo sempre leggibile.
- Scorrere durante l'apertura, tornare su, scorrere tutte e quattro le didascalie: la scena è sempre quella giusta.
- Link diretti `#how`, `#compiler`, `#ci`, `#pricing`; da `#ci` al logo: l'apertura parte e finisce bene.
- Tastiera: menu Product e menu del telefono si aprono, si percorrono e si chiudono con Esc; il fuoco torna al pulsante.
- Finestra ridimensionata: nel test il chip non sparisce mai. Telefono ruotato e rimesso dritto: a posto. 568x320: si scorre.
- "Riduci movimento": immagine finale subito. Senza WebGL, senza `chip.js`, `three` o `track.js`: compare l'immagine fissa.
- Senza JavaScript la prima schermata è a posto; senza GSAP la scena 3D funziona. Contesto WebGL perso e ripreso: il chip torna.
- Nessun errore JavaScript in console nell'uso normale, nessuno scorrimento laterale alle larghezze misurate (1000, 390, 360, 320).

## Cosa non ho potuto giudicare
- La fluidità (qui il 3D è via software), Safari e Firefox (non installati), un telefono vero.
