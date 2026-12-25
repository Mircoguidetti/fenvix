# Revisione indipendente: `git diff before...HEAD` in /tmp/rev/e2 (HEAD 274a1fbe)

**Esito: pulito.** 0 CRITICI, 0 ALTI, 0 MEDI, 4 BASSI provati.
La modifica fa quello che dice. I punti del giro 1 che ho riprovato risultano corretti. I 4 bassi non bloccano la sintesi.

I percorsi sono sotto `lab/rtl-fpga/`. I miei programmi di prova sono in `/tmp/rev/e2-work/`.

## Rilievi provati

### 1. BASSO: `aws=` può dire 250.0 anche se il clock di AWS non è rispettato, per 1-3 millesimi di ns
- **Dove:** `core-v4-shell/aws/rapporti.tcl:350`. Il numero è arrotondato a un decimale, e `regola.py` (`not_usable`, riga 151) guarda solo se è almeno 250.
- **Prova:** `aws.py` esegue la procedura vera `regola` in Tcl.

| limite | margine | `aws=` scritto |
|---|---|---|
| 4 ns | -0,001 | 249.9 (giusto) |
| 5, 6, 8, 10 ns | -0,001 | **250.0** |
| 16 ns | -0,003 | **250.0** |

  Con la riga del caso 8 ns / -0,001 e `post_route.VIOLATED`, `regola.py` risponde "V4 fino a 200 MHz: si tiene il core v4", senza dire che il circuito non si può usare.
- **Limite:** succede solo se il percorso peggiore ha un limite sopra i 4 ns circa. Se nella shell capiti davvero si vede solo con Vivado vero.
- **Correzione:** se il margine è negativo, scrivere al più 249.9: `min(249.9, 250.0 * $req / ($req - $sl))`. Aggiungere il caso `(8, -0.001, '249.9')` a `prova_rapporti.py:411`.

### 2. BASSO: nessuna prova segue `FNX_MMCM_CASCADE=1` dal lancio fino alla risposta
- **Dove:** `aws/test_aws_finto.sh:245` prova solo i valori sbagliati e la riga 262 solo lo 0. Il caso `mmcm` di `aws/test_macchina.sh` gira solo senza cascata. `regola.py:400` usa una copia a mano del testo di `kit_clock.py:78`.
- **Prova:** in una copia ho messo insieme tre difetti e ho rigenerato i file:
  - `lancia.sh` spedisce sempre `FNX_MMCM_CASCADE=0`;
  - `sulla_macchina.sh` accende la cascata solo con `= si`;
  - `kit_clock.py` scrive un altro testo al posto di "cascade of the MMCM on".

  Passano tutte: `fai_aws.py --controlla`, `regola.py --prova`, `test_aws_finto.sh`, `test_macchina.sh passa mmcm fino_opt`, `prova_clock.py` intero.
- **Perché conta:** con il primo o il secondo difetto si ripaga una corsa con la cascata spenta. Con il terzo la regola consiglia di nuovo di accenderla.
- **Il codice consegnato è giusto:** `FNX_MMCM_CASCADE=1 bash aws/test_macchina.sh mmcm` arriva a "FNX_MMCM_CASCADE=1 c'era già … non si rilancia". Il test segna FALLITO solo perché si aspetta l'altro caso.
- **Correzione:** in `test_macchina.sh` un caso `mmcm_cascata` con la variabile a 1, che aspetti "c'era già"; in `test_aws_finto.sh` il controllo dello user-data con 1.

### 3. BASSO: se il tempo di hold non si riesce a leggere, la risposta non lo dice
- **Dove:** `regola.py:287` (`hold_note`) e `aws/rapporti.tcl:366-371`, dove l'errore è un `avviso` che non conta in `errori=`.
- **Prova:** `cons.py`, caso `noread`. Una corsa con `FNX|rapporti_errore|tempi_tutto|…` e nessuna riga `FNX|tempi_tutto|hold` riceve la risposta normale, senza una parola sull'hold. Chi legge pensa che sia a posto.
- **Correzione:** se nel file non c'è nessuna riga `tempi_tutto|hold`, scrivere "hold non letto: si guarda tempi.rpt prima di usare il circuito".

### 4. BASSO: il riconoscimento degli errori dei clock ha un buco, e quasi nessuna sua parola è provata
- **Dove:** `regola.py:207` (`CLOCK_PLACE`) e i casi a `regola.py:398-406`.
- **Prova a:** la riga `ERROR: [Place 30-99] Placer failed with error: 'IO Clock Placer failed'`, da sola, è letta come "NON RIESCE", cioè contro la v4. Con conto 1 dice "strada B". Il motivo è che l'espressione cerca `placer` minuscolo. Il testo è vero: https://blog.csdn.net/yundanfengqing_nuc/article/details/88236742
- **Limite:** in quell'esempio la riga arriva insieme a `[Place 30-574] … BUFG`, che è riconosciuto. Da sola non l'ho trovata.
- **Prova b:** ho tolto una alla volta `MMCM`, `BUFG`, `u_clock`, `clk_core`, `clk_main_a0`, `clk_hbm_ref`, e insieme `net|placer`. `regola.py --prova` passa tutte e 7 le volte (`mutate.py r`).
- **Correzione:** riconoscere anche `IO Clock Placer`, ma senza contarlo nel controllo "tutti nominano MMCM" (riga 276): se no l'errore MMCM con questa riga accanto perderebbe il consiglio giusto. Aggiungere a `--prova` un caso per ogni parola.

## Un consiglio, non un difetto
Se si scrive `FNX_MMCM_CASCADE=1` senza `export`, `lancia.sh` parte con 0 e non dice niente (provato). Le altre misure, se mancano, fermano il lancio. Basterebbe scrivere sempre "cascata: accesa" o "cascata: spenta" nella riga `taglia:`.

## Cosa ho provato e regge
- **Errori di Vivado con testi pubblici.** Risposte giuste per:
  - 30-718 MMCM/PLL-BUFGCE-MMCM/PLL (forum AMD), con e senza cascata;
  - 30-678 "Cannot find an available clock routing track" (repost.aws e aws-fpga #620);
  - 30-838 "clock nets need to use the same clock routing resource" (repost.aws);
  - 30-640 e 30-99 "Implementation Feasibility check failed" (finn #34) e 30-487 con pblock (gruppo FireSim): restano NON RIESCE, come devono.
- **Testi cambiati dalla console:** 6 corse per 13 modi (fine riga, tabulazioni, spazi doppi, spazi speciali, righe spezzate, segno meno diverso…). La risposta è la stessa oppure "NON SI DECIDE NIENTE", mai un'altra.
- **Valori di lancio sbagliati:** `si`, `true`, `2`, `01`, ` 1`, `$(id)` fermano il lancio prima di chiamare AWS.
- **Le prove nuove vedono il loro difetto:**

| difetto messo in una copia | visto |
|---|---|
| ritardo controllato in una sola direzione (due casi) | sì |
| ASYNC_REG non guardato su `meta_reg`, o su `settled_reg` | sì |
| controllo del valore di `FNX_MMCM_CASCADE` tolto | sì |
| cascata già accesa ignorata | sì |
| errori misti trattati come solo MMCM | sì |
| hold positivo segnalato, o avviso tolto a 324 core | sì |
| soglia di AWS abbassata a 240 | sì |
| i 28 difetti di `prova_rapporti.py`, compresi i 2 nuovi su `aws` | sì |

- **Prove del progetto eseguite, tutte passate:** `fai_aws.py --controlla`, `regola.py --prova`, `try_constraints.py` (53 casi), `prova_rapporti.py`, `test_aws_finto.sh`, `make_rtl.py --check` (scambio e clock).
- **`memory_mask_check.py`:** la parte corretta funziona. Con 2 x 2 core e maschera 5 conta 2, 1, 2, 1 URAM, come a mano.

## Cosa NON ho verificato
- Niente con un Vivado vero.
- `memory_mask_check.py` intero (12 minuti, vietato). `results/memory_mask.txt` non è cambiato in questa modifica.
- `test_macchina.sh` e `prova_clock.py`: sul codice consegnato ho eseguito solo il caso `mmcm` con la cascata accesa. I casi `passa`, `mmcm`, `fino_opt` e `prova_clock.py` intero li ho eseguiti sulla copia con i tre difetti del rilievo 2.
- Le pagine del forum AMD non si aprono da qui: del 30-718 ho letto il testo nel titolo della ricerca.

Nessun file del repository è stato cambiato (`git status` vuoto).
