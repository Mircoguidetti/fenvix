# Revisione dell'innesto nei file veri

Skill gstack: `review` 1.114.1.0 seguita a mano per intero, con `--all-specialists` (in questa versione gli specialisti sono un lettore solo, `specialists/cross-cutting.md`). Cambio letto: bb6db3f5..a622e6f4, 55 file. Codex non è installato: il revisore esterno è un'altra istanza di Claude, nuova a ogni giro, che riceve solo i file e la domanda.

`Pre-Landing Review: 7 issues (0 critical, 7 informational)`. `Gate edits: none: solo programmi del compilatore, dei modelli, delle prove e della libreria in C; niente permessi, rete, dati di utenti`.

| Giro | Chi | Critici / alti / medi / bassi | Esito |
| --- | --- | --- | --- |
| 1 | lettore gstack | 0 / 0 / 1 / 3 | 3 corretti, 1 scritto nei limiti |
| 1 | revisore esterno A | 0 / 0 / 2 / 1 | **pulito**; corretti tutti |

Nessun giro ha trovato un valore sbagliato nel compilatore, nei modelli o nella libreria.

## Giro 1
**Lettore gstack.**
1. MEDIO: `github/run.sh "graft g4 small"` non partiva su una macchina nuova: mancava la cartella. **Corretto.**
2. BASSO: un campo sconosciuto in una memoria a pezzi: Python rifiuta, la libreria in C ignora. **Resta così**, scritto nei limiti: provato che la libreria fa lo stesso con le memorie intere, e i valori non cambiano.
3. BASSO: `run.sh "graft exchange"`, lanciato fuori da GitHub, riscriveva l'elenco delle impronte prima delle prove. **Corretto:** fuori da GitHub si ferma.
4. BASSO: i documenti dicevano ancora "niente è stato innestato". **Corretti** (lo stesso del punto 2 qui sotto).

**Revisore A.**
1. MEDIO: `unseen-faults/fault_effect_2.py` apriva una memoria a pezzi senza accorgersene; su un caso costruito (512 voci da 1.041 bit) la risposta era sbagliata. **Corretto**: si ferma e lo dice.
2. MEDIO: documenti superati. **Corretti** i nostri; la tabella di marcia e il piano di OpenTitan sono di altri: segnalati.
3. BASSO: la ricetta di `memory-images/README.md` per `faults.py` non valeva più. **Corretta.**

**Cambio di metodo.** I programmi che leggono il programma compilato per conto loro erano già spuntati tre volte (`attach_engine.cpp`, `hard_states.cpp`, `host-v4`), trovati uno a uno. Ora li cerca `proofs/readers.py`: dà a ognuno un file con una memoria intera, che deve leggere, e uno con la stessa memoria a pezzi, dove si deve fermare dicendo perché. Sul programma di prima la prova fallisce, come deve.
