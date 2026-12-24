> **Rilievi ancora aperti (24/12/2026).** Rapporto salvato così come l'ha scritto il revisore. Critici e alto rifatti da chi scrive il codice su un circuito ciascuno: ci sono. Medi e bassi non ancora ricontrollati. Niente è ancora corretto in `front/`. I file citati in `/tmp/rev_g11_a/` sono in `lab/rtl-fpga/traduttore-radice/casi/round11/reviewer_a/`.

# Giro 11, revisore A: traduttore da Verilog a FNX-IR (commit `70f3ff82`)

## Esito: NON PULITO

Due errori critici provati. Hanno la stessa origine: **una tabella costante letta al tempo zero vale 0**. Il traduttore dà il valore sbagliato e non lo dice.
Ci sono dalla prima versione del traduttore (`9b9c01a7`): i dieci giri prima e le corse a caso non li hanno visti, perché nessun generatore scrive quella forma.
Ho provato una correzione per tutti e due: regge.

| Voto | Quanti | Quali |
| --- | --- | --- |
| CRITICO | 2 | C1 `initial` che legge una tabella; C2 processo che parte dal bit di una tabella |
| ALTO | 0 | |
| MEDIO | 5 | M1 array di latch; M2 nome del clock; M3 ordine fra due scritture non segnalato; M4 reset preso per clock; M5 manca la misura di quali righe sono provate |
| BASSO | 5 | B1 fermate su forme normali; B2 `integer` in comune; B3 fermate dentro `initial`; B4 nomi sbagliati accettati; B5 frasi del piano |

Fuori da questi: 4 cose "a parte" (Verilator stesso cambia risposta) e l'elenco degli specialisti.

## Cosa ha verificato / cosa NON ha verificato

**Verificato**, con il codice del commit salvo dove è scritto "copia corretta". Due giudici: il banco del progetto e uno mio (`/tmp/rev_g11_a/mine.py`), che legge il testo del FNX-IR
con un programma suo e lo confronta, solo sulle uscite, con il Verilator di un cliente. Se c'è una differenza il mio riprova in 6 modi: normale, `-O0`, `-O3`, variabili pubbliche, `--x-initial 0`, senza `life-post`.

| Prova | Circuiti | Uguali | Fermati | Diversi | Due risposte | Altro |
| --- | --- | --- | --- | --- | --- | --- |
| Scritti a mano (`h/*.sv`) | 264 | 200 | 35 | **11** (tutti C1 o C2) | 7 | 2 guasti (M2), 1 in parte (B2), 1 scusato (regola R4), 7 rifiutati da Verilator |
| `init` (mio): valori al tempo zero, codice del commit | 9 | 0 | 2 | **7** (C1) | 0 | |
| `init`, copia corretta | 158 | 154 | 4 | 0 | 0 | |
| `zero` (mio): che cosa parte alla prima valutazione, copia corretta | 151 | 131 | 2 | 0 | 15 | 3 rifiutati |
| `wild` (mio): liste di eventi qualsiasi, `=` e `<=` mescolati, latch | 891 | 849 | 13 | 0 | 27 | 2 rifiutati |
| `mom2` (mio): 39 modi di scrivere, 5 percorsi, 20 modi di leggere | 1.318 | 1.150 | 159 | 0 | 9 | 963 dei 1.150 solo con il banco del progetto |
| `memo` (mio): memorie, anche con più processi che scrivono | 305 | 231 | 46 | 0 | 28 | |
| `memq` (mio): memorie, un solo processo per memoria | 455 | 448 | 3 | 0 | 4 | |
| `hier` (mio): moduli, pacchetti, struct, fifo, fsm, arbitri | 397 | 397 | 0 | 0 | 0 | |
| `expr` (mio): 26 espressioni per circuito, fino a 140 bit | 412 | 412 | 0 | 0 | 0 | 74 solo con il mio giudice |
| Circuiti dei generatori del progetto, con i clock che darebbe un cliente (M4) | 201 | 172 | 29 | 0 | 0 | |
| Famiglia PicoRV32 e PicoSoC | 10 | 10 | 0 | 0 | 0 | nel mio giudice si muovono pochi bit: prova debole |

- Tempo: circa 2 ore e mezza di macchina (91 minuti di cicli in sottofondo contati dai registri, il resto STIMATO dalle prove in primo piano).
- Vecchi controesempi dei giri 9 e 10 e loro varianti: le correzioni reggono, tranne quella sui nomi dei porti, che è a metà (M2).
- Quali righe del traduttore vengono eseguite dalle prove del progetto (M5).
- Correzioni provate (`findings/correzioni_provate.diff`), aggiunte una alla volta. Casi noti, tutti con l'esito atteso: 285 con le sole M1 e M2, 399 con anche C1 e C2, 57 con tutte; in più tutti i 140 che hanno un `initial`
  con parametri, una tabella o un latch, con tutte meno M3. Con i generatori `moments`, `corners`, `clocks`, `order`: 220 circuiti, 0 diversi. Dopo M3, l'ultima, ho rifatto solo i suoi circuiti, 57 casi noti e 200 grafi.
- Righe del piano rifatte: somme della tabella in cima, 12.204 combinazioni, 3.338 e 3.403 casi noti, 62 circuiti del giro 10, righe dei file, 5,6%, 1,23 su 1.000: **giuste**.

**NON verificato**
- I numeri delle corse su GitHub (uguali, fermati, tempi): gli strumenti GitHub erano vietati. Ho controllato solo che le somme tornino.
- L'esame e ChiBench: vietati, non aperti.
- Tutti i 3.403 casi noti con la copia corretta: ne ho fatti circa uno su cinque. Vanno rifatti tutti.
- `cost.py` e `test_graph.py` non li ho letti (il secondo l'ho fatto girare), quindi le istruzioni FNX-W contate nel piano (-31%, -29%, -17,6%) non le ho rifatte. Dei rapporti 17 e 18 ho cercato solo le parti che mi servivano.
- Gli errori messi apposta dal progetto (`mutants.py`) non li ho rifatti; con 12 errori miei su un `uart_tx` il mio giudice, che vede solo le uscite, ne ha visti 7.

## CRITICI

### C1. Un `initial` che legge una tabella costante trova 0
File: `findings/C1_tabella_initial.sv` (anche `C1b`, tabella passata come parametro, e `C1c`, registro).

```
localparam logic [7:0] T [4] = '{8'h01, 8'h22, 8'h33, 8'hf4};
reg [7:0] m [4];
initial for (i = 0; i < 4; i = i + 1) m[i] = T[i];
```
Comando: `python3 -I front/check.py findings/C1_tabella_initial.sv tab - clk=2`
Risultato: `memory tab.m[0]: ours 0x0, Verilator 0x1 / m[1]: ours 0x0, Verilator 0x22 / m[2]: 0x33 / m[3]: 0xf4`.
Il mio giudice: diverso in tutti e 6 i modi di Verilator. In `C1b` la memoria è in sola lettura e il valore resta sbagliato per sempre (399 tick su 400).

- **Quando succede:** `m = T;`, `reg [7:0] m [4] = T;`, `m[i] = T[i]` in un ciclo, `r = T[i]` con `i` variabile, tabella passata da un parametro. `r = T[2]` con il numero scritto va bene.
- **Quanto è normale:** è il modo solito di riempire una ROM o una memoria da una tabella di parametri. Con il mio generatore `init` sono sbagliati 7 circuiti tradotti su 7.
- **Riga:** `front/netlist.py:165`, `r = g.const(0, w) if op == "ref" else self.constant_element(...)`. Un elemento in posizione costante diventa un nodo `ref` (`front/execute.py:108`), e lì ogni `ref` vale 0.
  La funzione giusta, `constant_element`, non viene mai chiamata: 0 volte in tutti i 3.403 casi noti.
- **Correzione provata:** se `v` è una tabella, leggere il valore da `init_array`. Con la correzione tutti i file C1 e i 158 circuiti di `init` non danno più differenze.

### C2. Un processo che parte dal bit di una tabella parte una volta di troppo
File: `findings/C2_fronte_da_tabella.sv`

```
localparam logic [3:0] T [4] = '{2,4,3,1};  reg [1:0] p = 2;
always @(posedge clk) p <= d;
always @(posedge T[p][0]) q <= q + 1;
```
Comando: `python3 -I front/check.py findings/C2_fronte_da_tabella.sv vc2 - clk=2`
Risultato: `register vc2.q: ours 0x1, Verilator 0x0`. Il mio giudice: diverso in tutti e 6 i modi, 400 tick su 400. Altri 3 circuiti uguali per forma in `h/g6.sv` (`vc5`, `vc7`, `vc8`).

- **Riga:** `front/netlist.py:694`, `value_before`: cerca solo in `declared_array`, dove le tabelle non ci sono, e quindi risponde 0. Il bit vale già 1, e il passaggio 0 → 1 sembra un fronte.
- **Quanto è normale:** raro nei chip veri. Resta critico perché il valore è sbagliato e nessuno lo dice.
- **Correzione provata:** usare i valori della tabella quando `declared_array` non ha la variabile. Tutti e 4 diventano uguali.

## MEDI

### M1. Un array di latch si ferma, con un messaggio che porta fuori strada
File: `findings/M1b_minimo.sv` (4 righe), `findings/M1_banco_latch.sv` (la forma del banco di registri a latch di Ibex).
Risultato: `FERMATO latarr.m: a loop of logic without a register`. Non c'è nessun anello: è `always @* if (en) m[a] = d;`.
Riga: `find_latches` in `front/netlist.py` guarda solo `p.end.now`, mai `p.end.array_now`.
Correzione provata (6 righe): tutti i miei file con array di latch (7) sono uguali nei due giudici.

### M2. Se il nome del clock comincia con una cifra o con `$` il traduttore muore
File: `findings/M2_nome_clock.sv` (`\1clk `, `\$clk `). Risultato: `ErroreFnx2("nome di clock '1clk' non valido")`, esito "guasto".
È la correzione dei nomi del giro 10, rimasta a metà: `front/netlist.py:70` lascia passare nomi che `fnx2._NOME_CLOCK` rifiuta. È MEDIO e non ALTO perché nomi così sono rari.
Correzione provata: mettere `_` davanti. I file passano nei due giudici, anche con un reset che si chiama `\$rst `.

### M3. Due processi che scrivono lo stesso elemento: il banco dice "uguale" e tace che dipende dall'ordine
File: `findings/M3_due_scritture.sv`: un `always` scrive `m[a] <= d`, un altro azzera la memoria con un ciclo.
Risultato: il banco dice `0 differenze (5 registers...)` e basta. Il mio giudice: ogni Verilator di un cliente dà un altro valore (124 differenze in 400 tick); solo quello con le variabili pubbliche dà il nostro.
Lo standard non dice chi scrive per ultimo, quindi **il valore non è un errore nostro**. L'errore è la frase della regola R2: "Quanti valori dipendono da quest'ordine è scritto accanto al risultato". Per due scritture con `<=` non è vero:
`raced` (`front/netlist.py:464` e `654`) conta solo i fili scritti con `=` e letti da un altro. Con `memo` è successo in 24 circuiti su 305. `FRONT_PLAIN` lo vede, ma nella corsa nuova girano senza i casi noti e 62.204 circuiti a caso su 90.408.
Correzione provata: contare anche le variabili con gli stessi bit scritti da due processi sullo stesso fronte. Dei 20 circuiti così che avevo in quel momento ne segna 20; un `uart_tx` normale resta senza nota.

### M4. Il banco prende un reset per un clock
File: `findings/M4_reset_come_clock.sv`. Risultato: `[clk=2@0,rst_n=6@1] 0 differenze`: `rst_n` è trattato come un clock che batte ogni 6 tick.
Succede quando un processo parte da `posedge <registro> or negedge rst_n`. Riga: `front/netlist.py:1043`, `if len(roots) < 2: clocks |= set(roots)`.
Quindi la traduzione che userebbe un cliente, con il reset come ingresso normale, non viene provata. Contati: 14 circuiti su 60 di `clocks`, 18 su 60 di `order`, 22 su 60 di `corners`; 3 su 172 nel codice di altri.
Ho rifatto 201 di questi circuiti con i clock giusti: 172 uguali, 29 fermati, **0 diversi**. Oggi quindi non nasconde errori che io abbia trovato, ma lascia un buco nella prova.
Proposta (non provata): provarli in tutti e due i modi, o togliere dai clock gli ingressi che nel processo sono letti come livello.

### M5. Nessuno misura quali righe del traduttore sono state provate
Ho registrato le righe eseguite da tutti i 3.403 casi noti e da 2.263 circuiti degli 11 generatori del progetto (`cov.py`, `uncov.py`).
Su 1.954 righe, 62 non girano mai: 16 le usa solo il banco, 11 sono solo messaggi di fermata, **35 sono codice che traduce e che nessuna prova ha mai toccato**. `constant_element`, la funzione che C1 doveva chiamare, è fra queste.
Guardando i pezzi di riga (`covi.py`) si vedono anche la metà mai eseguita della riga 165 (C1) e quella della riga 694 (C2). **Ho trovato i due critici partendo da questa lista**, dopo più di 2.000 circuiti a caso senza un errore.
Quindi il criterio 5.1 ("0 diversi su tanti circuiti") non basta: 90.000 circuiti che non scrivono una forma non la provano. Proposta:
1. ogni riga che traduce ha almeno un caso noto, o si toglie, o diventa una fermata;
2. un generatore per i valori al tempo zero (`gen/init.py` e `gen/zero.py`, già scritti, in `/tmp/rev_g11_a/gen/`).

## BASSI

- **B1. Fermate su forme normali**, tutte con un messaggio:
  - struct non impacchettata (`assignment to a STRUCTSEL`);
  - memoria di 4096 × 32 bit con il ciclo di reset (`array ... written in too many ways`);
  - ROM di 8192 × 16 bit riempita da un `initial`: il limite è 65.536 bit;
  - `const logic [7:0] T [4]`, con il messaggio sbagliato "its type is not made of bits";
  - `$test$plusargs`, `$time` e `$urandom` usati solo per i messaggi; `$countbits` e `$isunknown`; array non impacchettato copiato in un vettore; `for (i=0; i<=len; ...)`.
  - File `findings/B1_*.sv`, gli altri in `h/d1.sv` e `h/f1.sv`. Il piano nella sezione 3 non le elenca.
- **B2. Un solo `integer i` usato da un `always` con clock e da uno senza** manda il circuito in "in parte" (`NOT COMPARED 1: lruc.i`), quindi l'esame non lo conta. File `findings/B2_lruc.sv`. Proposta: un indice di ciclo che nessuno
  legge fuori dal processo non va confrontato.
- **B3. Due fermate dentro `initial`:**
  - `q[3:0] <= 4'h7;` si ferma con "initial value that is not a constant": `replace_ref` cerca i nodi `ref`, ma lì sono `keep`. Correzione provata, passa.
  - Una funzione chiamata in un ramo che dipende da una tabella si ferma con "reads ... before it has a value". Correzione provata: risolve il file minimo e uno dei due circuiti a caso, l'altro si ferma ancora.
- **B4. `check.py` accetta nomi che non esistono.** `check.py okk.sv okk - clkk=2` e `check.py okk.sv okk nores clk=2` rispondono "0 differenze": con il clock scritto male il circuito passa dal modo generale e si prova un'altra traduzione.
  Nei casi noti non è mai successo (624 righe con un clock, 0 nomi sbagliati). Proposta: fermarsi se il nome non è un ingresso.
- **B5. Frasi e numeri del piano:**
  - Sezione 2: "valori iniziali sono già decisi da Verilator". Falso: gli `initial` li esegue `netlist.py` (`start`), ed è lì che c'è C1.
  - Sezione 5.1: gli errori rimasti "erano tutti dello stesso tipo", quale valore si vede a metà dell'istante; sezione 6: "tutte nei clock e nei reset". C1 non è di quel tipo.
  - Regola R4: il numero di circuiti con valori scusati "è scritto accanto al risultato". La tabella in cima non lo riporta, e nemmeno quanti dipendono dall'ordine (R2).
  - Sezione 5.1: "12.204 circuiti, uno per combinazione, **non a caso**". Le combinazioni ci sono tutte, ma in 6 modi di scrivere su 18 (`fall`, `other`, `reset`, `reset_inside`, `memory`, `two`) la scelta fra `=` e `<=` è a caso, e in
    `reset_now` è a caso il fronte. Con due semi una combinazione può avere due volte la stessa scelta.
  - Sezione 6: con 0,7 s a circuito e 4 processori, 45.000 circuiti sono 131 minuti, non "circa 100"; 12.204 sono 36, non "circa 50".

## A parte: Verilator stesso dà due risposte (non sono errori del traduttore)

1. **Clock invertito con un filo** (`findings/P1_clock_invertito.sv`: `wire clk_n = ~clk; always @(posedge clk_n) n <= n + 1;`). Con le variabili pubbliche e con `-O0` Verilator vede un fronte all'inizio, come noi. Verilator normale e `-O3` no, e il
   contatore resta sfasato di 1 per sempre. Con un reset sincrono il risultato è uguale. È una forma molto normale: senza `FRONT_PLAIN` il banco dice "uguale" senza nota. È della stessa famiglia di `icg_first_edge` del giro 10. Il piano dichiara il limite sulla prima valutazione, ma non dice che l'effetto può restare.
2. **Ordine fra processi.** `wild` e `mom2` hanno 36 circuiti con due risposte: il nostro valore è quello delle variabili pubbliche, e il Verilator normale di un cliente quasi sempre ne dà un altro. In 3 il banco non scrive nessuna nota: sono del tipo 1.
3. **Due scritture dello stesso elemento** (M3): 28 circuiti di `memo`, 4 dei quali con la nota.
4. **Prima valutazione** (`zero`): 15 circuiti, tutti senza nota.

La causa comune è che l'ordine e i valori di partenza si leggono dalla corsa con `--public-flat-rw`, che non è quella di un cliente. Idea da valutare, non provata: leggerli da una corsa senza variabili pubbliche, o scrivere una nota
quando un processo parte alla prima valutazione.

## Scopo e piano (sezioni 1.5 e 3 della skill)

`Scope Check: CLEAN`. Il commit fa quello che dice: correzioni del giro 10, due generatori nuovi, casi noti, piano. Diff letto per intero: codice, piano, corsa, rapporti e i 62 circuiti di `casi/round10` (di quelli con righe molto lunghe solo i primi 420 caratteri per riga).

| Voce del piano | Stato |
| --- | --- |
| Correzioni del giro 10 | FATTO, tranne i nomi dei clock (PARZIALE, M2) |
| `gen_moments`, `gen_corners`, 62 casi in `known.tsv` | FATTO |
| Regola R2 "scritto accanto al risultato" | PARZIALE (M3) |
| Almeno un quinto dei circuiti a caso con il Verilator di un cliente | FATTO nella corsa nuova: 28.204 su 90.408, il 31% |
| Numeri della quarta corsa, esame, chip interi | NON FATTO, il piano li mette dopo |

`Gate edits: 4 listed, 4 read, 0 findings`. Strumento `gstack-gate-diff` eseguito su una copia. Il più delicato è `helper` in `bench.py`, che non segnala le variabili `__V...`: ho provato registri miei con quel nome e vengono confrontati lo stesso.
I due critici passano anche il controllo `gstack-review-precision gate` (2 su 2 confermati).

## Cosa dice ogni specialista

| Specialista | Esito |
| --- | --- |
| Cross-cutting | C1, C2: due punti del codice trattano una tabella come se fosse un registro ancora a 0 |
| Testing | M5; nessun generatore scrive un `initial` che legge una tabella |
| Testing-reliability | M4, B4 |
| Reliability | M2: il programma muore invece di fermarsi con un messaggio |
| State-machines | M3 (chi scrive per ultimo), M1 (latch non riconosciuti) |
| Targeted | C1 e C2 provati anche sulle versioni `9b9c01a7` e `3b92586d`: c'erano già |
| API-contract | M2, B4: nomi dei porti e dei clock |
| Security | Nessun rilievo. Il workflow ha solo `contents: read`, nessuna chiave, non parte da pull request; ricerca di segreti nel diff: niente |
| Performance | Nessun rilievo bloccante. Una ROM di 1.024 parole riempita da un `initial` diventa 2.057 operazioni invece di una memoria |
| Maintainability | Righe molto lunghe con più istruzioni: la misura per righe ne nasconde metà, per questo ho misurato anche i pezzi di riga |
| Simplification | Consiglio: `constant_element` e una parte di `whole` non sono mai eseguite: o un caso noto o via |
| Data-migration | Non si applica: niente basi di dati |
| Design, commenti dei bot, pagine | Non si applicano: niente interfaccia; GitHub vietato |
| Voce esterna (Codex) | Non installato, e altri agenti erano vietati: **manca**, la deve dare chi mi ha lanciato |

Punteggio della skill: 10 − (2 critici × 2) − (10 altri × 0,5) = **1 su 10**.

## Prossimo passo consigliato

1. Correggere C1 e C2 (`findings/correzioni_provate.diff`), aggiungere `init` e `zero` ai generatori e i file di `findings/` ai casi noti.
2. Rifare tutti i casi noti e una corsa con semi nuovi: quella con il codice di `70f3ff82` ha dentro C1 e C2, anche se finisse a 0.
3. Non aprire l'esame prima.

File: controesempi e correzioni in `/tmp/rev_g11_a/findings/`; generatori in `/tmp/rev_g11_a/gen/`; registri con i semi in `/tmp/rev_g11_a/log/`. Il repository non è stato toccato.
