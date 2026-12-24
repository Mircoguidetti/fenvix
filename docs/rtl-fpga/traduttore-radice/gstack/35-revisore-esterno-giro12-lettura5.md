> **Quinta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `8bc1ff7e`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1 corretto (è lo stesso difetto di A1 della lettura A); 2, 3, 4 e 5 corretti. La correzione deve ancora passare da revisori nuovi (sesta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass5/reviewer_b/`, i generatori in `casi/round12/generators/`.

NON PULITO — 0 CRITICI, 1 ALTO, 4 MEDI, 0 BASSI

Revisore B, giro 12, quinta lettura (24/12/2026). Codice letto: `8bc1ff7e`, cartella `front/`. Cartella di lavoro `/tmp/rev_g12p5_b`. I circuiti dei rilievi sono in `findings/rilievi/` (uscite in `uscita.txt`, versioni di Verilator in `versioni.txt`),
gli altri in `findings/h1`...`h20`, i programmi in `tools/`, le correzioni provate in `findings/correzioni_provate.diff`.

| N. | Voto | Cosa | Dove | Prova |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Un ciclo che il Verilator di un cliente tiene come ciclo, con un registro scritto con `<=` e riletto: Verilator normale, `-O3` e `--public-flat-rw` danno un valore sbagliato, noi quello giusto, ma l'avviso non esce più (`unwarned`). **Nato con l'ultima correzione** | `execute.py` righe 15, 391-401 (`UNROLLED`, `self.rounds`) | `u3`, `u9`, `m7`, `ma` |
| 2 | MEDIO | Fermata falsa: la funzione "posizione del bit più alto, più uno" con il ciclo che sale. `MOSTSETBITP1 is not supported` | `execute.py`, `expr` | `e1` |
| 3 | MEDIO | Fermata falsa: una funzione chiamata dentro `'{...}` di un array. `EXPRSTMT is not supported` | `execute.py`, `expr` | `x1`, `x3` |
| 4 | MEDIO | Fermata falsa: `for (genvar i...) always @(posedge clk) g[4*i+:4] = d[4*i+:4];`, senza nessuna corsa. Il rilievo 5 della quarta lettura è chiuso solo per gli array, non per i vettori; il piano dice un'altra cosa | `netlist.py`, `direct`, `together`, `check_order` | `b8`, `b2`, `b7` |
| 5 | MEDIO | Avviso falso su `r[7 - ix*4 -: 4]` (parte presa dall'alto): dice che si può leggere oltre la fine, e non è vero. Copre una differenza vera | `execute.py`, `select`; `graph.py`, `highest` | `q2`, `g7`, `g8` |

Nessun valore sbagliato trovato rispetto a tutti i Verilator e allo standard.

---

## 1. ALTO: il ciclo tenuto da Verilator, senza avviso

`m7.sv`, senza nessun pragma:
```
module m7(input clk, input [7:0] d, input [2:0] a, output [7:0] o);
 logic [7:0] r; int i; always @(posedge clk) begin i=0; while (i<8) begin r[i] <= r[7-i] ^ d[i]; i[3:0] = i[3:0]+1; end end assign o=r;
endmodule
```
`python3 -I check.py m7.sv m7 - clk=2`
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output o: ours 0x7d, Verilator 0xcd (296 in all)
```
Con un banco C++ mio, senza codice del progetto (`tools/vers.py`), tick diversi da `-O0` su 300:

| Circuito | normale | `-O3` | `--public-flat-rw` | normale con `-fno-life-post` |
| --- | --- | --- | --- | --- |
| `u3` | 299 | 299 | 299 | 0 |
| `m7` | 300 | 300 | 300 | 0 |
| `u9` | 298 | 298 | 298 | 0 |

**Perché il nostro valore è giusto.** `<=` arriva alla fine del tick, quindi `r[7-i]` è sempre il valore vecchio. `-O0` e `-fno-life-post` danno questo. Il passo `life-post` scrive subito. Il guaio è solo l'avviso che manca: regola R5 e criterio 5.1 (0 `unwarned`).

**Tre strade diverse per arrivarci**, tutte con condizioni costanti e meno di 65 giri:
- `/* verilator unroll_disable */` davanti al ciclo (`u3`);
- il contatore cambiato a pezzi, dentro una struct o in un array (`m7`, `h12/m9`, `ma`): `V3Unroll.cpp`, `visit(AstAssign)`, lega solo le variabili intere;
- un corpo grande: più di 30.000 nodi con meno di 2.000 istruzioni. `u9.sv` è una coda di 64 posti che si compatta, con 8 porte di risveglio: codice normale. `--stats` di Verilator: `Failed - reached --unroll-stmts 1`. La stima "15 nodi per istruzione" (`UNROLLED = 65, 2000`) qui non basta.

**È nato con l'ultima correzione.** Sul codice di prima (`b4113c57`) `u3` e `u5` danno `two answers` con il NOTE giusto. La correzione ha tolto l'avviso ai cicli che *pensa* svolti.

**Causa.** L'albero che leggiamo viene da `--public-flat-rw`. Lì i contatori sono pubblici e i cicli restano quasi tutti, quindi il traduttore prova a indovinare che cosa fa il Verilator di un cliente.

**Correzione.** Non indovinare. Quando `again` (in `remarks`) non è vuoto, rifare `tree.verilator(..., public=None)` e guardare nel suo albero `active` se i cicli ci sono ancora: `V3Unroll` gira prima di `active`. Provato con `tools/loops2.py`:
`LOOP` c'è in `u3`, `u5`, `u9`, `h12/m4`, `m7`, `m9`, `ma` (tutti sbagliati da Verilator) e non c'è in `h1/u7`, `h12/m8`, `h4/t3` (tutti uguali). 10 su 10.

## 2. MEDIO: `MOSTSETBITP1 is not supported`

```
function automatic [4:0] width_of(input [15:0] x);
  width_of = 0; for (int i = 0; i < 16; i++) if (x[i]) width_of = 5'(i + 1);
endfunction
```
`FERMATO: line 6: MOSTSETBITP1 is not supported`. È un modo normale di scrivere un codificatore di priorità. Dentro una funzione le variabili non sono pubbliche e Verilator riconosce la forma (`V3Unroll.cpp`, `tryLowerBitScanLoop`). Lo stesso ciclo in un
`always` passa (`h18/a1`), e anche scritto in discesa (`h18/e2`). Il piano non lo elenca nella sezione 3.
**Correzione provata** (4 righe nel diff): `e1`, `h18/a2`, `h20/a3` diventano uguali, 0 differenze.

## 3. MEDIO: `EXPRSTMT is not supported`

```
function automatic logic [7:0] inc(input logic [7:0] x); return x + 8'd1; endfunction
always_ff @(posedge clk) m <= '{inc(a), inc(b), a, b};
```
Si ferma con `always_comb`, `assign` e `always_ff`, e anche con `'{default: inc(a)}`. Senza la funzione passa. Non è nella sezione 3 del piano.
**Correzione provata** (3 righe nel diff): `x1`-`x4` diventano uguali. Una funzione con un `return` in mezzo (`h5/e2`) si ferma ancora: lì serve gestire il salto.

## 4. MEDIO: processi di un `generate for` su un vettore

```
logic [15:0] g; for (genvar i=0;i<4;i++) always @(posedge clk) g[4*i+:4] = d[4*i+:4]; assign o=g;
```
`FERMATO: b8.g: written with = by more than one clocked process and read outside of them (the order is not defined)`. L'ordine qui non conta: ognuno scrive bit suoi, nessuno li legge sul fronte. Uguale con `if (en[i])` (`b2`). Con un array `g [4]` passa (`b4`), con `<=` passa (`b9`).
**Documenti.** Il piano (sezione 3) dice che ci si ferma solo se altri leggono la variabile sullo stesso fronte o se il processo la rilegge; in cima al rapporto 32 è scritto "5 corretto quando ogni processo scrive solo bit suoi e non li rilegge". Per i vettori non è vero.
Dalla stessa causa viene un avviso falso: due processi scritti a mano, metà registro ciascuno (`b7`), danno `NOTE 1 values that depend on the order`.
**Causa.** `before()` mette per `=` una lettura del vettore **intero**; `direct()` crede che il processo legga i bit degli altri.
**Attenzione alla correzione.** Ho provato a guardare solo i bit scritti dal processo: **dà valori sbagliati** (`b1`, `b5` e `b8` diventano "different"), perché `Moment.step` prende dal vettore vecchio i bit degli altri. Serve prima che i bit non toccati di un vettore
con più scrittori siano `keep` anche per `=`. Non ho provato la correzione completa.

## 5. MEDIO: avviso falso con `-:`, che copre una differenza vera

`q2.sv`: `k = d[31 - s*4 -: 4]` con `s` di 2 bit va da 0 a 28, mai oltre la fine. Esce lo stesso `NOTE line 3: bits that may be read past the end of a vector`: `Graph.highest` non conosce la sottrazione e risponde il massimo.
Conta perché un avviso falso rende "spiegata" una differenza. Stesso registro sbagliato del rilievo 1, letto in due modi:

| Circuito | Uscita | Esito del giudice |
| --- | --- | --- |
| `g8` | `r[ix*4 +: 4]` | `unwarned` (conta come errore) |
| `g7` | `r[7 - ix*4 -: 4]` | **`two answers`** (non conta), con il solo avviso falso |

**Correzione provata** (1 riga nel diff): prima dell'avviso, `never(low > larghezza - w)`, che prova tutti i valori fino a 10 bit. `q2` e `h2/a9` restano uguali e senza avviso.

---

## Cosa ho verificato / cosa NON ho verificato

**Verificato.**
- 186 circuiti piccoli in `findings/h*`, quasi tutti scritti a mano: FIFO a due clock, cache a 2 vie, CPU con inoltro, AXI-lite con interfaccia, arbitri, TLB, buffer di riordino, crossbar, porte di clock, latch, SPI, divisori, AES intero (54.000 operazioni),
  UDP, porte logiche, enum con metodi, union, `ref`/`inout`, variabili statiche, tabelle, porte con nomi strani, forme della sezione 3 del piano. Nessun valore sbagliato.
- Tre generatori miei, semi sopra 970.000.000. `gr` (gerarchia, interfacce, intervalli strani, union, `ref`, flussi): circa 450. `gs` (cicli tenuti, scritture a pezzi, fili riletti, anche contro `-O0`): 363. `gt` (più processi che scrivono con `=` bit dello stesso vettore): 465.
  Nessun "different", nessun guasto, nessun troppo lento. Un `unwarned` (`gs` 972000159), stessa causa del rilievo 1. Dal seme 973000000 `gs` girava con quell'avviso sempre acceso nella mia copia, per cercare altre cause: nessuna.
- Il giudice: circa 225 errori messi apposta nella netlist, uno per circuito, su `gr` e `gt`: nessuno scusato. 7 non visti: 4 sono cambi che non fanno differenza (registri `~up` del traduttore), 1 sta solo in stati che il circuito non raggiunge, 2 (`gr` 971100007 e
  971100117, visibili in 2 stati a caso su 400) non li ho guardati a fondo. `opposite`, `placed`, `queued`/`roots`, `behind`: provati a mano (`h3`, `h11`), nessun errore.
- Tempi: ordinamento di 32 numeri, moltiplicatore 64x64, CRC su 1.024 bit, lista libera di 256, 1.024 contatori con reset: traduttore sotto i 2 secondi.
- Documenti: 49 generatori, 4.154 casi noti (4.155 righe con l'intestazione), tabella 2.048 x 32 che passa e 1.024 x 72 che si ferma: vero.

**NON verificato.** I casi noti e le corse lunghe del progetto (girano altrove). I file di ChiBench dal 4.000 in poi: mai aperti. Chip interi. Periodi di clock dati da un cliente diversi da quelli provati. I totali delle corse GitHub scritti nei documenti.
La correzione completa del rilievo 4. Le correzioni provate le ho rifatte solo sui circuiti qui citati, non sui casi noti.
