# Confronto D4 e ISA 4.1, giro 5: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 1 medio, 3 bassi. Un'altra istanza di Claude, con solo i file e la domanda, su `3a6ed493`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutte le tabelle rifatte da zero; fonti aperte; caricatore rifatto con lr10; nessun errore nel contratto.
- NON verificato: misure RTL non rifatte; clock, area, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il controllo dell'obiettivo guarda 320 core, ma a 266 il margine è più basso (150 MHz: 1,05 contro 0,93) | la regola guarda tutti e due; BRAM prudenti (1.680) in §5 |
| B1 | "0,83-0,94" vale a VCPL uguale | scritto |
| B2 | senza A2, B e v4 confrontate in condizioni diverse | condizioni scritte |
| B3 | due cicli in volo senza una stima per il core | 4 giorni, più 7 di compilatore |
