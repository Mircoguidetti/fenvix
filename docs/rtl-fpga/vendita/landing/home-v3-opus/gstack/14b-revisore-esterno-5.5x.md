# Revisore esterno indipendente: home a 5.5x (23/12/2026)

**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 2 (provati). Solo rapporto: nessun file della pagina modificato.
Non ho letto gli altri file di `gstack/`.

## Cosa ho provato (Chromium, script in `/tmp/rev14b`)
- **Numeri rifatti da me**: 480/5.5 = 87 min (1 h 27, primo risultato 10:27); 472 → 1h 26m; 312 → 57m; 200 → 36m.
  "Less than a fifth" (aria della CI) è vero: 18,0-18,3%. Meta, og, menu, titolo, nota, noscript e README dicono 5.5x;
  nessun vecchio 4x o 5x rimasto (nel README il 4x è solo la storia della modifica).
- **Cursore**: tutte le 23 ore (2-24). I conteggi delle corse coincidono con il mio conto separato in 23 larghezze. Orari,
  durate, singolare/plurale, "the next day" e testo per lettori di schermo letti a 1440 px: giusti.
- **Larghezze**: 401 (320-1920, ogni 4 px) x 23 ore: nessuna scritta tagliata, nessuna spunta fuori dal blocco, niente
  che esce dallo schermo in titolo, giornata e CI. Su telefono i blocchi stretti mostrano solo la spunta; il tempo si
  ricava da "First result at".
- **Animazione della giornata** (2, 5, 8, 24 h; 320-1280 px): 6 secondi, i contatori salgono quando il blocco finisce, il
  testo sotto non si sposta, l'etichetta dell'ora resta nello schermo, i valori finali sono giusti.
- **Animazione CI** (320, 375, 1280): 3 → 2 → 1 → "All checks have passed" insieme alle spunte; finisce a 1h 26m / 57m /
  36m e riparte; altezza e colonne ferme.
- **Tastiera** (frecce, Pag su, Inizio, Fine) e mouse: valori giusti, il contorno del cursore si vede. **Riduci movimento**:
  subito i valori finali. **Senza JavaScript**: resta la frase "8 hours ... about 1 h 27 min". **Senza Google Fonts**: il
  titolo sta nello schermo da 320 px. Nessun errore JavaScript.

## Rilievi
1. **BASSO, `css/site.css:120-126`.** Ingrandendo solo il testo (non la pagina) la durata nei blocchi viene coperta o
   tagliata. Prova: a 1280 px con 8 h, al 150% "1 h 27 min" tocca la spunta, al 200% si legge "1 h 27 mi" tagliato e con la
   spunta sopra; fino al 140% è a posto. Il dato resta leggibile in "First result at 10:27". Causa: le soglie dei
   `@container` sono in px. Correzione: soglie in `em` (il contenitore eredita 15 px: 104px → 6.94em, 92px → 6.14em,
   77px → 5.14em), da riprovare su tutte le ore, perché sotto i 600 px la scritta è a 13 px.
2. **BASSO, `css/site.css:120` e `:269`.** Tra 320 e circa 345 px, con il cursore a 2 h, "2 h" nei blocchi Verilator è
   attaccato alla spunta. Prova: a 320 px lo spazio è 10 px, la scritta ne vuole 18. Si legge, non è tagliato.
   Correzione: `@media(max-width:350px){.blk.v{padding-inline:5px}}`.

## Limiti
Il testo ingrandito è simulato cambiando la misura dei caratteri nel CSS, non con l'impostazione del browser. Non ho provato
Firefox e Safari, né la scena 3D (`js/track.js` bloccato, come concesso).
