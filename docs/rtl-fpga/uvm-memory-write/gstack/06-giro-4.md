# Revisione del codice, giro 4 (26/12/2026), commit 8481eba59: pulito per tutti e due

Le prove lunghe hanno mostrato che l'avviso aggiunto nel giro 2 usciva come avviso UVM anche per scritture che non c'entravano: 7 righe su 55 di `uvm-registers/prova_errors.py` non erano più come attese. L'avviso riguarda il chip intero, non quel nome: ora esce una volta sola nel registro della simulazione (stderr), e le 55 righe tornano giuste senza cambiarle.

| Chi | Voto | Rilievo provato | Che cosa si è fatto |
|---|---|---|---|
| tutti e due | MEDIO | `prova_before.py` diceva "una riga di tipo non noto è un errore", ma la stampava soltanto | elenco `KNOWN` delle righe che possono cambiare: le altre sono errori. Rilette le 250 cartelle già fatte: 0 righe fuori elenco |
| revisore esterno | BASSO | i due guasti nuovi dell'avviso valevano come "visti" anche se si rompeva uno strumento | ora vogliono il numero esatto di avvisi |

Provato giusto: 64 combinazioni di avvisi su 64; i guasti di `uvm-registers/prova_faults.py` su quella riga hanno ancora senso.
