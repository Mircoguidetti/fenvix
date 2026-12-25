# Rilettura delle correzioni, giro 6 (25/12/2026)

Un'altra istanza di Claude, nuova: solo i file, le correzioni da b365d3d7 a 617d892f e tutto RISULTATI.md, con il metodo di `review` di gstack (letto, script non eseguiti). Riassunto. **Esito: PULITO, 0 critici, 0 alti, 0 medi, 4 bassi.** Corretti tutti.

| Voto | Rilievo | Correzione |
| --- | --- | --- |
| BASSO | `states_lr10.sh 0` senza `LONG` non prova niente ed esce bene | ora si ferma con errore; provato: uscita 1 |
| BASSO | "tutti i registri" non è esatto: il compilatore ne ha tolti 12.632, più 2 memorie | scritto |
| BASSO | il README non dice come rifare la serie da 300 cicli e i due controlli del 3x3 | aggiunti i comandi |
| BASSO | la spiegazione del giro 3 senza gstack mancava | scritta |

Ha ricalcolato con programmi suoi velocità, scarti, guasti e percentuali, ha confrontato il log di GitHub dei 2 thread con quello salvato e rifatto i due controlli del 3x3: tutto uguale.
