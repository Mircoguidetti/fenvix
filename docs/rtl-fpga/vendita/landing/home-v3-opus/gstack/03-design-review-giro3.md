# Revisione design, terzo giro: home v3 Opus 5.6 (23/12/2026)

Solo controllo, nessun file della pagina toccato. Prove in `/tmp/rev1/r3`. Chromium con grafica software; telefono simulato. Safari, Firefox e telefoni veri non verificati.

## 1. Problemi del secondo giro
| # | Stato | Prova |
|---|---|---|
| MEDIO 1, settimana in pausa | **Risolto** | 31 barre blu e "31 of 168" (`p-week.png`) |
| MEDIO 1, CI in pausa | **Risolto** | righe - e + visibili, 1h 58m / 1h 18m / 50m, "All checks have passed" (`p-run.png`) |
| MEDIO 1, giornata in pausa | **Risolto** | 4 giri, giornata completa, nessuna linea accesa; "Replay the day" toglie la pausa e riparte (`p-day.png`) |
| BASSO 2, wafer in pausa | **Risolto** | punti blu 12688 prima e dopo l'uscita; tolta la pausa riprende. Finestra di debug: stessa correzione, letta nel codice (`page.js:209`) |
| BASSO 3, scorrimento sulla forma d'onda | **Risolto** | dito a x=330, su e giù: linea ferma a 50%. In orizzontale va a 38,5% e ci resta dopo un altro scorrimento verticale |
| BASSO 4, Tab fuori dal menu | **Risolto** | 800 px: il menu si chiude quando il fuoco esce, in avanti e all'indietro |
| BASSO 5, senza JavaScript | **Risolto** | "Drag across", "Set how long..." e Copy non ci sono più; a 1440 "Product" si apre col mouse; sul telefono i link restano in fondo (`nj-1440.png`, `nj-390.png`) |

## 2. Problemi nuovi

### MEDIO 1. Fra 1440 e 1680 px il titolo della hero finisce addosso al chip
- **Dove:** `css/site.css:84` (`.stage`, `margin-left:-9vw`), con `:29` e `:75`.
- **Perché:** la colonna del testo si ferma a 560 px, ma il disegno rientra a sinistra sempre di più con la larghezza.
- **Prova:** caricamento pulito a 1536x864. La virgola di "simulation," sta sopra l'angolo della base del chip, a 2 px dal bordo grigio (`f0-1536-fermo.png`). La virgola si legge ancora. Distanza minima fra titolo e parte visibile del disegno, mouse al centro: 1366 = 39 px, 1440 = 16, **1536 = 2**, 1680 = 9, 1920 = 61.
- **Perché MEDIO:** è la prima cosa che si vede, a una larghezza da portatile. A 1440 è solo stretto: per questo i giri prima non l'hanno visto.
- **Correzione (provata nel browser):** alla riga 84 `margin-left:-9vw` diventa `margin-left:max(-9vw,-80px)`. Sotto 900 px non cambia nulla (riga 254).
- **Dopo:** 72, 56, 27, 34, 101 px alle stesse larghezze; almeno 27 anche col mouse a sinistra. Hero e atti 1, 2, 4 guardati a 1536 con la correzione: a posto (`A.png`). Atto 3 non guardato, 901-1365 non misurati con la correzione.

### BASSO 2. Sicurezza: per qualche secondo il totale è più piccolo delle righe che ha sopra
- **Dove:** `js/page.js:224-225`. Quando il giro riparte il totale va a zero, ma le righe del giro prima restano in vista.
- **Prova:** righe 412+96+3+1+184 = 696 MB, totale "0.18 GB"; poi 345 MB e "0.24 GB". 4 letture su 20.
- **Correzione (non provata):** riga 225: `if (k === 0) { sum = 0; for (const r of rows.children) r.style.opacity = .35; }`, così le righe vecchie si vedono spente.

## 3. Giro completo
- **1440x900 e 390x844:** hero, cinque atti, giornata, forma d'onda, CI, debug, sicurezza, prezzi, finale, piè di pagina guardati uno per uno. Nient'altro da MEDIO in su.
- Nessuno scorrimento orizzontale. Nessun errore in console (solo avvisi del WebGL software).

## Verdetto
**NON PULITO:** 0 critici, 0 alti, 1 medio, 1 basso. I problemi del secondo giro sono tutti risolti. Il medio si chiude con una riga di CSS già provata; con quella il verdetto diventa PULITO.
