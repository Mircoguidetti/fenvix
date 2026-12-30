# traduttore-radice (24/12/2026)

Piano: `docs/rtl-fpga/traduttore-radice/PIANO.md`. La strada è cambiata il 24/12: un lettore solo del Verilog, Verilator.

## La strada nuova: `front/` (codice in inglese)

Prima di tutto `source /home/claude/strumenti/ambiente.sh` (li mette lì `lab/rtl-fpga/installa.sh`).

| Comando (da `front/`) | Cosa fa |
| --- | --- |
| `python3 -I check.py FILE.v TOP RESET\|- CLOCK=PERIODO` | traduce un circuito e lo confronta con Verilator |
| `python3 -I known.py [PARTE/PARTI] [PROCESSI] [write]` | rifà tutti i casi noti (`casi/known.tsv`) e stampa quelli con un esito diverso da quello scritto |
| `python3 -I fuzz.py QUANTI SEME [PARTE/PARTI] [PROCESSI] [GENERATORE]` | circuiti a caso, nove generatori (a turno: decide il seme) |
| `python3 -I public.py ELENCO.tsv CARTELLA` | un elenco di file scritti da altri |
| `python3 -I sample.py RACCOLTA/CARTELLA DA-A SEME LAVORO` | un lotto a caso di una raccolta intera, un modulo per file; `exam.py REGISTRO...` fa i totali senza doppioni |
| `python3 -I mutants.py QUANTI SEME [PARTE/PARTI] [PROCESSI] [FILE.v,ALTRO.v TOP]` | errori messi apposta nella traduzione: il banco li deve vedere |
| `python3 -I regress.py [PARTE/PARTI] [PROCESSI]` | le prove a caso di N5 (`n5-clock/fuzz/esiti`): quello che oggi passa deve passare |
| `python3 -I test_bounds.py [QUANTI] [SEME]` | i limiti che `graph.py` legge dalle condizioni, e quello che `decided` (`execute.py`) dà per già deciso, contro tutti i valori possibili |
| `python3 -I test_graph.py [QUANTI] [SEME]` | le semplificazioni di `graph.py` contro le operazioni semplici, su espressioni a caso |
| `python3 -I blind.py [PARTE/PARTI] [PROCESSI] [FORMA...]` | ogni forma di confronto con ogni altra, sbagliata al limite o persa: dice quali sbagli il banco non vede |
| `python3 -I unseen.py QUANTI SEME [PARTE/PARTI] [PROCESSI]` | fino a 24 sbagli in ogni circuito noto (confronti, somme, riporti, scelte, ordine delle scritture): dice quali il giudice non vede senza dirlo, e in che stato si vedrebbero |
| `python3 -I misread.py [memory] QUANTI SEME [PARTE/PARTI] [PROCESSI]`, o `FILE.sv:TOP` | quattro sbagli per circuito nell'albero che il traduttore legge, con il C++ di Verilator giusto: il giudice intero li deve vedere tutti (`EXCUSED`: lo ha scusato). Con `memory` solo circuiti con un array di più di 64 parole |
| `python3 -I proof.py FILE.sv:TOP [CLOCK]` | la dimostrazione da sola: l'ultimo albero di Verilator contro la nostra rete, per tutti gli stati |
| `python3 test_proof.py [SECONDI] [SEME]` | le regole con cui la dimostrazione scrive le due parti, contro le operazioni semplici del risolutore, su espressioni a caso |
| `python3 test_log.py [SECONDI] [SEME]` | le scritture di un array, che i due rami di un `if` tengono in comune, contro liste semplici |
| `python3 test_lanes.py QUANTI SEME [GENERATORE]` | ogni circuito tradotto due volte, con le corsie degli array lette una per una e con le righe intere: le due reti devono dare gli stessi valori per 2.000 tick |
| `python3 test_folded.py [SECONDI] [SEME]` | quello che un processo rilegge da un array dopo molte scritture, anche a posti che cambiano e su strade diverse, contro un array di numeri di Python |
| `python3 test_values.py [SECONDI] [SEME]` | i pezzi di un vettore scritti in qualunque ordine, riletti e uniti dai rami di un `if`, contro numeri di Python. `FRONT_WIDE=4` davanti a un altro comando usa quella strada anche per i vettori piccoli |
| `bash solver_install.sh` | il risolutore che dice al banco che cosa provare, in una cartella sua |
| `python3 -I starts.py [PARTE/PARTI] [PROCESSI]` | ogni modo di dare un valore all'accensione, di guidare quel filo e di leggerlo: nessuna doppia risposta senza avviso |
| `python3 -I past_end.py QUANTI SEME [PARTE/PARTI] [PROCESSI]` | scritture a posizioni a caso: dice se manca l'avviso su una che può finire oltre la fine (qui il confronto con Verilator non può vedere niente) |
| `python3 -I other_simulator.py known [PARTE/PARTI] [PROCESSI]`, o `fuzz GENERATORE DA A`, o `FILE.sv:TOP` | il circuito tradotto contro Icarus 12, un secondo simulatore (`ICARUS=CARTELLA`, scompattato dal .deb): dove il valore è un altro ci deve essere un avviso, o una riga con il motivo in `casi/other_known.tsv` |
| `python3 -I variants.py [PARTE/PARTI] [PROCESSI]` | ogni caso noto con due risposte, messo dentro un altro circuito: l'avviso ci deve essere ancora |
| `python3 -I variants.py PARTE/PARTI PROCESSI memory QUANTI SEME` | casi noti con un registro trasformato in un elemento di una memoria: devono restare giusti, o avere l'avviso |
| `python3 -I standard_check.py TIPO DAL_SEME AL_SEME` | la stessa cosa scritta due volte a caso, la seconda senza dubbi per lo standard (diciassette tipi, o `all`; `turn`, dalla quarantaseiesima lettura, sono le scritture nei cicli delle funzioni): dove Verilator non dà lo stesso ci deve essere l'avviso |
| `python3 -I typed_check.py TIPO DAL_SEME AL_SEME` | circuiti a caso su vettori, strutture, array ed elenchi, con i valori giusti calcolati dal programma stesso secondo lo standard, senza simulatori (`logic`, `registers`, `wide`, o `all`) |
| `python3 -I table.py [PARTE/PARTI] [PROCESSI] [FILE...] [-v] [-copies]` | (con `-copies`: ogni riga con un `localparam` in due copie con numeri diversi) le tabelle di `casi/tables/`: ogni forma in ogni posto del linguaggio, una riga per circuito, `quello che viene prima del modulo ||| quello che c'è dentro`, dove `y` è la forma ed `e` il valore giusto, 16 bit: dove il valore non è quello ci deve essere l'avviso |
| `python3 -I by_value/constants.py DAL_SEME AL_SEME` (anche `running.py`, `functions.py`; `J=` processi) | espressioni a caso in tutti i posti dove serve un numero, mentre il circuito gira, e dentro le funzioni; il valore giusto lo calcola il programma secondo lo standard |
| `python3 -I scale.py grid PRIMA QUANTE LATO [PROCESSI]` | griglie scritte in tanti modi da `gen_grid.py`, ognuna con LATO, 2 LATO e 4 LATO celle per lato: `SLOW` se il tempo o la memoria crescono più delle celle, `STOP` se solo una misura si ferma |
| `python3 -I scale.py loops PRIMA QUANTE LATO [PROCESSI]` | lo stesso per i processi con cicli su righe e quadrati di posti di `gen_loops.py` (allocatori, code, accumulatori, `break`, posti che cambiano); piccoli li giudica `fuzz.py QUANTI SEME 0/1 PROCESSI loops` |
| `python3 -I scale.py [PARTE/PARTI] [PROCESSI] [FAMIGLIA...]` | 104 famiglie di circuiti a tre misure (parti da 0), ognuna il doppio della prima: `SLOW` se il tempo della traduzione o degli avvisi cresce come il quadrato, o se la più grande passa 1 GB di memoria e la memoria cresce più del doppio |
| `python3 -I covered.py [PROCESSI] [GENERATORE QUANTI SEME]...` | i pezzi del traduttore che nessun circuito ha mai usato (traduce soltanto) |
| `python3 -I cost.py FILE.v TOP CLOCK=PERIODO` | istruzioni nel motore, traduttore di oggi contro nuovo |

Ogni circuito uguale si confronta anche con Verilator lanciato come farebbe un cliente (senza variabili pubbliche), solo sulle uscite; `FRONT_PLAIN=0` lo spegne. Se i due Verilator non sono d'accordo e il
traduttore non ha dato un avviso, l'esito è `unwarned` e conta come errore.

`tree.py`, `execute.py`, `graph.py`, `schedule.py` (l'ordine dei processi, letto dall'albero di Verilator), `moment.py`, `netlist.py`, `cxx.py` (gli errori del C++ di Verilator, letti dal suo ultimo albero), `early.py` (le divisioni che Verilator ha già tolto quando il suo albero si legge) e `standard.py` (dove Verilator, e noi con lui, non fa quello che dice lo standard: solo un avviso), `position.py` (dove cade un indice, per lo standard e per Verilator) e `mixed.py` (una variabile metà registro e metà filo) sono il traduttore; `bench.py`, `check.py`, `solver.py` (i limiti di ogni confronto, con Bitwuzla) e `proof.py` (la dimostrazione) sono il giudice.
Due aiuti di `known.py`, dove nessun modello di Verilator può fare da testimone: `by_hand.py` (i circuiti dove sbagliano tutti, con il conto fatto a mano) e `guarded.py` (quelli dove Verilator scrive sopra altre sue variabili, rifatti con una copia della sua libreria che non lo fa).
I generatori scritti qui: `gen_clocks.py` (clock e reset), `gen_order.py` (dove conta l'ordine dei processi), `gen_chain.py` (collega circuiti degli altri generatori).
Due si chiamano per nome: `gen_corners.py` (`fuzz.py QUANTI SEME PARTE/PARTI PROCESSI corners`: `$past`, divisioni negli indici, blocchi spenti, tre clock) e `gen_moments.py`
(`fuzz.py all SEME PARTE/PARTI PROCESSI moments`: tutte le 12.204 combinazioni fra modi di scrivere e di leggere un segnale).

Dalla ventiduesima lettura anche `gen_first.py` (`first`): registri, memorie e fili che partono da una tabella. Dalla venticinquesima anche `gen_idle.py` (`idle`): due clock, latch aperti da uno dei due e processi che partono dai latch. Dalla ventiseiesima anche `gen_beyond.py` (`beyond`): letture che escono in parte dal vettore; e i generatori del lettore a parte (`s_core`, `s_idle`, `s_still`, `s_wide`). Dalla ventisettesima `gen_given.py` (`given`): ogni ingresso può essere un clock, che arriva a ogni uso per catene di fili, latch, porte e registri. Con `ICARUS` nell'ambiente (la cartella dove Icarus 12 è scompattato) `fuzz.py` chiede a `witness.py` chi ha ragione dove tutti i modelli di Verilator sbagliano insieme. I generatori dei lettori della ventisettesima: `hb`, `hc`, `hd` (pezzi di chip veri, anche su due clock), `hs` (flussi e potenze), `hz` (clock letti e non seguiti), `g_d`, `g_e` (clock, latch, fronti), e uno scritto qui, `n_pow`. Dal giro 11 anche `gen_rare.py` (`rare`), `gen_init.py` (`init`) e `gen_zero.py` (`zero`): asserzioni con un'azione, più scrittori, latch con un clock loro, valori al tempo zero. Dalla quarantaquattresima anche `gen_by_zero.py` (`by_zero`): divisioni per uno 0 scritto e numeri con cifre `x` accanto a fili che non cambiano mai. Dalla quarantacinquesima `gen_lanes.py` (`lanes`): corsie di righe larghe tenute in un array, lette e scritte in ogni modo, e `gen_ties.py` (`ties`): processi con una lista dove un segnale non cambia mai.

Dal giro 12 `gen_twice.py` (`twice`, `refused`): tutti i processi di due istruzioni che possono leggere una variabile prima di scriverla. Sono 136.900, un `if` può guardare anche le variabili del processo. `gen_mix.py` (`mix`): tutti i modi di scrivere insieme a tutti i modi di uscire da un `if` o da un ciclo. E i generatori dei revisori (elenco: `REVIEWERS` in `fuzz.py`), in `casi/round12/generators/`
(i nomi sono in `fuzz.py`, `REVIEWERS`). `FRONT_PLAIN=all` confronta anche con Verilator senza ottimizzazioni (`-O0`).

Casi: `casi/known.tsv` è l'elenco con l'esito atteso. `casi/giro8/` e `casi/giro9/` sono i file dei revisori; `casi/clocks/`, `casi/order/`, `casi/chain/` quelli usciti dalle prove a caso.

La corsa su GitHub (`.github/workflows/traduttore-radice.yml`) parte quando cambia `github/corsa.txt`, una riga per prova.

## La prima strada (due lettori, superata)

- `casi/forme/`: i 26 file della sezione 5.1 (14 forme note, la 15ª, un caso in più). Top, reset e clock in `sonda/lista.txt`.
- `casi/aperte/`: le forme trovate dalle revisioni, con le attese scritte nella sezione 5.1 del piano.
- `casi/revisori/`: tutti i Verilog scritti dai revisori nei 5 giri, per rifarli come prova in più. Molti sono giusti o si
  fermano: non sono tutti errori.
- `sonda/`: codice **provvisorio** usato per scrivere il piano e corretto dai revisori fino al giro 6. Non è il codice finale: non
  segue ancora tutte le regole del piano (nomi leggibili, `full_case`, nomi dentro un `generate`). `prova.py` confronta un file con
  Verilator sul file originale; `radice.py`, `radice2.py` sono i passi 1-5; `tabella.py` è il passo 2 (indici, blocchi tolti,
  estensioni di segno letti dall'albero di Verilator); `innesto.py` lo attacca alla copia del convertitore; `regressioni_n5.py`
  rifà con questa strada i casi a caso di N5 che oggi passano. File aggiunti dopo il giro 6 (in inglese): `normalize.py` prepara il testo unico
  (`` `line ``, `full_case`, `'0`/`'1` senza tipo, `:+`), `four_state.py` fa i conti a quattro valori, `constant_x.py` guarda i parametri con cifre X,
  `case_items.py` trova i `case` che circt crede completi, `initial_values.py` i valori iniziali con `z`, `real_values.py` i numeri con la virgola,
  `bench_generate.py` fa leggere al banco anche i registri dentro un `generate`. File aggiunti dopo il giro 7: `elaboration.py` confronta tutto quello che decide la forma del
  circuito (parametri, larghezze, giri e rami dei `generate`) fra circt-verilog e Verilator; `divisions.py` guarda `x / x`; `unique_if.py` le funzioni con `unique if`;
  `bench_all.py` è il banco nuovo, che confronta tutti i registri a ogni fronte senza fermarsi al primo.
- `casi/indice/`: i 5 file della 18ª forma (indice fuori misura), clock `clk=2`, senza reset.
- `casi/giro6/`: gli 88 file scritti dai revisori del giro 6 su indici e blocchi tolti, una cartella per revisore.
- `casi/expressions/`: i file piccoli delle espressioni che erano sbagliate (potenza, `x / x`, estensioni di segno, cifre X,
  parametri senza tipo, `case` con voci ripetute).
- `casi/constructs/`: un file per ogni costrutto del linguaggio (scritti il 23/12 sera): hanno trovato la 24ª, la 25ª e la 26ª forma.
- `casi/giro7/`: i 61 file dei due revisori del giro 7. `casi/constants/`: costanti che decidono la forma del circuito e divisioni `x / x`.
- `casi/attesi.tsv`: tutti i casi noti con top, reset, clock ed esito atteso; `casi/rifai.py` li rifà e stampa solo quelli cambiati.
- `casi/a-caso/`: sei programmi che scrivono moduli a caso (`genera1.py` indici semplici, `genera2.py` indici difficili,
  `genera3.py` espressioni, `gen_constants.py` costanti, `gen_structure.py` moduli dentro moduli, `generate`, reset, memorie, `gen_parameters.py` parametri e funzioni che decidono la forma) e `corri.py`, che li confronta con Verilator. Il seme decide il modulo: lo stesso numero dà sempre lo stesso file.
- `raccolte/`: programmi della prova piccola sulle raccolte di test scritte da altri (sezione 5.4): `raccolte.tsv` (indirizzi e
  commit), `scarica.py`, `conta.py` (moduli utili, solo Verilator), `pilota.py` (campione), `elenco.py` (un elenco, una
  riga per caso), `rifai.py`, `cc.sh` (non ricompila il runtime di Verilator). I file delle raccolte non sono nel repo.
- `github/`: la stessa prova su GitHub Actions; `prova-uguale.tsv` sono i 180 file con l'esito misurato qui.

Dal 23/12/2026 il codice nuovo si scrive in inglese (regola di Mirco). Quello che c'è già resta com'è: la traduzione è un lavoro a parte.
