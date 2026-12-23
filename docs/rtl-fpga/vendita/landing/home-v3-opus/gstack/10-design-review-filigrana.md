# 10 · Design review: chip in filigrana e apertura con le linee (23/12/2026)

**Verdetto: NON PULITO.** CRITICI 0, ALTI 1, MEDI 2, BASSI 2.

- **Skill:** gstack `design-review`, solo rapporto. Ambito: `git diff f91ffa8d` sulla cartella, più un controllo delle altre sezioni.
- **Metodo:** pagina vera su `localhost:8101`, Chromium con 3D via software. Apertura fermata a istanti precisi.
- Nessun file della pagina toccato. Script e immagini in `/tmp/rev10a`.
- **Voti:** design B, "sembra fatto da un'AI" A (nessuno schema tipico nella hero).

## Prima impressione
La pagina comunica "lo stesso lavoro, molto più in fretta", con calma e precisione. L'occhio va al titolo, poi a "Get started", poi al
chip. Il chip resta dietro e non disturba la lettura. Il passaggio verso le didascalie si capisce in entrambe le direzioni.

## Rilievi

### ALTO 1. Fino a 900 px un riquadro bianco copre l'inizio di "The answer comes back..."
- **Dove:** `css/site.css:233` (`.panel` è più alto di `.stage` ed esce sotto), `js/track.js:71` (fuori vista non si aggiorna).
- **Quando:** la pagina si apre più in basso (link a `#pricing`, `#speed`) e si risale. A 820x1180 basta aprire `#speed`.
- **Prova:** a 390x844 e 820x1180, a 150 px dall'alto, l'elemento in primo piano è `panel` e non `speed`. `--in` vale 0. Spariscono
  titolo, testo e parte del cursore (`up_390.png`, `stuck_820_speed.png`). A 1440 non succede. Dal menu, partendo dalla hero, nemmeno.
- **Correzione (provata al volo):** `.track{overflow:clip}` dentro `@media(max-width:900px)`. In 4 casi su 4 torna in primo piano
  `speed` e il chip resta agganciato a 68 px.

### MEDIO 1. I pulsanti della hero restano cliccabili quando sono invisibili
- **Dove:** `js/track.js:41` (cambia solo `opacity`).
- **Prova:** a 390x844, scorrendo di 215 px, l'opacità è 0 ma "Get started" occupa ancora da 318 a 372 px, sopra il chip. Un tocco lì
  porta a `#pricing`. Succede anche a 1440x637 (335 px) e 844x390 (110 px). Con Tab il fuoco va su pulsanti che non si vedono.
- **Correzione:** `hero.style.pointerEvents` a `none` quando l'opacità scende sotto 0,3 (provata al volo: lì non c'è più nessun link).
  Per la tastiera `.hero:focus-within{opacity:1!important}` (non provata).

### MEDIO 2. Se il browser perde il 3D e non lo ripristina, spariscono dei testi
- **Dove:** `js/track.js:76`. Prima di oggi in questo caso compariva l'immagine ferma; ora non c'è più niente al suo posto.
- **Prova:** contesto WebGL perso apposta. Tornando in cima, il titolo ha opacità 0 e la prima schermata è vuota (`lost_1440_su.png`).
  A 390x844, perso nella hero, il riquadro bianco copre la didascalia (`lost_390_giu.png`). Se il 3D torna, tutto si sistema.
- **Correzione (provata al volo):** alla perdita aggiungere la classe `no3d` e svuotare `hero.style.opacity`; al ripristino togliere
  `no3d`. Il titolo torna a opacità 1, poi il 3D riparte.

### BASSO 1. Su telefono il primo titolo sembra tagliato a metà per un tratto
- **Dove:** `css/site.css:233` (`clip-path`).
- **Prova:** a 390x844, con scorrimento da 102 a 123 px, il bordo invisibile del riquadro passa dentro "It starts with your" (bordo a
  787 px, titolo da 765 a 830). A 144 px è già finito (`cut_390_123.png`).
- **Correzione:** sfumare gli ultimi 40 px del riquadro con una maschera (non provata).

### BASSO 2. Il titolo si intravede dietro la barra in alto
- **Dove:** `css/site.css:52`, fondo `rgba(255,255,255,.985)`.
- **Prova:** a 1440x637, scorrendo di 191 px, "The same simulation" si legge in grigio chiarissimo dietro le voci del menu (`nav.png`).
- **Correzione:** tornare a `background:#fff`.

## Cosa va bene (misurato)

| Controllo | Risultato |
|---|---|
| Contrasto, pixel più scuro dietro al testo, 7 misure di schermo e 7 istanti | titolo almeno 11,4:1; paragrafo almeno 5,57:1 (minimo 4,5) |
| Misure richieste, più 320x568, 901x600 e 2560x1440 | hero intera e centrata, nessuno scorrimento di lato |
| Apertura a 0,4 / 1 / 1,6 / 2,2 / 3 / 4,4 s (1440 e 390) | poche linee, poi i blocchi, poi le 8 parti; testo sempre leggibile |
| Scorrimento durante l'apertura | accelera e arriva alla fine, senza tornare indietro |
| Scorrimento avanti e indietro (1440 e 390) | stessi stati nelle due direzioni |
| Chip accanto alla prima didascalia, 1024x768 | stessa posizione della versione di prima |
| "Riduci movimento" | immagine finale subito, ferma (due schermate identiche a 0,7 s) |
| Senza WebGL o senza JavaScript | hero leggibile, immagine del chip con la prima didascalia |
| Altre sezioni a 1440, 820 e 390 | stesse altezze e stessa quantità di testo di `f91ffa8d` |
| Console | nessun errore |

`gstack-design-lint`: 31 blocchi, quasi tutti "bianco puro", che è una scelta della pagina. Nessuno è diventato un rilievo.

## Non fatto
- Fluidità su computer e telefoni veri: qui il 3D gira via software. Safari non provato.
- Revisore esterno della skill e i suoi strumenti `gstack-design-measure` e `gstack-design-detect`: non lanciati in questo giro.
