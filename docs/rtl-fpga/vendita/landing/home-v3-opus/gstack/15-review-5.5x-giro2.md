# 15 · Review del passaggio a 5.5x, giro 2 (23/12/2026)
**Verdetto: PULITO.** Critici 0, alti 0, medi 0, bassi 1 (solo con testo ingrandito dal 150% in su).
Skill: gstack `review`, solo rapporto: checklist, cross-cutting, testing, maintainability, simplification, performance, design. Non
pertinenti: security, api-contract, data-migration, state-machines. `gstack-gate-diff`: 0. Il revisore esterno è un passo separato.
## Rilievo
**1. BASSO · `css/site.css:122` · testo ingrandito: "Still running" nella riga Verilator è ancora tagliato.** I puntini valgono solo
per `.f>span` (blocchi blu); il blocco grigio che arriva a fine giornata è rimasto fuori.
- Prova: 390 px al 200%, 6 h: si legge "Still runni", 29 px fuori. Anche 360 px dal 150% (4 px), 320 dal 175%, 1280 dal 175% con 8 h
  (10 px). Fino al 130%: zero. A 1280 c'era già prima (HEAD); sui telefoni a 6 h prima la scritta era nascosta.
- Correzione: aggiungere `.cut>span{min-width:0;overflow:hidden;text-overflow:ellipsis}`. Provata in 8 casi: zero tagli; al 100%
  posizioni identiche in 5 larghezze. Non usare `.blk>span`: metterebbe i puntini anche a "2 h".
## Rilievi di 14 e 14b
- **14 n. 1 (salto della tabella CI): corretto.** Animazione vera, ogni fotogramma, 13 casi (320-1920 px, 100-200%), con e senza Google
  Fonts: altezza della tabella e colonne ferme. Resta solo la riga "All checks have passed" (36-48 px), lasciata apposta.
- **14 n. 2 (4 h vuote): corretto.** Spunta visibile e intera da 320 a 1920 px.
- **14 n. 3 e 14b n. 1 (tempo tagliato o sotto la spunta): corretti** nei blocchi blu: puntini, zero sovrapposti in 30 casi fino al 200%.
- **14b n. 2 ("2 h" attaccato alla spunta): corretto** al 100% (almeno 4 px di spazio). Dal 150% a 320-360 px si toccano ancora
  (1-9 px, si legge): a 320 px erano 9-17 a HEAD, a 360 px uguale. Nessun voto.
## I quattro cambi non rompono altro
- **401 larghezze (320-1920, ogni 4 px) per 23 ore, 60.150 blocchi al 100%:** zero tagli, sovrapposti, vuoti, puntini, scorrimento laterale.
- **Conti rifatti a parte, 2-24 h:** 23 su 23 giusti. CI: 1h 26m, 57m, 36m.
- **Animazione della giornata, 36 casi** (2, 4, 8, 24 h; 320-1920 px; 390 fino al 200%): sotto non si sposta niente, numeri e plurali
  d'accordo, valori finali giusti; freccia premuta a metà: giusta. Nessun errore JavaScript. Senza JavaScript la frase c'è.
- **`min-width:6.2ch`:** solo a 320 px al 200% nome e tempo si coprono di 17-25 px (a riposo 17; 11 senza, 87 a HEAD): caso estremo già noto, nessun voto.
Solo Chromium, 3D spento tranne in `day.cjs`; testo ingrandito simulato. Safari, Firefox e telefoni veri non provati. Prove in `/tmp/rev15a`.
