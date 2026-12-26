# Revisione della prova d'apertura (26/12/2026)

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** le righe nuove di `ported/paths.txt` lette nel codice di ogni file, le due prove nuove con errori messi apposta, i cambi alla ricerca.
**NON verificato dai revisori:** la prova intera, che ha il suo risultato in `../OPENING-26-12.md`; una FPGA vera.

Skill gstack: `review` completa (1.114.1.0, con `--all-specialists`: un solo lettore trasversale). Codex non è installato: il revisore esterno è ogni volta un'istanza nuova di Claude che riceve solo i file e la domanda.

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | lettore trasversale + esterno | 0 | 2 | 0 | 7 | sotto |
| 2 | esterno nuovo, sulle correzioni e su tutto il cambio | 0 | 0 | 0 | 0 | **pulito** |

**Giro 1.** Il lettore gstack ha solo due voti: i suoi due "CRITICAL" sono qui ALTO, perché fermano una prova e non danno valori sbagliati.
- ALTO: `uvm.py` non partiva più sulla copia di partenza (commit c63cefc3), dove `deposit_check.py` non c'è ancora. **Corretto:** lì salta quel controllo e lo scrive.
- ALTO: `opening.py` chiedeva `host4` anche dove `host-v4` non c'è. **Corretto:** la chiede solo se l'elenco la nomina.
- BASSO: se il motore è sbagliato, `uvm.py` finiva con un errore di Python e perdeva gli altri risultati. Corretto.
- BASSO: `uvm.py` cambiava cartella e un percorso relativo non valeva più. Corretto.
- BASSO: la ricerca non vedeva altri file che leggono un programma con un lettore loro. Corretto per quelli che lo cambiano o lo eseguono, il limite che resta è scritto.
- BASSO, tre: motivi inesatti in `ported/paths.txt` (`witness_states.py`, `test_compile_sh.sh`, `model.cpp`). Corretti.
- BASSO: mancava questo file.
