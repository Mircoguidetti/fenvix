# N5, giro 14: revisore esterno del codice (seconda opinione)

Chi: revisore esterno indipendente, un'altra istanza di Claude (Opus 5.5), senza skill gstack, lanciata con i soli
file e la domanda. Data: 22/12/2026.

Bersaglio: `git diff 01063dc8 d5f512aa -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock docs/rtl-fpga/n5-clock
docs/rtl-fpga/contratti/FNX-IR-v2.md`, con più attenzione a `87351feb..d5f512aa` (giro 14: `zeri_arrivati`,
`_valori_iniziali_llhd`, nuovo ciclo in `mlir_da_verilog`, controllo nella sonda) e a `1d63612f..d5f512aa`. Repo al
commit 608887ec (ramo `claude/agenti`); il codice controllato è uguale a d5f512aa.

Domanda: per ogni design che accetta, il convertitore Verilog → FNX-IR dà gli stessi valori di Verilator (copia 0,
`--x-initial 0`) a ogni tick? Quando non può garantirlo si ferma con un messaggio?

## Esito

**NON PULITO**: 1 CRITICO, 0 ALTI, 0 MEDI, 1 BASSO.

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti, risultati qui sotto):
- Letti `converti.py` (`mlir_da_verilog`, `copie_con_zeri`, `_inserisci_iniziali`, `colonna_del_nome`,
  `_fine_istruzione`, `_valori_iniziali_llhd`, `zeri_arrivati`, `registri_diversi_da_zero`/`sonda_con`,
  `stato_senza_iniziale`), i diff di `test_converti2.py`, `fuzz_n5.py`, `fuzz_nomi.py`, `misura_giro14.sh`, e le
  parti di `RISULTATI-n5.md`, `PROGETTO-n5.md`, `FNX-IR-v2.md` toccate dal giro 14.
- Rifatto `misura_giro14.sh` con il convertitore di oggi: i 5 `u_*` si fermano, come scritto in
  `risultato_giro14.txt` (uguale).
- Conteggi di `risultato_test_converti2.txt` (65 OK, 25 accettati) e `risultato_test_forme.txt` (25 forme × 32 =
  800): coerenti con i documenti.
- Che `--mlir-print-ir-before=llhd-deseq` non mescoli i testi dei moduli: 10 corse su un design con 61 moduli,
  `_valori_iniziali_llhd` legge 61 moduli con 0 anomalie (nessun rilievo).
- Che un `initial NOME = 0;` diventi `llhd.assign` costante e che un registro 4 stati senza valore iniziale sia
  `llhd.sig : <i4>` senza valore (nessun rilievo).
- Valore iniziale che circt-verilog 1.165 dà da solo nella dichiarazione (base del rilievo 1).
- 4 controesempi nuovi (rilievo 1) con controllo senza la direttiva, e confronto con i convertitori di 87351feb e
  01063dc8.
- Prova a caso con un seme nuovo: `fuzz_nomi.py` seme 8123, 1 processo (risultato in fondo).

NON verificato:
- Non ho rifatto `test_converti2.py`, `test_forme`, i test della fase 1, PicoRV32 e `prova_pico.py`: ho solo
  controllato i conteggi nei file dei risultati.
- Prova a caso `fuzz_n5.py`: non lanciata (vincolo di 1 processo, occupato da `fuzz_nomi.py`).
- Altre versioni di circt-verilog (la frase "più fermate, non risultati sbagliati" con un'altra versione resta
  STIMATA dal codice).
- `ifdef VERILATOR` con logica diversa nei due rami: non è un rilievo (i due strumenti simulano chip diversi anche
  senza il convertitore; il limite è già scritto in `RISULTATI-n5.md`).

## Rilievo 1 — CRITICO: il controllo del giro 14 non vede lo 0 messo nel posto sbagliato quando il registro è a 2 stati (`bit`, `int`, `byte`, `shortint`, `longint`); con `` `line `` o macro su due righe la copia cambia il circuito e il convertitore accetta valori diversi da Verilator

Causa (dal codice e da misure):
1. `zeri_arrivati`, modo "dichiarazione" (registro scritto da `always_ff`), accetta la voce se il segnale ha
   `nella_dich == 0` e nessun `llhd.assign`. Ma circt-verilog 1.165 dà **da solo** il valore 0 nella dichiarazione
   ai tipi a 2 stati, anche senza nessuno 0 scritto dal convertitore. Misura (`ty.sv`, tutti scritti da
   `always_ff`, nessun valore iniziale nel sorgente):
   ```
   %a = llhd.sig %c0_i4 : <i4>     // bit [3:0]
   %b = llhd.sig %c0_i32 : <i32>   // int
   %d = llhd.sig %c0_i8 : <i8>     // byte
   %e = llhd.sig %c0_i16 : <i16>   // shortint
   %f = llhd.sig %c0_i64 : <i64>   // longint
   %g = llhd.sig : <i32>           // integer (4 stati)
   %h = llhd.sig : <i4>            // logic
   %i = llhd.sig : <i4>            // reg
   %k = llhd.sig %false : <i1>     // bit
   ```
   Per questi tipi "lo 0 è arrivato" è sempre vero: il controllo non prova niente.
2. Per gli altri tipi il controllo funziona perché ogni voce deve ricevere il suo 0 da un inserimento, e uno 0 messo
   nel posto sbagliato lascia la sua voce senza 0 (la voce torna alla sonda e l'inserimento sparisce). Con i tipi a 2
   stati la voce "arriva" lo stesso, e l'inserimento sbagliato resta nella copia.
3. Nel modo "dichiarazione" `_inserisci_iniziali` scrive ` = 0` dopo il nome se è seguito da `,`, `;` o `)`. Se la
   posizione di Verilator (spostata da `` `line `` o da una macro su due righe, le forme del giro 13) cade su una
   lettura fra parentesi `(r)` dentro un blocco, la copia diventa `(r = 0)`: un assegnamento che circt-verilog accetta
   (le parentesi bastano; misurato: `o <= (t = 0);` passa, `if (t = 0)` e `f(t = 0)` no). Il circuito che legge
   circt-verilog non è più quello del sorgente; né `zeri_arrivati` né `altrove` lo vedono (guardano solo
   `llhd.sig`/`llhd.assign` costanti).

Prova diretta sul controllo (x1, sotto): `zeri_arrivati` dà `([], [])` ("tutto arrivato, niente altrove") sia sulla
copia sbagliata sia sul **file vero senza nessuno 0 scritto**:
```
== x1, testo di circt-verilog prima di llhd-deseq (copia): ['%r = llhd.sig %c0_i4 : <i4>', '%pp = llhd.sig %c0_i4 : <i4>']
   zeri_arrivati(voci messe) -> ([], [])
== x1, file vero senza nessuno 0 scritto: ['%r = llhd.sig %c0_i4 : <i4>', '%pp = llhd.sig %c0_i4 : <i4>']
   zeri_arrivati sul file vero -> ([], [])
```

Copie scritte dal convertitore (`copie_con_zeri`, convertitore di oggi):
```
== x1: voci da azzerare [('q.r', 'dichiarazione')]; messe ['r']
  riga 7 vera : always_ff @(posedge clk) begin if (c) r <= 4'd4; pp <= (r); end
  riga 7 copia: always_ff @(posedge clk) begin if (c) r <= 4'd4; pp <= (r = 0); end
== x3: voci da azzerare [('q.t', 'dichiarazione')]; messe ['t']
  riga 4 vera : if (1) begin : g reg [3:0] t = 0; reg [3:0] u = 0; always @(posedge clk) begin t <= x; u <= (t); end end `DUE
  riga 4 copia: if (1) begin : g reg [3:0] t = 0; reg [3:0] u = 0; always @(posedge clk) begin t <= x; u <= (t = 0); end end `DUE
== x4: voci da azzerare [('q.t', 'dichiarazione')]; messe ['t']
  riga 3 vera : always @(posedge clk) begin t <= x; v <= (t); end
  riga 3 copia: always @(posedge clk) begin t <= x; v <= (t = 0); end
== x5: voci da azzerare [('q.n', 'dichiarazione')]; messe ['n']
  riga 7 vera : always_ff @(posedge clk) begin if (c) n <= n + 1; pp <= (n) == 3 ? 4'd1 : 4'd0; end
  riga 7 copia: always_ff @(posedge clk) begin if (c) n <= n + 1; pp <= (n = 0) == 3 ? 4'd1 : 4'd0; end
```

Confronto con Verilator (banco `prova2.py`: `prepara` + `corsa`, o `prepara_senza_pfrw` + `corsa_senza_pfrw` per x3
che ha un nome in un blocco generate, H5; semi 3 e 5, modi v2 e v0, 200 tick attivi, clock `clk=2`, come
`misura_giro14.sh`). Programma: `/tmp/r54/bin/prova.py FILE TOP [solo]` (copiato sotto). Il percorso del file va dato
assoluto, perché `` `line `` scrive il percorso assoluto (con un percorso relativo Verilator vede due file con lo
stesso nome e il convertitore si ferma per "file con lo stesso nome in cartelle diverse": fermata, non errore).
```
== x1 (convertitore d5f512aa)
ACCETTATO
  seme 3 v2: DIFFERENZA: tick attivo 1 (tick base 2): registro r diverso: interprete 0x0, verilator 0x4
  seme 3 v0: DIFFERENZA: tick attivo 1 (tick base 2): registro r diverso: interprete 0x0, verilator 0x4
  seme 5 v2: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x0, verilator 0x4
  seme 5 v0: DIFFERENZA: tick attivo 0 (tick base 0): registro r diverso: interprete 0x0, verilator 0x4
== x3 (convertitore d5f512aa)
ACCETTATO
  seme 3 v2: DIFFERENZA: tick attivo 2 (tick base 4): uscita o1 diversa: interprete 0x2, verilator senza --public-flat-rw 0xb
  seme 3 v0: DIFFERENZA: tick attivo 2 (tick base 4): uscita o1 diversa: interprete 0x2, verilator senza --public-flat-rw 0xb
  seme 5 v2: DIFFERENZA: tick attivo 2 (tick base 4): uscita o1 diversa: interprete 0x5, verilator senza --public-flat-rw 0x1
  seme 5 v0: DIFFERENZA: tick attivo 2 (tick base 4): uscita o1 diversa: interprete 0x5, verilator senza --public-flat-rw 0x1
== x4 (convertitore d5f512aa)
ACCETTATO
  seme 3 v2: DIFFERENZA: tick attivo 0 (tick base 0): registro u/t diverso: interprete 0x0, verilator 0x9
  seme 3 v0: DIFFERENZA: tick attivo 0 (tick base 0): registro u/t diverso: interprete 0x0, verilator 0x9
  seme 5 v2: DIFFERENZA: tick attivo 0 (tick base 0): registro u/t diverso: interprete 0x0, verilator 0x4
  seme 5 v0: DIFFERENZA: tick attivo 0 (tick base 0): registro u/t diverso: interprete 0x0, verilator 0x4
== x5 (convertitore d5f512aa)
ACCETTATO
  seme 3 v2: DIFFERENZA: tick attivo 1 (tick base 2): registro n diverso: interprete 0x0, verilator 0x1
  seme 3 v0: DIFFERENZA: tick attivo 1 (tick base 2): registro n diverso: interprete 0x0, verilator 0x1
  seme 5 v2: DIFFERENZA: tick attivo 0 (tick base 0): registro n diverso: interprete 0x0, verilator 0x1
  seme 5 v0: DIFFERENZA: tick attivo 0 (tick base 0): registro n diverso: interprete 0x0, verilator 0x1
```
Controlli: gli stessi design senza le righe `` `line `` (x0, x4c, x5c) o con la macro scritta per esteso sulla riga
(x3c) sono accettati con 0 differenze in tutte e 4 le corse: i design sono validi e le differenze vengono solo
dall'inserimento sbagliato.
```
== controllo x0 (senza `line/macro)   ACCETTATO, 4 corse: 0 differenze
== controllo x3c (senza `line/macro)  ACCETTATO, 4 corse: 0 differenze
== controllo x4c (senza `line/macro)  ACCETTATO, 4 corse: 0 differenze
== controllo x5c (senza `line/macro)  ACCETTATO, 4 corse: 0 differenze
```
Con un registro a 4 stati (x1 con `reg [3:0]` al posto di `bit [3:0]`) il convertitore di oggi si ferma (q.r alla
sonda): il buco è solo dei tipi a 2 stati. Convertitori vecchi sugli stessi file: 87351feb (giro 13) accetta x1, x3,
x4, x5 con le stesse differenze; 01063dc8 (prima degli zeri) li accetta tutti con 0 differenze. Il buco c'è dal giro
10 e il giro 14 non lo chiude.

Frasi dei documenti smentite:
- `RISULTATI-n5.md` riga 64: "dal giro 14 ogni registro il cui 0 non si ritrova nel testo di circt-verilog (per
  esempio … dopo un `` `line ``, in una macro su più righe)" resta alla sonda: in x1/x3/x4/x5 lo 0 non va alla
  dichiarazione e il registro non va alla sonda.
- `RISULTATI-n5.md` righe 77-80 (il controllo verifica "che il suo valore iniziale sia 0") e righe 637-645;
  `FNX-IR-v2.md` righe 150-158: "controlla … che ogni valore scritto sia arrivato al suo registro … se un valore è
  arrivato a una variabile che non è sua … si rifà tutto senza copie". Per i tipi a 2 stati il valore 0 c'è anche
  senza inserimento, e un valore finito in un'espressione (x1, x5) o su un'altra variabile (`g.t` in x3, `s.t` in x4)
  non si vede.
- `RISULTATI-n5.md` righe 42-44 e 283-287: "dal giro 14 tutti e 5 si fermano" è vero per i 5 `u_*` (rifatto), ma le
  stesse forme (`` `line `` di `u_a4`/`u_r1`, macro su due righe di `u_r2`) con un registro `bit`/`int` sono accettate
  sbagliate.

Possibile correzione (STIMATO, non provato): non contare come prova il valore che circt-verilog dà da solo (per i
tipi a 2 stati, o in generale confrontare con il testo di circt-verilog sui file veri: se il segnale ha già 0 senza
copie, l'arrivo non prova niente); e/o controllare con `--mlir-print-debuginfo` che il `loc` del `llhd.sig` della voce
sia la riga e la colonna dove è stato scritto lo 0, e che il testo inserito non stia dentro un blocco. Per i tipi a 2
stati lo 0 non serve (circt-verilog lo dà già, ed è il valore della copia 0 di Verilator): si potrebbe non scriverlo.

### File dei controesempi

Il programma che scrive i quattro file (`` `line `` vuole il percorso vero del file, e le colonne vanno allineate con
la riga bersaglio: per questo sono generati). Rifatto: le uscite sono identiche ai file provati.
```python
"""Scrive i 4 controesempi del giro 14 in DIR/x1 ... DIR/x5 (q.sv). Uso: python3 -I genera.py DIR"""
import os, sys
D = sys.argv[1]

def scrivi(nome, righe):
    os.makedirs(os.path.join(D, nome), exist_ok=True)
    f = os.path.join(D, nome, "q.sv")
    with open(f, "w") as h:
        h.write("\n".join(righe).replace("@SELF@", f))   # `line vuole il percorso vero del file

def allinea(prima, riga, nome):
    """dichiarazione `prima ... nome;` con il nome alla colonna di `(nome)` in `riga`"""
    k = riga.index(f"({nome})") + 1
    return prima + " " * (k - len(prima)) + f"{nome};"

# x1: `line, bit, il (r) e' nello stesso always_ff
t = "  always_ff @(posedge clk) begin if (c) r <= 4'd4; pp <= (r); end"
scrivi("x1", ["module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);",
              "`line 7 \"@SELF@\" 0", allinea("  bit [3:0]", t, "r"), "`line 5 \"@SELF@\" 0",
              "  reg [3:0] pp = 0;", "  assign o = r;", t, "  assign p = pp;", "endmodule", ""])
# x3: macro su due righe (forma u_r2), bit; il (t) e' di g.t in un blocco generate
l4 = "  if (1) begin : g reg [3:0] t = 0; reg [3:0] u = 0; always @(posedge clk) begin t <= x; u <= (t); end end `DUE"
k = l4.index("(t)") + 1
scrivi("x3", ["`define DUE reg [3:0] a = 0; \\", " " * (k - len("bit [3:0] ")) + "bit [3:0] t;",
              "module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);", l4,
              "  always_ff @(posedge clk) a <= x;", "  always_ff @(posedge clk) if (c) t <= 4'd4;",
              "  assign o0 = t;", "  assign o1 = g.u ^ a;", "endmodule", ""])
# x4: `line verso un altro modulo (forma u_r1), int
l3 = "  always @(posedge clk) begin t <= x; v <= (t); end"
scrivi("x4", ["module s(input clk, input [3:0] x, output [3:0] y);", "  reg [3:0] t = 0; reg [3:0] v = 0;", l3,
              "  assign y = v;", "endmodule",
              "module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);",
              "  s u(.clk(clk), .x(x), .y(o1));", "`line 3 \"@SELF@\" 0", allinea("  int", l3, "t"),
              "`line 10 \"@SELF@\" 0", "  always_ff @(posedge clk) if (c) t <= 4;", "  assign o0 = t[3:0];",
              "endmodule", ""])
# x5: `line, contatore int
t5 = "  always_ff @(posedge clk) begin if (c) n <= n + 1; pp <= (n) == 3 ? 4'd1 : 4'd0; end"
scrivi("x5", ["module q(input clk, input c, output [3:0] o, output [3:0] p);", "`line 7 \"@SELF@\" 0",
              allinea("  int", t5, "n"), "`line 5 \"@SELF@\" 0", "  reg [3:0] pp = 0;", "  assign o = n[3:0];", t5,
              "  assign p = pp;", "endmodule", ""])
```

Come appaiono (`@SELF@` = percorso del file; gli spazi allineano il nome alla colonna di `(nome)`):

x1 (`` `line ``, `bit`):
```verilog
module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);
`line 7 "@SELF@" 0
  bit [3:0]                                               r;
`line 5 "@SELF@" 0
  reg [3:0] pp = 0;
  assign o = r;
  always_ff @(posedge clk) begin if (c) r <= 4'd4; pp <= (r); end
  assign p = pp;
endmodule
```
x3 (macro su due righe, `bit`; la seconda riga della macro ha 85 spazi prima di `bit`):
```verilog
`define DUE reg [3:0] a = 0; \
                                                                                     bit [3:0] t;
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  if (1) begin : g reg [3:0] t = 0; reg [3:0] u = 0; always @(posedge clk) begin t <= x; u <= (t); end end `DUE
  always_ff @(posedge clk) a <= x;
  always_ff @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
  assign o1 = g.u ^ a;
endmodule
```
x4 (`` `line `` verso un altro modulo, `int`):
```verilog
module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t = 0; reg [3:0] v = 0;
  always @(posedge clk) begin t <= x; v <= (t); end
  assign y = v;
endmodule
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s u(.clk(clk), .x(x), .y(o1));
`line 3 "@SELF@" 0
  int                                       t;
`line 10 "@SELF@" 0
  always_ff @(posedge clk) if (c) t <= 4;
  assign o0 = t[3:0];
endmodule
```
x5 (`` `line ``, contatore `int`):
```verilog
module q(input clk, input c, output [3:0] o, output [3:0] p);
`line 7 "@SELF@" 0
  int                                                      n;
`line 5 "@SELF@" 0
  reg [3:0] pp = 0;
  assign o = n[3:0];
  always_ff @(posedge clk) begin if (c) n <= n + 1; pp <= (n) == 3 ? 4'd1 : 4'd0; end
  assign p = pp;
endmodule
```

Banco usato (`/tmp/r54/bin/prova.py`; con `FNX_CONVERTI=...` carica un altro `converti.py`, come `misura_giro14.sh`):
```python
"""uso: python3 -I prova.py FILE TOP [solo] [clk=2 ...]"""
import os, sys, tempfile, shutil, importlib.util
sys.path.insert(0, "/home/user/fenvix/lab/rtl-fpga/fase1/fnxir")
alt = os.environ.get("FNX_CONVERTI")
if alt:
    spec = importlib.util.spec_from_file_location("converti", alt)
    m = importlib.util.module_from_spec(spec); sys.modules["converti"] = m; spec.loader.exec_module(m)
sys.path.insert(0, "/home/user/fenvix/lab/rtl-fpga/n5-clock/fnxir2")
import prova2 as P, banco2 as B2
C = sys.modules["converti"]
f, top = sys.argv[1], sys.argv[2]
solo = "solo" in sys.argv[3:]
clocks = [a for a in sys.argv[3:] if "=" in a] or ["clk=2"]
resets = [a[6:] for a in sys.argv[3:] if a.startswith("reset:")]
cart = tempfile.mkdtemp(prefix="r54_", dir="/tmp/r54")
try:
    try:
        p = P.prepara([f], top, clocks, cart)
    except C.ErroreConversione as e:
        print("FERMATO:", str(e)[:300]); sys.exit(0)
    print("ACCETTATO")
    if solo:
        P.prepara_senza_pfrw(p, [f], cart)
    for seme in (3, 5):
        for modo in ("v2", "v0"):
            try:
                if solo:
                    P.corsa_senza_pfrw(p, modo, seme, 200, resets)
                else:
                    P.corsa(p, modo, seme, 200, resets)
                print(f"  seme {seme} {modo}: 0 differenze")
            except B2.Differenza as e:
                print(f"  seme {seme} {modo}: DIFFERENZA: {str(e)[:200]}")
finally:
    shutil.rmtree(cart, True)
```
Comandi: `source /home/claude/strumenti/ambiente.sh; python3 -I genera.py /tmp/r54/gen; python3 -I prova.py
/tmp/r54/gen/x1/q.sv q` (x3 con `solo`). Le prove sono state fatte in `/tmp/r54/x1`, `x3`, `x4`, `x5` con file
identici (controllato con `diff`) e rifatte da `gen/x1`.

Perché la prova a caso non lo vede: `fuzz_nomi.py` e `fuzz_n5.py` usano solo `reg [3:0]` (4 stati) per i registri
senza valore iniziale, e nessuna forma mette una lettura `(nome)` alla colonna data da Verilator.

## Rilievo 2 — BASSO: i numeri della prova a caso nei documenti sono del convertitore del giro 13, non di quello di oggi

`RISULTATI-n5.md` (sezione "Verificato", riga "Prova a caso (sezione 9): … 0 differenze silenziose; più 2000 moduli
della prova mirata sui nomi") e la tabella del giro 13 nella sezione 9 (righe "oggi") sono misure fatte con 87351feb.
Al commit d5f512aa (e a 608887ec) non c'è `fuzz/risultato_fuzz_giro14.txt` (c'è solo `risultato_giro14.sh` che lo
scrive): `git ls-tree -r --name-only 608887ec lab/rtl-fpga/n5-clock/fuzz | grep giro14` dà solo
`lab/rtl-fpga/n5-clock/fuzz/risultato_giro14.sh`. Chi legge "0 differenze silenziose" nella sezione Verificato al
giro 14 lo prende per il convertitore di oggi. Se le corse in `/tmp/n5fz` finiscono e il file viene scritto, il
rilievo cade; comunque va scritto quale convertitore ha dato quei numeri.

## Prova a caso con un seme nuovo

`python3 -I lab/rtl-fpga/n5-clock/fuzz/fuzz_nomi.py 400 8123 1 /tmp/r54/fzn8123` (1 processo, convertitore di
oggi): 400 casi, 0 accettati diversi da Verilator, 71 accettati uguali, 329 fermati, 0 errori. Per forma (casi
che la contengono, accettati uguali / fermati): semplice 26/48, escape_attributo 7/68, escape_generate 9/89, escape
13/70, macro 4/69, commento_dich 5/50, commento_nome 9/66, ifdef_verilator 10/63, macro_due_righe 3/74, line 8/73.
Coerente con i documenti per le forme del generatore; non vede il rilievo 1 (solo `reg`, vedi sopra).
