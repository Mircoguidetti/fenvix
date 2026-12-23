# Confronto D4, giro 26: gstack `plan-ceo-review` (23/12/2026)

**Esito: NON PULITO.** 0 CRITICI, 1 ALTO, 3 MEDI, 5 BASSI. Istanza di Claude separata; sezione 11 saltata (nessuna interfaccia), su `65aa9678`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: conti di lr10 rifatti, somme dei giorni, due conti del caricatore.
- NON verificato: clock e area, scambio vero della B, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| A1 | le 30 sintesi potevano partire senza il PCIM nella CL | §5: PCIM al passo 3, le 30 solo dopo la sintesi con la CL completa |
| M1 | B sul Rocket a 64 core: consegna contata due volte | giusto: nel programma la B è il massimo fra i due, non la somma; v4 su B 1,06-1,09 |
| M2 | la regola non diceva cosa fare se manca un clock | §5 passo 2: i tre casi |
| M3 | v4 su B in lr10 può essere sotto 1; "alla pari o meglio" non vero al 90 % | intervalli nuovi, soglia 95 %, costo su lr10 scritto |
| B1-B5 | limiti di lr10 e dello scambio dall'host, BRAM libere, parole non spiegate, rimando in ISA §9 | corretti; ISA 4.2 |
