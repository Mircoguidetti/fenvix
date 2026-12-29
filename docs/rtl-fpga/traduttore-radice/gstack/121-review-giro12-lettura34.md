> **Trentaquattresima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `44b76386`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 248-260).

NON PULITO — CRITICO 0, ALTO 2, MEDIO 1, BASSO 1, AVVISO 2

Lettore A. Ramo al commit `44b76386`, diff letto: `e4496ac3..HEAD` di `lab/rtl-fpga/traduttore-radice`, poi tutto il traduttore.
Nessun valore sbagliato del traduttore trovato: dove il suo valore è diverso da quello di Verilator, Icarus (quando sa leggere il circuito) dà il valore del traduttore. I problemi sono avvisi che mancano e un falso allarme del giudice.

| n. | voto | cosa | dove | nato quando |
|---|---|---|---|---|
| 1 | **ALTO** | Due risposte di Verilator senza avviso: latch che legge un registro scritto con `=` e chiuso da uno scritto con `<=`, quando uno dei due è l'elemento di una memoria | `netlist.py:770` (`lets_through`) | nella correzione 244 (questo diff), che copre solo i registri semplici |
| 2 | **ALTO** | Due risposte di Verilator senza l'avviso giusto: scrittura a un posto fisso che esce in parte dalla fine di un elemento di memoria (`m[a][3 +: 2] <= ...` con elementi di 4 bit) | `execute.py:742-744` | vecchio (c'è anche prima del diff) |
| 3 | **MEDIO** | Il giudice dice DIFFERENZA su circuiti giusti: latch in un array con qualche bit che nessuno scrive | `bench.py:793` (valori del solver) | **in questo diff**: la versione prima dà "0 differenze" |
| 4 | **BASSO** | Il testo dei limiti dice "0 limits all tried" e "6001 limits all tried and others NOT TRIED" | `solver.py`, `said` | in questo diff |
| 5 | AVVISO | Avviso "indice più largo" perso su indici con il segno o tagliati in vettori `[0:15]`, `[-8:7]`, `[7:-8]` | `standard.py:2210` (`within_turns`) | **in questo diff** |
| 6 | AVVISO | Lo stesso avviso manca con `3'(m)`, `$signed(a[2:0])`, `signed'(3'(i))` come indice | `standard.py`, `fitting` | vecchio |

Tutti i comandi si danno da `lab/rtl-fpga/traduttore-radice/front`, dopo `source /tmp/rev_g34_a/env.sh`. I circuiti sono in `/tmp/rev_g34_a/findings/`.

## 1. ALTO — latch che lascia passare il valore: l'avviso guarda i registri e non le memorie
Circuito `c15/B3.sv`, un clock solo:
```
module t(input clk, input [1:0] a, input [5:0] d, input e, output [5:0] q, output k);
 reg [5:0] m [0:3]; always @(posedge clk) m[a] = d;
 reg en = 0; always @(posedge clk) en <= ~en;
 reg [5:0] l; always @* if (en) l = m[a]; assign q = l; wire [1:0] z; assign z[1] = l[0] ^ z[0]; assign z[0] = m[a][0] & e; assign k = z[1];
endmodule
```
Comando: `python3 -I check.py /tmp/rev_g34_a/findings/c15/B3.sv t -`
Uscita: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 2: output q: ours 0x2, Verilator 0x0 / DIFFERENZA tick 4: output k: ours 0x0, Verilator 0x1 (148 in all)`

- Controllo: `c15/B4.sv` è lo stesso circuito con un registro semplice al posto della memoria: "VERILATOR HA DUE RISPOSTE" con l'avviso.
- Verilator lanciato a mano con d = 3, 5, 9, 17, 33, 7: normale, `-O3` e `-fno-dfg` danno q = 3, 3, 9, 9, 33, 33; `-O0`, `--public-flat-rw` e Icarus danno 3, 5, 9, 17, 33, 7. Il nostro valore è quello di Icarus. Il Verilator del cliente ne dà un altro e nessuno glielo dice.
- Altri casi: `c15/B1`, `B2` (due clock), `B5` (è il registro che chiude, `en[a]`, a stare nell'array), `c14/A3`, `c13/xw2`, `xw3`, `zw2`, `c22/N1` (memoria di struct), `c22/N3`, `c22/N4` (un sommatore con il riporto).
- Causa, riga 770: `states = lambda nodes: {... if g.nodes[i][0] == "state"}`. I nodi `"memr"` (lettura di memoria) non contano.
- Correzione provata in una copia: `in ("state", "memr")`. B1, B2, B3 e B5 hanno l'avviso.
- Stessa causa, senza due risposte: `c11/lm1`, `lm2`, `lm7`. Tutti i Verilator e noi uguali, Icarus diverso, nessun avviso (lm1, tick 10: Icarus 88, noi 0). Non li conto a parte.

## 2. ALTO — scrittura a un posto fisso oltre la fine di un elemento di memoria
Circuito `c23/P7.sv` (una parola di 7 bit scritta a pezzi di 3) e il minimo `c23/P1.sv`:
```
module t(input clk, input e, input [7:0] d, output [31:0] o);
 reg [3:0] m [0:3]; always @(posedge clk) m[d[6:5]][3 +: 2] <= {e, d[0]}; assign o = m[d[6:5]];
endmodule
```
Comando: `python3 -I check.py /tmp/rev_g34_a/findings/c23/P1.sv t -`
Uscita: `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 5: output o: ours 0x0, Verilator 0x10 (150 in all; NOTE a write at a number on some bits of a vector that are not all inside of it ...; 211 times Verilator had left bits past the width of a register)`

- Verilator lascia un 1 nel quinto bit di un elemento di 4 bit. Il nostro valore è quello di Icarus (`other_simulator.py`: same). `P5` lo fa vedere in un confronto (`== 4'd8`: noi 1, Verilator 0).
- Controllo: `P2` è uguale con un registro semplice: ha anche l'avviso "bits that may be written past the end of a vector", e il risultato è "VERILATOR HA DUE RISPOSTE". `P3` è la stessa memoria con il posto variabile: ha l'avviso.
- **Attenuante, da pesare:** sulla riga giusta un altro avviso c'è, ma dice che Verilator e questo circuito fanno la stessa cosa, e qui non è vero. Ho dato ALTO perché il giudice del progetto dà `unwarned`, che conta come prova fallita.
- Anche con una memoria a due dimensioni (`c27/R4`) e con un campo di struct (`c27/R6`).
- Altri casi, da circuiti noti con il registro messo in memoria: `/tmp/rev_g34_a/tmp/mz/1_115`, `1_123`, `1_144`, `1_145`, `7_82`, `7_92`.
- Causa: `execute.py:742`, `if at is not None and g.value(at) is None:`. Il controllo della riga 744 si fa solo se il posto è variabile. Per i vettori semplici (riga 716) si fa sempre.
- Correzione provata in una copia: lo stesso `strange(...)` anche nel ramo del posto fisso, quando `position + g.width(value) > s.width`. P1, P5 e P7 passano a "VERILATOR HA DUE RISPOSTE".

## 3. MEDIO — il giudice dà DIFFERENZA su un circuito giusto (nato con il solver)
Circuito `c26/Y1.sv`:
```
module t(input clk, input e, input [1:0] a, input [2:0] b, output [3:0] w);
  reg [3:0] m [0:3]; always_latch if (e) m[a][2:0] = b; assign w = m[a];
endmodule
```
Comando: `python3 -I check.py /tmp/rev_g34_a/findings/c26/Y1.sv t -`
Uscita: `DIFFERENZA tick 1: register t.m[2]: ours 0x7, Verilator 0xf / ...`. La versione prima del diff dà `0 differenze`.

- Non è un errore del traduttore: Icarus è uguale a noi, e nel C++ di Verilator (letto su un caso uguale) il bit che nessuno scrive parte da 0 e resta 0.
- Il seme 13 è quello nuovo del solver. È l'unico che trova differenze (64); i semi 3, 5 e 7 danno 0. Il solver mette nello stato di Verilator un 1 in un bit che nessuno scrive: uno stato che non può esistere.
- Succede anche con `initial` e senza nessun avviso (`c25/X1`), con un campo di struct mai scritto (`c26/Y4`), con `reg [3:0][3:0] m` (`c26/Y6`), con indice fisso (`c26/Y2`). Non succede con un latch solo (`Y3`), con le memorie con clock (`c24/U3`), con i latch scritti interi (`c24/U5`).
- Causa: `bench.py:793`, `if where[0] in new and where not in held: new[...] = value`. Non toglie i bit che nessun processo scrive.
- Correzione provata in una copia: tenere il valore vecchio nei bit che non stanno in `p.runner.writes`. U6, X1, Y1, Y2, Y4 e Y6 tornano a "0 differenze", con i limiti contati.

## 4. BASSO — testo dei limiti
`c21/K12.sv` dà "0 limits all tried" (non ce n'era nessuno da provare). `aes.sv` dà "6001 limits all tried and others NOT TRIED": le due metà si contraddicono. Solo il testo.

## 5. AVVISO — avviso perso con `within_turns` (nuovo)
`c16/S2.sv`: `module t(input clk, input [2:0] n, input d, output logic [-8:7] q); always_ff @(posedge clk) q[~n] <= d; endmodule`
`check.py`: `0 differenze`, nessun avviso (prima del diff c'era). `other_simulator.py`: `DIFF q at tick 2: Icarus 1, ours 100`. L'indice è valido e si scrive un altro bit.

- Anche `logic [7:-8] z; z[n] = d` con `n` di 3 bit con il segno (`c19/E5`: Icarus 10, noi 1000), e `c16/S1`, `S3`, `S4`, `S7`, `S8`, `S9`, `c19/E8`, `E9`.
- Tabelle: 32 righe senza avviso su 1.920 (le prime 23 riprovate sulla versione prima: tutte con l'avviso) e 45 su 1.632, di cui 29 avevano l'avviso prima.
- Tutti i Verilator, anche `-O0`, danno il nostro valore: per questo è AVVISO.
- Cause: la prima regola non guarda il segno dell'indice, né il taglio `4'(...)`, e accetta `(away + 1) * scale <= many` dove serve `==`; la seconda guarda la variabile con il segno sotto un `EXTEND` che il segno l'ha già perso; `many` è la potenza di 2 dei bit dell'indice, non la misura del vettore. Senza `within_turns` gli avvisi di S1-S10 tornano tutti. La correzione con `==` non l'ho provata.

## 6. AVVISO — stesso avviso, forme mai coperte (vecchio)
`c19/E1.sv`: `logic [7:-8] z; z[3'(m)] = d` con `m` con il segno: Icarus 80, noi 8000 (tick 8). Anche `c19/E2`, `E3`. In tutto 16 righe su 1.632, senza avviso anche prima del diff.

## Non sono rilievi (guardati e scartati)
- `/tmp/rev_g34_a/tmp/mz/1_24.sv`: "DIFFERENZA" e 212 s. Con `guarded.py` è `same`: è Verilator che scrive sopra altre sue variabili, e l'avviso c'è. Il tempo è nel rapporto del giudice (`changing`) su un circuito fatto a caso, non su codice normale.
- `fir.sv` (32 prese): 2 limiti su 6 NOT TRIED. È dichiarato nel risultato.

## Cosa ho verificato
- **Circuiti scritti da me:** 286 (`findings/`), quasi tutti con `FRONT_PLAIN=all`. Ci sono moduli normali (fifo, uart, cpu, aes, xbar, cache, memorie grandi, SVA, latch, due clock) e forme al bordo.
- **Tabelle:** 112 + 1.920 + 1.632 + 37 righe, ognuna una forma con il valore giusto accanto. A parte gli avvisi persi dei punti 5 e 6, nessun problema nuovo.
- **Circuiti a caso del mio generatore:** circa 435 di un tipo e circa 230 di un altro. Nessun valore diverso, 1 fermata (divisione 0/0). Questi Icarus non li sa leggere: il confronto è solo con Verilator.
- **Circuiti noti con un registro messo in memoria:** 300 con il traduttore com'è. Hanno trovato i punti 2 e 3 (4 `different`, 7 `unwarned`: ricadono tutti nei punti 1, 2 e 3, più il caso di `guarded.py`: con le correzioni spariscono).
- **Gli stessi, con le tre correzioni provate nella copia:** 250 da circuiti "same" e 250 da circuiti "two answers": nessun `different` e nessun `unwarned`. Quindi le correzioni bastano per questa classe.
- **Giudice:** `unseen.py` su 12 circuiti: 128 errori messi apposta e visti, 18 che lasciano il circuito uguale, 0 non visti. Una mia prova dello stesso tipo su altri circuiti: nessun errore vero sfuggito.

## Cosa NON ho verificato
- La lista intera dei casi noti e le prove lunghe del progetto (era vietato), e i file ChiBench dal posto 4.000 (non aperti).
- Se le tre correzioni provate aggiungono avvisi di troppo su codice normale: non misurato.
- Una correzione completa di `within_turns`: ho solo provato a spegnerla.
- `-O0` sugli avvisi persi: controllato su 32 forme, non su tutte le righe delle tabelle.

## Skill gstack `review`
- Fatta a mano, in sola lettura: diff (passo 1), revisione completa con tutte le liste degli specialisti (passo 3), controllo incrociato (passo 4).
- Saltati: avvio e telemetria, registro di gstack, passi su PR e GitHub, voce esterna (la fanno gli altri lettori), correzioni (sola lettura), domande a una persona.
- Il repo non è stato modificato: le correzioni di prova stanno in `/tmp/rev_g34_a/tmp/fx`.
