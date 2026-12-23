# Confronto D4, giro 12: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 4 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `64`), su `b296a5fd`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, R e margini con un programma suo, giorni, soldi, BRAM e LUT, procedura di §6 con circa 20 terne di numeri, 17 misure di scambio sull'RTL.
- NON verificato: VCPL (letti), i conti con 3 e 4 copie, area e clock, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | la sintesi del passo 2 prova un banco della rete da 256, ma 8 programmi su 8 ne vogliono di più e la regola li conta solo con 512; core, caricatore e modello hanno 256 fisso; 512 è misurato solo come area | il banco si decide prima della sintesi, con i programmi del passo 3; 1 giorno in §4, solo se serve; "il clock no" scritto in §2 |
| M2 | sparito l'ordine a0, il peggiore (+15 % a 80 core con il rimedio di prima; con quei valori R 0,940) | compilato e provato a 80 e 96 core: +2,2 e +2,4 %; conti su sei programmi |
| B1 | il passo 3 non dice quante righe aperte dare a `scambio_vero.py` (con 1 invece di 3 lo scambio è più corto in 15 casi su 16, R si sposta fino a 0,02) | scritto: 3 |
| B2 | "stessa scelta" ambiguo quando a 80 core servono due cicli in volo e a 96 no | conta la strada; per lr10 valgono i casi a 80 core; i 14 giorni li decide Mirco |
| B3 | 1,22-1,24 invece di 1,22-1,23 | tabella rifatta |
| B4 | 2.400-2.900 cicli per A: sono 2.528-2.911 | rifatto |
