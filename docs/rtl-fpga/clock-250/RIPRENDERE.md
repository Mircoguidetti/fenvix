# Che cosa manca (28/12/2026)

Il lavoro è sul ramo `claude/project-thread-2mzare`, **non su `claude/agenti`**. Nessuna sintesi, nessuna spesa. I risultati sono in `RISULTATI.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** quello che dice `RISULTATI.md`. Il circuito non cambia dalla corsa 11 (commit 5de344257).
- **NON verificato:** che questo ramo e il lavoro sui 106 guasti dello scambio (`exchange-hidden-faults`) vadano insieme. Oggi no: il loro controllo si ferma, perché la nostra lista dei guasti che la ripetizione non vede ne ha 3 in più (`f2-exchange-prep/tests/not_shown.txt`).

## Resta da fare
1. Aspettare che quel lavoro sia chiuso e salvato su `claude/agenti`.
2. Unire `claude/agenti` in questo ramo. Per i 3 guasti nuovi serve una prova o un motivo anche nella loro lista: un credito perso se la porta non è pronta, e due che cadono nel ramo del codice per `DT` = 1, che il circuito vero non usa (il motivo è in `not_shown.txt`).
3. Rifare i controlli corti (`make_rtl.py --check`, `clock-250/tests/fault_texts.py`, `stuck.py --check`), cercare segreti nel diff, salvare su `claude/agenti`.
