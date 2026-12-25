# Revisione indipendente, lavoro E3 (`git diff base...HEAD` in /tmp/rev/e)

**Esito: pulito.** 0 CRITICI e 0 ALTI provati; 2 MEDI, 3 BASSI. In più una segnalazione non provata (la cascata degli MMCM), da decidere prima di spendere.

La modifica fa quello che i requisiti chiedono. Contro il kit vero e il Vivado finto non ho trovato niente che impedisca alla prossima sintesi di partire o di essere letta bene nei casi normali; con un Vivado vero non è provato. I due MEDI riguardano solo una corsa in cui Vivado non riesce a piazzare i clock.

## Rilievi provati

### 1. MEDIO: se la cascata è già accesa, la regola dice di rilanciare la stessa corsa a pagamento
- Dove: `lab/rtl-fpga/core-v4-shell/regola.py:265-266`.
- Prova (`python3 -B /tmp/rev/e-work/reg.py`, caso A): corsa con la riga `FNX|clock_kit|... cascade of the MMCM on` e `ERROR: [Place 30-718] Sub-optimal placement for an MMCM-BUFGCE-MMCM cascade pair`. Risposta: "si rilancia con FNX_MMCM_CASCADE=1 / SENZA NUMERI: ... si rilancia, con un sì di Mirco. Non conta come tentativo".
- Perché conta: la corsa era già con FNX_MMCM_CASCADE=1. Il consiglio porta a ripagare la stessa corsa, e non essendo un tentativo contato nessun limite la ferma.
- Correzione: leggere la riga `clock_kit`. Se la cascata era accesa, dire "era già accesa: non si rilancia uguale, decide Claude con gstack". Aggiungere il caso a `--prova`.

### 2. MEDIO: un errore di piazzamento dei clock che non nomina MMCM è contato contro il v4
- Dove: `regola.py:265` (cerca solo `ERROR: \[Place .*MMCM`).
- Prova (stesso comando, caso B): `ERROR: [Place 30-678] Failed to do clock region partitioning: failed to resolve clock partition contention for clock source clk_core`, con 1 sintesi rifatta. Risposta: "NON RIESCE: strada B".
- Perché conta: si abbandona la strada per un problema dei clock, non del core. L'errore 30-678 esiste davvero sulle FPGA di AWS (repost.aws, domanda QU4J0sFOtDTi-9a4lBS66onw, risolta piazzando i BUFGCE). La revisione del piano (`docs/rtl-fpga/cl-v4-clock/gstack/07-piano-innesto-gstack.md:78`) chiedeva di riconoscere "MMCM, BUFG o `u_clock`": è stato fatto solo MMCM.
- Correzione: riconoscere anche BUFG, `u_clock`, `clk_core` e "clock region partitioning" e rispondere SENZA NUMERI. Il consiglio della cascata va dato solo per l'errore MMCM-MMCM. Aggiungere i casi a `--prova`.

### 3. BASSO: `aws=` è sbagliato per i percorsi con requisito diverso da 4 ns
- Dove: `lab/rtl-fpga/core-v4-shell/aws/rapporti.tcl:129` (`mhz`) e `:168` (`lato_aws`): calcola 1000/(requisito - slack).
- Prova (`/tmp/rev/e-work/aws.tcl`, che esegue le procedure vere con un percorso finto):

| requisito | slack | `aws=` scritto | corretto |
|---|---|---|---|
| 4 ns | +0,05 | 250.0 | 250 |
| 8 ns (due cicli) | +0,05 (rispettato) | **125.8** | 250 |
| 2 ns (mezzo ciclo) | -0,30 (violato) | **250.0** | 217,4 |

- Limite: non ho potuto verificare se il percorso peggiore di `clk_main_a0` sia mai di questo tipo, perché serve una corsa vera di Vivado. Per questo è BASSO.
- Correzione: partire dallo slack: 250 se slack >= 0, altrimenti 250 * requisito / (requisito - slack). Con requisito 4 ns dà lo stesso numero di oggi; con 2 ns e -0,30 dà 217,4.

### 4. BASSO: con un numero di core diverso da 64 non si dice che il circuito non si può usare
- Dove: `regola.py:289`; il testo `UNUSABLE` (riga 118) lì non è usato.
- Prova (`reg.py`, caso C): 324 core, `aws=215.0`, `passaggio=lento`. La risposta elenca i clock e poi "NON SI DECIDE NIENTE CON LA TABELLA", senza dire che il circuito non si può usare. INNESTO §3.2 e PIANO-sintesi-v4 §4 dicono che non si può usare "qualunque sia il core".
- Correzione: aggiungere quella frase anche in questo ramo.

### 5. BASSO: due difetti di `check_crossings.tcl` non sono visti dalle prove
- Dove: `lab/rtl-fpga/cl-v4-clock/aws/try_constraints.py:82` e `:84`; `fake_vivado.tcl:11` e `:57` (uno slack solo per tutte e due le direzioni).
- Prova: su una copia in `/tmp/rev/e-work/mut` ho messo un difetto alla volta. In entrambi i casi `try_constraints.py` dice "ALL PASSED: 50 cases":
  - `check_crossings.tcl:84`, ritardo controllato solo da `clk_main_a0` a `clk_core`;
  - `check_crossings.tcl:42`, ASYNC_REG controllato solo su `settled_reg` e non su `meta_reg`.
- Il codice consegnato è giusto: manca solo la prova che lo protegge.
- Correzione: uno slack per direzione nel Vivado finto, e un caso con ASYNC_REG tolto solo da `meta_reg`.

## Segnalazione non provata: cascata degli MMCM spenta di base
- Dove: `lancia.sh:122`, `sulla_macchina.sh:129` (`FNX_MMCM_CASCADE` vale 0).
- Fatti: UG949 dice che di base il buffer globale e l'MMCM devono stare nella stessa regione di clock, e che per regioni non adiacenti in verticale serve `CLOCK_DEDICATED_ROUTE ANY_CMT_COLUMN`. Il file del kit `mmcm_cascade.xdc` si definisce "workaround for MMCM cascading when using AWS_CLK_GEN IP", ma il kit lo lascia commentato (`build_level_1_cl.tcl:61-62`).
- Non provato: se senza cascata il piazzamento fallisca davvero. Senza Vivado non si può sapere, quindi non è un rilievo. Il piano l'ha lasciata spenta sapendolo.
- Consiglio: decidere prima del lancio se accenderla subito. Se manca e serviva, la corsa si ferma al piazzamento, dopo aver già pagato la sintesi.

## Cosa ho verificato
- **Passate, eseguite da me:** `make_rtl.py --check` (scambio e clock), `fai_ponte.py --controlla`, `fai_aws.py --controlla`, `make_clock.py --check`, `regola.py --prova`, `prova_rapporti.py`, `try_constraints.py` (50 casi), `lint_f2.sh`, `lint.sh` di cl-v4-exchange e cl-v4-clock (passaggio acceso e spento), `stima_yosys.py` su `scambio`.
- **`prova_clock.py` con il kit vero:** solo il caso 212,5 MHz, passato.
- **Passaggio fra i clock:** `run_tests.py --quick wires connections crossing`: 4 semi da circa 1 milione di cicli l'uno, 0 errori; 2672 bit passano da un clock all'altro, 0 fuori posto. Anche leggendo il codice di controllo, code, svuotamento e reset non ho trovato difetti.
- **Kit vero (solo letto):** percorsi e testi che `kit_clock.py` cambia corrispondono; i file inclusi sono copiati da `encrypt.tcl`.
- **Documenti AMD:** UG835 (`get_clocks -of_objects`, `report_bus_skew`, `write_xdc`), UG903 (`set_clock_groups` vince su `set_max_delay`, quindi toglierlo è giusto; il bus skew è ottimizzato solo da `route_design`), UG949 (clock dedicati).
- **MMCM:** moltiplicatore da 2 a 128 e divisore da 1 a 128 (UG974), oscillatore interno da 800 a 1600 MHz (DS923). Le 65 frequenze a decimi di MHz che `make_clock.py` accetta fra 170 e 250 sono tutte esatte e dentro questi limiti.

## Cosa NON ho verificato
- Niente con un Vivado vero: qui non c'è.
- Non ho rifatto le simulazioni lunghe, `test_macchina.sh`, `test_aws_finto.sh`, `prova_design.py`, `run_faults.py` e le altre frequenze di `prova_clock.py`.
- Il passo di 1/8 del moltiplicatore e del divisore: UG974 non lo riporta e UG572 non l'ho aperto. A 200 MHz non conta (numeri interi: 16 e 8).
- `RISULTATI.md` ignorato, come chiesto.

Nessun file del repository è stato cambiato (`git status` vuoto).
