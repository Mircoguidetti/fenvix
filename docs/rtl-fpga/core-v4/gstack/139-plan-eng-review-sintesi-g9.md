# Sintesi di prova, giro 9: gstack `plan-eng-review` (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI), 2 MEDI, 4 BASSI. Istanza di Claude nuova, su `aace7b41`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: piano, D4 §5, PIANO-v4 r. 471, regola, ponte, macchina, passo, top F2; un banco suo sul ponte (1,2 milioni di cicli, 120.846 battute, 64 reset): nessun errore; classi con il Tcl vero.
- NON verificato: Vivado, clock vero, rete 8 × 8, prove lunghe, il rapporto dei 112,9 MHz (non è nel repository).

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 | il reset del top (`rst_n_qq`) con le copie nuove arriva a tutti i core in un ciclo (3.933 registri nella CL 2 × 2), e il controllo dei fili larghi non lo vede: per lui è un ingresso | un registro in mezzo (`m_rst`), errori e richieste dei core senza reset; il controllo guarda anche gli ingressi e conta `e_core` nel suo core |
| M2 | un filo dallo stato alle copie dei core conta "solo v4", ma il core di oggi ha lo stesso filo: "sotto" senza promemoria | promemoria in `regola.py` e piano §4 |
| B1 | "257 MHz per 5,5 volte" è sbagliato: il trasporto non si accorcia con il clock | tolto; scritto quello che dice `conti-d4/lr10_vero.txt` |
| B2 | "110-116 MHz" con una fonte che non è nel repository | tolto, resta la formula di D4 |
| B3 | un pezzo di oggi lento può nascondere una S lenta senza avviso (145 145 240) | avviso in più, la scelta non cambia |
| B4 | due frasi "il ponte non cambia"; chi ha deciso che i casi incerti li decide Claude | corrette; scritta la fonte |
