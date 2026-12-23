# G1-G2, revisione gstack, giro 21 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill: router `gstack`, poi `review`).
Bersaglio: `git diff 96917f2e e1042f1d -- lab/rtl-fpga/g1-g2` (9 file, 248 righe in più e 69 in meno: `genera.py`,
`prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`, i file nuovi
`chip/macro_serie.v`, `chip/macro_dentro.v`, `banco/tb_macro_serie.sv`, `banco/tb_macro_dentro.sv`). Ho controllato
con `git diff --stat` che il diff letto sia questo, e che `g1-g2` in `HEAD` (60df0c32) sia uguale a `e1042f1d`
(`git diff e1042f1d HEAD -- lab/rtl-fpga/g1-g2` vuoto).

Prove in `/home/claude/agw/rev-g20-gstack21/`:
- `script/corri.sh NOME TOP CHIP BANCO`: è `corri.sh` dei giri 19 e 20 con la cartella cambiata (prima `genera.py` di
  serie, con il confronto a ingressi a caso; poi chip + banco e guscio + banco in Verilator 5.054 con le opzioni di
  `prova_vecchio.sh`; `VLX` dà opzioni o file in più prima degli altri, `ORD=tb` compila il banco prima, `NOGEN=1` usa
  il guscio già fatto);
- `script/mc.py FILE...`: stampa le macro controllate (`direttive_da_verilog` di `genera.py`, codice di oggi);
  `script/mc_vecchio.py` lo stesso con il codice di `96917f2e` (in `vecchio/`, da `git archive`);
- `script/scan*.py`: conti sui sorgenti pubblici della macchina (`strumenti/src-picorv32`, `strumenti/src-verilator`);
- `c/`: i chip dei revisori dei giri 18-20 (copiati) e i miei; `p/`: le uscite; `prova_corr/`: una copia di
  `genera.py` con la correzione proposta per M1 (solo per provarla, non nel repository).

Non ho cambiato nessun file del repository tranne questo. Cartelle `obj-*` cancellate. `rifai_g12.sh` intero non l'ho
rifatto: ho letto la corsa in `/home/claude/agw/g20r1`.

Come è andata la skill:
- Ho seguito le sezioni della modalità full, tranne le parti legate a una PR (coda delle versioni, correzioni: qui
  si legge e basta). `gstack-gate-diff` guarda tutto il ramo da `96917f2e` (anche altre cartelle): i 3 pezzi che
  segna sono di `compilatore-v4`. Per `g1-g2` ho letto io il diff di `prova_vecchio.sh` (si aggiungono 4 controlli,
  una funzione `con_define` e due voci al ciclo dei confronti; non se ne toglie nessuno) e di `rifai_g12.sh` (solo il
  commento dei tempi).
- Gli specialisti non sono partiti come agenti separati: qui non c'è lo strumento Agent. Ho fatto io i loro controlli
  (sezione 5). Gli avvisi della skill su aggiornamento e telemetria non li ho seguiti: sono domande a Mirko, e
  aggiornare gstack cambia la macchina.
- Voce esterna della skill: `gstack-codex-probe` dice `CODEX_MODE: not_installed`. Per la regola del progetto il
  revisore esterno lo lancia a parte chi mi ha lanciato.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 3 (B1, B2, B3) |

In breve:
- I rilievi del giro 20 (e quelli dei giri 18 e 19 sulle macro) erano veri, e con il codice di oggi sono sistemati:
  li ho rifatti tutti (sezione 1).
- **M1 (MEDIO).** La lettura nuova salta il corpo dei `define`. Un `ifdef` scritto dentro una macro (`` `define
  F(x) \ `` / `` `ifdef LENTO \ `` ...) non si vede: con `+define+LENTO` chip `q 42`, guscio `q 41`, senza avvisi. Con
  il codice di `96917f2e` `LENTO` era controllata. Forma poco comune nei chip, ma ci sono esempi pubblici.
- **B1 (BASSO).** `trova` cerca un `include` prima nella cartella del file che lo chiede; Verilator prima nelle
  cartelle `-I`, in ordine. Con due header con lo stesso nome in due cartelle del chip si legge l'header sbagliato, e il
  controllo "Verilator legge un file che qui non si è letto" non scatta. Caso raro; un esempio dà valori diversi
  in silenzio.
- **B2 (BASSO).** Un file compilato prima che include l'header del chip e poi toglie (o cambia) una macro di
  quell'header: chip `q 42`, guscio `q 41`, senza avvisi. Il limite scritto parla solo del banco che "definisce da solo
  la guardia"; la forma (a) di `RISULTATI.md` dice "da lì il suo stato non dipende dal banco", qui non è vero. Raro.
- **B3 (BASSO).** `RISULTATI.md` dice che quando un `include` non si segue "non si toglie niente"; il codice toglie
  ancora le guardie (b) (lo dice giusto la docstring).
- I numeri di `RISULTATI.md` tornano con `risultati/risultato-rifai.txt` e con la corsa `g20r1` (sezione 4).

## 1. I rilievi dei giri 18, 19 e 20 sono corretti? (rifatti con il codice di oggi)

`p/01-giro20.txt`, `p/02-giri18-19.txt`:

| rilievo | chip | codice di oggi (`e1042f1d`) |
|---|---|---|
| ALTO giro 20 (tutti e due): valore di serie `` `ifndef PASSO `` / `` `define PASSO 8'h01 `` | `rev-g19-gstack20/c/dw.v` | `PASSO` controllata. `+define+PASSO=8'h05`: chip `q 45`, guscio non costruito (`` `FNX_GUSCIO_FERMO_la_macro_PASSO_e_definita_nel_banco_ma_il_guscio_e_fatto_senza ``). `scheda.v` compilato prima: stesso |
| ALTO giro 20, senza avvisi (`` `undef PASSO `` in fondo) | `rev-g19-est20/c/pu.v` | chip `q 15 ... 45`, guscio non costruito (stesso errore) |
| ALTO giro 20, valore di serie dentro un header con guardia | `rev-g19-est20/c/inc/pi.v` + `cfg.vh` | `PASSO` controllata; con `+define+PASSO=8'h05` il guscio non si costruisce |
| MEDIO giro 20: `ifdef` uno dentro l'altro | `rev-g19-est20/c/nn.v` | `FPGA, USA_DSP` controllate. Con tutti e due: chip `q 12 ... 42`, guscio non costruito (`..._FPGA_e_definita...`) |
| BASSO giro 20: "15 macro" di PicoRV32 | `picorv32.v` | 15 (`mc.py`), come nel testo e in `risultato-rifai.txt` |
| MEDIO giro 19: banco compilato prima con lo stesso header (`CFG_FAST`) | `rev-g18-gstack19/c/inc/sh.v`, `tb_sh.sv`, `ORD=tb` | nessuna controllata; chip e guscio `5 cicli, q 51` |
| giro 19: due gusci con lo stesso header | `sh` + `sh2` + `tb_due.sv` | chip e gusci `q1 51 q2 51` |
| giro 19: guardia con un valore (`` `define G1_VH 1 ``), banco prima | `g1.vh`, `gv.v` | nessuna controllata; chip e guscio `5 cicli, q 51` |
| MEDIO esterno giro 19: pacchetto del banco prima, stesso header | `rev-g18-est19/c/hdr/hc.v` | chip e guscio `q 13 (passo 03) ...` |
| MEDIO esterno giro 19: `` `ifdef VERILATOR `` | `rev-g18-est19/c/vl.v` | `VERILATOR` controllata e data al convertitore; chip e guscio `q 11 ... 41` |
| esempio pubblico del giro 20: `PICOSOC_MEM` | `picosoc.v`, `picorv32.v`, `spimemio.v`, `simpleuart.v` | `PICOSOC_MEM` controllata |

Le due prove nuove di `prova_vecchio.sh` prendono il guasto del giro 20: con il codice di `96917f2e` `macro_serie` e
`macro_dentro` non hanno macro controllate (giro 20, `nessuna`), il guscio si costruisce con i define e i controlli
`rc_cd_..._gus -ne 0` danno `esito=1`.

## 2. Rilievi nuovi (con la prova)

### M1 (MEDIO). Un `ifdef` dentro il corpo di un `define` non si vede: un banco che definisce quella macro cambia il chip e non il guscio

**Dove.** `genera.py` r. 485-489 (in `leggi`, dentro `macro_controllate`):

```
                if d == 'define':    # il corpo, con le righe che continuano con \, non si legge come direttive
                    while fine_riga < len(t) and t[fine_riga - 1:fine_riga] == '\\':
                        ...
                    pos = fine_riga
```

Il corpo della macro si salta tutto. Ma un `` `ifdef `` scritto nel corpo vale dove la macro si usa (Verilator lo
fa: `verilator -E -P` sotto). Con il codice di `96917f2e` la ricerca di `CONTROLLO` passava su tutto il testo, corpi
compresi.

**Prova** (`p/05-ifdef-dentro-define.txt`). Il chip `c/dm/dm.v`:

```
`define PIU_PASSO(x) \
`ifdef LENTO \
  ((x) + 8'h02) \
`else \
  ((x) + 8'h01) \
`endif
module dm(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `PIU_PASSO(d);
endmodule
```

- `verilator -E -P c/dm/dm.v`: `((d) + 8'h01)`; con `+define+LENTO`: `((d) + 8'h02)`. Il chip cambia.
- codice di oggi: `mc.py c/dm/dm.v` → `controllate: []`; `genera.py` uscita 0, "macro controllate ...: nessuna".
- codice di `96917f2e`: `mc_vecchio.py c/dm/dm.v` → `controllate: [('LENTO', False)]`.
- `corri.sh` senza define: chip `q 41`, guscio `q 41`. Con `+define+LENTO`: **chip `q 42`, guscio `q 41`**, il guscio
  si costruisce e gira; `grep -c Warning` dà 0 nella costruzione del chip e del guscio.

Il testo dice il contrario: `RISULTATI.md` r. 316-317 "Dal giro 20 si controllano tutte ... non si controllano solo
due forme"; `LENTO` il chip la prova, e non è né la forma (a) né la (b).

**Quanto è comune.** Nei sorgenti della macchina (`script/scan3.py`): 16 `define` con un `ifdef` nel corpo; 12 sono
in UVM (libreria del banco, non chip), 4 nei test di Verilator (`t_preproc.v` 3, `t_clk_2in.v` 1), 0 in PicoRV32. È
la forma delle macro delle asserzioni o delle stampe che cambiano con il flusso di simulazione. Non è la forma più
comune nella logica di un chip: per questo MEDIO e non ALTO (come il MEDIO del giro 20 sui due `ifdef` uno dentro
l'altro). Ma dà valori diversi in silenzio, ed è nata con questo diff.

**Come si sistema (proposta, provata solo su 4 chip).** Nel ramo `define` di `leggi`, prima di `pos = fine_riga`,
segnare come `controllata` ogni nome di `CONTROLLO.finditer(t, pos, fine_riga)` (i `define` del corpo non si
segnano come `fissata`). Con questa riga in `prova_corr/`: `dm.v` → `LENTO`; `dw.v` → `PASSO`; `sh.v` → nessuna (il
caso del giro 19 non si ferma); `picorv32.v` → le stesse 15. Serve un chip di prova in `prova_vecchio.sh`.

### B1 (BASSO). Gli `include` si cercano in un ordine diverso da quello di Verilator

**Dove.** `genera.py` r. 451-456 (`trova`): prima la cartella del file che fa l'`include`, poi le cartelle del chip in
ordine, poi la cartella di lavoro. Verilator (`src-verilator/src/V3Options.cpp` r. 658-670, `filePath`) cerca prima
nelle cartelle `-I` in ordine (`_cartelle` le dà in ordine alfabetico), e la cartella del file solo con
`--relative-includes`. Il controllo di r. 504 (`set(da_verilator) <= letti`) vede solo un file che Verilator legge e
qui no; non vede un file letto qui e non da Verilator per quell'`include`.

**Prova** (`p/04-due-header-undef.txt`). Due cartelle del chip con un `cfg.vh` ciascuna: `c/dd/a/cfg.vh` (guardia
`A_CFG_VH`, `` `define LARGO 8 ``), `c/dd/b/cfg.vh` (guardia `B_CFG_VH`, `` `undef USA_PIU ``). `a/ra.v` e `b/rb.v`
fanno tutti e due `` `include "cfg.vh" ``; `rb.v` ha `` `ifdef USA_PIU `` (+2, altrimenti +1). Verilator, con `-I`
di `a` e poi di `b`, dà a `rb.v` l'header di `a` (`verilator -E -P -Idd/a -Idd/b ...`). `macro_controllate` legge per
`rb.v` l'header di `b`, segna `USA_PIU` come tolta prima della prova (forma a): `controllate: []`. Con
`+define+USA_PIU`: **chip `q 42`, guscio `q 41`**, nessuna fermata.

**Perché BASSO.** Servono insieme due header con lo stesso nome e contenuto diverso in due cartelle del chip, e una
macro che conta solo per uno dei due e che il banco definisce. Se l'header non usato definisce una macro (invece di
toglierla), il convertitore (che prende l'header della cartella del file) e Verilator danno rami diversi e il
confronto a ingressi a caso ferma `genera.py` (`p/03-due-header-stesso-nome.txt`: `interprete 0x54, verilator
0x53`). **Come si sistema.** Cercare come Verilator (le cartelle di `_cartelle` in ordine, poi la cartella di
lavoro), o andare al ramo prudente quando un nome si trova in più di una cartella.

### B2 (BASSO). Un file compilato prima che include l'header del chip e poi cambia una sua macro: valori diversi senza avvisi

**Prova** (`p/06-header-poi-undef.txt`). `c/gu/gu.vh`: guardia `GU_VH`, dentro `` `define USA_PIU ``. `c/gu/gu.v`:
`` `include "gu.vh" `` e `` `ifdef USA_PIU `` (+1, altrimenti +2). `controllate: []` (forma a dentro la guardia b).
Un file del banco compilato prima, `c/gu/tb_pre.sv`: `` `include "gu.vh" `` e poi `` `undef USA_PIU ``. **Chip
`q 42`, guscio `q 41`**, il guscio si costruisce. Il chip salta il suo header (la guardia c'è già) e vede lo stato del
banco.

**Perché BASSO e non un limite già scritto.** `RISULTATI.md` r. 333-335 scrive il limite solo per "un banco che
definisce da solo la guardia di un header del chip"; qui la guardia la definisce l'header stesso, incluso dal banco
come nel caso comune del giro 19. E r. 319-320 dice della forma (a): "da lì il suo stato non dipende dal banco", che
qui non è vero. Non è una regressione: con la prova `-D`/`-U` del giro 19 `USA_PIU` non era controllata lo stesso.
Serve un banco che include l'header del chip e poi toglie o cambia una macro di quell'header: raro. **Come si
sistema.** Scriverlo nel limite ("o include l'header e poi ne cambia una macro").

### B3 (BASSO). "Non si toglie niente" quando un `include` non si segue: le guardie si tolgono lo stesso

**Dove.** `RISULTATI.md` r. 322-323: "se un `include` non si trova, o Verilator legge un file che qui non si è letto,
non si toglie niente". `genera.py` r. 507-514 (ramo `except NonSeguito`) toglie ancora le guardie (b)
(`return sorted(prove - guardie)`), come dice la docstring r. 444 ("meno le guardie (b)").

**Prova.** `c/t/tf.v` con `` `include `CFGF `` (nome da una macro, quindi `NonSeguito`) e `cfgf.vh` con la guardia
`CFGF_VH`: `controllate: [('CFG_FAST', False)]`; `CFGF_VH`, provata con `` `ifndef ``, non c'è. Il codice è
prudente come dice la docstring; è sbagliato solo il testo di `RISULTATI.md`. Le conclusioni non cambiano.

## 3. La lettura nuova sbaglia in forme comuni? Ferma banchi normali?

Con `mc.py` (`c/t/`) e, dove serve, con `corri.sh`:

| forma | esito |
|---|---|
| `include` dentro un ramo (`` `ifdef FPGA `` / `` `include "fpga.vh" `` con `` `define USA_DSP ``), poi `` `ifdef USA_DSP `` (`t1.v`) | `FPGA, USA_DSP` controllate: giusto (la `define` nell'header ha `base` 1, non è fissata) |
| `elsif` (`t2.v`) | `MODO_A, MODO_B` controllate |
| `define` su più righe al livello alto, poi valore di serie (`t3.v`) | `PASSO` controllata |
| header incluso due volte, con un valore di serie dentro la guardia (`t4.v`, `t4b.v`) | `PASSO` controllata |
| `` `undef FOO `` al livello alto, poi `` `ifdef FOO `` (`t5.v`) | nessuna; con `+define+FOO` Verilator toglie anche la macro della riga di comando (`verilator -E -P +define+FOO c/ud.v`: ramo `else`). Giusto |
| `` `undef FOO `` dentro `` `ifdef PULISCI `` (`t5b.v`) | `FOO, PULISCI` controllate |
| `define` su più righe dentro un `ifdef` (`t6.v`) | `PASSO, X6` controllate |
| `ifdef` dentro il corpo di un `define` (`dm.v`) | **M1** |
| due header con lo stesso nome in due cartelle (`dd/`) | **B1** |
| header del chip incluso dal banco, poi `undef` di una sua macro (`gu/`) | **B2** |
| `include` con il nome da una macro (`tf.v`) | ramo prudente, con le guardie tolte: **B3** (solo testo) |
| guardie con un valore nei sorgenti pubblici (`script/scan.py`) | 15 guardie riconosciute, 2 con un valore (`1`), mai usato come valore |
| guardie scritte in un altro modo (`` `timescale `` prima, su una riga) nei sorgenti pubblici (`script/scan2.py`) | nessun header così: la fermata prudente che darebbero non tocca casi comuni |
| banchi di `prova_vecchio.sh` con i loro define (`SENZA_Q1`, `SCRIVI_K`, `TEMPO0`) | i chip non li provano (`grep` in `chip/` vuoto): non si fermano; corsa `g20r1` passa |

La guardia (b) con più `define` dentro che usa come nome una macro di valore (`` `ifndef PASSO `` / `` `define PASSO
8'h01 `` / `` `define ALTRO `` / `` `endif ``) è il limite scritto r. 333-335 (il banco definisce la "guardia" con un
suo valore); nei sorgenti pubblici non c'è.

## 4. I numeri di `RISULTATI.md` tornano?

- `risultati/risultato-rifai.txt` è uguale a `/home/claude/agw/g20r1/risultato.txt` (`diff` vuoto).
- 237 + 259 + 67 + 121 + 49 + 52 + 775 + 609 = 2.169 s, come è scritto. `nomi.log` è delle 12:41:27 (meno 237 s: parte
  alle 12:37:30), `pico.log` delle 13:13:39: torna con "12:37-13:13 UTC". 2.169 s sta in "circa 28-47 minuti".
- Righe nuove: `macro_serie con i define: chip uscita 0, tb_ms: q 45; guscio costruito uscita 1,
  FNX_GUSCIO_FERMO_la_macro_PASSO_...`, `macro_dentro ...: tb_md: q 42; ... FNX_GUSCIO_FERMO_la_macro_FPGA_...`,
  `macro_serie: ... q 41 ; ... q 41`, `macro_dentro: ... q 41 ; ... q 41` (anche in `g20r1/vecchio/prova_vecchio.txt`
  r. 39-40 e 49-50). Tornano con il testo.
- PicoRV32: 15 nomi nel resoconto (4 `DEBUG*`, `FORMAL`, `PICORV32_REGS`, 5 `TESTBUG`, 4 `RISCV_FORMAL*`); sha256 del
  `.fnxm` `924658ef...` come nel giro 19.
- Ore: 23 voci, 1.322 min (22 h 02: "circa 22 h"); 1.322 / 660 = 200%; 1.322 - 1.020 = 302 min ("circa 5 h"). Tornano.
- Riga 20 della tabella: 0/1/0/1 gstack e 0/1/1/1 esterno, come i rapporti 39 e 40.
- "Il resto di `genera.py` è come nel giro 19": il diff di `genera.py` tocca solo `macro_controllate`, la riga di
  `controllate` in `direttive_da_verilog`, due docstring e il commento del guscio in `testo_sv`. Vero.

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: le prove nuove (`macro_serie`, `macro_dentro`, con e senza define) prendono il guasto del giro 20.
  Mancano prove per un `ifdef` nel corpo di un `define` (M1), per il ramo prudente (`NonSeguito`) e per gli
  `include` dentro un ramo (quest'ultimo l'ho provato a mano: giusto).
- **reliability**: il ramo prudente scatta con `include` non trovati, nomi da macro, catene di più di 40 o
  ricorsive, file letti da Verilator e non qui. Non scatta quando qui si legge un file diverso da quello di
  Verilator per lo stesso `include` (B1).
- **security**: niente di nuovo; i nomi degli `include` diventano percorsi letti con `open`, nessuna shell.
- **performance**: ogni `include` si rilegge ogni volta (anche gli header con guardia); su PicoRV32 e sui chip di
  prova il tempo non cambia in modo visibile (passo `vecchio` 775 s contro 700, `pico` 609 contro 557, con la macchina
  condivisa: non lo attribuisco al codice nuovo senza una misura).
- **maintainability / simplification**: due strade (lettura seguita e ramo prudente) con regole simili; il ramo
  prudente rifà la lettura delle guardie. Solo un consiglio, nessun errore.
- **api-contract**: `direttive_da_verilog` dà sempre 5 elementi; i chiamanti (`testo_sv`, resoconto,
  `definizioni_per_convertitore`) non cambiano.

## 6. Confermati, corretti, aperti

- Confermati: ALTO e BASSO del giro 20 (tutti e due i revisori) e MEDIO esterno del giro 20, veri con il codice di
  `96917f2e` e sistemati con quello di oggi; i casi dei giri 18 e 19 sulle macro non tornano indietro (sezione 1).
- Da correggere: M1 (MEDIO), B1, B2, B3 (BASSI).
- Aperti, non contati: altri simulatori (qui non ci sono); `` `undefineall `` non letto come `undef` (non l'ho
  provato); il tempo della rilettura degli `include` su alberi di header grandi (non misurato).
