> **Diciassettesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `9582833d`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti: `lab/rtl-fpga/traduttore-radice/casi/round12/pass17/reviewer_a/`.

NON PULITO: 0 CRITICO, 3 ALTO, 3 MEDIO, 4 BASSO

Lettore A, diciassettesima lettura del giro 12. Codice letto: `9582833d` (prima `git diff de5c15ca..HEAD`, poi parti del resto). Tutto è in `/tmp/rev_g17_a`.
**Nessun valore nostro diverso da tutti i Verilator, nessun guasto, nessun tempo di minuti su codice comune.** I tre alti sono avvisi che mancano dove due Verilator danno due risposte. Tutti e tre stanno in correzioni della sedicesima lettura (cause 71 e 72) chiuse a metà.

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Un segnale di partenza fatto con più di 7 fili: il Verilator di un cliente parte prima del primo fronte, noi no, **nessun avviso** | `netlist.py:36`, `1568-1574` | no: la causa 72 è chiusa a metà (prima il limite era 4) |
| F2 | **ALTO** | Il numero più piccolo diviso -1 in una sola copia di un `generate for`: `-O0` dà 0, noi e gli altri no, **nessun avviso** | `netlist.py:316` (`unfolded`: `left` e `lost`) | no: la causa 71 è chiusa a metà |
| F3 | **ALTO** | Bit letti oltre la fine di un vettore a una posizione costante: se nel circuito c'è un `initial` che legge un filo costante calcolato, l'avviso nuovo **sparisce** | `netlist.py:319-322` (`other is None`) | sì, il ramo è nuovo; senza avviso anche prima |
| F4 | MEDIO | `v inside {TABELLA}` con cifre `x` nella tabella: per lo standard sono "qualsiasi", qui sono 0. Nessun avviso | `execute.py`, `CMETHODHARD`; `standard.py:52` | sì: prima questa forma si fermava |
| F5 | MEDIO | `always @*` che legge solo una variabile che nessuno cambia, o che scrive dentro un `task`: per lo standard non parte mai. Nessun avviso | `standard.py:31`, `119` (`listens`) | la regola è nuova, queste forme sono fuori |
| F6 | MEDIO | Avviso **falso** "logic that never changes" su `v = (a == 32'hDEADBEEF)` con un `initial`; ha delle variabili, quindi può scusare una differenza | `netlist.py:288-293` (`fixed`) | sì |
| F7 | BASSO | Avviso falso "reads before it writes" su ogni array a due dimensioni scritto e riletto in logica | `execute.py:372-373` | no, tolto solo per gli array a una dimensione |
| F8 | BASSO | Avviso falso sulla divisione (`x / 1`) quando l'albero di `-O0` si ferma; avviso falso `specify` su un nome `\specify ` | `netlist.py:319-322`; `standard.py`, `specify` | il primo sì, il secondo no |
| F9 | BASSO | Gli avvisi su una fila di 400 variabili con `initial` prendono 14,6 s, prima 0,2 | `netlist.py:288-293` | sì |
| F10 | BASSO | Il piano dice "più di circa 2.000 fili ... l'avviso esce per prudenza": il numero ora è 6.000, e sopra i 7 fili l'avviso può non uscire (F1) | `PIANO.md:162` | sì |

Per rifare: `. tools/env.sh` (mette anche `FRONT_PLAIN=all`), poi `python3 -I $F/check.py FILE TOP - clk=2`. `tools/sim.py FILE TOP PASSI USCITE` stampa le uscite di quattro Verilator senza il nostro banco; `tools/jj.py FILE` giudica ogni modulo `t_*` di un file.

## F1. ALTO: un segnale di partenza fatto con più di 7 fili

`findings/F1/faults.sv`: un reset fatto con sei "tutto bene" e tre guasti, che escono anche su dei led.
```verilog
  logic [5:0] ok = '1;  always_ff @(posedge clk) ok <= a[5:0];
  wire vdd_ok = ok[0], io_ok = ok[1], pll_ok = ok[2], ref_ok = ok[3], ext_ok = ok[4], cfg_ok = ok[5];
  wire fault = ^(ok + a[5:0]) | (ok[4] & ~a[4]);
  wire busy  = |(ok & ~a[5:0]) ^ (a[1] & a[2]);
  wire hot   = ^(ok - a[5:0]) | (ok[0] & ~a[0]);
  wire rst_n = vdd_ok & io_ok & pll_ok & ref_ok & ext_ok & cfg_ok & ~fault & ~busy & ~hot;
  always_ff @(negedge rst_n) o <= o + 1;
```
```
check.py: DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o: ours 0x0, Verilator 0x1 (300 in all)
sim.py, o:  customer 1 1 1 | -O0 0 0 0 | -O3 1 1 1 | --public-flat-rw 0 0 0        noi: 0
```
Per lo standard è una corsa al tempo zero: non dico quale valore è giusto. Manca l'avviso promesso (regola R5). È lo stesso rilievo della sedicesima lettura (F2), con qualche filo in più.
- **Causa.** Verilator tiene come variabili ancora vuote solo i tre guasti. Il codice nuovo sopra i 7 fili prova uno, due, tutti, tutti tranne uno e 128 combinazioni a caso: proprio quella di tre fili su nove ha una probabilità su 512 a ogni prova.
- **Quanto capita.** Con `tools/mkst.py` (4, 6 o 8 "tutto bene" e 3, 4 o 5 guasti, 9 circuiti): i 2 con 7 e 8 fili hanno l'avviso, gli altri 7 (da 9 a 13 fili) no. Serve che i guasti siano usati più volte.
- **Correzione.** Con `MAX_EMPTY = 10` `faults.sv` e `t_4_5` (9 fili) hanno l'avviso, `t_8_3` (11 fili) no: alzare il numero sposta solo il limite. Meglio: quando non si provano tutte le combinazioni, dare l'avviso prudente, come già sopra `MAX_LOOKS`.

## F2. ALTO: la divisione in una sola copia di un `generate`

`findings/F2/t_gen.sv`:
```verilog
module t_gen(input clk, input signed [31:0] a, output signed [31:0] o [2]);
  wire signed [31:0] n = -1;
  for (genvar i = 0; i < 2; i++) begin : g
    wire signed [31:0] m;
    if (i == 0) assign m = 32'sh80000000; else assign m = a;
    assign o[i] = m / n;
  end
endmodule
```
```
check.py: DUE RISPOSTE SENZA AVVISO: output o[0]: ours 0x80000000, Verilator 0x0 (300 in all; NOTE a division with a sign, of numbers that change: ...)
sim.py, o[0]:  customer 80000000 | -O0 0 | -O3 80000000 | --public-flat-rw 80000000
```
L'avviso che esce parla dello standard e di "numbers that change": non dice che `-O0` dà un altro valore, e il giudice infatti non lo accetta. Il nostro valore è quello dello standard. Uguale con quattro file e un registro (`findings/F2/lanes.sv`) e con `findings/x/k/t_7.sv`.
- **Causa.** `lost = quelle di -O0 meno left`, per posto nel testo. Le copie di un `generate` hanno tutte lo stesso posto: se in una copia la divisione resta, quella tolta nell'altra non si vede. `lost_starts`, poco sotto, conta invece quante sono.
- **Correzione, provata** (`tools/patch.py`): contare per posto e tenere quelli dove `-O0` ne ha di più. I tre circuiti hanno l'avviso giusto. Non provata sui casi noti.
- **Dubbio:** è una forma rara e si vede solo con `-O0`; il voto è quello della pagina comune.

## F3. ALTO: l'avviso nuovo sulle letture oltre la fine sparisce

`findings/F3/t_1.sv`:
```verilog
module t_1(input clk, input [7:0] a, output logic [7:0] o, output logic [7:0] q);
  wire k = 1; wire h = ~k; initial q = h ? 5 : 1;  always_ff @(posedge clk) q <= q + a;
  wire [95:0] m = '1; wire [6:0] n = 90; assign o = m[n +: 8];
endmodule
```
```
check.py: DUE RISPOSTE SENZA AVVISO: output o: ours 0x3f, Verilator 0xff (300 in all; NOTE an `initial` that reads a wire that never changes ...)
sim.py, o:  customer 3f | -O0 ff | -O3 3f | --public-flat-rw 3f
```
L'unico avviso è su `q`, un altro registro. Senza la prima riga l'avviso su `o` c'è. `findings/F3/rom.sv` è la stessa cosa con un valore di partenza scelto da un `wire fast = 1` e una tabella in un vettore di 80 bit. Per lo standard quei bit sono `x`: nessun valore è quello giusto, manca solo l'avviso.
- **Causa.** L'avviso nasce eseguendo l'albero di `-O0`. Qui quella esecuzione si ferma ("an `initial` that reads t_1.h, which is not a register"); il ramo `other is None` avvisa per le divisioni e dimentica le letture (`sel`). Fra i circuiti a caso l'albero di `-O0` si è fermato, con il circuito tradotto, anche per "a loop of logic without a register".
- **Correzione, provata** (`tools/patch.py`): nello stesso ramo aggiungere le `SEL` perse da un vettore di più di 64 bit. I due circuiti hanno l'avviso.

## F4. MEDIO: cifre `x` dentro una tabella con `inside`

`findings/M/inx.sv`: `localparam logic [3:0] T [2] = '{4'b1x00, 4'd2}; assign o = a inside {T};`
`check.py`: `0 differenze`, nessuna NOTE. Con `a` = 8, 12, 2 i quattro Verilator e noi: 1, **0**, 1. Per lo standard (IEEE 1800, 11.4.13) `inside` confronta come `==?`, e una `x` a destra vuol dire "qualsiasi": con `a = 12` il risultato è 1. Con `4'b1?00` un avviso c'è ("digits z"); con lo stesso numero fuori dalla tabella Verilator fa giusto.
Stesso buco, più raro: `a == k()` con una funzione che dà `4'b1x00` (`findings/x/j/t_g.sv`), nessun avviso. **Correzione:** per un `inside` con un array, cercare cifre `x` nel valore dell'array.

## F5. MEDIO: `always @*` che per lo standard non parte mai

`findings/M/tie.sv`: `logic en = 1; logic [7:0] v = 9; always @* if (en) v = 3; assign y = v;`
`check.py`: `0 differenze`, nessuna NOTE. I quattro Verilator e noi: 3. Per lo standard i valori delle dichiarazioni si mettono prima che parta qualsiasi processo (6.8), `en` non cambia mai, quindi `v` resta 9. Con `always @* v = 3;` l'avviso c'è.
Uguale con `case (mode)` e `reg [1:0] mode = 2` (`findings/x/z/t_7.sv`), e quando la scrittura è dentro un `task` (`t_4`). **Correzione:** in `listens` non contare le variabili che nessun processo scrive; cercare le scritture anche nei `task`.

## F6. MEDIO: un avviso falso che può scusare una differenza

`findings/M/hit.sv`: `logic v; initial v = 1; always @* v = a == 32'hDEADBEEF;`
NOTE "a variable with a value from an `initial` and another one from logic that never changes: ... hit.v". Non è vero: `v` vale 1 quando `a` è quel numero. Con il codice di prima (`de5c15ca`) l'avviso non c'è.
`fixed` prova 128 valori e, se non vede cambiare niente, dice "mai". L'avviso porta con sé `v` e vale per ogni modello: `net.explained({"y", "hit.v"})` è `True`, quindi una differenza fra due Verilator su `y` sarebbe "due risposte" e non "senza avviso". Non può coprire un errore nostro contro tutti. **Correzione:** dire "sembra non cambiare mai" non basta; provare anche i numeri costanti che compaiono nei confronti.

## I bassi

- **F7.** `findings/x/a/t_so3.sv`: `m[0][0] = a; m[0][1] = m[0][0] + b; ...` dà l'avviso "reads before ... it writes it", falso. `k` si calcola solo con un indice (`len(index) == 1`). Non scusa niente.
- **F8.** `findings/x/r/t_4.sv`: `x / n` con `n = 1` e l'`initial` di F3 dà l'avviso "the smallest number divided by -1". `findings/sp/c.sv`: un filo che si chiama `\specify ` dà l'avviso sui ritardi.
- **F9.** `findings/t/fixedw_400.sv` (400 variabili in fila, ognuna con un `initial`; da `tools/fam17.py`): avvisi 14,6 s, con il codice di prima 0,2; 200 in fila 3,6 s. Una fila così lunga non è comune: `findings/t/pipe.sv`, 1.500 variabili a gruppi di 30, prende 1,0 s.
- **F10.** `MAX_LOOKS` è passato da 2.000 a 6.000, il piano no.

## Metodo (gstack `review`)

- Letti per intero `SKILL.md`, le `sections/`, `gate-integrity.md`, `second-look.md`, `specialists/cross-cutting.md`. Questa versione non ha una "full review" con tutti gli specialisti: c'è solo `cross-cutting`, e quella passata l'ho fatta io.
- **Fatto:** passo 1 (il diff, con la base data), passo 3 (diff di `front/` e le parti che tocca), le domande di `cross-cutting`, la parte "Gate Integrity" a mano.
- **Non fatto, come da consegna:** avvio, telemetria, registro, GitHub, commit, correzioni nel progetto, altri agenti; quindi niente `gstack-gate-diff` né `gstack-review-precision`. Il secondo modello (Codex) non è stato lanciato: quella copertura manca.
- Pre-Landing Review: 10 issues. Danno che non si può annullare: nessuno trovato.
- **Gate edits:** nessuna riga di `known.tsv` tolta o cambiata, 762 aggiunte. In `check.py` la riga di `theirs` allarga quello che il giudice perdona: dove il modello di un cliente ha il nostro valore, le differenze degli altri diventano "due risposte". L'avviso serve ancora. Letta, non ho trovato un modo di nascondere un nostro errore contro il cliente.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circa 270 circuiti scritti a mano**, giudicati con `FRONT_PLAIN=all` (testi in `findings/h`, uno per file in `findings/x`): indici oltre la fine in scrittura (circa 80 forme: avviso presente dove serve), fili costanti (circa 45), cifre `x` e `inside` (circa 35), valori di partenza, `always @*`, funzioni che leggono da sé, array e struct, interfacce, package, clock e reset interni. Alcuni Verilator li rifiuta. A parte i rilievi qui sopra: nessun diverso, nessun senza avviso, nessun guasto.
- **Cinque sospetti caduti rifacendo il conto:** `m[(p << 3) + q]` senza avviso è giusto (per lo standard la somma ha i bit di `p` e `q`, e lo spostamento cade fuori); `[8'h80:8'hf0]` con un numero con il segno è giusto; `m[i]` con `m [1:4]` e `i = 0` non scrive niente in nessun Verilator; `initial v = 9; always @* v = 3` dà 9 dappertutto; un `case` con cifre `x` fa quello che dice lo standard.
- **Circuiti a caso giudicati:** 360 dei generatori del progetto (`r_const`, `w16b`, `p_odd`, `p_same`, `mix`, `p_div`, 60 l'uno) e 340 di uno mio, `tools/g17.py` (copie di un `generate` con costanti diverse). Nessun diverso, nessun senza avviso, nessun guasto. Fermati: 14 di `mix` e 8 di `p_div`; 4 di `mix` Verilator li rifiuta.
- **`tools/crash.py`:** 1.010 circuiti di tutti i generatori, solo tradotti, con l'esecuzione nuova dell'albero di `-O0`: nessun guasto.
- **`past_end.py`** con semi miei (40 moduli) e una variante con indici fatti di una sola operazione e costanti grandi (`tools/past2.py`, 70 moduli): 2.104 scritture, 1.149 possono andare oltre la fine, 0 senza avviso. Una ventina di moduli fa morire Verilator, e quelli non contano.
- **Tempi:** le 37 famiglie di `scale.py` a 4 volte la prima misura, con in più una lettura costante che fa partire l'esecuzione dell'albero di `-O0` (`tools/inj.py`): avvisi al massimo 7,9 s, sempre meno della traduzione o quasi. E 9 famiglie mie.
- F1 (`t_6_3`), F2 e F3 rifatti con il codice di prima (`de5c15ca`): senza avviso anche lì.
- Documenti: 10.824 casi noti, righe della tabella della sezione 2, 37 famiglie: giusti.

NON verificato:
- Casi noti, `mutants.py`, `by_hand.py`, `guarded.py`, `scale.py` così com'è: non lanciati. Le correzioni di prova le ho rifatte solo sui circuiti dei rilievi.
- Le corse su GitHub e i numeri di `CONSEGNA.md` che vengono da lì o dai circuiti dei revisori.
- Non ho letto riga per riga `moment.py`, `schedule.py`, `early.py`, `cxx.py`, `bench.py`, `graph.py`, e in `netlist.py` le parti fra 560 e 1.460 e dopo 1.625.
- Non c'è un secondo simulatore: dove scrivo "per lo standard" è un conto a mano dal testo della regola.
- Chip interi e file di ChiBench: mai aperti.
