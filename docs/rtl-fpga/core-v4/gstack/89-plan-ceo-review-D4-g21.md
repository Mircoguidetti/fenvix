# Confronto D4, giro 21: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `91`), su `96da2da6`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, tabelle, crescite, procedura scritta come programma e provata 4.000 volte.
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni, costo di generare lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | le 30 possono partire senza sapere se A2 funziona su lr10: nel calendario il chip vero si compila dopo (F4.2, giorno 47). Se non funziona il circuito cambia e si rifanno | lr10 si passa nel compilatore prima delle 30, insieme alla sintesi del passo 5; ore già nella fase 4 |
| M2 | con un margine appena sotto 1 (0,952 = 2,86 volte Verilator) manca la scelta di partire così, che il piano chiama già un buon risultato (fase 4, E) | aggiunta in §1 e al passo 4 |
| B1 | se Mirco dice no alla v4 non è scritto quale banco della rete usare (tutti i programmi di B vogliono più di 256 registri) | scritto |
| B2 | i margini con due cicli in volo usano i programmi a un ciclo; con +15 % 1,33-1,44 | scritto in §2 |
