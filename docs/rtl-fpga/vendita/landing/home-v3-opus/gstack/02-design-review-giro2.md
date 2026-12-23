# Revisione design, secondo giro: home v3 Opus 5.6 (23/12/2026)

Solo controllo, nessun file della pagina toccato. Prove in `/tmp/rev1/r2`. Chromium con grafica software; telefono simulato. Safari, Firefox e telefoni veri non verificati.

## 1. Problemi del primo giro
| # | Stato | Prova |
|---|---|---|
| ALTO 1, numeri sul testo | **Risolto** | distacco 18 px fra cifra e frase a 1440 e 1024 con 2, 8, 12, 24 h; sotto 900 px la frase sta sotto (`m-sp.png`, `m-spm.png`) |
| MEDIO 2, frasi sbagliate | **Risolto** | 2 h "4 full runs", 24 h "0 full runs" e "1 full run in the same day with Fenvix" senza "with a fix" |
| MEDIO 3, strisciata sulle ore | **Risolto** | verticale da x=300 e x=60: resta 8 h; orizzontale: 8 → 16 |
| MEDIO 4, testo sulle schede 3D | **Risolto** | atti 0-4 a 1440 e 1024, mouse al bordo sinistro, anche 12% più in basso: nessuna riga di testo a meno di 16 px dal disegno (`m-3d.png`, `m-3dt.png`). 1180 non rimisurato |
| MEDIO 5, valori tagliati | **Risolto** | i tagli hanno il segno: `+f06f`, `+0113`; gli altri sono interi |
| 6 spunta tagliata | Risolto | con 2 h i blocchi stretti non hanno spunta |
| 7 blocco grigio vuoto | Risolto | "Still running" a 1440 e 1024; sul telefono il blocco stretto è senza testo per scelta (`.slim`) |
| 8 letture ripetute | Risolto | nessun `aria-live`; il riassunto è in `aria-valuetext` |
| 9 secondo clic su Copy | Risolto | 0,9 s dopo il secondo clic c'è ancora "Copied" |
| 10 Copy cambia larghezza | Risolto | 118 px prima e dopo |
| 11 tocco fuori dal menu | Risolto | menu chiuso a 390 e 360, senza spostare la pagina |
| 12 `aria-valuetext` | Risolto | "2 hours. In a working day: Verilator 4, Fenvix 10" |
| 13 maniglia tagliata | Risolto | cerchio intero ai due estremi (`w0.png`, `w100.png`) |
| 14 senza JavaScript | **In parte** | niente più riquadri vuoti; resta il BASSO 5 |
| 15 salto dell'immagine | Risolto | a occhio il chip fermo e quello 3D sono nello stesso punto a 390 |
| 16 "Replay the day" | Risolto | su una riga sua a tutte le larghezze provate |

## 2. Problemi nuovi

### MEDIO 1. "Pause motion" lascia grafici vuoti o sbagliati
- **Dove:** `js/page.js:239-245` (settimana), `:156-168` (CI), `:88-94`, `:101` e `:103` (giornata). Il pulsante è `js/page.js:14-18`.
- **Come si ripete:** a 1440 andare in fondo con un salto (tasto Fine, o un link che salta le sezioni), premere "Pause motion", risalire.
- **Prova (`m-pa.png`, `pf-week.png`, `pf-run.png`, `pf-day.png`):**
  - settimana: "31 of 168 hours billed" ma **0 barre blu su 168**;
  - CI: "All checks have passed" ma cerchi vuoti, tempi "0m, 0m, 0m" e le due righe che cambiano sono invisibili, sotto il titolo "One line of your pipeline changes";
  - giornata: la linea delle 19:00 resta accesa e "Replay the day" non fa nulla.
- Chi ha già visto le sezioni prima di premere trova la settimana completa; la CI si ferma dove era.
- **Correzione (provata nel browser: 31 barre, tempi 1h 58m / 1h 18m / 50m, righe visibili, Replay riparte):**
  - riga 240: `if (!v || clock.off) return; io.disconnect();`
  - riga 168: `onView(run, v => { if (v && clock.off && !tl.time()) tl.time(8.1); v ? tl.play() : tl.pause(); }, { threshold: .35 });`
  - riga 103: `if (v && !clock.off) { io.disconnect(); playDay(); }`
  - riga 101: `$('again').addEventListener('click', () => { if (clock.off) $('pause').click(); playDay(); });`

### BASSO
| # | Dove | Prova | Correzione |
|---|---|---|---|
| 2 | `js/page.js:295` (stessa logica a `:207`) | in pausa, uscendo e tornando sulla sezione finale il wafer si svuota: punti blu da 26101 a 0 (`pw.png`). Per la finestra di debug è letto dal codice | `if (v && !on && !clock.off) t0 = clock.now();` in entrambe. Non provata |
| 3 | `js/page.js:137-139` | telefono: scorrere la pagina passando sulla forma d'onda sposta la linea, da 50% a 84,5% (dito a x=330). Nessun dato cambia, e il trascinamento orizzontale funziona | salvare `wipe.value` su `pointerdown`; su `pointercancel` rimetterlo e chiamare `setWipe`. Provato solo che il valore torna a 50, non la linea |
| 4 | `js/page.js:30` | 800 px, tastiera: dopo l'ultima voce il Tab esce sulla pagina e il menu resta aperto sopra | `nav.addEventListener('focusout', e => { if (e.relatedTarget && !nav.contains(e.relatedTarget)) setMenu(false); })`. Non provata |
| 5 | `css/site.css:278`, `:230` | senza JavaScript: "Drag across" e "Set how long..." parlano di cose nascoste, Copy non fa nulla, sul telefono i link in alto mancano (restano quelli in fondo): `m-nj.png` | aggiungere `#copy` e `#identical` alla lista di riga 278. Non provata |

## 3. Controllato e a posto
- **Storia 3D:** cinque atti a 1440, 1024, 390 e 360. Sul telefono le etichette stanno sotto la barra (la più alta a 79 px, barra 68) e non si toccano fra loro.
- **Giornata:** 2, 8, 12, 24 h alle quattro larghezze; conti e orari giusti.
- **Forma d'onda:** presa da qualsiasi punto, estremi, rilascio, tastiera (Home, frecce, PagSu), anche in pausa.
- **Menu telefono:** apre, chiude, porta alla sezione con il titolo visibile a 89 px.
- **Settimana, sezione finale, piè di pagina:** a posto a 1440, 390 e 360. A 1024 non riguardati.
- **Movimento ridotto (1440 e 390):** tutto completo e fermo, pulsanti "Pause" e "Replay" nascosti.
- Nessun errore in console a 1440, 1024, 390, 360 (solo avvisi del WebGL software). Nessuno scorrimento orizzontale a 390 e 360.

## Verdetto
**NON PULITO:** 0 critici, 0 alti, 1 medio, 4 bassi. Del primo giro, l'alto e i quattro medi sono risolti; fra i bassi resta aperto in parte solo il 14. Il medio nuovo nasce dal pulsante "Pause motion" e ha già una correzione provata.
