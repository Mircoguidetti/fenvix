# Sintesi di prova, giro 15: gstack `plan-eng-review` e `review` completa (23/12/2026)

**Esito: PULITO tutte e due** (`plan-eng-review` 0/0/2/1, `review` 0/0/0/2). Una istanza di Claude nuova, solo sulle correzioni del giro 14 (`24589f3f`). Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le sequenze della tabella; 28 guasti in `regola.py`; `prova_rapporti.py`.
- NON verificato: Yosys, Vivado, AWS; alcune sezioni lunghe delle skill lette solo in parte.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | la tabella vale "a ogni sintesi", anche per quella di lr10, dove `CONFRONTO-D4.md` §5 punto 4 dice altro (266 core, poi decide Mirco) | vale solo per la prova a 64 core, scritto in piano, `LEGGIMI.md` e programma |
| M2 | manca la corsa finita senza numeri | riga "SENZA NUMERI", e un'ultima riga per ogni caso non previsto: niente soldi e niente cambio di strada senza una decisione |
| B1 | costo del piano B in `PIANO-v4.md` r. 480 senza l'eccezione | non corretto: la riga non è fra quelle di questo lavoro; il numero giusto è in `CONFRONTO-D4.md` |
| B2, B3 | argomento `2`, `host` = `?`, intestazione ed eccezione non provati | provati; `?` ora vuol dire "non è fra i più lenti", come in `rapporti.tcl` |
