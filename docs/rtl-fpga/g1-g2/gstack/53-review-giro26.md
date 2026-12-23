# G1-G2, giro 26: revisione gstack (`review`, full review con `--all-specialists`) — 23/12/2026

**Esito: PULITO** (zero CRITICO e zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 2, BASSO 3.

È pulito, ma con 2 MEDI provati dove il guscio dà un valore diverso dal chip senza fermarsi (chip `q 42`, guscio
`q 41`). Vanno corretti e il giro va rifatto, come nel giro 25.

Bersaglio: `git diff 0f1a5cb3 1fb84deb -- lab/rtl-fpga/g1-g2`, cioè le correzioni del giro 25. Nel checkout c'è
`4ac7a5f4`, un merge sopra `1fb84deb`: `git diff --stat 1fb84deb HEAD -- lab/rtl-fpga/g1-g2` è vuoto. Ho cambiato solo
questo rapporto nel repository.

Le prove sono in `/home/claude/agw/rev-g26-gstack/`:
- un chip con il suo banco per ogni cartella `f1/` … `f5/`, più `mhf/`;
- `corri.sh`, copiato da `/home/claude/agw/dc/corri2.sh` con `R` cambiata e `-j 2`;
- `vecchio/`: `git archive 0f1a5cb3 lab/rtl-fpga docs/rtl-fpga/contratti`, con `corri_v.sh` che lo usa. Serve solo a
  vedere come si comportava la versione di prima (R3).

Ho usato Verilator 5.054. Le cartelle `obj-*` sono cancellate. Non ho toccato `rifai_g12.sh`, che gira in
`/home/claude/agw/g26r1`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):**
  - i 5 chip di prova nuovi, con i loro banchi e file prima. Ho rifatto io i comandi di `prova_vecchio.sh`;
  - i controesempi del giro 25: `include` mancante + parametro, `macro_header` + `include` mancante (`mhf/`),
    nome incollato, guardia provata fuori dall'header;
  - PicoRV32 (`--senza mem_la_*`, `--F 1`): `genera.py` esce con 0, "uguali in 6 prove", `.fnxm` `924658ef9f28...`
    come nel giro 25, le stesse 15 macro controllate;
  - `chip/macro_header/` con il suo banco: chip e guscio danno `5 cicli, q 51`;
  - i 3 rilievi che la skill ha dato, rifatti da me con Verilator (tabella sotto), più 2 forme che ho trovato io;
  - la regola nuova di `_espanse`/`provate_piu` su un header comune con la guardia scritta fuori (R3), con la versione
    di prima e con quella nuova.
- **NON verificato:**
  - `prova_vecchio.sh` e `rifai_g12.sh` interi non li ho rifatti. Quando ho guardato, `rifai_g12.sh` in `g26r1` aveva
    finito 6 passi, tutti "come atteso" (nomi, nomi-rotto, largo, largo-piu, segno, x). Mancavano `vecchio` e `pico`.
  - Non ho provato simulatori diversi da Verilator.
  - Non ho cercato tutte le forme di `` `ifdef `` dentro un `define` che Verilator accetta. Ne ho provate due (R1).

## Come ho usato la skill gstack

- Strumento Skill → `gstack` (router) → `review` con `full review --all-specialists`. Il preambolo segnalava un
  aggiornamento di gstack (1.113.1.0 → 1.113.3.0) e la domanda sulla telemetria. Non li ho seguiti: il compito vieta di
  aggiornare e di chiedere.
- La skill `review` è partita **"forked"**: ha dato solo un elenco JSON con 3 rilievi "important", senza dire quali
  specialisti ha fatto girare. Ho rifatto io ogni rilievo con Verilator, poi ho fatto le mie prove sulla domanda.
- Il revisore esterno non tocca a questo passo: lo lancia chi mi ha chiamato.

| Rilievo della skill | Rifatto da me | Esito |
| --- | --- | --- |
| `` `ifdef \ `` + a capo + nome, dentro un `define`: il nome non viene controllato | `f1/ca.v`: chip `q 42`, guscio `q 41` | **regge**, R1 (con una seconda forma, più comune, trovata da me) |
| Guardia provata fuori dall'header, quando l'header è incluso solo in un ramo che non si prende | `f2/gu2.v`: chip `q 42`, guscio `q 41` | **regge**, R2 |
| Riga del giro 25 in `RISULTATI.md`: "la corsa di questo giro è sotto", ma la corsa non c'è | letto in `1fb84deb:RISULTATI.md` | **regge**, R5 (voto BASSO, non "important": è un testo) |

## Rilievi

| # | Voto | Dove | Cosa |
| --- | --- | --- | --- |
| R1 | MEDIO | `genera.py` r. 592-607 (corpo del `define`), `RISULTATI.md` r. 352-356 | Dentro il corpo di un `define`, un `` `ifdef `` il cui nome non si legge con `CONTROLLO` viene saltato senza fermata. Due forme: `` `ifdef `SCELTA `` e `` `ifdef \ `` + a capo. Con `+define+VELOCE`: chip `q 42`, guscio `q 41` |
| R2 | MEDIO | `genera.py` r. 465-481 (`_espanse`), r. 495, r. 546-550 | Una guardia provata fuori dal suo header non viene controllata se l'header è incluso solo in un ramo che non si prende. Con un file prima che include l'header: chip `q 42`, guscio `q 41` |
| R3 | BASSO | `genera.py` r. 481 e r. 495 (`provate_piu`) | Una regressione: un header comune con la guardia scritta anche fuori (`` `ifndef CFG_X_VH `include "cfg_x.vh" `endif ``), con il banco che include lo stesso header prima, ora ferma il guscio senza motivo. Il chip dà `q 41`. Con `0f1a5cb3` chip e guscio davano `q 41` |
| R4 | BASSO | `genera.py` r. 578-608 e r. 858-870 (non è in questo diff) | Un `` `undef `` dentro il corpo di una macro, usata in fondo al chip. Con un file prima che definisce la macro: chip 5 cicli, guscio 20, senza fermata. Il giro 25 lo aveva lasciato aperto senza provarlo |
| R5 | BASSO | `RISULTATI.md` r. 660 e r. 31-33 | La riga del giro 25 dice "la corsa di questo giro è sotto, 'Rifatto da zero'". Non c'è: l'ultima corsa scritta è `g22r1`. In cima resta "Tutto rifatto da zero". La corsa vera è ancora in corso (`g26r1`) |

### R1 (MEDIO): un `ifdef` senza un nome semplice, dentro un `define`, non ferma

`RISULTATI.md` r. 352-356 dice: "ogni forma che il codice non legge con sicurezza (include non seguito, nome incollato
o parametro, `` `ifdef `` senza un nome semplice) ferma `genera.py`". Fuori da un `define` è vero: r. 560-563 si ferma
quando `CONTROLLO.match` non riesce. Dentro il corpo di un `define` no. Lì il codice fa
`for c in CONTROLLO.finditer(t, pos, fine_riga)` (r. 592), che trova solo le forme che `CONTROLLO` sa leggere.
`CONTROLLO` (r. 454) vuole un nome, o una parentesi, subito dopo `` `ifdef `` e `[ \t]*`. Un `` `ifdef `` che non ha
questa forma non lascia nessuna traccia: niente fermata, niente macro controllata. Lo stesso buco c'è nel conto di
`_espanse` (r. 478).

**Forma 1 (trovata da me, la più semplice):** il nome dato da un'altra macro. `f4/cb.v`:
```
`define SCELTA VELOCE
`define OPZ `ifdef `SCELTA 8'd2 `else 8'd1 `endif
module ca(...);  always @(posedge clk) q <= d + `OPZ;
```
Verilator espande `` `SCELTA `` e prova `VELOCE`:
```
$ verilator -E -P f4/cb.v                 -> q <= d + 8'd1 ;
$ verilator -E -P +define+VELOCE f4/cb.v  -> q <= d + 8'd2 ;
$ ./corri.sh cb ca f4/cb.v f1/tb.sv
genera cb: uscita 0 ... uguali in 6 prove ...   resoconto: "macro controllate ...: nessuna"
rtl: 0 tb_ca: q 41        gus: 0 guscio ca: 3 Vcycle tb_ca: q 41
$ VLX=+define+VELOCE SUF=v NOGEN=1 ./corri.sh cb ca f4/cb.v f1/tb.sv
rtl: 0 tb_ca: q 42
gus: 0 guscio ca: 3 Vcycle tb_ca: q 41
```
Fuori da un `define` la stessa forma (`` `ifdef `S `` scritta da sola, `f4/e3.v`) ferma `genera.py`, come dice il testo.

**Forma 2 (quella della skill):** il nome sulla riga dopo un `\`. `f1/ca.v`: `` `define OPZ `ifdef \ `` + a capo +
`  VELOCE 8'd2 `else 8'd1 `endif`. `verilator -E -P` dà `8'd1`, e con `+define+VELOCE` dà `8'd2`. `genera.py` esce con 0.
Con `+define+VELOCE`: `rtl: 0 tb_ca: q 42`, `gus: 0 ... tb_ca: q 41`.

Perché MEDIO: è la stessa famiglia votata MEDIO nei giri 21-25. Qui però tocca proprio il cambio di metodo del giro 25,
che il testo dà come chiuso.

**Come si sistema (non provato):** nel corpo del `define`, fare come il ciclo di fuori. Si scorre `DIRETTIVA` su
`ifdef`/`ifndef`/`elsif`, e ci si ferma quando `CONTROLLO.match` non riesce o il nome è seguito da ` `` `. Prima si
toglie `\`+a capo, oppure ci si ferma anche lì. Lo stesso conto va fatto in `_espanse`.

### R2 (MEDIO): guardia provata fuori dall'header, header incluso solo in un ramo che non si prende

La correzione del giro 25 (r. 493-495) toglie una guardia dalle guardie quando il suo nome è provato più di una volta
(`provate_piu`). Il conto lo fa `_espanse` (r. 470-480), ma solo su `file_v` e sui file che Verilator ha letto (le righe
`` `line ``). `leggi` invece segue anche gli `include` dentro un ramo che non si prende (r. 609-613). Così un header
letto solo da `leggi` non entra nel conto: il suo `` `ifndef X `` non conta, e X risulta provata una volta sola. La
guardia resta una guardia e viene tolta dalle macro controllate (r. 632).

`f2/gu2.v` (header `f2/inc/gu_cfg.vh` = `chip/guardia_provata/inc/gu_cfg.vh`):
```
`ifdef GU_CFG_VH
`define GU_PASSO 8'd2
`else
`define GU_PASSO 8'd1
`endif
`ifdef FPGA
`include "gu_cfg.vh"
`endif
module gu(...);  always @(posedge clk) q <= d + `GU_PASSO;
```
```
$ VLX="+incdir+f2/inc" ./corri.sh gu2 gu f2/gu2.v f2/tb.sv -I f2/inc
genera gu2: uscita 0 ... uguali in 6 prove ...   resoconto: "macro controllate ...: FPGA"   (GU_CFG_VH no)
rtl: 0 tb_gu2: q 41       gus: 0 ... tb_gu2: q 41
$ ... PRIMA=banco/prima_guardia_provata.sv SUF=p NOGEN=1 ./corri.sh gu2 ...
rtl: 0 tb_gu2: q 42
gus: 0 guscio gu: 3 Vcycle tb_gu2: q 41     (nessun FNX_GUSCIO_FERMO)
```
Con `+define+FPGA` il guscio si ferma (`FNX_GUSCIO_FERMO_la_macro_FPGA_...`), quindi il buco è solo con il file prima.
Le sonde di fine chip non lo vedono: provano solo `FNX_SONDA_PRIMA`. Il caso del giro 25 (`chip/guardia_provata/`,
`include` preso) regge (sotto, "Confermati").

**Come si sistema (non provato):** contare le prove su tutti i file che `leggi` legge, non solo su quelli di Verilator.
Oppure fare un primo giro di `leggi` solo per contare.

### R3 (BASSO): header comune con la guardia scritta anche fuori, ora fermato senza motivo

È proprio il caso che la domanda chiedeva di controllare ("chip normali che ora si fermano per sbaglio, header comuni").
La guardia scritta anche da chi include (`` `ifndef CFG_X_VH `include "cfg_x.vh" `endif ``) è una forma che si
trova nel codice vero. Così il nome è provato due volte, va in `provate_piu`, e la guardia diventa una macro
controllata. Se il banco include lo stesso header prima del chip, cosa che `RISULTATI.md` r. 25 dà fra i "casi normali"
("header comune al banco"), il guscio si ferma. Eppure il chip dà lo stesso valore.

`f3/xg.v` + `f3/inc/cfg_x.vh` (`` `ifndef CFG_X_VH `` / `` `define CFG_X_VH `` / `` `define X_PASSO 8'd1 `` /
`` `endif ``), `f3/prima.sv` (include soltanto l'header):
```
versione 1fb84deb (corri.sh):
genera xg: uscita 0    resoconto: "macro controllate ...: CFG_X_VH"
banco dopo:     rtl q 41, gus q 41
prima.sv prima: rtl q 41, gus: 1  FNX_GUSCIO_FERMO_la_macro_CFG_X_VH_e_definita_nel_banco_ma_il_guscio_e_fatto_senza
versione 0f1a5cb3 (corri_v.sh, stessi file):
genera xgv: uscita 0   resoconto: "macro controllate ...: nessuna"
banco dopo:     rtl q 41, gus q 41
prima.sv prima: rtl q 41, gus q 41
```
È una fermata, non un valore sbagliato, quindi BASSO. Però è un caso normale che prima passava. Va scritto fra le
fermate prudenti di `RISULTATI.md`, o va trattata la forma "`ifndef X` che contiene solo l'`include` dell'header con
la guardia X". Non l'ho provato.

### R4 (BASSO, non è di questo diff): `undef` dentro una macro

Il giro 25 aveva corretto `undefineall` dentro una macro, misurandolo con `_toglie_tutte`. Per `` `undef `` dentro una
macro è rimasta la regola scritta a mano: `tolte` (r. 580-581) legge solo i `` `undef `` scritti fuori dai corpi, e il
corpo del `define` si salta (r. 608). Il rapporto 51 lo aveva lasciato aperto senza provarlo. Ora l'ho provato.

`f5/ut.v`: `` `define TOGLI `undef TB_LUNGO ``, il modulo `pa`, poi `` `TOGLI `` in fondo. Banco
`banco/tb_undefineall_pa.sv` (20 cicli se vede `TB_LUNGO`), file prima `banco/prima_undefineall.sv`
(`` `define TB_LUNGO ``):
```
genera ut: uscita 0 ... uguali in 6 prove
banco dopo:                    rtl 5 cicli, q 44     gus 5 cicli, q 44
prima_undefineall.sv prima:    rtl 5 cicli, q 44     gus 20 cicli, q 53   (nessuna fermata)
```
Nel guscio non c'è `` `undef TB_LUNGO ``: c'è solo `` `define TOGLI `undef TB_LUNGO `` (r. 39 di `gen-ut/guscio_pa.sv`).
BASSO come la stessa forma con `undefineall` nel giro 25 (R3) e `undef` nel giro 22. Si può sistemare come
`undefineall`: misurare con il preprocessore di Verilator, con un file prima che definisce ogni nome che il chip
nomina dopo `` `undef ``, anche nei corpi. Non l'ho provato.

### R5 (BASSO): "la corsa di questo giro è sotto" scritto prima della corsa

`RISULTATI.md` r. 660 (riga del giro 25) dice che il BASSO del giro 25 su "rifatto da zero" è chiuso e che "la corsa di
questo giro è sotto, 'Rifatto da zero'". Ma la sezione (r. 662 e seguenti) non è cambiata in questo commit: l'ultima
corsa scritta è ancora quella del giro 22 (`/home/claude/agw/g22r1`). In cima, r. 31-33, resta "Tutto rifatto da zero
da `rifai_g12.sh`" anche per le forme dei giri 23-25. La corsa per `1fb84deb` è in corso in `g26r1`: quando ho
guardato, `risultato.txt` aveva 6 passi "come atteso" ed era al passo `vecchio`. Si chiude scrivendo la corsa quando
finisce, e fino ad allora scrivendo che non è finita (regola del CLAUDE.md: "se non l'ho verificato, scrivo 'non l'ho
verificato'").

## Confermati (provati, reggono)

| Prova | Risultato |
| --- | --- |
| `chip/undefineall_ramo.v` + `banco/tb_undefineall_pa.sv` | senza file prima chip e guscio `5 cicli, q 44`; con `prima_undefineall.sv` chip e guscio `20 cicli, q 53`; nel guscio non c'è `undefineall` |
| `chip/undefineall_macro.v` + `banco/tb_undefineall_pa.sv` | senza file prima chip e guscio `5 cicli, q 44`; con `prima_undefineall.sv` chip e guscio `5 cicli, q 44`; nel guscio c'è `` `undefineall `` (r. 39) |
| `chip/guardia_provata/` con `-I inc` | chip e guscio `q 41`, "macro controllate ...: GU_CFG_VH"; con `prima_guardia_provata.sv` chip `q 42`, guscio fermato con `FNX_GUSCIO_FERMO_la_macro_GU_CFG_VH_e_definita_nel_banco_ma_il_guscio_e_fatto_senza` |
| `chip/include_mancante.v` | uscita 1: "macro del chip: `include "xilinx_defs.vh" non trovato; ..." |
| `chip/macro_incollata.v` | uscita 1: "un `ifdef con un nome incollato (`ifdef USA_``...) nella macro OPZ ..." |
| `chip/macro_parametro.v` | uscita 1: "un `ifdef sul parametro nome della macro OPZ ..." |
| R1 esterno del giro 25 (b): `chip/macro_header/` con un `include` mancante in testa (`mhf/`) | uscita 1: "`include "xilinx_defs.vh" non trovato" (prima: chip `q 52`, guscio `q 51`) |
| `chip/macro_header/` + `banco/tb_macro_header.sv` | chip e guscio `5 cicli, q 51` |
| PicoRV32 (`--senza mem_la_*`, `--F 1`, 163 s) | uscita 0, "uguali in 6 prove", `.fnxm` `924658ef9f28...`, le stesse 15 macro controllate (DEBUG … RISCV_FORMAL_BLACKBOX_REGS) |
| `ifdef` con espressioni: `` `ifdef (A && C) `` fuori da un `define` | Verilator 5.054 lo legge (`SI` solo con A e C); `CONTROLLO` prende tutti e due i nomi. `` `ifdef ((A \|\| B) && C) `` Verilator non lo legge bene (scrive `&& C) SI`): non è una forma che un chip vero può usare |
| `trova` contro l'ordine di Verilator | `_cartelle` passa le stesse cartelle, nello stesso ordine, come `-I` al preprocessore di `genera.py` (r. 85-93, r. 787), e Verilator cerca prima le `-I` in ordine (`V3Options.cpp` r. 658-662). `trova` e il preprocessore prendono lo stesso file |
| Gli `include` dei chip di prova | tutti si trovano (`grep '`include' chip/`): solo `include_mancante.v` si ferma, come deve. Il cambio "include non trovato = fermata" non tocca gli altri chip di `prova_vecchio.sh` |

## Aperti

- R1 e R2 sono ancora la stessa famiglia dei giri 21-25: si leggono con le espressioni regolari le prove delle macro
  che Verilator fa. Il cambio di metodo del giro 25 ("fermarsi su quello che non si legge") va bene, ma ha due buchi:
  nel corpo di un `define` non si ferma (R1), e il conto di `provate_piu` non vede tutti i file che `leggi` segue
  (R2). Se si vuole chiudere la famiglia con una misura, come per `undefineall`, si può rifare `verilator -E` una
  volta per ogni nome che il chip nomina dopo `ifdef`/`ifndef`/`elsif` (o in qualunque punto), con `-D` e con un file
  prima che lo definisce, e confrontare il testo. Non l'ho provato, e non so quanto costa in tempo su PicoRV32.
- `prova_vecchio.sh` r. 73-76 (commento) dice "con e senza i loro file prima" anche per `chip/undefineall_ramo.v` e
  `chip/undefineall_macro.v`, ma lo script li fa girare solo con `prima_undefineall.sv` (r. 338-339). Io li ho fatti
  girare anche senza: chip e guscio `5 cicli, q 44`. È solo un commento, senza voto.
