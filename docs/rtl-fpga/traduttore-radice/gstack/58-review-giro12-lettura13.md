> **Tredicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `4b25143b`. I rilievi alti e medi sono corretti dopo questa lettura; i bassi sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass13/`.

NON PULITO: 0 CRITICO, 4 ALTO, 0 MEDIO, 3 BASSO

Revisore A, tredicesima lettura del giro 12. Codice letto: HEAD `4b25143b`; ultimo cambiamento `git diff 2f3b5b1d..HEAD -- front`; poi tutto il traduttore. Metodo: skill gstack `review`, "full review", `--all-specialists`, fatta da me solo.

| N. | Voto | Cosa succede | Dove | Nato con l'ultimo cambiamento |
|---|---|---|---|---|
| F1 | ALTO | Il traduttore si rompe (`GUASTO`) su un circuito che prima passava: un processo che parte da un segnale sempre attivo e un `initial` che legge un filo costante | `front/netlist.py` 303, `lost_starts()` | **sì** |
| F2 | ALTO | Un `initial` che legge un filo costante calcolato (`wire [7:0] k = {lo, 4'h1}; initial r = k;`): due risposte di Verilator (`-O0` dà 0), nessuna NOTA | `front/netlist.py`, `start()` e `all_remarks()`: nessuno lo guarda | no |
| F3 | ALTO | Tempo degli avvisi, quadrato con il numero dei moduli: 4.000 copie di un registro, da 0,7 a 94 s | `front/netlist.py` 242 (`pulses`) e 206 (`before`) | **sì** |
| F4 | ALTO | Tempo della traduzione, dove i clock passano da porte di clock dietro a molta logica: 128 registri con la loro porta e un sommatore a 64 bit, 434 s | `front/netlist.py` 1342-1368, `beginnings()` | **sì** |
| F5 | BASSO | NOTA falsa: "processes that start before the first clock edge with -O0" su `wire t = 1; always @(posedge t)`, dove con `-O0` il processo non parte | `front/netlist.py` `lost_starts()` | **sì** |
| F6 | BASSO | Due fermate non scritte nella sezione 3 del piano: un `initial` che legge una porta legata a una costante, e una costante assegnata due volte uguale | `front/netlist.py` 499 e 542 | la seconda sì |
| F7 | BASSO | Numeri vecchi nel piano: "4.000 istanze di un registro 32 s", "6.316 righe" | `PIANO.md` riga 49 e sezione 6 | sì |

Nessun valore sbagliato in silenzio trovato.

Programmi: `tools/run.sh ELENCO.txt` (giudica un gruppo; `P=all` di serie, `P=1` giudice normale, `OLD=1` codice prima dell'ultimo cambiamento, `OLD=fix` mia copia con le correzioni di prova); `tools/tm.py` (tempi); `tools/vers.sh` (solo Verilator, cinque gruppi di opzioni). Correzioni di prova: `findings/proposed_fixes.diff`.

## F1. ALTO: il traduttore si rompe

```
module mm2(input clk, input [7:0] a, output logic [7:0] y); localparam BASE = 0; wire has = BASE != 0;
 wire [7:0] first = has ? 8'h80 : 8'h10; logic [7:0] pc; initial pc = first;
 wire scan = 1; logic [7:0] s; always @(posedge clk or posedge scan) if (scan) s <= 1; else s <= a;
 always @(posedge clk) begin pc <= pc + a; y <= pc + s; end endmodule
```
- `P=1 tools/run.sh tools/g13.txt` (giudice normale) -> `GUASTO: Stop('mm2.pc: an `initial` that reads mm2.first, which is not a register') go:499 < settle:506 < start:517`. Con `P=all` lo stesso.
- Codice di prima (`OLD=1 P=1`): `ll1`, `ll2`, `ll4` danno `0 differenze`; `mm2` con `all` dà "due risposte senza avviso" (è F2), ma si traduce.
- Altre forme in `findings/g12/`: `ll1` (filo costante), `ll2` (`if (dbg)` con `dbg` sempre 0), `ll4` (un numero con la virgola dentro un `if` spento).
- **Causa.** `lost_starts()` costruisce un secondo `Netlist` sull'albero di `-O0`. Lì le costanti non sono ancora risolte, e il costruttore può fermarsi con `Stop`. Il `try` copre solo la riga dopo (`other.attempt(...)`). Lo `Stop` esce da `notes()`, quando la traduzione è già fatta e giusta.
- **Perché ALTO.** È una rottura su codice legale che prima passava. Rompe anche chi traduce e chiede gli avvisi, non solo il giudice.
- **Correzione, provata.** Mettere il costruttore dentro il `try`; se si ferma, dare l'avviso per tutti i processi spariti. `ll1`, `ll2`, `ll4`, `mm2` tornano a tradursi, con la NOTA. In `ll1` e `mm2` però quella NOTA scusa anche la differenza di F2: vanno corrette insieme.

## F2. ALTO: un `initial` che legge un filo costante

```
module nn5(input clk, input [7:0] a, output logic [7:0] y); wire v = 1; wire w = v; wire u = w;
 logic [7:0] pc; initial pc = {8{u}}; always @(posedge clk) pc <= pc - 1; assign y = pc; endmodule
```
- `tools/run.sh tools/g14.txt` -> `DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 0: output y: ours 0xff, Verilator 0x0 (300 in all)`.
- Solo Verilator (`tools/vers.sh findings/g14/nn5.sv nn5 tools/nn1.cpp`): di serie, `-O3` e `--public-flat-rw` `y=255 254 253 252`; `-O0` `y=0 255 254 253`. Uguale per `nn1` e `nn4`, provati con tutte e cinque le opzioni: solo `-O0` è diverso.
- Altre forme, tutte senza avviso: `nn1`, `nn4`, `nn6` (il filo decide i giri di un ciclo che riempie una memoria), `ss2` (indice di una tabella), `ss4` (`{lo, 4'h1}`), `mm3`, `oo7` (`initial assert`), `oo8` (`logic r = k;`), `oo9` (`<=`), `oo10` (funzione). Con il codice di prima `mm3` fa lo stesso.
- Non succede con una costante scritta direttamente (`wire [7:0] k = 8'd7`, `P + 1`): `kk3`, `nn3`, `ss3` sono uguali.
- **Qual è il valore giusto.** Per lo standard è una corsa al tempo zero: il filo può non avere ancora il suo valore. Il nostro è quello di quattro Verilator su cinque. Manca l'avviso, e il giudice normale dice "0 differenze": serve `FRONT_PLAIN=all`, come per F4 e F8 della dodicesima lettura.
- È la stessa radice della causa 41 di `CONSEGNA.md` ("quello che Verilator toglie prima del passo che leggiamo"), chiusa per le guide e per i processi, non per gli `initial`.
- **Correzione (non provata).** L'albero di `-O0` c'è già (`Tree.plain`): se lì un `initial` legge un filo fatto da un processo di logica, o da un `assign`, e nel nostro no, scrivere la NOTA per quello che quell'`initial` scrive. Il generatore `p_begin` non ha questa forma: aggiungerla.

## F3. ALTO: il tempo degli avvisi cresce col quadrato

Secondi di processore per `notes()` (`tools/tm.py`), dopo la traduzione. "Prima" = `2f3b5b1d`.

| Circuito (`findings/perf/`) | Prima | Ora | Con la correzione di prova |
|---|---|---|---|
| `reg1000`: 1.000 copie di `always @(posedge clk) if (en) q <= d;` | 0,2 | 4,4 | 0,2 |
| `reg2000` | 0,4 | 17,3 | non misurato |
| `reg4000` | 0,7 | **93,9** | 0,8 |
| `lane500`: 500 corsie con un contatore di uni e uno stallo comune | 0,8 | 9,0 | 0,9 |
| `s_gate300`: 300 registri con la loro porta di clock | 0,1 | 3,0 | 0,1 |

`pe32`, 32 x 32 celle moltiplica-e-somma con uno stallo comune, in secondi d'orologio: prima 26, ora 99,5 (in tutto quasi 200 s, letture di Verilator comprese).

- **Causa 1.** `pulses = {v for p in self.edge for v in p.runner.rewritten & self.starters()}`: `starters()` guarda tutti i segnali del circuito e si rifà per ogni processo, anche se `rewritten` è vuoto.
- **Causa 2.** `before` chiama `made_of(v)` per ogni filo letto: ogni volta si percorre tutta la logica che c'è dietro, e la si tiene in memoria.
- **Perché ALTO.** È il circuito più comune che ci sia, un modulo ripetuto. Il piano parla di 4.000 istanze come di un caso da 32 s; un chip con decine di migliaia di registri non finirebbe.
- **Correzione, provata.** Chiamare `starters()` una volta sola; per `before` partire dalle poche variabili scritte con `=` e andare in avanti, non da ogni filo all'indietro. Su 15 circuiti (tutti i `g9` e altri 3) le NOTE sono uguali a prima. Non provata sui casi noti.

## F4. ALTO: il tempo della prima valutazione

`findings/perf/icgn.sv`: 64 registri da 32 bit, ognuno con la sua porta di clock (latch e `&`), indirizzo da un sommatore a 32 bit fatto di porte NAND. `icgm.sv`: 128 registri e un sommatore a 64 bit. `gt300_32.sv`: 32 clock dietro una catena di 300 fili.

| Circuito | Traduzione, prima | Traduzione, ora |
|---|---|---|
| `gt300_32` | 1,8 s | 41,8 s |
| `icgn` | 23,3 s | 84,0 s |
| `icgm` | 97,4 s | **434 s** |

Tempi d'orologio, con la macchina usata anche da altri. Il profilo di `gt300_32` dà 48,8 s su 51,4 dentro `beginnings()`.
- **Causa.** Il ciclo nuovo sui fili "ancora a 0": per ogni segnale che fa partire un processo prova fino a 81 fili, uno alla volta, più tutti insieme, ognuno fino a tre volte, e ogni volta rifà da capo tutta la logica dietro.
- **Correzione (non provata).** Tenere i valori della logica fra un segnale e l'altro, che qui è la stessa per tutti; e quando si azzera un filo rifare solo quello che lo legge.

## F5. BASSO: una NOTA falsa

`findings/g16/pp7.sv`, `pp10.sv`: `wire t = 1; always @(posedge t) k = 1;`. La NOTA dice che con `-O0` il processo parte prima del primo fronte. `vers.sh` dà gli stessi valori con tutte e cinque le opzioni: con `-O0` non parte, perché il filo vale 1 già dalla dichiarazione. Con `wire c1 = ~c0` (`ct3`) invece parte davvero. È una NOTA di troppo, legata al solo `-O0`.

## F6. BASSO: fermate non scritte nel piano

- `findings/g15/oo11.sv`, `g11/kk1.sv`, `kk2.sv`, `kk4.sv`: `initial y = iv;` con `iv` porta legata a una costante. Messaggio: "an `initial` that reads ..., which is not a register". La fermata è prudente (è la corsa di F2), ma la sezione 3 non la elenca.
- `findings/g3/cc5.sv`: `assign w = 8'd0; assign w = 8'd0;`. Due guide uguali: il valore è 0 per lo standard e per Verilator, e ci si ferma.

## F7. BASSO: numeri vecchi

`PIANO.md` riga 49, "4.000 istanze di un registro 32 s": da sola la traduzione va bene, ma ora gli avvisi ne aggiungono 94 (F3). Sezione 6, "6.316 righe": oggi `front/*.py` sono 6.609.

## Passi della skill

**Pre-Landing Review: 7 issues (4 critical, 3 informational).** ("critical" = F1-F4.) **Gate edits: none**: sola lettura.
- Fatti: diff contro `2f3b5b1d`, casi limite, controlli allentati (`guarded.py` ora accetta "two answers": giustificato da F5 della dodicesima lettura), passaggio dello specialista `cross-cutting`, l'unico presente, fatto da me.
- Non fatti: avvio, registro e telemetria di gstack e il suo controllo `gstack-review-precision` (scrivono fuori dalla mia cartella); `git fetch`, pull request, `gh`; Codex (voce esterna); agenti separati; correzioni al progetto (solo in una mia copia).

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 195 circuiti scritti a mano, con `FRONT_PLAIN=all`: `initial` con `=` e `<=`, guide costanti, indici oltre la fine, contatori in comune, processi che partono da costanti, fili letti prima di un `=`, conti di `int`, parametri senza tipo (13 forme, valori giusti), latch, due clock, interfacce, unioni, numeri larghi.
- 500 circuiti di `p_begin` (semi 613000000-613000499): 276 uguali, 162 due risposte con NOTA, 62 fermati, 0 errori.
- 150 circuiti da un generatore mio (`tools/mygen.py`): tutti uguali.
- Circa 1170 tentativi di circuiti noti cambiati a caso (`tools/mutate.py`, sulla ricerca a parte e sulla dodicesima lettura): un solo esito di errore, `mu640000741`, troppo lento. Anche il codice di prima non lo finisce in 110 s, e la modifica non è codice vero.
- `by_hand.py`: 17 circuiti, 1.200 prove l'uno, 0 differenze. Rifatti a mente i conti di `case_278500208`, `case_277004923` e `cv_div_if`: giusti.
- Numeri: 7.971 casi noti (nessun file mancante), 88 generatori, righe dei file nel piano.

**NON verificato**
- L'elenco dei casi noti e le prove lunghe; ChiBench dal posto 4.000 (vietati).
- Le correzioni di prova sui casi noti.
- Il giudizio intero su `reg4000`, `pe32` e `icgm`: misurati solo traduzione e avvisi. `icgn` si giudica in 81 s.
- Non letti per intero: `moment.py`, `graph.py`, `bench.py`, `mutants.py`, `netlist.py` dopo la riga 1.420.
- Quanto spesso F1 e F2 si trovano nel codice dei clienti: non ho dati.
