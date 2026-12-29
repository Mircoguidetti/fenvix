# Revisore esterno sul codice (26/12/2026)

**NON PULITO: 0 critici, 1 alto, 1 medio, 3 bassi.** Letti gli script di `lab/rtl-fpga/lr10-v4-run/` e il workflow. Tutte le prove sono fatte sul chip a 6 core o su circuiti piccoli, in `/tmp/rev02b`: **su lr10 non ho eseguito niente**, perché il programma non è ancora compilato. Nessun file esistente è stato cambiato.

## Alto
**A1. `run_lr10.sh` dà "EQUAL" ed esce con 0 anche se il test non finisce mai.** Se si arriva al limite di cicli, `code` resta 3. Lo script allora confronta solo i blocchi interi da 10.000 cicli (`first_blocks.py`) ed esce con 0, anche senza `LIMIT_CYCLES`. Non guarda più la fine del test, l'ultimo pezzo dei bus e la memoria.
- *Prova:* copia della cartella, con un `expected.txt` fatto dal programma corto del 6 core (83.331 cicli, `bus_fingerprint.py --check` lo accetta). Programma `none` guastato in un punto: FPGA 3, ciclo 188, l'`XSEND` di `test_done` manda sempre 0. Poi `STEP=5000 bash run_lr10.sh none 1`, senza `LIMIT_CYCLES`:
  `EQUAL at every cycle: the first 80000 of 88190 cycles after the reset`, uscita 0.
- *Su lr10 (calcolo):* 491.400 cicli fanno 49 blocchi interi. Gli ultimi 1.400 cicli, la fine del test e la memoria non sarebbero guardati, e il lavoro di GitHub sarebbe verde: `job.sh` guarda solo il codice di uscita.
- *Correzione:* uscire con 0 dopo `first_blocks.py` solo se `LIMIT_CYCLES` è stato dato. Se no: "DIFFERENT: il test non finisce", uscita 1.

## Medio
**M1. Una corsa bocciata, rilanciata, passa.** A corsa finita `KIND.all.at` contiene il limite. Al secondo lancio il ciclo `while` non parte, `code` resta 3 e si torna al caso A1.
- *Prova:* corsa giusta del 6 core, con un bit di un bus cambiato nella traccia al ciclo 82.000.
  Primo lancio: `DIFFERENT: first in block 80000-83330`, uscita 1. Secondo lancio, senza toccare niente: `EQUAL at every cycle: the first 80000 of 83335 cycles`, uscita 0.
- Anche una corsa giusta, rilanciata, perde il confronto della memoria e della fine.
- Riguarda il container. Su GitHub ogni macchina riparte da zero.
- *Correzione:* chiamare `run_v4` almeno una volta anche quando `at` è già al limite. Ripartendo da una macchina finita fa 0 cicli ed esce con 0 (provato), quindi si arriva al confronto intero.

## Bassi
**B1. Ripartendo da una corsa già finita, `run_v4` scrive uscite a 0 nel file di stato.** Il vettore delle uscite non viene salvato. *Prova:* `--resume` a 83.479 con `--cycles 83479`: 14 byte diversi da `short.none.state`, il primo al byte 36.575. Registri e memorie sono giusti e `check_memory.py` non guarda le uscite. `compare_state.py` invece le confronta.

**B2. `chip_window.py` rifiuta il 6 core.** Il programma ha 132 letture anticipate, che nel chip non esistono: `the program has state that the chip does not have: ['anticipa/15227', ...]`. Si ferma con un messaggio chiaro, non dà un falso "uguale". I 96 risultati di lr10 in `multi-fpga/github/results` hanno tutti `early_reads` 0, quindi P3b su lr10 non dovrebbe fermarsi lì. Però lo script non si può provare prima sul 6 core.

**B3. Due controlli di P3 non li fa nessuno script.** Nessuno confronta le impronte di lr10 con e senza corsia: `mark_blocks.py` le stampa soltanto. E il commento di `job.sh` dice che `whole` fa anche le finestre con i ritardi e contro l'interprete, ma il codice compila e corre soltanto. Vanno lanciati e confrontati a mano.

## Che cosa ho provato a rompere, e ha retto
| Prova | Risultato |
| --- | --- |
| Corsa giusta con `run_lr10.sh` | bus, memoria e fine uguali, uscita 0 |
| `run_lr10.sh` fermato 2 volte a metà | riparte dal pezzo giusto |
| Parola dello scambio presa dalla casella sbagliata, o mai consegnata | `run_v4` si ferma (cicli 0 e 200) |
| Due parole dello scambio invertite | impronte diverse dal ciclo 327 |
| Un `XSEND`, un `SEND` tolti, un `XRCV` dal posto sbagliato (un caso ciascuno) | **non visti in 600 cicli dal reset**. Non ho fatto la corsa intera, né provato se li prendono i controlli del compilatore e del caricatore |
| `delays.py`, senza corsia (4 cicli, trasporto al limite e uno in più) e con corsia (3 cicli, i tre trasporti, con `windows.sh`) | valori uguali; 0 pause al limite, almeno una con un ciclo in più |
| `delays.py` con un bit sbagliato nello stato finale | `DIFFERENT`, uscita 1 |
| `host_run.py`, 300 cicli, seme 1 | uguale, 11 secondi |
| Interprete del chip per 4 cicli dal ciclo 8.000 | registri del chip, memorie e uscite uguali; le impronte rifatte in Python sono quelle di `run_v4` |
| `check_random.py`, circuiti 2000-2239 | 240, 0 sbagliati. Il 1233, sbagliato in `random.log`, ora passa |
| I 25 guasti di `faults.py`, con e senza corsia, 1.000 cicli da 40.000 | nessuno va contro la regola in quella finestra |

## Che cosa NON ho verificato
- lr10: velocità, memoria usata, e se compilazione e corsa stanno nei 355 minuti. Il workflow non salva file: se il tempo scade, la corsa si perde. Non ho una misura che dica che scade.
- `faults.py` boccia un guasto che cambia solo le uscite o solo le memorie, perché guarda solo le impronte dei registri. È letto nel codice: nessuno dei 50 semi lo ha fatto nella finestra provata.
- Il workflow su GitHub: letto, non lanciato.
