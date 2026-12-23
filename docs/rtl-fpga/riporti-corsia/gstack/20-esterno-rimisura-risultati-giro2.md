# Revisore esterno, risultati della rimisura, giro 2 (23/12/2026, commit 22287801 più file non ancora nel repo)

**Rifatto da me:** `frequenza.sh` (uguale a `frequenza.txt`); `conta.sh` sulle 9 tabelle (uguale a `conto-awk.txt`, 0 spezzati); istruzioni nella corsia dalle tabelle (3.664, 4.220, 5.371); con un conto a parte tutti i rapporti, i µs e le percentuali di §1 e §2,
anche con 240,8 MHz e con la corsa lunga; le soglie 721, 810 e 1.914. VCPL, banchi e letture confrontati con i `.json`. Tutto torna. Aperte tutte le righe citate in §3.
**"La scelta di Lf 4 non cambia" regge:** i tre VCPL stanno sotto le soglie, il motivo è il margine di frequenza (0,399 contro 0,087 ns), e il documento dice che Lf 2 e i due gruppi sono ancora numeri colpiti o dubbi.
**Non rifatto:** le corse dei chip (vietato); la prova sul PicoRV32 k 16 e k 4 citata in §1.

**Rilievi**
1. **BASSO, §3, riga di `RISULTATI-LR10.md` r. 199: il nuovo rimando "r. 240" diventa sbagliato appena si applica il resto del §3.** Prova: 1.851 oggi è a r. 240 di `registri/RISULTATI.md`, ma lo stesso §3 chiede una nota in testa a quel file, che sposta tutto in giù.
   Correzione: scrivere "§5, tabella Lf 2 / Lf 4" al posto di "r. 240".
2. **BASSO, §3, elenco "con una nota sola": mancano righe con numeri non contati.** `RISULTATI.md` §2 dice non contati il Rocket a 64 core e i B 2 di 16 PicoRV32 diversi dal B 1 (409, 420...). Mancano: in `RISULTATO.md` r. 115-121, 145-146, 183, 204-210, 214, 219-234;
   in `registri/RISULTATI.md` r. 31, 82, 109, 121-126. Nessuna frase resta falsa, perché la nota in testa rimanda a tutto il §2. Correzione: aggiungerle, o scrivere che l'elenco non comprende Rocket a 64 core e 16 PicoRV32, coperti dalla nota.
3. **BASSO, `RISULTATI.md` r. 104 e 106, rimaste indietro:** 1.851 è ancora "non contato" e 789 "da trattare come dubbio", mentre `RIMISURA.md` dà 0 spezzati su 2.118 e 783. La nota proposta manda i lettori proprio a quel §2.
   Correzione: a r. 106 "1.851: contato dopo, 0 (`RIMISURA.md`)"; a r. 104 "789: rifatto, 783".

Critici 0, alti 0, medi 0, bassi 3.
**PULITO** (0 critici, 0 alti, 0 medi, 3 bassi)
