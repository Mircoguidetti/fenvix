# Giro 2 di G3, gstack `review` completa ("full review", `--all-specialists`)

**Verdetto: NON PULITO.** 0 CRITICO, 1 ALTO, 2 MEDIO, 3 BASSO.

I casi sono in `/tmp/rev49/gstack/w`. "RC" = `bash /tmp/rev49/gstack/w/run.sh NOME TOP CHIP BANCO` (chiama `run_case.sh`). "GENERA" = `/home/claude/strumenti/venv/bin/python -I /home/claude/rev49/lab/rtl-fpga/g1-g2/genera.py`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (eseguito):**
- `_released`: 25 forme di uscita passate a `porte_da_verilog`. Quelle non fermate sono state provate in Verilator con e senza `pullup`. Sfugge solo la forma del rilievo 1. Si fermano bene: `always` con `if` e `case`, funzioni, sotto-moduli, `bufif`/`notif`/`nmos`, `localparam` con z, `generate`, `?:` annidati a 2 bit.
- `time_zero` e `comb_at_zero`:
  - `x1.sv` (costante da `always_comb`, registri non zero dietro `assign`, uno in un sotto-modulo, un'uscita calcolata): righe uguali, di serie e con `--public-flat-rw`;
  - `genera.py` passa su `a1` (enum in un package), `a2` (due istanze con parametri), `a4` (valid/ready), `i2`, `e1`-`e4` (contatori, `== 0`); per `e4` tiene l'uscita come filo.
- `fuzz_comb.py`, semi 9010:9013, 2 varianti: 6 `same`, 1 `stop_run`, 1 `WRONG` (rilievo 4).
- Driver debole nel chip (`wk.v`): righe uguali. Uscita mai assegnata (`un.v`): il convertitore si ferma.
- `rifai_g12.sh`: i passi sono 14, come `N`.

**NON verificato:** PicoRV32, `prova_casi.sh`, `prova_cone.py`, `prova_comb_rotto.sh`, `rifai_g12.sh`, 2 FPGA (non lanciati); le corse di GitHub Actions (`run.sh` e `jobs.txt` solo letti); cocotb e UVM; il costo per ciclo; altri simulatori. Le correzioni proposte per 1 e 2 sono provate solo dove è scritto.

## 1. ALTO: un'uscita a tre stati di 1 bit con due `?:` annidati passa, e il guscio dà 0 senza messaggio
Chip `pad.v`: `assign io = low ? 1'b0 : oe_n ? 1'bz : 1'b1;`. Banco `tb_pad.sv`: `pullup (io);`.
Comando: `RC pad pad pad.v tb_pad.sv` (genera: exit 0)
```
chip:    10 oe_n 1 d 1 io 1      guscio:  10 oe_n 1 d 1 io 0
         20 oe_n 1 d 0 io 0               20 oe_n 1 d 0 io 0
         30 oe_n 1 d 1 io 1               30 oe_n 1 d 1 io 0
         40 oe_n 0 io 0                   40 oe_n 0 io 0
```
Il chip dà le stesse righe con `-fno-dfg`, `--public-flat-rw` e `-fno-gate`. Stesso difetto con `pad2.v` (`hi ? 1'b1 : oe_n ? 1'bz : 1'b0`): a 20 chip `io 1`, guscio `io 0`.
Prima di G3 questo chip si fermava (`genera.py` di `d95fc144`: "1 uscite non sono registri né costanti ... io").

**Causa:** `lab/rtl-fpga/g1-g2/genera.py` 259-261. Verilator scrive `AND(NOT(low), OR(1'bz, NOT(oe_n)))`. Il ramo per AND e OR guarda solo se un figlio diretto è una costante con z, e qui la z è un livello più sotto.

**Correzione più piccola, provata su una copia:** alla 261 scendere anche negli AND e OR interni:
`and v[0].get('type') in ('CONST', 'AND', 'OR') and Z in parts(v)]`.
Con questa `pad`, `pad2`, `od` e i tre casi `g3_tri_state` si fermano; `inside.v`, `a4`, `a5` e `i1` passano ancora il controllo. Aggiungere `pad.v` ai casi fissi.

## 2. MEDIO: `genera.py` si ferma su `assign idle = ~|req;`
```verilog
module i1(input clk, input [3:0] req, output idle, output reg [3:0] q);
  initial q = 0; assign idle = ~|req; always @(posedge clk) q <= req;
endmodule
```
Comando: `GENERA --senza-confronto --top i1 --verilog b/i1.v -o g_i1`: exit 1
```
computed outputs at time 0, chip / wrapper: initial idle 0 changes 0 / initial idle 0 changes 1; ... with --no-timing (form not proven)
```
Si ferma anche `a5.v` (arbitro con `idle = ~|req`). In `many.v` risultano diverse `~|req`, `~|d` (8 bit) e `~|q` insieme a `q == 0`; `~&`, `~^`, `~` e `<` vanno bene. Da soli `empty = n == 0` (`e1`) e `zero = ~|q` (`e4`) passano.
Il valore è uguale: cambia solo quante volte scatta un `always @(idle)` al tempo 0. Il chip da solo dà sempre 0 cambi (di serie, con tre lettori in più, `-fno-dfg`, `-fno-gate`, `--public-flat-rw`). È lo stesso tipo del MEDIO 1 del giro 1, e il codice di `03df3b51` si fermava già: la correzione copre d1 e d2, non questa forma.

**Causa:** `genera.py` 1118 corregge solo il verso "chip cambia, guscio no" (`endswith(' changes 0')`); qui è il contrario. Il guscio scrive `~|x` come `x == 0`, e Verilator tratta le due forme in modo diverso al tempo 0.

**Correzione più piccola:** per le uscite che nel guscio cambiano una volta in più, provare un altro testo con `eq` contro 0 scritto `~|x` (`cone.py`, `expression`). Provato su una copia: `i1` passa. Va scelto uscita per uscita: messo dappertutto, in `many.v` diventa diversa `req == 0`, e `~|q`/`q == 0` insieme restano diverse. In alternativa, se il valore è uguale e cambia solo il conto, fare il guscio e scriverlo fra i limiti: allarga il contratto, è una scelta da mostrare.

## 3. MEDIO: `force` e `release` nello stesso ciclo, due forme che la correzione del giro 1 non copre
**a) Uscita costante letta dalla logica.** `k.v`: `assign mask = 4'h7; assign y = in & mask ^ q;`, `force dut.mask = 4'hc` a 12, `release` a 13.
Comando: `RC k k k.v tb_k.sv`
```
chip:    13 y3 mc
guscio:  13 y8 mc        (nessun messaggio, exit 0)
```
**b) Uscita in catena, senza uscite calcolate.** `qq.v`: `assign q = r; assign q2 = q;`, `force dut.q = 4'hc`.
Comando: `RC qq qq qq.v tb_qq.sv`
```
chip:    13 qc q2 c
guscio:  13 qc q2 3      (nessun messaggio, exit 0)
```
La forma a) è nuova di G3: prima `k.v` si fermava. La forma b) riguarda solo uscite a registro, e il `genera.py` di `d95fc144` fa il guscio anche lui; il banco con quel guscio non l'ho lanciato. Forme rare, come nel giro 1. Non ho provato altre opzioni di Verilator su questi due casi.

**Causa:** `genera.py` 1979-1982. Il controllo a ogni cambio c'è solo se esiste un'uscita calcolata e solo per i registri che lei legge (`t == 'reg' and v in by_name`). Le costanti si controllano solo al fronte (2019-2021).
**Correzione più piccola:** lo stesso `always @(...)` per tutte le uscite costanti, e per tutte quelle a registro dietro un `assign`, anche senza uscite calcolate; poi riprovare il tempo 0. Oppure scriverlo fra i limiti (il limite 4 oggi dice che il guscio si ferma). Non provata.

## 4. BASSO: `fuzz_comb.py` segna `WRONG` una corsa che è già il limite 1
Comando: `fuzz_comb.py --genera genera.py --work fz --seeds 9010:9013 --variants 2 -j 1`: `s9013 v1 WRONG`.
```
chip:    5 change 003 ...    poi  5 edge 003 ...
guscio:  5 edge 003 ...      poi  5 change 003 ...
```
24 righe diverse, 0 se si ordinano: cambia solo l'ordine. Il banco generato cambia gli ingressi con `=` a 5, 15, ..., cioè proprio al fronte, quindi è il limite 1.
Il chip da solo però non dà mai l'ordine del guscio: 9 prove (`-fno-dfg`, `--public-flat-rw`, tutte e due, `-fno-gate`, `-O0`, `-fno-reorder`, `-fno-inline`, `-fno-gate -fno-dfg`, due lettori in più). Qui non vale la frase del limite 2 "il chip da solo dà le righe del guscio con un'altra opzione".
**Causa:** `fuzz_comb.py`, `bench()`: la somma degli `#` può cadere sul fronte, mentre la descrizione in testa promette `<=` al fronte. **Correzione:** evitare quel caso nel banco, oppure dare una classe a parte alle righe uguali ma in altro ordine quando un ingresso cambia con `=` al fronte; correggere la frase del limite 2.

## 5. BASSO: `nomi-rotto` non è più in nessuna riga di `github/jobs.txt`
In `d95fc144` c'era `suite nomi-rotto`; ora c'è solo `suite nomi`. È la prova che il controllo dei nomi trova un errore messo apposta. Resta in `rifai_g12.sh` (riga 31), ma su Actions non gira. **Correzione:** `suite nomi nomi-rotto`.

## 6. BASSO: `RISULTATI-g3.md` rimanda a risultati che non ci sono
Per `prova_casi.sh '^g3_'` e per `fuzz_comb.py` la tabella dice "vedi Revisioni", ma in "Revisioni" non ci sono né il numero di casi passati né i conteggi dei semi. Manca anche il costo per ciclo su PicoRV32 (piano, prova 6), già nel BASSO 3 del giro 1, mentre la tabella scrive "BASSI: tutti corretti". **Correzione:** scrivere i numeri, o "non ancora fatto".

## Come è stata seguita la skill
`PR type: application`. `Pre-Landing Review: 6 issues` (nella scala di gstack 1, 2 e 3 sono difetti di comportamento provati). `gstack-review-precision gate` sul rilievo 1: confermato, `blocking: yes`.
- **Gate edits:** 3 pezzi segnati, RH-13 (`# noqa: E402` sugli import): non nascondono un guasto. Letto a mano: rilievo 5.
- **Piano contro diff:** manca la prova 6 (costo per ciclo); i risultati delle prove 2 e 3 non sono scritti (rilievo 6). Niente fuori dal piano.
- **Lista principale:** SQL, LLM, interfaccia: non si applicano. Comandi con liste di argomenti, nessun `shell=True`.
- **testing, testing-reliability:** 4, 5. **reliability:** 1, 2, 3. **maintainability:** 6. **targeted (gate):** 5.
- **cross-cutting, EDGE-CASE AUDIT (inline):** 1 e 3, trovati cercando le forme sorelle delle correzioni del giro 1.
- **security, performance, api-contract, data-migration, state-machines, simplification, codice da condividere:** NO FINDINGS. **design:** non si applica.
- Gli specialisti li ho percorsi io, uno dopo l'altro: non sono pareri indipendenti. `plan-completion`, `edge-case-audit`, `full-workflow`, `review-army` e `shared-code-reuse` li ho letti dopo i casi e solo in parte; `greptile-triage` e `design-checklist` no.
- **Non fatti:** preambolo, telemetria, registro delle revisioni, domande, correzioni, seconda opinione esterna, ricerca web. `gstack-gate-diff` ha scritto il suo elenco in `/root/.gstack/projects/`.
