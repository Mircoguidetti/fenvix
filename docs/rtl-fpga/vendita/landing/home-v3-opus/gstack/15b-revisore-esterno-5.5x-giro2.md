# Revisore esterno, 5.5x, giro 2 (23/12/2026)

**Verdetto: PULITO.** Zero critici, zero alti, zero medi. Tre rilievi bassi provati, tutti solo con il testo del telefono ingrandito.

## Cosa ho provato (Chromium, `js/track.js` bloccato)
- Conti rifatti a parte per le ore 2-24: durata, primo risultato e prove finite coincidono tutti con la pagina. L'arrotondamento al minuto non cambia mai il numero di prove. 8 h → 1 h 27 min, primo risultato 10:27, 1 prova contro 5.
- CI: 7h 52m → 1h 26m, 5h 12m → 57m, 3h 20m → 36m. "Less than a fifth" è vero (18,0-18,3%). Nessun vecchio "4x" in `index.html` e `page.js`.
- 27 larghezze da 320 a 1920 per tutte le 23 ore, testo normale: nessun testo tagliato o sovrapposto, nessuno scorrimento laterale.
- Animazioni intere: giornata in 6 casi (larghezze 320-1440, ore 2, 6, 8, 24), CI a 320, 390 e 1440. Numeri finali giusti, niente si sposta sotto.
- Tastiera (frecce, Home, Fine, Pag su), "riduci movimento" e senza JavaScript (1 h 27 min): giusti.

## Rilievi (testo ingrandito, simulato con `text-size-adjust` di Chromium)
1. **BASSO, titolo tagliato ai lati** (`css/site.css:266`). Al 150% il titolo occupa da -26 a 386 px su 360 e da -11 a 401 su 390; a 320 succede già al 130%, e al 150% si legge ".5x faste". Al 115%, e al 130% da 360 in su, va bene. Basso perché tocca poche persone e "5.5x faster" si legge intero nella riga sotto; è però il più visibile dei tre, conviene correggerlo.
2. **BASSO, durata troncata nei blocchi blu** (`css/site.css:122-126`: soglie in px che non seguono il testo). Al 150% su 390, a 16 h, si legge "2 h 55 …"; al 130% solo a 320 (24 h) e 360 (21 h). A 8 h non succede.
3. **BASSO, "12" e "10" escono a destra** (`css/site.css:137`). Solo a 2-3 h: a 320 dal 130% (di un soffio) e a 360 al 150%.

**Correzione provata per tutti e tre:** `h1,.score strong,.blk{-webkit-text-size-adjust:100%;text-size-adjust:100%}`. Al 150% su 320, 360, 390 e 430 niente più tagli in tutte le ore. Costo: quei testi non si ingrandiscono più (nei blocchi restano a 13 px).

Non verificato: Safari e Firefox veri e un telefono vero (qui c'è solo Chromium).
