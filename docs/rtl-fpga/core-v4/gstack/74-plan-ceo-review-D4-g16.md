# Confronto D4, giro 16: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `76`), su `d3cc85ed`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, tabelle, correzioni dei passi 3 e 4, 3.000 decisioni simulate, sei casi veri a quattro clock (sempre v4).
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni, VCPL con O8.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il margine a 320 core con O8 si legge su programmi compilati senza O8: con VCPL +10 % scende da 1,02 a 0,98 (N4-MEMORIA §5, A1, non misurato) | scritto che è un limite alto; con il sì di Mirco si ricompila e si rifà il conto prima della sintesi |
| B1 | non dice quando portare O8 a Mirco se servono anche i due cicli in volo | subito, prima del passo 5 |
