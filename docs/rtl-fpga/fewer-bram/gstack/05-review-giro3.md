# Revisione gstack delle correzioni, giro 3

Skill `review` completa, fatta da un'altra istanza di Claude sulla copia con base 73e28dc2 (commit 791c05ad). Rapporto accorciato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 1 medio, 2 bassi.**

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| M1 medio | `RISULTATI.md`, riga 9: diceva passate le prove 1, 3, 5 e 7, ma la 5 sta girando | corsa 51738864761 | corretto |
| B1 basso | in `queue_places_pico.txt` l'ultima riga è l'uscita del guasto apposta, senza spiegazione | rilanciato con e senza `--fault` | aggiunta la riga che lo dice |
| B2 basso | `short_tests.sh`, gruppo `test_macchina_1`: `tutto` accende tutti i 24 casi, che gli altri gruppi ripetono | il suo registro | tolto |

**Rifatto e giusto:** `short_tests.sh` intero, 14 prove su 14; rompendone una per volta esce sempre con 1, e un guasto vero (28.000 LUT in `lancia.sh`) è visto. `graft.patch` è la copia, byte per byte. Spazio, percorsi e posti di `RISULTATI.md` sono quelli dei file. Rocket 72 posti, caso rifiutato "senza fine" in tutti e due i conti. Nessun modo trovato di spendere per niente o di leggere un numero sbagliato come buono.

**Non rifatti:** `space.py`, `space_large.py`, `guasti4.py`, `run_faults.py` interi, le 2.042 prove, lr10, pico8. `specialists/` ha una sola passata, fatta dallo stesso revisore. Codex non è installato: c'è il revisore esterno ([05b](05b-revisore-esterno.md)).
