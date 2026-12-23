# Confronto D4, giro 20: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI. Skill gstack 1.113.1.0, istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `88`), su `5b382533`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`, tabelle, numeri dai file grezzi, 4.000 decisioni simulate, coerenza con piano, ISA, P10, N4.
- NON verificato: misure sull'RTL, compilazioni, clock e area, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | passo 5 con i due cicli in volo: una frase non fa mai partire le 30, l'altra le fa partire anche se il circuito rifatto non arriva (a 150 MHz 0,918) | una regola sola: partono se il circuito appena sintetizzato ha margine almeno 1 |
| B1 | passo 2: il registro in più si paga anche se la v4 vince e arriva comunque | solo se al passo 4 serve |
| B2 | le misure per i due cicli possono cambiare la scelta con un ciclo | la scelta si rifà dopo ogni misura |
| B3 | §1 e §6 diversi quando la v4 arriva solo con due cicli in volo | scritto in §1 |
| B4 | se Mirco dice no, la procedura per B non è scritta | scritta |
