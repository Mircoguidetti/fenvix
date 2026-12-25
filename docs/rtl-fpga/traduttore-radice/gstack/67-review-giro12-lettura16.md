> **Sedicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `de5c15ca`. I rilievi sono corretti dopo questa lettura, o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass16/reviewer_a/`.

NON PULITO: 0 CRITICO, 4 ALTO, 1 MEDIO, 5 BASSO

Lettore A, sedicesima lettura del giro 12. Codice letto: `de5c15ca` (prima `git diff 67ec78e0..HEAD`, poi parti del resto). Tutto è in `/tmp/rev_g16_a`.
**Nessun valore del traduttore diverso da tutti i Verilator, e nessun guasto.** I rilievi alti sono un tempo (nato con l'ultima modifica) e tre avvisi che mancano dove due Verilator danno due risposte.

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica? |
|---|---|---|---|---|
| F1 | **ALTO** | Il controllo nuovo sulle divisioni (causa 69) può metterci un tempo che raddoppia o triplica a ogni passo: un filtro da 16 passi con somma che satura, 14 righe di codice, prende **393 s** solo per gli avvisi. Prima 0,0 s | `netlist.py:302-307` (`folded`, `leaf`) | **sì** |
| F2 | **ALTO** | Un segnale che fa partire un processo, fatto con più di 4 fili: il Verilator di un cliente parte prima del primo fronte, noi no, **nessun avviso** | `netlist.py:1541` (`MAX_EMPTY = 4`) | no |
| F3 | **ALTO** | `v = \|(a & ~a)` con un `initial v = 1`: con `--public-flat-rw` resta 1. L'avviso c'è fino a 12 bit, da 13 in su **manca** | `netlist.py:278` (`MAX_SURE = 12`) | la correzione della causa 65 è chiusa a metà |
| F4 | **ALTO** | Conti su fili che non cambiano mai, dove `-O0` dà un altro valore: il numero più piccolo diviso -1 preso da una struct o da un vettore, e una lettura oltre la fine di un vettore costante. **Nessun avviso** | `netlist.py:288-317` (`folded`), `standard.py:206-211` (`span`) | la correzione della causa 69 è chiusa a metà |
| F5 | MEDIO | L'avviso nuovo sul confronto con cifre `x` manca se il numero sta in un `localparam`, in una concatenazione, o se il confronto è `>` | `standard.py:45` | sì (chiuso a metà) |
| F6 | BASSO | L'avviso nuovo "una variabile letta prima di scriverla" esce, falso, quasi su ogni processo di logica che scrive un array | `netlist.py:257` (`sooner`) | **sì** |
| F7 | BASSO | Un reset dietro un latch e 1.600 porte in fila: da 2,1 a 13 s | `netlist.py:1524` (`while bad`) | sì |
| F8 | BASSO | L'avviso sui blocchi `specify` esce anche se il blocco è spento da un `` `ifdef ``, e non esce se il file è preso con `` `include `` | `standard.py:48-53` | sì |
| F9 | BASSO | Il giudice dice "diverso" (o "senza avviso") dove il cliente ha il nostro valore e l'avviso giusto c'è | `check.py:115-121`; variabili dell'avviso di `folded` | in parte |
| F10 | BASSO | Numeri vecchi nei documenti | `LEGGIMI.md`, `PIANO.md` | in parte |

Correzioni di prova per F1, F2, parte di F4, F6 e F7: `findings/proposed_fixes.diff`. Provate solo sui circuiti detti qui e su 36 circuiti a caso, **non** sui casi noti.
Per rifare: `. tools/env.sh`; `python3 -I tools/tm.py LIMITE FILE TOP` dà i secondi di processore; `python3 -I tools/sim.py FILE TOP PASSI USCITE` stampa le uscite di quattro Verilator; `python3 -I tools/jj.py FILE` giudica ogni modulo `t_*` con `FRONT_PLAIN=all`.

## F1. ALTO: il controllo sulle divisioni non finisce più

`findings/f1/fir.sv`, un filtro con la somma che satura e una divisione finale spenta:
```verilog
module t #(parameter N = 16) (input clk, input signed [31:0] d, k, output logic signed [31:0] o);
  localparam signed [31:0] TOP = 1000000;
  wire average = 1'b0;
  logic signed [31:0] z [N];
  always_ff @(posedge clk) begin z[0] <= d; for (int i = 1; i < N; i++) z[i] <= z[i-1]; end
  for (genvar i = 0; i < N; i++) begin : tap
    wire signed [31:0] t, s;
    if (i == 0) assign t = z[0]; else assign t = tap[i-1].s + z[i];
    assign s = t > TOP ? TOP : t < -TOP ? -TOP : t;
  end
  always_ff @(posedge clk) if (average) o <= tap[N-1].s / k; else o <= tap[N-1].s;
endmodule
```
`python3 -I tools/tm.py 900 findings/f1/fir.sv t` (`N` = 6, 8, 10 sono `fir_6.sv`, `fir_8.sv`, `fir_10.sv`):

| `N` | avvisi, codice di oggi | avvisi, `67ec78e0` | avvisi, con la correzione |
|---|---|---|---|
| 6 / 8 / 10 | 0,0 / 0,1 / 0,6 s | | |
| 16 | **392,9 s** | 0,0 s | 0,0 s |

Lo stesso con un CORDIC (`findings/cordic_8.sv`, `cordic_12.sv`, `cordic_16.sv`): 8 passi 1,1 s, 12 passi oltre 95 s (interrotto), 16 passi oltre 95 s (interrotto). La traduzione in sé è sempre 0,0 s.
- **Quando succede.** Serve una divisione con il segno, a 32 o 64 bit, che il Verilator normale toglie e `-O0` no: basta un `wire` che la spegne (`average = 0`) o un divisore che vale 1. E serve che il numero diviso esca da una fila di fili, ognuno letto più volte da quello dopo.
- **Causa.** `leaf` rifà `standard.span` del filo ogni volta che lo incontra e non si ricorda il risultato. Se ogni filo legge due o tre volte quello prima, i giri sono 2 o 3 alla N. Lo stack preso allo scadere del tempo è `folded` → `span`.
- **Correzione, provata:** ricordare il risultato per filo (3 righe). Mettere `fir.sv` fra le famiglie di `scale.py`: oggi nessuna ha una divisione tolta.

## F2. ALTO: un segnale di partenza fatto con più di 4 fili

`findings/f5/count.sv`, un contatore dei reset. `fault` e `busy` valgono 1 all'inizio:
```verilog
  logic [3:0] ok = 4'hf;  always_ff @(posedge clk) ok <= a[3:0];
  wire vdd_ok = ok[0], pll_ok = ok[1], ext_ok = ok[2], cfg_ok = ok[3];
  wire fault = ^(ok + a[3:0]) | (ok[0] & ~a[0]);
  wire busy  = |(ok & ~a[3:0]) ^ (a[1] & a[2]);
  wire rst_n = vdd_ok & pll_ok & ext_ok & cfg_ok & ~fault & ~busy;
  always_ff @(negedge rst_n) o <= o + 1;
```
`check.py`: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output o: ours 0x0, Verilator 0x1 (300 in all)`. `tools/sim.py`, `o` dopo quattro valutazioni:
```
customer 1 1 1 1 | -O0 0 0 0 0 | -O3 1 1 1 1 | --public-flat-rw 0 0 0 0      noi: 0
```
La differenza resta per sempre. Per lo standard è una corsa al tempo zero, quindi non dico quale valore è giusto: manca l'avviso che il piano (R5) promette.
- **Causa.** Verilator tiene `fault` e `busy` come variabili (ancora 0 alla prima occhiata) e sostituisce gli altri quattro. `beginnings` prova tutte le combinazioni di fili vuoti solo fino a 4 fili; oltre, li prova uno alla volta e tutti insieme. Qui ne servono due insieme. Con un filo solo al posto dei quattro (`t_2` in `findings/f5/em.sv`) l'avviso c'è.
- **Quanto capita.** Poco: con lo stesso segnale più `posedge clk` nella lista (`rst2.sv`) i Verilator sono d'accordo, e in 100 circuiti a caso scritti apposta (`tools/g_empty.py`, semi 940.000.000-99) non è uscito nessun "senza avviso". I tre che ho sono scritti a mano (`count.sv`, `t_1`, `t_3`).
- **Correzione.** Con `MAX_EMPTY = 8` `t_1` e `t_3` hanno l'avviso (provato). Sopra quel numero, se le combinazioni non si provano tutte, dare l'avviso prudente, come già si fa oltre `MAX_LOOKS`.

## F3. ALTO: logica sempre uguale, sopra i 12 bit

`findings/f3/same_13.sv` (`same_12.sv` è uguale con 12 bit):
```verilog
module t(input clk, input [12:0] a, output logic o, output o2);
  logic v; initial v = 1;
  always @* v = |(a & ~a);
  always_ff @(posedge clk) o <= v;
  assign o2 = v;
endmodule
```
```
12 bit: VERILATOR HA DUE RISPOSTE ... NOTE a variable with a value from an `initial` and another one from logic that never changes
13 bit: DUE RISPOSTE SENZA AVVISO: output o2: ours 0x0, Verilator 0x1 / register t.o: ours 0x0, Verilator 0x1 (900 in all)
o2:  customer 0 0 0 0 | -O0 0 0 0 0 | -O3 0 0 0 0 | --public-flat-rw 1 1 1 1
```
Il nostro valore è quello giusto: `a & ~a` è 0 per ogni `a`. Sbaglia solo `--public-flat-rw`, per questo non è CRITICO. Stesso voto e stesso dubbio del rilievo F2 del lettore C nella quindicesima lettura.
- Uguale con 16 e 32 bit: `a & b & ~a`, `(a | ~a) == 0`, `v = a & ~a` su 16 bit (`findings/f3/variants.sv`: `t_v1`, `t_v2`, `t_v3`, `t_v9`). Altre 5 forme provate lì vanno bene.
- **Correzione (non provata):** `x & ~x` = 0 e `x | ~x` = tutti 1 in `graph.py`, anche dentro una catena di `&` o `|`; oppure provare `g.table` bit per bit, perché qui ogni bit dipende solo dal suo.

## F4. ALTO: fili che non cambiano mai, `-O0` dà un altro valore

`findings/f2div/t_i1.sv`:
```verilog
module t_i1(input clk, input signed [31:0] a, output logic signed [31:0] o);
 struct packed { logic signed [31:0] n, m; } y; assign y = {32'sh80000000, 32'hffffffff}; assign o = y.n / y.m; endmodule
```
```
DUE RISPOSTE SENZA AVVISO: output o: ours 0x80000000, Verilator 0x0 (300 in all)
customer 80000000 | -O0 0 | -O3 80000000 | --public-flat-rw 80000000
```
Il nostro valore è quello dello standard; manca l'avviso su `-O0`. Uguale per `t_i3.sv` (due pezzi di un vettore costante), `t_i5.sv` (il numero esce da un piccolo conto) e `t_pb.sv` (la struct, in un registro).
La stessa cosa con una lettura: `t_e1.sv`, `wire [79:0] x = '1; wire [7:0] y = 78; assign o = x[y+:8];`. Cliente, `-O3` e `--public-flat-rw` danno 03, `-O0` dà ff, nessun avviso. Se `x` è un ingresso l'avviso c'è (`t_e3` in `findings/f4/pe.sv`). Per lo standard i bit oltre la fine sono `x`, quindi lì nessun valore è quello giusto.
- **Causa.** `span` non sa quanto vale un pezzo che non parte dal bit 0, né un `~`: per `folded` i due numeri "non si sanno" e tace. Per la lettura, il grafo ha già fatto il conto e non resta niente su cui dare l'avviso.
- **Il dubbio.** Sono forme rare, e la prima si vede solo con `-O0`. Il voto è quello scritto nella pagina comune ("two answers of Verilator without a NOTE").
- **Correzione, provata per `t_i1`, `t_i3`, `t_pb`:** in `span`, un `SEL` di un valore noto è noto anche se non parte da 0. `t_i5` e `t_e1` restano senza avviso. Più sicuro: i valori di questi fili chiederli al nostro grafo, che li sa già.

## F5. MEDIO: cifre `x` nel confronto

`findings/h/last.sv`. Con `a[3:0] = 8`, `if (a[3:0] == X) o <= 1; else o <= 2;`:
```
t_2: 4'b1x0x scritto lì                  -> NOTE a comparison (== or !=) with a number that has digits x
t_1: localparam X = 4'b1x0x              -> 0 differenze, nessuna NOTE
t_6: {2'b1x, 2'b00}      t_5: > 4'b10xx  -> 0 differenze, nessuna NOTE
```
Per `t_1` i quattro Verilator danno `o` = 1 (e noi); per lo standard il confronto è `x`, si va nell'`else` e `o` vale 2, un valore certo. MEDIO perché è un errore di chi scrive, non codice comune. **Correzione:** cercare le cifre `x` in tutto il lato (`walk`), seguire i parametri, e guardare anche `<`, `<=`, `>`, `>=`.

## F6. BASSO: un avviso falso su quasi tutti gli array scritti in logica

`findings/h/so.sv`, `t_b2`: `logic m [2]; always_comb begin m[0] = a[0]; m[1] = a[1]; end`. NOTE "a variable that a process of logic reads before, in the text, it writes it: ... t_b2.m". Nessuno legge `m` lì dentro. Esce anche con un ciclo `for` (`t_b1`), con `m = '{default: 0}` prima (`t_b6`), con un latch (`t_b4`, `t_bf`) e con `s[i] = s[i-1] << 1` (`t_b9`).
Non scusa nessuna differenza, quindi è BASSO; ma è codice comunissimo, e un avviso che esce sempre non lo legge più nessuno.
- **Causa.** Per un array `runner.reads` contiene anche la scrittura di un solo elemento. **Correzione, provata:** per gli array usare `runner.taken`, come fa già l'avviso `wide`. Spariscono 5 dei 6 falsi (resta `t_b9`), i 3 veri di `findings/h/so2.sv` restano.

## F7. BASSO: il ciclo che toglie i valori sbagliati, un livello alla volta

`findings/f6/latch_1600.sv`: un latch, 1.600 `xor` in fila e un reset. Traduzione 13,0 s, con `67ec78e0` 2,1 s (400 porte: 1,1 contro 0,3). Il tempo cresce con il quadrato della profondità. `lanes_20_400.sv` (20 file da 400 porte): 19,3 s; con 10 file da 400 il codice di prima era lento uguale (11,2 s contro 9,3). BASSO perché una logica così profonda non è comune.
- **Correzione, provata:** togliere i valori uno alla volta seguendo l'ordine, e non tutti insieme a ogni giro: `latch_1600` 0,7 s, `lanes_20_400` 7,5 s.

## F8. BASSO: `specify`

`findings/sp/a.sv`: il blocco sta dentro `` `ifdef TIMING ``, che nessuno accende: l'avviso esce lo stesso. `findings/sp/b.sv`: la cella con lo `specify` è in `cell.vh`, preso con `` `include ``: nessun avviso. Causa: si legge il testo del file prima del preprocessore, e solo dei file dati a mano.

## F9. BASSO: il giudice conta come errore una risposta giusta

- `t_pc` in `findings/h/f.sv` (`always_comb begin y = -1; x = 32'sh80000000; end`, poi `o <= x / y`): cliente e `-O3` danno 80000000 come noi, l'avviso c'è, e il giudice dice "different". Uguale per `t_p1`, `t_p2`, `t_p4`, `t_p7`, `t_p9`, `t_pa`; di questi ho guardato il cliente solo per `t_pc`.
- `findings/f2div/t_p5.sv` (`wire z = x / y; o <= z`): l'avviso di `folded` c'è, ma fra le sue variabili non c'è `o`, e il giudice dice "senza avviso".

Non nasconde errori: ne segnala uno che non c'è.

## F10. BASSO: documenti

`LEGGIMI.md` dice "88 generatori (83 scritti dai revisori, 5 nostri)": in `fuzz.py`, `REVIEWERS` sono 93. `PIANO.md`, riga 258: "6.316 righe": i programmi di `front/` sono 7.180. Le righe della tabella della sezione 2 che ho ricontato (`netlist` 1.964, `standard` 226, le prove 1.978) sono giuste.

## Metodo (gstack `review`)

- Letti per intero `SKILL.md`, `sections/preamble.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `gate-integrity.md`, `second-look.md`, `specialists/cross-cutting.md`. La versione installata non ha una modalità "full review" e ha un solo specialista, `cross-cutting`: quella passata l'ho fatta io.
- **Fatto:** passo 1 (il diff, con la base data nella consegna), passo 3 (diff di `front/`, poi le parti del resto che tocca), le domande del `cross-cutting`, la parte "Gate Integrity" letta a mano.
- **Non fatto, come da consegna:** avvio, telemetria, registro, GitHub, commit, correzioni nel progetto, altri agenti. Non usati `gstack-gate-diff` e `gstack-review-precision`. Il secondo modello (Codex) non è stato lanciato: quella copertura manca.
- Pre-Landing Review: 10 issues. Danno che non si può annullare: nessuno trovato (il codice non tocca dati, permessi o soldi).
- **Gate edits:** in `known.tsv` 82 righe cambiano esito atteso, 736 sono nuove, nessuna tolta. 15 passano da tradotto a "fermato": le ho rifatte tutte con il codice di prima, si fermavano già. Quindi la frase di `CONSEGNA.md` ("nessuno passa da tradotto a fermato") regge su queste. Le 62 da "uguale" a "due risposte" non le ho rifatte. In `check.py`, `shared` ora scusa due modelli che leggono oltre la fine di un vettore e trovano due cose diverse: letto, non ho trovato un modo di nascondere un errore nostro.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circa 290 circuiti scritti a mano** e giudicati con `FRONT_PLAIN=all` (testi in `findings/h`, uno per file in `findings/x`): indici oltre la fine in scrittura (22 forme, avviso presente in tutte quelle che possono uscire), valori di partenza (23), ritardi e porte a tre stati (21), cifre `x` e `z` (circa 30), variabili di lavoro divise fra processi (10), interfacce, `bind` e `<=` in logica (10), operazioni su costanti (38), logica sempre uguale (32), 32 regole dello standard su segni e larghezze con il valore calcolato a mano (`findings/h/std.sv`: tutte giuste). Una ventina Verilator li rifiuta. A parte F2, F3, F4 e F9: nessun diverso, nessun senza avviso, nessun guasto.
- **1.770 circuiti a caso**, tutti con `FRONT_PLAIN=all`: `p_start` 180, `p_same` 180, `p_ring` 180, `p_mid` 120, `p_odd`, `p_soc` e `p_begin` 60 l'uno; `init`, `rare`, `corners`, `order`, `p_div`, `p_mem`, `va`, `xb`, `c_gt3`, `b_gt` 50 l'uno; più due generatori nuovi, `tools/g_const.py` (330, fili costanti) e `tools/g_empty.py` (100, segnali di partenza con 5-8 fili). Nessun diverso, nessun senza avviso, nessun guasto. I "due risposte" e i "in parte" non li ho rifatti a mano.
- `past_end.py` con un seme mio (930000000, 12 moduli): 255 scritture, 92 possono andare oltre la fine, 0 senza avviso. Un modulo fa morire Verilator.
- Tempi: circa 20 famiglie mie. Crescono male solo quelle di F1 e F7.
- F2, F3 e F4 c'erano già con `67ec78e0`: rifatti con il codice di prima.

NON verificato:
- I casi noti, `scale.py` intero, `mutants.py`, `by_hand.py`, `guarded.py`: non lanciati. Le correzioni di prova non sono passate dai casi noti; a caso ho rifatto solo 36 circuiti (`p_start`, `p_div`, `mix`).
- Le corse su GitHub e i numeri di `CONSEGNA.md` che vengono da lì.
- Il codice non letto riga per riga: gran parte di `moment.py`, `schedule.py`, `early.py`, `cxx.py`, `bench.py`, e in `netlist.py` quasi tutto fra 500 e 1.370 e dopo 1.560.
- Non c'è un secondo simulatore: dove scrivo "per lo standard" è un conto a mano dal testo della regola.
- Chip interi e file di ChiBench: mai aperti.
