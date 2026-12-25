# Revisore esterno, giro 1: lr10 con 97 core e innesto delle memorie (25/12/2026)

Altra istanza di Claude, con solo i file e la domanda (Codex non è installato). Documento 1 = `../CONTROLLO-25-12-lr10-97-core.md`, documento 2 = `../CONTROLLO-25-12-memorie.md`.

**Verificato dal revisore:** le istruzioni del risolutore uguali a `motore.cpp`, nessun errore; spesa, copie e guasti senza effetto rifatti uguali; la tabella delle modifiche uguale a `graft_check`.

| Grado | Dove | Problema | Che cosa si è fatto |
| --- | --- | --- | --- |
| **Alto** | doc. 2, cancelli | `prefixes.py` ricostruisce sempre il vecchio commit e non guarda l'albero innestato; la prova 4 guardava solo i conflitti; UVM G4 unito ma mai fatto girare | corretto nei cancelli, nella prova 4 e nel testo; per G4 scritto che le prove non sono rifatte |
| Medio | doc. 1, prova 2 | gli stati del risolutore hanno le memorie piene, `run_states` le lascia a zero. Con le memorie a zero 18 su 18 cambiano ancora qualcosa | corretto |
| Medio | doc. 1, spesa | dopo la raccolta un secondo lancio fa pagare due volte | i comandi nuovi si fermano da soli, e il messaggio lo dice |
| Medio | doc. 2, cancello A | `stops.py` vuole `--graft 3` e la cartella preparata prima | scritti i comandi |
| Medio | doc. 2, cancello A | la precedenza dell'orologio era solo nelle trappole | è nel cancello |
| Bassi | tutti e due | impronte del 3x3, guasti senza risposta, letture fuori dalla memoria, regola 3 da citare; `build_tree.py` senza `--at`, il limite in due file, rami più vecchi di oggi | corretti |

Voti: documento 1: 0 / 0 / 2 / 4; documento 2: 0 / 1 / 2 / 3.
