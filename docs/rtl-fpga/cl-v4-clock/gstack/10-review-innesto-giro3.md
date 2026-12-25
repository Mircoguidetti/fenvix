# Revisione gstack `review`, giro 3 dell'innesto del clock (`git diff before HEAD` sulle 6 cartelle, HEAD 7e597a09)

**Verdetto: pulito.** 0 critici, 0 alti, 0 medi, 3 bassi, tutti provati e solo nei testi. Il codice corretto fa quello che dice. Non ho corretto niente.

I percorsi senza cartella sono sotto `lab/rtl-fpga/`.

## Le correzioni del giro prima
| rilievo | esito |
|---|---|
| 09 n. 1: errore sulle regioni che nomina la rete della shell | corretto: la cascata si consiglia solo per due generatori in fila; il caso è nella prova |
| 09 n. 2, 09b n. 1: `aws=250.0` con un millesimo mancato | corretto: 249.9; se il difetto torna `prova_rapporti.py` lo vede |
| 09 n. 3, 09b n. 2: cascata accesa mai provata | corretto: rimessi i tre difetti uno alla volta (`lancia.sh`, `sulla_macchina.sh`, `kit_clock.py`), `test_macchina.sh mmcm_cascata` li vede tutti |
| 09 n. 4, 09b n. 4: parole non provate | corretto: 19 difetti su 20 visti, comprese le 10 parole tolte una alla volta. Il ventesimo (legge la prima riga di hold e non l'ultima) non conta: `rapporti.tcl` ne scrive una sola |
| 09 n. 5: Python 3.11 | corretto: `python3.11 regola.py --prova` passa |
| 09 n. 6: "come nel kit" | corretto: riletto nel kit (`build_level_1_cl.tcl` spenta, `opt_design_pre.tcl:136` accesa, `cl_mem_perf` prende `clk_hbm_ref`) |
| 09b n. 3: hold non letto | corretto: ora lo dice, anche con 324 core |
| 09b, consiglio: cascata sempre scritta al lancio | fatto: "FNX_MMCM_CASCADE acceso/spento" |

## Rilievi

### 1. BASSO: il testo della regola dice SENZA NUMERI dove ora il programma si ferma
**Dove:** `core-v4-shell/regola.py:102-104` (`ORDER`), copiato in `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md:159` e `core-v4-shell/LEGGIMI.md:67`; anche `docs/rtl-fpga/cl-v4-clock/INNESTO.md:22`.
Il testo: "se è il generatore del clock dei core (MMCM) ed era senza FNX_MMCM_CASCADE=1 è SENZA NUMERI, se no il programma si ferma". Con questa correzione è SENZA NUMERI solo l'errore fra due generatori in fila.
**Prova** (`/tmp/rev/g3-work/reg.py`), cascata spenta, `ERROR: [Place 30-575] Sub-optimal placement for a clock-capable IO pin and MMCM pair.`: risposta "NON SI DECIDE NIENTE … non si rilancia, decide Claude con gstack". La prova del progetto pretende lo stesso per `x is a MMCME4_ADV`. `documents_agree` confronta i documenti con `ORDER`, non con il programma, quindi non se ne accorge.
**Limite:** il programma sbaglia dalla parte prudente, non fa spendere.
**Correzione:** nei quattro posti scrivere "se è il passaggio da un generatore di clock all'altro (Sub-optimal placement … MMCM-…-MMCM) ed era senza…".

### 2. BASSO: RISULTATI dice che i giri 1 e 2 hanno trovato "solo casi rari nella lettura di una corsa andata male". Non è così
**Dove:** `docs/rtl-fpga/cl-v4-clock/RISULTATI.md:93`.
**Prova:** in `gstack/08-review-innesto-giro1.md` il rilievo 1 (medio) è il numero `aws=` sbagliato anche per un circuito **buono** (limite 8 ns, margine +0,02: scritto 125,3); il 3 (medio) è `lancia.sh` che accetta valori sbagliati, prima della corsa; il 4 (medio) è "l'innesto ha rotto `memory_mask_check.py`". Tre medi su quattro non sono la lettura di una corsa andata male.
**Correzione:** "nessun difetto nel circuito; quasi tutti nella lettura dei rapporti, più un valore sbagliato accettato al lancio e una prova di K1 rotta dall'innesto (corretta)".

### 3. BASSO: `results/forms.txt` ha ancora il core di prima di K1
**Dove:** `cl-v4-clock/results/forms.txt:10`. RISULTATI (riga 11) presenta le uscite di `results/` come quelle dei file veri con K1.
**Prova:** rifatto `measure_forms.py`: cambia solo quella riga. Salvato: core 4,72 / 5,42 / 6,12 ns, rapporto 0,84 / 0,96 / 1,07. Adesso: 5,02 / 5,82 / 6,62, rapporto 0,79 / 0,90 / 0,99. `space.txt`, aggiornato in questo giro, ha già i numeri nuovi: i due file si contraddicono. I numeri di RISULTATI presi da qui (5,8 %, 7,2 %, circa 2 %) restano giusti.
**Correzione:** `measure_forms.py --save`. Lo 0,84-1,07 di `PIANO.md:31` va con i 229,9 MHz del core di prima: basta dirlo.

## Numeri di RISULTATI controllati
Tornano con i file: 271 programmi (300 meno 29), 493 per frequenza (494 dove si contano quelli del registro 0x34), 281.195.868 cicli, 0 sbagliati; 16 semi da 8 milioni, due volte; 15.816 casi e 158; 2.672 bit, 36, 25, 21 su 21; 205 e 7.071; 53 casi; spazio; tutte e due le tabelle dei tempi; 12, 29, e 2 + 16 + 9 delle prove dei comandi; i voti dei giri 1 e 2. Il circuito non è cambiato da 7160daa7 (`git diff` vuoto su `rtl/`).
`crossing_cost.txt` era stato misurato prima di K1: rifatto adesso, è uguale riga per riga. Quindi la frase "sui file veri con K1" è vera.
I segni @…@ e la quarta parte di `faults.txt` non sono contati, come chiesto. I "21 casi su 21" di `test_macchina.sh` non li ho rifatti.

## Cosa ho letto
I rapporti 08, 08b, 09, 09b e l'inizio del 07; tutto il diff delle correzioni; `regola.py` dalla lettura della corsa alle sue prove; la fine di `rapporti.tcl`; i pezzi di `sulla_macchina.sh`, `lancia.sh`, `kit_clock.py`, `test_macchina.sh` toccati; `INNESTO.md`; `RISULTATI.md`; i file di `results/`; gli script del kit. Del lavoro intero (`base..HEAD`) non ho riletto il circuito.

## Cosa ho eseguito (tutto passato)
- `regola.py --prova` (Python 3.13 e 3.11), `fai_aws.py --controlla`, `make_clock.py --check`, `make_rtl.py --check` (scambio e clock).
- `prova_rapporti.py`, `prova_design.py`, `prova_clock.py` intero con una copia del kit vero, `try_constraints.py` (uguale al file salvato).
- `measure_crossing.py` (uguale), `measure_forms.py` (rilievo 3).
- 20 difetti in `regola.py` (`mreg.py`), 3 nel percorso della cascata (`mut.sh`), 7 errori di Vivado (`reg.py`).
- Non rifatti: `test_macchina.sh` e `test_aws_finto.sh` interi, `memory_mask_check.py`, `space.py`, i 271 programmi, i guasti. Niente con un Vivado vero.

## Skill gstack
- `review` in sola lettura. La skill ha uno specialista solo, `cross-cutting`: fatto da me. Nessun danno che non si annulla.
- Seconda voce: Codex non installato (controllato), quindi manca. Il revisore esterno va lanciato a parte.
- Gate edits: none: `gstack-gate-diff` non segnala niente nelle sei cartelle (i pezzi che elenca sono del lavoro unito da altri).
- Non fatti, come chiesto: registro delle revisioni e telemetria. `precision gate` non serve: 0 critici.
