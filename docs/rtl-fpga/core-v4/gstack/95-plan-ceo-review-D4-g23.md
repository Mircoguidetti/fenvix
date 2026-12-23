# Confronto D4, giro 23: gstack `plan-ceo-review` (23/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI. Istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), voce esterna della skill non lanciata (c'è il revisore esterno, `97`), su `a1dd5b2e`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: `prova_casi.sh`; 300 casi con formule sue; 600 prove del passo 4 con la ripetizione delle crescite; `otto.py --matrice` e `scambio_vero.py` su griglie da 240, 288 e 320 core.
- NON verificato: RTL sopra 96 core, compilazione di lr10, clock e area.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | un circuito con due cicli in volo si giudica con una colonna che ignora la distanza: 1,263 invece di 0,884 | si leggono i programmi ricompilati per due nella colonna v4; distanza fino a 200 % |
| M2 | per lr10 vero non si controllano i registri della rete (i programmi di oggi ne vogliono 308-384) | "ci sta" fa parte della regola |
| B1 | il più basso dei tre ordini può fermare le 30 anche se un ordine arriva | consiglio di partire con quello, decide Mirco |
| B2 | §1 non dice il costo intero dei due cicli in volo | scritto: 9-163 € e fino a 2,5 giorni |
| B3 | `misura.py` accetta solo 80 e 96 core | nella lista del passo 3 |
