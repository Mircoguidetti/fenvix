# Revisore esterno, giro 2: correzioni del 23/12 (home v3 Opus 5.6)

Controllate le correzioni di `05b` e il codice che hanno cambiato. Nessun file della pagina toccato. Prove con Chromium e grafica software, script e immagini in `/tmp/rev2b`. **Non verificati:** Safari, Firefox, telefoni veri, scheda grafica vera.

## Verdetto
**NON PULITO:** 0 critici, 0 alti, 1 medio, 2 bassi. A1, M1, B1, B2, B3, B5 e B6 sono corretti; B4 è corretto sul telefono e ne resta un pezzo fra 697 e 766 px (N3). Il medio non nasce dalle correzioni: il taglio c'era già nell'immagine vecchia e nei giri prima è sfuggito.

## Stato dei punti di prima

| Punto | Stato | Prova |
|---|---|---|
| A1 hero che si allunga | **Corretto** | Altezza giusta in tutti i casi: 1920x900 = 900, 2560x1080 = 1000, 1366x650 = 650; da 1000x800 a 1200, 1440 e 1920 = 800. Fondo dei pulsanti al massimo a 655 su 800 (prima 1022) |
| M1 36 cicli contro 4,5 milioni | **Corretto** | "The last 36 cycles" nel disegno ("Last 36 cycles" sul telefono, "36 cycles" a 320) e nell'`aria-label`. Non tocca l'etichetta del file: minimo 13 px, a 340 px |
| B1 disegno finito al rientro | **Corretto** | Rientro con 100 px visibili: "Cycle 0", file nascosto. Con 500 px riparte |
| B2 ultima macchina fotografica | **Corretto** | Icona `rgb(29,78,216)`, le altre `rgb(15,26,31)` |
| B3 "no acknowledge" tagliato | **Corretto** | 15 larghezze da 320 a 1440: sempre dentro il bordo, minimo 4 px. A 700 px "no ack" con 30 px |
| B4 riga `pc` vuota | **Corretto sul telefono**, resta un pezzo | Fino a 696 px la riga non c'è più. Vedi N3 |
| B5 linee sul telefono | **Corretto** | A 390x844: 8 linee (prima 2), anche senza WebGL (opacità 1). Negli atti dopo la hero opacità 0. Resta il caso raro N2 |
| B6 avanzi | **Corretto** | `motion` su `<html>`, `.v .blk`, `--ink2`, `--ok`, `--io` non ci sono più |
| B7 testo della CTA | Scelta del fondatore | Non è un punto aperto |

## MEDIO

### N1. L'immagine ferma del chip è tagliata dritta a destra
- **Dove:** `img/chip.webp`, con `css/site.css:93` e `248`.
- **Causa:** `draw(0)` sposta il chip a destra del 7,5% (`ox: .075`, `chip.js:66`). In un quadrato di 1100 px l'angolo destro esce dal bordo: 126 righe piene toccano l'ultima colonna. L'immagine vecchia aveva lo stesso taglio.
- **Quando si vede:** a 390, 768 e 1920 px il taglio cade in mezzo allo spazio bianco (`shot-390-nogl.png`, `poster-768.png`, `poster-1920.png`). A 1440 no, perché coincide con il bordo dello schermo. Senza WebGL resta sempre. Con WebGL si vede finché il 3D non è pronto: circa 4 secondi con una rete simulata da 1,6 Mbit/s (da 1,8 a 5,7 s, server locale senza compressione).
- **Correzione (provata a 390, 768, 1440 e 1920, chip intero, `fix.png`):**
  1. rifare l'immagine con il chip al centro: `centre(true)` prima di `draw(0)`, sempre a 1100x1100;
  2. `site.css:93`: aggiungere `transform:translateX(7.5%)` a `#poster`, lo stesso spostamento del 3D;
  3. `site.css:248`: `#poster{transform:none}` sul telefono;
  4. README, riga di `img/chip.webp`: aggiungere "centrata".

## BASSO

### N2. Telefono: se WebGL si perde durante gli atti, le linee della hero non tornano
- **Dove:** `js/track.js:49` e `80`.
- **Prova:** a 390 px, WebGL perso all'atto 3 e ritorno in cima: immagine ferma presente, linee a opacità 0. Tornano quando WebGL si ripristina.
- **Correzione (provata):** in `webglcontextlost` aggiungere `wires.style.opacity = 1;`.

### N3. Fra 697 e 766 px la riga `pc` ha ancora 5 caselle vuote su 9
- **Dove:** `js/page.js:135`.
- **Prova:** a 697, 700, 730, 760 e 764 px 4 valori scritti su 9; da 767 px tutti e 9 (`d700.png`).
- **Correzione (provata):** `w < 705` al posto di `w < 640` in `ROWS`.

## Provato e a posto
- **Selettore `#chip`:** il 3D compare e l'immagine ferma sparisce; `#hlines` non prende più quelle regole.
- **Linee che cambiano contenitore:** 1200 -> 901 -> 900 -> 390 -> 900 -> 901 -> 1440, contenitore e misure giusti a ogni passo. Nessuna linea sotto titolo, testo o pulsanti: 0 pixel colorati. Il margine alto (84 o 0) segue la larghezza.
- **WebGL bloccato:** immagine ferma e linee presenti a 390 e 1440. L'unico messaggio in console è quello di three.js che non trova WebGL.
- **Tasto Indietro:** provato con un vero ripristino dalla memoria (`persisted: true`) in Chromium completo: 3D acceso, linee che si muovono. Anche con ricarica normale tutto a posto.
- **Ridimensionamento durante il debug** (1280 -> 800 -> 390 -> 1280): il disegno si rifà alla misura giusta e arriva alla fine.
- **Movimento ridotto:** disegno del debug completo; dopo 3 secondi nessuna animazione attiva.
- **Senza JavaScript:** titolo, immagine, prezzi e CTA visibili, disegno del debug nascosto. **Senza GSAP:** debug completo e fermo.
- **Larghezze:** nessuno scorrimento orizzontale; nessuna scritta sovrapposta nel debug, da 320 a 1440.
- **README:** corrisponde al codice nelle parti cambiate oggi.
