# Confronto D4, giro 19: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `85`), su `d880b768`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, 400 ingressi con formule sue, 8.000 passi 4 simulati, tabelle, giorni, euro.
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | passo 5: "se arriva all'obiettivo" non dice se valgono i due cicli in volo (a 225 MHz 0,97 con uno, 1,35 con due): le 30 potrebbero partire e poi essere rifatte | partono solo se si arriva con un ciclo in volo |
| M2 | passo 5: dopo O8 e la sintesi a 320 core non dice quali casi si guardano (0,97 a 80 core, 1,02 a 96) | i tre a 96, ricompilati con O8 |
| B1 | margini stampati con due decimali: un pari finto può cambiare l'ordine scelto | tre decimali |
| B2 | la parte del compilatore persa passando a B dopo il passo 5 è fino a 6 giorni, non 4 | corretto |
