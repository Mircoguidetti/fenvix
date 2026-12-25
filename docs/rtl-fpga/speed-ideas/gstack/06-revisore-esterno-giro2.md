# Revisore esterno, giro 2 (25/12/2026)

Un'altra istanza di Claude, nuova, con solo i file e la domanda; non ha letto questa cartella. Sola lettura. Ha rifatto `make_results.sh` in una copia (uguale byte per byte), ha ricalcolato con un suo script ogni cella delle due tabelle, i "×", i numeri delle tre idee e le citazioni.

**Esito: PULITO. 0 critici, 0 alti, 1 medio, 5 bassi.**

| # | Voto | Rilievo (con la sua prova) | Che cosa ho fatto |
| --- | --- | --- | --- |
| M1 | MEDIO | "Sicuro solo il −2,4 % del calcolo" non regge: con i sottoinsiemi dei tentativi il calcolo va da −12,6 % a +7,4 %; il ciclo con lo scambio invece è stabile (da −8,6 a −10,3 %) | riscritto (stesso rilievo M1 di `05-review-giro2.md`) |
| L1 | BASSO | "quella di oggi ci sta solo con la stima bassa" vale per l'ultimo dato, non per i 2.277: il calcolo di oggi è 2.322 | aggiunta la frase |
| L2 | BASSO | "peso perfetto 2.102-2.191" usa lo squilibrio di un altro chip | 2.127-2.203 |
| L3 | BASSO | "3546 compare solo in…" falso | corretto |
| L4 | BASSO | La prova dell'idea 3 dice "nei calendari di `ops-L5`", ma `run.sh` li cancella | scritto: prima va rifatta quella compilazione (50 minuti) tenendo i calendari |
| L5 | BASSO | "Spostare il taglio: rifatto il conto dei tempi" non ha un programma | scritto che è un ragionamento, non un conto |
