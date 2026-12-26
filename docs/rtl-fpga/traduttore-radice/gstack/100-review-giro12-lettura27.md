> **Ventisettesima lettura del giro 12 (26/12/2026): NON pulita; nell'insieme NON pulita** (un critico in `100`). Rapporto salvato così come l'ha scritto il revisore, sul codice `b131eb54`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 168-182). Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass27/reviewer_a/`; righe con il valore giusto: `casi/tables/r27_a.txt` e `r27_c.txt`.

NON PULITO: 1 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO, 4 AVVISO

Lettura 27, lettore A. Commit letto `b131eb54`, confrontato con `d89bdff4`. Percorsi: `F` = `/tmp/rev_g27_a/findings`, codice in `lab/rtl-fpga/traduttore-radice/front`.

| # | Voto | Cosa succede | Nato con questo diff? | Prova |
|---|---|---|---|---|
| 1 | CRITICO | Un clock dato, letto solo da un latch che fa partire un processo, diventa un ingresso normale: uscite sbagliate, nessuna nota | No. È il critico della lettura 26 (clock letto solo da un `iff`), corretto a metà | `F/crit3/j6.sv`, `j7.sv` |
| 2 | MEDIO | Fermata falsa: un processo per riga su un vettore piatto, `if (i < 6) v[g*6 + i] <= ...` | No. È il rilievo 2 della lettura 26, corretto solo per `v[g][i]` | `F/r7v/ra.sv`, `F/flat27/fb.sv` |
| 3 | BASSO | Nota falsa "a function that never gives its result" su ogni funzione `static` di una classe con un `for` | Sì | `F/em1/n3, n4, n7, n9` |
| 4 | BASSO | Nota falsa "make one module for both" quando i parametri hanno larghezze diverse | Sì | `F/mg2.sv`, `F/ord/all.sv` (`o1`) |
| 5 | BASSO | Il tempo cresce con il quadrato su un solo `casez` o `?:` grande con cifre `x` | Sì | `F/big/decA800.sv`, `ternz_600.sv` |
| 6 | AVVISO | Lettura in parte fuori da una struct o union impaccata: nessuna nota | La regola è nuova, il caso manca | `F/av/av1.sv` |
| 7 | AVVISO | Come 6, se la posizione è `$clog2`, `$left`, `$high`, `$bits`, un `?:` o un elemento di una tabella costante | La regola è nuova, il caso manca | `F/av/av2.sv`, `av2b.sv`, `av2c.sv` |
| 8 | AVVISO | Come 6, se la posizione usa `/`, `%` o due parametri che cambiano fra le copie | La regola è nuova, il caso manca | `F/av/av3.sv` |
| 9 | AVVISO | Scrittura tutta fuori da un campo: la nota c'è con una copia sola, sparisce se un'altra copia ha misure diverse | La correzione del rilievo 9 della lettura 26 è a metà | `F/wf/w.sv` |

## 1. CRITICO: il clock letto solo da un latch che fa partire un processo

```
module j6(input cc, en, output logic [7:0] o);
  logic l0; always_latch if (!en) l0 = cc;
  wire g = en & l0;
  always_ff @(posedge g) o <= o + 1;
endmodule
```
Comando, dalla cartella `front`: `FRONT_PLAIN=all python3 -I check.py F/crit3/j6.sv j6 - cc=6`
```
DIFFERENZA tick 0: register j6.l0: ours 0x0, Verilator 0x1
DIFFERENZA tick 23: output o: ours 0x2, Verilator 0x1        (107 in all)
```
Nessuna nota. Secondo circuito, con un clock vero in più (`j7.sv`, un latch che tiene la fase del clock lento): `clk=2,slow=6@1` dà `tick 7: output hits: ours 0x0, Verilator 0x1 (117 in all)`, nessuna nota.

- Icarus, con gli stessi clock, ci dà torto: j6 al tick 23 `o`: Icarus 0, noi 1; j7 al tick 1 `hits`: Icarus 1, noi 0. Con la correzione qui sotto siamo uguali a Icarus **e** a Verilator in tutti e due i circuiti, quindi i due simulatori sono d'accordo fra loro. (I banchi di Icarus e di `check.py` sono diversi, per questo i numeri per tick non coincidono.)
- Succede solo con i clock **dati**. Se li trova il traduttore, j6 e j7 sono giusti.
- Sbagliati allo stesso modo: `F/crit3/j8`, `F/crit2/j1`-`j5` (con una nota che parla d'altro), `F/sib/b2, b6, b9`. In `F/lw/q1, q5` e `F/g_d/c125` è sbagliato solo il registro del latch, le uscite sono giuste.
- Anche la versione `d89bdff4` sbaglia.

**Riga.** `netlist.py:1729-1730` (`prepare`) e `:1763-1769` (`read_inputs`). `read_inputs` parte dalle uscite, da quello che leggono i processi con clock e dalle condizioni `iff`. Non parte dai segnali che fanno partire i processi. Il clock finisce così fra quelli che "nobody looks at them" ed è tolto. Non entra in `self.dropped`, quindi nemmeno il controllo in `emit` (`:1954`) lo vede.

**Correzione provata** in una copia a parte (`/tmp/rev_g27_a/fix`): in `read_inputs` aggiungere a `todo`
```
*(self.g.nodes[i][3][0] for s in self.senses.values() for x in s.nodes for i in self.g.support(x) if self.g.nodes[i][0] in ("ref", "aref"))
```
Con questa j6, j7, `crit2/j4`, `lw/q1, q5`, `sib/b1, b2, b3, b6, b9` ed `e4` danno `0 differenze`. Non ho rifatto le prove del progetto con la correzione.

## 2. MEDIO: fermata falsa, un processo per riga su un vettore piatto

```
module ra(input clk, input [2:0] i, input [7:0] d, output logic [23:0] v);
  for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (i < 6) v[g*6 + i] <= d[g];
endmodule
```
Comando: `python3 -I check.py F/r7v/ra.sv ra - clk=2`
- `ra`: `FERMATO: ra.v: written by more than one process on the same edge (the order is not defined)`
- `F/flat27/fb.sv` (lo stesso con `always_comb` e righe di 3): `FERMATO: fb.v: bits 3 to 3 are driven by 2 processes`

`i < 6` tiene ogni scrittura nella sua riga, quindi il codice è giusto. Lo stesso circuito scritto `v[g][i]` (`rc`) prima si fermava e adesso passa. Con righe di 8 (`rb`) passa.
- Altre forme piatte passano ma con note di troppo ("values that depend on the order", "bits that may be written past the end"): `F/flat27/fa, fe, ff, fg`. I valori sono giusti.
- La sezione 3 del piano elenca solo la tabella con un processo per colonna e l'indice che **può** andare oltre la fine. Qui non può.
- Il voto è lo stesso dato dalla lettura 26 alla forma `v[g][i]`.

**Righe.** `netlist.py:1326` e `:937` si fermano; la zona di una riga è calcolata in `execute.py:668` solo per le righe impaccate. **Correzione possibile (non provata):** usare la condizione dell'`if` per il valore massimo dell'indice; oppure scrivere la forma nella sezione 3.

## 3. BASSO: nota falsa sulle funzioni `static` di una classe con un `for`

`python3 -I check.py F/em1/n3.sv n3` dà 0 differenze e la nota `a function that never gives its result: ... $unit::c__Vclpkg.unnamedblk1.i`. La funzione dà sempre il suo risultato; la "variabile" è il contatore del ciclo. Con `d89bdff4` la nota non c'era. Non nasconde differenze: le uscite restano confrontate.

**Riga.** `worth_always` (`netlist.py:393-401`) prova a calcolare un valore; `garbage()` (`:942-946`) scrive in `self.empty` prima di fermarsi, e il segno resta. **Correzione possibile (non provata):** salvare `self.empty` prima della prova e rimetterlo dopo.

## 4. BASSO: nota falsa "make one module for both"

`F/mg2.sv` usa `cnt #(.STEP(3))` e `cnt #(.STEP(8'd3))`. La nota dice che Verilator ne fa un modulo solo. Verilator ne fa due (`cnt__S3` e `cnt__Sz0e6e459a`) e Icarus dà gli stessi valori. Succede anche con `4'd9` e `4'sd9`, e con `RV(1'b1)` e `RV(1)`. Tabella intera in `F/tb4.txt`, righe "not needed".

**Riga.** `merged()` in `standard.py` (circa `:1026-1037`) guarda ogni differenza di larghezza o segno. Verilator (`V3Param.cpp:1680-1697`) unisce solo numeri di 32 bit con segno diverso. **Correzione possibile (non provata):** dare la nota solo se tutti e due sono di 32 bit e cambia il segno; correggere anche il commento.

## 5. BASSO: tempo che cresce con il quadrato

| Circuito | Prima (`d89bdff4`) | Adesso |
|---|---|---|
| `big/decA400.sv` | 1,7 s | 6,5 s |
| `big/decA800.sv` | 3,0 s | 26,1 s |
| `big/ternz_600.sv` | 1,7 s | 18,0 s |
| `big/tern_600.sv` | 1,3 s | 7,2 s |
| `big/or_600.sv` | 2,8 s | 8,9 s |

Sono circuiti fatti apposta: centinaia di voci in un solo `casez` o `?:`, con cifre `x`. Per questo il voto è BASSO. Su codice normale non cambia: picorv32 prende 3,5 s.

**Riga.** `netlist.py:347` chiama `carried` (`:520-529`) da capo per ogni voce. **Correzione possibile (non provata):** ricordare il risultato per nodo.

## 6, 7, 8. AVVISO: letture in parte fuori, senza nota

In tutti e tre i casi i modelli di Verilator e noi diamo lo stesso valore (0 nei bit fuori), per lo standard quei bit sono `x`. Icarus dà `x` in `av1`. `check.py` dice `0 differenze` e nessuna nota.
- **6.** `av1.sv`: `v` è una struct di 8 bit, `assign y = v[9:6];`. `partly()` (`standard.py`, circa `:975-1012`) guarda solo `BASICDTYPE` e `PACKARRAYDTYPE`. Altri casi: `F/tb2.txt`, righe 3, 4, 11-14.
- **7.** `av2.sv`, `av2b.sv`, `av2c.sv`: `value()` non sa calcolare `$clog2`, `$left`, `$high`, `$bits`, `?:` e gli elementi di una tabella costante. Altri casi: `F/tb2.txt`, righe 20-22, 24, 28, 32, 35, 40.
- **8.** `av3.sv`: `v[W / 2 +: 3]` con `W` 14 e 6 in due copie. Il calcolo per le copie conosce un parametro solo e `+ - *`. Altri casi: `F/tb8.txt`, righe 1-3.

**Correzione possibile (non provata):** aggiungere struct e union ai tipi, e prendere le posizioni dopo che Verilator le ha calcolate.

Nota sul voto: lo standard qui dice `x`, non un altro 0 o 1. Il piano dice già che le `x` lette fuori valgono di solito 0 senza una nota per ognuna. Li segno come AVVISO solo perché la regola nuova dice di coprire questa forma e la copre in parte.

## 9. AVVISO: scrittura tutta fuori da un campo

`F/wf/w.sv`: `v.l[W +: 2] = 2'b11;` in una struct con misure date da `W`. `w1` (una copia, `W = 8`) ha la nota. `w2` e `w3` (la stessa copia, più una con `W = 4`) non ce l'hanno.

**Riga.** `standard.py`: `at["typed"]` tiene un tipo solo per riga anche quando le copie ne hanno diversi. **Correzione possibile (non provata):** tenere un tipo per copia.

## Cosa ho verificato

- **Circuiti:** 184 scritti a mano in file `.txt`, 9 tabelle di note (circa 400 righe), circa 1.190 circuiti a caso da 5 generatori miei (`tools/gen/g_a` ... `g_e`) e circa 40 dal `fuzz.py` del progetto. L'unico errore di valore trovato a caso è `g_d/c125`, che è il rilievo 1.
- **Copia usata per i casi a caso:** `g_d` da 160 a circa 264 e tutto `g_e` (circa 88 circuiti) sono girati sulla copia con la correzione del rilievo 1, non sul commit letto. Li ho fermati io prima della fine.
- **Processi per riga** (`v[g][i]` con indice protetto), registri, latch e `always_comb`: valori giusti.
- **`iff`** (più di 40 forme): tutte uguali a Verilator.
- **Note** su `==?`, `inside`, `let`, enum, cast, copie di struct: giuste, tranne i rilievi 3, 4 e 6-9.
- **Note prima e dopo** su 220 circuiti noti: due note sparite, `t_ha` e `c_510000033` riga 215. Sono giuste tutte e due: nella seconda l'indice è `3'(8'shf0)`, cioè 0, dentro il vettore.
- **Icarus** su circa 90 circuiti a caso confrontabili: nessuna differenza senza nota.
- **Cambi che allentano un controllo:** `SIGNED_CASE` in `other_simulator.py:104`, motivato con un difetto di Icarus. Il difetto è vero: in `F/sc/sc.sv` `case ($signed(d))` con `d = 3` prende la voce `4'sd3`, e lo stesso valore messo in una variabile prende `-4'sd1`, che è quella giusta. Gli altri del banco sono più severi o correggono il banco.

## Cosa NON ho verificato

- Non ho rifatto tutta la lista nota: era vietato dalle regole della lettura. Non ho aperto i file ChiBench dal posto 4.000 in poi.
- Quattro circuiti di `g_b` (116, 230, 256, 267) non hanno un testimone nel giudice. Li ho controllati riscrivendo `{<<N{x}}` come `x`: i nostri valori sono giusti.
- Le correzioni dei rilievi 2-9 sono proposte, non provate.

## gstack

Usata la skill `review` completa, con `specialists/cross-cutting.md`, tutta da me e in fila. Passi saltati perché scrivono fuori dalla mia cartella, vanno su GitHub, chiedono a qualcuno o applicano correzioni:
- `gstack-skill-start`, `gstack-skill-end`, `gstack-skill-load`, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-land-check`, controllo e deroga del contratto;
- `gh` e `git fetch`;
- passo 4, secondo agente e secondo modello (nessun altro agente; Codex non usato);
- passo 5, correzioni (solo una prova in una copia a parte).
