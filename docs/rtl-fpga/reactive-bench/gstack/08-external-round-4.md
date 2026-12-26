# Revisore esterno nuovo, giro 4: solo le ultime correzioni (26/12/2026)

**Verdetto: pulito.** 0 critici, 0 alti, 1 medio, 1 basso. Diff letto: `bb8d9155..f8de4922`. I rilievi 1, 2, 3 e 5 del rapporto 07 sono corretti, il 4 a metà.

| Voto | Dove | Rilievo, provato | Correzione |
| --- | --- | --- | --- |
| MEDIO | `check_sheet.py` | copriva meno di quanto diceva il foglio: su una copia, "4,4-5,2" cambiato in "8,4-9,2", il tetto 3,9 in 7,9 e 104 in 140 non lo fermavano | dieci pezzi in più. Con quei tre cambi, e 890 in 980, ora si ferma. Il foglio dice "i numeri principali" ed elenca che cosa resta fuori |
| BASSO | `RISULTATI.md` §3 | "i più corti dei primi 3 semi" è vero solo con 306 e 324 core: con 330 core uno fa 2.217 | scritto |
