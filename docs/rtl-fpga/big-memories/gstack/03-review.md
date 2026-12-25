# Revisione del codice, delle prove e dei risultati

Skill gstack: `review` 1.114.1.0 seguita a mano per intero, con `--all-specialists`. In questa versione gli specialisti sono un lettore solo che legge tutto il cambio (`specialists/cross-cutting.md`). Codex non è installato: il revisore esterno è un'altra istanza di Claude, nuova a ogni giro, che riceve solo i file e la domanda.

`Pre-Landing Review: 4 issues (0 critical, 4 informational)`. `Gate edits: none: solo programmi del compilatore, dei modelli e della libreria in C; niente permessi, rete, dati di utenti`.

| Giro | Chi | Critici / alti / medi / bassi | Esito |
| --- | --- | --- | --- |
| 1 | lettore gstack | 0 critici, 4 da sistemare | corretti tutti |
| 1 | revisore esterno A | 0 / 0 / 2 / 1 | pulito; corretti i medi, il basso è scritto nei limiti |
| 2 | revisore esterno B | 0 / 2 / 2 / 1 | **non pulito**; corretti tutti |
@ROUND3@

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
- `every_test.py` rilancia **tutte** le prove che il progetto ha nelle cartelle toccate, prima e dopo, invece di un elenco scelto da me;
- `owners_faults.py` rompe **ogni** riga nuova del compilatore, della corsia e dell'host con i programmi dei padroni;
- il compilatore ha una prova sua per le memorie grandi, con banchi di 2 voci (`big_memories` in `prove.py`).
