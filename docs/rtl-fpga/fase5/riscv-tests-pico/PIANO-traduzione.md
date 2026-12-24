# Piano: riscv-tests-pico in inglese (23/12/2026)

Secondo pezzo della traduzione del codice, dopo `runtime-host` (stesso metodo: `docs/rtl-fpga/runtime-host/PIANO-traduzione.md`). Costo 0 €.
Etichette: MISURATO, STIMATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** nessun altro file del ramo usa questa cartella (`git grep riscv-tests-pico`: solo i suoi documenti).
- **Verificato:** `fase1/`, `fase2/` e `contratti/isa.csv` sono ancora uguali al commit `83607f9c` che la prova pretende (`git diff` vuoto).
- **NON verificato:** niente di nuovo sul motore. Il lavoro non cambia che cosa si prova.

## Cosa cambia e cosa no
| Prima | Dopo |
| --- | --- |
| `prova.py`, `guasti.py`, `avvio.S`, `nostri/`, `risultati/` | `run_tests.py`, `faults.py`, `start.S`, `ours/`, `results/` |
| `risultati/prova.txt`, `risultati/guasti.txt` | `results/run.txt`, `results/faults.txt` |
| opzioni `--lavoro`, `--scrivi` | `--work`, `--write` |
| macro `PROVA`, `PROVA_RET` di `avvio.S` | `PROGRAM`, `PROGRAM_RET` |
| `prepara_chip`, `prova_uno`, `giudica`, `verdetto`, `corri_solo_modello`, `segna_non_finita`, `controlla_sorgenti`, `controlla_elenco` | `prepare_chip`, `test_one`, `judge`, `verdict`, `run_model_alone`, `mark_unfinished`, `check_sources`, `check_list` |

**Non cambia:** i programmi provati, i commit fissati, i semi, le soglie; i nomi che vengono da `fase1` e `fase2` (`corri`, `cicli`, `mai_stretti`,
`uscita pcpi_insn`, `BancoPico.testo`, i messaggi come "ciclo 500:"): si traducono con quei pezzi. I rapporti in `gstack/` restano com'erano.

## Come si controlla
1. La prova intera e i guasti rifatti da zero con il codice nuovo, salvati in `results/`; tutti e due devono uscire con 0. Devono dare: 37 su 37 e 45 su 45 più il nostro `sltu` su tutti e due; 55.398 e 67.717 cicli; per ogni programma
   gli stessi cicli, accessi, impronta e bit di `risultati/prova.txt`; per ogni guasto lo stesso esito di `risultati/guasti.txt` (40 istruzioni: 23, 3, 14; tutti presi).
   La corsa "prima" non si rifà: i risultati salvati sono stati prodotti dallo stesso codice agli stessi commit, e sono cicli e conteggi che non dipendono dalla macchina.
2. Dopo, `gstack/07-traduzione/compare.py`: stesso albero del Python (usa il controllo di `runtime-host`), nomi uno a uno, un testo che fa da nome tradotto sempre allo stesso modo, stesse righe di
   assembler e Verilog tolti i commenti. Ogni riga dei risultati nuovi deve essere **esattamente** quella vecchia con le parole tradotte da una tabella scritta a mano, esiti compresi, tranne i secondi (e
   le ultime lettere di un messaggio che il programma taglia a 90 caratteri: le parole inglesi hanno un'altra lunghezza). Un risultato uguale al file vecchio è un errore (una copia tradotta a mano no: per questo le date dei file
   si guardano in revisione).
3. I commenti, i messaggi e i nomi rimasti in italiano dappertutto li cerca chi rivede, leggendo fianco a fianco.

**Com'è andata (MISURATO il 23/12):** prova e guasti rifatti con il codice nuovo, usciti con 0: 37 su 37 e 45 su 45 più `sltu`, 55.398 e 67.717 cicli, tutti i guasti presi (23, 3, 14).
`compare.py`: 0 differenze, 93 e 68 righe di risultati confrontate una per una.

## Dove gira
Contenitore di Claude: strumenti da installare una volta (`installa.sh`, qualche minuto, servono anche al pezzo dopo), poi 3 minuti su 4 processori (MISURATO nel lavoro di
prima). GitHub non farebbe guadagnare niente: rifarebbe la stessa installazione per 3 minuti di lavoro.

## File
Scrive solo `lab/rtl-fpga/fase5/riscv-tests-pico/` e `docs/rtl-fpga/fase5/riscv-tests-pico/`. **Piano B:** se un numero non torna, si rifà la corsa con il codice vecchio sulla
stessa macchina e si cerca la differenza; non si aggiusta il risultato atteso.

## Revisione
Un giro = skill gstack completa (1.114.0.0) e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda). Voti: critici / alti / medi / bassi. Il piano è stato rivisto insieme a quello
dell'altro pezzo (`cocotb-k0`).

| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| Piano, 1 | `plan-eng-review`: 0 / 0 / 2 / 2 PULITO | 0 / 0 / 3 / 1 PULITO | nessun errore di traduzione trovato; i rilievi, quasi gli stessi per tutti e due, erano su `compare.py`: accettava un esito cambiato, un nome lasciato in italiano, un risultato non rifatto. Corretti tutti; le correzioni le rilegge la revisione del codice, che ha davanti gli stessi file |
| Codice, 1 | `review` con tutti gli specialisti: 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 3 PULITO | solo bassi, tutti su frasi di `compare.py` e di questo piano che promettevano un po' più del vero: corretti, controllo rifatto, revisione chiusa. Per conto loro hanno anche compilato i 46 programmi con il codice vecchio e il nuovo (stessi byte) e rifatto una parte delle corse (stessi numeri) |

Dei rapporti si conserva solo questo riassunto.
