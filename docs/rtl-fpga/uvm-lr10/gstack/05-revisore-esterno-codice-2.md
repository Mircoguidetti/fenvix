# Revisore esterno nuovo, secondo giro sul codice (commit bd952245f)

Ha ricevuto solo i file, il piano e la domanda. **Esito: pulito** (0 critici, 0 alti, 1 medio, 1 basso).

- MEDIO, provato: `cycles.sh ... dead` falliva sempre su un chip con letture anticipate (`run_early.py` guardava il circuito prima di togliere lo stato morto). Falliva a voce alta, nessun numero sbagliato. Corretto: sul chip a 6 core lo stesso programma ora dà EQUAL (2.259 cicli, 43 letture anticipate); il programma `kept` dà ancora EQUAL e il guasto `stale` si vede ancora.
- BASSO, provato: una riga `runs` senza numero di agenti partiva con valori sbagliati invece di fermarsi. Corretto: si ferma (`unbound variable`).
- Ha rifatto da solo: soglie della regola, `--control`, guasti `stale` e `bit`, 3.000 cicli con Verilator accanto, `--flip` e un bit di memoria girato (visti tutti e due). Nessuna fuga di dati del chip trovata.
- Non ha verificato: lr10 intero, i lavori su GitHub, le corse B2-B5.

Le due correzioni si rileggono nel giro finale.
