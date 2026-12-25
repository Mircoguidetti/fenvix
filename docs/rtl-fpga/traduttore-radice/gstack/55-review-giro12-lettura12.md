> **Dodicesima lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `2f3b5b1d`. **Nessun rilievo è ancora corretto.** Rifatti da chi scrive il codice, con lo stesso esito: F1, F2, F3, F4, F5, F7 e F8. F6 no. Circuiti e programmi: `lab/rtl-fpga/traduttore-radice/casi/round12/pass12/reviewer_a/`; correzioni di prova: `.../pass12/proposed/reviewer_a.diff`.

NON PULITO: 1 CRITICO, 3 ALTO, 3 MEDIO, 1 BASSO

Revisore A, dodicesima lettura del giro 12. Codice letto: HEAD `2f3b5b1d`; ultimo cambiamento `git diff 13de50bb..HEAD`; tutto il traduttore. Metodo: skill gstack `review`, "full review", `--all-specialists`.

| N. | Voto | Cosa succede | Dove | Nato con l'ultimo cambiamento |
|---|---|---|---|---|
| F1 | CRITICO | Un `initial` che scrive una variabile prima con `=` e poi con `<=`: se quella variabile apre un latch o fa partire un processo, conta solo il secondo valore. Valore diverso da tutti i Verilator e dallo standard, nessuna NOTA | `front/netlist.py`, `start()` 452-456, `first_evaluation()` 1211 | no |
| F2 | MEDIO | Una RAM da 80.000 a 131.072 posti azzerata da un ciclo in un `initial` ora si ferma. Prima passava, e il piano dice che il limite è 131.072 | `front/execute.py` 93, 107, 419, 569 | **sì** |
| F3 | MEDIO | `integer i` usata da più `always` + un sommatore a catena in qualsiasi altro punto: fermata falsa, con un messaggio che parla d'altro | `front/netlist.py`, `private()` 1085 | no |
| F4 | ALTO | Processo che parte da un segnale che per Verilator è sempre 1: due risposte di Verilator, nessuna NOTA | `front/netlist.py`, `beginnings()` 1225 (il processo non è più nell'albero letto) | no |
| F5 | ALTO | Primo istante: il segnale che fa partire il processo passa da un filo che Verilator tiene come variabile. Due risposte, nessuna NOTA; si vede col giudice normale | `front/netlist.py`, `beginnings()` 1225 | no |
| F6 | BASSO | Tempo: due linee di ritardo uguali e lunghe con una divisione, 36 s invece di 7 (1.024 registri), più di 95 s invece di 8 (2.048) | `front/netlist.py`, `always_equal()` 540 | **sì** |
| F7 | MEDIO | Una NOTA su `v.y` scusa anche `u.y`: il confronto si fa sul nome corto. Un "due risposte senza avviso" diventa "due risposte"; un "diverso" diventa "nessun modello dà il nostro valore" | `front/netlist.py`, `remarks()`, riga con `about = {v for v, n ... if bare(n) in known}` | **sì** per il primo caso (`nb1`) |
| F8 | ALTO | Un filo guidato due volte, una delle due con una costante (`wire [7:0] w = 0; assign w = a & b;`): due risposte di Verilator, nessuna NOTA, nessuna fermata | l'albero dopo `active` ha già perso un `assign`; `front/netlist.py` 583 vede un solo processo | no |

I circuiti sono in `/tmp/rev_g12p12_a/findings/`. I comandi:
- `tools/j.sh NOME`: il giudice (`check.py`) con `FRONT_PLAIN=all`; con `P=` davanti, il giudice normale; con `T=cartella`, un'altra copia del codice (`old` = codice prima dell'ultimo cambiamento, `fix` = mia copia con le correzioni di prova).
- `tools/vers.sh FILE.sv NOME MAIN.cpp`: il solo Verilator, senza codice del progetto, con 5 gruppi di opzioni.

## F1. CRITICO: `initial` con `=` e poi `<=`

```
module in11(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] y);
 logic en; initial begin en = 1; en <= 0; end
 always_latch if (en) q = 8'd5;
 always_ff @(posedge clk) y <= q + d;
endmodule
```
- `tools/j.sh in11` -> `| DIFFERENZA tick -1: register in11.q: ours 0x0, Verilator 0x5 (3 in all)`, nessuna NOTA. Il codice di prima fa lo stesso.
- `tools/vers.sh findings/in11.sv in11 tools/in11.cpp` -> con tutte e cinque le opzioni (di serie, `-O0`, `-O3`, `--public-flat-rw`, `-fno-dfg`) `q=5`, `y=6`. Noi `q=0`.
- **Perché 5 è giusto.** `en = 1` vale subito; `en <= 0` arriva dopo, nella regione NBA. L'`always_latch` gira al tempo zero dopo che gli `initial` sono partiti: vede `en` a 1 e `q` prende 5. Poi `en` va a 0 e il latch tiene 5. Non c'è una corsa: nessun ordine permesso dallo standard dà 0.
- **Altre forme.** `in10` è la partenza con reset, `initial begin rst = 1; rst <= 0; end` con `always @(posedge clk or posedge rst)`: i cinque Verilator danno 5, 6, 7, 8, noi contiamo da 0. Lo stesso `in1`, `in2`, `in7`, `in9` (reset attivo basso), `in12`, `in14`, `in17`. Per le forme con `posedge` lo standard al tempo zero ha una corsa; per il latch no, e il voto si regge su `in11`.
- `in15` (`initial en_n <= 1; always_latch if (!en_n) q = 5;`) e `in16` danno `DUE RISPOSTE SENZA AVVISO`: di serie e `-O3` 0, `-O0` e `--public-flat-rw` 5 (`vers.sh`).
- Uguali invece: `in3`, `in4`, `in8`, `in13`. In `in5` c'è già una NOTA.
- Il piano non ne parla: R5 dice solo "un `initial` che legge quello che un altro scrive dopo".
- **Causa.** `start()` calcola il valore dopo i `<=` e lo dà come valore iniziale; i latch e i processi che partono all'inizio guardano solo quello.
- **Correzione.** Tenere anche il valore prima dei `<=` e usarlo per la prima valutazione. Più semplice, provata in `fix`: fermarsi quando una variabile cambiata da un `<=` di un `initial` apre un latch, sta in una lista di segnali o è letta da un processo che parte all'inizio. È prudente: ferma anche `in3` e `in8`, che oggi vanno bene.

## F8. ALTO: due guide sullo stesso filo, una costante

```
module md6(input clk, input [7:0] a, b, output logic [7:0] y);
 wire [7:0] w = 0; assign w = a & b;
 always_ff @(posedge clk) y <= y + w;
endmodule
```
- `P= tools/j.sh md6` -> `0 differenze`, nessuna NOTA. `tools/j.sh md6` -> `DUE RISPOSTE SENZA AVVISO: tick 1: output y: ours 0x0, Verilator 0x54 (294 in all)`. Il codice di prima fa lo stesso.
- `tools/vers.sh findings/md6.sv md6 tools/md6.cpp` (a=7, b=5) -> `-O0` 5, 10, 15; gli altri quattro 0, 0, 0.
- Verilator 5.054 non avvisa nemmeno con `-Wall`: chi riceve la traduzione non lo sa da nessuno.
- Altre forme: `md10`, `md11` (la costante dopo, o diversa da 0), `md7` (la seconda guida è l'uscita di un modulo). `md3` e `md5` danno due risposte senza NOTA già col giudice normale.
- **Qual è il valore giusto.** Per lo standard nessuno dei due: due guide diverse sullo stesso bit danno X. È un errore di chi scrive il circuito. Il voto viene dalla regola "due risposte di Verilator senza NOTA", non da un valore sbagliato nostro.
- Con due guide non costanti (`md1`), o con la costante solo su una parte (`md9`), il traduttore si ferma con "driven by 2 processes". Qui no, perché Verilator ha già tolto un `assign` prima del passo `active`.
- **Correzione.** Contare le guide nell'albero della sorgente (`linkwith`), come fa `early.py` per le divisioni. Ho controllato che lì ci sono: `tmp/two.py` trova `w: 2` in `md6`, `md10`, `md11`, `ok: 2` in `md7`, `q: 3` in `md5`, e niente in `pv15`, `in11`, `cw1`. La fermata non l'ho scritta.

## F5. ALTO: il segnale passa da un filo che Verilator tiene

```
module cw1(input clk, input [3:0] a, output logic [3:0] y, output [3:0] w);
 logic [3:0] r = 2; always @(posedge clk) r <= r + 2; assign w = r + 4'd3;
 wire c0 = w == 0; always_ff @(negedge c0) y <= y + 1;
endmodule
```
- `P= tools/j.sh cw1` -> `DUE RISPOSTE SENZA AVVISO: ... ours 0x0, Verilator 0x1 (300 in all)`.
- `vers.sh`: di serie e `-O3` `y=1`; `-O0`, `--public-flat-rw` e `-fno-dfg` `y=0`.
- Il valore nostro è uno dei due possibili; manca l'avviso. Al primo giro `w` vale ancora 0 dentro Verilator, quindi `c0` è 1 e poi scende.
- Altre forme: `cw2` (stile reset: noi 0, Verilator 9), `cw3` (`always @(c0)`), `cw4`, `cw5`.
- **Causa.** `beginnings()` calcola il filo dal registro e non prova mai il filo ancora a 0.
- **Correzione, provata in `fix`.** Provare anche ogni filo del cono con valore 0. La NOTA "processes that start before the first clock edge" compare su `cw1`-`cw5`; nessuna NOTA falsa su `ga3`, `fb3`, `fa7`.

## F4. ALTO: il segnale è sempre 1

```
module ct3(input clk, input [3:0] a, output logic [3:0] y);
 wire c0 = 0; wire c1 = ~c0; always @(posedge c1) y <= y + 1;
endmodule
```
- `tools/j.sh ct3` -> `DUE RISPOSTE SENZA AVVISO`. `vers.sh`: `-O0` `y=1`, gli altri quattro `y=0`.
- Forma più vera, `ct4`: un parametro `EN=0` che lascia il reset sempre attivo; noi `y=0`, `z=7`, `-O0` dà 9. Lo stesso `ct1`, `ct5`, `cs1`, `cs3`, `cs4`. In `ct2`, `cs2`, `cs5` la NOTA c'è.
- Serve `FRONT_PLAIN=all` per vederlo: il giudice normale dice "0 differenze".
- **Causa.** Verilator ha già tolto il processo, o quel segnale dalla sua lista, prima del passo `active`: nessuno lo guarda più.
- **Correzione (non provata).** Cercare nell'albero della sorgente i processi e i segnali spariti, e scrivere la NOTA per le loro variabili. È lo stesso rimedio di F8: tutto quello che Verilator toglie prima di `active` va cercato lì.

## F2. MEDIO: RAM grandi azzerate da un ciclo

`st1.sv`: `logic [7:0] m [0:131071]; initial for (int i=0;i<131072;i++) m[i] = 0;`
- `tools/j.sh st1` -> `FERMATO: ... too many steps, or a loop whose number of rounds is not constant`.
- `T=/tmp/rev_g12p12_a/old tools/j.sh st1` -> `0 differenze`. Lo stesso con 81.920 e 98.304 posti. Si ferma già a 80.000; con 65.536 (`st2`) passa.
- `PIANO.md` righe 147-148 dice che si ferma con "più di 131.072 posti": ora non è vero.
- **Causa.** `self.steps` serve a due cose: conta i passi (limite `MAX_STEPS`, 400.000) e, con l'ultimo cambiamento, numera anche le scritture in `note()`.
- **Correzione, provata in `fix`.** Un contatore a parte per `note`, `seen` e `last`: `st1` torna a 0 differenze.

## F3. MEDIO: la variabile del ciclo in comune

`pv15.sv`: `integer i` del modulo, usata dal ciclo di reset (con il fronte) e da un codificatore di priorità (`always @*`), più un sommatore a catena fatto con `generate` in un altro modulo.
- `tools/j.sh pv15` -> `FERMATO: pv15.i: written both on a clock edge and by a combinational process`.
- `pv12` -> `FERMATO: pv12.k: bits 0 to 31 are driven by 2 processes`. Anche `pv6`, `pv10`, `pv13`.
- Senza il sommatore lo stesso circuito passa (`pv14`). È Verilog comune e non sta nella sezione 3 del piano. È quello che resta del rilievo 2 della lettura 11.
- **Correzione, provata in `fix`.** In `private()` togliere la condizione che chiede un solo processo scrittore: contano solo le variabili che il processo legge davvero da fuori. I cinque circuiti danno 0 differenze.

## F7. MEDIO: la NOTA vale per tutte le variabili con lo stesso nome corto

`nb1.sv` ha due moduli senza rapporto: `start` è il circuito di F5, `other` ha uno scorrimento con una NOTA vera. Tutti e due hanno un'uscita `y`.
- `P= tools/j.sh nb1` -> `VERILATOR HA DUE RISPOSTE: ... output p`, con sole NOTE di righe dell'altro modulo.
- `nb3.sv` è lo stesso con l'altra uscita chiamata `y2` -> `DUE RISPOSTE SENZA AVVISO`. Un nome cambia il giudizio.
- `T=/tmp/rev_g12p12_a/old P= tools/j.sh nb1` -> `DUE RISPOSTE SENZA AVVISO`: prima il giudice lo vedeva.
- `nb4`/`nb5` (il circuito di F1 con un omonimo, e senza): con l'omonimo l'esito passa da `DIFFERENZA` a `NESSUN MODELLO DI VERILATOR DÀ IL NOSTRO VALORE, E TUTTI HANNO UN ERRORE LÌ`, che è falso. Resta un esito da guardare a mano, quindi non passa in silenzio.
- **Perché MEDIO.** Nel primo caso il nostro valore è comunque quello di un Verilator; si perde l'avviso, non si nasconde un valore sbagliato.
- **Correzione, provata da sola in `tmp/r2`.** (Altri 13 circuiti, quasi tutti con NOTE, danno lo stesso esito di prima.) Fra gli omonimi tenere quelli scritti da un processo che sta sulla riga della NOTA, e tutti solo se non ce n'è: `near = about & written(lines.get(line, ())); about = near or about`. `nb1` torna "senza avviso" e `nb4` torna "DIFFERENZA".

## F6. BASSO: tempo di `always_equal`

Due linee di ritardo uguali, con una divisione fra le due uscite. Secondi ora / prima: 256 registri 6,4 / 3,8; 512 15 / 5,5; 1.024 36 / 7,3; 2.048 più di 95 / 8,2. Ogni giro separa un solo passo, quindi il tempo cresce col quadrato. Una linea sola è veloce (`af1280`, `af2560`). Non è codice comune. Correzione (non provata): un numero massimo di giri, poi la NOTA.

## Passi della skill

**Pre-Landing Review: 8 issues (4 critical, 4 informational)** ("critical" = F1, F4, F5, F8).
**Gate edits: none**: sola lettura.

- Fatti: diff contro la base `13de50bb` e poi tutto il traduttore; lettura completa; casi limite; controlli allentati dal cambiamento; il passaggio dello specialista `cross-cutting` (l'unico presente), fatto da me.
- Non fatti:
  - gli script di avvio, di registro e di telemetria di gstack: scrivono nella cartella personale, fuori dalla mia, e gstack non è installato lì;
  - base e commenti della pull request, `git fetch`, `gh`: non c'è una pull request e i servizi esterni sono vietati dall'incarico;
  - Codex: non installato;
  - agenti specialisti separati: vietati dall'incarico;
  - applicare le correzioni al progetto: vietato; provate solo nelle mie copie.
- Una volta ho usato `ps aux`, che le regole della skill vietano. Non ho stampato segreti.

## Cosa ho verificato / cosa NON ho verificato

**Verificato**
- 167 circuiti scritti a mano (contate le varianti dello stesso circuito), fra cui 29 su forme del linguaggio e 9 progetti Verilog classici. Fuori dai rilievi: uguali, con NOTA, fermati per una forma scritta nel piano, o rifiutati da Verilator.
- Le parti dell'ultimo cambiamento: posizioni costanti oltre la fine, latch privati, nomi come `q_1`, fili letti fra due scritture, note sulle divisioni, compilazione in pezzi (due circuiti da 3.000 registri, 0 differenze).
- Circuiti a caso, con `FRONT_PLAIN=all`:
  - forme comuni (`g_idiom`): 102; 2 "diverso", tutti e due scritture oltre l'ultima parola, che `guarded.py` dà uguali;
  - primo istante (`g_start`, `g_start2`), sulla copia `fix`: 330 e 368; 5 "senza avviso", tutti della causa di F4 o F5;
  - circuiti noti cambiati a caso (`mutate.py`): 1.966 in due prove lunghe, di cui 978 rifiutati da Verilator. Degli altri: 755 uguali, 95 due risposte con NOTA, 134 fermati, 1 "diverso" (da lì F1), 1 "senza avviso" (da lì F8), 2 troppo lenti. I due lenti non sono codice vero: la modifica a caso ha fatto un ciclo senza fine, o scrive dati dentro l'indice del ciclo. I motivi delle 134 fermate non li ho guardati uno per uno.
- `by_hand.py`: 11 circuiti, 1.200 prove l'uno, 0 differenze.
- I numeri dei documenti che ho rifatto sono giusti (6.304 casi noti, 87 generatori, righe dei file di `front`, 1.763 righe di prove), tranne il limite di 131.072 (F2).

**Non verificato**
- L'elenco dei casi noti e le prove lunghe: vietati dall'incarico. Quindi le correzioni di prova sono state viste solo sui circuiti di questo report.
- ChiBench dal posto 4.000 in poi: esame chiuso, non aperto.
- `vers.sh` su ogni variante: l'ho fatto su `in10`, `in11`, `in15`, `in16`, `cw1`, `cw4`, `ct1`, `ct3`, `md6`, `md7`; per le altre c'è solo il giudice.
- Non letti per intero: `bench.py` dopo la riga 260, `by_hand.py`, `guarded.py`.
- Quanto spesso F1, F4, F5 e F8 si trovano nel codice dei clienti: non ho dati per dirlo.
