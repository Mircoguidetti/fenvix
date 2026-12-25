# Revisione gstack `review`, giro 2 dell'innesto del clock (`git diff before...HEAD`, HEAD 274a1fbe)

**Verdetto: pulito.** 0 critici, 0 alti, 1 medio, 5 bassi, tutti provati. In più una segnalazione da decidere prima di spendere. Non ho corretto niente.

I percorsi senza cartella sono sotto `lab/rtl-fpga/`.

## Le correzioni del giro prima
| rilievo | esito |
|---|---|
| 08 n. 1, 08b n. 3: `aws=` con limiti diversi da 4 ns | corretto (resta il basso 2) |
| 08 n. 2, 08b n. 1: cascata già accesa | corretto: "non si rilancia, decide Claude con gstack" |
| 08b n. 2: errori dei clock senza MMCM | corretto per 30-678 e 30-838; il contrario è il medio 1 |
| 08 n. 3: valori sbagliati di `FNX_MMCM_CASCADE` | corretto: `si` si ferma prima di AWS; vuoto, 0 e 1 arrivano giusti nello user-data (resta il basso 3) |
| 08 n. 4: `memory_mask_check.py` | corretto leggendo il codice; la prova (12 min) non l'ho rifatta |
| 08 n. 5: hold | corretto: avviso con 64 core e con altre taglie |
| 08 n. 6, 08b n. 4: taglia diversa da 64 | corretto |
| 08b n. 5: due difetti non visti dalle prove | corretto: rimessi in una copia, ora `try_constraints.py` li vede tutti e due |

## Rilievi

### 1. MEDIO: un errore sulle regioni di clock che nomina la rete della shell fa rilanciare a pagamento
**Dove:** `core-v4-shell/regola.py:276`, `if all('MMCM' in x for x in clocks) and not cascade`.

Il programma cerca la parola MMCM in tutta la riga, anche dentro il nome di una rete. Il clock che entra nel nostro generatore viene dalla rete della shell `WRAPPER/IO_SHIM/MMCM_CLK_HBM_REF/inst/clk_out1` (nome scritto nel kit, `mmcm_cascade.xdc:22`).

**Prova** (`/tmp/rev/g2-work/cases.py`), stesso errore con due nomi di rete:

| `ERROR: [Place 30-678] Failed to do clock region partitioning: Cannot find an available clock routing track for clock net …` | risposta |
|---|---|
| `WRAPPER/IO_SHIM/clk_hbm_ref` | "non si rilancia, decide Claude con gstack" (giusto) |
| `WRAPPER/IO_SHIM/MMCM_CLK_HBM_REF/inst/clk_out1` | "**si rilancia con FNX_MMCM_CASCADE=1** … Non conta come tentativo" |

Il testo dell'errore è vero ([repost.aws](https://repost.aws/questions/QU4J0sFOtDTi-9a4lBS66onw/error-place-30-678-failed-to-do-clock-region-partitioning)). `INNESTO.md` §2.6 dice che per le regioni di clock il programma si ferma. Non verificato: che Vivado nomini proprio quella rete.

**Correzione:** consigliare la cascata solo se l'errore parla del posto fra due pezzi, per esempio `Sub-optimal placement for an? .*MMCM.* pair`. Aggiungere questo caso a `check_runs`.

### 2. BASSO: un limite di due periodi mancato di 1 ps diventa `aws=250.0`
**Dove:** `core-v4-shell/aws/rapporti.tcl:350`, arrotondamento a un decimale.

**Prova** (`/tmp/rev/g2-work/aws.tcl`, procedura vera): margine −0,001 ns con limite 8 ns → `aws=250.0`, cioè rispettato. Con limite 4 ns → 249.9 (giusto). Con limite 16 ns e −0,003 → 250.0.

**Correzione:** se il margine è negativo, scrivere al più 249.9.

### 3. BASSO: nessuna prova lancia con `FNX_MMCM_CASCADE=1`
**Dove:** `core-v4-shell/aws/test_aws_finto.sh:245,262`, `test_macchina.sh`, `regola.py:275,400`.

**Prova:** la ricerca di `CASCADE=1` nelle prove non trova niente. Si provano solo i valori sbagliati e lo 0. `test_macchina.sh` non nomina la variabile. `prova_clock.py` prova `kit_clock.py` da solo. Se si rompe il passaggio in `lancia.sh:124` o `sulla_macchina.sh:129`, la seconda corsa pagata è uguale alla prima. In più `regola.py` riconosce la cascata dalla frase "cascade of the MMCM on", ricopiata a mano nella prova: se `kit_clock.py:78` cambia frase, torna il rilievo del giro prima. Oggi il codice è giusto: `lancia.sh` con 1 scrive 1.

**Correzione:** un caso con 1 in `test_aws_finto.sh` e uno in `test_macchina.sh`, che controlli la riga `FNX|clock_kit` e la dia a `regola.py`.

### 4. BASSO: `regola.py --prova` non protegge le parole nuove
**Dove:** `regola.py:207` e `:400-412`.

**Prova** (`/tmp/rev/g2-work/mut.py`): un difetto alla volta in una copia; con questi 7 la prova passa lo stesso:
- tolto dalla ricerca `BUFG`;
- tolto `u_clock`;
- tolto `clk_core`;
- tolto `region`;
- tolto `net` (è l'unica parola che riconosce il 30-838 vero, "The following clock nets need to use the same clock routing resource");
- l'avviso di hold legge anche la riga di setup: ogni corsa con tempi non rispettati direbbe "non funziona a nessuna frequenza";
- l'avviso di hold esce anche senza numeri.

Altri 3 difetti sono visti. I due testi di prova contengono più parole insieme, quindi una copre l'altra.

**Correzione:** un testo per parola, con il 30-838 vero, e una corsa con setup negativo e hold positivo.

### 5. BASSO: `regola.py` non parte più con Python 3.11 o più vecchio
**Dove:** `regola.py:278` e `:310`, barra rovesciata dentro una f-string.

**Prova:** `python3.11 regola.py --tabella` dà `SyntaxError: f-string expression part cannot include a backslash`. La versione `before` funziona. Con 3.12 e 3.13 va, quindi qui e su GitHub (ubuntu-24.04) non si vede. La macchina di AWS non lancia `regola.py`.

**Correzione:** preparare i due pezzi di testo prima della f-string.

### 6. BASSO: "come nel kit" è vero solo per metà
**Dove:** `docs/rtl-fpga/cl-v4-clock/INNESTO.md` §2.6, il motivo per tenere la cascata spenta.

**Prova:** il kit ha due strade. Quella che usiamo (`build_level_1_cl.tcl:61-62`) ha la riga spenta. L'altra, `hdk/common/shell_stable/hlx/build/scripts/subscripts/opt_design_pre.tcl:135-136`, la accende: "Allowing for clk_wiz instances connected in the CL", `set_property CLOCK_DEDICATED_ROUTE ANY_CMT_COLUMN [get_nets WRAPPER/IO_SHIM/clk_hbm_ref]`. È proprio il nostro caso, un generatore nella CL.

**Correzione:** scriverlo in §2.6 e rifare la scelta con questo dato.

## Da decidere prima di spendere (non è un rilievo provato)
Visto il punto 6, conviene valutare `FNX_MMCM_CASCADE=1` già alla prima corsa. Se serviva ed è spenta, la corsa si ferma al piazzamento, con la sintesi già pagata. Le due strade usano nomi di rete diversi (`clk_hbm_ref` e `MMCM_CLK_HBM_REF/inst/clk_out1`): quale valga nella shell vera non l'ho potuto verificare senza Vivado e senza il file della shell.

## Cosa ho letto
Le due revisioni del giro 1; `INNESTO.md`; `PIANO-sintesi-v4.md` fino a §4; tutto il diff delle correzioni; interi `regola.py` (fino alle prove dei casi), `rapporti.tcl`, `sulla_macchina.sh`, `lancia.sh`, `kit_clock.py`, `check_crossings.tcl`, `make_clock.py`, `fnxk_clock.sv`; gli script del kit. Del lavoro intero (`base...HEAD`) ho visto l'elenco dei file e questi, non riletto il resto del circuito.

## Cosa ho eseguito
- Passate: `regola.py --prova`, `fai_aws.py --controlla`, `fai_ponte.py --controlla`, `make_clock.py --check`, `make_rtl.py --check` (scambio e clock), `prova_rapporti.py` (28 errori visti), `try_constraints.py` (53 casi, uguali al file salvato), `prova_clock.py` con il kit vero, i tre lint.
- `lancia.sh` con solo user-data e cascata vuota, 0, 1, `si`.
- 10 difetti messi in `regola.py`, 2 in `check_crossings.tcl`.
- Non rifatte: `memory_mask_check.py`, `test_macchina.sh`, `test_aws_finto.sh`, `prova_design.py`, simulazioni. Niente con un Vivado vero.

## Skill gstack
- `review`, solo lettura. Questa versione della skill ha uno specialista solo, `cross-cutting`: fatto da me, senza altri agenti come chiesto. Nessun danno che non si annulla.
- Seconda voce: Codex non installato, quindi manca. Il revisore esterno va lanciato a parte.
- Gate edits: none: `gstack-gate-diff` non segnala prove allentate; la prova ASYNC_REG è stata divisa in due, più severa.
- La skill segna "CRITICAL" ogni difetto concreto; qui valgono i voti chiesti (il medio 1 è passato dal suo `precision gate`). Il registro delle revisioni di gstack non è stato scritto, perché sta fuori dalle cartelle permesse; `gstack-gate-diff` ha però lasciato un suo file in `/root/.gstack`.
