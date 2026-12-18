# 14. Revisore esterno: piano N5 (`PROGETTO-n5.md`) e `misura_q5.sh` (18/12/2026)

Revisore: istanza di Claude nuova. Ha ricevuto solo i file e le due domande. Non ha letto gli altri file di
`gstack/`. Nessun file del repo è cambiato tranne questo. Le prove sono in `/tmp/rev14/` (domanda 1) e in `/tmp/q2/`
(domanda 2). Strumenti: Verilator 5.054, CIRCT 1.165 (`source /home/claude/strumenti/ambiente.sh`).

## Esiti

- **Domanda 1 (piano N5): non pulito.** 2 ALTI, 0 MEDI, 2 BASSI.
- **Domanda 2 (`misura_q5.sh`): pulito.** 0 ALTI, 1 MEDIO.

## Domanda 1: il piano dà lo stesso risultato di Verilator?

### Cosa regge (provato)

Ho scritto un chip a due clock (`/tmp/rev14/m/c2.v`, testo sotto) con tutte le forme del piano: salita e discesa di
due clock, memoria scritta su `clka` e letta su `clkb`, reset asincrono da porta, registri che leggono altri domini.
L'ho simulato con Verilator, guidato come dice D9: a ogni tick base si mettono i livelli dei clock e si fa `eval`;
nei tick attivi, prima si cambiano gli ingressi, si fa `eval` e si leggono le uscite. L'ho confrontato con un modello
a mano della trasformazione D3 (`modello.py`): in ogni tick attivo tutto si calcola dai valori di inizio tick, poi
`next = mux(R, V, mux(en_D, d, q))`, le letture sono `mux(R, V, q)` e le scritture in memoria valgono `and en_D`.

Risultato: **0 tick diversi** su 20.000 tick base (13.333-20.000 tick attivi). Ho provato i rapporti 1:1, 1:2, 2:3,
una fase 1 su clock di periodo 4 e 6 e il reset attivo alto anche al ciclo 0, con i semi 7, 11 e 23 (15 corse).
Quindi il cuore di D3 è giusto: fronti nello stesso tick (rischio 1), memoria fra due domini (rischio 2) e
reset attivo alto danno lo stesso risultato di Verilator.

```verilog
module c2(input clka, input clkb, input rst, input [7:0] d, input [7:0] e, input we,
          input [2:0] wa, input [2:0] ra, output [7:0] o1, output [7:0] o2);
`ifdef ATTIVO_BASSO
  wire rr = ~rst;
`define RSTEV negedge rst
`else
  wire rr = rst;
`define RSTEV posedge rst
`endif
  reg [7:0] a, b, c, n, m, acc;
  reg [7:0] mem [0:7];
  always @(posedge clka or `RSTEV) if (rr) a <= 8'd3; else a <= a + d + b;
  always @(posedge clkb) b <= a ^ e ^ c;
  always @(negedge clka) c <= b + a;
  always @(negedge clkb) n <= n + c;
  always @(posedge clka) if (we) mem[wa] <= d ^ b;
  always @(posedge clkb) m <= mem[ra];
  always @(posedge clkb) acc <= acc + a;
  assign o1 = a ^ m;
  assign o2 = n + b + acc;
endmodule
```

Comando: `cd /tmp/rev14/m && ./gira.sh VARIANTE PA FA PB FB SEME RST0`. Lo script stampa il numero di tick attivi
in cui stato o uscite sono diversi, e la prima riga diversa.

### Rilievo 1 — ALTO: reset attivo basso già basso all'avvio, differenza che non si ferma più (D6)

D6 dice che il caso "rst_n già basso al ciclo 0" è un rischio da misurare in T5. Il piano B proposto è questo: il
banco alza `rst_n` prima del ciclo 0 e il limite si scrive nel contratto. Ho fatto la misura.

In Verilator gli ingressi partono da 0. Per un reset attivo basso, 0 vuol dire reset già attivo: è il caso normale,
non un caso raro. Dato che non c'è un fronte di `rst_n`, Verilator non resetta `a` fino al primo fronte di `clka`.
Il modello D3/D6 invece legge subito `mux(R, V, q) = 3`. Al primo fronte, gli altri registri (`b`, `acc`, la memoria)
leggono valori diversi, e `acc` porta la differenza per sempre:

| Corsa (clka periodo 2, clkb periodo 4) | Tick diversi su 20.000 |
|---|---|
| `basso`, rst_n alzato prima del ciclo 0 (piano B), semi 7/11/23 | 0 / 0 / 0 |
| `basso`, rst_n = 0 dall'avvio (stato normale di Verilator), semi 7/11/23 | **20.000 / 20.000 / 20.000** |
| `alto`, rst = 1 al ciclo 0, semi 7/11/23 | 0 / 0 / 0 |

Prima riga diversa (seme 7, colonne t o1 o2 a b c n m acc ...):
`mod: 0 3 0 3 201 0 0 0 3 ...` contro `vl: 0 0 0 3 202 0 0 0 0 ...`.

Perché è ALTO:
- La frase di D6 "uguale a Verilator ai fronti" non regge: la differenza c'è anche dopo i fronti.
- Il piano B toglie il caso dal banco e non lo toglie dal prodotto. Un cliente con `rst_n` basso dall'avvio (in C++
  succede da solo, perché gli ingressi partono da 0) avrebbe un risultato diverso da Verilator, senza nessun
  messaggio. Il contratto §5 dice "mai un risultato sbagliato in silenzio".
- Il caso riguarda proprio `dpretet/async_fifo`, scelto per T6: ha `wrst_n` e `rrst_n` attivi bassi, e `rempty`
  ha 1 come valore di reset.

Correzione provata (costa poco): un registro `interno` `R_vecchio` per ogni porta di reset. Il suo valore iniziale
è R come lo vede Verilator all'avvio, cioè 1 per un attivo basso, e `next = R`. Poi si usa
`colpo = R and not R_vecchio`: lettura `mux(colpo, V, q)`, `next = mux(colpo or (R and en_D), V, mux(en_D, d, q))`.
Con questa regola (`modello_corr.py`, `MOD=modello_corr.py CORR=1 ./gira.sh basso ...`) ho **0 tick diversi** in 9
corse: rst_n basso dall'avvio e no, rapporti 1:2 e 2:3, semi 7/11/23. Se R non parte da 1, la regola dà lo stesso
risultato di D3.

### Rilievo 2 — ALTO: clock con fase ≥ periodo/2, fronte al tick 0 diverso da Verilator (D2, D4)

D2 dà i fronti solo con la formula `(t - FASE) mod PERIODO`. Non dice a che livello sta il clock prima del tick 0.
In Verilator il clock parte da 0. Per una fase F < P/2 i due modelli vanno d'accordo. Per F ≥ P/2 no:
- F > P/2, per esempio `clkb=4@3`: al tick 0 il livello è 1, quindi Verilator vede una salita al tick 0. Il modello
  non ce l'ha (le salite sono a 3, 7, ...).
- F = P/2, per esempio `clka=2@1` (clock sfasato di 180°): il modello ha una discesa al tick 0. Verilator non la vede,
  perché il clock era già a 0. Per vederla, il banco dovrebbe alzare il clock prima del tick 0, e questo dà una
  salita in più che il modello non ha.

| Corsa | Tick diversi su 20.000, semi 7/11/23 |
|---|---|
| `alto 2 0 4 3` (clkb periodo 4, fase 3) | **20.000 / 20.000 / 20.000** (prima riga: `b` 0 nel modello, 202 in Verilator) |
| `alto 2 1 4 0`, reset al ciclo 0 (clka fase 1 = P/2) | **20.000 / 20.000 / 20.000** (prima riga: `c` 3 nel modello, 0 in Verilator) |
| `alto 2 0 4 2` (fase = P/2, ma il registro in discesa legge 0 al tick 0) | 0 / 0 / 0 (la differenza non si vede: caso fortunato) |

L'opzione `--clock NOME=PERIODO@FASE` esiste nel piano (D4), ma T6 prova solo i rapporti (1:1, 1:2, 2:3) e non le
fasi. Il modello sbaglia senza fermarsi, e Interprete2 (D8) e `abbassa.py` seguono la stessa regola, quindi
sbagliano tutti e due allo stesso modo: il "terzo modo" non lo trova. Correzione semplice: dire nel contratto che il
clock vale 0 prima del tick 0 e fermare con un errore FASE ≥ P/2. In alternativa, contare un fronte in più al tick 0
(ma così i tick attivi non si ripetono più uguali dal tick 0, e il contatore `fnx_tick` cambia).

### Rilievo 3 — BASSO: con L = 1 il contatore ha larghezza 0 (D3)

D3 dice: `fnx_tick` di ⌈log2 L⌉ bit. Con L = 1 (rapporto 1:1 con la stessa fase, che T6 prova, o un clock solo di
periodo 4) la larghezza è 0. Prova: `fnx.Fnx().registro('fnx_tick', 0, 0, interno=True)` →
`ErroreFnx registro fnx_tick: larghezza 0 < 1`. Il risultato non è sbagliato: è una fermata falsa. Con L = 1 tutte
le abilitazioni valgono `const 1`, quindi il contatore non serve.

### Rilievo 4 — BASSO: frasi imprecise in "Cosa ha verificato" e in D9

- "`confronta()` vuole solo oggetti con `imposta/valuta/fronte/stato`": dai modelli di Verilator `confronta()` usa
  invece `stato_grezzo()` e l'attributo `cifre` (`banco/confronto.py`, `vl0.stato_grezzo()`,
  `getattr(vl0, "cifre", None)`). Dal banco vuole `ingressi`, `usate`, `osserva` e `finito`. La conclusione ("si
  può usare da fuori") resta vera.
- D9 ("le uscite si leggono prima dei fronti, come oggi"): `ModelloVerilator.valuta()` mette il primo clock a 0 a
  ogni chiamata, e `fronte()` fa un impulso intero 1→0 (`banco/verilator.py`, `self._metti(0, 0, 1)`). Nella
  sottoclasse vanno riscritti tutti e due. Se no, quando il primo clock è alto in un tick attivo, si ha una discesa
  e poi una salita in più.
- "chiama `_usa_clock` in 4 punti": le chiamate sono 5 (`converti.py` righe 922, 1342, 1412, 1416, 1432), in 4
  metodi. Il grep degli import fuori dalla fase 1 dà 25 file, non 24: c'è anche `n5-clock/.../prova_q.py`.

### Affermazioni di "Cosa ha verificato": ricontrollate

- Il convertitore ferma i due domini (`due domini di clock (clka e clkb)`), la discesa (`seq.clock_inv` → "clock
  generato"), il clock fatto da logica (`wire clkn = ~clk` → "clock generato") e il reset attivo basso (S8c-bis).
  Il MLIR contiene `comb.xor %rst_n, %true` e `seq.clock_inv %clk`: **vero** (rifatto). Il clock fatto da logica
  resta `seq.to_clock(comb.xor(...))` anche dopo i passi di `circt-opt`, quindi non si confonde con un vero
  `negedge`.
- `dpretet/async_fifo`: licenza MIT, il commit `606b27e` esiste, il convertitore si ferma su
  `registro sync_r2w/wq2_rptr: reset asincrono non preso direttamente da un ingresso ...`: **vero** (rifatto con
  `git clone`).
- `compila_fpga.py` riga 52 copia `g.clock`, e il lettore vuole `fnxir 0`: **vero**.
- `confronta()`: vero nella sostanza, imprecisa nei dettagli (rilievo 4).

### Stime e piani B

- Stime (9-12 g): non ho prove per contestarle. Le due correzioni dei rilievi 1 e 2 costano poco: un registro
  `interno` per ogni porta di reset e un controllo sulla fase (STIMATO: meno di 0,5 g in tutto).
- Piani B: il piano B di T2/T3 ("si restringe ai rapporti provati, es. 1:N") non copre i rilievi 1 e 2, perché non
  dipendono dal rapporto. Dipendono dal tick 0. Il piano B di D6 è proprio la scelta che lascia la differenza nel
  prodotto (rilievo 1). Gli altri piani B (secondo FIFO pubblico, abilitazione nel motore, piano B di D7, v1
  ridotta) sono ragionevoli.

## Domanda 2: `misura_q5.sh` (versione `a244b95`)

Le prove sono state fatte su copie in `/tmp/q2/` (script uguale a `a244b95`, controllato con `diff`). Strumenti finti
in `/tmp/q2/finti*` (link agli strumenti veri, con uno solo sostituito).

| Caso | Uscita dello script | Codice |
|---|---|---|
| rifiuto vero (`q.v` con un secondo clock) | `FERMATO dal convertitore: ERRORE: ... due domini di clock` | 0 |
| caso normale (`q2.v`) | `ACCETTATO ..., 5061/5092/5006` | 0 |
| `converti.py` mancante | `ERRORE: convertitore ... non trovato` | 1 |
| modulo del convertitore mancante (`leggi_mlir.py`) | `ERRORE del convertitore (uscita 1)` | 1 |
| `circt-verilog` che esce con 1 | `ERRORE del convertitore (uscita 2)` | 1 |
| `circt-opt` mancante | `ERRORE del convertitore (uscita 1): FileNotFoundError` | 1 |
| `banco_q.cpp` mancante | `ERRORE di Verilator` | 1 |
| `prova_q.py` mancante | `ERRORE nella misura ()` | 1 |
| **`verilator` rotto che esce con 0 senza scrivere niente** | **`FERMATO dal convertitore: ERRORE: Verilator --json-only: attesi un albero finale ...`** | **0** |
| **`circt-opt` rotto che esce con 0 senza testo** | **`FERMATO dal convertitore: ERRORE: atteso un solo hw.module dopo l'appiattimento, trovati 0`** | **0** |

### Rilievo 5 — MEDIO: uno strumento rotto che esce con 0 viene scritto "FERMATO"

Il filtro dello script riconosce uno strumento rotto solo dalla frase "è fallito", che `_esegui` scrive quando il
codice di uscita è diverso da 0 (`converti.py` riga 42). Se lo strumento esce con 0 ma non produce niente, oppure
produce file con altri nomi (per esempio un'altra versione di Verilator che chiama in altro modo i file di
`--dumpi-V3Width`), il convertitore dà un `ErroreConversione` normale (righe 130 e "atteso un solo hw.module"). Lo
script lo scrive "FERMATO" ed esce con 0. Nelle due prove sopra tutti e 10 i casi diventano "FERMATO". È proprio il
risultato che farebbe credere chiusi i buchi di Q5. Comandi:
`PREP=: STRUM=/tmp/q2/finti_vl0 ./scen.sh s_vl_esce0` e `PREP=: STRUM=/tmp/q2/finti_opt0 ./scen.sh s_opt_esce0`
(in `/tmp/q2`).

Voto MEDIO e non ALTO: serve uno strumento guasto che esce con 0, cosa meno comune. Per tutti i guasti elencati
nella domanda (convertitore mancante, strumento che esce con un codice diverso da 0 o che manca, banco mancante)
lo script scrive "ERRORE" ed esce con 1. Una correzione possibile: lo script controlla prima le versioni degli
strumenti, oppure accetta come "FERMATO" solo i messaggi di rifiuto che si aspetta per questi file (Q5, clock), e
tutto il resto lo scrive "ERRORE".
