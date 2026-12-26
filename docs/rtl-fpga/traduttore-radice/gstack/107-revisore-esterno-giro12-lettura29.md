> **Ventinovesima lettura del giro 12 (26/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `1d814f26`. I rilievi sono corretti dopo questa lettura, tranne quelli scritti in `CONSEGNA.md`, causa 199 (cause 191-200).

NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 1 BASSO, 2 AVVISO

Lettore B, ventinovesima lettura, 26/12/2026. Versione letta: `1d814f26`.

| N. | Voto | Cosa | Circuito (in `findings/`) | Codice |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Una funzione **senza `automatic`** che scrive il risultato a pezzi (Verilog del 2001: da Gray a binario, bit girati, CRC5): Verilator lascia bit sporchi sopra la larghezza e dà un'altra risposta. Succede con `-O0`, con le variabili pubbliche e, se il ciclo è lungo, **anche con le opzioni normali del cliente**. Il nostro valore è giusto, ma **non esce nessun avviso** | `f1.v` ... `f6_scr.v`, `old.v` | `cxx.py:295` |
| F2 | ALTO (al limite, vedi sotto) | Un pezzo fisso di un `localparam` che esce dal vettore (`V[1 -: 4]`), accanto a un filo che non cambia mai: Verilator dà 0, con `-O0` dà 1. L'avviso che esce parla di quella riga ma non dice che le risposte sono due; il giudice dice "senza avviso" | `d4.sv` (`d4a`, `d4b`, `d4h`, `d4i`, `d4j`), `d3.sv` | `netlist.py`, `unfolded`; `standard.py`, `PART_READ` |
| A1 | AVVISO | `s[g] <= d` in un `generate for` che **scende** e comincia oltre la fine: Verilator e noi scriviamo `s[0]`, per lo standard non si scrive niente; nessun avviso. Lo stesso ciclo che sale ha l'avviso | `a7.sv` (`a7dn`, `a7v`), `a8.sv` (`a8two`) | `standard.py:1630` |
| A2 | AVVISO | `generate if` (o `?:` in un `localparam`) su una cifra `x` in un parametro di **più di un bit**, o calcolato: per lo standard è falso, per Verilator e noi vero; nessun avviso. Con un bit solo l'avviso c'è | `x1.sv` (`x1b`, `x1c`, `x1g`, `x1h`), `x2a.sv`, `x2g.sv` | `standard.py`, `DIGIT` e `unknown` |
| B1 | BASSO | Avviso **falso** su codice comune: un modulo con `for (genvar g...) s[g] <= d`, usato in due misure (N = 2 e N = 4), dice che si può scrivere oltre la fine | `n7.sv` (`n8`, `n9`), `n1.sv` (`n3`) | `standard.py:1630` |

Nessun valore nostro sbagliato rispetto a tutti i Verilator e allo standard.

## F1 (ALTO). Il risultato di una funzione senza `automatic`, scritto a pezzi

Il caso più piccolo (`f2.v`, `f2b`): un confronto fra 5 bit.

```verilog
module f2b (input [4:0] a, b, output f); assign f = rev(b) == a;
function [4:0] rev; input [4:0] g; begin rev[4] = g[0]; rev[3] = g[1]; rev[2:0] = {g[2], g[3], g[4]}; end endfunction endmodule
```

`FRONT_PLAIN=all python3 -I check.py f2.v f2b - -`:
`DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 58: output f: ours 0x1, Verilator 0x0 (20 in all)`

**Anche con le opzioni normali** (`f5.v`, `f5a`, parità su 100 bit in un ciclo che Verilator tiene come ciclo):

```verilog
module f5a (input clk, input [99:0] d, input [6:0] a, output reg [15:0] f); always @(posedge clk) f <= par(d) + a;
function [6:0] par; input [99:0] g; integer i; for (i = 0; i < 100; i = i + 1) if (i < 7) par[i] = g[i]; else par[i % 7] = par[i % 7] ^ g[i]; endfunction endmodule
```

`check.py`, anche con `FRONT_PLAIN=1`: `DIFFERENZA tick 0: register f5a.f: ours 0x6a, Verilator 0xea (300 in all)`, nessun avviso.

Prova fuori dal banco, con un programma C++ mio e Verilator lanciato da solo. `MALLOC_PERTURB_=85` riempie la memoria che `new` dà, come capita in un programma già avviato:

| Circuito | Opzioni | Memoria pulita | Memoria non pulita |
| --- | --- | --- | --- |
| `f2b` | nessuna, `-O3`, `--public-flat-rw` | 0 sbagliati su 1.024 | 0 |
| `f2b` | `-O0` | 0 | **32 sbagliati: tutti i casi in cui `f` deve valere 1** |
| `f3a` (ciclo `while`) | nessuna, `-O3` | 0 | 0 |
| `f3a` | `--public-flat-rw`, `-O0` | 0 | **1.024 su 1.024** |
| `f5a` | **nessuna** | non provato | **1.000 su 1.000 con bit oltre i 7 della funzione** |
| `f5d` (256 giri, 5 bit) | **nessuna** | non provato | **1.000 su 1.000** |

**Codice vero scritto a mano che ci cade:**
- `old.v`, coda fra due clock con `g2b` (da Gray a binario) nel conto di "quasi piena": al primo tentativo `output af: ours 0x0, Verilator 0x1`, senza avviso sul punto.
- `f6_scr.v`, scrambler con controllo del CRC5: `DIFFERENZA tick 45: register scr.ok: ours 0x1, Verilator 0x0`, nessun avviso.
- `f3.v`, `f3f`: una memoria scritta all'indirizzo `bin(w)`: con `-O0` 212 differenze sull'uscita.
- `f2.v`, `f2e`: due letture e scritture con quell'indice: il modello di Verilator esce dalla memoria e il banco dice `GUASTO: the process of the circuit has died`.

**Perché il nostro valore è giusto.** Per lo standard una funzione di 5 bit dà 5 bit. Icarus dà i nostri valori su `f1`, `f2a`, `f2b`, `f2e`, `f3a`, `f3e`, `f3f`, `f4d`, `f5a`, `f5b`, `f5d`, `f6_scr`.

**Causa.** La variabile del risultato (`__VlemCall_0__rev`, fatta da `V3LiftExpr.cpp:137` con `noReset`) non viene mai azzerata. Scritta un pezzo alla volta, tiene sopra la larghezza quello che c'era in memoria.
Con `automatic` Verilator la azzera e tutto va bene (`f1a`, `f1b`). `cxx.py` conosce già la forma, ma solo oltre 64 bit: riga 295, `self.kind(...)[0] == "w"`. Infatti `f2g` (70 bit) ha l'avviso e `f2f` (40 bit) no.
Il piano (regola R5: "una variabile di servizio scritta a pezzi, che Verilator non pulisce mai oltre la sua larghezza (con `-O0`)") dice quindi più di quello che il codice fa, e il limite a `-O0` è falso.

**Come si corregge.** Una variabile `noReset` stretta, di larghezza diversa da 8, 16, 32 e 64, va seguita come "sporca oltre la sua larghezza" finché non riceve un valore tutto giusto. Ho provato una modifica di 7 righe (`findings/f1_patch_di_prova.diff`):
`f1`, `f2a`, `f2b`, `f2f`, `f3a`, `f3e`, `f3f`, `f4d`, `f5a`, `f5b` diventano "due risposte" con l'avviso sul modello giusto; `f5d` diventa "nessun testimone"; `f1a`, `f1b`, `f2c` restano senza avviso. È una prova, non una correzione finita: non l'ho passata sui casi noti.
Il testo dell'avviso va cambiato ("a word of a vector that is read before it is written" non dice cosa succede).
Un aiuto per la classe: lanciare le prove con `MALLOC_PERTURB_=85`, così l'esito non dipende dalla fortuna.

## F2 (ALTO, al limite). Un pezzo fisso di una costante che esce dal vettore

```verilog
module d4a (input clk, output logic p); localparam logic [15:0] V = 16'h8f14; wire [2:0] n = 3'd1; assign p = (V[1 -: 4] >= n); endmodule
```

`check.py d4.sv d4a - clk=2`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output p: ours 0x0, Verilator 0x1 (300 in all; NOTE a read at a number of some bits of a vector that are not all inside of it ...)`.
Verilator da solo: nessuna opzione `p=0`, `-O3` `p=0`, `--public-flat-rw` `p=0`, `-O0` `p=1`.

- **Perché ALTO:** due risposte di Verilator, e nessun avviso lo dice. L'avviso che esce scrive "for Verilator and here all of them are 0, or they are others", come se Verilator avesse una risposta sola. Per il progetto `unwarned` conta come errore.
- **Perché al limite:** per lo standard qui il valore è `x`, la riga un avviso ce l'ha, e nessuno scrive apposta una lettura così.
- C'era già prima dell'ultima correzione (provato con `5c68040d`). L'ha trovata il generatore `beyond` con un seme nuovo (1750030005, `findings/d1.sv`).
- Se `V` è un filo e non un `localparam` l'avviso giusto c'è (`d4g`). Con un numero scritto al posto di `n` non c'è differenza (`d5a`).

**Come si corregge.** Quando `PART_READ` esce su una costante, dire anche che con `-O0` il valore può essere un altro, legato al modello "only with -O0". Il punto esatto in cui `unfolded` lo perde non l'ho isolato.

## A1 (AVVISO). Un `generate for` che scende

```verilog
module a7dn (input clk, input [7:0] d, input [4:0] e, output [7:0] y); logic [7:0] s [4]; initial s[0] = 8'h55;
for (genvar g = 4; g >= 1; g--) always_ff @(posedge clk) if (e[g]) s[g] <= d; assign y = s[0]; endmodule
```

- `check.py`: 0 differenze con tutti i Verilator, nessun avviso. Icarus: `y at tick 2: Icarus 55, ours fe`.
- Per lo standard `s[4]` non esiste e la scrittura non fa niente (7.4.5), quindi `s[0]` resta 55.
- `a7up`, uguale ma con il ciclo che sale, ha l'avviso.

**Causa.** `cuts`, `standard.py:1630`: `source = {posto: indice}` tiene **una voce per posto**, l'ultima. Tutti i giri di un `generate` hanno lo stesso posto: se l'ultimo giro è dentro, quelli fuori non si vedono. È la stessa radice delle cause 184, 185 e 189 (un conto solo per tutte le copie); `table.py -copies` non la vede perché non cambia il verso del ciclo.

**Come si corregge.** Tenere tutti gli indici di quel posto, separati per copia del modulo. Ho provato 22 forme con il ciclo nei due versi (`tools/dirs.py`): solo gli array (`warrbit`, `warr2`) cambiano avviso con il verso; `a7v` mostra che succede anche con un vettore.

## A2 (AVVISO). Cifre `x` in un parametro di più bit

`localparam logic [1:0] P = 2'b0x; if (P) assign y = a; else assign y = ~a;`

- Tutti i Verilator e noi: `y = a`. Icarus: `y = ~a`. Per lo standard una condizione `x` vale come falsa; lo dice anche il testo dell'avviso che esiste già.
- Con `P = 1'bx` l'avviso c'è. Manca con `2'bxx`, `2'b0x`, `'x`, `P & 1'b1`, `P[1]`, e con `localparam int W = P ? 3 : 5`.
- Con un elemento di un array costante (`x2b`) non esce nessun avviso, ma Icarus non legge il file: qui non ho un secondo testimone.

**Come si corregge.** `DIGIT` accetta solo `1'b[xz]`. Serve ogni numero senza cifre 1 e con almeno una `x` o `z`, e il valore va seguito nei parametri fatti da altri parametri.

## B1 (BASSO). Avviso falso su una foglia usata in due misure

```verilog
module n8_l #(parameter N = 2) (input clk, input [7:0] d, input [N-1:0] e, output [7:0] q); logic [7:0] s [N];
for (genvar g = 0; g < N; g++) begin : st always_ff @(posedge clk) if (e[g]) s[g] <= d; end assign q = s[0] ^ s[N-1]; endmodule
```

- Con `n8_l #(2)` e `n8_l #(4)` nello stesso circuito esce "an index with more bits than it needs: a write past the end...". Niente può uscire: `g < N`.
- Stessa causa di A1: l'ultimo `g` della copia grande (3) si usa anche per la copia piccola.
- C'era già prima dell'ultima correzione. Il punto 188 della CONSEGNA dice che l'avviso falso "un indice giusto in una copia e largo in un'altra" è tolto: per i `generate for` non lo è.

## Cosa ho verificato / cosa NON ho verificato

**Verificato (circa 2.000 circuiti, quasi tutti con `FRONT_PLAIN=all`):**
- **11 generatori miei** (`tools/generators/`), circa 1.450 circuiti. Fuori da F1, nessuna differenza senza avviso:

| Generatore | Cosa scrive | Circuiti (corse lunghe) | Esito |
| --- | --- | --- | --- |
| `m_lat` | latch e abilitatori riuniti in vettori | 270 | 241 uguali, 22 fermate, 7 due risposte |
| `m_rows` | righe intere di array | 80 | uguali |
| `m_idx` | indici protetti in molti modi | 120 | uguali |
| `m_hier` | interfacce, tipi come parametri, union | 140 | 126 uguali, 14 fermate |
| `m_glob` | variabili di package, nomi gerarchici, `bind` | 80 | uguali |
| `m_cdc` | clock fermati, divisi, scelti; passaggi fra clock | 160 | 144 uguali, 16 due risposte |
| `m_sig` | segno e larghezze mischiati | 120 | 68 uguali, 44 fermate, 8 rifiutati da Verilator |
| `m_old` | Verilog del 2001, larghezze 8, 16 e 32 | 120 | 97 uguali o in parte, 23 rifiutati da Verilator (errore interno suo) |
| `m_oldw` | lo stesso con larghezze 5, 7, 11, 13 | 18 | **2 senza avviso o diversi (F1)**, 14 uguali o in parte, 2 rifiutati |
| `m_fsm` | macchine a stati e code | 80 | 79 uguali, 1 fermata |
| `m_wrap` | porte, array di istanze, tre clock | 90 | 79 uguali, 11 due risposte |

- Con la modifica di prova per F1, altri 18 circuiti di `m_oldw` con la memoria sporca: nessuno senza avviso.
- **Codice scritto a mano come nei chip:** ponte AXI-APB, processore RISC-V, cache, code fra clock, UART, divisore, somma in virgola mobile, pacchetti di rete, matrice di moltiplicatori, AES, SHA-256, SDRAM, coda di riordino, scrambler, e 12 moduli piccoli. Valori uguali, tranne i due con F1. Nei 12 moduli piccoli nessun avviso falso; `sha.v` ha un avviso sui registri oltre 64 bit scritti a pezzi, che non ho controllato. Una fermata sola, `d7` (`p[0] = d` in una catena), che è nella sezione 3 del piano.
- **Tempi:** matrice 16 x 16, cache da 512 righe, scambio 16 x 16, ordinamento di 32 numeri: traduzione 1-2 s, avvisi 2-14 s.
- **I limiti nuovi di `Graph.within`** (`tools/within.py`): 7.000 espressioni a caso contro tutti i valori possibili, 0 errori.
- **La regola nuova sui latch in un vettore** (`comes_back`): 7 circuiti a mano dove il calcolo dell'abilitatore è scritto due volte, 0 differenze.
- **81 generatori del progetto (su 148) con la memoria sporca**, 6 circuiti l'uno, semi nuovi: solo F2. Poi ho fermato la corsa per il tempo.
- Le righe dei file nella tabella del piano (sezione 2) e le 61 famiglie di `scale.py`: giuste.

**NON verificato:**
- I "due risposte" con avviso (circa 35) non li ho rifatti a mano uno per uno.
- Icarus su `m_sig` (40 circuiti) dà almeno 8 differenze senza avviso. Le ho lette tutte e 8: sette si spiegano con tre errori di Icarus sul segno, che ho rifatto da soli (`hand/i1.sv`, moduli `i1`, `i2`, `i3`): un campo `signed` di una struct, un elemento di `logic signed [3:0][2:0]` (per lo standard senza segno, 7.4.1), un elemento di un tipo con il segno. Lì il nostro valore è quello dello standard. Per il seme 1750003021 sbaglia Icarus sul conto fatto a mano (`~(a != b)` su 8 bit), ma da solo l'errore non esce. Non ho rifatto a mano il valore intero di ogni circuito.
- Una differenza con Icarus su `m_old` (seme 1750003001) è al tempo zero e sembra una corsa: non l'ho provato.
- Icarus non legge quasi niente di `m_rows`, `m_idx`, `m_glob`: su quelli il testimone è solo Verilator.
- Gli altri generatori del progetto con la memoria sporca, i casi noti e le corse lunghe: non rifatti.
- I file di ChiBench dal numero 4.000 non li ho aperti.

Una nota sul lavoro: un mio comando con `rm -rf *` in una cartella provvisoria è stato bloccato dal controllo di sicurezza e non è partito. Non ho cancellato niente; i file provvisori (circa 750 MB) sono in `tmp/` e `patched/`.
