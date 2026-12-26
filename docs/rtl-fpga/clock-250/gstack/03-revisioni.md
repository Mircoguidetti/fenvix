# Revisioni di codice e risultati (gstack `review` completa e revisori esterni nuovi a ogni giro), 26/12/2026

I revisori sono altre istanze di Claude: ricevono solo i file e la domanda. Codex non è installato. Le scelte ai punti di approvazione sono "decise da Claude, da rivedere".

| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | gstack | 1 | 0 | 3 minori | | non pulito |
| 1 | esterno, parte A | 0 | 0 | 5 | 3 | pulito |
| 1 | esterno, parte B | 0 | 0 | 2 | 4 | pulito |
| 2 | gstack | 0 | 0 | 1 | 0 | pulito |
| 2 | esterno, codice | 0 | 0 | 1 | 1 | pulito |
| 2 | esterno, documento | 0 | 2 | 2 | 3 | non pulito |
| 3 | esterno, codice | 0 | 0 | 3 | 4 | pulito |
| 4 | esterno, codice con `small-cl` | 0 | 0 | 0 | 1 | pulito |
| 4 | esterno, documento | 0 | 1 | 1 | 2 | non pulito |
| 5 | esterno, documento e proposta per il core | 0 | 0 | 0 | 3 | pulito |

- **Critico del giro 1:** con la parte A sul ramo comune e `small-cl` non aggiornato, una sua sintesi si pagava e il file finale veniva rifiutato. Risolto: `small-cl` è cambiato insieme, con il sì di Mirco.
- **Alti del giro 2:** un gruppo di prove a 5 stadi non partiva per un conteggio, e il documento lo dava per passato; l'elenco delle prove dopo l'innesto era incompleto. Corretti.
- **Alto del giro 4:** il documento diceva che a 5 stadi il core si fermava a circa 235 MHz. Il revisore ha costruito il controesempio, e da lì viene la proposta del punto 5 di `RISULTATI.md`.
- **Nei quattro circuiti nuovi nessun giro ha trovato un errore.** Tutti i rilievi provati sono stati corretti.
- **Cambio di metodo:** dopo il giro 2 i difetti dell'innesto si cercano con una prova automatica (`tests/graft_stops.py`); quelli del core diviso con il confronto a ogni ciclo (`tests/core_beside.py`), partito dal banco scritto dal revisore del giro 5.
