# Progetto tecnico della fase 2: compilatore e modello software, primo numero (16/12/2026)

Documento di progetto da far passare da gstack `plan-eng-review` e dal revisore esterno prima di scrivere il codice.
Ogni scelta è numerata (T1, T2, ...); l'esito della revisione va nel registro `docs/rtl-fpga/REGISTRO-GSTACK.md`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, su questa macchina, 16/12):**
  - le memorie dei chip della fase 1: la più grande del Rocket grande è `mem/srams/mem`, 64 bit × 8.192 = 524.288 bit
    (64 KiB); in tutto 848.008 bit di memoria; Rocket piccolo: la più grande 65.536 bit, in tutto 205.154 bit
    (conteggio con `awk` sulle righe `mem` di FNX-IR; uscita salvata in `lab/rtl-fpga/fase2/risultati/verifiche-16-12.txt`);
    solo una memoria supera 32 KiB: `mem/srams/mem` del Rocket grande;
  - i contatori di istruzioni della CPU non sono leggibili qui: `perf_event_open` risponde "No such file or directory"
    (macchina virtuale); `valgrind 3.22 --tool=callgrind` conta le istruzioni eseguite: lo stesso programma con un ciclo
    di 10^6 giri e con 0 giri dà 6.254.730 e 254.554 istruzioni, differenza 6.000.176, circa 6 per giro come il ciclo
    compilato (programma `lab/rtl-fpga/fase2/risultati/prova_perf.c`). È il modo con cui si misurano le istruzioni x86
    di Verilator (T9);
  - `lab/rtl-fpga/dati/risultato_tetti_fase2.txt`, riga 1: Manticore fa 1,71 cicli del core per istruzione x86 nel
    benchmark migliore e 6,29 di media (media geometrica dei 9 benchmark).
- **RIPORTATO senza programma nel repo:** il traguardo "efficienza ≤ 4,81 con 2 µs di scambio, ≤ 4,22 con 10 µs"
  (PIANO-v3 riga 59, "tabella del piano v2"); il programma `soglia_fase3.py` citato dal piano non esiste (`git log
  --all -S soglia_fase3` lo trova solo nei testi). T8 lo ricalcola con un programma nostro.
- **RIPORTATO (AMD, guida di selezione UltraScale+):** VU47P con 270,0 Mb di UltraRAM, 70,9 Mb di Block RAM, 9.024 DSP,
  1.304 K LUT. Blocchi URAM da 288 Kb: circa 960 (STIMATO: 270 × 1024 / 288; la guida non dà il numero).
- **RIPORTATO (letto il 16/12):**
  - Manticore (arXiv 2301.09413, §4.2, §5.1-5.3, §6, tab. 7): parola di 16 bit per usare i DSP, 2.048 registri da
    17 bit (il bit in più è il riporto), pipeline di 14 stadi senza blocchi (il compilatore mette le attese),
    32 funzioni a 4 ingressi per core (tabelle di verità), memoria locale da una URAM rimodellata da 4.096 × 64 a
    16.384 × 16 (cioè 32 KiB: conto nostro; il riassunto letto dice anche "fino a 128 KiB", non chiarito),
    4.096 istruzioni per core, invio di un valore a un altro core con `Send`, modello BSP statico (calcolo, poi
    scambio, un "Vcycle" per ciclo RTL), 225 core a 475 MHz su U200, 2 URAM per core;
  - Parendi (arXiv 2403.04714, sez. 6): lrN = rete a maglia Constellation N × N con N × N − 3 core Rocket grandi
    (FPU e memoria virtuale), generata con Chipyard; lr10 quindi ha 97 core Rocket. Tab. 3: lr10 5,12 milioni di
    istruzioni x86 per ciclo RTL, binario di Verilator di 74 MiB (`lab/rtl-fpga/dati/fase2_ingressi.csv`).
- **NON verificato:** che il nostro Rocket a 64 core sia paragonabile a lr10 (non ha la rete a maglia: è solo un
  ordine di grandezza, T9); il tempo dello scambio tra FPGA (lo misura la fase 3a: fino ad allora il numero è un
  intervallo, come dice il piano).

## Obiettivo (PIANO-v4, fase 2, "Alla fine esiste")
Compilatore nostro, modello C++ del motore ciclo per ciclo, stesso risultato di Verilator sui 3 chip, e il primo
numero: efficienza del compilatore e velocità stimata su 1 e 8 FPGA con lo scambio misurato in 3a. In più (sì di
Mirco del 15/12): il test gratuito del debug, alternativa A del memo `debug-fpga/memo-debug-v4.md`, alla fine della fase.

## Le scelte

### T1. Il motore che il compilatore deve servire (contratto `contratti/ISA.md` v1)
Un core come Manticore, perché è l'unico motore a processori su FPGA con numeri pubblicati e un compilatore statico
(RIPORTATO sopra); le differenze sono scritte e motivate:
- parola di 16 bit con riporto (17° bit), 2.048 registri: come Manticore, per usare un DSP per core;
- istruzioni: `SET` (costante), `ADD`/`ADDC`/`SUB`/`SUBB` (con riporto e prestito, per le somme larghe), `MUL` (16 × 16,
  parte bassa e alta), `AND`/`OR`/`XOR`, `SHL`/`SHR`/`SRA` di una quantità costante, `SLICE` (bit da posizione
  costante), `SEQ`/`SLTU`/`SLTS`, `MUX`, `LUT` (funzione a 4 ingressi da tabella, 32 per core), `LLD`/`LST`
  (memoria locale, `LST` con predicato come operando: niente `PRED`, vedi `contratti/ISA.md`), `FSHR`, `GETC`, `SEND` (valore in un registro di un altro core della stessa FPGA: arriva dopo un numero di cicli del core
  che il compilatore conosce dalla rete, e il compilatore garantisce che quel registro non sia letto prima né scritto
  nello stesso ciclo da altro), `XSEND` (valore per un'altra FPGA, raccolto per lo scambio di fine ciclo e leggibile
  dal ciclo RTL dopo), `NOP #n` (niente `SLEEP`). Il contratto completo è `contratti/ISA.md` v1 (rapporto gstack 02).
  Gli spostamenti di quantità variabile, le moltiplicazioni larghe e le divisioni il compilatore le scompone;
- memoria locale per core: parametro, la stessa per tutti i core; v1 usa il numero intero di URAM (da 32 KiB) che
  contiene la memoria più grande del chip, almeno 1: Rocket piccolo (la più grande 8 KiB) e PicoRV32 (in FNX-IR
  1.024 bit; la sua memoria da 64 KiB sta nel banco, vedi T4): 32 KiB, 1 URAM; Rocket grande: 64 KiB, 2 URAM, per
  `mem/srams/mem` (MISURATO sopra). Una memoria non si divide fra core (non serve sui chip delle prove);
  un core può tenere più memorie, se la loro somma sta nella memoria locale (il passo 3 lo controlla e sposta le
  memorie in più, come contava già il divisore della fase 1, "bit di memoria per pezzo"). Prezzo in core: con 1 URAM di dati + 1 di istruzioni la VU47P tiene al più circa 480
  core, con 2 + 1 circa 320 (960 URAM, STIMATO). La shell AWS e la logica di contorno ne prendono una parte (non
  misurato): sulla U200, con lo stesso numero di URAM, Manticore ne aveva 800 libere su 960, che limitavano a 398 core (ne ha realizzati 225)
  (arXiv 2301.09413, nota 4 e §7.2, RIPORTATO). Caso prudente fino alla fase 3: 800 URAM, cioè 400 core con 1 + 1 e
  266 con 2 + 1 (STIMATO); i conti del piano usano 398 core. Il programma
  della soglia (T8) usa il numero di core che esce dalla memoria scelta, non 398 fisso. Istruzioni per core: 4.096 in
  v1. Tutti e due i numeri si rivedono in fase 3 con le risorse vere della VU47P;
- l'elenco delle istruzioni (nome, codice, campi, latenza) sta in una sola tabella (`contratti/isa.csv`): `ISA.md`,
  l'assemblatore del compilatore e il decodificatore dei due modelli si fanno da quella, così non si possono
  dividere (rilievo della plan-eng-review);
- tutti i numeri sopra sono parametri del modello C++ e del compilatore, così la fase 3 li cambia senza rifare il
  codice. La v1 del contratto fissa i valori di partenza.
Differenze da Manticore: niente cache della DRAM e niente core privilegiato in v1 (i chip delle prove stanno nelle
memorie locali, MISURATO sopra); scambio tra FPGA dalla memoria dell'host (vincolo F2,
piano v3) invece che dalla rete interna.

### T2. Modello di esecuzione: BSP statico, più giri dentro la FPGA, un solo scambio fra FPGA
Ogni ciclo RTL ("Vcycle") ha due livelli:
- **dentro una FPGA:** i core si mandano valori anche a metà ciclo (`SEND` arriva nel registro del core che riceve in
  un ciclo del core noto al compilatore, T1). Il chip si divide come in fase 1 (KaHyPar sui valori, logica
  combinatoria tagliata dove conviene), quindi un ciclo RTL ha più giri di invii sulla rete interna: MISURATO in
  fase 1, 3-5 giri a k = 2-8 sul Rocket piccolo e grande, 13 a k = 4 sul Rocket a 64 core. Un giro costa la latenza
  della rete (parametro del modello; su un toro 2D di 20 × 20 core al più circa 20 salti, STIMATO), non un passaggio
  dall'host;
- **fra FPGA:** **un solo scambio per ciclo RTL**, perché ogni giro dall'host costa t_x (con 7 giri × 10 µs lo
  scambio supererebbe da solo il ciclo di 35,96 µs del traguardo; rilievo CRITICO del revisore esterno, giro 1). Il
  taglio fra FPGA passa quindi solo da valori del ciclo prima: registri e dati letti in anticipo dalle memorie
  (sotto). La logica combinatoria che serve a due FPGA si copia in tutte e due (come Manticore, che copia la logica
  fra core: "Partitioning can duplicate DAG nodes across multiple cores", arXiv 2301.09413, RIPORTATO).

**Letture anticipate (memorie fra FPGA).** Una lettura `memr M A` al ciclo n legge M[A_n]. Se A_n dipende solo da
registri, la FPGA di M può calcolare il dato alla fine del ciclo n-1 (dopo le scritture), con i `next` dei registri
dell'indirizzo copiati, e mandarlo come un registro: chi usa il dato può stare in un'altra FPGA. Due memorie stanno
nella stessa FPGA solo se l'indirizzo di una dipende dal dato letto dall'altra nello stesso ciclo. MISURATO
(`lab/rtl-fpga/fase2/analisi/letture_anticipate.py`, uscita in `fase2/risultati/letture-anticipate.txt`): nessuna
lettura ha un ingresso del chip nell'indirizzo (i Rocket hanno un solo ingresso, `reset`, quindi è atteso); gruppi legati al più di 4 memorie (Rocket piccolo), 8 (Rocket grande
e a 64 core); gruppo più grande 524.362 bit (64 KiB più 74 bit: sta in una FPGA, non in un core da 64 KiB; dentro la FPGA ogni
memoria va in un core suo); logica da copiare per il gruppo più pesante 4.266 operazioni
FNX-IR (Rocket piccolo), 12.051 (grande), 39.646 (64 core): si distribuisce fra i core della FPGA, non sta in un
core solo. Perché non "chi legge sta con la memoria" (giro 2 del revisore esterno, MISURATO da lui): sui Rocket
legherebbe 39 memorie su 41 e l'85% delle operazioni a un solo core.

```
ciclo RTL n, in ogni FPGA:
  [calcolo + invii fra core a metà ciclo: g giri sulla rete interna]
  [fine ciclo: scritture di memoria, registri nuovi, dati letti in anticipo per il ciclo n+1]
  -> [un solo scambio fra FPGA via host (t_x): registri di confine e letture anticipate]
```

Il PIANO-v4 contava un solo scambio per ciclo fra FPGA senza dire come ottenerlo, e metteva la copia della logica
nella catena D: qui la copia fra FPGA diventa la base. **Su questo non sono d'accordo con il piano v4, e lo scrivo**:
senza copia fra FPGA il traguardo non si raggiunge. Il costo della copia (istruzioni in più) entra nell'efficienza
misurata (T8).

### T3. Passi del compilatore (`lab/rtl-fpga/fase2/compilatore/`, Python come il resto)
1. **Legalizzazione:** ogni operazione FNX-IR larga `w` bit diventa operazioni su parole di 16 bit (somme con
   riporto, confronti a cascata, spostamenti e moltiplicazioni scomposti); prova: ogni regola contro l'interprete
   su valori casuali, come `test_operazioni.py` della fase 1.
2. **Funzioni a 4 ingressi:** gruppi di operazioni logiche con al più 4 ingressi diventano una `LUT` (come
   Manticore §6.2, ma con una regola golosa invece del MILP in v1; il MILP è la voce C della catena).
3. **Divisione:** due livelli (T2). Prima fra 8 FPGA: vertici = coni dei pozzi (registri, porte di scrittura,
   uscite, dati letti in anticipo) fermati a registri e letture anticipate. Il vertice di una lettura anticipata
   contiene il cono del dato del ciclo dopo espresso con i valori di questo ciclo: i coni dei `next` dei registri
   del suo indirizzo e del cono dell'indirizzo stesso. Le porte di scrittura di una memoria stanno nel vertice della
   memoria. I gruppi di memorie legate (T2) restano interi; KaHyPar non modificato divide, e ogni operazione che serve a due FPGA si copia. Poi dentro ogni FPGA:
   il divisore della fase 1 com'è, con k = core della FPGA; ogni memoria intera in un core.
4. **Ordine delle istruzioni:** per core, lista per priorità del cammino critico, con la latenza `L` e l'arrivo
   dei valori dagli altri core della stessa FPGA (giri sulla rete); i valori dalle altre FPGA sono nei registri a
   inizio ciclo (T2).
5. **Registri:** scansione lineare (come Manticore); se servono più di 2.048 registri si salva in memoria locale.
6. **Orario degli invii:** modello della rete a toro 2D con instradamento per dimensioni (come Manticore); un invio
   parte solo se il collegamento è libero in quel ciclo.
7. **Uscita:** binario per core + mappa dei nomi (registro FNX-IR → core, registro, parole), usata dal confronto e dal
   test del debug.

### T3-bis. Prove del compilatore
Ogni passo ha una prova contro l'interprete (regola: nessuna prova senza un errore che prenderebbe): legalizzazione
con valori casuali su ogni operazione e larghezza (come `test_operazioni.py`); poi tutti i progetti di prova della
fase 1 (`test_memorie.py`, 27 casi, e i casi di `test_operazioni.py`) compilati ed eseguiti nel modello, stato
uguale all'interprete a ogni ciclo, con k = 1, 2, 4, 8 core e latenza L = 1 e 14; un caso che rompe di proposito
ogni passo (un invio tolto, una latenza ignorata, un registro riusato troppo presto) deve fermare la prova.

### T4. Modello C++ del motore (`lab/rtl-fpga/fase2/modello/`)
Esegue i binari ciclo per ciclo del core (una istruzione per core per ciclo, latenza `L`, rete con i suoi tempi),
conta i cicli del core per ogni ciclo RTL, e a fine ciclo RTL scrive lo stato (registri e memorie del chip) dalla
mappa dei nomi. In C++ perché deve girare milioni di cicli del core al secondo sui chip grandi; una versione Python di
riferimento solo per i test piccoli. Le due versioni eseguono gli stessi binari nelle prove T3-bis e devono dare lo stesso
stato e lo stesso numero di cicli, altrimenti la prova si ferma. Strumenti esterni: solo il compilatore C++ di sistema.

**Ingressi e uscite a ogni ciclo.** I Rocket delle prove hanno un solo ingresso (`reset`), che il banco decide prima
della corsa: il modello lo riceve come una tabella per ciclo. PicoRV32 invece ha un banco reattivo (la memoria da
64 KiB con il firmware sta nel banco: `fase1/banco/banco_pico.py` righe 3-4; 8 ingressi in FNX-IR): il modello C++
dà le uscite a fine ciclo e riceve gli ingressi del ciclo dopo da una funzione del banco, come l'interprete della
fase 1. Le velocità di T8 valgono per i chip senza banco reattivo (i Rocket); per PicoRV32 sul motore vero ogni
ciclo avrebbe un giro con l'host: la sua velocità non entra nel primo numero.

### T5. Riferimento del confronto: l'interprete della fase 1
Lo stato del modello si confronta a ogni ciclo RTL con l'interprete FNX-IR, su **tutti** i bit (l'interprete non ha
X): è la prova che il compilatore e il motore eseguono FNX-IR in modo esatto. Verso Verilator il limite resta quello
della fase 1: l'interprete è uguale a Verilator solo sui bit stretti (4,05% dei bit-ciclo su Rocket piccolo, 2,24% su
Rocket grande, 2,48% a 64 core, MISURATO, `fase1/RISULTATI-fase1.md`), più il programma di prova che finisce giusto. In più, sui 3 chip, una corsa del modello
direttamente contro Verilator con il banco della fase 1 (regola P1), come prova indipendente.

### T6. Chip delle prove
PicoRV32, Rocket piccolo, Rocket grande a 1 core (con il programma di prova), e il Rocket a 64 core (il più grande
provato che sta sotto il tetto di memoria: 80 core non sta, fra 64 e 80 non si è provato, MISURATO in fase 1) per i numeri sulle 8 FPGA. lr10 vero (97 core e rete a maglia) si compila in fase 4, come già
scritto nel piano (ore r7i contate lì).

### T7. Programma degli scambi fra FPGA
Il compilatore divide prima il chip in 8 parti (una per FPGA, T3 passo 3), poi ogni parte fra i core della sua FPGA.
Fra FPGA: per ogni coppia, il pacchetto dei registri di confine e dei dati letti in anticipo del ciclo; un solo giro
dall'host per ciclo (T2). Il
modello conta il tempo di scambio come `t_x` per ciclo RTL e misura i bit per coppia (i numeri della fase 1, per
esempio 30.805 bit per ciclo a k = 4 sul Rocket a 64 core, valgono per il divisore vecchio e non si riusano).
Rischio: in fase 1 k = 8 a 64 core ha superato il tetto di 10,7 GB (picco 10,83 GB) con interprete e pezzi insieme;
il conteggio degli scambi ha bisogno solo della divisione, non della prova ciclo per ciclo. Piano B: Rocket a 32 core
per i numeri a 8 FPGA.

### T8. Il primo numero (`lab/rtl-fpga/fase2/numeri/`)
- **VCPL** (cicli del core per ciclo RTL, il massimo fra i core, scambio dentro la FPGA compreso): MISURATO dal
  modello su ogni chip.
- **Efficienza** = core × VCPL / istruzioni x86 di Verilator per ciclo RTL (la stessa misura di `tetti_fase2.py`:
  Manticore 1,71 nel benchmark migliore, 6,29 di media, MISURATO dal programma su dati RIPORTATI).
- **Traguardo:** ricalcolato da un programma nostro (`numeri/soglia.py`, rifatto in awk) invece del 4,81 del piano v2
  che non ha un programma nel repo: per arrivare a 27,8 kHz su lr10 (3 × 9,27 kHz) un ciclo RTL ha 35,96 µs; tolto
  lo scambio t_x restano (35,96 − t_x) µs × f cicli del core; con C core in tutto e I istruzioni x86 per ciclo
  (lr10: 5,12 M, RIPORTATO) l'efficienza ammessa è C × f × (35,96 µs − t_x) / I. Il programma stampa la tabella per
  C = 8 × (225, 266, 320, 398, 400, 480) core (T1: 225 realizzati da Manticore, 266 e 400 caso prudente, 320 e 480 tetto con 960 URAM, 398 conti del piano), f = 250-500 MHz, t_x = 0-10 µs; se il risultato non torna con 4,81/4,22, si scrive perché.
- **Velocità stimata** su 1 FPGA = f / VCPL; su 8 FPGA = 1 / (VCPL / f + t_x), con f = 250-500 MHz e
  t_x = 0, 2, 5, 10 µs finché la fase 3a non misura t_x; poi un numero solo.
- Ogni conto in un programma salvato con i dati, rifatto in awk (regola del progetto).

### T9. Istruzioni x86 di Verilator per ciclo RTL
`valgrind --tool=callgrind` sul modello di Verilator (un solo thread, `-O3` come Parendi) per N1 e N2 cicli; istruzioni
per ciclo = (Ir(N2) − Ir(N1)) / (N2 − N1), così l'avvio non conta. MISURATO sui nostri chip; per lr10 si usa il
5,12 M di Parendi (RIPORTATO), segnato come altra base.

### T10. Test gratuito del debug (memo debug v4, alternativa A)
Alla fine della fase, sul modello C++: fotografia di registri e memorie al ciclo N − 1024 (dalla mappa dei nomi),
ripartenza dell'interprete da quello stato, 1.024 cicli rigiocati con gli ingressi registrati, scrittura FST con
`fstapi` di GTKWave usata così com'è, confronto con la FST di Verilator sugli stessi cicli (bit X esclusi, regola P1).
Prima versione: registri, memorie e porte di primo livello con i nomi di Verilator. I nomi dei fili combinatori solo
se CIRCT li conserva (da verificare in quel passo; se no, piano B del memo). Poi l'alternativa B (fotografie periodiche),
con un suo piano.

## Ordine dei lavori e traguardo M-GEN
PIANO-v4 (riga 253 e §3): la fase 3 parte quando il generatore di istruzioni ha compilato Rocket piccolo (traguardo
M-GEN, cammino critico). Ordine: ISA v1 → legalizzazione → divisione e ordine → Rocket piccolo compilato ed eseguito
nel modello Python uguale all'interprete (**M-GEN**, scritto in `fase2/risultati/` e detto al coordinatore del
progetto, che apre la fase 3 quando serve) → modello C++ → scambi fra FPGA → chip grandi → numeri → test del debug.

## Stima (da senior, lavoro per lavoro, ore di lavoro di Claude, STIMATO)
Base: in fase 1 il tempo vero è stato circa 8 ore di lavoro più circa 5 ore di revisione da capo, più le prove rifatte
il 16/12 (`fase1/RISULTATI-fase1.md`, sezione "Tempo e stima"), contro 12,5 giorni del piano; gstack e revisori sono
stati "più della metà del tempo" (`STIMA-fasi-0-1.md`, tabella della fase 1 intera). Qui il lavoro nuovo è più grande (un
compilatore intero e un modello C++), e le prove su Rocket grande durano 30 minuti l'una.

| Lavoro | Piano v4 | Stima nuova | Motivo |
| --- | --- | --- | --- |
| Questo progetto, gstack e revisore | - | 3 h | come il progetto della fase 1 (9 giri) |
| `contratti/ISA.md` v1 + modello Python di riferimento | 2,5 g | 4 h | il contratto è la base della fase 3: va scritto bene e provato |
| Legalizzazione a 16 bit + prove contro l'interprete | (dentro i 7 g) | 6 h | è la parte che si rompe più spesso (come il convertitore in fase 1) |
| Funzioni a 4 ingressi, divisione a due livelli con copia e letture anticipate, ordine, registri, invii | 7 g | 16 h | cinque passi, ognuno con prove; divisione fra FPGA con copia e letture anticipate nuove (T2), +6 h |
| Programma degli scambi fra FPGA | 7 g | 4 h | il divisore c'è già; serve il pacchetto per coppia e il tempo |
| Modello C++ | 3 g | 6 h | deve essere veloce sui chip grandi |
| Confronto sui 3 chip + Rocket a 64 core | 3 g | 6 h | prove lunghe (30 min a corsa su Rocket grande) e correzioni |
| Numeri (VCPL, efficienza, velocità), x86 di Verilator, gstack e revisore | 3 g | 5 h | due programmi per ogni conto |
| Test del debug (alternativa A) | 7,5 g (memo) | 10 h | fstapi, ripartenza, ingressi, confronto FST, nomi |
| Review completa di fine fase e revisori | - | 6 h | in fase 1 la revisione da capo ha trovato 10 errori gravi |
| **Totale** | **26 g + 7,5 g** | **circa 66 h (circa 3-4 giorni di calendario)** | |

Regola (PIANO-v4, ±30%): se il tempo vero esce fuori da 46-86 h, il codice si rivede da capo come in fase 1.

## Catena (dal piano v4; la voce D è cambiata)
B: clock 375-500 MHz (efficienza ammessa 6,20 secondo il piano v3, RIPORTATO senza programma: T8 la ricalcola), +1 g; C: compilatore ottimizzato (MILP per le funzioni a 4 ingressi,
ordine migliore), +14 g; D (cambiata, perché la copia fra FPGA è già la base, T2): se i giri dentro la FPGA costano troppo, copiare logica
anche fra core per toglierne (come RepCut), +7-14 g (STIMATO: metà della voce D del piano v4, perché la copia fra
FPGA esiste già e si riusa); E: obiettivo sui SoC medi (decisione di
Mirco); F: si continua. Tutte a 0 €.
