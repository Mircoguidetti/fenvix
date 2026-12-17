# plan-eng-review sulle correzioni del giro 1 (17/12/2026)

Skill: gstack `plan-eng-review` 1.111.7.0, bersaglio C (diff delle correzioni su `PIANO-v4.md` e
`lab/rtl-fpga/ordine-uvm/`). Revisore esterno giro 1 (altra istanza di Claude, solo file e domanda): **PULITO**,
0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO. Tutti accettati, con la prova del revisore riletta:

| # | Voto | Rilievo | Correzione |
|---|---|---|---|
| 1 | MEDIO | U5 prendeva le prove per ogni caso di G3 (K2, 6-10 h in STIMA.md §3 r. 167) senza ore | riga nuova U5b 6-10 h; `margine.py`/`.awk` rifatti (stesso risultato): 71-115 h con la parte 1, 8,9-14,4 g; caso alto oltre il margine di 0,9 g, con il rimedio (9-18 h nella 5b) 12,1 g, restano 1,4 g; totale fase 75-125 h |
| 2 | MEDIO | "cioè il cliente del piano" falso: §2 dice "usano Verilator", nel gruppo N solo Fractile (REVISIONE §3.3) | frase cambiata: gruppo vicino al cliente della sezione 2, non uguale |
| 3 | BASSO | U0 dipende solo dal guscio a mano di G0, non da G0-G4 | riga della tabella 3 divisa: U0 da G0, U3-U5b da G1-G4 |
| 4 | BASSO | "non dopo la fase 6" non era scritto nel piano vecchio | ora: "non in una fase 5b facoltativa dopo i numeri della fase 4" |

Reality rows: numbers rifatti (sopra); already-done: `git fetch` + log, nessun commit nuovo di altri sul piano.
Esito skill: 0 CRITICO, 0 ALTO. Le correzioni vanno a un revisore nuovo (giro 2).
