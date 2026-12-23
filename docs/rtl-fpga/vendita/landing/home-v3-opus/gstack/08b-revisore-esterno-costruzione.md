# 08b. Revisore esterno: il chip che si costruisce (23/12/2026)

Revisore indipendente, senza storia sul lavoro. Letto il `git diff` non ancora salvato, provata la pagina su
`localhost:8101` con Chromium (WebGL via software). Nessun file della pagina è stato toccato.

**Verdetto: PULITO.** CRITICI 0, ALTI 0, MEDI 0, BASSI 4.

## Rilievi

### BASSO 1. Contesto WebGL perso a metà costruzione: chip finito, poi mezzo chip, poi di nuovo finito
- Dove: `js/track.js:75-79`.
- Prova: contesto tolto con `WEBGL_lose_context` durante la costruzione (`built` = 0,683). Appare `chip.webp` (chip
  finito). Al ripristino la scena torna visibile con `built` = 0,783: il chip si smonta e si rifinisce. Alla fine è giusto
  (`built` = 2,05). Raro.
- Correzione: in `webglcontextlost` aggiungere `built = BUILT;`.

### BASSO 2. Se `chip.webp` non si scarica quando serve, resta il vuoto e non la base
- Dove: `index.html:238` (`chipStill`).
- Prova: `chip.webp` bloccata e contesto perso: `#poster img` ha `complete: true`, `naturalWidth: 0`, quindi non si vede
  niente. Prima della modifica l'immagine del chip era già scaricata dall'inizio. Serve rete assente o errore proprio in
  quel momento.
- Correzione: cambiare immagine solo quando è arrivata:
  `const i = new Image(); i.onload = () => { /* togli source, metti src */ }; i.src = 'img/chip.webp';`

### BASSO 3. Senza JavaScript si scarica anche `base.webp`, che non si vede
- Dove: `index.html:79`, `css/site.css:95`.
- Prova: con JavaScript spento le richieste sono `base.webp` e `chip.webp`. Sono 27.400 byte inutili, con priorità alta.
  A schermo è tutto giusto.
- Correzione: si può lasciare così. Toglierlo vuol dire creare l'immagine da JavaScript, e chi ha JavaScript la vedrebbe dopo.

### BASSO 4. README: "Succede a ogni caricamento" non è vero in tutti i casi
- Dove: `README.md`, ultima voce di "Modifiche del 23/12".
- Prova:
  - ricarica a metà pagina (scroll 1700): `built` = 2 dal primo fotogramma, nessuna costruzione;
  - apertura su `#ci`: nessun fotogramma disegnato; saltando in cima la costruzione parte in quel momento (`built` da -0,25);
  - telefono 320x568 e telefono girato 844x390: `built` resta a -0,35 finché non si scorre; a 844x390 parte dopo 100 px.
  Il comportamento è sensato, è la frase che è troppo larga.
- Correzione: "Succede una volta per caricamento, la prima volta che il chip si vede; se la pagina si apre più in basso, sul
  chip già aperto, è già costruito".

## Controllato e a posto

| Cosa | Risultato |
|---|---|
| Apertura normale 1000x640 | `built` sale da -0,25 a 2,03 senza tornare indietro, poi si ferma |
| Scatto alla fine | fotogramma a `BUILT` - 0,000001 contro chip finito: 0 pixel diversi; uguale già a 1,95 s |
| Tempi di arrivo (calcolo) | ultima cella ferma a 1,66 s, blocchi blu accesi a 1,92 s, tutto prima di 2 |
| Scala quasi zero | `draw` a 0 s contro la sola base: 0 pixel diversi, nessun puntino |
| `base.webp` contro `draw(0,0,-1)` | differenza media 0,09 su 255, massima 16: stessa posizione |
| `chip.webp` contro `draw(0,0)` | differenza media 0,23 su 255: stessa posizione |
| Pagina bloccata 3 s durante la costruzione | il passo dopo è circa 0,07, poi 0,1: nessun salto |
| Scorrimento veloce durante la costruzione | accelera e finisce in 3 fotogrammi, poi segue lo scorrimento |
| Ridimensionamento sotto e sopra 900 px a metà | continua e finisce, nessun errore |
| Contesto perso a costruzione finita, poi ripristinato | chip finito, poi scena di nuovo attiva |
| three.js 404, `chip.js` bloccato, WebGL assente | sempre `chip.webp` visibile (anche con "riduci movimento" per `chip.js`) |
| "Riduci movimento" | `chip.webp`, poi scena già costruita |
| JavaScript spento, 1000 e 390 px | chip finito al posto giusto (guardate le due schermate) |
| Costo di `draw` (tela 64x64) | 0,2-0,3 ms in costruzione, 0,2 ms dopo |
| Scorrimento orizzontale, 13 larghezze da 320 a 1920 | 0 px |
| Pulsanti hero | alti 54 px; uno sotto l'altro fino a 600 px, affiancati da 601 |
| Resti di `.tags`, `.more`, `data-at`, `project()`, link a `#how` | nessuno; `id="how"` resta senza link, innocuo |
| Accessibilità | la scena è `aria-hidden`, il link è un testo vero |

## Non provato

- Avanti e indietro del browser (bfcache) e scheda davvero nascosta: solo letto il codice. Il tempo per fotogramma è limitato
  a 0,1 s, e la prova con la pagina bloccata 3 s conferma quel limite.
- Fluidità su una scheda grafica vera.
