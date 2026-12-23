# Revisione esterna, secondo giro: home-v3-opus

Prove in Chromium (WebGL via software). Script `r2a.cjs`-`r2e.cjs` e immagini `r2_*.png` in `/tmp/rev2`.
Le correzioni di M1, M2, M3, B1 e B2 sono in `/tmp/rev2/correzioni.patch` (`patch -p1` dentro `home-v3-opus/`), provate servendo i file modificati al browser.
Safari, Firefox e telefoni veri: non provati.

## MEDIO

### M1. Con "Pause motion" attivo, CI e settimana restano vuote e si contraddicono (nuovo, causato dalla pausa)
- **Dove:** `js/page.js:14-18`, `156-168`, `239-246`.
- **Prova:** pausa premuta prima di arrivare alle sezioni, poi scorrimento. CI: le due righe `-`/`+` sono invisibili (`clip-path: inset(0 100% 0 0)`), Fenvix segna `0m 0m 0m`, ma in basso c'è "All checks have passed" (`r2_ci_paused.png`). Settimana: "31 of 168 hours billed" con zero barre blu (`r2_week_paused.png`). Restano così finché non si toglie la pausa.
- **Causa:** la timeline CI nasce già sullo stato iniziale; la settimana toglie le barre e poi il suo tween non parte.
- **Correzione (provata):** dopo riga 167 `tl.progress(1); let seen = false;`; riga 168 `onView(run, v => { if (!v) tl.pause(); else if (!seen && !clock.off) { seen = true; tl.restart(); } else tl.play(); }, { threshold: .35 });`; riga 240 `if (!v || clock.off) return; io.disconnect();`; riga 103 `if (v && !clock.off)`.
- **Dopo la correzione, in pausa:** righe visibili, 1h 58m / 1h 18m / 50m, 31 barre. Tolta la pausa, la CI riparte.

### M2. Contesto WebGL perso: le etichette tornano ancora sull'immagine ferma (M5 del primo giro, risolto a metà)
- **Dove:** `js/track.js:56`, `64`, `75`, `80-84`.
- **Prova:** perso il contesto, scorrimento fino ai prezzi e ritorno, senza ripristino: `stage` senza `on`, `tags show`. "64 RISC-V cores" indica un blocco grigio e "Memory controller" il vuoto (`r2_lost.png`). L'osservatore di riga 75 rimette `on = true`. Se il contesto torna, la scena si ridisegna bene.
- **Effetto collaterale:** riga 83 mette `on = true` anche se la scena è fuori schermo: 182 disegni in 1,5 s dalla sezione prezzi.
- **Correzione (provata):** `lost = false` a riga 14; riga 56 `if (!on || lost) return;`; riga 64 `if (lost) return;`; su `webglcontextlost` `lost = true` al posto di `on = false`; su `webglcontextrestored` `lost = false` e poi `if (on && !raf) raf = requestAnimationFrame(loop)`, senza forzare `on`.

### M3. Menu mobile da tastiera: uscendo dal fondo, il fuoco finisce sotto il menu aperto (M7 del primo giro, risolto a metà)
- **Dove:** `js/page.js:30`, `40`.
- **Prova:** a 800 px l'ingresso ora è giusto (Speed ... Docs, Get started, pulsante). I tre Tab successivi vanno su "Get started" e "See how it works" della hero e sul cursore delle ore, tutti coperti (`elementFromPoint`), con `nav.open` ancora attivo (`r2_menu_focus.png`).
- **Correzione (provata, il menu si chiude):** prima di riga 40, `nav.addEventListener('focusout', e => { if (e.relatedTarget && !nav.contains(e.relatedTarget)) setMenu(false); });`

## BASSO

- **B1. Scorrere la pagina col dito sposta la linea della forma d'onda** (nuovo). `js/page.js:137-139`. Scorrimento verticale di 180 px partito da x=330: la linea salta da 50 a 84,5. Sul cursore delle ore lo stesso caso è a posto (resta 8). Dal codice: il rilascio di un secondo dito ferma anche il trascinamento del primo. Correzione (provata): salvare `was = wipe.value` al `pointerdown`; in `pointerup`/`pointercancel` uscire se `e.pointerId !== drag`; su `pointercancel` rimettere `was`.
- **B2. "Replay the day" non fa nulla durante la pausa.** `js/page.js:89-101`. Dopo 0,7 s la linea è ancora a 19:00. Correzione (provata): `$('again').addEventListener('click', () => { if (clock.off) $('pause').click(); playDay(); });`
- **B3. Etichette sovrapposte fra 601 e 900 px.** `css/site.css:267`. "Memory controller" copre "PCIe": 22x9 px a 620x900, 10x5 a 768x1024, 41x14 a 900x700 (`r2_to800.png`). A 820x1180 e 1024x768 no. Correzione (non provata): spostare `.tags .xs{display:none}` nel blocco `max-width:900px`.
- **B4. Pulsante di pausa annunciato al contrario.** `js/page.js:17`, `index.html:243`. Cambiano insieme il testo e `aria-pressed`: in pausa risulta "Resume motion, premuto" (dal codice, non provato con un lettore di schermo). Correzione: togliere `aria-pressed` da entrambi i punti.

## Primo giro: esito

| Punto | Esito |
|---|---|
| A1 numeri sopra il testo | Risolto: 18 px di spazio da 901 a 2560 px con 2, 8 e 24 h |
| A2 traccia di Verilator | Risolto: la didascalia lo dice |
| M1, M2 YAML e JUnit | Risolti nel testo |
| M3 esadecimali tagliati | Risolto nel codice: `+` davanti al valore |
| M4 Indietro | Risolto: cursori, testo e linea tornano insieme ai valori iniziali |
| M5 WebGL perso | A metà: vedi M2 |
| M6 menu con tocco | Risolto: resta aperto, il secondo tocco lo chiude |
| M7 menu da tastiera | A metà: vedi M3 |
| M8 etichetta sotto la barra | Risolto: a 390x664 è a 96 px, barra alta 68 |
| M9 cerchio su iPhone | Risolto per costruzione: trascina tutto il riquadro; in Chromium funziona anche nella metà bassa. Safari non provato |
| B1, B2, B3, B4, B6, B7, B10 | Risolti, letti nel codice |
| B5 stato iniziale | Migliorato: margini ridotti a 8% e 4%, letto nel codice |
| B8 senza gsap | Risolto: Replay e pausa nascosti, 31 barre presenti |
| B9 finestra allargata | Risolto: il menu si chiude |
| B11 pausa | Aggiunta; i suoi difetti sono M1, B2 e B4 |
| B12 testo interno | Risolto nel testo |

## Provato e a posto
- Senza WebGL resta l'immagine, senza etichette. Senza gsap nessun errore.
- Movimento ridotto: CI e settimana complete, etichette al posto giusto.
- Passaggio 1100 -> 800 px: scena ed etichette si riallineano. Ritorno a 1100 non controllato a occhio.
- Menu desktop con mouse, tastiera (Invio, Spazio, Esc con ritorno del fuoco) e tocco.
- Pausa: registro e finestra di debug si fermano davvero.
- Frase sul Marketplace: coerente con `COME-VENDERE.md:98`.

## Verdetto
**NON PULITO:** 0 CRITICO, 0 ALTO, 3 MEDIO, 4 BASSO. Con la patch i tre MEDIO non si ripresentano nelle prove.
