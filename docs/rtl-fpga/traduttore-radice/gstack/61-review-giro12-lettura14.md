> **Quattordicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `c20d7f0d`. I rilievi alti sono corretti dopo questa lettura; gli altri sono corretti o scritti fra i limiti del piano. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass14/reviewer_a/`.

NON PULITO: 0 CRITICO, 2 ALTO, 2 MEDIO, 2 BASSO

Revisore A, quattordicesima lettura del giro 12. Codice letto: `c20d7f0d` (diff `4b25143b..HEAD`, poi il resto del traduttore). Tutto è in `/tmp/rev_g14_a`. Nessun valore sbagliato del traduttore trovato, nessun guasto. I due ALTO sono tempi.

| N. | Voto | Cosa succede | Dove | Nato con l'ultima modifica |
|---|---|---|---|---|
| F1 | ALTO | Tempo, quadrato con le copie di un `generate`: un processo per byte con un `for` dentro. 128 registri da 32 bit con byte enable: da 0,8 a 67 s; griglia 32 x 32: da 9 a 285 s | `front/execute.py:383` (`wraps`), `front/standard.py:91` (`cuts`) | **sì** |
| F2 | ALTO | Tempo della prima valutazione: chiuso alla tredicesima lettura solo per le porte di clock `clk & en`. Con `clk \| en`, `~(clk & en)` o un reset `~rst_n \| x`, 40 registri e 800 porte logiche: circa 90-135 s, prima della dodicesima 9-12 s | `front/netlist.py:1402-1455` (`beginnings`) | no: nato con le correzioni della dodicesima, **chiuso a metà** dalla tredicesima |
| F3 | MEDIO | Scritture fuori dall'array senza la NOTA promessa dalla regola R5: `m[p+1].valid <= v` su un vettore di struct, e un indice costante fuori misura (`m[8]`, `m[-1]`, `m[N+1]`) | `front/execute.py:374`, `front/standard.py:99` | in parte (avviso rifatto e chiuso a metà) |
| F4 | MEDIO | Un `logic` guidato solo in parte da un `assign` (o un campo di struct mai guidato) non ha la NOTA; lo stesso scritto con `wire` sì | `front/netlist.py:292` (`undriven`) | **sì** (avviso nuovo) |
| F5 | BASSO | Il generatore `p_begin`, con i pezzi nuovi, dà circa 6 "diverso" falsi su 352: la corsa ne prova 6.000, quindi non può uscire a zero da sola | `casi/round12/generators/p_begin.py`, giudice | **sì** |
| F6 | BASSO | Numeri vecchi nella tabella della sezione 2 del piano (`netlist.py` 1.787 righe, sono 1.876; `cxx.py` 279, sono 306; `standard.py` 102, sono 137); `scale.py` non è fra le prove | `PIANO.md` sezione 2 | sì |

Voto di F1 e F2: ALTO per la regola della pagina ("minuti di tempo su codice comune").

Programmi: `. tools/env.sh`; `tools/timing.py FILE` (secondi d'orologio: Verilator, `doubts`, traduzione, avvisi); `timing_old.py` = codice `4b25143b`; `timing_old2.py` = codice `2f3b5b1d`; `timing_fix.py` = copia con le mie correzioni di prova (`findings/proposed_fixes.diff`); `tools/notes.py` stampa le NOTE; `tools/run.sh CARTELLA` giudica con `FRONT_PLAIN=all`. La macchina era divisa con altri lettori: i secondi oscillano (la stessa prova di `bytewr_64` è andata da 15 a 60 s), i rapporti no.

## F1. ALTO: un `for` dentro un `generate`

`findings/q/bytewr_128.sv`, un banco di registri con byte enable:
```
module t(input clk, input [127:0] we, input [31:0] d, input [3:0] be, output logic [4095:0] q);
 for (genvar i=0;i<128;i++) for (genvar b=0;b<4;b++)
  always_ff @(posedge clk) if (we[i]&be[b]) for (int k=0;k<8;k++) q[i*32+b*8+k] <= d[b*8+k];
endmodule
```
Secondi della sola traduzione (`tools/timing*.py`; le prime tre righe una dopo l'altra con la macchina meno carica):

| Circuito | `4b25143b` | oggi | con la correzione di prova |
|---|---|---|---|
| `q/bytewr_64` | 0,5 | 16,9 | 0,5 |
| `q/bytewr_128` | 0,8 | **67,0** | 1,5 |
| `p/lane512` (512 corsie da 8 bit) | 1,2 | 38,5 | 1,6 |
| `p/grid32` (32 x 32 celle da 8 bit) | 9,4 | **284,7** | 6,3 |

`p/lane64`, 128, 256, 512 (tutte nello stesso momento, macchina carica): 0,9, 3,2, 13,4, 57,4 s: quattro volte a ogni raddoppio.

- **Causa.** `cuts` tiene gli indici per posto nel testo. Tutte le copie di un `generate` hanno lo stesso posto, quindi la lista ha una voce per copia. `wraps`, a ogni scrittura, le ripassa tutte e per ognuna rifà `span`. Profilo di `lane256`: 4.096 scritture, 1.048.576 chiamate a `span`, 73 s su 77. Se l'avviso esce, ci si ferma alla prima: il tempo si paga proprio sui circuiti giusti.
- **Perché `scale.py` non lo vede:** nessuna delle 20 famiglie ha un `for` dentro un `generate` con un indice calcolato.
- **Correzione, provata:** ricordare l'esito per (posto, valori delle variabili dell'indice): i giri del ciclo sono gli stessi in ogni copia. Il giudizio di `bytewr_64` resta "0 differenze", da 16 a 6 s. Aggiungere questa famiglia a `scale.py`.

## F2. ALTO: la prima valutazione, chiusa a metà

`findings/p/y_orgate_40.sv`: 800 fili di logica come escono da un programma di sintesi, e 40 volte
```
logic l0; always_latch if (clk) l0 = w799; wire c0 = clk | l0; always_ff @(posedge c0) o[0] <= d[0];
```
`y_nandgate_40`: `wire c = ~(clk & l); always_ff @(negedge c)`. `y_softrst_40`: `wire r = ~rst_n | w; always_ff @(posedge clk or posedge r)`.

| Circuito | `2f3b5b1d` | oggi | con la correzione di prova |
|---|---|---|---|
| `or_16_400` (16 porte, 400 fili) | 1,6 | 16,5 | 0,2 |
| `y_orgate_40` | 8,6 | **90,7** (101,3 in un'altra prova) | 0,6 |
| `y_nandgate_40` | 10,2 | **135,8** | 0,5 |
| `y_softrst_40` | 11,7 | **oltre 120, interrotto** | 0,9 |

Giudizio intero di `y_orgate_40` (`check.py`): 207 s oggi, 7 s con la correzione, stesso esito "0 differenze". Su `or_16_400` il codice `4b25143b` ci mette quanto oggi (14,8 s): la correzione della tredicesima qui non ha cambiato niente.

- **Causa.** È lo stesso ciclo di F3/F4 della tredicesima lettura: per ogni segnale fino a 81 fili provati uno alla volta, tre volte, rifacendo tutta la logica. La scorciatoia nuova (`zero`) vale solo se a riposo il segnale è 0 qualunque cosa ci sia dietro. Con `clk | l` a riposo resta il latch, e `still` prende per "non si sa" ogni filo fatto da sé stesso, quindi ogni latch. Con `~(clk & l)` e `~rst_n | w` il segnale è sempre 1, e il codice guarda solo lo 0. L'uscita anticipata (`len(found)`) non basta.
- **Che non sia una forma strana:** `clk | en` con il latch aperto a clock alto è la porta di clock normale per chi tiene il clock alto a riposo. Con poca logica dietro il tempo è buono (`p/z_clkgate_or_200`: 0,8 s); serve logica comune profonda, come nel caso della tredicesima.
- **Correzione, provata** (`proposed_fixes.diff`): un latch si suppone 0 e poi si controlla che esca davvero 0; un filo che a riposo vale sempre 1 dà subito i due valori possibili (0 da vuoto, poi 1). Su 153 circuiti miei le NOTE sono uguali a prima, tranne uno dove la mia prima correzione di F1 si fermava (poi corretta, e quel circuito rifatto). Non provata sui casi noti. In `scale.py` "gates behind logic" ha solo `clk & l`: aggiungere le altre due forme e il reset.

## F3. MEDIO: indice fuori misura senza avviso

La regola R5 dice che c'è un avviso per "un indice con più bit di quelli che servono, in scrittura (anche calcolato: `m[i + 1]`)".

a) `findings/e/v/m1.sv`: `typedef struct packed {logic valid; logic err;} e; e [7:0] m; always_ff @(posedge clk) m[p+1].valid <= v;` con `p` di 3 bit.
```
p=7 v=1:  normale, -O0, -O3, --public-flat-rw  ->  o=0002   (scritto m[0].valid)
check.py  ->  0 differenze, nessuna NOTE
```
Per lo standard `p+1` si calcola su 32 bit, vale 8, è fuori, e la scrittura non fa niente. `m[p+1] <= d` sullo stesso vettore, e `m[p+1].h` su un array non impacchettato, hanno la NOTA (`findings/e/i_packstruct.sv`, `i_unpstruct_f.sv`); con il campo su un vettore no (`i_packstruct_f.sv`, `c/c02_lhs_field.sv`).

b) `findings/k/v/`: `logic [7:0] m[8]`, `m[8] <= d`, `m[-1] <= d`, `m[N+1] <= d`. Verilator (normale e `-O0`) scrive `m[0]`, `m[7]`, `m[1]`. Lo standard non scrive niente. Nessuna NOTA. Con un ciclo che arriva a 8 la NOTA c'è.

- **Causa.** b) `wraps` esce subito se l'indice è una costante. a) `cuts` cerca il taglio in cima alla posizione; con un campo di struct credo che finisca dentro una somma o un prodotto (dedotto dal codice, non guardato nell'albero).
- **Correzione (non provata).** b) Guardare anche le costanti: `cuts` ha già il valore di prima del taglio. a) Cercare il taglio anche dentro la posizione, quando il bersaglio è un campo.

## F4. MEDIO: `logic` guidato in parte

`findings/c/c13_logichalf.sv`: `logic [7:0] w; assign w[3:0] = d[3:0]; always_ff @(posedge clk) q <= w;`. Nessuna NOTA. Lo stesso con `wire [7:0] w` (`findings/a/a10_undriv.sv`) ce l'ha. Anche `c15_structhalf.sv` (`assign x.a = d;`, `x.b` mai scritto) e `a12_undrivlogic.sv` (due `logic` mai scritti) non ce l'hanno. Per lo standard quei bit sono x, qui 0. Il testo della NOTA dice già "z, or x", e il piano dice "un filo [...] che nessuno guida, anche solo in qualche bit". Nel codice SystemVerilog di oggi i fili si scrivono con `logic`: è il caso più comune.
- **Causa.** `undriven` guarda solo `varType` `WIRE` e `PORT`.
- **Correzione (non provata).** Guardare anche le variabili scritte da logica, o da nessuno, e lette; non i registri, che partono da x per tutti.

## F5. BASSO: `p_begin` e i falsi "diverso"

`FRONT_PLAIN=all python3 -I fuzz.py 400 700000000 0/1 1 p_begin`, fermato a 900 s dopo circa 352 circuiti: 6 "different" (semi 700000101, 112, 137, 212, 280, 283). Ne ho letti quattro (101, 112, 137, 212): in ognuno ci sono due errori diversi di Verilator, con le loro NOTE, che finiscono nella stessa uscita. È il limite già scritto in `CONSEGNA.md`. Il valore al primo tick del registro di 212, rifatto a mano, è il nostro (`2`: 1 spostato di un posto). I due errori di 212 messi su uscite separate (`findings/fz/two.sv`) danno "due risposte". Gli altri due semi (280, 283) hanno le stesse NOTE, ma non li ho letti.
A questo ritmo i 6.000 circuiti della corsa ne darebbero circa cento (stima), da guardare a mano. Correzione: in `p_begin` un'uscita per ogni pezzo.

## Metodo (gstack)

- Letti interi `review/SKILL.md`, le sue sezioni, `gate-integrity.md`, `second-look.md` e gli specialisti. **La versione installata non ha una modalità "full review" né `--all-specialists`, e in `specialists/` c'è un solo file, `cross-cutting.md`**: ho fatto quella passata, da solo. Il lettore a parte della skill non è stato lanciato, come da consegna.
- Non fatti, come da consegna: avvio della skill, telemetria, registro, GitHub, correzioni nel progetto. Il secondo modello esterno (Codex) non è stato usato.
- Prove allentate: nel diff `known.tsv` ha solo righe aggiunte; `check.py` e `bench.py` non sono cambiati. `Gate edits: none`.
- Domande della passata: la modifica non tocca dati, permessi o soldi, e non pubblica niente. Il danno possibile è un risultato sbagliato in silenzio: non trovato.

## Cosa ho verificato / cosa NON ho verificato

Verificato:
- Circa 188 circuiti piccoli scritti a mano: 155 giudicati con `FRONT_PLAIN=all` (`findings/a`, `b`, `c`, `d`, `k`), 33 solo per le NOTE (`findings/e`). Nessun "diverso", nessun "senza avviso", nessun guasto.
- Circa 1.630 circuiti a caso, semi 700.000.000-703.000.169, con `FRONT_PLAIN=all`: `p_begin` circa 352; i nove generatori a turno almeno 214 (interrotto); 22 generatori dei revisori e nostri da 40 l'uno (880); uno mio in stile moderno (`tools/gen_a.py`: array di struct, macchine a stati, cicli, porte di clock) 188. A parte i 6 di F5, nessun "diverso", "senza avviso" o guasto.
- Circa 130 circuiti per i tempi, in circa 45 famiglie che `scale.py` non ha. Crescono male solo quelle di F1 e F2. Una lenta già nota: `transpose_64`, un processo che scrive 4.096 bit uno alla volta, 15,5 s (il piano dice 14).
- Letto con attenzione il codice nuovo di `moment.look` (`rings`), `graph.filled`, `check_latch` e `cxx.decides`: nessun errore trovato.

NON verificato:
- Le corse interrotte: `p_begin` e i nove generatori (limite di 900 s), `c_gt3`, `w_str`, `w_sub`, `b_gt`, `p_table`, `p_mid` (la sessione si è interrotta).
- Le correzioni di prova sui casi noti; la lista intera dei casi noti; `scale.py` intero; i chip interi. I file di ChiBench dal posto 4.000 in poi non sono stati aperti.
- Il resto del traduttore è stato letto, ma non ogni riga con la stessa attenzione del codice nuovo: alcune parti di `execute.py`, `netlist.py`, `graph.py`, `cxx.py`, `early.py`, `schedule.py` e `bench.py` non le ho lette.
