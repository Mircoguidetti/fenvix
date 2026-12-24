# gstack `review` sul codice (24/12/2026)

gstack 1.114.1.0, commit 225af30, skill `review` intera con il lettore trasversale (`specialists/cross-cutting.md`, il solo specialista di questa versione), un'altra istanza di Claude. Gli script di gstack non sono installati: la skill è stata seguita a mano. Base: `origin/claude/agenti` a 0b3e1f19. Diff: solo file nuovi in `lab/rtl-fpga/lr10-program/` e `docs/rtl-fpga/lr10-program/`.

## Pre-Landing Review, passaggio 1: 6 rilievi (3 critici, 3 informativi)
Tutti provati eseguendo gli script, tutti corretti. Riguardano gli script di prova: nessun risultato già scritto cambia.

| | Rilievo | Prova | Correzione | Riprova |
| --- | --- | --- | --- | --- |
| [CRITICAL] (9/10) | `fault_chip.sh`: se il confronto non si fa (file che manca) scrive "SEEN" | riferimento con il nome sbagliato: SEEN, uscita 0 | `compare.py` esce con 1 solo se i file sono diversi e con 2 se il confronto non si è fatto; lo script vuole una differenza a un ciclo e su un valore | file che manca: uscita 2 |
| [CRITICAL] (9/10) | `faults.py`: una corsa caduta conta come guasto visto | corse senza memoria: "12 of 12 seen", uscita 0 | `RUN FAILED`, mai contata; uscita 1 | stessa prova: "0 of 3", `RUN FAILED`, uscita 1 |
| [CRITICAL] (8/10) | `count_cycles.sh` cancella tutta la cartella di uscita, anche se è quella di un'altra prova | nome del chip sbagliato: `chip.fnx` cancellato | cancella solo `src` e `obj`, dopo aver controllato il nome del chip | la cartella resta com'era |
| [INFORMATIONAL] (9/10) | `run_model`: se la corsa a pezzi finisce fra "test finito" e i 4 cicli dopo, esce come finita | pezzi da 1.300: 3.901 righe invece di 3.904 | finita solo dopo quei cicli | pezzi da 1.300: uscite e stato uguali alla corsa intera |
| [INFORMATIONAL] (8/10) | `run_model`: disco pieno sulla traccia, nessun errore | `/dev/full`: uscita normale | si ferma con un errore | uscita 1 |
| [INFORMATIONAL] (8/10) | `run_long.sh`: con un altro programma accorcia la traccia vecchia prima di rifiutare | traccia da 3.901 a 2.601 righe | impronta di programma e parole controllata per prima | la traccia resta intera |

Controllati senza rilievi: i thread del motore veloce (`-fsanitize=thread`, 3 thread, 12 cicli), le istruzioni del motore veloce contro `motore.cpp`, `compare_state.py`, i numeri 378, 392 e 1.835, la memoria e il risponditore mmio contro gli originali.

Gate edits: none (nessun controllo tolto o allentato).
