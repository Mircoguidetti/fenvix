# Rilettura degli script, giro 3 (24/12/2026)

Un'altra istanza di Claude, nuova: solo i file, il diff da 9b82501f a 915c21ab, `more_states.sh` e la domanda. Riassunto. **Esito: PULITO, 0 critici, 0 alti, 1 medio, 1 basso.** Corretti tutti e due.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| MEDIO | `more_states.sh` con una lista vuota dice "0 of 0 seen" ed esce bene | eseguito con il conto senza `--unseen`: uscita 0 | si ferma se la lista è vuota o se il numero non è quello di "seen by nobody"; riprovato con lista vuota e con lista tagliata: uscita 1 |
| BASSO | `run_states` conta come guasto visto un programma tagliato o vuoto | primi 3.000.000 di byte di `all.fnxm`: "STOPPED", uscita 1 | ora "no comparison", uscita 4; i 12 guasti del seme 1 rifatti danno lo stesso elenco |

Nessun numero già scritto cambia: la lista usata aveva 38 righe con 152 risposte (4 per 38), e le 165 righe "SEEN" dicono tutte "DIFFERENT". Il revisore ha anche rifatto `model_lr10.sh` sul 3x3 con dati giusti e guasti, e `speed.sh` con un eseguibile finto: si fermano quando devono.
