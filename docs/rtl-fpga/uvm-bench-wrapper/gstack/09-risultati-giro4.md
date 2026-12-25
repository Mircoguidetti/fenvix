# Giro 4, risultati e ultime correzioni: gstack `review` e revisore esterno, `411a3e70..a8c3ac48` (25/12/2026)
gstack in modo degradato (clonato, non installato), con lo specialista che questa versione ha. Il revisore esterno è un'altra istanza di Claude, nuova, con solo i file e la domanda. Riassunto dei due rapporti.

**gstack: PULITO, 0 CRITICO, 0 ALTO, 3 MEDIO, 4 BASSO. Revisore esterno: PULITO, 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.** Nessun rilievo cambia un risultato salvato. Tutti corretti nel commit che aggiunge questo file.

| Voto | Chi | Rilievo provato | Correzione |
| --- | --- | --- | --- |
| MEDIO (esterno: BASSO) | tutti e due | `collect_faults.py` toglieva ancora una corsa interrotta se era diversa solo in un messaggio dopo l'ultima impronta | si toglie solo se la prima riga diversa viene dopo la fine del log tagliato; `collect_faults_test.py`, 6 casi. I file dei risultati escono identici |
| MEDIO | gstack | il foglio non diceva che in molte corse a ingressi a caso il chip lavora poco | scritto in "NON verificato" |
| MEDIO | gstack | "32 corse con guasti": 4 sono di controllo, e 6 corse con guasto su 28 il banco non le vede, né sul chip né sul guscio | scritto nell'esito e nella tabella |
| BASSO | gstack | "61 e 63 volte" più preciso della misura | "circa 60, da 57 a 75" |
| BASSO | gstack | memoria: 10 GB senza una misura salvata, e il tetto è 14,3 GB | corretto |
| BASSO | gstack | la copia `fault` ha anche i 6 fili a 0 | scritto |
| BASSO | gstack | in 1b e 2b non ci sono messaggi UVM | scritto |
| BASSO | esterno | `applied 0 times` in `4c-lines.txt` si può leggere male | spiegato |
| BASSO | esterno | 13.607 registri vale per il guscio buono, 13.608 per l'altro | scritto |

Rifatti dai dati grezzi, con esito identico: 1a, 1c, 2, 2b, 3, 4a, 4b, 4c, i conti della 5 e della 6, le impronte dei 4 chip, dei programmi e dei due gusci. Non rifatte le simulazioni lunghe e la misura dei tempi.

## Giro 5, rilettura delle correzioni (`a8c3ac48..b6ad16d3`)
Un revisore nuovo che ha seguito la skill gstack `review`. **PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO**, corretti:
- BASSO: "dei 28 guasti ne vede 22": i guasti sono 7, 28 sono le corse. Riscritto.
- BASSO: `collect_faults.py` usciva con 0 anche con un guscio caduto da solo e rifatto (se ne accorgeva solo `check_results.py`). Ora pretende anche le 64 righe di verdetto, una per corsa e per lato.

Nel diff completo verso `claude/agenti`: nessun segreto, nessun dato privato, nessun testo nuovo del chip.

## Giro 6, ultime correzioni piccole (`b6ad16d3..c67df792`)
Un altro revisore nuovo con la skill gstack `review`. **PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO:** `collect_faults.py` contava le righe invece di guardare quali corse erano, e due anomalie opposte si compensavano (`check_results.py` se ne accorgeva).

**Metodo cambiato.** È il quarto rilievo di fila sullo stesso programmino, che riunisce le corse di 4c. Invece di correggere un caso alla volta, ora confronta l'elenco esatto delle 32 corse e dei 64 verdetti, e `collect_faults_test.py` prova da solo tutta la classe: ogni riga tolta, doppia, o tolta con un'altra doppia (288 casi), più 6 casi di corse interrotte. Lo script di prima ne sbaglia una parte, quello nuovo nessuno. I file dei risultati escono identici.

## Giro 7, il programma che riunisce le corse (`c67df792..ad1fd499`)
Un altro revisore nuovo con la skill. **PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.** Il programma è giusto; i rilievi sono sulla prova e sulla descrizione:
- MEDIO: nessun caso provava da sola una riga diversa, né una riga con altri agenti. Aggiunti, uno per ogni corsa: 64 casi in più, 358 in tutto. Controllo: togliendo dal programma la condizione "è uguale", o il confronto degli agenti, ora la prova fallisce.
- BASSO: che i due verdetti dicano la stessa cosa lo guarda `check_results.py`, non questo programma. Scritto nella descrizione.

Qui ci si ferma, come dice la regola sui giri: tre giri di fila hanno trovato solo dettagli dello stesso programma di servizio, ora coperti dalla prova automatica. Il giudizio sulla prova 4c lo dà `check_results.py`, che ha fermato tutti i casi trovati.
