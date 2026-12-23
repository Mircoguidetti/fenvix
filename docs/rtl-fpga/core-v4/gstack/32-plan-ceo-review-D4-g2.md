# Confronto D4, giro 2: gstack `plan-ceo-review` (22/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 6 MEDI, 3 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata, su `701a377b`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti rieseguiti; tabelle, soglie, giorni, euro, BRAM uguali alle fonti.
- NON verificato: stime in giorni, area e clock veri, stato della sintesi in corso.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 ALTO | la regola "C contro B almeno 1,10" spesso non decide (9 coppie q, d su 40 a cavallo) e guarda il 64 core invece di lr10 | una regola sola: R su lr10 pesante, 320 core, VCPL peggiore, soglia 0,95 |
| M1 | soglia di clock valida solo se B fa 250 MHz | in % del clock del core di oggi, calcolata a 200 e a 250 MHz |
| M2 | margini di lr10 senza la condizione su A2 | tutti e due i casi in §1 |
| M3 | "caso sfavorevole 1,00" ma si arriva a 0,88 | "al massimo", righe VCPL + 10 % e caso peggiore in §3 |
| M4 | "una FPGA sola: non cambia niente" è falso (corsa da sola) | corretto, con le ore che servono al core di oggi |
| M5 | manca il costo di passare da B alla v4 | scritto in §6 |
| M6 | parole non spiegate, manca la domanda | domanda in cima e parole in §1 |
| B1-B3 | BRAM a 266-320 core, 3 giorni dell'host, da A a C 9 giorni | scritti in §4 e §5 |
