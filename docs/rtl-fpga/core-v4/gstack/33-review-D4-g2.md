# Conti D4 e ISA 4.1, giro 2: gstack `review` (22/12/2026)

**Esito: PULITO.** 0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI. Skill gstack 1.113.1.0, "full review" con `--all-specialists`, istanza di Claude separata, su
`5ce5786d..701a377b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: formule rifatte in un terzo modo, a eventi; ingressi uguali alle fonti; 380/787 e 692/1.228 rimisurati uguali; 142 guasti nel Python (8 non visti)
  e 220 nell'awk (26 non visti), quasi tutti sotto l'arrotondamento; nessuna regola del contratto cambiata.
- NON verificato: area, clock, lr10 vero, q e d, giorni.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | lr10 "A2 non toglie" usa lo scambio della matrice di A2; con quella di oggi l'RTL misura 3.168 cicli, non 788 | misurato di nuovo (`scambio_oggi.py`, stesso numero), righe rifatte |
| B1 | alla strada B mancano i 4 cicli di preparazione | aggiunti nei due programmi |
| B2 | 1,26-1,61 e "fino a 1,6" non escono da nessun programma | escono da `conti_d4.py` e `conti_d4.awk` |
| B3 | definizione di X senza la decisione del motore | corretta in §1 dell'ISA |
| B4 | §14 e §15 senza stato della 4.1 e senza avviso | aggiunti |
