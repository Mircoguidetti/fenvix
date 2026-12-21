# Giro 11 di revisione (corsia a gruppo, registri): correzioni del giro 10

Oggetto: `git diff 870be510 79afdf46`.

## gstack `review` (full review, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 1. Nota: il revisore dice di aver letto `SKILL.md`, `full-workflow.md` e parte di `review-army.md`, non tutti i file degli specialisti uno per uno (diff di 10 righe di solo testo); lo scrivo com'è.
- Rilievi del giro 10 tutti corretti (1.902/1.831 = 1,0388; nomi dei piani confermati da PIANO.md r. 4, 125, 153; 26.716 + 11.800 + 14.868 = 53.384 da costo.txt).
- BASSO: il paragrafo "Giro 10" di RISULTATI.md attribuisce i rilievi in modo diverso da giro10.md (l'etichetta del 53.384 era senza voto). Non corretto, motivo: i conteggi per voto sono giusti, cambia solo a chi è attribuito un rilievo; giro10.md è il rapporto che fa fede.

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 1.
- Le tre correzioni giuste; nessun "3,7" rimasto; 26.716 rifatto dalle celle di Yosys.
- BASSO: il registro del giro 2 (r. 297) chiama "piano B" i due gruppi. Non corretto, motivo: è la storia delle revisioni, scritta il 19/12 prima di Vivado con i nomi di allora; la riga in cima dice i nomi nuovi.

Esito dell'ultimo giro: PULITO per tutti e due, zero medi.
