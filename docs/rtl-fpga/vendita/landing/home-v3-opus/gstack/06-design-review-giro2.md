# Revisione design, giro 2 delle modifiche del 23/12: home v3 Opus 5.6

Solo controllo: nessun file della pagina toccato. Prove, script e immagini in `/tmp/rev1b`.
Chromium con grafica software. **Non verificati:** Safari, Firefox, telefoni veri, fluidità su una scheda grafica vera.

## Verdetto
**PULITO:** 0 critici, 0 alti, 0 medi, 3 bassi nuovi. Tutti i 7 problemi del giro 1 sono corretti.

## Problemi del giro 1 (rapporto 05)

| Problema | Stato | Prova |
|---|---|---|
| MEDIO 1, il disegno finito riappare tornando su | Corretto | A 1440 e 390: fuori schermo e poi col 20% in vista dice "Cycle 0", file nascosto; al 60% riparte |
| MEDIO 2, "no acknowledge" tocca la riga rossa | Corretto | Distanza dalla riga: 29,7 px a 700, 35,8 a 768, 13,8 a 900, 24,9 a 1024, 53,9 a 1440. Minimo 4,4 a 320 |
| BASSO 1, l'ultima foto non è blu | Corretto | Icona `rgb(29,78,216)`, le altre `rgb(15,26,31)`, a 12 larghezze |
| BASSO 2, riga "pc" vuota sul telefono | Corretto | Sotto i 640 px di disegno la riga non c'è. A 360 e 390 "state" ha tutti i testi. Resta un caso fra 696 e 767 px e uno a 320: vedi B1 e B2 |
| BASSO 3, menu in orizzontale schiacciato | Corretto | A 844x390 e 667x375 Security, Pricing e Docs sono alti 56 px; il menu scorre fino a Docs; "Pricing" chiude e arriva alla sezione |
| BASSO 4, etichette dei prezzi diverse | Corretto | Sotto il titolo in tutte e due le schede a 320, 360, 390, 430 e 600 (intestazioni 70 px); di fianco in tutte e due da 640 |
| BASSO 5, linee assenti sul telefono | Corretto | A 390, 360, 320 e 768 ci sono linee in tutti gli 8 ottavi della larghezza |

Del rapporto 05b ho rivisto anche: altezza della hero (A1), "last 36 cycles" (M1), linee senza WebGL (B5) e avanzi di codice (B6). Corretti.

## Problemi nuovi

### BASSO B1. Fra 696 e circa 767 px la riga "pc" ha 5 caselle vuote su 9
- **Dove:** `js/page.js:135`. Rientra qui l'iPad mini in verticale (744 px).
- **Prova:** testi scritti nella riga: 4 su 9 a 696, 700, 720, 744 e 760 px; 9 su 9 a 768 (`d700.png`). È lo stesso difetto del BASSO 2, con la soglia un po' troppo bassa.
- **Correzione (provata a 744 e 768):** `w < 706` al posto di `w < 640` in `ROWS`. A 744 la riga sparisce, a 768 resta completa.

### BASSO B2. A 320 px manca un "RUN" nella riga "state"
- **Dove:** `js/page.js:163`.
- **Prova:** 4 testi su 5 a 320 e 330 px, 5 su 5 da 340 in su (`d320.png`).
- **Correzione (provata a 320, `fx320.png`):** `+ 13` al posto di `+ 16` in `fit`. Il testo entra, ma stretto. Si può anche lasciare così: 320 px è raro.

### BASSO B3. Sui telefoni stretti "soc-regression" va a capo, e a 320 tocca "billed while it runs"
- **Dove:** `css/site.css:264`. C'era già al giro 1 e non l'avevo visto: non nasce dalle correzioni.
- **Prova:** va a capo ("soc-" / "regression") fino a 386 px, quindi anche a 360 e 375. A 320 i due testi si sovrappongono di 22 px, a 330 di 12, a 340 di 2 (`meter320.png`).
- **Correzione (provata a 320 e 375 con soglia 385):** `@media(max-width:387px){.meter{grid-template-columns:minmax(0,1fr);gap:8px}}`, dopo il blocco dei 600 px. Le due scritte vanno una sotto l'altra, ognuna su una riga.

## Controllato e a posto
- **Linee della hero sul telefono:** stanno nel pannello del chip, dietro al chip. A 390 l'opacità è 0,59 dopo 133 px di scorrimento e 0 dopo 266; tornando su è 1. Uguale a 360. Con "riduci movimento" spariscono di colpo al cambio di scena, a 320, 390, 768 e 844x390.
- **Linee e testi:** zero pixel di linea sopra i testi, hero e CTA, a 1440, 768 e 390, a disegno completo.
- **Disegno del debug** a 320, 360, 390, 430, 600, 640, 680, 700, 768, 900, 1024 e 1440: nessun testo sopra un altro o fuori dal disegno. Fra "last 36 cycles" e l'etichetta del file ci sono almeno 26 px (a 320, dove il testo diventa "36 cycles").
- **Altezza della hero:** 900 a 1440x900 e 1920x900, 1000 (il massimo previsto) a 2560x1080, 650 a 1366x650. Allargando la finestra da 1000x800 a 1200, 1440 e 1920 resta 800, coi pulsanti in vista (fondo a 655 al massimo). Passando a 800 e tornando a 1440 le linee cambiano posto e tornano.
- **Senza WebGL:** a 390 e 1440 restano chip fermo e linee. Sul telefono le linee non svaniscono scorrendo, perché manca lo script del chip: non copre nessun testo.
- **Scorrimento orizzontale:** nessuno alle 12 larghezze. **Console:** nessun errore.
- **Lint di gstack:** sul file di partenza 32 "blocks" (stesso numero del giro 1, dove erano scelte volute), 50 "ask", 1 nota. Non li ho ricontrollati uno per uno.

## Note, non contate
Restano le due note del giro 1 per quando si va online: "Get started" porta ai prezzi senza un pulsante per proseguire, e la sezione debug parla al presente di una cosa ancora prevista.
