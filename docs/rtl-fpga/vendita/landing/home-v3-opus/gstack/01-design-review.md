# Revisione design: home v3 Opus 5.6 (23/12/2026)

Solo controllo, nessun file della pagina toccato. Prove in `/tmp/rev1`. "Provata" = correzione iniettata nel browser e rimisurata.

## Prima impressione
La pagina comunica "la stessa simulazione, più veloce" in pochi secondi. L'occhio va a: titolo, chip 3D, pulsante Get started. È l'ordine giusto. In una parola: **solida**. Non sembra un modello pronto: la storia del chip, la giornata e la forma d'onda sono pezzi suoi.

## Problemi

### ALTO 1. I numeri grandi coprono il testo accanto
- **Dove:** `css/site.css:122-125` (`.score>div`, `.score strong`; `min-width:0` arriva da `css/site.css:12`)
- **Prova:** con il valore iniziale 8 h, a 1024 il "4" copre 24 px della frase e l'"1" 7 px; succede in tutte le larghezze misurate da 901 a 1100. Con 2 h il "10" copre la frase di 73-100 px a ogni larghezza misurata da 901 a 1600, anche a 1440 (90 px). `sp-1024-8.png`, `sp-1440-2.png`, `msp.png`
- **Correzione (provata a 1440, 1180, 1024: distacco 18 px con 8 h e 2 h):** `.score strong{flex:none;min-width:max-content;font-size:clamp(80px,9.5vw,150px)}` e `.score>div p{flex:1 1 0}`

### MEDIO 2. Le frasi dei risultati sono sbagliate quando si muove il cursore
- **Dove:** `index.html:129-130`, `js/page.js:69`
- **Prova:** il testo è fisso, il numero cambia. 2 h: "4 full run in a working day". 12 h e 24 h: "0 full run". 24 h: "1 full runs in the same day with Fenvix, with a fix between them" (una sola prova, nessuna correzione in mezzo). `sp-1440-24.png`. I conti invece sono giusti: 2 h = 4 e 10, 8 h = 1 e 4, 12 h = 0 e 3, 24 h = 0 e 1; anche gli orari del primo risultato.
- **Correzione:** dare un id alle due frasi e scriverle in `setDay`: `n===1?'full run':'full runs'`; aggiungere "with a fix between them" solo se n > 1.

### MEDIO 3. Sul telefono, scorrere la pagina passando sul cursore cambia le ore
- **Dove:** `js/page.js:82`, `index.html:117`
- **Prova (tocco simulato in Chromium, 390x844):** strisciata verticale su x=300: la pagina scorre (3255 → 3480) e il valore passa da 8 a 20; seconda strisciata su x=60: da 20 a 4. Non l'ho verificato su un telefono vero né su Safari.
- **Correzione (provata: verticale resta 8, orizzontale funziona):** salvare `hours.value` su `pointerdown`; su `pointercancel` rimettere il valore salvato e lanciare `input`.

### MEDIO 4. Nella storia 3D il testo finisce sopra le schede nere
- **Dove:** `js/chip.js:67-69` (`VIEWS` 2, 3, 4), `css/site.css:75` e `:84`
- **Prova:** a 1180 "them at" va per 12 px sulla scheda nera, grigio su nero, illeggibile (`w-1180-2-0.12.png`); atto 3: 14 px. A 1024 succede con "hundreds of" e "exchange" (`st-1024-01610.png`, `st-1024-03220.png`, ingrandimenti in `mx.png`). A 1440, a riposo, fra "cuts it" e la scheda restano 10 px, 3-4 px con il mouse a sinistra (`st-1440-01800.png`).
- **Correzione (provata, `mfx.png`: niente contatto negli atti 2 e 4 a 1440, 1180, 1024):** nelle tre viste `span: 50, ox: .07` al posto di `span: 46, ox: .04`.

### MEDIO 5. Valori della forma d'onda tagliati senza segno
- **Dove:** `js/page.js:107`
- **Prova:** a 1440, 14 etichette su 34 mostrano solo le ultime 4 cifre: sullo stesso segnale a 32 bit si legge `0020a023` e poi `f06f`, ma il valore vero è `ff5ff06f`; `0113` è `00110113`. Un ingegnere di verifica legge un valore sbagliato, proprio nella sezione "Nothing changes". `wipe0.png`, `mx.png`
- **Correzione:** togliere la riga 107 (cella stretta senza testo) oppure scrivere `'…'+hex(v[a]).slice(-4)` e alzare la soglia a circa 60 px. Non provata.

### BASSO
| # | Dove | Prova | Correzione |
|---|---|---|---|
| 6 | `js/page.js:52` | con 2 h, a 1024 la spunta esce dal blocco Fenvix (contenuto 56 px, blocco 38) ed è tagliata: `sp-1024-2.png` | mostrare la spunta solo se il blocco è largo almeno 56 px |
| 7 | `js/page.js:50` | con 8 h l'ultimo blocco Verilator è grigio e vuoto: larghezza 15%, il testo parte sopra 15: `sp-1024-8.png` | soglia `w >= 15` se la larghezza reale basta per "Still running", altrimenti nessun testo ma bordo sfumato |
| 8 | `index.html:128`, `js/page.js:69` | "Replay the day" riscrive 776 volte una zona `aria-live`: rischio di letture ripetute con lo screen reader | scrivere solo se il numero cambia e mettere `aria-live="off"` durante l'animazione |
| 9 | `js/page.js:224` | due clic su Copy a 1,2 s: la seconda conferma sparisce dopo meno di 0,6 s invece di 1,6 | `clearTimeout` del timer precedente |
| 10 | `css/site.css:216-218` | Copy passa da 101 a 114 px quando diventa "Copied": il riquadro centrato si muove | `#copy{min-width:114px}` |
| 11 | `js/page.js:20-23` | menu del telefono: un tocco fuori non lo chiude | nel clic su `document`: se fuori da `nav`, `setMenu(false)` |
| 12 | `index.html:117` | il cursore ore non ha `aria-valuetext`: viene esposto solo "8" | in `drawDay`: `hours.setAttribute('aria-valuetext', hours.value+' hours')` |
| 13 | `css/site.css:134`, `js/page.js:114` | linea all'estremo sinistro: maniglia tagliata a metà: `mx.png` | limitare a 3-97% e spostare la maniglia dentro il bordo |
| 14 | `index.html:123-125,165-167,179,198,213`, `css/site.css:228-229` | senza JavaScript: riquadri vuoti, "All checks have passed" senza prove, "0 GB", menu del telefono che non si apre: `nj-full.png`, `njm-full.png`. I testi si leggono tutti | scrivere nell'HTML le righe dei test e del registro; `html:not(.js)` mostra i link e nasconde `.menu` e `.again` |
| 15 | `css/site.css:88`, `img/chip.webp` | telefono: l'immagine ferma ha il chip circa 28 px più a destra del 3D, quindi salta al cambio: `njm-full.png` contro `st-390-00000.png` | immagine separata per telefono, presa dalla vista `small` |
| 16 | `css/site.css:127` | "Replay the day" dentro la nota allarga solo l'ultima riga: `sp-390-8.png` | metterlo su una riga sua, fuori dal paragrafo |

## Da decidere (non contati nel verdetto)
- **Forma d'onda "Fenvix":** le due metà sono lo stesso disegno (`js/page.js:111`). Il README lo dice, la pagina no. Se un cliente lo chiede, non è una registrazione del motore. Proposta: scriverlo nella didascalia, o sostituirla quando c'è una traccia vera.
- **"JUnit reports that GitHub Actions ... already read"** (`index.html:159`): per GitHub esistono azioni di terzi apposta ([dorny/test-reporter](https://github.com/dorny/test-reporter)), quindi "already read" sembra troppo per GitHub. Non ho potuto leggere la documentazione ufficiale.
- **"Marketplace rules bar sellers..."** (`index.html:192`): non l'ho verificato, la [pagina AWS delle regole](https://docs.aws.amazon.com/marketplace/latest/userguide/product-and-ami-policies.html) non è raggiungibile da qui.

## Controllato e a posto
Nessuno scorrimento orizzontale a 1440, 1024, 768, 390, 360. Nessun errore in console (solo avvisi del WebGL software). Contrasto dei testi HTML almeno 4,6:1. Menu Product con mouse, tastiera, Esc e uscita col Tab. Tutte le ancore (titolo mai sotto la barra). Forma d'onda con mouse, tocco e frecce. Animazione CI e suoi tempi, finestra che si congela, registro, settimana (31 ore contate davvero), copia anche senza permesso appunti. Movimento ridotto: pagina ferma e completa. Etichette del chip al posto giusto.

## Punteggio
Design **B**, "sembra fatto da AI" **A**. Voti dati a giudizio, non calcolati con la formula della skill.

## Saltato
| Parte della skill | Perché |
|---|---|
| Aggiornamento, telemetria, domande iniziali, voci esterne, correzioni | richiesto |
| Motore Aside / `$B`, dump DOM, detector, script di misura, `design-baseline.json` | usato Playwright con misure proprie |
| Confronto fra pagine | c'è una pagina sola |
| Avvisi del lint su bianco puro, "4x" senza fonte, spazi fuori scala | decisioni del fondatore o senza effetto visibile |
| Velocità dei fotogrammi, telefono vero, Safari, Firefox | non misurabili qui |

## Verdetto
**NON PULITO:** 0 critici, 1 alto, 4 medi, 11 bassi.
