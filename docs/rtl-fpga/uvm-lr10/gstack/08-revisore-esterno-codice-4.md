# Correzioni del codice, giro 5: revisore esterno nuovo (commit 94ac96131)
Ha ricevuto solo i file e la domanda, sul chip a 6 core. **Esito: NON PULITO.** 0 critici, 1 alto, 0 medi, 1 basso. Riassunto fedele.
- **ALTO.** `cycles.sh` scriveva una riga anche per un programma che aveva perso 318 scritture di memoria su 846. Le memorie partivano da 0 e in 30 cicli 317 su 837 non ricevevano mai una parola diversa da 0. Prova: un guasto messo da lui nel compilatore, poi tutto `cycles.sh`: EQUAL. Non ha trovato difetti veri del compilatore né righe sbagliate.
- **BASSO.** `same_circuit.py` non confrontava il primo valore di un registro che nessuno legge. Provato su un chip finto; nel chip a 6 core registri così non ce ne sono.
- **Provati e rifiutati:** operandi scambiati, costanti e primi valori cambiati, scritture perse o in altro ordine, copie sbagliate, pezzi di `stop_next` persi, elenco dei tolti sbagliato, file vecchi rimasti nella cartella.
- **Non ha verificato:** lr10, i programmi senza corsia, `six.sh`, `github/job.sh`, il conto del 4x, le corse con UVM.

## Che cosa è cambiato
- Tre giri di fila hanno trovato lo stesso tipo di problema: qualcosa che nella prova non succedeva mai. Quindi si è cambiato metodo, non solo il punto trovato.
- Le memorie partono piene di parole a caso. `reach.py` cerca gli stati in cui ogni scrittura cambia davvero una parola, risalendo dal segnale di scrittura ai registri. La prova si rifiuta se una scrittura non avviene mai.
- Chip a 6 core: 846 scritture su 846 (680 nei primi 30 cicli, le altre in 9 stati fatti apposta); il programma con la corsia è uguale al chip. Visti i tre guasti: scrittura persa, lettura anticipata vecchia, un bit girato.
- `same_circuit.py` confronta anche larghezza e primo valore di ogni registro.
