# Confronto D4, giro 7: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 3 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `ca154262`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti, tabelle, BRAM, piano B; 300 ingressi a caso; la raccomandazione segue dai numeri.
- NON verificato: area, clock, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | non è scritto quale q dare al comando se B e v4 hanno ordini diversi: con gli stessi dati R va da 0,904 a 1,050 | il comando prende l'ultimo invio di B e la distanza della v4, ognuno dal suo ordine |
| M2 | VCPL cambia del 13-16 % solo cambiando l'ordine di partenza (`RISULTATI-A2.md` §1) | tre ordini a 80 e 96 core, confronto a parità di ordine; se le scelte sono diverse decide Mirco |
| M3 | 11 giorni per due cicli in volo senza modello C++, caricatore e host | 14 giorni |
| B1 | le 28 `XRCV` contate due volte | le aggiunge solo il comando |
| B2 | senza A2 anche B può passare (1,03) | scritto |
