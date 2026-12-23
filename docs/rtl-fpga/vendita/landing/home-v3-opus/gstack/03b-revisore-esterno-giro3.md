# Revisione esterna, terzo giro: home-v3-opus

Prove in Chromium (WebGL via software, tocco simulato). Script `r3a.cjs`-`r3f.cjs` e immagini `r3_*.png` in `/tmp/rev2`.
Safari, Firefox e telefoni veri: non provati.

## Verdetto
**PULITO:** 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO. I tre MEDIO del secondo giro sono risolti.

## BASSO

### B1. CI: "All checks have passed" mentre i test ripartono da 0m (causato dalla correzione di M1)
- **Dove:** `js/page.js:159`, `168-170`.
- **Quando:** pausa premuta prima di vedere la CI, poi movimento riattivato con la CI già sullo schermo. Con i pulsanti della pagina succede solo su schermi molto alti: provato a 1080x1920 (monitor in verticale) con "Replay the day". A 2560x1440, con "Replay the day" in alto sullo schermo, la CI era visibile solo per l'8% e il difetto non è comparso.
- **Prova:** dopo il clic la scritta in basso resta "All checks have passed" con tempi `0m/0m/0m`, poi `1h 03m/1h 03m/50m` (`r3_ci_replay.png`). Dura un solo giro, circa 8 s; dal secondo è giusta.
- **Causa:** `tl.play()` chiamato mentre GSAP è in pausa. Alla ripresa la timeline salta da 8,10 s a 0,59 s all'indietro, e la `call` che scrive "3 checks running" non scatta.
- **Correzione (provata, il testo segue sempre i tempi):**
  - riga 157: `const tl = gsap.timeline({ paused: true, repeat: -1, repeatDelay: 4.5, onUpdate: () => foot.textContent = tl.time() < 7.8 ? '3 checks running' : 'All checks have passed' });`
  - riga 159: `.call(() => t2.forEach(e => e.textContent = dur(0)))`
  - riga 168: `tl.to(footI, { opacity: 1, duration: .3 }, 7.8);`

### B2. Menu Product su desktop: un clic sul bordo interno del pannello lo chiude (c'era già)
- **Dove:** `js/page.js:41`.
- **Prova:** a 1200 px, clic su "Product" e poi a 3 px dall'angolo del pannello: si chiude con il mouse ancora sopra. Il bordo è di 8 px; i link funzionano.
- **Causa:** il clic su un punto senza link dà `relatedTarget` nullo, trattato come un'uscita.
- **Correzione (non provata):** `dd.addEventListener('focusout', e => { if (e.relatedTarget && !dd.contains(e.relatedTarget)) setDD(false); });` Il clic fuori è già gestito a riga 39.

### B3. README: "Tutto quello che serve è in questa cartella" non è esatto
- **Dove:** `README.md:4`, contro `index.html:13-15`.
- **Prova:** Archivo e JetBrains Mono arrivano da Google Fonts. Senza rete la pagina usa i caratteri di sistema.
- **Correzione:** "Tutto quello che serve è in questa cartella, tranne i caratteri (Archivo e JetBrains Mono), che arrivano da Google Fonts; non c'è nessun passo di build."

## Secondo giro: esito

| Punto | Esito |
|---|---|
| M1 pausa, CI e settimana vuote | Risolto: in pausa righe visibili, 1h 58m / 1h 18m / 50m, 31 barre su 31. Resta il caso raro B1 |
| M2 contesto WebGL perso | Risolto: perso fuori schermo e poi rientro, immagine ferma e nessuna etichetta |
| M3 menu mobile da tastiera | Risolto: uscendo dal fondo il menu si chiude |
| B1 linea della forma d'onda | Risolto: scorrimento verticale di 180 px, la linea resta a 50 |
| B2 "Replay the day" in pausa | Risolto: toglie la pausa e riparte (letto nel codice; la ripresa si vede nella CI) |
| B3 etichette fra 601 e 900 px | Risolto: nessuna sovrapposizione a 620x900, 768x1024 e 900x700 |
| B4 `aria-pressed` | Risolto: tolto da entrambi i punti |

## Provato e a posto
- **CI senza pausa:** la prima partenza e la ripetizione hanno testo, tempi e cerchi giusti. Uscita e rientro durante l'attesa: riprende da dove era.
- **CI con pausa a metà:** ferma per 4 s, poi riprende dallo stesso punto (3,48 -> 3,53 s). Pausa, ripresa fuori vista e rientro: riparte da capo, testo giusto.
- **Wafer e finestra di debug in pausa:** uscita e rientro lasciano lo stesso disegno; il wafer riprende da lì.
- **WebGL:** ripristino sullo schermo, la scena torna (`r3_restored.png`). Ripristino fuori schermo: 0 disegni finché non si rientra, poi la scena riparte.
- **Menu mobile:** con il mouse, il clic nello spazio vuoto non lo chiude, il pulsante e i link sì. Con il tocco, apre, chiude, si chiude toccando fuori e i link portano alla sezione.
- **Forma d'onda e ore col dito:** il trascinamento orizzontale funziona (50 -> 82); lo scorrimento verticale sulle ore lascia 8 h.
- **README:** versioni di three.js (0.170.0) e GSAP (3.12.5), 576 celle, 48 cicli della traccia (430-477), 09:00-19:00 con 30 minuti e i quattro tempi a 4x coincidono con il codice. Non ho rifatto la misura con Verilator né confrontato `vendor/` con npm.
- **Senza JavaScript:** letto nel CSS, non riprovato nel browser.
