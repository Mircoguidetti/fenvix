# 12 · Review del passaggio da 4x a 5x (23/12/2026)

**Verdetto: NON PULITO.** Critici 0, alti 0, medi 1, bassi 1. Numeri, testi e animazioni a 5x sono giusti; il difetto è nella
regola `@container` nuova.
Skill: gstack `review`, solo rapporto. Applicate la checklist e le liste: cross-cutting, testing, maintainability,
simplification, performance. Non pertinenti: security, api-contract, data-migration, state-machines, targeted. Gate edits: none
(nessun test o CI toccato). Nessun altro agente lanciato, come richiesto: il revisore esterno è un passo separato.

## Rilievi
**1. MEDIO · `css/site.css:122` · con 6 h (e in parte 7 h) i blocchi Fenvix restano vuoti.**
Sotto 104 px di spazio interno la regola toglie la spunta per lasciare posto al tempo. Ma sotto il 15% della giornata
`js/page.js` (riga 50) non scrive nessun tempo: spariscono tutti e due.
- Prova: cursore a 6 h, 1280 px: blocco di 118 px, testo vuoto, spunta `display:none`, in tutti e 6 i blocchi. Prima della
  modifica si leggeva "1 h 30 min" con la spunta.
- Dove: 6 h da circa 1160 a 1920 px; 7 h da 820 a 900 e da 1024 a 1200 px. A 5 h la spunta c'è, a 6 h no, a 8 h torna.
- Correzione: la spunta si toglie solo se c'è un testo. Nella riga 122, nei due `@container`, `.f .i` diventa
  `.f>span:not(:empty)+.i`.

**2. BASSO · `css/site.css:121-122` e `:264` · su telefono la spunta è tagliata nei blocchi stretti.**
Il testo vuoto occupa comunque lo spazio di 8 px e spinge la spunta oltre il bordo destro.
- Prova: 320 px e 5 h: blocco di 28 px, la spunta finisce oltre 32 px. Succede a 4 h fino a circa 470 px, a 5 h fino a circa
  390 px, a 6 h a 320 px. C'era già a 4x, ma in meno casi: a 5x i blocchi sono più stretti.
- Correzione: aggiungere `.blk>span:empty{display:none}` prima della riga 122 e, dopo `.blk{padding:8px 9px}` (riga 264),
  `.blk.f:has(>span:empty){padding-inline:0;justify-content:center}`.

Le due correzioni insieme le ho provate solo nel browser, senza toccare i file: 86 larghezze da 320 a 1920 px per 23 durate,
zero blocchi vuoti fra quelli che devono avere la spunta, zero spunte tagliate, zero testi sovrapposti.

## Controllato, a posto
- **Resti di 4x:** nessuno in testi, meta, aria-label, valori iniziali, `js/`, `css/`. Nel README "4x" c'è solo nella frase che
  dice che è stato sostituito. I rapporti vecchi in `gstack/` parlano di 4x perché sono storia.
- **Giornata, 2-24 h:** conto rifatto a parte (durata x 12 minuti, più 30 di correzione). Primo risultato e numero di corse
  uguali alla pagina in 23 casi su 23. A 8 h: 10:36 e 5 corse, l'ultima finisce alle 19:00 precise.
- **CI:** 472, 312 e 200 minuti diviso 5 = 94,4, 62,4 e 40: 1h 34m, 1h 02m, 40m (minuti interi, senza arrotondare in su).
- **Animazione della CI:** cerchi e tempi arrivano insieme. L'ultimo a 7,7 s, "All checks have passed" a 7,8 s.
- **Animazione della giornata:** alla fine 5 e 1, come nell'HTML. A 8 h tempo o spunta si leggono sempre; nessun errore JS.

A 2 e 3 h i blocchi sono senza testo e senza spunta per scelta del codice (sotto l'8%), come prima: non è un rilievo.
Non provati: Safari, Firefox e telefoni veri (qui c'è solo Chromium).
