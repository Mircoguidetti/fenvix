> **Quinta lettura del giro 12 (24/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `8bc1ff7e`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. A1 corretto: quali cicli restano cicli ora lo dice il Verilator del cliente, letto dal suo albero, e non più una nostra stima. M1 corretto per vettori e array senza reset asincrono, il resto è nella sezione 3 del piano; M2 corretto; B1: questa forma ora si ferma; B2 corretto. La correzione deve ancora passare da revisori nuovi (sesta lettura). I circuiti citati sono in `lab/rtl-fpga/traduttore-radice/casi/round12/pass5/reviewer_a/`, i generatori in `casi/round12/generators/`.

NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO

# Lettura A, giro 12, quinta lettura (skill gstack `review`, full review, `--all-specialists`)

Codice letto: `8bc1ff7e`. Base del diff `4e21426c`, parte più nuova `b4113c57..HEAD`. Il codice sotto esame non è stato cambiato. Le correzioni sono provate solo in una copia (`fix/`), differenze in `findings/correzioni_provate.diff`.

| N. | Voto | Cosa succede | Nato con | Prova |
| --- | --- | --- | --- | --- |
| A1 | **ALTO** | Un registro scritto con `<=` e riletto in un ciclo che Verilator tiene come ciclo: Verilator dà due risposte e la NOTE non esce più. Basta un'istruzione fra `i = 0;` e `while` | **l'ultimo diff** (prima la NOTE c'era) | `findings/q/s4.sv`, `findings/u/v5.sv`, `u/life6.sv`, `u/un1.sv` |
| M1 | MEDIO | Fermata falsa su codice comune: bit di validità per via, scritti in un `generate` a una posizione che cambia. Non è nella sezione 3 del piano | c'era già | `findings/f/f3.sv`, `f/f9.sv`, `b/s2.sv`, `b/s3.sv`, `r/jj3.sv` |
| M2 | MEDIO | NOTE falsa "depend on the order" su memorie a banchi, dove ogni processo scrive solo il suo banco | c'era già | `findings/f/f1.sv`, `f/f6.sv`, `d/y8.sv`, `d/y6.sv` |
| B1 | BASSO | Il giudice dice `DIFFERENZA` anche se il nostro valore è giusto e la NOTE c'è, quando tutti i modelli di Verilator tengono un valore vecchio | non controllato | `findings/r/case_975000012.sv` e altri 5 |
| B2 | BASSO | Tre conti di righe del piano non tornano | - | `wc -l` |

Comando per tutte le prove, da `front/`: `python3 -I check.py FILE TOP - clk=2` (quasi sempre con `FRONT_PLAIN=all`).

## A1 (ALTO): la NOTE sui cicli è sparita dove serve

```verilog
module s4(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] w);
  integer i;
  always @(posedge clk) begin
    i = 1; w <= d;                                       // w <= d sta fra i = 1 e il while
    while (i < 8) begin q[i] <= q[i-1]; i = i + 1; end
    q[0] <= d[0];
  end
endmodule
```
```
DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 2: output q: ours 0x3, Verilator 0xff (243 in all)
```
Con il codice di prima (`b4113c57`) lo stesso file dà `VERILATOR HA DUE RISPOSTE: ... NOTE a register written with <= and read again in a loop that Verilator leaves as a loop`.

Uscite diverse da noi, stessi ingressi (`tools/models.py`, 3 corse da 150 tick):

| Modello di Verilator | `s4` | `v5` | `life6` | `un1` |
| --- | --- | --- | --- | --- |
| riferimento del progetto, `-O0` pubblico, non pubblico con `-fno-life-post`, `-O0` del cliente | 0 | 0 | 0 | 0 |
| cliente (opzioni normali) | 352 | 443 | 143 | 445 |
| cliente `-O3` | 352 | 443 | 143 | 445 |
| `--public-flat-rw` | 352 | 443 | 143 | 445 |

**Chi ha ragione.** Noi: un `<=` arriva alla fine, quindi ogni giro legge il valore vecchio. Per questo non è CRITICO. È ALTO perché un cliente con le opzioni normali vede altri numeri e nessuno glielo dice. La regola R5 del piano (riga 109) promette proprio questo avviso.

**Causa.** `execute.py:15` (`UNROLLED = 65, 2000`) e `execute.py:391-395` indovinano se Verilator svolge il ciclo: al massimo 64 giri e 2.000 istruzioni "da 15 nodi". `V3Unroll.cpp` guarda altre cose. Tre casi provati, e in tutti e tre il `LOOP` c'è ancora nell'albero dopo il passo `unroll`:
1. **Il valore di partenza non è subito prima del ciclo** (`s4`, `v5`). `UnrollAllVisitor::visit(AstLoop*)` torna indietro solo sopra assegnamenti `=` di costanti; al primo altro tipo di istruzione (`w <= d`, `t = d`, `$display`) si ferma, non conosce `i` e lascia il ciclo.
2. **Istruzioni grandi** (`life6`: gioco della vita 8x8, regola B36/S23, un ciclo solo da 64 giri). Sono poche istruzioni ma oltre 30.000 nodi.
3. **Il commento `/*verilator unroll_disable*/`** (`un1`).

**Quanto spesso.** Il mio generatore `ra_two` (cicli di ogni forma): 7 "senza avviso" su 70 (semi 977000000-069). In tutti e 7 resta un `LOOP` dopo `unroll`.

**Ho provato a smentirlo.** Restano giusti: contatore `integer` dichiarato nel modulo (`u1`), cicli `for` normali, cicli annidati, `repeat`, `continue`, `break`, contatore in una struct.

**Correzione provata.** Non indovinare: leggere l'albero dopo `unroll` (`--dumpi-V3Unroll 3`, opzioni del cliente) e tenere la NOTE solo per i cicli che ci sono ancora, riconosciuti dal posto nel testo. Serve una corsa in più di Verilator (circa 0,2 s), solo per i circuiti che hanno un ciclo così. Esito: `v5`, `life6`, `un1` e 6 dei 7 semi (il settimo, 977000061, non l'ho rifatto) diventano "due risposte" con NOTE; `u1`, `ca32`, `life5`, `v1`, `v2` restano senza NOTE. Così non torna il rilievo M2 della quarta lettura. Conviene aggiungere `s4`, `v5`, `life6` e `un1` ai casi noti con esito "two answers".

## M1 (MEDIO): fermata falsa sui bit di validità per via

```verilog
module f3(input clk, rst, input [1:0][3:0] wr, input [1:0] we, input [3:0] rd, output [1:0] v);
  logic [1:0][15:0] valid;
  for (genvar w=0; w<2; w++) begin : g
    always_ff @(posedge clk) if (rst) valid[w] <= '0; else if (we[w]) valid[w][wr[w]] <= 1'b1;
    assign v[w] = valid[w][rd];
  end
endmodule
```
`FERMATO: f3.valid: written by more than one process on the same edge (the order is not defined)`

Non è vero: ogni processo scrive solo la sua via. È una forma normale in cache, TLB e tabelle con più vie. Altre forme uguali:
- `f9.sv`: `v[w][ix] <= d` con byte; stesso messaggio.
- `s3.sv`: `logic [31:0] valid [0:1]`; messaggio `bits at a position that changes, written by more than one process`.
- `jj3.sv` (logica): `t[p] = 1` con `p` di 3 bit in un vettore di 16; messaggio `bits 8 to 15 are driven by 2 processes`.

Le stesse scritture su due righe (`y6.sv`) passano, ma con una NOTE falsa. La sezione 3 del piano non elenca queste forme: parla di processi in un `generate for` solo quando scrivono con `=`.

**Causa.** `execute.py:530`: se la posizione non è costante segna come scritto **tutto** il vettore, `(0, s.width)`, anche quando i bit alti della posizione sono fissi. Poi si fermano `netlist.py:804`, `455` e `637`.

**Correzione provata.** Usare il minimo e il massimo della posizione: il massimo c'è già (`Graph.highest`), il minimo sono 9 righe. `f3`, `f9`, `s2`, `y6` diventano `0 differenze` senza NOTE. `f8`, dove la corsa fra processi c'è davvero, tiene la sua. `s3` si ferma ancora: serve la stessa idea per gli elementi, o una riga nella sezione 3. `jj3` si traduce, ma entra nel caso B1.

## M2 (MEDIO): NOTE falsa sulle memorie a banchi

`f6.sv` (quattro FIFO in un array, `fifo[i][wp[i]] <= d[i]` in un `generate`), `f1.sv` (quattro banchi con abilitazione di byte), `y8.sv` (tag di due vie):
```
0 differenze (...; NOTE 1 values that depend on the order that Verilator gives to the processes: f6.fifo, ...)
```
Nessun banco è scritto da due processi, quindi non c'è un ordine da decidere. La NOTE copre la memoria e tutto quello che ne dipende: in `check.py:146` una differenza che esce solo con il Verilator di un cliente diventerebbe "two answers" (non conta come errore) invece di "unwarned" (conta). Non ho trovato un errore vero nascosto così.

**Causa.** `execute.py:540`, la stessa di M1: con un indirizzo che cambia segna scritto tutto l'array, e `clash` (`netlist.py:808`) vede bit in comune. **Correzione provata:** limiti minimo e massimo anche per l'indirizzo. La NOTE sparisce in `f1`, `f6`, `y8` e resta in `f2` (memoria con due porte di scrittura, dove è vera).

## B1 (BASSO): il giudice chiama "diverso" un valore giusto con la sua NOTE

Un processo scrive la sua parte di un vettore e poi legge la parte di un altro processo. Verilator non lo fa ripartire quando l'altra parte cambia. Di solito uno dei modelli dà il nostro valore e l'esito è "due risposte"; in 6 circuiti di `ra_own` nessuno dei modelli provati lo dà, e l'esito è `DIFFERENZA` (che fa fallire una corsa), con la NOTE giusta accanto.
Semi: 973000007, 975000004, 975000012, 975000014, 978000054, 978000082.

**Il nostro valore è giusto.** `tools/oracle_same.py` riscrive il circuito con una copia del vettore per ogni processo, così Verilator non ha più quel difetto: su tutti e 6, 0 differenze con noi. Per 973000007 e 975000012 ho rifatto anche il conto a mano.
**Come si può correggere:** quando una differenza resta su un nome coperto da questa NOTE, rifare il confronto con il circuito riscritto, oppure contarla in una colonna a parte. Non la scuserei solo perché c'è la NOTE.

## B2 (BASSO): conti di righe del piano

`execute.py` ha 607 righe (il piano dice 606), le prove 1.520 (1.516), il totale è 5.166 (5.160). Tornano invece 4.154 casi noti, 49 generatori, 36.057 circuiti da rigiudicare, 1.430 righe di `netlist.py` e 647 di `bench.py` + `check.py`.

## Specialisti (fatti da me, uno dopo l'altro)

| Specialista | Esito |
| --- | --- |
| Testing | A1: nei casi noti la perdita di una NOTE si vede solo se un modello è diverso; servono i 4 circuiti sopra. B1 |
| Maintainability | A1: `UNROLLED` copia a mano una regola di Verilator che si può leggere dal suo albero. B2 |
| Performance | 8 circuiti comuni più grandi (SHA-256, arbitro da 64, 1.024 giri, rotazione di 256 bit): da 8 a 37 s di giudizio completo a macchina carica, traduttore al massimo 15 s e non più lento di prima. Nessun rilievo |
| Security | nessuna chiave trovata nel diff nuovo con una ricerca per forma; comandi passati come liste |
| Data / API | niente da segnalare |
| Cross-cutting | a parte (altro lettore) |

**Pre-Landing Review: 5 issues (1 critical, 4 informational)** nella scala della skill, dove un difetto provato di comportamento è "critical". Nella scala del progetto è A1, ALTO.
**Gate edits:** 4 casi noti sono passati da "two answers" a "same" (`dirty`, `a_wide`, `case_10102867`, `case_10309695`). Rifatti: danno "same" con le opzioni della lista e la loro NOTE c'è ancora. Nessuna attesa allargata senza motivo.
**Strumenti gstack:** i programmi in `~/.claude/skills/gstack/bin` non ci sono, quindi niente registro, niente `gate-diff` e niente `precision gate`; ho fatto quei controlli a mano. Codex non è installato.
**Cosa avrei chiesto:** per A1, una corsa in più di Verilator per leggere i cicli rimasti va bene? Consiglio di sì.

## Cosa ho verificato / cosa NON ho verificato

**Verificato:**
- circa 130 circuiti scritti a mano in `findings/`: doppi fronti e clock fatti dentro, FIFO a due clock, cambio di clock, SPI, reset interni, funzioni e task, interfacce, tre stati, struct e union, vettori a indici crescenti, moltiplicazioni e divisioni larghe, ricorsione, decodificatore RISC-V. Oltre ai rilievi: nessun valore sbagliato in silenzio. Qualcuno lo rifiuta Verilator, qualcuno si ferma per una forma già nota.
- Generatori miei (in `repo/.../casi/round12/generators/`):

| Generatore | Cosa scrive | Circuiti | Esito |
| --- | --- | --- | --- |
| `ra_own` contro l'oracolo (`tools/oracle.py`) | vettori divisi fra processi, cicli | 325 (25 + 300) | 268 uguali, 57 fermati, **0 diversi** |
| `ra_own` con `fuzz.py` | gli stessi | 40 contati, più due corse fermate da me | 6 "diversi", tutti B1 |
| `ra_clk` | clock fatti dentro, due fronti, `iff`, reset | 60 e circa 240 di 400, corse non finite | nessun diverso, nessuno senza avviso |
| `ra_two` | cicli di ogni forma | 70 | 63 uguali, 7 senza avviso (A1) |

- `gen_mix` con semi nuovi: circa 250 di 400, fermata da me; nessun diverso, nessuno senza avviso.
- Le correzioni della quarta lettura che ho riprovato con varianti mie (fronti opposti, filo riletto dopo `=`, scrittura a posizione variabile in un elemento, NOTE falsa sui vettori riempiti in un ciclo): tengono.

**NON verificato:**
- l'elenco intero dei casi noti e le corse lunghe (vietati qui), quindi nemmeno le mie correzioni contro quell'elenco: sono prove della causa, non correzioni finite. La prova della copia corretta sul generatore `c_multi` non è arrivata in fondo nel tempo dato;
- i file di ChiBench dal posto 4.000 in poi: mai aperti;
- quanto spesso A1, M1 e M2 capitano nel codice vero: non l'ho contato;
- `y_deep` con semi nuovi: lanciato, ma il tempo è finito prima dei totali, quindi non conta;
- un simulatore diverso da Verilator: il "valore dello standard" viene dalle regole e, per B1, dal circuito riscritto.
