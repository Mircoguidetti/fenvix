# Revisione esterna: home-v3-opus

Prove in Chromium (WebGL via software) a 1440, 1100, 768, 390, 360, 1280x640, 2560x1300 e altre larghezze. Script e immagini in `/tmp/rev2`.
Safari e Firefox non sono installati: quei punti sono solo letti dal codice.

## ALTO

### A1. I numeri grandi coprono il testo accanto (901-1100 px sempre; a ogni larghezza desktop quando esce "10")
- **Dove:** `css/site.css:121-123` (`.score`, `.score strong`), con `min-width:0` di riga 12.
- **Prova:** spazio misurato fra cifra e testo, valore di partenza (8 h): 901 px -24, 1024 px -24, 1100 px -11 (negativo = sovrapposti). Con 2 h (10 prove): 1440 px -90, 2560 px -100. Immagini `score1100_8.png`, `score1440_2.png`. Sotto 900 px è a posto.
- **Correzione (provata, nessuna sovrapposizione da 901 a 2560 anche con "10"):**
  `.score strong{flex:none}` e `@media(min-width:901px){.score strong{font-size:clamp(84px,9vw,132px)}.score{column-gap:clamp(28px,3.5vw,64px)}}` (dopo riga 124).

### A2. Il lato "Fenvix" della forma d'onda è la traccia di Verilator, e la pagina non lo dice
- **Dove:** `index.html:139,151`; `js/page.js:87-88,111`.
- **Prova:** riga 111 scrive la stessa stringa `s` in `wv` e in `wf`. Il README lo ammette: "non è una registrazione del nostro motore". Il testo invece dice "On the right, Fenvix. The same signals carry the same values". Il confronto non può mai fallire. Un verificatore che apre il sorgente legge "the same waveform twice", proprio nella sezione che promette l'identità dei risultati.
- **Correzione:** registrare la traccia dal motore Fenvix e disegnarla in `wf`. Fino ad allora, `index.html:151`: `PicoRV32, an open RISC-V core, counting in a loop. Illustration: both sides draw one trace recorded with Verilator 5.020.`

## MEDIO

### M1. Lo YAML mostrato non può funzionare, e la promessa "una riga" dipende da quello che manca
- **Dove:** `index.html:158,164`.
- **Prova:** dopo `actions/checkout@v4` si lancia subito `./obj_dir/Vsoc`, ma nessun passo lo costruisce. `action.yml` di checkout: `clean` vale `true` di default ed esegue `git clean -ffdx`, quindi toglie anche un `obj_dir` rimasto da prima. Con il passo di compilazione aggiunto, le righe che cambiano sono due.
- **Correzione:** unire compilazione e lancio: `-     - run: make verilate && ./obj_dir/Vsoc` e `+     - run: fenvix run --top soc`.

### M2. "JUnit reports that GitHub Actions ... already read" è sbagliato per GitHub
- **Dove:** `index.html:159`.
- **Prova:** la guida Python di `github/docs` (righe 391-396) genera il file JUnit e lo carica soltanto come artifact. GitHub Actions non ha un lettore JUnit integrato: servono azioni di terzi (questo lo so, non ho trovato una pagina GitHub che lo dica in modo esplicito). Inoltre `PIANO.md` prevede solo GitHub e GitLab; Jenkins e JUnit erano già stati segnalati in `revisore-piano-pagine-1.md:54`.
- **Correzione:** `It returns standard exit codes, so GitHub Actions, GitLab CI and Jenkins mark the job as they do today, and it writes a JUnit report.`

### M3. Valori esadecimali tagliati senza segno
- **Dove:** `js/page.js:107`.
- **Prova:** `.slice(-4)` mostra `a023` per 0x0020a023 e `f06f` per 0xff5ff06f. Sullo stesso bus compaiono `00000010` e `0014` uno accanto all'altro (`wipe1440.png`). A 768 e 360 px quasi tutto `mem_rdata` è tagliato. Per un ingegnere sono valori diversi.
- **Correzione:** segnare il taglio come GTKWave: `'+' + hex(v[a]).slice(-3)` (stessa larghezza).

### M4. Dopo Indietro il cursore e i numeri si contraddicono
- **Dove:** `js/page.js:84` e `113-114`.
- **Prova:** cursore a 20 h e linea a 80, altra pagina, Indietro: `hours.value=20` ma testo "8 h"; `wipe.value=80` ma linea al 50%. Il browser ripristina i campi dopo lo script.
- **Correzione:** `autocomplete="off"` sui due `input type=range` (`index.html:117,148`), più `addEventListener('pageshow', () => { if (!dayTween?.isActive()) drawDay(); setWipe(clamp(wipe.value,1,99)); })`.

### M5. Contesto WebGL perso: il 3D non torna più e le etichette indicano i blocchi sbagliati
- **Dove:** `js/track.js:75,79`.
- **Prova:** con `WEBGL_lose_context`, dopo `restoreContext()` il contesto è valido ma `stage` resta senza `on`. Dopo uno scorrimento via e ritorno il ciclo riparte (riga 75 rimette `on=true`) e le etichette compaiono sopra l'immagine ferma: "64 RISC-V cores" indica la memoria (`lost.png`).
- **Correzione:** `let lost=false`; riga 57 `if (!on || lost) return;`; su `webglcontextlost`: `lost=true; stage.classList.remove('on'); tags.classList.remove('show'); cyc.classList.remove('show')`; su `webglcontextrestored`: `lost=false; refresh(); stage.classList.add('on'); if(!reduce&&on&&!raf) raf=requestAnimationFrame(loop)`. In `still()` uscire se `lost`.

### M6. Portatili con mouse e touch: il menu Product si richiude da solo
- **Dove:** `js/page.js:25-31`.
- **Prova:** tocco simulato con `(hover:hover) and (pointer:fine)` vero (il caso di un portatile con touchscreen): aperto a 748 ms, chiuso a 1045 ms, senza altri gesti. `pointerleave` del dito avvia la chiusura a 160 ms.
- **Correzione:** `e => { if (e.pointerType === 'touch') return; ... }` in `pointerenter` e `pointerleave`, e `if (e.detail && e.pointerType !== 'touch') setDD(true)` a riga 30.

### M7. Menu mobile da tastiera: il fuoco finisce sotto il menu aperto
- **Dove:** `index.html:44,60`; `js/page.js:18`.
- **Prova:** a 800 px, menu aperto, tre Tab: "Get started" della hero, "See how it works", cursore delle ore. Mai una voce del menu, che resta aperto (`nav.open`). Il pulsante viene dopo i link nel DOM.
- **Correzione:** in `setMenu(true)` da click: `$('links').querySelector('a').focus()`; più `nav.addEventListener('focusout', e => { if (e.relatedTarget && !nav.contains(e.relatedTarget)) setMenu(false); })`.

### M8. Su telefono l'etichetta "Memory controller" e la cima del chip stanno sotto la barra
- **Dove:** `css/site.css:242-243`, `js/track.js:42`.
- **Prova:** barra alta 68 px; etichetta a 390x664 fra 25 e 51 px, a 360x640 fra 26 e 52: nascosta, resta solo il trattino (`tag390_664.png`). A 360x740 e 768x1024 è coperta in parte.
- **Correzione (provata: etichetta a 93, 94 e 130 px):** nel blocco `max-width:900px`: `.stage canvas,#poster{top:68px;height:calc(100% - 68px)}.tags{position:absolute;inset:68px 0 0}`.

### M9. iPhone: il cerchio della forma d'onda si prende solo nella metà alta
- **Dove:** `css/site.css:141,145`.
- **Prova (dal codice, non provata su Safari):** in WebKit `SliderThumbElement::handleTouchStart` ignora i tocchi fuori dal pollice nativo allargato di 12,5 px. Il pollice è invisibile e centrato a 194 px; il cerchio disegnato va da 196 a 244. Con un pollice di circa 28 px (misura non verificata) la zona utile è circa 167-221. Fuori da lì il trascinamento non fa nulla.
- **Correzione:** pollice alto quanto il riquadro: `.plot input{-webkit-appearance:none;appearance:none;background:none}`, `.plot input::-webkit-slider-runnable-track{height:388px}`, `.plot input::-webkit-slider-thumb{-webkit-appearance:none;width:64px;height:388px}`, `.plot input::-moz-range-thumb{width:64px;height:388px;border:0}`. Da provare su un iPhone.

## BASSO

- **B1. Singolare e plurale.** `index.html:129-130`: con 2-4 h si legge "4 full run", "3 full run"; da 20 h "1 full runs". Correzione: in `setDay` scrivere `run`/`runs` secondo il numero.
- **B2. Totale di sicurezza che cresce senza fine.** `js/page.js:194-201`: 1.15 GB diventa 2.66 GB dopo 20 s, sotto "During a run". Con la scheda nascosta (rAF fermato, simulato) le righe passano da 5 a 16 e al ritorno il totale salta da 1.39 a 2.37 GB. Correzione: azzerare `sum` quando `k % FLOW.length === 0`; in `step` uscire se `document.hidden`.
- **B3. La demo annulla la scelta dell'utente.** `js/page.js:114-122`: linea spostata a 60 prima dell'avvio, poi l'animazione la riporta a 50. Correzione: `let touched=false`, messo a `true` nell'evento `input`; non creare `sway` se `touched`.
- **B4. `aria-live` durante l'animazione.** `index.html:128`, `js/page.js:69`: 998 modifiche in circa 11 s (con 10 clic su Replay). Correzione: scrivere solo se il valore cambia e mettere `aria-live="off"` mentre gira `playDay`.
- **B5. Risultato visibile, poi azzerato.** `js/page.js:85,211-218`: la giornata mostra "4", poi 120 px più giù torna a "0" e riparte; la settimana usa lo stesso schema. Correzione: preparare lo stato iniziale prima che la sezione entri, con un osservatore senza margine.
- **B6. Contatore dei cicli legato allo schermo.** `js/track.js:53`: +137 per fotogramma, cioè 8,2 kHz a 60 Hz e 16,4 kHz a 120 Hz. Correzione: calcolarlo dal tempo trascorso.
- **B7. Ora tagliata su telefono.** `css/site.css:119`: a 390 px l'etichetta alle 10:10 parte da -1,7 px, prima esce dallo schermo. Correzione: sotto 900 px metterla a destra della linea finché `--at` è sotto 0,2.
- **B8. Senza gsap "Replay the day" è visibile e non fa nulla.** `js/page.js:76,83`. Correzione: `if (!motion) $('again').hidden = true` e `.again[hidden]{display:none}`.
- **B9. Menu aperto e poi finestra allargata.** `js/page.js:14-18`: `nav.open` e `aria-expanded=true` restano; su sezione scura la barra resta bianca. Correzione: `matchMedia('(min-width:901px)').addEventListener('change', e => e.matches && setMenu(false))`.
- **B10. Movimento ridotto: il 3D si ridisegna anche fuori schermo.** `js/track.js:72`: 40 disegni in 20 scorrimenti dalla sezione prezzi. Correzione: aggiornare `on` con l'osservatore anche in questo caso e uscire se `!on`.
- **B11. Animazioni continue senza pausa.** Finestra di debug, CI, registro, wafer, chip: il criterio WCAG 2.2.2 chiede un modo per fermarle oltre 5 s. Oggi c'è solo l'impostazione di sistema. Correzione: un pulsante di pausa nel footer.
- **B12. Testo interno nel sorgente.** `index.html:7`: "Home page proposal for Fenvix". Correzione: togliere il meta prima di pubblicare.

## Controllato e a posto
- **Forma d'onda:** rifatta con PicoRV32 e `testbench_ez.v` in Icarus Verilog: 48 cicli su 48 uguali sui 5 segnali. Protocollo valid/ready corretto.
- **Conti:** giornata corretta da 2 a 24 h; tempi CI a 4x esatti; registro 1177 MB = 1.15 GB; 31 ore su 168 senza sovrapposizioni.
- **Robustezza:** WebGL assente e three.js che non si carica: resta l'immagine. Senza gsap la pagina funziona. Dieci Replay di fila: stato finale giusto. Nessun ciclo di disegno fuori schermo con le animazioni normali.
- **Accessibilità e misure:** contrasto dei testi misurati da 5,0 in su; Esc chiude il menu e riporta il fuoco; nessuno scorrimento orizzontale da 320 a 2560 px.

## Non verificato
- "Marketplace rules bar sellers from reaching their customers' instances" (`index.html:192`): la documentazione AWS non è raggiungibile da qui. Da controllare prima di pubblicare.
- Nelle catture su telefono il bordo basso del chip è tagliato di netto a 68 px dal fondo. Il disegno nel canvas è intero e il taglio sparisce togliendo la barra: può essere un difetto del browser con grafica software. Guardarlo su un telefono vero.

## Verdetto
**NON PULITO:** 0 CRITICO, 2 ALTO, 9 MEDIO, 12 BASSO.
