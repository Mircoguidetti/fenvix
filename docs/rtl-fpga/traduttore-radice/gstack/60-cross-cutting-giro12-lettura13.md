> **Tredicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `4b25143b`. I rilievi alti e medi sono corretti dopo questa lettura; i bassi sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass13/`.

NON PULITO: 0 CRITICO, 3 ALTO, 1 MEDIO, 3 BASSO

Lettore trasversale (C), tredicesima lettura del giro 12. Codice letto: `4b25143b` (diff `2f3b5b1d..HEAD`). Metodo: `review/specialists/cross-cutting.md` di gstack. Tutto è in `/tmp/rev_g13_c`. Nessun altro agente usato; il progetto non è stato corretto.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Il traduttore **si rompe** (esito `broken`) quando chiede gli avvisi: un processo perso da Verilator più un `initial` che legge un filo costante fatto di un altro filo costante | `front/netlist.py:303` (`lost_starts`) | **sì** |
| F2 | **ALTO** | Un `initial` che legge un filo costante calcolato (`wire h = ~l;`): il Verilator normale e `-O0` danno due valori diversi, **nessuna NOTA** | `front/netlist.py`, `start()` e `all_remarks()` | no, ma è la stessa famiglia della causa 41, chiusa solo per i processi e per le guide |
| F3 | **ALTO** | Tempo: `beginnings()` riprova tutto il cono di ogni clock fino a 81 volte per 3. Una netlist piatta con 100 clock gate: traduzione da 11,7 a 67,5 s; con 200, da 15 a 301 s (macchina carica) | `front/netlist.py:1364-1367` | **sì** |
| F4 | MEDIO | Gli avvisi nuovi "Verilator e noi non facciamo quello che dice lo standard" coprono solo una parte delle forme che il piano elenca: `mem[addr >> 2] <= d` e `m[i + 1] <= d` non hanno avviso; un segnale che sale e scende in un `always_comb` nemmeno | `front/standard.py:81` (`wraps`), `front/netlist.py:242` (`pulses`) | **sì** |
| F5 | BASSO | Avviso falso di `wraps`: dice che la scrittura può andare oltre la fine quando l'indice è l'ultimo campo di una struct, o è tagliato apposta | `front/standard.py:94` | **sì** |
| F6 | BASSO | Un filo che nessuno guida (`wire [3:0] n;`) è z per lo standard, 0 per Verilator e per noi: nessun avviso, mentre un ingresso scollegato ce l'ha | `front/standard.py` | no |
| F7 | BASSO | Un parametro senza tipo cambiato con `defparam` a `'1`: `$bits` vale 32 invece di 1, nessun avviso (con `#('1)` c'è) | `front/standard.py:32-38` | **sì** |

Non ho trovato valori sbagliati del traduttore.

Ambiente: `. tools/env.sh`. `tools/run.py FILE...` chiama `check.apart`, `tools/run_old.py` fa lo stesso sul codice `2f3b5b1d` (cartella `old/`), `tools/tr.py new|old FILE TOP` misura i tempi, `tools/ver.sh` fa girare quattro versioni di Verilator con lo stesso `main`.

## F1 — ALTO: il traduttore si rompe

`findings/l/n1.sv` (`n3.sv` è uguale con una memoria):

```verilog
module n1(input clk, input [3:0] a, output logic [3:0] q, r, z);
  wire off = 0; wire hi = ~off;
  logic x; always @(posedge hi) x <= 1;
  initial z = hi ? 4'd3 : 4'd9;
  always_ff @(posedge clk) begin if (x) r <= a; q <= q + z; end
endmodule
```

`python3 -I tools/run.py findings/l/n1.sv findings/l/n3.sv`, con e senza `FRONT_PLAIN=all`:

```
n1.sv | broken | Stop('z: an `initial` that reads n1.hi, which is not a register') go:499 < go:496 < settle:506
n3.sv | broken | Stop('n3.m: an `initial` that reads n3.hi, which is not a register') go:499 < go:496 < settle:506
```

Con `2f3b5b1d` nessuno dei due si rompe.

**Causa.** `lost_starts` costruisce un secondo `Netlist` sull'albero di `-O0`. Il `try ... except Stop` copre solo `other.attempt(...)`, ma `Netlist(...)` esegue già gli `initial` (`start()`) e può fermarsi lì. La traduzione era riuscita; è `notes()` che esplode, quindi si rompe anche chi usa il traduttore senza il giudice.

**Correzione provata su una copia** (`tools/fix.py`): portare la costruzione dentro il `try`, e se fallisce dare l'avviso su tutti i processi spariti. `n1` e `n3` non si rompono più, ma diventano `unwarned`: sotto c'è F2.

## F2 — ALTO: due risposte di Verilator, nessuna NOTA

`findings/l/m1.sv` (`n6.sv` è simile):

```verilog
module m1 #(parameter LOW = 0)(input clk, input [7:0] a, output logic [7:0] q);
  wire act_low = LOW; wire act_high = ~act_low;
  initial q = act_high ? 8'h00 : 8'hff;
  always_ff @(posedge clk) q <= q + a;
endmodule
```

```
FRONT_PLAIN=all  m1.sv | unwarned | DIFFERENZA tick 0: output q: ours 0x0, Verilator 0xff (300 in all)
FRONT_PLAIN=all  n6.sv | unwarned | DIFFERENZA tick 0: output z: ours 0x3, Verilator 0x9 ... (562 in all)
senza            n6.sv | same     | 0 differenze (nessuna NOTE)
tools/ver.sh m1: [normal] q=00   [-O0] q=ff   [-O3] q=00   [--public-flat-rw] q=00
```

**Qual è il valore giusto.** Per lo standard l'ordine fra l'`initial` e l'assegnamento continuo al tempo 0 non è fissato: tutti e due i valori sono ammessi, il nostro è quello del Verilator normale. Manca l'avviso, che la regola R5 chiede.

**Causa.** Il Verilator normale ha già sostituito `act_high` con 1 prima del passo `active`; con `-O0` l'`initial` lo legge quando vale ancora 0. Se il filo non è costante il traduttore si ferma ("an `initial` that reads ..., which is not a register"): qui non lo vede più.
**Come si può correggere.** L'albero di `-O0` ora c'è (`tree.plain`): confrontare anche i valori iniziali. Se lì un `initial` legge un filo, avviso (modello "only with -O0") su quello che quell'`initial` scrive.

## F3 — ALTO: il tempo torna a crescere

`tools/gen_icg.py K G L NOME` scrive un circuito come esce da un programma di sintesi: K registri di 8 bit, ognuno con il suo clock gate (latch + and), e G porte da due ingressi in L livelli.

| circuito | traduzione prima (`2f3b5b1d`) | traduzione adesso |
|---|---|---|
| `icg40` (40 gate, 1.000 porte) | 2,5 s | 21,1 s |
| `icg100` (100 gate, 2.000 porte, 2.103 righe) | 11,7 s | 67,5 s |
| `icg200` (200 gate, 4.000 porte) | 15,2 s | 301,0 s (macchina carica: forse la metà da sola) |
| `p8` (150 clock da 150 fili) | 1,8 s | 36,1 s |

Il giudizio di `icg100` passa da 27,7 a 90,1 s, i due lanciati insieme. L'esito è `same` in tutti e due. Verilator da solo ci mette 3-5 s. I tempi sono presi su una macchina divisa con altri lettori: contano gli ordini di grandezza.

**Causa.** Per ogni segnale che fa partire un processo, `beginnings()` prova "questo filo è ancora vuoto" fino a 81 volte, ogni volta con 3 valori, e ogni volta rifà da capo il conto di tutto il cono.
**Voto.** ALTO perché i minuti ci sono su una forma comune (netlist con clock gate). Se si considera rara una netlist già sintetizzata, è MEDIO.
**Come si può correggere (non provato).** Smettere appena `found` contiene tutti e due i valori; saltare i segnali che con i clock a 0 valgono 0 qualunque cosa ci sia nel resto (tutti i clock gate); oppure fare le 81 prove insieme, un bit per prova.

## F4 — MEDIO: gli avvisi sullo standard sono chiusi a metà

Il piano (R5) dice che c'è un avviso per "un indice con più bit di quelli che servono, in scrittura" e per "un segnale che sale e scende nello stesso istante".

**Indice.** `findings/w/`: 16 circuiti uguali, `logic [7:0] m [16]; always_ff @(posedge clk) INDICE <= d;` con `x` e `y` di 32 bit.

| avviso presente | avviso **mancante** |
|---|---|
| `m[x]`, `m[x[31:2]]`, `m[x[5:0]]`, `m[s?x:y]`, `m[x*2]`, `m[x&32'hff]` | `m[x>>2]`, `m[x/4]`, `m[x+1]`, `m[x-4]`, `m[x-y]`, `m[x^1]`, `m[x\|y]`, `m[~x]`, `m[{y[3:0],x[3:0]}]` |

Il sedicesimo, `m[x%16]`, ha l'avviso ma non può mai uscire dall'array: è falso (F5).
`tools/ver.sh` su `w1` (`m[x>>2]`), scrivendo a `x = 64`, cioè al posto 16 di un array di 16:

```
[normal], [-O0], [-O3], [--public-flat-rw]:  m[0]=11 after the write to m[64>>2=16]: m[0]=99
```

Il nostro circuito fa lo stesso (indirizzo = 4 bit di `x` a partire dal 2, `tools/show.py`). Per lo standard (IEEE 1800, scrittura con indice fuori dall'array) non deve cambiare niente.
**Causa.** `wraps` riconosce il taglio solo se in cima all'indice c'è un `SEL`. Verilator lo porta dentro alle somme, agli `xor` e agli spostamenti, e in cima resta l'operazione.
**Come si può correggere.** Partire dall'albero della sorgente (`linkwith`): confrontare la larghezza dell'indice scritto lì con quella che serve, invece di cercare il taglio dopo.

**Impulso.** `findings/s/s2.sv`: `always_comb begin e = 0; if (a | b) e = 1; end always @(posedge e) n <= n + 1;`. Quando `a` scende e `b` sale insieme, per lo standard `e` fa 1, 0, 1 e il processo parte. Per Verilator e per noi no: `same`, nessun avviso. Con `tools/ver.sh` (`a=0,b=0`, poi `a=1`, poi `a=0,b=1`) `n` resta 1 in tutte e quattro le versioni. In `s1.sv` la stessa forma scritta in un processo con clock ce l'ha. `pulses` guarda solo `self.edge`, non `self.comb`.

**Voto.** Il valore è quello di Verilator, come vuole la regola, quindi non è un errore silenzioso rispetto al cliente; ma il piano dice che l'avviso c'è, e chi si fida non controlla.

## F5, F6, F7 — BASSO

- **F5.** `findings/a/b1.sv`: `m[p.idx] <= d` con `idx` di 4 bit, ultimo campo di una struct, e `m` di 16 posti. L'indice non può uscire, ma l'avviso dice che la scrittura "goes to another element". Anche `w`/`wd.sv` (`m[x%16]`). In `a3.sv` c'è anche `n[4'(cnt)]`, sulla stessa riga: da solo non l'ho provato. Questi avvisi non scusano nessuna differenza.
- **F6.** `findings/s/s6.sv` e `findings/d/db.sv`: esito `same`, nessun avviso. Il piano non elenca questa forma.
- **F7.** `findings/d/de.sv`: `des u(...); defparam u.P = '1;` dà `$bits(P) = 32`, nessun avviso. `dd.sv`, con `#('1)`, dà lo stesso valore con l'avviso.

## Cosa ho verificato / cosa NON ho verificato

**Verificato.** 109 circuiti scritti a mano o da un programmino in `findings/`; 500 circuiti di `p_begin` (semi da 600.100.000), giudicati senza `-O0`: 262 uguali, 168 due risposte con avviso, 70 fermati, nessuno sbagliato. A 219 circuiti di `hunt/` ho aggiunto un processo che Verilator perde, per cercare altre rotture come F1 (`tools/inject.py`, solo traduzione e avvisi, fermato a tempo): 198 a posto, 16 si fermano, 5 danno `NoReference` perché `-O0` di Verilator rifiuta il file: non è un difetto nuovo.
Provate e a posto: guide costanti su pezzi, array, struct, interfacce e porte; `integer i` in comune fra processi; reset legati a una costante; `iff` doppi; parametri senza tipo con `#(...)`; clock gate con latch.

**NON verificato.** I casi noti e le corse lunghe (girano altrove). Il giudizio intero di `icg200`. Il comportamento di un secondo simulatore: qui non c'è, per F4 mi baso sul testo dello standard, citato a memoria. La correzione di F2, F3 e F4 è solo descritta. `cxx.py` (copie, nomi) e il nuovo `always_equal` li ho letti e non ho trovato un controesempio, ma non li ho provati a fondo. Con più di 4 fili `beginnings()` non prova le coppie: può mancare un avviso, non l'ho dimostrato.
**Una fermata vista e non contata.** `findings/p/s1.sv`: un clock preso dalla fine di una catena fatta con `generate` si ferma con "a loop of logic that starts a process". C'era già; non ho controllato se il piano la elenca con altre parole.
