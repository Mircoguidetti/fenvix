> **Dodicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `2f3b5b1d`. **Nessun rilievo è ancora corretto.** Rifatto da chi scrive il codice, con lo stesso esito: F1. F3 è F2 del rapporto 55, F2 è F7 del rapporto 55. F4 si vede anche nella quindicesima corsa se compare fra gli esiti non attesi: da controllare. F5 non rifatto. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass12/reviewer_c/`; correzioni di prova: `.../pass12/proposed/reviewer_c.diff`.

NON PULITO: 0 CRITICO, 2 ALTO, 2 MEDIO, 1 BASSO

Lettore trasversale (C), dodicesima lettura del giro 12. Codice letto: `2f3b5b1d`. Metodo: `review/specialists/cross-cutting.md` di gstack. Tutto è in `/tmp/rev_g12p12_c`.

| n. | voto | cosa | dove | nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Con `FRONT_PLAIN=all` il giudice **cancella una differenza già vista**: se dopo il modello `-O0` non finisce mai, l'esito diventa `same`, "0 differenze" | `front/check.py:131` (`without`) | no, ma `all` si usa sui casi noti per la prima volta nella corsa di adesso |
| F2 | **ALTO** | Il giudice scusa una differenza **senza avviso** se in un altro modulo c'è una variabile con lo **stesso nome corto** (`d`, `q`, `y`...) di cui parla `cxx.py` | `front/netlist.py:206` (`about`) | **sì**: è la correzione di F2 dell'undicesima lettura, chiusa a metà |
| F3 | MEDIO | Memorie comuni riempite di zeri da un `initial` ora si fermano: `self.steps` è usato per due conti diversi | `front/execute.py:107, 419, 569` | **sì** |
| F4 | MEDIO | Due dei 17 casi "written over" escono "senza avviso" anche se l'avviso c'è: il giudice lo perde quando il processo muore. I casi noti oggi non possono essere a zero | `front/check.py:139` (primo `so_far`), `known.py:25` | **sì**: è la correzione di F6 dell'undicesima lettura |
| F5 | BASSO | `guarded.py` prende "due risposte" per un errore: con `-O0` altri 3 dei 17 casi escono con una frase falsa | `front/guarded.py:54`, `known.py:27` | **sì** (con `plain all`) |

Nessun valore sbagliato del traduttore trovato. F1 e F2 sono difetti del **giudice**: per farli vedere serve una differenza fra Verilator e noi. In F1 il codice è quello di oggi, non toccato. In F2 ho tolto apposta un avviso, quello della causa 37, che fino alla quattordicesima corsa mancava davvero.

Comandi: `tools/apart.py [-n TESTO] FILE...` chiama `check.apart` come fanno `known.py` e `fuzz.py`; `-n` toglie l'avviso che contiene quel testo. Ambiente: `. tools/env.sh`.

## F1 — ALTO: una differenza già vista diventa "0 differenze"

**Circuito** `findings/s7.sv`: `findings/s2.sv` (il "gioco della vita" di `round12/pass5/reviewer_a/life6.sv`, dove il Verilator di un cliente dà un altro valore) più una riga che non c'entra:

```verilog
wire [1:0] one = {d[1], d[0]} / (d ^ 2'd0);
always_comb begin w = 0; while (one != 2'd1) w = w + 4'd2; end
```

Il Verilator di un cliente fa `one = 1`, quindi il ciclo non c'è. Con `-O0` la divisione resta: quando `d` è 0, `one` è 0 e il ciclo non finisce mai.

`FRONT_PLAIN=all python3 -I tools/apart.py findings/s2.sv findings/s7.sv`:

```
s2 | two answers | DIFFERENZA tick 4: output q: ours 0x202a39c6e008121, Verilator 0x47d4540376526501 (101 in all; ...
s7 | same        | 0 differenze, but the model of Verilator without optimizations never ends, or stops the program; ...
```

Con `-n life-post` (tolto l'avviso su `q`): `s2` è `unwarned`, `s7` è ancora `same`.

**Perché è sbagliato.** Su `q` la differenza c'è in tutti e due. `tools/say.py` stampa gli esiti provvisori di `s7`, uno dopo l'altro:

```
SAY unwarned    | the model of Verilator that a customer has never ends ...
SAY two answers | DIFFERENZA tick 4: output q ...
SAY same        | 0 differenze, but the model of Verilator without optimizations never ends ...
```

**Causa.** `once` tiene l'ultima riga ricevuta. `without(["-O0"])` manda `same` (o `partial`) prima di far partire il modello, senza guardare se `without([])` ha già trovato qualcosa. `CONSEGNA.md`, causa 15, dice che questo è chiuso ("Ora ogni risultato si scrive appena c'è"): si scrive, ma poi viene coperto.
**Voto.** Il caso è raro: serve un modello `-O0` che non finisce. L'ho messo ad ALTO perché la tabella dei voti ci mette un giudice che perde una differenza, e `same` non lo riguarda più nessuno. L'ottava lettura aveva dato MEDIO a un caso vicino, ma lì l'esito restava "due risposte".
**Correzione provata** (`tools/fix.diff`): se c'è già una differenza, l'esito provvisorio è quello che si darebbe con le differenze note. `s7` torna `two answers`, e `unwarned` con `-n life-post`.
**Solo letto, non provato:** con più scelte di clock (`judge`, ciclo su `tried`) l'esito della prima scelta non viene mai mandato. Se la seconda non finisce, si perde nello stesso modo.

## F2 — ALTO: un avviso su `u.d` scusa la `d` di un altro modulo

`findings/v3.sv` è `round12/run14/small/m9.sv` (la causa 37, trovata dalla quattordicesima corsa) più un'istanza che non c'entra. `v4.sv` è lo stesso file: cambia solo il nome del registro dell'istanza, `e` invece di `d`.

```verilog
module v3_s(input clk, input [7:0] m, n, input [2:0] s, output logic [31:0] d);
  always_ff @(posedge clk) d <= (~{31'd0, m != n}) >> s;
endmodule
module v3(output logic [31:0] a, input [2:0] s, input clk, input [7:0] f3, input [1:0] f2, input [7:0] x, output logic [14:0] d);
 logic [7:0] n, ub, acc;
 always_ff @(posedge clk) acc <= '1;
 always_comb begin d = 0; n = f3; d[4 + 4*x[0] +: 4] = acc; d[2:1] = n + ub; n = acc[5:3]; end
 assign ub = f2 <= n ? 0 : acc;
 v3_s u(.clk, .m(x), .n(f3), .s, .d(a));
endmodule
```

`FRONT_PLAIN=1 python3 -I tools/apart.py -n "reads between two" findings/v3.sv findings/v4.sv` (il traduttore com'era prima della correzione della causa 37, il giudice di oggi):

```
v3 | two answers | DIFFERENZA tick 27: output d: ours 0xf00, Verilator 0xf06 (28 in all; ...
v4 | unwarned    | DIFFERENZA tick 27: output d: ours 0xf00, Verilator 0xf06 (28 in all; ...
```

**Perché è sbagliato.** La differenza è la stessa, e in nessuno dei due un avviso parla della `d` in alto. Cambia solo il nome di un registro in un'altra istanza. `two answers` non è in `check.FAILED`, quindi la corsa resta verde. Con un altro circuito è uguale: `v1.sv` (`q` e `u.q`) e `v2.sv` (`q` e `u.w`), con `-n life-post`.
**Perché conta.** Un difetto vero come quello della causa 37, in un circuito con dei moduli dentro, oggi può passare. I nomi `d`, `q`, `y`, `o` sono in quasi tutti i moduli.
**Causa.** `about = {v ... if bare(n) in known}`: `bare` tiene solo l'ultimo pezzo del nome, e lo si cerca in **tutto** il circuito. La stessa lista riempie `self.wrong`, quindi vale anche per "no witness" (questo l'ho solo letto). `CONSEGNA.md`, causa 32, dice "Ora vale per le variabili che nomina": non è così.
**Voto.** Serve un avviso che manca, e qui l'ho tolto io: oggi non ho trovato un circuito dove manca. È lo stesso difetto che l'undicesima lettura ha votato ALTO.
**Correzione provata** (in `fix/`, `netlist.py:206`): fra le variabili con quel nome tenere solo quelle scritte da un processo che sta su quella riga; se non ce ne sono, come adesso. `v3` e `v1` tornano `unwarned`; `v1` con il suo avviso resta `two answers`. Non provata su tutti i casi noti.

## F3 — MEDIO: memorie comuni che ora si fermano

`findings/m1.sv` (128K x 8), `m4.sv` (quattro banchi da 64K x 8), `m6.sv` (dati e bit di validità, 1.024 x 64), tutti azzerati da un `initial` con un ciclo:

```verilog
logic [7:0] m [131072];
initial for (int i = 0; i < 131072; i++) m[i] = 0;
```

| circuito | codice di prima (`13de50bb`) | codice di oggi |
|---|---|---|
| `m1` | `0 differenze (1 registers, 1 memories...)` | `FERMATO: line 3: too many steps, or a loop whose number of rounds is not constant` |
| `m4` | `0 differenze (1 registers, 4 memories...)` | `FERMATO: line 3: too many steps...` |
| `m6` | `0 differenze (1 registers, 2 memories...)` | `FERMATO: line 4: too many steps...` |

`tools/limit.py` cerca il limite con un ciclo solo e una misura che non è una potenza di 2: prima circa 99.900 posti, ora circa 66.600.
**Causa.** `self.steps` contava le istruzioni, per il limite `MAX_STEPS` (400.000). La correzione della causa 37 usa **lo stesso nome** per numerare le scritture, e `note()` lo aumenta a ogni scrittura: ogni giro costa di più. È lo stesso tipo di errore già trovato con un altro nome ("un nome usato due volte nel codice nuovo", `CONSEGNA.md`).
**Il piano dice altro.** La sezione 3 mette fra le fermate un `initial` che riempie "**più di** 131.072 posti": 131.072 dovrebbe passare. I casi noti non hanno questa forma, quindi il confronto prima/dopo non l'ha visto.
**Correzione provata** (`tools/fix.diff`): un contatore a parte per le scritture. `m1` e `m4` tornano a 0 differenze. Aggiungere i tre circuiti ai casi noti.

## F4 — MEDIO: "senza avviso", ma l'avviso c'è

`tools/kn.py` chiama `known.one` sui casi noti "written over". Stesso risultato con `FRONT_PLAIN=1` e con `all`, a ogni prova:

```
round12/pass10/reviewer_a/v04.sv written over -> written over, without a note  DIFFERENZA tick 55: output o_r1: ours 0xfe, Verilator 0x0 (2 in all)
round12/pass10/reviewer_a/w04.sv written over -> written over, without a note  DIFFERENZA tick 8: output o_r1: ours 0xf5, Verilator 0x0 (4 in all)
```

Con il codice di prima (`13de50bb`) tutti e due sono come attesi.
**L'avviso c'è:** `guarded.py` sullo stesso `v04.sv` dà `same` con `NOTE line 8: bits that may be written past the end of a vector, also past its last word, where Verilator writes over its other variables`.
**Causa.** `tools/say2.py` mostra che il modello di un cliente scrive oltre la fine e rovina lo stack (`*** stack smashing detected ***`): il processo muore. Resta il primo esito provvisorio, `so_far("different", differences(found)[1])`, che è scritto **senza** gli avvisi. La regola nuova di `known.py` li cerca lì.
**Perché conta.** Nella corsa che gira adesso queste due righe usciranno come "not as expected", con un motivo falso. È la stessa radice di F1: un esito provvisorio che non dice tutto.
**Correzione provata** (`tools/fix.diff`): mettere gli avvisi anche nel primo `so_far`. Tutti e due tornano come attesi.

## F5 — BASSO: `guarded.py` e "due risposte"

`FRONT_PLAIN=all python3 -I tools/kn.py "written over"`, tutti e 17. Oltre ai due di F4, altri tre non sono come attesi:

```
pos_800400009.sv written over -> different also when Verilator does not write over its variables | m800400009 | two answers | DIFFERENZA tick 12 ...
pos_800400014.sv written over -> different also when Verilator does not write over its variables | m800400014 | two answers | DIFFERENZA tick 4 ...
v14.sv           written over -> different also when Verilator does not write over its variables | m800400014 | two answers | DIFFERENZA tick 69 ...
```

Con la libreria corretta questi tre danno "due risposte" **con avviso**, non "diverso": la frase stampata è falsa. Usciranno nella corsa di adesso, che usa `plain all`. `known.py write` scriverebbe quella frase in `known.tsv`, e da lì in poi il caso non si confronterebbe più con `guarded.py`.
**Causa.** `guarded.py:54`: `bad += outcome != "same"`. **Correzione (non provata):** accettare anche `two answers`.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- Letto tutto il cambio `13de50bb..HEAD` in `front/`; letti per intero `check.py`, `known.py`, `fuzz.py`, `mutants.py`, `guarded.py`, `by_hand.py`, `exam.py`, `early.py`, `schedule.py`, `cxx.py`; in parte `netlist.py`, `execute.py`, `bench.py`, `tree.py`, `sample.py`; `github/corri.sh`, il flusso di GitHub, `tot.py`.
- Circa 87 circuiti scritti a mano (`findings/*.sv`), quasi tutti giudicati, molti anche con `-O0`: divisioni in cicli, funzioni, `generate`, interfacce, pacchetti; un filo letto fra due scritture; registri con nomi come le copie di Verilator; cicli che restano cicli; pezzi oltre la fine.
- 702 circuiti a caso di quattro generatori miei (`tools/gens.py`), tutti con `FRONT_PLAIN=all`: 639 same, 54 stop, 5 two answers, 3 partial, 1 no reference. 0 diversi, 0 senza avviso.
- `by_hand.py`: 11 circuiti, 1.200 prove l'uno, 0 differenze dal nostro valore.
- La strada nuova di `bench.py` (C++ compilato un file alla volta), forzata su 5 circuiti piccoli: stessi esiti.
- Tempo degli avvisi nuovi (`always_equal`): due linee di ritardo da 320 posti e una divisione 1,3 s, da 1.024 posti 12,7 s; 64 elementi in anello con un divisore l'uno 3,4 s. Cresce con il quadrato: non lo conto.
- Numeri dei documenti: 6.304 casi noti (nessun doppione, nessun file mancante), 87 generatori, le righe di ogni file nel piano, i totali della quattordicesima corsa.

**NON verificato**
- `moment.py` e `graph.py` non li ho letti; `netlist.py` ed `execute.py` solo in parte.
- L'elenco intero dei casi noti, le corse lunghe, ChiBench dal posto 4.000 (vietati).
- Le mie correzioni su tutti i casi noti. Quella di F2 l'ho provata su 16 casi noti "due risposte" con più moduli: nessuno diventa "senza avviso".
- Se oggi esiste un circuito con una differenza vera senza avviso che F1 o F2 coprono: non l'ho trovato. I "due risposte" delle corse vecchie andrebbero rigiudicati dopo la correzione di F2.
- Viste ma non contate: un latch e un filo che lo legge nello stesso vettore (`findings/r6.sv`) si fermano con "a loop of logic without a register", anche con il codice di prima, e la sezione 3 non lo dice con queste parole; un avviso di troppo su una variabile di blocco da un bit (`findings/r5.sv`).
