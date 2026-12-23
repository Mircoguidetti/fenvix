# 13 · Review del passaggio a 5x, secondo giro (23/12/2026)

**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 0. I tre rilievi del primo giro sono corretti e le correzioni non hanno
rotto altro nelle prove qui sotto.
Skill: gstack `review`, solo rapporto. Applicate la checklist e le liste cross-cutting, testing, maintainability,
simplification, performance e design. Non pertinenti: security, api-contract, data-migration, state-machines. Gate edits: none
(`gstack-gate-diff`: 0 test o CI toccati). Nessun altro agente lanciato: il revisore esterno è un passo separato.

## I rilievi del primo giro
- **12, n. 1 (MEDIO, blocchi Fenvix vuoti a 6-7 h): corretto.** 131 larghezze da 320 a 1920 px per 23 durate: da 4 h in su ogni
  prova Fenvix finita mostra il tempo, la spunta o tutti e due. A 1280 px e 6 h si legge "1 h 12 min" in tutti e 6 i blocchi.
- **12, n. 2 (BASSO, spunta tagliata su telefono): corretto.** Stesse prove: zero spunte tagliate. A 320 px, 4 e 5 h, la spunta
  è intera e al centro.
- **12b (BASSO, nomi dei test sopra i tempi a 320 px): corretto.** Spazio minimo fra le colonne: 12 px da 320 a 340 px, 15 px a
  341, 24 px da 360. Uguale durante l'animazione (320, 340 e 341 px).

## Prove fatte (Chromium, `js/track.js` bloccato)
- **Blocchi, 131 larghezze per 23 durate:** zero testi tagliati, zero sovrapposti alla spunta, zero scorrimento laterale. La
  stessa prova sulla versione prima del 5x (HEAD) trova testi tagliati e sovrapposti da 6 a 13 h: ora non ci sono più.
- **Animazione della giornata, tutte le ore 2-24 a 320, 820 e 1440 px:** 69 giri interi, 6.654 letture. I contatori seguono
  l'ora mostrata e il conto finale è uguale a quello rifatto a parte; etichetta dell'ora sempre dentro lo schermo.
- **Cursore mosso durante l'animazione,** 22 ore a 320, 768 e 1280 px: 66 volte su 66 si ferma e mostra subito i valori giusti.
- **Animazione della CI:** finisce con 1h 34m, 1h 02m, 40m e "All checks have passed".
- **Senza il font di Google** (carattere di riserva): blocchi Fenvix a posto; nella tabella CI restano 7 px a 320 px.
- **Resti di 4x:** nessuno in `index.html`, `js/`, `css/`; nel README solo la frase che dice che è stato sostituito.
- Nessun errore JavaScript nelle prove.

## Visto, ma non è di questa modifica (nessun voto)
- A 2 e 3 h i blocchi Fenvix sono senza testo e senza spunta: scelta del codice (sotto l'8% della giornata), come prima.
- Se il font di Google non si carica, fra 901 e 920 px il "Still running" di Verilator a 8 h è tagliato sul bordo destro. Le
  righe dei blocchi Verilator non cambiano in questo passaggio.

Non provati: Safari, Firefox e telefoni veri (qui c'è solo Chromium).
