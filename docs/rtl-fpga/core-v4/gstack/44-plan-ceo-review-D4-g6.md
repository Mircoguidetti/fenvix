# Confronto D4, giro 6: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `fc1c7b24`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti, tabelle, giorni, euro, BRAM; 400 ingressi a caso, sempre una scelta sola, coerente con §6.
- NON verificato: area, clock, q, d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | a 320 core la v4 non ci sta come scritto: il caricatore rifiuta lr10 con 1.024 posti di consegna (1.078 passi) e lo accetta con 2.048; le URAM bastano per 266 core | §5 corretto, sintesi di lr10 a 266 core |
| M2 | quando B vince ma non arriva, manca fra le soluzioni la v4 con due cicli in volo | nella carta e nel comando |
| B1 | 0,95 è 0,949 con q 100 % | scritto |
| B2 | d fra 0 e 1 rifiutata con un messaggio sbagliato | messaggio corretto |
