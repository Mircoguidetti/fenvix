# Revisione indipendente, giro 3 dell'innesto (`git diff before HEAD`, HEAD 7e597a09)

**Esito: pulito.** 0 CRITICI, 0 ALTI, 0 MEDI, 5 BASSI provati. Il codice nuovo fa quello che dice. Quattro bassi su cinque sono frasi nei documenti.

I miei programmi sono in `/tmp/rev/e3-work/`. Nessun file del repository è cambiato.

## Rilievi

### 1. BASSO: la regola scritta non dice più quello che fa il programma, per gli errori del generatore che non sono una cascata
- **Dove:** la frase `ORDER` in `lab/rtl-fpga/core-v4-shell/regola.py:103`, ricopiata in `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md:159` e `lab/rtl-fpga/core-v4-shell/LEGGIMI.md:67`; quasi uguale in `docs/rtl-fpga/cl-v4-clock/INNESTO.md:22`. Il codice che decide è `regola.py:276-286`.
- **I documenti dicono:** se Vivado non piazza il generatore (MMCM) e la corsa era senza `FNX_MMCM_CASCADE=1`, è SENZA NUMERI.
- **Il programma ora** lo fa solo per una coppia di due generatori.
- **Prova** (`cases.py`), corsa senza cascata: `ERROR: [Place 30-718] Sub-optimal placement for an MMCM/PLL-BUFGCE component pair` dà "NON SI DECIDE NIENTE … non si rilancia, decide Claude con gstack". La versione `before` dava "SENZA NUMERI".
- Il codice è prudente e giusto. Va corretta la frase. `regola.py --prova` non se ne accorge: controlla che i documenti abbiano la stessa frase `ORDER`, non che la frase dica quello che fa `read_run`.
- **Correzione:** in `ORDER`, nei due documenti che la ricopiano e in `INNESTO.md` scrivere "se è un generatore dietro un altro (cascata di MMCM) ed era senza `FNX_MMCM_CASCADE=1` è SENZA NUMERI; ogni altro errore dei clock ferma il programma".

### 2. BASSO: se oltre alla cascata c'è un errore di spazio, il programma consiglia lo stesso di rilanciare
- **Dove:** `core-v4-shell/regola.py:276-283`. Guarda solo gli errori che parlano di clock, gli altri non li legge.
- **Prova** (`cases.py`): `ERROR: [DRC UTLZ-1] Resource utilization: LUT as Logic over-utilized` insieme al 30-718 della cascata dà "si rilancia con FNX_MMCM_CASCADE=1 … Non conta come tentativo", senza nominare lo spazio. Lo stesso con `[Place 30-640] … requires more CLB LUTs`. Con la cascata accesa il circuito non ci starebbe comunque.
- **Limiti:** c'era già in `before`, non lo porta questa modifica. Non ho verificato che Vivado scriva mai i due errori nella stessa corsa.
- **Correzione:** consigliare la cascata solo se non c'è nessun altro errore `Place`, `Route` o `DRC UTLZ-` (a parte "Clock Placer failed"). Se c'è, fermarsi. Aggiungere il caso a `check_runs`.

### 3. BASSO: i "tempi in più" non vengono dalla corsa GitHub citata, né dai file veri con K1
- **Dove:** `docs/rtl-fpga/cl-v4-clock/RISULTATI.md:11`, prima riga "MISURATO" della sezione in cima ("sui file veri con K1: … i tempi in più … corsa GitHub 51726161447, commit 7160daa7").
- **Prova:**
  - `git log -- results/crossing_cost.txt` ha un solo commit, 3f973bcb delle 01:34. L'innesto con K1 (7160daa7) è delle 04:41;
  - il `sources.txt` di 3f973bcb usa il core `2560866e…`, che oggi è la copia `frozen/e2/fnx4_core.sv`. Il core vero è `a75171b6…`;
  - `measure_crossing.py` non è nell'elenco della corsa, `github/run.txt`.
- **I numeri però sono giusti:** ho rifatto `measure_crossing.py` sul circuito di oggi (3 min 52 s) e il risultato è identico al file salvato, riga per riga.
- **Correzione:** scrivere che i tempi in più sono misurati a parte con `measure_crossing.py` e rifatti sul circuito con K1 con lo stesso risultato.

### 4. BASSO: "I giri 1 e 2 dell'innesto hanno trovato solo casi rari nella lettura di una corsa andata male" non è vero
- **Dove:** `RISULTATI.md:93`, §4, ultimo capoverso.
- **Prova:** nei rapporti di quei giri ci sono anche
  - valori sbagliati accettati al lancio (`08` n. 3, MEDIO);
  - `memory_mask_check.py` rotto dall'innesto (`08` n. 4, MEDIO);
  - `aws=` sbagliato in una corsa arrivata in fondo: 125,3 con il limite rispettato (`08` n. 1, MEDIO);
  - due difetti dei vincoli non visti dalle prove (`08b` n. 5).
- **Correzione:** "hanno trovato soprattutto difetti nel lancio e nella lettura di una corsa, nessuno nel circuito", e nominare `memory_mask_check.py`.

### 5. BASSO: "9 kit cambiati, tutti visti" conta anche il kit di oggi
- **Dove:** `RISULTATI.md:40`, tabella della prova 9, riga `prova_clock.py`.
- **Prova:** l'uscita di `prova_clock.py` ha 9 righe `kit_clock.py`: una è "il kit di oggi: va bene", una è un kit cambiato che deve andare bene, 7 si fermano.
- **Correzione:** "9 kit: quello di oggi e uno con un altro nome accettati, 7 diversi rifiutati".

## Le prove nuove vedono il loro difetto (messo in una copia)
| Difetto | Visto da |
| --- | --- |
| `lancia.sh` spedisce sempre cascata 0 | `test_aws_finto.sh` e `test_macchina.sh mmcm_cascata` |
| `sulla_macchina.sh` accende la cascata solo con `si` | `test_macchina.sh mmcm_cascata` |
| `sulla_macchina.sh` la accende sempre | `test_macchina.sh mmcm` |
| `kit_clock.py` cambia la frase "cascade of the MMCM on" | `test_macchina.sh mmcm_cascata` |
| 14 difetti in `regola.py`: parole tolte (BUFG, clock nets), maiuscole, errori misti ignorati, "Clock Placer failed" contato, cascata già accesa ignorata, coppia riconosciuta troppo larga (2 modi), hold (6 modi) | `regola.py --prova`, 14 su 14 |
| `aws=` arrotondato a 250.0 per 0,001 ns | `prova_rapporti.py` (29 su 29) |

## Eseguito e passato
- `regola.py --prova`, `fai_aws.py --controlla`, i due `make_rtl.py --check`, `prova_rapporti.py` (29), `prova_design.py` (12), `try_constraints.py` (53, uguale al file salvato), `prova_clock.py` intero (2 + 16 + 9), `test_aws_finto.sh`, `test_macchina.sh` in tre pezzi: tutti i 21 casi.
- `regola.py --tabella` parte con Python 3.11.
- Il testo del 30-718 nella prova è quello vero: è il titolo di una domanda sul forum AMD (https://adaptivesupport.amd.com/s/question/0D54U00008Ilx1WSAR/). Tagliato a 250 caratteri, come fa la macchina, è riconosciuto.
- Hold: +0,010, 0,000, −0,001, vuoto e `inf` danno la risposta giusta. `aws` 249.9 ferma il circuito.
- Kit: quello che `INNESTO.md` §2.6 dice dei due script di AWS è giusto. `cl_mem_perf` usa lo stesso `build_level_1_cl.tcl` con la riga spenta e prende i generatori da `clk_hbm_ref`; `opt_design_pre.tcl:136` la accende.
- Numeri di `RISULTATI.md` rifatti da `tests.txt`: 493 programmi e 29 saltati per ognuna delle 5 corse, 280,7 milioni di cicli, 0 sbagliati; 16 semi da 8 milioni per la coda e 16 per il passaggio; 15.816 casi e 158 persi; 2.672 bit; 205 collegamenti. Spazio: 2.950 / 2.020 = 1,46, cioè 1,5 core. Il circuito non è cambiato da 7160daa7 (`git diff` vuoto su `core-v4-shell/rtl`).

## Non verificato
- Niente con un Vivado o con AWS veri.
- Le simulazioni di `tests.txt` e `faults.txt` non le ho rifatte: ho riletto solo le uscite.
- I lint, `space.py` e `measure_forms.py` non li ho rifatti.
