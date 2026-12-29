> **Trentaseiesima lettura del giro 12 (29/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `ee601d50`. I rilievi sono corretti dopo questa lettura (`CONSEGNA.md`, cause 274-287).

NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 2 BASSO, 1 AVVISO

# Trentaseiesima lettura del giro 12, lettore C (attraverso i file, dal punto di vista di chi traduce un chip AI)

Percorsi: tutto sta in `/tmp/rev_g36_c/`. In ogni shell prima `source /tmp/rev_g36_c/env.sh`. Le righe del codice sono di `lab/rtl-fpga/traduttore-radice/front/`.
Nessun valore nostro diverso da Verilator, in nessun circuito provato.

| N. | Voto | Che cosa | Dove | Correzione provata |
| --- | --- | --- | --- | --- |
| 1 | **ALTO** | Il giudice non vede uno sbaglio in circuiti piccoli e comuni: basta **una** cosa che `proof.py` non legge (una memoria a due dimensioni, un sommatore fatto con `generate`, un `$dumpfile`) e la dimostrazione si spegne per **tutto** il circuito | `proof.py`: 829, 25 e 629, 32 (`SKIPPED`) | sì, per due cause su tre |
| 2 | **ALTO** | Tempo e memoria che crescono con il cubo: una tabella `b[N][N]` caricata una riga per volta. 64 x 64 byte: 43 s e 1 milione di operazioni; con due banchi 120 s, 2,1 milioni, 2,6 GB; il giudice si ferma ("more than 6 GB") | `execute.py`: `Log.touching` (43), `after` (861) | sì, per le scritture |
| 3 | MEDIO | Il giudice mette 123-172 s su un circuito piccolo (258 operazioni) con due clock: il tetto di 30 s di `proof.py` vale per ogni coppia di periodi, non per il circuito | `proof.py`: `SECONDS`, `check.py`: 89 | no |
| 4 | BASSO | Avviso falso "an index with more bits than it needs" su `s[2**l + k]` in un `generate` (il contatore di zeri e l'arbitro ad albero di uso comune) | `standard.py`: `span` | sì |
| 5 | BASSO | Avviso falso "depend on the order" su un banco di memorie `b[riga][banco]` con un processo per banco. Con `b[banco][riga]` o con `logic [1:0][7:0] b [8]` non esce | `netlist.py`: `lanes` (1577), 1968 | no |
| 6 | AVVISO | Un modulo che contiene sé stesso e sta in cima: l'avviso nuovo non esce in tre modi comuni di scriverlo, e l'altro avviso dice una cosa sbagliata | `standard.py`: `itself_inside` (1745) | no |

## 1. ALTO: una parte che la dimostrazione non legge la spegne per tutto

`proof.py` lancia `Unread` per il circuito intero. Il resto del giudice torna quello di prima della trentacinquesima lettura, con i buchi che `proof.py` doveva chiudere.

Prova. Il circuito di base (`findings/solo.sv`) sono 256 bit di "sporco" di una cache:

```
if (fill) dirty[fa] <= 1'b1;  if (clean) dirty[ca] <= 1'b0;
```

Lo sbaglio: le due righe scambiate. Con `fill = clean = 1` e `fa = ca` il valore giusto è 0, perché per lo standard e per Verilator l'ultima scrittura vince; con lo sbaglio resta 1.
`tools/asif.py GIUSTO SBAGLIATO` lancia tutto il giudice sul circuito giusto con la traduzione di quello sbagliato, limiti compresi: quello che uscirebbe se il traduttore facesse quello sbaglio.

| Circuito in `findings/` | Che cosa c'è in più | Esito con lo sbaglio dentro |
| --- | --- | --- |
| `solo` | niente | `different`: visto |
| `way1` | una memoria `m [256]` | `different`: visto |
| `way2` | la stessa memoria scritta `m [2][128]` (due vie) | **`same`**, `NOT PROVED: a memory with a longer address, 17 limits all tried` |
| `with_adder` | un sommatore di 16 bit con `generate`, senza legami con il resto | **`same`**, `NOT PROVED: the program of Verilator goes round too many times, 364 limits all tried` |
| `with_maxtree` | il massimo di 8 numeri, ad albero | **`same`**, stesso motivo, `57 limits all tried` |
| `with_dump` | `initial begin $dumpfile("w.vcd"); $dumpvars(0, t); end` | **`same`**, `NOT PROVED: DUMPCTL, 17 limits all tried` |
| `with_slices` | tre registri di passaggio con un'interfaccia (un modulo usato più volte) | `different`, ma solo al tick 8 |

Comando: `python3 -I /tmp/rev_g36_c/tools/asif.py findings/way2.sv findings/way2_wrong.sv`

- **Perché conta anche se il testo dice `NOT PROVED`.** Sono circuiti di 10-20 righe, di forme che un chip AI ha sempre. Il piano (sezione 4) elenca che cosa non si legge, ma queste tre cause non ci sono. Accanto c'è scritto `limits all tried`, che fa pensare che sia tutto provato.
- **Quanto capita.** Nei miei 14 circuiti da 40 a 300 righe la dimostrazione è spenta per intero in 6 (`b1`, `b2`, `d2`, `e1`, `e4`, `soc`): 3 per un modulo usato più volte, 2 per la grandezza, 1 per i giri. `CONSEGNA.md` dice 320 su 330, ma sui casi noti, che sono piccoli.
- **Limite della prova.** Ho provato un tipo di sbaglio solo, lo scambio di due scritture. `unseen.py` su quattro memorie a due dimensioni senza i bit di "sporco" (`c/f/F11/r3`...`r6`) ha visto tutti gli sbagli.
- **Correzione.**
  - `DUMPCTL` e `TIMEFORMAT` in `SKIPPED`: provato, `with_dump` torna dimostrato e lo sbaglio si vede.
  - `ASKED` da 100.000 a 2.000.000: provato, `with_adder` torna dimostrato e lo sbaglio si vede (24 s).
  - La memoria: dare al risolutore l'indirizzo con i bit di `size[j]`, dopo aver mostrato che il bit in più è 0. Non provata.
  - Alla radice: quando una parte non si legge, lasciare senza valore solo quella e dimostrare il resto, invece di fermarsi. Aggiungere a `unseen.py` circuiti fatti di due pezzi senza legami.

## 2. ALTO: tempo e memoria con il cubo su una tabella caricata per riga

`findings/rowrw_64.sv`, il modo normale di caricare i pesi:

```
logic [7:0] b [N][N];
always_ff @(posedge clk) begin
  if (we) for (int j=0;j<N;j++) b[wa][j] <= d[j];
  for (int j=0;j<N;j++) q[j] <= b[ra][j];
end
```

| N | Traduzione | Operazioni | Memoria | Giudice (`check.apart`, 60 s e poi 240) |
| --- | --- | --- | --- | --- |
| 16 | 0,8 s | 16.856 | 41 MB | uguale, 22 s |
| 32 (1 KB) | 3,4 s | 132.584 | 153 MB | uguale, 151 s: il primo giro non basta |
| 64 (4 KB) | **42,8 s** | **1.053.767** | 1 GB | **`slow`, more than 6 GB of memory** |
| `pingpong` 32, due banchi `b[2][N][N]` | 11,3 s | 264.755 | 359 MB | non provato (a N = 16: uguale, 30 s) |
| `pingpong_64` | **120,5 s** | **2.106.580** | 2,6 GB | non provato |

Comando: `python3 -I tools/tr.py findings/rowrw_64.sv t`. Crescono allo stesso modo il solo caricamento con un prodotto riga per vettore (`s2`: N = 64 in 23 s), quello per colonna (`colw`, provato fino a 32), un processo per colonna (`rowgen`) e la copia `bn = b; bn[wa][j] = d[j]` (`nextst`, fino a 32).
La stessa tabella in un vettore solo (`logic [N-1:0][N-1:0][7:0] b`) a N = 64 costa 0,1 s e 1.348 operazioni: 780 volte meno.

- **Causa.** L'indirizzo è `wa*N + j`. Per ogni elemento si confrontano tutte le N scritture, anche se 63 su 64 stanno in un'altra colonna. La regola che lo sa c'è già (`Runner.steady`, "r più di un multiplo di n"), ma è usata solo per i vettori.
- **Conta due volte:** le operazioni in più finiscono nella rete che va al motore.
- **Correzione provata, poi tolta:** in `Log.touching` si saltano le scritture della colonna sbagliata (`findings/prova_correzione_tempo.diff`). N = 64 scende da 42,8 a 9,2 s e da 1.053.767 a 279.623 operazioni; `rowrw_16` resta uguale a Verilator e dimostrato. Il resto è la lettura `b[ra][j]`, che guarda ancora tutti gli elementi: serve la stessa regola lì. I casi noti non li ho rifatti.
- `scale.py` non ha una famiglia così: aggiungerla.

## 3. MEDIO: due minuti e più per giudicare un circuito piccolo con due clock

`findings/acc1031.sv` (21 registri, 258 operazioni: 8 moltiplicatori con somma, un normalizzatore, due passaggi fra clock).
`python3 -I tools/tproof.py findings/acc1031.sv` dà: `total 123 {'proof': 102, 'n': 3}`. Dentro `check.apart` sono 172 s, perché il primo giro supera i 60 s e si rifà.
Il tetto `SECONDS = 30` vale per ogni `Proof`, e con due clock se ne fanno tre. Correzione: un tetto solo per tutto il circuito. MEDIO e non ALTO perché il tempo ha un tetto e l'esito è giusto; la macchina era carica (8 processi su 4 processori). Su 130 circuiti a caso dello stesso tipo due stanno sopra i 60 s, tutti e due con due clock (l'altro è `c/acc/1097.sv`, 112 s).

## 4. BASSO: avviso falso su un indice con una potenza

`findings/n1.sv`:

```
for (genvar level = 0; unsigned'(level) < 3; level++) for (genvar k = 0; k < 2**level; k++) assign s[2**level-1+k] = a[k] ^ a[level];
```

Esce `NOTE an index with more bits than it needs: a write past the end goes to another element`. Gli indici vanno da 0 a 6 su 8 bit: nessuna scrittura è fuori. Con `(1<<level)-1+k` l'avviso non esce. Succede nel contatore di zeri e nell'arbitro ad albero scritti alla maniera delle librerie aperte (`c/b1.sv`, `c/b2.sv`).
Causa: `span` non conosce la potenza fra due numeri. Correzione provata e poi tolta: `elif op.startswith("POW") and a == b and c == d < 64: low = high = a ** c`; l'avviso sparisce in `n1` e nel contatore da 16 bit.

## 5. BASSO: avviso falso su un banco di memorie

`findings/bank_last.sv`: `logic [7:0] b [8][2]; for (genvar j=0;j<2;j++) always_ff @(posedge clk) if (we[j]) b[wa][j] <= d[j];`
Esce `NOTE 1 values that depend on the order that Verilator gives to the processes: t.b`. I due processi scrivono colonne diverse: nessun ordine conta, e tutti i modelli danno lo stesso valore. `bank_first.sv` e `bank_packed.sv` non hanno l'avviso.
Causa: `lanes` guarda le colonne di un vettore (`strides`), non quelle di un array. È la stessa regola che manca nel rilievo 2.

## 6. AVVISO: il modulo che contiene sé stesso, scritto in altri modi

L'avviso nuovo cerca il nome del modulo nel testo del file, dopo `;`, `:`, `)`, `begin`, `else` o `generate`. Non esce in tre casi:

| Circuito | Come è scritto |
| --- | --- |
| `findings/rec_c.sv` | `begin : g_half` e subito dopo `t #(.N(N/2)) u(...)` |
| `findings/rec_d.sv` | passando da un altro modulo: `t` contiene `node`, che contiene `t` |
| `findings/rec_e.sv` | con una macro: `` `TREE #(.N(N/2)) l(...) `` |

In tutti e tre `y` vale sempre 0 in ogni Verilator e da noi; per lo standard è la somma dei quattro byte di `x`. Esce solo `a wire ... that nothing gives a value to: it is z, or x, for the standard`, che qui è falso. `rec_b.sv` ha l'avviso giusto.
Correzione: leggere il testo già passato dal preprocessore (`preprocessed`, che c'è), accettare un'etichetta prima del nome e seguire i moduli fino a tornare a quello in cima.

## Cosa ho verificato / cosa NON ho verificato

VERIFICATO:
- 14 circuiti da 40 a 300 righe scritti come in un chip AI (matrice di moltiplicatori con macchina a stati, FMA in tre formati, FIFO e arbitro con tipi come parametri, codice alla maniera di Chisel e di HLS, registri generati, commutatore con interfacce, FIFO fra due clock con spegnimento del clock, router con crediti, unità vettoriale, finestra di convoluzione, percorso da 1.024 bit con CRC) e uno che ne unisce cinque (`c/socall.sv`, tre clock): tutti uguali a Verilator, anche `-O0`. Non ho provato un acceleratore intero da 500-2.000 righe scritto da un altro.
- 10 blocchi più piccoli e circa 200 forme di poche righe (`c/F*.txt`): uguali, fermate, o rifiutate da Verilator. Le fermate che ho visto sono nella sezione 3 del piano.
- 140 acceleratori a caso, con un generatore nuovo (`tools/gen_acc.py`, 11 tipi di blocco, uno o due clock): 140 uguali.
- 48 sbagli messi nel sorgente (`tools/mut.py`, giudice intero; altri 7 li rifiuta Verilator): 46 visti, due detti `same`. Li ho letti: `dsp48` senza un `signed` è lo stesso circuito; in `divdata` il reset sincrono al posto di quello asincrono non si distingue, perché gli ingressi cambiano solo una volta per tick.
- `unseen.py` su 22 dei miei circuiti: nessun `NOT SEEN`. Su `b3.v` non finisce in 600 s, anche se dichiara un tetto di 240.
- Icarus su 144 circuiti: 89 uguali, 52 che non sa leggere o che noi fermiamo, 2 con un avviso, 1 non deciso; più un secondo gruppo di 37: 24 uguali, 1 con un avviso (`secded`), da noi uguale a Verilator.
- Tempi da 4 x 4 a 32 x 32: moltiplicatori con istanze, con interfacce, con spegnimento del clock in ogni unità, in un processo solo. Crescono con il numero di unità (32 x 32 con lo spegnimento del clock: 15,5 s di traduzione, 96 s con Verilator e gli avvisi). Bus da 64 a 4.096 bit: 0,5 s. Memorie da 64 a 16.384 parole: nessuna differenza.
- I rilievi 2, 4 e 5 c'erano anche prima delle ultime correzioni (stessi numeri con il codice di `base/`, solo traduzione). Il rilievo 1 riguarda `proof.py`, che è nuovo.

NON verificato:
- il giudice su una matrice 32 x 32: a 16 x 16 mette già 112 s (`g4`), e la dimostrazione dice `too large`;
- le correzioni provate, sui casi noti: solo sui circuiti detti sopra. Le ho tolte tutte dalla copia;
- valori giusti contro lo standard, tranne dove Icarus sa leggere il circuito.
