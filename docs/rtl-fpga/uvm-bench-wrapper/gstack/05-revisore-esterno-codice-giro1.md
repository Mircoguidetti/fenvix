# Giro 1 sul codice: revisore esterno, commit cea6e9a5 (25/12/2026)
Un'altra istanza di Claude, con solo i file e la domanda. Riassunto del rapporto.

**NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 3 BASSO.**

| Voto | Rilievo e prova | Correzione |
| --- | --- | --- |
| ALTO | La prova 3 passava senza nessun guscio: con due chip in Verilator `check_results.py` diceva PASS | cicli del motore sui due lati (0 = chip in Verilator) in `compare.py` e `random_runs.sh`, pretesi da `check_results.py`; casi sbagliati aggiunti al test |
| MEDIO | Nella 2b la porta del guasto entra nell'impronta; i guasti 1, 3, 6 e 7 non agivano | come nel rapporto gstack |
| MEDIO | Il guscio delle corse può non essere quello confrontato nella prova 2 | impronta del guscio salvata da `build.sh`, stampata e pretesa uguale |
| MEDIO | Il file della prova 2 andava copiato a mano da un testo con nomi interni del chip | `wrapper_summary.py` scrive solo conteggi; `check_results.py` rifiuta ogni altra riga |
| BASSO | La prova 6 passava con la macchina carica o tempi a zero | controllati |
| BASSO | La 4a si fidava di una riga sola | 32 righe salvate e confrontate una per una |
| BASSO | In 1a e 1b i due programmi costruiti da Verilator sono uguali byte per byte: "12 su 12" non poteva venire diverso | si scrive in `RISULTATI.md`: la prova che conta è il programma identico, insieme alla 1c |

Ricontrollati e veri: i risultati già salvati di 1a, 1b, 1c. Nessun testo del chip nei log pubblici.
