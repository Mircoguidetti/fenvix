# Giro 4 di G3, gstack `review` completa ("full review", `--all-specialists`)

**Verdetto: PULITO.** 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO.

Il MEDIO è il resto del MEDIO sul `force` del giro 3: la correzione copre le costanti date con `assign`, non quelle dietro un `always_comb`. I casi sono in `/tmp/rev51/gstack/w`; "RC" = `bash /tmp/rev51/gstack/w/rc.sh` (chiama `run_case.sh` di rev51 con `R=$PWD/r`).

## Risposte alle domande del brief
- **Le correzioni sono giuste?** Sì, con il buco del rilievo 1.
- **Aprono un nuovo valore sbagliato in silenzio?** Non ne ho trovati. Il rilievo 1 c'era già prima.
- **I chip comuni che si fermavano ora passano?** Sì per quelli provati: macchina a stati con valore di riposo (`fs1`, `co`), priorità con `casez` e `valid` (`s1`), slave AXI-lite (`axl`), tutti con le righe del chip. L'arbitro e la priorità con `if` (`s3`, `pe2`) non li ho lanciati; forme uguali dentro `k1` e `k2` passano `genera.py`.
- **Senza `FNX_OTHER_SIMULATOR` il guscio si ferma come prima?** Sì, nei 3 casi indicati.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (eseguito):**
- **`prova_casi.sh`**, solo 5 casi: `string_macro_changed`, `package_macro_changed`, `backslash_macro_changed`, `g3_changes_fsm`, `g3_changes_casez_valid`. 5 su 5 come previsto.
- **Chip e guscio con lo stesso banco, righe uguali:**
  - `axl`: slave AXI-lite con `enum`, `unique case`, `wstrb`, 200 scritture e 200 letture. Stampa le prime e alla fine un conto dei cambi e un'impronta (`c 999 h c3dcaae9`, uguali). Nel resoconto c'è `awready` fra le uscite con un altro numero di cambi al tempo 0, come dice il limite 3.
  - `co`: macchina a stati con il solo clock, cambi stampati dal tempo 0.
- **`comb_at_zero`:** `genera.py` con una stampa in più delle righe della prova al tempo 0 (`dbg.py`, il codice di rev51 non è toccato).
  - Su `k1` e `k2` (7 uscite: `?:`, `if`, `casez`, `case`, `==`) il guscio dà 1 cambio per `y` e `g` e il chip di serie 0; il chip ne dà 1 con `-fno-dfg` e `--public-flat-rw`. È l'eccezione del contratto.
  - Su `c1`, `c2`, `c3` (solo clock) ho cercato un numero di cambi che il chip non dà mai, perché lì c'è solo la riga `constant`, dove si accetta qualsiasi numero. Nessuno trovato.
- **`FNX_OTHER_SIMULATOR`:** guscio di `string_macro` con `--lint-only`. Senza la macro si ferma solo con `b.sv` (`FNX_GUSCIO_FERMO_macro_KIND_ARGS...`); con la macro si legge senza errori e non si ferma con `b.sv`, come scritto nel commento di `OTHER`.

**NON verificato:**
- `fuzz_comb.py` (non lanciato: le forme nuove `priority` e `state` le ho solo lette), gli altri casi `g3_`, PicoRV32, 2 FPGA, cocotb, UVM, costo per ciclo.
- `axl` e `co` con `--public-flat-rw`, `-fno-dfg` o `--no-timing`.
- Simulatori diversi da Verilator: che un altro legga il guscio con la macro non l'ho provato.
- Il limite 3 dice "qualsiasi numero" con gli ingressi legati a costanti: letto, non provato con un banco.
- `free` contiene anche il conto del chip con `--no-timing`, che né il commento della funzione né il limite 3 nominano. Non ho un caso in cui conti, quindi non è un rilievo.

## 1. MEDIO: `force` al tempo 0 su una costante dietro un `always_comb` e un `assign`, tolto prima del primo fronte: valore sbagliato in silenzio
Chip `fcb.sv` (come `fc.v` del caso `g3_force_constant_zero`, cambia solo come è data `mask`):
```verilog
module fcb(input clk, input [3:0] in, output [3:0] mask, output [3:0] y);
  logic [3:0] q = 0, m; always_comb m = 4'h7; assign mask = m; assign y = in & mask ^ q; always @(posedge clk) q <= q + 1;
endmodule
```
Banco: `tb_fc.sv` del caso, con `fcb` al posto di `fc`. Comando: `RC fcb fcb fcb.sv tb_fcb.sv` (genera: exit 0)
```
chip:    3 yc mc     guscio:  3 y7 mc      <- nessun messaggio, exit 0
         4 y7 m7              4 y7 m7
```
Le altre 3 righe sono uguali. Provato solo con le opzioni di serie.

**Voto:** lo stesso del giro 3 per la stessa forma: serve un `force` proprio al tempo 0, su un'uscita costante, tolto prima del fronte.

**Causa:** `lab/rtl-fpga/g1-g2/genera.py` 2006. La condizione `$realtime > 0 &&` è stata tolta solo per le uscite con `behind` uguale a `constant` o assente; con `comb behind` resta, e il `force` scatta proprio al tempo 0. Il limite 4 di `RISULTATI-g3.md` dice che su un'uscita costante il guscio si ferma: qui non è vero.

**Forma vicina, non contata:** `always_comb mask = 4'h7` direttamente sull'uscita (`fcs.sv`). Il guscio stampa due righe sbagliate (`3 y7 mc`, `4 y7 mc`; il chip `yc`), poi si ferma al fronte 9 con il suo messaggio, perché lì il valore forzato resta dopo il `release`.

**Correzione più piccola, provata a mano sul guscio di `fcb`:** quando l'uscita ha la sua variabile `fnx_o_`, confrontare con quella invece che con il numero, come fa già la riga sopra per i registri:
```
always @(mask or fnx_o_mask) if (mask !== fnx_o_mask) $fatal(...)
```
Con il `force` il guscio si ferma a 0 con il suo messaggio; senza `force` dà le 5 righe del chip. Provata solo con le opzioni di serie, non con `--public-flat-rw` né `--no-timing`. Non aiuta `fcs`, che non ha `fnx_o_`. Aggiungere `fcb` ai casi fissi. In alternativa, scrivere la forma nel limite 4.

## Come è stata seguita la skill
`PR type: application`. `Pre-Landing Review: 1 issue`. Nella scala di gstack è un difetto di comportamento provato; il voto MEDIO viene dal brief ("silent wrong only in rare forms").
- **Gate edits:** letti a mano. `jobs.txt` cambia i semi `comb 100:179` in `500:579`: stesso numero di semi, e con le forme nuove ogni seme dà comunque un altro chip. Il motivo non è scritto; non lo conto come rilievo. La condizione allargata di `comb_at_zero` è spiegata nel limite 3 e misurata sopra.
- **Lista principale:** SQL, LLM, interfaccia, date: non si applicano. Nel diff nessun comando passa da una shell.
- **testing, reliability, cross-cutting, EDGE-CASE AUDIT (inline):** rilievo 1, trovato cercando le forme sorelle della correzione.
- **security, performance, api-contract, data-migration, state-machines, maintainability, simplification:** NO FINDINGS.
- Gli specialisti li ho percorsi io, uno dopo l'altro: non sono pareri indipendenti.
- **Letti solo in parte** (uscita tagliata): `gate-integrity.md`, `specialists/targeted.md`, `edge-case-audit.md`. **Non letti:** `specialists/testing.md`, `testing-reliability.md`, `references/`, `plan-completion.md`, `full-workflow.md`, `shared-code-reuse.md`, `greptile-triage.md`, `design-checklist.md`.
- **Non fatti:** preambolo, telemetria, registro delle revisioni, strumenti `gstack-*`, domande, correzioni nel codice, seconda opinione esterna.
- **Un caso alla volta:** non rispettato per i 5 casi di `prova_casi.sh`, che lo script lancia in parallelo; con gli altri lavori la macchina è arrivata a un carico di 18.
