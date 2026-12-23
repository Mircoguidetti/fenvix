# G1-G2, revisione gstack, giro 20 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill: router `gstack`, poi `review`).
Bersaglio: `git diff f02762d8 96917f2e -- lab/rtl-fpga/g1-g2` (11 file, 163 righe in più e 41 in meno: `genera.py`,
`programma.py`, `prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`, i file nuovi
`chip/macro_header/cfg_mh.vh`, `chip/macro_header/macro_header.v`, `chip/macro_verilator.v`,
`banco/tb_macro_header.sv`, `banco/tb_macro_verilator.sv`). Ho controllato che il diff letto sia questo
(`git diff --stat`) e che `g1-g2` nella cartella di lavoro sia uguale a `96917f2e` (`git diff 96917f2e HEAD` vuoto).

Prove in `/home/claude/agw/rev-g19-gstack20/`: `script/corri.sh NOME TOP CHIP BANCO` (è `corri.sh` del giro 19:
prima `genera.py` di serie, poi chip + banco e guscio + banco in Verilator 5.054 con le opzioni di `prova_vecchio.sh`;
`ORD=tb` compila il banco prima; `VLX` dà opzioni o file in più prima degli altri; `QUI` sceglie il codice). Il codice di
`f02762d8` è in `vecchio/` (`git archive`; `fase1` e `fase2` sono collegamenti, il diff non li cambia). Chip miei in
`c/`, uscite in `p/` e `o/`. `libmotore.so` rifatta da `fase2/modello/motore.cpp` come fa `prova_vecchio.sh`. Non ho
cambiato nessun file del repository tranne questo. Cartelle `obj-*` cancellate. `rifai_g12.sh` intero non l'ho rifatto:
ho letto la corsa in `/home/claude/agw/g19r1`.

Come è andata la skill:
- Ho seguito le sezioni della modalità full, tranne le parti legate a una PR (coda delle versioni, correzioni: qui
  si legge e basta). Gli strumenti della skill (`gstack-gate-diff`, `gstack-review-precision select`) guardano tutto il
  ramo da `f02762d8` (anche altre cartelle, 16.080 righe), non solo `g1-g2`: le righe della scansione dei file di prova
  sono di altre cartelle. Per `g1-g2` ho letto io il diff di `prova_vecchio.sh` e `rifai_g12.sh`: in `prova_vecchio.sh`
  si aggiungono 2 controlli e una voce al ciclo dei confronti e non se ne toglie nessuno; in `rifai_g12.sh` cambia solo
  il commento dei tempi.
- Gli specialisti non sono partiti come agenti separati: qui non c'è lo strumento Agent. Ho fatto io i loro controlli
  (sezione 5).
- Voce esterna della skill: `gstack-codex-probe` dice `CODEX_MODE: not_installed`. Per la regola del progetto il
  revisore esterno lo lancia a parte chi mi ha lanciato.

## Esito: NON PULITO (0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 0 |
| BASSO | 1 (B1) |

In breve:
- I rilievi del giro 19 erano veri: li ho rifatti con il codice di `f02762d8`. Con il codice di oggi sono sistemati
  (sezione 1).
- **A1 (ALTO).** Da questo giro una "guardia" può avere anche un valore. Così la forma comune del valore di serie,
  `` `ifndef X `` / `` `define X valore `` / `` `endif ``, viene presa per la guardia di un include e non viene più
  controllata. Un banco che dà un altro valore (`+define+X=...`, o un file compilato prima) cambia il chip e non il
  guscio: valori diversi, e il guscio si costruisce. Con il codice di `f02762d8` il guscio non si costruiva.
- **B1 (BASSO).** `RISULTATI.md` dice ancora "PicoRV32 ha 15 macro controllate". Nel file dei risultati di questo giro
  sono 12.

## 1. I rilievi del giro 19 erano corretti? (rifatti)

Con il codice vecchio ho usato i chip dei revisori del giro 19 (`p/02-giro19-vecchio.txt`). Con il codice di oggi ho
usato gli stessi chip più quelli nuovi del repository (corsa `g19r1`).

| rilievo | codice `f02762d8` | codice di oggi (`96917f2e`) |
|---|---|---|
| M1 gstack: banco compilato prima che include lo stesso header (`rev-g18-gstack19/c/inc/sh.v`, `tb_sh.sv`, `ORD=tb`) | chip `5 cicli, q 51`; guscio non costruito, `..._CFG_FAST_e_definita_nel_banco...` | nessuna macro controllata; chip e guscio `5 cicli, q 51` |
| M1 gstack, prova 2: due chip con lo stesso header (`sh` + `sh2` + `tb_due.sv`) | (giro 19: guscio di `sh2` fermo) | chip e guscio `q1 51 q2 51` |
| M1 gstack, prova 3: guardia con un valore (`g1.vh`, `gv.v`, banco prima) | (giro 19: fermo, `G1_VH`) | nessuna macro controllata; chip e guscio `5 cicli, q 51` |
| MEDIO 1 esterno: pacchetto del banco prima, con lo stesso header (`rev-g18-est19/c/hdr/hc.v`) | chip `q 13 ...`; guscio non costruito, `..._USA_PIU_e_definita_nel_banco...` | chip e guscio `q 13 (passo 03) ...` |
| MEDIO 2 esterno: `` `ifdef VERILATOR `` (`c/vl.v`) | di serie `genera.py` si ferma al confronto (`interprete 0x54, verilator 0x53`); con `--senza-confronto` chip `q 11 ... 41`, guscio `q 12 ... 32` | `VERILATOR` data al convertitore: chip e guscio `q 11 ... 41`; nel guscio `` `ifndef VERILATOR `` → fermo |
| BASSO gstack: SIGTERM già bloccato ereditato (`bloccato_exec.py` + `genera.py` su `cf.v`) | uscita 143, nessun file | uscita 0, guscio scritto; con `maschera.py`: dopo `fnx_e_rapporto` SIGTERM ancora bloccato e in attesa |
| SIGTERM durante la copia (giro 18), rifatto con un chip da 150 MB (`spara.py`), 2 volte | - | uscita 143, nessuna copia rimasta 2 su 2 (il file da 150 MB l'ho cancellato) |
| BASSO esterno: il banco definisce la guardia dell'header (`tb_cfg_suo.sv`) | - | chip `q 10`, guscio `q 13`: è il limite scritto in `RISULTATI.md` r. 322-324 |
| `chip/macro_verilator.v` in un altro preprocessore | - | `circt-verilog -E g19r1/.../guscio_mv.sv`: `error: unknown macro ... FNX_GUSCIO_FERMO_la_macro_VERILATOR_non_e_definita_nel_banco_ma_il_guscio_e_fatto_con`, come dice il testo |

## 2. Rilievi nuovi (con la prova)

### A1 (ALTO). Il valore di serie `` `ifndef X `` / `` `define X valore `` / `` `endif `` non viene più controllato: un banco che cambia quel valore dà valori diversi dal chip

**Dove.** `genera.py` r. 401:

```
GUARDIA = re.compile(r'`ifndef[ \t]+([A-Za-z_][A-Za-z0-9_$]*)\s*`define[ \t]+\1\b[^\n]*(?:\n|$)')
```

e r. 428 (`return sorted(n for n, k in prove.items() if guardie.get(n, 0) < k)`). Prima (`f02762d8`) la guardia era
solo `` `define X `` vuoto (`\1[ \t]*(?:\n|$)`). Ora `[^\n]*` prende anche `` `define PASSO 8'h01 ``. Una macro
"guardia" esce da `macro_controllate` prima della prova con `-D`/`-U`, quindi la prova nuova non la vede mai.

Ma `` `ifndef X `` + `` `define X valore `` + `` `endif `` è la forma normale del valore di serie che il banco o la
scheda possono cambiare. È proprio quello che serve a quella forma.

**Prova** (`p/01-valore-di-serie.txt`). Il chip `c/dw.v`:

```
`ifndef PASSO
`define PASSO 8'h01
`endif
module dw(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
```

Il banco `c/tb_dw.sv` dà 4 fronti e stampa `q`. Il chip va prima del banco, come in `prova_vecchio.sh`.

| caso | codice di oggi | codice `f02762d8` |
|---|---|---|
| `genera.py` | uscita 0, "macro controllate ...: nessuna" | uscita 0, "macro controllate ...: PASSO" |
| senza `+define+` | chip `q 41`, guscio `q 41` | chip `q 41`, guscio `q 41` |
| `+define+PASSO=8'h05` | **chip `q 45`, guscio `q 41`**, il guscio si costruisce e gira | chip `q 45`; il guscio non si costruisce: `` `FNX_GUSCIO_FERMO_la_macro_PASSO_e_definita_nel_banco_ma_il_guscio_e_fatto_senza `` |
| `c/scheda.v` (`` `define PASSO 8'h05 ``) compilato prima | **chip `q 45`, guscio `q 41`** | il guscio non si costruisce (stesso errore) |

Nelle righe del codice vecchio, "guscio dw: 4 Vcycle tb_dw: q 41" è il file della corsa di prima rimasto lì: conta
l'`%Error` della costruzione. Con il codice di oggi l'unico segno è un avviso di Verilator, che c'è solo nella
costruzione del guscio: `%Warning-DEFOVERRIDE` con `+define+`, `%Warning-REDEFMACRO` con il file prima. Nasce dal
`` `define PASSO 8'h01 `` che il guscio ripete dopo il modulo. Nessun avviso dice che il chip è diverso. Nel caso
`scheda.v`, poi, un banco compilato dopo il guscio legge `PASSO` = 01 e non 05.

**Perché ALTO.** Dà valori sbagliati in silenzio su un banco normale, ed è un caso comune. Non c'era prima di questo
diff: con il codice di `f02762d8` lo stesso banco fermava il guscio con il nome della macro. Quanto è comune, provato
sui sorgenti che ci sono su questa macchina (`strumenti/src-picorv32`, `strumenti/src-verilator`, con uno script
Python): ci sono 24 coppie `` `ifndef X `` + `` `define X valore ``. In 21 dopo il `define` viene subito `` `endif ``,
cioè sono valori di serie; solo 3 sono guardie con un valore. Un esempio sta nel repository di PicoRV32,
`picosoc/picosoc.v` r. 28-30:

```
`ifndef PICOSOC_MEM
`define PICOSOC_MEM picosoc_mem
`endif
```

E `picosoc/icebreaker.v` r. 24, compilato prima, fa `` `define PICOSOC_MEM ice40up5k_spram ``. Ho chiamato
`direttive_da_verilog` su `picosoc.v`, `picorv32.v`, `spimemio.v` e `simpleuart.v` (top `picosoc`): con il codice di
`f02762d8` `PICOSOC_MEM` è fra le macro controllate, con il codice di oggi no. Altri esempi: `UVM_HDL_MAX_WIDTH` in
`uvm_hdl.svh`, e `SIM_CYCLES`, `CORES`, `TEST_WIDTH`, `WIDTH` nei test di Verilator.

Il testo non lo copre, anzi dice il contrario:
- `RISULTATI.md` r. 46: "dal giro 18 un banco che definisce una macro controllata dal chip ferma il guscio alla
  compilazione". Qui `PASSO` è controllata con `` `ifndef `` e il guscio non si ferma.
- r. 310-311: "senza le guardie `ifndef X` / `define X` degli include, anche con un valore". `PASSO` non è la guardia
  di un include.
- Il limite di r. 322-324 ("un banco che definisce da solo la guardia di un header del chip ... caso raro") parla
  dell'header intero sostituito dal banco. Il valore di serie è un'altra cosa, ed è comune.

Non è nemmeno il limite di r. 47 ("un `define` senza `ifdef`"): qui l'`ifndef` c'è.

**Come si sistema (proposta, non provata).** Chiamare guardia solo un `` `ifndef X `` / `` `define X ... `` dopo cui
non viene subito `` `endif ``: un blocco con dentro altro oltre il `define`, come in un header. Il valore di serie
(subito `` `endif ``) torna fra le macro controllate. Un modo per non far tornare la fermata del MEDIO del giro 19 nel
caso del valore di serie in un header incluso anche dal banco: il controllo nel guscio guarda il valore e non solo se
la macro c'è. Per esempio, con `` `ifdef X `` nel guscio, un confronto fra `` `"`X`" `` e il valore con cui è fatto,
fatto quando Verilator costruisce il modello. Serve una prova in `prova_vecchio.sh`, con `+define+X=altro` e con un
file compilato prima.

### B1 (BASSO). `RISULTATI.md` dice 15 macro controllate in PicoRV32: nella corsa di questo giro sono 12

**Dove.** `RISULTATI.md` r. 328: "PicoRV32 ha 15 macro controllate (`DEBUG`, `RISCV_FORMAL`,
`PICORV32_TESTBUG_001`...)". `risultati/risultato-rifai.txt` di questo giro (uguale a `g19r1/risultato.txt`,
`diff` vuoto) dà 12 nomi: `PICORV32_TESTBUG_003`, `004` e `005` non ci sono più. Il paragrafo della corsa del giro 19
(r. 509-513) dice che cambiano solo le righe di `macro_header` e `macro_verilator`, ma cambia anche la riga del
resoconto di PicoRV32 (`git diff f02762d8 96917f2e -- .../risultato-rifai.txt`: da 15 nomi a 12).

Il codice qui fa la cosa giusta. I tre `TESTBUG` (`picorv32.v` r. 2015, 2020, 2065) stanno dentro il blocco di
`RISCV_FORMAL`, che di serie non c'è: definirli da soli non cambia il chip, e `RISCV_FORMAL` resta controllata.
Sbagliato è solo il testo, con un numero vecchio. Le conclusioni non cambiano.

## 3. Le correzioni rompono qualcosa? Fermano chip o banchi normali?

| caso | prova | esito |
|---|---|---|
| Header del chip incluso dal banco compilato prima (forma del giro 19) | sezione 1 | non ferma più; chip e guscio uguali |
| `` `define `` senza `` `ifdef `` cambiato da `+define+` | limite scritto, r. 47 | non rifatto |
| Valore di serie `` `ifndef X `` / `` `define X v `` | `c/dw.v` | **A1** |
| Macro dentro un blocco che di serie non c'è (`TESTBUG_003` dentro `RISCV_FORMAL`) | PicoRV32 | non controllata, ma lo è il blocco intorno: un banco che definisce tutte e due si ferma lo stesso. Giusto |
| `` `ifdef VERILATOR_TIMING `` (`c/vt.v`) | `genera.py` senza `--timing`, costruzione con `--binary` | il chip prende il ramo di `VERILATOR_TIMING` (`q 41`), il FNX-IR l'altro; il guscio non compila (`..._VERILATOR_TIMING_e_definita_nel_banco...`). Fermata giusta: il chip è davvero diverso |
| `VERILATOR` data al convertitore: chip senza `` `ifdef VERILATOR `` | PicoRV32 | nessuna macro data; sha256 del `.fnxm` uguale a prima (`924658ef...`) |
| `VERILATOR` data al convertitore: `` `ifdef VERILATOR `` con un segnale `public_flat_rd` (`c/vd2.v`) | `corri.sh` | `genera.py` uscita 0, chip e guscio `q 41` |
| `` `ifdef VERILATOR `` con `initial $display` (`c/vd.v`) | codice di oggi e di `f02762d8` | oggi il convertitore si ferma con un messaggio (`llhd.process ... (S2)`), come per ogni `initial $display` (`c/vp.v`, senza `ifdef`). Prima il guscio si faceva, ma senza la riga `vd: con Verilator` che il chip stampa. È una fermata del convertitore, non un errore del guscio |
| `direttive_da_verilog` prima della conversione | lettura di `main` r. 789-798 | un errore di `verilator -E` ora arriva prima di quello del convertitore: due messaggi, una fermata in tutti e due i casi. Un errore di Python che non è `ErroreGuscio` esce come "convertitore o FNX-IR: ...", ma resta un messaggio. Una prova `-D`/`-U` che fa fermare `verilator -E` conta come "cambia" (`except ErroreGuscio: cambia = True`): scelta prudente |
| La maschera dei segnali | sezione 1 | come prima con SIGTERM non bloccato (uscita 143, nessuna copia); con SIGTERM bloccato resta bloccato |
| Altri chiamanti di `direttive_da_verilog` (ora 5 elementi) | `grep` in `lab/rtl-fpga` | solo `genera.py`: `testo_sv` usa `[:4]`, r. 760 usa `[0]`-`[3]`, `definizioni_per_convertitore` usa `[3]` e `[4]` |

## 4. I numeri di `RISULTATI.md` tornano?

- `risultati/risultato-rifai.txt` è uguale a `/home/claude/agw/g19r1/risultato.txt` (`diff` vuoto).
- 343 + 263 + 67 + 120 + 47 + 51 + 700 + 557 = 2.148 s, come è scritto. `nomi.log` è delle 11:41:46 e il passo dura
  343 s, quindi la corsa parte alle 11:36:03; `pico.log` è delle 12:11:51. Torna con "11:36-12:11 UTC". 2.148 s sta
  in "circa 28-47 minuti".
- Righe nuove: `macro_header (banco prima, stesso header): chip uscita 0, tb_mh: 5 cicli, q 51; guscio uscita 0, tb_mh:
  5 cicli, q 51` e `macro_verilator: chip tb_mv: q 41 ; guscio ... tb_mv: q 41`. Tornano con il testo (r. 320-321 e
  509-513). Nella corsa `g19r1/vecchio/gen-macro_verilator/guscio_mv.txt` c'è "il banco le cambia: VERILATOR". Il
  guscio di `macro_header` non ha controlli.
- I due controlli nuovi di `prova_vecchio.sh` prendono i guasti del giro 19: con il codice di `f02762d8`,
  `macro_header` non costruisce il guscio (`rc_mh_gus` 1) e `macro_verilator` si ferma al confronto
  (`rc_prima_macro_verilator` 1). È lo stesso guasto rifatto con i chip dei revisori in `p/02-giro19-vecchio.txt`.
- PicoRV32: 12 macro nel resoconto, non 15 come dice r. 328 (**B1**). sha256 `924658ef...` come prima.
- Ore: la lista ha 22 voci e fa 1.267 min (21 h 07: "circa 21 h 05"). 1.267 / 660 = 192%. 1.267 - 1.020 = 247 min
  (4 h 07: "circa 4 h 05"). Tornano.
- La riga del giro 19 nella tabella dice 0/0/1/1 per gstack e 0/0/2/1 per l'esterno, come i rapporti 37 e 38.

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: `prova_vecchio.sh` prende i due guasti del giro 19, provato con il codice di `f02762d8`. Non c'è una
  prova per il valore di serie con `` `ifndef ``/`` `define `` (A1), né per SIGTERM già bloccato.
- **reliability**: la maschera rimessa con `SIG_SETMASK` è giusta (sezione 1). `maschera` esiste solo se `principale`,
  e si usa solo se `principale`.
- **security**: niente di nuovo. Le prove `-D`/`-U` passano a `verilator` i nomi presi dai file come elementi di una
  lista, senza shell.
- **performance**: due `verilator -E` in più per ogni macro candidata (PicoRV32 ne ha 15). Il passo `pico` ci mette
  557 s, contro 676 al giro 18: trascurabile.
- **api-contract**: `direttive_da_verilog` ora dà 5 elementi; chiamanti a posto (sezione 3). La docstring dice ancora
  4 elementi (nota, non contata).
- **maintainability**: il nome `..._e_definita_nel_banco_...` è falso per `VERILATOR_TIMING`, che la definisce
  Verilator con `--timing`, non il banco. La fermata però è giusta: nota, non contata.
- **state-machines, data-migration, design, simplification**: non c'entrano. Il diff è piccolo, con poche parti nuove.

## 6. Aperti (non contati)

- `/* verilator lint_off ... */` dentro `` `ifdef VERILATOR `` (`c/lp.v`): `verilator -E` tiene i commenti di
  Verilator, quindi `-UVERILATOR` cambia il testo. `VERILATOR` diventa controllata, e in un simulatore senza
  `VERILATOR` il guscio non compila, anche se il chip è lo stesso. Era così anche prima del diff (allora era
  controllata ogni macro in un `ifdef`). Il testo dice già che in un simulatore senza `VERILATOR` il guscio non compila.
  Altri simulatori qui non ci sono.
- La docstring di `direttive_da_verilog` parla di 4 elementi; sono 5.
- Non ho provato simulatori diversi da Verilator.
