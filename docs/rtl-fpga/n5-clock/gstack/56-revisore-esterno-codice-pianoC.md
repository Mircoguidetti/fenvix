# 56 — Revisore esterno del codice N5, piano C (dopo la correzione di memorie_tolte)

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti, risultati qui sotto):
- Il diff `d5f512aa..47210950` su `lab/rtl-fpga/fase1`, `lab/rtl-fpga/n5-clock`, `docs/rtl-fpga/n5-clock` e
  `FNX-IR-v2.md`, letto per intero nei file di codice (`converti.py`: `valori_iniziali_non_supportati`,
  `mlir_da_verilog`, `stato_senza_iniziale`, `_scritture`, `registri_diversi_da_zero`/`sonda_con`, `zeri_arrivati`,
  `_valori_iniziali_llhd`, `_inserisci_iniziali`, `colonna_del_nome`, `memorie_tolte`, `_elementi_per_nome`;
  `converti2.py` `_sorgente_negedge`; `forme_negedge.py`). Fra `47210950` e `c4d21662` questi file non cambiano.
- 3 controesempi accettati dal convertitore che danno valori diversi da Verilator (copia 0), con il banco del repo
  (`fnxir2/prova2.py`: `prepara` + `corsa`, modi v2 e v0, semi 3 e 5, 200 tick attivi), più una fermata sbagliata.
- Per ogni controesempio: se il convertitore di `d5f512aa` lo fermava (stesso `converti.py` caricato al posto di
  quello attuale).
- Prova a caso con 1 processo: `fuzz_n5.py 400 6067 1` → 400 casi, 23 accettati uguali, 377 fermati, 0 diversi;
  `fuzz_nomi.py 300 6073 1` → 300 casi, 39 accettati uguali, 261 fermati, 0 diversi. La grammatica non genera le
  forme dei controesempi qui sotto.
- Altre forme provate e fermate (nessun rilievo): variabile con `initial` e blocco con fronte, memoria e registro
  scritti da un task chiamato da un blocco con fronte (`<=` e `=`), blocco `always @(clk) if (clk)`, registro con bit
  costanti scritti a pezzi, `D6` con lo stesso nome in due moduli e un solo `` `line `` (visto da tutti e due).

NON verificato:
- Non ho rifatto PicoRV32 (`.fnx` identico, 621.533 cicli), `test_converti2.py`, `test_forme`, i giri 8-14 dei
  controesempi: ho solo letto i file dei risultati (68 su 68 in `risultato_test_converti2.txt`).
- Non ho cercato altre forme con più di 700 casi a caso; la prova a caso dice poco sulle forme rare.

Chi sono: revisore esterno indipendente (un'altra istanza di Claude, Opus 5.5), ricevuto solo i file e la domanda.
Data: 22/12/2026. Bersaglio: `git diff d5f512aa 47210950 -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock
docs/rtl-fpga/n5-clock docs/rtl-fpga/contratti/FNX-IR-v2.md` e codice risultante (ramo `claude/agenti`, `c4d21662`).

## Esito: NON PULITO

Rilievi provati: **CRITICO 2, ALTO 1, MEDIO 0, BASSO 2**.

| # | Voto | Cosa | Nuovo in 47210950? |
|---|---|---|---|
| 1 | CRITICO | `memorie_tolte`: la voce unica per nome tiene il numero di elementi di una sola copia del modulo; una variante più grande con un elemento costante passa | sì (d5f512aa lo fermava) |
| 2 | CRITICO | `memorie_tolte`: un elemento scritto a pezzi diventa due registri e copre un elemento sostituito da una costante | no (c'era già in d5f512aa) |
| 3 | ALTO | D6 aggirato: registro con lo stesso nome in un altro modulo e `` `line `` dentro `ifndef/ifdef VERILATOR` (stesso circuito per i due strumenti) | no (la chiave per nome è del giro 14) |
| 4 | BASSO | `memorie_tolte`: memoria giusta in un modulo con due dimensioni fermata per sbaglio | no |
| 5 | BASSO | Documenti: "`line visto solo da circt-verilog" per `c14_d6a` è smentito; "si fermano, qualunque sia la forma (… parametri)" smentito dai rilievi 1-2 | — |

Programma di prova usato per tutti (scritto da me in `/tmp/r56/prova.sh`, testo completo in fondo):
`prova.sh FILE TOP [RESET]` → `prova2.prepara([FILE], TOP, ["clk=2"])` poi `prova2.corsa` nei modi v2 e v0, semi 3 e 5,
200 tick attivi; stampa l'errore del convertitore o le differenze.

## Rilievo 1 — CRITICO: memoria in un modulo con due dimensioni, accettata con un elemento costante

**Dove.** `converti.py`, `memorie_tolte` (righe 1426-1432 di `c4d21662`): la correzione del giro 14 tiene una sola voce
per `(modulo, nome)`:

```python
lista = per_modulo.setdefault(a["modulo"], [])
if not any(b["nome"] == a["nome"] for b in lista):
    lista.append(a)
```

Le voci delle copie di Verilator (una per insieme di parametri) hanno però `elementi` diversi quando la dimensione
dipende da un parametro. Si tiene il numero della prima copia visitata (`_nodi` visita l'albero a pila: l'ultimo
`MODULE` dell'albero viene prima), e lo si confronta con i registri di **ogni** hw.module
(`elementi.get(h, {}).get(a["testo"], 0) < a["elementi"]`). Se la voce tenuta è quella piccola (2 elementi), nella
variante grande (3 elementi) bastano 2 registri: il terzo elemento, scritto solo con una costante, che circt-verilog
sostituisce con la costante, non si vede.

**Controesempio** (`c56_1_memoria_varianti_elementi.v`, completo):

```verilog
module m #(parameter N = 4) (input clk, input w, input [7:0] d, input [1:0] a, output [7:0] q);
  reg [7:0] mem [0:N-1];
  always @(posedge clk) begin
    if (w) begin
      mem[0] <= d;
      mem[1] <= d + 8'd1;
      if (N > 2) mem[N-1] <= 8'd7;
    end
  end
  assign q = (a < N) ? mem[a] : 8'd0;
endmodule
module cima (input clk, input w, input [7:0] d, input [1:0] a, output [7:0] qa, output [7:0] qb);
  m #(.N(3)) ua (.clk(clk), .w(w), .d(d), .a(a), .q(qa));
  m #(.N(2)) ub (.clk(clk), .w(w), .d(d), .a(a), .q(qb));
endmodule
```

**Prova.**

```
$ bash /tmp/r56/prova.sh /tmp/r56/m4_32.v cima
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita qa diversa: interprete 0x7, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita qa diversa: interprete 0x7, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita qa diversa: interprete 0x7, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita qa diversa: interprete 0x7, verilator 0x0
```

Dentro (`/tmp/r56/dbg.py`: `valori_iniziali_non_supportati` + `memorie_tolte` sullo stesso testo):

```
array {... 'nome': 'mem', ... 'elementi': 2}      <- voce tenuta
array {... 'nome': 'mem', ... 'elementi': 3}      <- voce scartata dalla correzione
moduli ['m', 'm_0', 'cima']
elementi {'m': {'mem': 2}, 'm_0': {'mem': 2}, 'cima': {}}   <- m_0 (N=3) ha solo 2 registri: mem[2] = hw.constant 7
tolte []
```

Con le istanze in ordine inverso (`N(2)` poi `N(3)`, file `/tmp/r56/m4_23.v`) la voce tenuta è quella da 3 e la
memoria si ferma: l'esito dipende dall'ordine dei moduli nell'albero di Verilator.
Il `converti.py` di `d5f512aa` (prima della correzione) ferma `m4_32.v`:

```
/tmp/r56/m4_32.v fermato: costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator ... (memoria senza
valore iniziale che circt-verilog non tiene come memoria: m.mem (e,2:13,2:16)) ...
```

Quindi è una regressione della correzione di questo commit. Correzione possibile: tenere per ogni variante il numero
di elementi giusto, o almeno il massimo fra le voci con lo stesso nome (il massimo ferma anche il rilievo 4, in modo
sicuro).

## Rilievo 2 — CRITICO: elemento scritto a pezzi conta due volte, l'elemento costante non si vede

**Dove.** `memorie_tolte` + `_elementi_per_nome`: per un array diviso in registri si contano i `seq.firreg` senza nome
la cui posizione cade sul nome dell'array, e si accetta se sono almeno quanti gli elementi. Un elemento scritto a
pezzi (`mem[0][3:2] <= …; mem[0][1:0] <= …;`) diventa due registri da 2 bit: il conto arriva a 2 anche se l'altro
elemento è stato sostituito da una costante.

**Controesempio** (`c56_3_memoria_elemento_diviso.v`, completo):

```verilog
module cima (input clk, input w, input a, input [3:0] d, output [3:0] q);
  reg [3:0] mem [0:1];
  always @(posedge clk) if (w) begin
    mem[0][3:2] <= d[3:2];
    mem[0][1:0] <= ~d[1:0];
    mem[1] <= 4'd9;
  end
  assign q = mem[a];
endmodule
```

**Prova.**

```
$ circt-verilog --ir-hw --top=cima t8.v | grep -E "firreg|firmem"
    %6 = seq.firreg %5 clock %clk : i2
    %8 = seq.firreg %7 clock %clk : i2          <- solo mem[0], in due pezzi; mem[1] è la costante 9
$ python3 -I /tmp/r56/dbg.py t8.v cima
elementi {'cima': {'mem': 2}}   ->   tolte []
$ bash /tmp/r56/prova.sh /tmp/r56/t8.v cima
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita q diversa: interprete 0x9, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita q diversa: interprete 0x9, verilator 0x0
  seme 5 modo v2: 0 differenze
  seme 5 modo v0: 0 differenze
```

Anche il `converti.py` di `d5f512aa` lo accetta (`/tmp/r56/t8.v accettato da d5f512aa`): c'era già, non è della
correzione. È una forma comune (scrittura di una parte di un elemento). Il conto dei registri non dice quali
elementi ci sono: serve contare i bit (somma delle larghezze dei registri = elementi × larghezza) o fermare quando un
elemento è scritto a pezzi.

## Rilievo 3 — ALTO: D6 aggirato con lo stesso nome in un altro modulo

**Dove.** `converti2.py` `_sorgente_negedge`: dal giro 14 si usano i blocchi con chiave = posizione del registro nel
MLIR **e** nome uguale all'ultima parte del nome del registro. Il nome non distingue due variabili con lo stesso nome
in moduli diversi. Se circt-verilog e Verilator danno al registro sbagliato due posizioni diverse e la posizione di
circt-verilog è quella di un registro `k` di un altro modulo scritto nella forma buona, contano solo i blocchi
dell'altro modulo.

Verilator applica `` `line `` anche dentro `` `ifndef VERILATOR `` (misurato, rilievo 5), ma prende l'ultimo: con un
`` `line `` per circt-verilog seguito da uno solo per Verilator, le posizioni si separano. **Il circuito è lo stesso
per i due strumenti** (l'`ifdef` cambia solo i numeri di riga), quindi non è il limite scritto in `forme_negedge.py` e
in RISULTATI ("due circuiti diversi … non si vede").

**Controesempio** (`c56_2_d6_stesso_nome_line.v`, completo; `@SELF@` = percorso assoluto del file stesso, come in
`misura_giro14c.sh`):

```verilog
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifndef VERILATOR
`line 17 "@SELF@" 0
`endif
`ifdef VERILATOR
`line 90 "@SELF@" 0
`endif
  reg [3:0] k = 4'd0;
`line 11 "@SELF@" 0
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  a u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
//
//
//
//
//
module a(input clk, input rst_n, input [3:0] x, output [3:0] o);
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
```

**Prova.**

```
$ sed "s#@SELF@#/tmp/r56/d6run/q.v#" d6z.v > d6run/q.v
$ bash /tmp/r56/prova.sh /tmp/r56/d6run/q.v q rst_n
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
```

Dentro: `forme_negedge` = `{('q.v', 21, 13): [('k', [('POS', True), ('NEG', True)])]}` (solo `a.k`; `q.k` per
Verilator è alla riga 91, fuori dal file, e resta fuori); nel MLIR `q.k` e `u/k` hanno tutti e due
`loc("…q.v":21:13)`. Lo stesso design con `q.k` al suo posto (`/tmp/r56/d6y.v`) si ferma con il messaggio D6. È la
stessa classe del rilievo critico del giro 14 (`c14_d6a/c`), con nomi uguali in moduli diversi invece che nomi
diversi. Voto ALTO e non CRITICO perché servono `` `line `` e `ifdef VERILATOR`. Correzione possibile: chiave con
modulo e nome (Verilator sa il modulo di ogni variabile, il MLIR il hw.module), o fermare quando due variabili
qualsiasi hanno la stessa posizione in uno dei due strumenti.

## Rilievo 4 — BASSO: memoria giusta con due dimensioni fermata per sbaglio

Stesso punto del rilievo 1, verso sicuro: con la voce tenuta da 3 elementi, la variante da 2 (giusta) ha 2 registri <
3 e si ferma. File `/tmp/r56/m2.v` (come `c56_1` con `mem[N-1] <= d + 8'd2`, istanze `N(2)` e `N(3)`):

```
$ bash /tmp/r56/prova.sh /tmp/r56/m2.v cima
ERRORE del convertitore: ... (memoria senza valore iniziale che circt-verilog non tiene come memoria: m.mem (e,2:13,2:16)) ...
elementi {'m': {'mem': 2}, 'm_0': {'mem': 3}, 'cima': {}}   (circt-verilog tiene tutti gli elementi in tutte e due)
```

È la stessa famiglia della fermata sbagliata U5 che il commit voleva togliere (memoria in un modulo con più insiemi di
parametri); la fermava anche `d5f512aa`.

## Rilievo 5 — BASSO: frasi smentite dalle misure

1. `RISULTATI-n5.md` r. 660 e `misura_giro14c.sh` r. 8: "`c14_d6a` con il `` `line `` visto solo da circt-verilog".
   Misura: Verilator applica il `` `line `` dentro `` `ifndef VERILATOR ``:
   ```
   $ verilator --json-only --dump-tree-json ... --top-module q d6a/q.v   (c14_d6a con @SELF@ sostituito)
   b f,10:13,10:14
   k f,10:13,10:14
   ```
   (circt-verilog: `%k` e `%b` tutti e due `loc("d6a/q.v":10:13)`). In `c14_d6a` le due variabili hanno la stessa
   posizione per **tutti e due** gli strumenti; l'idea che `ifndef VERILATOR` nasconda un `` `line `` a Verilator è
   sbagliata (conta per chi scrive nuovi controlli sulle posizioni).
2. `FNX-IR-v2.md` r. 120 e docstring di `memorie_tolte` (r. 1423): le memorie che circt-verilog non tiene "si fermano,
   qualunque sia la forma (elementi costanti, …, parametri)"; RISULTATI §8 "Corretti: una voce per nome". Smentite
   dai rilievi 1 e 2.

## Programmi usati (in /tmp/r56, non nel repo)

`/tmp/r56/prova.sh`:

```bash
#!/bin/bash
F=$1; TOP=$2; RST=${3:-}; T=${4:-200}
source /home/claude/strumenti/ambiente.sh >/dev/null 2>&1
python3 -I - /home/user/fenvix/lab/rtl-fpga/n5-clock/fnxir2 "$F" "$TOP" "$RST" "$T" <<'PY' 2>&1 | cut -c1-400
import os, sys, tempfile
sys.path.insert(0, sys.argv[1])
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
reset = [x for x in sys.argv[4].split(",") if x]
with tempfile.TemporaryDirectory(prefix="r56_") as lavoro:
    try:
        p = P.prepara([sys.argv[2]], sys.argv[3], ["clk=2"], lavoro)
    except C.ErroreConversione as e:
        print("ERRORE del convertitore:", str(e)[:300]); sys.exit(0)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                P.corsa(p, modo, seme, int(sys.argv[5]), reset)
                print(f"  seme {seme} modo {modo}: 0 differenze")
            except B2.Differenza as e:
                print(f"  seme {seme} modo {modo}: DIFFERENZA: {str(e)[:300]}")
PY
```

Convertitore di `d5f512aa`: `git show d5f512aa:lab/rtl-fpga/fase1/fnxir/converti.py > /tmp/r56/vecchio/converti.py`,
caricato con `importlib` al posto di `converti` (con `fase1/fnxir` nel percorso per `istanze`), poi
`mlir_da_verilog([file], "cima")`.

Controesempi completi: `/tmp/r56/ce/c56_1_memoria_varianti_elementi.v`, `/tmp/r56/ce/c56_2_d6_stesso_nome_line.v`
(con `@SELF@`), `/tmp/r56/ce/c56_3_memoria_elemento_diviso.v`; il testo è anche qui sopra.
