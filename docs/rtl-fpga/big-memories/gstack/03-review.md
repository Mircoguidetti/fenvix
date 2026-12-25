# Revisione del codice, delle prove e dei risultati

Skill gstack: `review` 1.114.1.0 seguita a mano per intero, con `--all-specialists`. In questa versione gli specialisti sono un lettore solo che legge tutto il cambio (`specialists/cross-cutting.md`). Codex non è installato: il revisore esterno è un'altra istanza di Claude, nuova a ogni giro, che riceve solo i file e la domanda.

`Pre-Landing Review: 4 issues (0 critical, 4 informational)`. `Gate edits: none: solo programmi del compilatore, dei modelli e della libreria in C; niente permessi, rete, dati di utenti`.

| Giro | Chi | Critici / alti / medi / bassi | Esito |
| --- | --- | --- | --- |
| 1 | lettore gstack | 0 critici, 4 da sistemare | corretti tutti |
| 1 | revisore esterno A | 0 / 0 / 2 / 1 | pulito; corretti i medi, il basso è scritto nei limiti |
| 2 | revisore esterno B | 0 / 2 / 2 / 1 | **non pulito**; corretti tutti |
| 3 | revisore esterno C | 0 / 0 / 3 / 3 | **pulito**; corretti tutti |
| 4 | revisore esterno D | 0 / 0 / 1 / 2 | **pulito**; corretti tutti |
| 5 | revisore esterno E | 0 / 0 / 2 / 3 | **pulito**; corretti tutti |
| 6 | revisore esterno F | 0 / 0 / 1 / 1 | **pulito**; corretti tutti |
| 7 | revisore esterno G | 0 / 0 / 0 / 4 | **pulito**; corretti tutti |
| 8 | revisore esterno H | 0 / 0 / 0 / 4 | **pulito**; corretti tutti |
| 9 | revisore esterno I | 0 / 0 / 0 / 2 | **pulito**; corretti tutti |
| 10 | revisore esterno L | 0 / 0 / 0 / 1 | **pulito**; corretto |
| 11 | revisore esterno M | 0 / 0 / 0 / 0 | **pulito**, sulle ultime frasi: niente da correggere |

Nessun giro ha trovato un valore sbagliato.

## Giro 1
**Lettore gstack.** Quattro prove di altri che la modifica lasciava rotte o cieche:
1. `runtime-host/tests/faults.py` cercava una riga cambiata e si fermava. **Corretto.**
2. `fase2/compilatore/test/test_guasti_fpga.py`: lo stesso. **Corretto.**
3. Un guasto di `prove.py` nel compilatore con i lotti: lo stesso. **Corretto** cambiando la modifica, non la prova.
4. Le prove della libreria dell'host non aprivano mai una memoria a pezzi. **Corretto:** la macchina finta ora taglia una memoria su due, e ci sono 38 documenti in più, buoni e sbagliati.

**Revisore A.**
1. MEDIO: con una memoria in ogni core, un chip con una memoria grande e tante piccole era rifiutato anche se stava in un quarto dello spazio. **Corretto** in `dividi.py`, solo quando c'è una memoria tagliata.
2. MEDIO: la prova della corsia contro Verilator faceva 6 cicli e non guardava le memorie, e il testo diceva di più. **Corretto:** tutti i cicli e le memorie intere, 11 circuiti, 0 differenze.
3. BASSO: una FPGA sola di un programma con una memoria tagliata (`esegui.py --fpga`) si ferma. **Resta così**, scritto nel README e nei limiti: è un comando per cercare errori, e non dà valori.

## Giro 2
**Revisore B.**
1. ALTO: `golden.txt`, le impronte fisse del compilatore, aveva ancora il rifiuto di ieri per un chip con una memoria di 11.000 × 48 bit, che ora si compila. Le mie prove non lo rilanciavano. **Corretto:** è l'unica riga cambiata su 553 (753 nel compilatore con i lotti).
2. ALTO: `owners_faults.py`, nato dopo il giro 1 per trovare gli elenchi rotti, non sapeva leggere `mutants.txt`: 5 righe vecchie (6 nel compilatore con i lotti). **Corretto:** ora usa il lettore del padrone.
3. MEDIO: lo stesso programma dava un falso allarme e usciva con errore. **Corretto.**
4. MEDIO: un guasto in una riga nuova della corsia non era visto dalle prove della corsia. **Corretto** con una prova in più.
5. BASSO: "se il posto c'è si trova" era troppo: vale se le memorie piccole riempiono al massimo metà del posto che resta. **Corretto** il testo.

**Cambio di metodo.** Due giri di fila hanno trovato lo stesso tipo di problema: prove di altri che non avevo rilanciato. Un altro giro uguale non serviva. Da qui:
- `every_test.py` rilancia prima e dopo le prove che il progetto ha nelle cartelle toccate e nelle principali che le usano; quelle lasciate fuori sono scritte nel programma, ognuna con il motivo;
- `owners_faults.py` rompe **ogni** riga nuova del compilatore, della corsia e dell'host con i programmi dei padroni;
- il compilatore ha una prova sua per le memorie grandi, con banchi di 2 voci (`big_memories` in `prove.py`).

## Giro 3
**Revisore C.** Ha ricostruito l'albero dalle modifiche e rilanciato le prove: nessun valore sbagliato.
1. MEDIO: `memory-images/proofs/faults.py` cerca 5 righe che le modifiche 3 e 5 riscrivono, e il testo diceva "adattate tutte". **Corretto:** le righe nuove sono in `ported/memory-images-faults.patch` (la cartella non è mia), i 5 guasti sono visti, e `owners_faults.py` ora guarda anche quell'elenco.
2. MEDIO: nel compilatore con i lotti `LEGGIMI.md` diceva ancora che una memoria di più di 32.768 parole non si compila. **Corretto** nella modifica 2 riscritta.
3. MEDIO: `every_test.py` diceva "tutte le prove" e ne lasciava fuori diverse senza dirlo. **Corretto:** 7 prove in più (da 62 a 69), le altre elencate con il motivo.
4. BASSO: due prove si fermavano prima e dopo perché mancavano i commit vecchi. **Corretto** e rilanciate: passano.
5. BASSO: le chiamate di `prepara` sono 22 e non 21. **Corretto.**
6. BASSO: il 5-10% fra i semi è la distanza dalla mediana; fra il più basso e il più alto c'è dall'8 al 21%. **Corretto** il testo.

**Dopo il giro 3** il ramo comune è cambiato (il compilatore con i lotti è entrato): la modifica 2 è stata riportata sulla versione di oggi delle memorie da file. Due punti da rifare a mano: una riga di `mutants.txt` e una di `compila_fpga.py`.

## Giro 4
**Revisore D.** Sulla modifica 2 riscritta per il ramo comune di oggi: 339 circuiti a caso da 1 a 4 FPGA, 172 chip di misura vera, 270 programmi senza memorie grandi uguali prima e dopo. Nessun valore sbagliato.
1. MEDIO: l'elenco delle prove lasciate fuori non era ancora completo (`test_batches.py`, `prove.py room` e cinque di `g1-g2`). È lo stesso tipo di problema del giro 3, quindi **ho cambiato metodo:** `every_test.py` ora cerca da solo, dal nome, le prove nelle cartelle toccate, e si ferma se una non è né fra quelle da fare né fra quelle lasciate fuori con un motivo. Quattro sono state aggiunte.
2. BASSO: `owners_faults.py` leggeva l'elenco dei guasti delle memorie da file nella versione vecchia. **Corretto:** usa quella dell'albero che controlla.
3. BASSO: una memoria piccola chiamata `m#x`, accanto a una `m` tolta perché inutile, faceva fermare il compilatore della corsia. **Corretto:** sono pezzi solo i nomi che il taglio fa davvero (`m#0.3`). Il caso del revisore ora compila.

## Giro 5
**Revisore E.** Nessun valore sbagliato; i pezzi riconosciuti dal nome giusti in 81 casi.
1. MEDIO: la ricerca per nome non vedeva due prove (`mutanti_pacchi.py`, `piegature_raggiunte.py`). **Corretto:** ora cerca le parole in tutto il nome (prova, guasto, mutante, confronto, controllo...). Ne ha trovate altre 12 da spiegare: sono scritte con il motivo. Le due sono fra quelle rilanciate, e passano.
2. MEDIO: due motivi erano falsi. **Corretto:** `prova_vecchio.sh` non vuole PicoRV32: l'ho lanciata, dopo 68 minuti non aveva finito il primo dei due alberi, e l'ho fermata. Resta fuori con il motivo vero: vuole ore, e guarda le porte del guscio, che non cambiano; la traccia per la simulazione AWS usa il modello della fase 3, l'ho rifatta sul ramo comune di oggi con le modifiche ed è uguale a quella del repository.
3. BASSO: i guasti di `test_batches.py` erano detti lasciati fuori, e invece girano. **Corretto.**
4. BASSO: su GitHub uno scaricamento interrotto a metà non si riprovava da capo. **Corretto.**
5. BASSO: una copia vecchia degli strumenti poteva restare dopo un cambio di `installa.sh`. **Corretto:** la copia vecchia non si usa più.

I giri 4 e 5 hanno trovato solo elenchi di prove incompleti, niente nel codice da innestare tranne il nome `m#x`.

**Trovato dalle prove dopo il giro 5:** `guasti_v4.py`, il programma che toglie i controlli del modello v4 uno alla volta, ne contava uno in più non visto (10 su 110 invece di 9 su 109): il controllo della larghezza era scritto due volte, una per le memorie divise. **Corretto:** ora è uno solo per tutte, e le prove lo vedono (9 su 109, gli stessi di prima).
Tre prove lunghe con pochi circuiti dicevano "non passa" anche senza le modifiche, perché non capitavano tutti i casi richiesti: rifatte con il numero di circuiti del padrone, passano prima e dopo.

## Giro 6
**Revisore F**, sulle ultime correzioni e su tutto il documento dei risultati.
1. MEDIO: uno dei 35 guasti cercava una riga che nel frattempo era cambiata: `faults.py` si fermava prima della fine. **Corretto** e rifatti tutti: 35 visti su 35, 78 prove. Ora `owners_faults.py` controlla anche quell'elenco.
2. BASSO: il README diceva che niente si scrive nel repository, e un comando riscriveva `speed.json`. **Corretto.**

**Trovato da GitHub dopo il giro 6:** con la modifica 2 senza la 3, due prove del compilatore si fermano, perché fanno girare una memoria grande sui modelli della 3. Nessun valore sbagliato. **La 2 e la 3 vanno nello stesso commit**, come hanno fatto le memorie da file: è scritto nella consegna, e `stages.py` lo sa.
Intanto le modifiche 1, 2 e 3 delle memorie da file sono entrate nel ramo comune: la modifica 1 è stata riscritta per la frase nuova del contratto, le altre entrano come sono.

## Giro 7
**Revisore G.** Ha innestato a mano seguendo il README, dal ramo comune di adesso: entra tutto, albero identico, 0 valori sbagliati.
1. BASSO: `graft_check.sh` diceva il conflitto con un ramo in corso ma usciva come se andasse bene. **Corretto.**
2. BASSO: `every_test.py` con un nome sbagliato diceva "0 prove, 0 rotte". **Corretto:** ora si ferma.
3. BASSO: l'innesto B delle memorie da file comprende anche `host-v4.patch`. **Corretto** nel README.
4. BASSO: due frasi vecchie, su `ported/` e sul ramo comune "di oggi". **Corrette.**

## Giro 8
**Revisore H**, sulle correzioni del giro 7 e su tutto il documento dei risultati. Quattro bassi, nessuno nel codice da innestare:
1. `graft_check.sh` confrontava i file in conflitto e non quanti conflitti hanno. **Corretto:** ora conta anche quelli.
2. Con l'uscita nuova di `graft_check.sh`, un ramo in conflitto fermava su GitHub anche le prove che non c'entrano. **Corretto:** uscita 2, e le prove partono.
3. In `RISULTATI.md` l'innesto B delle memorie da file era senza `host-v4.patch`. **Corretto.**
4. Un segnaposto rimasto in due documenti. **Tolto.**

## Trovato dalle prove dopo il giro 8
Su GitHub sono finiti i guasti in ogni riga di `fronte`, `compila4` e `controlla4` (2.336, più 104 già elencati dal padrone, non provati), anche in quelle che non ho toccato: 3 non visti.
1. MEDIO: `fronte.prepara`, l'ultima FPGA lasciata fuori quando si decide se cercare un'altra divisione. Prima si vedeva, con la mia prova adattata no. **Corretto:** la prova mette la memoria prima in una FPGA e poi nell'altra.
2. MEDIO: `compila_su_disco`, il nome del processo nell'errore. Prima lo vedeva `golden`, con una memoria troppo grande che ora si compila. **Corretto:** la prova usa una divisione, che il compilatore non sa fare.
3. Il limite dei decimali di `--row-cost` spostato da 10⁹ a 11⁹: non visto neanche senza le mie modifiche (provato). È scritto nei risultati.

`owners_faults.py` rompe solo le righe nuove e questi due non li poteva vedere: per questo la prova intera è servita, ed è nella riga 6d.

## Giro 9
**Revisore I**, sulle due prove nuove, su `graft_check.sh` e su tutto il documento dei risultati. Le due prove vedono i due guasti e passano senza guasti; nessun altro guasto perso fra quelli che vedevano le prove adattate. Due bassi, sulle parole:
1. La riga 6d non diceva dei 104 guasti già elencati dal padrone e non provati. **Corretto.**
2. Il limite dei decimali di `--row-cost` una prova ce l'ha: non si vede solo se si sposta di poco. **Corretto.**

## Giro 10
**Revisore L**, solo sulle frasi corrette dopo il giro 9. Un basso: diceva che le sei prove rifatte dopo l'innesto dei 324 core erano tutte quelle che usano i file cambiati, e mancavano quelle della corsia. **Corretto:** rifatte anche quelle (8 prove, prima e dopo, nessuna ha smesso di passare), e la frase dice quali sono.
