# Revisore esterno, giro 5: `PROGETTO-n5.md` (18/12/2026)

Revisore indipendente: ho ricevuto solo i file e la domanda. Non ho letto gli altri file di `gstack/`. Ho cambiato solo
questo file; i programmi e i chip di prova sono in `/tmp/rev5/` (fuori dal repo). Strumenti:
`source /home/claude/strumenti/ambiente.sh` (Verilator 5.054, CIRCT/firtool 1.165). Lato Verilator guidato con
`banco/verilator.py` della fase 1 (`compila()` e `ModelloVerilator`, non modificati, quindi con le stesse opzioni del
banco: `--vpi --public-flat-rw --x-initial 0 --x-assign 0`), come lo descrive D9: primo `eval` con tutto a 0, ingressi
in un `eval` a parte all'inizio di ogni tick attivo, poi i livelli di tutti i clock dello stesso tick in un solo
`eval`, a ogni tick base.

**Esito: NON PULITO. 1 ALTO, 0 critici, 0 medi, 0 bassi.**

## Cosa regge (MISURATO)

Chip `c1.v`: due clock, salita e discesa, reset attivo basso `negedge rst_n` su due registri (uno con valore
iniziale 9), reset attivo alto da porta, memoria scritta in un dominio e letta in un altro, registro sulla discesa.
Modello a mano dello schema D3 + D6 (`Rp`, `e_ora = R and not Rp`) + D11 contro Verilator, 6 coppie di periodi e
fasi (2/2, 2/4@1, 4@1/6@2, 6@2/4, 8@3/6@1, 10@4/4@1), 4 semi, 300-600 tick attivi a corsa:
**0 differenze su 24 corse** (`python3 /tmp/rev5/c1_test.py`). Con un guasto messo apposta (`e_ora = R`, cioè `Rp`
tolto) le differenze diventano 721 (`python3 /tmp/rev5/c1_test.py senza_Rp`): il confronto vede il guasto.
Quindi, per un reset attivo basso scritto come `negedge` della porta, D3/D6/D11 danno lo stesso risultato di
Verilator.

## ALTO 1: D6 sbaglia in silenzio quando il reset attivo basso è scritto come `posedge` di un filo `~rst_n` (e su tutta la strada FIRRTL)

**Frase del piano che non è vera in generale (D6, "Tick 0"):** "in Verilator le porte partono da 0, quindi `rst_n = 0`
all'avvio è un reset già attivo **senza fronte**, e Verilator non resetta finché non arriva un fronte di clock".
D6 accetta ogni `comb.xor(porta, 1)` come reset attivo basso e gli mette il registro `Rp` (nessun reset prima del
primo fronte). Ma lo stesso MLIR viene da due forme Verilog che Verilator, con le opzioni del banco, tratta in
modo diverso.

Prova 1, MLIR uguale. `c2.v` = `wire rst = ~rst_n; always @(posedge clk or posedge rst)`; `c2n.v` =
`always @(posedge clk or negedge rst_n)`. `circt-verilog --ir-hw` dà per tutti e due
`seq.firreg ... reset async (comb.xor %rst_n, %true)`; il convertitore di oggi li ferma con lo stesso messaggio
S8c-bis, e il MLIR salvato (`--salva-mlir`) è uguale tranne i numeri di `loc` e l'ordine dei nomi SSA.
Su FIRRTL, `asAsyncReset(not(rst_n))` (`c3.fir`) dà con firtool 1.165 lo stesso `comb.xor bin %rst_n, %true` e
nel Verilog `wire _GEN = ~rst_n; always @(posedge clock or posedge _GEN)`: **ogni reset attivo basso asincrono di
Chisel arriva a Verilator in questa forma.**

Prova 2, Verilator diverso (opzioni del banco, `python3 /tmp/rev5/avvio.py` e `avvio3.py`, valore di reset 0xA5,
`rst_n = 0`, nessun fronte di clock):

| Chip | dopo il primo `eval` (tutto a 0) | dopo l'`eval` degli ingressi del tick 0, senza fronte |
|---|---|---|
| `c2n.v` (`negedge rst_n`) | q = 0x0 | q = 0x0 |
| `c2.v` (`posedge` di `~rst_n`) | **q = 0xa5** | **q = 0xa5** |
| `c3.v` (Verilog di firtool) | **q = 0xa5** | **q = 0xa5** (anche con `rst_n = 1` al tick 0) |

Con `--public-flat-rw` il filo interno `~rst_n` passa da 0 a 1 al primo `eval` e Verilator lo prende come salita:
il registro si resetta prima del tick 0. Senza `--public-flat-rw` no (`c2` e `c4` compilati a mano senza
l'opzione: q = 0x0 e b = 0x0; con l'opzione b = 0xc3). Quindi la risposta di Verilator dipende dalla forma Verilog
e da un'opzione di compilazione, e il convertitore non vede né l'una né l'altra.

Prova 3, schema D6 contro Verilator con un banco normale. `c4.v`: `b` sul clock lento (`clkb` periodo 8, fase 3)
con reset `posedge` di `~rst_n` a 0xC3; `a <= a + b` sul clock veloce (`clka` periodo 2, fase 0), senza reset;
`rst_n` tenuto a 0 per i primi 9 tick attivi, poi 1 (`python3 /tmp/rev5/c4_test.py`):
**2.500 tick attivi diversi su 2.500, in 3 semi su 3**; primo: tick 0, modello a = 0, b = 0, Verilator
a = 0xc3, b = 0xc3. Lo stesso chip con `negedge rst_n` (`c4n.v`, stesso banco e stesso modello): **0 su 2.500,
3 semi**. Con `c2.v` e il reset tolto al primo tick attivo (impulso di accensione) le differenze durano fino al
reset dopo (1, 11, 51 tick su 2.000; 0 con `c2n.v`).

Perché è serio: la conversione passa (D6 accetta la forma), quindi fuori dal banco il simulatore dà un risultato
diverso da Verilator senza fermarsi, contro "mai un risultato sbagliato in silenzio". Il banco D9 lo vedrebbe solo
se un chip di prova usasse questa forma con valore di reset ≠ 0 (con valore 0 e `--x-initial 0` non c'è
differenza); T6 elenca solo il "chip nostro" e `dpretet/async_fifo` (Verilog), e nessun reset attivo basso sulla
strada FIRRTL. Il controllo del guscio D10 ("reset a 0 prima del tick 0") non aiuta: in `c3`/`c4` il reset vale
già 0 prima del tick 0.

Cosa servirebbe (proposta, non provata): distinguere la forma dall'albero di Verilator (`--json-only`, che il
convertitore legge già: sensibilità `negedge` della porta oppure `posedge` di un filo) e fermare con un messaggio
la forma non provata; oppure decidere quale Verilator è il riferimento (con o senza `--public-flat-rw`) e mettere
le due forme e la strada FIRRTL nei casi di T5/T6 e nei guasti di D9.

## Altre cose guardate, senza rilievo

- D11: con `0 ≤ FASE < PERIODO/2` il livello a `t = -1` è 0 e il primo fronte è una salita; i miei chip con fasi
  1-4 danno 0 differenze.
- D3: memorie fra domini, ritardi delle porte di lettura (il convertitore ritarda indirizzo e abilitazione e legge
  `memr` sullo stato del tick, come firtool), `const 1` con L = 1 (periodi 2/2): 0 differenze. Più porte che scrivono
  con clock diversi restano ferme dal controllo della v0 (`memorie_con_clock_diversi`, `converti.py` r. 726),
  che `Convertitore2` eredita.
- Un clock invertito scritto come filo (`wire nclk = ~clk; always @(posedge nclk)` o `asClock(not(...))` in FIRRTL)
  dà `seq.to_clock(comb.xor ...)`, non `seq.clock_inv`: la v0 lo ferma come clock generato (D5), quindi il
  problema dell'ALTO 1 non tocca i domini `NOME~`.
- Frasi controllate e vere: `__init__` fa già un `eval` (`verilator.py` r. 110-111); `valuta()`/`fronte()` toccano
  solo il primo clock; 5 chiamate a `_usa_clock`; `compila_fpga.py` r. 52 copia `g.clock`.
- D10 e T10 sono dichiarati come misura con fermata: non li conto come errore.

## Comandi

```
source /home/claude/strumenti/ambiente.sh; cd /tmp/rev5
python3 c1_test.py            # TOTALE differenze 0
python3 c1_test.py senza_Rp   # TOTALE differenze 721
python3 avvio.py; python3 avvio3.py   # c2 / c3: q = 0xa5 senza fronte; c2n: q = 0x0
python3 c4_test.py            # 2500 su 2500 (3 semi); python3 c4n_test.py -> 0 su 2500
circt-verilog --ir-hw c2.v | grep firreg; circt-verilog --ir-hw c2n.v | grep firreg   # stesso reset xor
firtool c3.fir -o c3.v; grep always c3.v   # always @(posedge clock or posedge _GEN), _GEN = ~rst_n
```
