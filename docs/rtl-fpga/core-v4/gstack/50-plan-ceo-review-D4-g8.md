# Confronto D4, giro 8: gstack `plan-ceo-review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 3 MEDI, 1 BASSO. Skill gstack 1.113.1.0, istanza di Claude separata, su `a99f0046`. Questo file riassume il suo
rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti, tabelle, piano B, 400 ingressi a caso; la raccomandazione segue dai numeri.
- NON verificato: area, clock, giorni, lr10.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | se nella sintesi della v4 le porte delle righe restano a zero, il sintetizzatore toglie gran parte della consegna (Yosys: da 4.927 a 1.043 LUT) e il clock esce troppo bello | scritto nel passo 2: vanno collegate |
| M2 | il comando rifiuta crescite negative e distanze corte, che possono capitare | prende VCPL misurati e distanze anche negative |
| M3 | non è detto come unire le misure a 80 e 96 core | sei casi, uno alla volta; se diversi decide Mirco |
| B1 | la v4 sceglie fra quattro ordini, B ne ha uno: 1,5 punti di vantaggio falso | tutti gli ordini valgono anche per B |
