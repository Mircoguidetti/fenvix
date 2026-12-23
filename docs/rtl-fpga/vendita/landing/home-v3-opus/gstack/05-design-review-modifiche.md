# Revisione design delle modifiche del 23/12: home v3 Opus 5.6

Solo controllo: nessun file della pagina toccato. Guardate le modifiche di oggi (`git diff`) e quello che toccano. Prove in `/tmp/rev1`.
Chromium con grafica software. **Non verificati:** Safari, Firefox, telefoni veri, fluidità su una scheda grafica vera.

**Impressione:** la pagina è più pulita di prima. Il disegno di "When a test fails" si legge da solo: il test corre, scatta foto, fallisce, si riapre solo l'ultimo pezzo, la riga rossa dice cosa manca. Restano due difetti da sistemare lì dentro.

## Problemi

### MEDIO 1. Tornando su, il disegno del debug si vede finito e poi sparisce
- **Dove:** `js/page.js:219`.
- **Prova:** a 1440, disegno finito, scendo oltre e risalgo. Col 30% del disegno in vista c'è ancora l'immagine finita ("Fails at cycle 48,213,907", file visibile). Pochi pixel dopo (43%) si svuota di colpo e riparte da "Cycle 8,041,404" (`backNow_a.png`, `backNow_b.png`).
- **Perché:** `tl.pause(0)` azzera i valori ma non chiama `paint`, quindi il vecchio disegno resta a schermo.
- **Correzione (provata, funziona):** `onView(box, v => { if (!v) { played = false; tl.pause(0); paint(); } });`. Fuori schermo il disegno torna a "Cycle 0" e chi risale lo vede partire da vuoto.

### MEDIO 2. Sui tablet "no acknowledge" tocca la riga rossa del fallimento
- **Dove:** `js/page.js:157`.
- **Prova:** distanza misurata fra testo e riga rossa: 834 px = 6,8; 768 px (tablet in verticale) = 0,9; 744 = -1,2; 720 = -3,3; 700 = -5,3 (il testo entra nella riga ed è tagliato). Si vede in `zoom768.png`. A 901 px e oltre, e sotto i 696, è a posto.
- **Correzione (provata, funziona):** scegliere il testo dallo spazio e non da `narrow`: `${L - X(LATE) < 130 ? 'no ack' : 'no acknowledge'}`. Distanza a 768 = 34,6 px, a 700 = 28,4.

### BASSO 1. L'ultima macchina fotografica non diventa blu
- **Dove:** `css/site.css:159`, contro `js/page.js:193`.
- **Prova:** il codice colora di blu l'ultima foto, ma cambia solo la stanghetta: stanghetta `rgb(29,78,216)`, icona `rgb(15,26,31)`. La foto da cui si riparte non si distingue dalle altre.
- **Correzione (provata, `camfix.png`):** togliere `color:var(--ink)` da `.replay .cam`.

### BASSO 2. Sul telefono la riga "pc" è fatta di caselle vuote
- **Dove:** `js/page.js:163-165`.
- **Prova:** a 390 px 8 caselle su 9 non hanno testo; a 360 px manca anche un "RUN" nella riga "state" (`m3.png`, `m6.png`).
- **Correzione (non provata):** in `build()` usare `const sig = narrow ? SIG.slice(0, 4) : SIG`, al posto di `SIG` sia nel ciclo sia nel calcolo di `bot`. Per "RUN" a 360, in `fit` mettere `+ 16` al posto di `+ 20`.

### BASSO 3. Telefono in orizzontale: Security, Pricing e Docs sono schiacciati
- **Dove:** `css/site.css:226`. La regola c'era già prima, ma tocca le tre voci del menu nuovo.
- **Prova:** a 844x390 e 667x375 sono alti 29 px invece di 56 (`landNow.png`).
- **Correzione (provata):** aggiungere `flex:none` a `nav.open .links>a`. Tornano a 56 px e il menu scorre.

### BASSO 4. Sul telefono le etichette dei due prezzi sono messe in modo diverso
- **Dove:** `css/site.css:185`.
- **Prova:** a 390, 375 e 360 px "AWS Marketplace" va sotto il titolo, "Private offer" resta di fianco (intestazioni alte 70 e 30 px, `pricing390.png`).
- **Correzione (provata):** dentro `@media(max-width:600px)`: `.ph{flex-direction:column;align-items:flex-start}`. Tutte e due a 70 px.

### BASSO 5. Sul telefono le linee dietro il chip quasi non ci sono
- **Dove:** `js/page.js:262`.
- **Prova:** a 390 px, a disegno completo, si vedono solo nei primi 104 px di 390, tutte a sinistra (`w390.png`). A 1440 sono ben distribuite.
- **Correzione (non provata):** un minimo per strato: `const want = Math.max(2, Math.round(...))`.

## Controllato e a posto
- **Debug:** a 1440, 1024, 768, 390 e 360, a metà e alla fine. Nessun testo sopra un altro in 14 larghezze da 1920 a 320. Parte una volta e resta fermo sul finale.
- **Finestra ridimensionata mentre va** (1440, 1000, 700, 390, 1200): si ridisegna senza pezzi rotti.
- **Nessun pulsante** di pausa o replay in vista. Tolta la sezione della forma d'onda, nessun resto e nessun link rotto.
- **"Riduci movimento":** debug già finito e linee disegnate; in debug, prezzi e CTA due immagini a 1,5 s di distanza sono identiche (1440, 390, 360).
- **Linee:** stessi grigi di fenvix.dev (0,075 e 0,12). A 1440 zero pixel di linea sopra i testi, nella hero su nove letture in 27 secondi e nella CTA a disegno completo.
- **Menu:** mouse (il click dopo l'hover non lo chiude), tastiera (Invio, Tab entra nelle voci, uscendo si chiude), tocco (apre, chiude, fuori chiude), Escape nel menu del telefono. Leggibile anche sulle sezioni scure.
- **Link interni:** a 1440, 1024, 390 e 360 ogni titolo resta sotto la barra; "Compiler" sul telefono si ferma sotto il chip.
- **Chip:** grigi neutri, blu solo nei due blocchi e nelle celle attive, in tutte le scene guardate. L'immagine ferma ha gli stessi colori.
- **Prezzi e CTA:** nessuno scorrimento orizzontale da 1920 a 320.
- **Contrasto:** testi nuovi fra 4,97 (rosso sul pannello) e 17,7; minimo richiesto 4,5.
- **Console:** nessun errore; solo avvisi della grafica software e delle mie misure.
- **Senza JavaScript:** il disegno sparisce, testi e chip fermo restano.
- **Lint di gstack:** 32 "blocks", nessuno contato. 31 sono "bianco puro", scelto apposta; uno è il menu nascosto a riposo, che senza JavaScript si apre col mouse o col fuoco.

## Note, non contate
- "Get started" porta ai prezzi, dove non c'è un pulsante per proseguire. Va bene finché le pagine non esistono; da ricordare prima di mettere online.
- La sezione debug dice al presente "Fenvix takes snapshots". Il README dice che è previsto e non ancora costruito. Da ricordare prima di mettere online.

## Verdetto
**NON ANCORA PULITO:** 0 critici, 0 alti, 2 medi, 5 bassi. Le correzioni dei due medi sono una riga ciascuna, già provate su una copia.
