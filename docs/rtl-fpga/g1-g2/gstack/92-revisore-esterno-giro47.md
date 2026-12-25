# Giro 47, revisore esterno: **PULITO**

0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO provati. Nessun valore diverso in silenzio trovato. Commit letto: `6d943c67`.

## Verificato
- **Codice:** diff di `directives.py`, `prova_casi.sh`, `jobs.txt`, `RISULTATI.md` e `g1-g2.yml`; di `prova_vecchio.sh` solo una parte (vedi sotto). `genera.py` e `run_case.sh` non cambiano da 74edd21c.
- **Fermata `timing_off`, confrontata con il sorgente di Verilator 5.054** (tutti gli usi di `timingOn()` in `V3Width.cpp`, `V3AssertPre.cpp`, `verilog.y`): ritardi, `@`, `wait`, `wait fork`/`disable fork` e `fork` sono tutti visti dalla ricerca `[#@]|wait|fork`. Per `process`, `semaphore` e `mailbox` lo stato cambia solo un avviso.
- **Chip e banchi miei** (in `/tmp/rev47/ext/w`; t5, t6 e u2-u5 provati solo con `chip_directives`, gli altri costruiti e fatti girare):

| Caso | Forma | Esito |
|---|---|---|
| t5, t6 | `timing_off` uscito da una macro, `Verilator` maiuscolo | `genera.py` si ferma |
| u2, u3, u4, u5 | virgolette spaiate nei commenti, nomi `\n"` e `\x/*y`, stringa `"""` | `genera.py` si ferma |
| u1 | il testo `/*verilator timing_off*/` dentro una stringa | righe uguali, nessuna fermata falsa |
| t11, t13 | `timing_off` in un ramo `ifdef ASIC` non preso, diretto o con una macro | righe uguali; con `-DASIC` (chip `5 q 0`) il guscio si ferma (`..._ASIC_e_definita...`, `..._macro_NOTIME_not_the_one_of_the_chip`) |
| t4 | task con ritardo in una interface del chip, `timing_off` | il guscio non si costruisce (`Found definition of 'i.pause' as a GENBLOCK`) |
| t3 | `public_flat_rw @(posedge clk)`, `public_flat_rd`, `public_flat_on/off` in rami `ifdef`, macro con `ifdef` nelle porte, uscita enum | righe uguali senza define e con `-DSIM_FLAT`; fermo con il suo nome con `-DSIM_PROBE` e `-DWIDE_D` |
| t9 | 2 file, header con guardia, `ifdef` su un nome fatto da una macro, package con ritardi e `fork` | righe uguali; fermo con il suo nome con `-DT9_FAST`, `-DT9_XOR=1`, `-DT9_INIT` |
| t2 | `lint_off` nel file e `lint_off`/`lint_on` in un header | righe uguali con le opzioni di `run_case.sh`; vedi BASSO 1 senza |

- **`fuzz_env.py`**, semi 18900-18905, 3 varianti: `discard 6 genera_stop 5 same 3 stop 4`, nessun difetto.
- **`fuzz_scope.py`**, semi 18950-18952: finito, nessuna riga di difetto (`chip same: 2`, `override same: 3`, `other_order: 1` in tutti e due, che è il limite scritto).
- **`prova_casi.sh`** su 3 casi (`timing_off_fork_in_class`, `public_with_text_in_ifdef`, `macro_defined_with_itself_defined`): 3 su 3. Le righe delle tabelle sono 163, 12 del giro 44, come scritto in `RISULTATI.md`.

## NON verificato
- `prova_vecchio.sh` non l'ho fatto girare (vietato dal brief) e il suo diff non l'ho letto tutto: visti l'inizio, la funzione `bad`, la fine del file, e che nessuno script nomina più i chip spostati.
- Gli altri 160 casi di `prova_casi.sh`.
- Il valore di registri con `<= #N` sotto `timing_off`: t1, t8 e t10 si fermano in `genera.py` nel convertitore (t1 per `new` di un semaforo, t8 e t10 per `llhd.prb`), quindi lì non c'è un guscio da confrontare.
- `public_flat_rw @(posedge clk)` in un ramo preso: la prima forma di t3 si ferma in `genera.py` nel convertitore (`syntax error, unexpected '@'`).
- `` `verilator_config `` nel chip (t7): `genera.py` si ferma, non provato oltre.

## Rilievi

### BASSO 1: un `lint_on` in un header toglie il `lint_off` del file che lo include; il guscio non si costruisce, senza nome FNX
In Verilator, finito l'header, torna lo stato del file che include. `lint_off()` legge invece il testo tutto di fila: dopo l'header considera l'avviso acceso e non ripete `lint_off WIDTH` prima del secondo package.

Chip `t2.sv`: `// verilator lint_off WIDTH`, poi `package t2_a` che include `t2_h.svh` (`lint_off WIDTH` ... `lint_on WIDTH`), poi `package t2_pkg; localparam logic [7:0] V = 12'h108; endpackage`.

Comando, uguale per i due: `verilator --binary -j 2 --top-module tb ... tb_t2.sv` (opzioni normali, dove un avviso ferma; niente `-Wall`).

- Chip: esce 0, righe `10 q 14 8`, `20 q 21 8`
- Guscio: esce 1:
```
%Warning-WIDTHTRUNC: t2.sv:5:40: Operator VAR 'V' expects 8 bits on the Initial value, but Initial value's CONST '12'h108' generates 12 bits.
%Error: Exiting due to 1 warning(s)
```
- Causa: `directives.py`, `lint_off()` (r. 756-768).
- C'era già in 74edd21c: il guscio fatto da `/home/claude/rev41` dà lo stesso avviso.
- Il limite scritto nel giro 43 non lo copre: parla solo di un `lint_off` in un header e dice "solo con `-Wall`" (anche il commento della funzione: "Only for -Wall"). Qui basta Verilator senza opzioni.
- Voto BASSO: fermata falsa su una forma rara, mai un valore sbagliato; con le opzioni di `run_case.sh` (`-Wno-fatal -Wno-lint`) le righe sono uguali.

## Verdetto
**PULITO** (zero CRITICO e zero ALTO provati). Le correzioni dei giri 42-46 non hanno rotto niente che io abbia potuto provare.
