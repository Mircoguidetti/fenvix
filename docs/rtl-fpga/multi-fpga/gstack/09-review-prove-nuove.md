# gstack `review` sulle prove nuove: 28/12/2026, NON pulita, lavoro in pausa

Skill `review` con `--all-specialists` sul commit `c88bb817` contro `1a11bbbc` (il codice del compilatore non è cambiato: solo prove, elenco `mutants.txt`, script e documenti). Tre specialisti. **Esito: 4 critici, tutti sull'elenco delle modifiche innocue. Nessun programma sbagliato e nessun difetto nel compilatore.** Il passo che incrocia i file e il revisore esterno **non sono stati fatti**: il lavoro è stato messo in pausa.

| Voto | Rilievo, con la prova dello specialista | Stato |
| --- | --- | --- |
| CRITICO (trovato da due) | `fit`, `short // 16` diventa `short`: non è innocua. Con un ciclo già oltre 32.767 il passo supera il massimo e un chip buono è rifiutato: `burst(8, 900, 180, 1200)`, da 34.486 cicli a "no Vcycle is long enough" | tolta dall'elenco; **manca la prova** |
| CRITICO | `Ways.__iter__`, un seme in meno: con un seme solo il rimedio sparisce. Caso 4765 con `seeds=(2,)`: da 103 cicli a rifiutato | tolta dall'elenco; **manca la prova** |
| CRITICO | `host_inputs` senza il primo termine: con 1 FPGA un ingresso che si chiama `x:a` dà `KeyError` | tolta dall'elenco; **manca la prova** |
| CRITICO | `settle`, `>` diventa `>=`: un core con esattamente 1.792 registri suoi ci sta, e con la modifica è rifiutato (divisione fra i core data a mano) | tolta dall'elenco; **manca la prova** |
| BASSO | una modifica innocua di `fast_multi` non è nell'elenco: `v.get('w', 0)`, letta solo da `SLICE` | da elencare: è fra le 30 di `../RIPRESA.md` |
| BASSO | 5 frasi dei documenti da precisare | corrette, non ancora rilette |
