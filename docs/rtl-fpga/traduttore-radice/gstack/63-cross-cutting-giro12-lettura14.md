> **Quattordicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `c20d7f0d`. I rilievi alti sono corretti dopo questa lettura; gli altri sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass14/reviewer_c/`.

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 2 BASSO

Lettore C (skill gstack `review`, specialista `cross-cutting`), commit `c20d7f0d`, 25/12/2026. Nessun valore **nostro** sbagliato rispetto allo standard, nessuna rottura del traduttore. Circuiti in `findings/`, programmi in `tools/`.

| N | Voto | Cosa | Dove | Nato con l'ultimo diff? |
| --- | --- | --- | --- | --- |
| F1 | ALTO | Un registro riempito con `<=` da un ciclo **dentro un `initial`**: Verilator scrive solo l'ultimo giro, noi tutti; **nessun avviso** (`unwarned` o `different`) | `netlist.py:204-205` | chiuso solo a metà: l'avviso nuovo guarda solo i cicli dei processi con clock |
| F2 | ALTO | Il tempo cresce come il quadrato del numero di copie di un `generate for` che contengono un ciclo che scrive un array: 800 copie 121 s contro 6 s di prima | `standard.cuts` + `execute.wraps` | sì |
| F3 | MEDIO | L'avviso "an index with more bits than it needs" è sparito per `m[int'(a)]`, `m[32'(a)]`, `m[unsigned'(a)]`, `m[$unsigned(a)]`; non c'è per `m[20]` e per un indice con segno | `standard.cuts` (riga del `CAST`), `execute.wraps` | sì per le prime quattro |
| F4 | BASSO | `p_begin`, il generatore nuovo, dà "different" su circuiti con due avvisi giusti che si mescolano in una sola uscita: la corsa già scritta in `corsa.txt` non può essere a zero | `p_begin.py`, `check.compared` | sì (forma `rounds`) |
| F5 | BASSO | L'avviso sui fili senza guida non vede le variabili `logic`: un segnale di interfaccia che nessuno scrive, o metà di un `logic` / di una struct | `Netlist.undriven` | l'avviso è nuovo |

## F1 — ALTO: ciclo con `<=` dentro un `initial`, nessun avviso

`findings/p/p5.sv`:
```
logic [99:0] m; initial begin m = 0; for (int i = 0; i < 100; i++) m[i] <= i[0]; end
always_ff @(posedge clk) if (c) m <= m ^ a;
assign o = m[92 +: 8];
```
`FRONT_PLAIN=all python3 -I tools/run.py findings/p/*.sv findings/u/v6.sv` (il giudice vero):
```
p1 different  tick -1: register p1.m: ours 0xaaaa...aa, Verilator 0x8000...00 (3 in all)      <- nessuna NOTE
p2 unwarned   tick -1: register p2.m: ours 0xaa, Verilator 0x80 (3 in all)                    <- vettore di 8 bit
p4 different  tick 0: output o: ours 0x55, Verilator 0x0        p5, p7, p8 different          v6 unwarned
```
Verilator da solo, senza il nostro banco (`tools/iv.sh`: `o` dopo la prima valutazione, clock fermo):

| | normale | `-O0` | `-O3` | `--public-flat-rw` | `-fno-dfg` | giusto |
| --- | --- | --- | --- | --- | --- | --- |
| p1 (100 bit, `o = m[7:0]`) | 00 | 00 | 00 | 00 | 00 | aa |
| p2 (8 bit) | aa | aa | aa | **80** | aa | aa |
| p5 (100 bit, `o = m[99:92]`) | 80 | 80 | 80 | 80 | 80 | aa |

**Perché il nostro è giusto.** Per lo standard ogni `<=` è una scrittura per conto suo, con la posizione di quel giro: scrivono tutte. `m[i] = i[0]` dà `...1010`.
**Causa in Verilator.** `V3Delayed.cpp`, `visit(AstNodeProcedure*)`: un `initial` con `<=` conta come processo sospeso, quindi il vettore prende lo schema `FlagUnique`, che ha un posto solo per ogni istruzione. In un ciclo resta l'ultimo giro. Vale per **ogni** ciclo su quel vettore, anche quello dell'`initial`. Gli array (`p3`, `n1`, `n2`) usano una coda e sono giusti.
**Causa nostra.** `rounds = [... for p in self.edge ...]` (`netlist.py:204`): guarda solo i processi con clock. Il piano (R5) descrive solo quel caso.
**Quanto è facile trovarlo.** `tools/gl.py`, generatore scritto per questo: 7 circuiti senza avviso su 60 (semi 767.000.000-59); 38 e 01 rifatti a mano: il nostro valore è giusto.
**Come si corregge.** Guardare `self.edge + self.initial`. Provato in una copia (`fix/tree`): `p1`, `p2`, `p5`, `p7`, `v6` hanno l'avviso. Va cambiato anche il testo, che parla di un "clocked process", e la riga in R5. Non ho rifatto il giudizio né i casi noti con la correzione.

## F2 — ALTO: tempo al quadrato con le copie di un `generate`

`findings/t/lanes.py N`: N corsie, ognuna con 32 registri da 8 bit azzerati da un reset (`if (rst) for (int k = 0; k < 32; k++) rf[k] <= 0; else if (we[i]) rf[wa] <= d;`).
`findings/t/ia800.sv`: 800 copie di `logic [7:0] m [16]; initial for (int k...) m[k] = k*3; ...`.
`tools/tr.py old|new FILE t` (old = `4b25143b`), secondi per trovare i clock + tradurre, senza Verilator e senza avvisi:

| Circuito | prima | adesso |
| --- | --- | --- |
| lanes 128 | 0,2 + 1,2 | 3,3 + 4,1 |
| lanes 256 | 0,6 + 3,4 | 10,8 + 12,2 |
| lanes 512 | 1,3 + 8,5 | **39,8 + 51,3** |
| ia800 | 1,9 + 4,0 | **65,3 + 55,6** |

(Altri lavori sulla macchina: i tempi ballano, il rapporto 10-20 volte no.) Il circuito che esce ha lo stesso numero di operazioni. Lo stesso su copie con cicli da 8 giri (`tools/sc2.py`): `t[k] = ...` 0,5 / 1,7 / 6,4 s a 100 / 200 / 400 copie, registro a scorrimento 0,8 / 2,6 / 9,8.
**Causa.** `standard.cuts` raccoglie gli indici per **posto nel testo** dall'albero `width`, dove un `generate for` è già aperto: N copie danno N voci nello stesso posto. `wraps`, a ogni giro di ciclo di ogni copia, le guarda tutte: copie x giri x copie. Con `cProfile` su `ia200`: 640.000 chiamate a `span` (200 x 16 x 200), 9,5 s su 12. Se l'indice è sicuro (il caso normale) non esce mai prima. Moduli istanziati uno per uno (`inst400.sv`) no: lì la copia è una sola, 2,1 s.
**`scale.py` non lo vede**: le sue 20 famiglie non hanno un ciclo che scrive un array dentro le copie di un `generate`.
**Come si corregge.** Tenere una volta sola le voci uguali dello stesso posto. Provato (`tools/fixtime.py`): `ia800` da 121 s a 1,6 + 4,2; `lanes512` da 91 s a 1,7 + 8,3, stesso numero di operazioni. Aggiungere la famiglia a `scale.py`.

## F3 — MEDIO: avviso perso quando l'indice ha una conversione

`logic [7:0] m [16]; always_ff @(posedge clk) m[INDICE] <= b;` (`findings/x/`, `tools/notes.py` e `notes_old.py`):

| Indice | `4b25143b` | adesso |
| --- | --- | --- |
| `int'(a)`, `32'(a)`, `unsigned'(a)`, `$unsigned(a)`, con `a` di 8 bit | avviso | **niente** |
| `4'(a)` | avviso (falso) | niente (giusto) |
| `20`, `-1`, `$signed(a[3:0])` | niente | niente |

Verilator da solo su `x06` (`m[int'(a)]`), le quattro versioni: `after a write of f8 at a=200, m[8]=f8`. Per lo standard 200 è fuori da un array di 16 e la scrittura non fa niente. Noi facciamo come Verilator: `same`, senza avviso. Il piano (sezione 2, R5) dice che l'avviso c'è per "un indice con più bit di quelli che servono, in scrittura". Lo standard è citato a memoria; qui non c'è un secondo simulatore.
**Causa.** Per le tre conversioni: `if source.get(...).startswith("CAST") and k["fromp"][0]["type"] != "SEL": continue`, messa per `m[4'(cnt)]`, salta ogni conversione, anche quella che non taglia. Per `$unsigned` non ho isolato la riga. Per `m[20]`: `wraps` esce subito su un indice `CONST`.
**Come si corregge.** Saltare solo se la conversione stessa ha la larghezza che serve all'array (`4'`), non `int'`, `32'`, `unsigned'`; per una costante leggere il valore scritto nella sorgente.
**Voto.** Il valore è quello di Verilator, come vuole la regola: non è un errore silenzioso verso il cliente. Stesso voto dello stesso buco nella tredicesima lettura (F4 di `gstack/60`).

## F4 — BASSO: `p_begin` non può dare zero

`fuzz.py 50 291000000 0/1 2 p_begin`, cioè i primi semi della riga `fuzz 6000 291000000 p_begin` di `github/corsa.txt`: `291000014` è `different`. Anche `765000003` e `765000044` su 150 miei. In tutti e tre: `rounds` sbaglia con le variabili pubbliche, un altro blocco sbaglia nel Verilator del cliente (`split` o `iff` doppi), e le due uscite stanno nello stesso `o`.
Con le uscite separate (`findings/f/r3.sv`) l'esito è "due risposte" con i due avvisi giusti; da soli (`r1`, `r2`) pure. È il falso allarme già scritto nella sezione 4 del piano, quindi **non è un errore del traduttore**. Ma il criterio è 0 "different", e su 6.000 circuiti ne usciranno molte decine (3 su 200 qui) da guardare a mano. Più semplice: una porta d'uscita per ogni blocco in `p_begin`.

## F5 — BASSO: variabili che nessuno scrive

`findings/h/nk.sv` (interfaccia: `p.x <= a + p.y`, e nessuno scrive `y`), `ne.sv` (`assign w.x = ...` e `w.y` mai scritto), `nf.sv` (`always_comb w[3:0] = ...` di un `logic [7:0]`): `same`, nessun avviso; per lo standard quei bit sono x, per Verilator e per noi 0. `undriven` guarda solo `varType` `WIRE` e `PORT`. Il piano dice "un filo", quindi alla lettera non è falso; ma con `wire` al posto di `logic` l'avviso esce (`nc.sv`).

## Cosa ho verificato / cosa NON ho verificato

**Verificato.**
- Letto tutto il diff `4b25143b..HEAD` di `front/`, e il codice intorno (`moment.py` intero, le parti di `netlist.py`, `check.py` che il diff tocca o da cui dipende), più `V3Delayed.cpp`.
- **Il cambio più pericoloso, cioè la logica condivisa fra latch (`rings`, `filled`, un solo `Moment` per `check_latch`), è a posto in tutto quello che ho provato.** Generatore nuovo `tools/glat2.py` (latch, fili, anelli, porte di clock, due variabili nello stesso processo): 217 circuiti giudicati anche con `-O0`, 211 uguali, 6 fermati, 0 diversi.
- Traduttore di prima contro quello di oggi, solo traduzione (`tools/cmp.sh`): 660 circuiti (`glat2`, `glat`, `gclk`, `w_int`, `xa`, `p_units`, `w_sub`); nessuno passa da tradotto a fermato o al contrario. 19 netlist hanno un testo diverso: rigiudicate tutte, uguali a Verilator (nell'unica che ho aperto cambia solo l'ordine dei nomi). Nei 200 circuiti dei quattro generatori `w_int`, `xa`, `p_units`, `w_sub` nessun avviso è sparito.
- Giudicati a caso: `p_begin` 200, `glat` 60, `zero` 45, `rare` 45, `mix` 45, `gl` 60. Nessun valore nostro sbagliato. In `mix` 3 "no reference": errore interno di Verilator (`V3Broken`).
- 71 circuiti scritti a mano e giudicati (`h`, `p`, `q`, `u`, `z`), più 35 forme di indice in `x` (3 giudicate, le altre solo avvisi).
- Tempi: 33 famiglie nuove a tre misure (`tools/sc.py`, `sc2.py`); lente solo quelle di F2 e, meno, un solo `always_latch` che scrive 1.200 bit (1,7 s: non è un rilievo).

**NON verificato.**
- I casi noti e le corse lunghe (girano altrove); i 9 generatori `init`, `corners`, `order`, `chain`, `structure`, `e_std`, `p_mid`, `p_wide`, `d_part` e altri: partiti ma fermati a tempo perché la macchina era carica, senza totale. `gclk` e `clocks` giudicati solo in parte, per lo stesso motivo.
- Le correzioni proposte sono provate solo sui circuiti scritti qui sopra, non sui casi noti.
- I tempi interi del giudizio (`check.py`) sui circuiti di F2: misurata solo la traduzione.
