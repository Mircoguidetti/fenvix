> **Quindicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `67ec78e0`. I rilievi alti sono corretti dopo questa lettura; gli altri sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass15/reviewer_a/`.

NON PULITO: 0 CRITICO, 4 ALTO, 1 MEDIO, 1 BASSO

Revisore A, quindicesima lettura del giro 12. Codice letto: `67ec78e0` (prima il diff `c20d7f0d..HEAD`, poi parti del resto). Tutto è in `/tmp/rev_g15_a`. Nessun valore sbagliato del traduttore trovato. Tre dei quattro ALTO stanno nelle correzioni della quattordicesima lettura.

| N. | Voto | Cosa succede | Dove (`front/`) | Nato con l'ultima modifica |
|---|---|---|---|---|
| F1 | ALTO | **Guasto** su codice comune: una variabile di lavoro (`reg tmp`) usata da due `always @*`. Prima passava | `netlist.py:294-303` (`reopened`) | **sì** |
| F2 | ALTO | Tempo della prima valutazione: reset o clock dietro logica profonda senza una porta che li forza. 40 registri e 800 porte: 53 s di traduzione, giudizio oltre 118 s | `netlist.py:1464` (`known`) e il giro lento sotto | no: chiuso a metà per la terza volta |
| F3 | ALTO | L'avviso nuovo sui latch dice "solo con `-O0`", ma in certi casi è il Verilator **del cliente** (anche `-O3` e `--public-flat-rw`) a dare un altro valore: il giudice dice `unwarned` | `netlist.py:222` | **sì** (l'avviso; la differenza c'era già) |
| F4 | ALTO | Un ritardo in un `initial` scritto con `<=` (`rst_n <= #10 1`) non ha la NOTA nuova: il reset sparisce in silenzio | `standard.py:25` (`silent`) | **sì** (avviso chiuso a metà) |
| F5 | MEDIO | Scrittura oltre la fine senza NOTA quando i bit che restano dell'indice sono costanti: `m[{q, 1'b0}]` con 2 posti, `m[(BASE % 4) << 2]` | `standard.py:139` (`fitting`) | in parte |
| F6 | BASSO | `CONSEGNA.md`, causa 60: "Con le opzioni di un cliente era giusto" non è sempre vero (F3). Righe vecchie nella tabella del piano | documenti | sì |

Correzioni di prova: `findings/proposed_fixes.diff`, provate solo sui circuiti detti qui, **non** sui casi noti. Per rifare: `. tools/env.sh`; `bash tools/run.sh FILE...` giudica con `FRONT_PLAIN=all`.

## F1. ALTO: il traduttore muore su una variabile di lavoro divisa fra due processi

`findings/k/q1.sv`:
```verilog
module t(input [7:0] a, b, input [2:0] c, output reg [7:0] y, z);
reg [7:0] tmp;
always @* begin y = b; if (c[0]) begin tmp = a + 1; y = tmp; end end
always @* begin z = a; if (c[1]) begin tmp = b - 1; z = tmp; end end
endmodule
```
`bash tools/run.sh findings/k/q1.sv`:
```
oggi:      GUASTO: Stop('t.tmp: bits 0 to 7 are driven by 2 processes') cuts:777 < definition:811 < reopened:300
c20d7f0d:  0 differenze (0 registers, 0 memories, 7 operations, 100% of the bits moved)
```
- **Il valore giusto** è quello di prima: ogni processo scrive `tmp` e lo rilegge subito, il risultato è uno solo, e il codice di prima era uguale a Verilator.
- Muoiono allo stesso modo `k/q2.sv`, `k/j3.sv` (un `always_comb` e un latch) e `m/t4.sv` (due `case` che usano lo stesso `t`). Nei circuiti a caso: 2 su 60 di `c_gt3` (semi 801700011 e 801700044, task che si richiamano).
- **Causa.** `tmp` è scritta sotto un `if`, quindi sta in `self.latches`. `reopened` toglie solo quelle di `private()`, che riconosce variabili di funzione e di blocco, non quelle del modulo. Poi chiama `definition`, che si ferma se i processi sono due. La fermata esce da `notes()`, dove nessuno la prende.
- **Correzione, provata:** in `reopened`, `try` intorno a `definition`, e su `Stop` o `Loop` si passa alla variabile dopo. Con questa `q1`, `q2`, `j3` e i due di `c_gt3` tornano a "0 differenze". Mettere `q1` fra i casi noti.

## F2. ALTO: la prima valutazione, terza volta

`findings/t/rst_plain_40.sv`: 800 fili di logica e 40 volte `wire r0 = w799; always_ff @(posedge clk or posedge r0) if (r0) o[0]<=0; else o[0]<=d[0];`. È la famiglia "resets behind logic" di `scale.py` senza il pezzo `~a[0] |`. Le altre: `clk_logic` (clock fatto dalla logica), `clk_xor` (`clk ^ w`), `clk_mux` (`w ? clk : ~clk`).

Secondi di processore della sola traduzione (`python3 -I tools/tm.py CARTELLA FILE`; macchina divisa con altri):

| Circuito | `2f3b5b1d` | oggi | con la correzione di prova |
|---|---|---|---|
| `rst_plain_20` (20 reset, 400 porte) | 0,7 | 10,2 | 0,3 |
| `rst_plain_40` (40, 800) | 2,6 | **53,2** | 0,5 |
| `clk_xor_20` | 1,2 | 12,0 | 0,3 |
| `clk_xor_40` | 5,4 | **oltre 100, interrotto** | 0,8 |
| `clk_logic_20` | 0,5 | 9,5 | 0,2 |
| `clk_mux_20` | 0,9 | 13,8 | 6,9 |
| `rst_init_20` (come il primo, con `logic [63:0] s0 = 64'hdead...`) | 0,8 | 11,7 | **11,7** |

Con 80 reset la traduzione supera 90 s. Giudizio intero di `rst_plain_40`: oltre 118 s (l'ho interrotto lì), 15 s con la correzione, "0 differenze".
- **Causa 1.** `known` calcola i fili con `reversed(order)`. `order` è l'ordine in cui li ha trovati, e al rovescio non sempre mette un filo dopo quelli di cui è fatto. Allora trova `None` ("non si sa"), quel `None` passa a tutti quelli dopo, e si torna al giro lento che la scorciatoia doveva evitare. Se una porta forza il valore non si vede: sono proprio le quattro famiglie di `scale.py`.
- **Correzione della causa 1, provata:** mettere i fili in ordine (visita in profondità, prima i pezzi e poi il filo).
- **Causa 2, non corretta.** Se i registri hanno un valore iniziale diverso da 0 il valore a riposo non si sa davvero, e il giro lento prova fino a 81 fili uno alla volta, rifacendo ogni volta tutta la logica. La scorciatoia non può bastare: va reso più economico il giro (per esempio, rifare solo la logica dopo il filo cambiato, o fermarsi con l'avviso prudente dopo un tetto di lavoro).
- In `scale.py`: aggiungere `r = w` e lo stesso con `s0` inizializzato.

## F3. ALTO: l'avviso sui latch dà la colpa al Verilator sbagliato

`findings/r/r4.sv` (ridotto dal seme 800000235 di `p_ring`):
```verilog
module t(input clk, e, f, a, d, output logic y, output ol0, ol1);
 logic l0, l1, en0, en1;
 always @* begin
  y = 1'b1; en0 = 1'b0; en1 = d;
  if (a) en0 = d;
  case ({e, f}) 0: y = l1; 1: en0 = 1'b0; default: begin en0 = 1'b0; y = l1; end endcase
 end
 always_latch if (en0) l0 = d;
 always_latch if (en1) l1 = l0;
 assign ol0 = l0, ol1 = l1;
endmodule
```
`tools/run.sh` dice `DUE RISPOSTE SENZA AVVISO: ... output ol0: ours 0x1, Verilator 0x0`. `tools/cmp4.py` (stessi ingressi, senza il nostro banco), quando `d` scende da 1 a 0 con `a=1, e=f=0`, valori `y ol0 ol1`:
```
customer 0 0 0 | -O3 0 0 0 | --public-flat-rw 0 0 0 | -O0 1 1 1 | --public-flat-rw -O0 1 1 1      noi: ol0 = 1, ol1 = 1
```
- **Quale è giusto.** Il dato e la chiusura del latch cambiano nello stesso istante, quindi per lo standard vanno bene tutti e due: il nostro valore non è sbagliato (è quello con il latch già chiuso). Sbagliato è l'avviso: dice "with -O0 ... the latch may be looked at once more", mentre qui `-O0` è d'accordo con noi ed è il cliente ad avere l'altro valore. Chi legge pensa di non essere toccato.
- **Quanto capita:** 1 su 250 con `FRONT_PLAIN=all` (semi 800000000-249) e 4 su 500 senza (803000159, 163, 415, 459). La corsa già scritta in `corsa.txt` ne fa 3.000: a questo ritmo ne escono circa 12-24, quindi non può essere a zero. Con il codice `c20d7f0d` la stessa differenza era già senza avviso.
- **Correzione, provata:** nessun modello legato a questo avviso (vale per tutti), e un testo che non dica "with -O0". Con questa `r4`, 800000235, 803000159 e 803000163 danno "due risposte" con l'avviso.

## F4. ALTO: il ritardo in un `initial` con `<=`

`findings/a/d1.sv`:
```verilog
reg rst_n; initial begin rst_n <= 0; rst_n <= #10 1; end
always @(posedge clk) if (!rst_n) q <= 8'haa; else q <= d;
```
Il giudice: `0 differenze (1 registers, 0 memories, 0 operations...)`, **nessuna NOTE**. `bash tools/timing.sh findings/a/d1.sv t 'printf("q=%x | ",t->q)'`:
```
--no-timing:    q=10 | q=11 | q=12 | q=13      <- noi: il reset non c'è mai
--timing:       q=aa | q=11 | q=12 | q=13      (uguale con --timing -O0)
```
- Per lo standard `rst_n` vale 0 per 10 unità di tempo, quindi il primo fronte trova il reset. Lo stesso circuito con `=` (`rst = 0; rst = #3 1`, `c/m5.sv`) la NOTA ce l'ha.
- **Causa.** `silent` tace per ogni `<=` con un ritardo quando tutto parte dallo stesso clock. Ma il motivo ("nessuno se ne accorge") vale solo per i `<=` dentro un processo con clock.
- **Correzione, provata:** tacere solo per gli `ASSIGNDLY` dentro un `ALWAYS` che parte da un fronte. `d1` ha la NOTA; `d3` (`q <= #1 d` normale) continua a non averla.
- **Il dubbio, detto chiaro:** come nella quattordicesima lettura (F1 del lettore B), `--timing` non è fra le versioni di Verilator elencate nella pagina comune. Ho tenuto lo stesso voto di allora; chi non conta `--timing` può leggerlo MEDIO.

## F5. MEDIO: indice oltre la fine, i bit che restano sono costanti

`findings/b/z3.sv`: `logic [7:0] m[2]; always_ff @(posedge clk) m[{q[1:0], 1'b0}] <= d;`. Con `q[1:0]` diverso da 0 l'indice vale 2, 4 o 6: per lo standard non si scrive niente. Verilator (normale e `-O0`, `tools/land.sh`) scrive `m[0]` per ogni `q`. Noi come lui, `0 differenze`, nessuna NOTA. Uguale per `z6.sv` (`m[{q[1:0], 2'b01}]` con 4 posti) e `z4.sv` (`m[(BASE % 4) << 2]`, vale 8 su 8 posti).
- **Come l'ho misurato:** `tools/idx.py` scrive posizioni a caso e chiede a Verilator, con un conto a parte, quali possono andare oltre la fine. Su 1.535 scritture, 588 possono andare oltre e a 51 manca la NOTA. In 124 casi la NOTA c'è ma non serviva (prudente).
- **Causa.** Se nell'albero finale l'indice è una costante, `fitting` guarda solo le posizioni di cui `span` sa il valore esatto. Se `span` dà un intervallo, la scrittura si perde in silenzio.
- **Correzione, provata su `z1`-`z6`:** se l'indice è costante ma l'intervallo non lo è, e va oltre, dare la NOTA. Rifacendo le stesse scritture a caso con la correzione (corsa interrotta dopo una parte dei moduli) restano solo quelle con una costante convertita, `m[4'(7)]` con 2 posti: lì `cut` (riga 123) accetta solo una costante scritta senza conversione.
- MEDIO come il rilievo uguale della quattordicesima lettura: il valore è quello di Verilator e la forma è un errore di chi scrive.

## F6. BASSO: documenti

- `CONSEGNA.md`, causa 60: "Con le opzioni di un cliente era giusto" e "tutti con l'avviso": non sempre (F3).
- `PIANO.md`, sezione 2: `netlist.py` 1.888 righe (sono 1.900); "le prove" 1.779 (sono 1.892).

## Metodo (gstack `review`)

- Letti `review/SKILL.md`, `sections/preamble.md`, `sections/review-army.md`, `gate-integrity.md`, `second-look.md` e `specialists/cross-cutting.md`; di `sections/edge-case-audit.md` tutto meno la fine (salvataggio del risultato, che non andava fatto). **La versione installata non ha una modalità "full review" e in `specialists/` c'è un solo file, `cross-cutting.md`**: ho fatto quella passata da solo, come da consegna.
- Non fatti, come da consegna: avvio della skill, telemetria, registro, GitHub, correzioni nel progetto, altri agenti. Il secondo modello esterno (Codex) non è stato usato.
- Pre-Landing Review: 6 issues. Domande della passata: la modifica non tocca dati, permessi o soldi e non pubblica niente.
- **Gate edits:** (1) `known.tsv` cambia l'esito atteso di alcuni circuiti da "uguale" a "due risposte". Ne ho rifatti 4 (`sp1`, `e2`, `r2_p1`, `sa2`): hanno davvero due risposte, con l'avviso giusto. (2) `scale.py`: `LEAST` da 3 a 5 secondi, cioè una soglia allargata; il motivo non è scritto in `CONSEGNA.md` né in `LEGGIMI.md`. Non nasconde F2, che `scale.py` non prova.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- **Circuiti a caso: 1.410**, tutti con i semi 800-829 milioni. `p_ring` 250 con `FRONT_PLAIN=all` (1 senza avviso) e 500 senza (4 senza avviso); 60 l'uno, con `FRONT_PLAIN=all`, di `p_begin`, `p_mid`, `p_mem`, `p_div`, `mix`, `rare`, `corners`, `c_gt3` (2 guasti: F1), `w_fx`, `order`, `chain`. A parte F1 e F3: nessun diverso, nessun senza avviso, nessun guasto. I 52 "in parte" di `c_gt3` non li ho guardati uno per uno.
- **Circa 105 circuiti scritti a mano** e giudicati (`findings/a`, `b`, `c`, `e`, `g`, `h`, `k`, `m`, `r`): indici, ritardi, latch, porte di clock, reset, liste di segnali incomplete, array, struct, task. Altri 45 circa solo per le NOTE.
- **Indici: 1.535 scritture** in circa 64 moduli a caso (`tools/idx.py`), con la risposta data da un conto a parte.
- Tempi: circa 40 famiglie che `scale.py` non ha. Crescono male solo quelle di F2 e una già scritta fra i limiti (un vettore di 2.048 bit scritto a pezzi in posizione variabile da un processo solo: 20,8 s).

NON verificato:
- I casi noti, `scale.py` intero, `mutants.py`, `by_hand.py`, `guarded.py`: non lanciati. Le correzioni di prova non sono passate dai casi noti.
- Il codice non letto riga per riga: gran parte di `moment.py`, `schedule.py`, `early.py`, `bench.py`, di `cxx.py` la seconda metà, e in `netlist.py` le parti fra 760 e 1.400 e dopo 1.500.
- `findings/c/m2.sv` (un impulso fatto con `always @* late <= #1 r`): non ha la NOTA, ma con `--timing` non ho avuto un risultato entro il tempo, quindi non lo conto.
- Chip interi e file di ChiBench: mai aperti. Nessun secondo simulatore: i valori con i ritardi vengono da Verilator `--timing`.
