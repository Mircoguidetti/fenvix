# gstack `review` completa, giro 4 (25/12/2026)

gstack 1.111.7.0, skill `review` seguita per intero da un'altra istanza di Claude, nuova. **Metodo cambiato rispetto ai giri 1-3:** la skill e tutti i suoi aiuti hanno girato in una copia del repository (`git clone` in `/tmp`), perché nei giri prima gli aiuti scrivevano dentro `.git`. Nel repository vero niente è stato scritto (controllato dal revisore). Ha rifatto `make_results.sh`, ha ricalcolato con un suo script ogni periodo e ha messo errori apposta (presi, tranne il caso già dichiarato nel foglio: un numero sbagliato che compare altrove).

**Esito: PULITO. 0 critici, 0 alti, 1 medio, 3 bassi**, tutti di testo o di etichetta.

| # | Voto | Rilievo (con la prova) | Che cosa ho fatto |
| --- | --- | --- | --- |
| M1 | MEDIO | "698, 710, 966 o 1.047 secondo la divisione: la divisione da sola sposta il risultato oltre il bivio" mescola i tentativi: 698 è il tentativo 3; con un tentativo sono 710, 717, 966, 1.047, e nella stessa divisione il tentativo da solo passa 700 (698, 717, 764) | frase riscritta con i numeri a pari tentativi, senza "da sola" |
| L1 | BASSO | Sotto "MISURATO oggi" c'era una causa non misurata ("dipende da come sono fatte le catene") | scritta come ipotesi |
| L2 | BASSO | `weighted_split.py` senza `SPLIT_WEIGHT` usava il peso nuovo, mentre il README dice "se chiesto" | il valore di serie è ora `ops` (il peso del compilatore) e `run.sh` chiede la variabile. Le corse fatte l'avevano tutte scritta: non cambia niente nei risultati |
| L3 | BASSO | "`--divisione` non provato" si poteva controllare gratis | scritto quello che dice il codice (`fronte.py` rilegge i tre campi del file e controlla l'impronta; lo script dell'altro account lo usa già); non eseguito |
