# Revisione giro 3: correzioni dei rapporti 06 e 06b (home v3 Opus 5.6)

Solo controllo: nessun file della pagina toccato. Script e immagini in `/tmp/rev3`. Chromium con grafica software. **Non verificati:** Safari, Firefox, telefoni veri, scheda grafica vera.

## Verdetto
**NON PULITO:** 0 critici, 0 alti, 1 medio, 0 bassi nuovi. I tagli e gli altri difetti dei due rapporti sono corretti. Resta un punto: su molti schermi l'immagine ferma del chip è più piccola del 3D. La correzione è una riga CSS, già provata.

## Stato dei problemi di prima

| Problema | Stato | Prova |
|---|---|---|
| 06b N1, chip fermo tagliato a destra | **Taglio corretto** | Nell'immagine il chip è intero; sull'ultima colonna restano solo 16 pixel di ombra leggera (opacità massima 15%). Il taglio a metà del bianco non c'è più a 390, 768 e 1920; a 1440x900 il chip arriva al bordo dello schermo come il 3D |
| 06b N1, chip fermo allineato al 3D | **In parte** | Coincide (entro 2 px) a 390x844 e 1440x900. Non coincide a 768x1024 e 1920x1080: vedi M1 |
| 06b N2, linee della hero dopo WebGL perso | **Corretto** | A 390, WebGL perso all'atto 3: opacità da 0 a 1, e 1 tornando in cima. Dopo il ripristino il 3D torna e all'atto 3 le linee sono di nuovo a 0. Uguale con "riduci movimento" |
| 06 B1 e 06b N3, riga `pc` mezza vuota | **Corretto** | A 744 px (disegno di 685) la riga non c'è; a 767 (disegno di 706) ha 9 valori su 9 |
| 06 B2, "RUN" mancante a 320 | **Corretto** | 5 testi su 5 a 320, 330, 340, 360 e oltre. A 320 il terzo "RUN" è stretto ma dentro la casella, come già scritto nel rapporto 06 |
| 06 B3, "soc-regression" a capo o sovrapposto | **Corretto** | Da 320 a 387 le due scritte sono una sotto l'altra, una riga ciascuna. A 388 sono affiancate con 12 px in mezzo |

## Problema nuovo

### MEDIO M1. Quando arriva il 3D, il chip si ingrandisce di colpo dell'8,7%
- **Dove:** `css/site.css:93`, insieme a `js/chip.js` (funzione `draw`, `v.span * .92 * asp`).
- **Causa:** se il riquadro è più largo che alto, il 3D ingrandisce il chip di 1/0,92 = 1,087. L'immagine ferma non lo fa. Non nasce dalle ultime correzioni: lo spostamento del 7,5% è giusto, manca la scala.
- **Prova:** altezza del chip 3D divisa per quella dell'immagine:

| Finestra | Rapporto |
|---|---|
| 390x844 | 1,009 |
| 1440x900 | 1,002 |
| 320x700 | 1,034 |
| 768x1024 | 1,087 |
| 1366x650 | 1,086 |
| 1440x780 | 1,089 |
| 1920x950 | 1,086 |
| 1920x1080 | 1,087 |

- **Cosa si vede:** a 1920x1080 i bordi distano fino a 37 px. Nei 0,4 s di dissolvenza si vedono due chip sfalsati (`c-1920x1080-mid.png`, dissolvenza ricostruita a metà).
- **Perché MEDIO:** è la prima cosa che si vede nella hero, su misure comuni di computer. Dura poco e non copre nessun testo.
- **Correzione (provata alle 8 finestre qui sopra, differenza massima 3 px, `c-*-fix.png`):** in `site.css:93`, al posto di `inset:0;width:100%;height:100%`:
  `left:0;top:-4.35%;width:100%;height:108.7%`
  Il resto della riga e `transform:none` sul telefono restano uguali.

## Controllato e a posto
- **Disegno del debug** a 17 larghezze da 320 a 1440: nessun testo sopra un altro o fuori dal disegno.
- **Scorrimento orizzontale:** nessuno alle stesse 17 larghezze, né scorrendo tutta la pagina a 390 e 1440.
- **Console:** nessun errore della pagina. Senza WebGL ci sono solo i messaggi di three.js che non lo trova.
- **Senza WebGL** a 390, 768, 1440 e 1920: immagine ferma visibile. Linee viste a 390 e 1440.
- **Riduci movimento:** nessuna animazione attiva, 3D e disegno del debug presenti.

Le scelte del fondatore nel README e i testi della CTA non sono contati.

---

# Quarto giro

**Verdetto: NON PULITO.** M1 è corretto. C'è 1 MEDIO nuovo (M2), che riguarda i tablet in verticale e non nasce da questa correzione.
Solo rapporto: nessun file della pagina è stato toccato. Script e immagini in `/tmp/rev4`.

## M1, chip fermo più piccolo del 3D: corretto
Altezza e larghezza del 3D divise per quelle dell'immagine ferma, a inizio pagina (sui computer con il puntatore al centro). "Differenza" è lo scarto massimo fra i bordi dei due chip.

| Finestra | Altezza | Larghezza | Differenza | Con "riduci movimento" |
|---|---|---|---|---|
| 320x700 | 1,005 | 1,003 | 1 px | 1 px |
| 390x844 | 0,992 | 0,997 | 1 px | 1 px |
| 768x1024 | 1,058 | 0,955 | **12 px** (vedi M2) | 3 px |
| 1366x650 | 1,000 | 0,997 | 1 px | 2 px |
| 1440x900 | 1,002 | 1,001 | 1 px | 0 px |
| 1920x1080 | 1,001 | 1,002 | 2 px | 1 px |

A 768 la misura dell'immagine è giusta: con "riduci movimento" coincide. Con il movimento attivo è il 3D a essere già ruotato.

## Problema nuovo

### MEDIO M2. Sui tablet in verticale la hero parte con l'animazione già iniziata, e le linee di sfondo quasi spariscono
- **Dove:** `js/track.js`, funzione `measure`, riga `marks[0] = Math.min(line, marks[1] - innerHeight * .5)`.
- **Causa:** su questi schermi il punto di partenza finisce sopra la linea di lettura (a 768x1024: 557 contro 758). Così, senza aver scorso nulla, la pagina crede di essere già in viaggio verso l'atto 1.
- **Prova**, a inizio pagina, senza scorrere:

| Finestra | Avanzamento (deve essere 0) | Opacità delle linee (deve essere 1) |
|---|---|---|
| 744x1133 | 0,47 | 0,06 |
| 768x1024 | 0,37 | 0,25 |
| 820x1180 | 0,49 | 0,02 |
| 834x1194 | 0,49 | 0,01 |
| 320x700, 360x640, 390x844, 430x932, 600x960, 844x390, 900x700 | 0 | 1 |

- **Cosa si vede:** lo sfondo di linee della hero, chiesto dal fondatore, è quasi invisibile sugli iPad in verticale. Il chip ruota di colpo quando il 3D prende il posto dell'immagine.
- **Perché MEDIO:** è la prima schermata, ma nessun testo o pulsante è rotto. Con "riduci movimento" non succede.
- **Correzione (provata alle 11 finestre qui sopra: avanzamento 0 e linee a 1 ovunque):** `marks[0] = line`. Provato solo l'inizio pagina, non lo scorrimento completo dopo la modifica.

## Controllato e a posto (6 finestre, con e senza WebGL)
- **Scorrimento orizzontale:** nessuno, anche scorrendo tutta la pagina.
- **Tagli:** niente di tagliato sopra o sotto. A 1920x1080 l'angolo destro della base esce dallo schermo di circa 68 px (prima circa 25, valori calcolati). È lo stesso taglio del 3D, quindi è l'effetto voluto della correzione.
- **Console:** nessun errore della pagina. Senza WebGL ci sono solo i messaggi di three.js che non lo trova.
- **Senza WebGL:** l'immagine ferma è visibile a tutte e 6 le misure.

---

# Giro di chiusura

**Verdetto: NON PULITO.** M2 è corretto. C'è 1 MEDIO nuovo (M3), solo sul telefono tenuto in orizzontale. Non nasce dalla correzione di M2.
Solo rapporto: nessun file della pagina è stato toccato. Script e immagini in `/tmp/rev5`.

## M2, hero già iniziata sui tablet: corretto

| Finestra | Inizio pagina: avanzamento / linee | Atti 1, 2, 3, 4 | Tornando su |
|---|---|---|---|
| 744x1133 | 0 / 1 | a posto | 0 / 1 |
| 768x1024 | 0 / 1 | a posto | 0 / 1 |
| 820x1180 | 0 / 1 | a posto | 0 / 1 |
| 834x1194 | 0 / 1 | a posto | 0 / 1 |
| 390x844 | 0 / 1 | a posto | 0 / 1 |
| 1440x900 | 0 / 1 | a posto | 0 / 1 |
| 844x390 | 0 / 1 | atti 3 e 4 a posto, **1 e 2 no (M3)** | 0 / 1 |

"A posto" vuol dire: etichette sul chip nell'atto 1, celle esplose accanto o sopra la loro didascalia nell'atto 2, otto FPGA nell'atto 3, contatore dei cicli nell'atto 4. Controllato sulle immagini.
A 844x390 il chip è sotto la prima schermata, quindi a inizio pagina non si vedono né il chip né le linee.
Fra un atto e l'altro l'avanzamento cresce sempre, senza tornare indietro (21 punti per finestra).

## Problema nuovo

### MEDIO M3. Telefono in orizzontale: etichette una sopra l'altra e celle tagliate dal menu
- **Dove:** `css/site.css:96` (etichette) e `js/chip.js:188` (`cy = v.oy * span`).
- **Cosa si vede:** nell'atto 1 "Memory controller" copre "64 RISC-V cores" e "Shared cache", che non si leggono. Nell'atto 2 la parte alta delle celle finisce sotto il menu (`s-844x390-1.png`, `s-844x390-2.png`).
- **Prova**, area coperta fra le etichette nell'atto 1:

| Finestra | Area sovrapposta |
|---|---|
| 667x375 | 3970 px² |
| 844x390 | 2276 px² |
| 844x500 | 528 px² |
| 932x430 | 189 px², e un'etichetta finisce sotto il menu |
| 844x600, 900x700, 320x700 | 0 |

- **Causa:** il riquadro del chip è alto solo 143 px a 844x390, ma le etichette restano della stessa misura. Lo spostamento verso l'alto dell'atto 2 è calcolato sulla larghezza della vista: in un riquadro largo e basso diventa troppo grande.
- **Perché MEDIO:** testo illeggibile, ma solo in questa posizione. Titoli, testi e pulsanti sono a posto.
- **Correzione (provata a 667x375, 844x390, 844x500, 932x430, 768x1024, 1440x900):**
  1. in fondo a `css/site.css`: `@media(max-width:960px) and (max-height:560px){.tags{display:none}}`
  2. in `js/chip.js:188`: `cy = v.oy * v.span`
- **Risultato della prova:** nessuna sovrapposizione. Celle intere fino a 844 di larghezza; a 768 e 1440 il chip resta a posto.
- **Resta a 932x430 (BASSO):** il bordo alto del chip e qualche cella passano ancora sotto il menu, perché lì vale la disposizione da computer.

## Ultimo passaggio su tutta la pagina (1440x900 e 390x844)
- **Sovrapposizioni e tagli:** nessuno, 14 schermate per misura più un controllo automatico dei testi tagliati.
- **Scorrimento orizzontale:** 0 px in tutta la pagina.
- **Console:** nessun errore, avviso o file mancante, a tutte e 7 le finestre.
- **Non rifatto in questo giro:** "riduci movimento" e pagina senza WebGL (controllati nei giri prima, ma prima della correzione di M2).

---

# Ultimo controllo

**Verdetto: PULITO.** M3 è corretto e non c'è nessun problema nuovo MEDIO o superiore.
Controllate solo le parti toccate dalle due correzioni di M3. Solo rapporto: nessun file della pagina è stato toccato. Script e immagini in `/tmp/rev6`.

## M3, telefono in orizzontale: corretto

| Finestra | Etichette nell'atto 1 | Celle nell'atto 2 |
|---|---|---|
| 667x375 | nascoste, nessuna sovrapposizione | intere, sotto il menu non finisce niente |
| 844x390 | nascoste, nessuna sovrapposizione | intere, sotto il menu non finisce niente |
| 932x430 | nascoste, nessuna sovrapposizione | alcune passano sotto il menu: BASSO già registrato |

## Atti da 0 a 4 alle altre misure: a posto
- **390x844, 768x1024, 1440x900, 1920x1080:** chip, celle e otto FPGA ben inquadrati, contatore dei cicli visibile nell'atto 4. Controllato sulle immagini.
- **Etichette nell'atto 1:** visibili e separate. Sono 3 a 390 e 768 ("PCIe" lì è nascosta di proposito dal CSS) e 4 a 1440 e 1920.

## Immagine ferma e 3D: allineate
Differenza fra i bordi del chip nell'immagine ferma e nel 3D dal vivo:

| Finestra | Con movimento | Con "riduci movimento" |
|---|---|---|
| 1440x900 | al massimo 1 px | al massimo 3 px |
| 1920x1080 | al massimo 2 px | al massimo 6 px |

## "Riduci movimento" e senza WebGL (844x390, 1440x900, 1920x1080)
- **Riduci movimento:** nessun errore e chip visibile a inizio pagina. Gli atti successivi non sono stati rifatti in questa modalità.
- **Senza WebGL:** l'immagine ferma è visibile. In console ci sono solo i messaggi di three.js che non trova WebGL.
- **Scorrimento orizzontale:** 0 px.
- A 844x390 il chip sta sotto la prima schermata, come già scritto nel giro di chiusura.

## Nota, non è un problema della pagina
Nelle immagini a 932x430 il chip è tagliato di netto anche in basso, a circa 69 px dal fondo. C'era già prima della correzione.
- **Causa:** un difetto di disegno del Chromium di prova (versione 159). Si ripete in una pagina minima con solo un canvas WebGL e una barra fissa bianca: sparisce in basso una striscia alta quanto la barra.
- **Alle misure principali non si vede**, perché lì il chip non arriva così in basso.
- **Non l'ho verificato** su un telefono o un computer vero.
