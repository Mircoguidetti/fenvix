# gstack plan-eng-review: progetto tecnico della fase 2 (`docs/rtl-fpga/fase2/PROGETTO-fase2.md`), 16/12/2026

- Skill: gstack `plan-eng-review` (gstack 1.111.7.0, non modificato), sessione `409-1797385811-df61df73`.
- Bersaglio (scope gate): il piano `docs/rtl-fpga/fase2/PROGETTO-fase2.md`, commit `f6a56e7` (scelta B, nominato da
  Claude secondo la regola del progetto "ogni passo passa da gstack"; deciso da Claude, da rivedere).
- Revisore esterno della skill (Codex): non installato; seconda opinione = altra istanza di Claude (sotto).

## Scope Challenge

### A. Cosa c'è già, cosa minimo, complessità
- Già fatto e riusato: interprete FNX-IR (riferimento, T5), divisore con KaHyPar (T3 passo 3, T7), banco con regola
  P1 (T5), progetti di prova della fase 1 (T3-bis), `tetti_fase2.py` (definizione di efficienza, T8).
- Complessità: file nuovi proposti circa 15 (compilatore 7 passi, modello C++ e Python, numeri, soglia, test, ISA.md,
  debug), servizi nuovi 2 (compilatore, modello). Sopra la soglia (8 file / 2 servizi): domanda di struttura.
  **Decisione `plan-eng-review-structure`: "Original arrangement"** (compilatore a passi + modello separato), perché
  il contratto ISA è il confine con la fase 3 e il modello deve leggere solo il binario; la forma più piccola (modello
  dentro il compilatore) mescola i due lati del contratto. Nessun taglio di funzioni. *Deciso da Claude, da rivedere.*
- Ricerca (WebFetch, 16/12): Manticore (arXiv 2301.09413) per ISA, pipeline, BSP e compilatore; Parendi (arXiv
  2403.04714) per la definizione di lr10; guida di selezione AMD UltraScale+ per la VU47P. [Layer 1]: si riusa lo
  schema pubblicato di Manticore e il BSP; niente di nuovo nell'architettura del core.
- TODOS.md: non esiste nel repo.

### Reality rows
| Premessa | Affermazione | Ricevuta | Esito |
| --- | --- | --- | --- |
| memorie | la più grande 64 KiB, una sola oltre 32 KiB | `lab/rtl-fpga/fase2/risultati/verifiche-16-12.txt` | vera (era in /tmp: ora salvata) |
| contatori | perf non c'è, callgrind sì | stesso file, righe "Contatori" | vera (salvata) |
| Manticore | 16 bit, 2.048 registri, 14 stadi, 32 LUT, 4.096 istruzioni | arXiv 2301.09413 §4.2, §5.1 (WebFetch) | RIPORTATO; "128 KiB" contraddice 16.384 × 16 = 32 KiB: segnato non chiarito |
| lr10 | 97 core Rocket grandi su maglia | arXiv 2403.04714 sez. 6 | RIPORTATO |
| x86 lr10 | 5,12 M per ciclo | `lab/rtl-fpga/dati/fase2_ingressi.csv` riga `soc,lr10` | vera |
| efficienza Manticore | "4,81 in media" | `risultato_tetti_fase2.txt` riga 1: 6,29 media, 1,71 migliore | **falsa: corretta** |
| traguardo | ≤ 4,81 / ≤ 4,22 | PIANO-v3 riga 59; `soglia_fase3.py` non esiste | **senza programma: T8 lo ricalcola** |

unverified=1 (il "128 KiB" di Manticore, che non cambia la scelta: v1 usa 32 KiB).

REALITY: premise-table finding 2 premesse corrette (efficienza Manticore, traguardo senza programma) PROGETTO-fase2.md:T8
REALITY: already-done pass nessun codice di fase 2 nel repo (`ls lab/rtl-fpga/fase2` = solo risultati di oggi) lab/rtl-fpga/fase2
REALITY: surface-check finding `soglia_fase3.py` citato dal piano non esiste PIANO-v3.md:55
REALITY: binding-decisions pass sì di Mirco al test del debug (15/12, 18:05 UTC) e regole del progetto rispettate (0 €, strumenti non modificati) PROGETTO-fase2.md:Obiettivo
REALITY: numbers finding efficienza media Manticore corretta (6,29), URAM stimati 960 con il conto scritto risultato_tetti_fase2.txt:1
REALITY: deferred-asks pass il memo del debug chiede A poi B: A in T10, B con un suo piano dopo PROGETTO-fase2.md:T10
REALITY: pr-count pass nessuna PR: si lavora sul ramo claude/agenti (regola del progetto) CLAUDE.md

### C. Rilievi dello Scope Challenge (tutti accettati e già applicati al piano)
1. [ALTO] (9/10) T8: "per Manticore vale 4,81 in media" è falso (6,29 media, 1,71 migliore). Corretto.
2. [ALTO] (9/10) T8: traguardo 4,81/4,22 senza programma nel repo. Aggiunto `numeri/soglia.py` con la formula scritta;
   se non torna con 4,81/4,22 si dice perché (prova rapida a mano: C = 3.184, f = 250 MHz dà 5,28 con 2 µs e 4,04 con
   10 µs, quindi il piano v2 usava altre ipotesi: va chiarito nel passo dei numeri).
3. [MEDIO] (8/10) T1: 128 KiB per core (4 URAM) lascia al più circa 240 core per FPGA, meno dei 398 dei conti. Ora
   32 KiB (1 URAM) e la sola memoria più grande divisa su 2 core con i bit alti dell'indirizzo.
4. [MEDIO] (8/10) Ricevute in /tmp: salvate nel repo (`fase2/risultati/verifiche-16-12.txt`, `prova_perf.c`).

## 1. Architettura
- Due forme (design-twice). **Forma A (scelta):** compilatore a passi (legalizza → LUT → dividi → ordina → registri →
  invii → binario) + modello separato che legge solo binario e mappa dei nomi. **Forma B:** un unico "programmatore"
  che fa divisione, ordine e invii insieme su un grafo con il tempo (come un ILP di scheduling), e un modello che
  esegue il grafo ordinato invece del binario. A nasconde di più dietro un'interfaccia piccola (il binario è il
  contratto con la fase 3; il modello non vede il compilatore); B è più potente ma lega modello e compilatore e non
  prova il contratto. Scelta A.
- Bandierine: (6) "due modi per una cosa" — modello C++ e Python: il Python è solo riferimento per i test piccoli e
  le due versioni si confrontano fra loro sugli stessi binari (aggiunto implicitamente da T3-bis: se differiscono, la
  prova si ferma). (8) "lista copiata a mano" — l'elenco delle istruzioni vive in `ISA.md` e nel codice: il codice
  dell'assemblatore e del modello si genera dalla stessa tabella (da fare nel passo ISA). Nessuna altra bandierina.
- Un guasto realistico per strada nuova: un registro riusato prima che l'ultima lettura arrivi (latenza L): lo prende
  T3-bis con L = 14 e il caso rotto di proposito.
- Diagramma: aggiunto in T2.

## 2. Qualità del codice
- Struttura `fase2/compilatore`, `fase2/modello`, `fase2/numeri`: chiara. Riuso: `fnxir` della fase 1 come libreria,
  nessuna copia. Errori: ogni caso non coperto ferma con un messaggio (come la fase 1). Nessun rilievo.

## 3. Prove
- Aggiunta T3-bis (prove di ogni passo contro l'interprete, casi rotti di proposito, k e L diversi).
- Framework: script Python come in fase 1 (nessun pytest nel repo). Nessun rilievo oltre a T3-bis.

## 4. Prestazioni
- Modello C++ sul Rocket a 64 core: 1,5 M operazioni FNX-IR diventano qualche milione di istruzioni per ciclo RTL
  (STIMATO); a 10^8 istruzioni al secondo sono decine di cicli RTL al secondo: bastano per 300 cicli. Memoria: il
  confronto con l'interprete senza i due Verilator sta sotto il tetto (la fase 1 usava 10,23 GB con i due Verilator).
- Rischio T7 (divisione k = 8 a 64 core sopra il tetto): scritto nel piano con piano B.

## Revisore esterno (seconda opinione, istanza nuova): vedi sotto

### Giro 1 (istanza nuova, solo file e domanda): NON PULITO, 1 CRITICO, 5 MEDI, 2 BASSI
- CRITICO (provato con i risultati della fase 1 e Manticore): il divisore della fase 1 taglia la logica combinatoria,
  quindi 5-13 giri di scambio per ciclo, e fra FPGA ogni giro passa dall'host; il piano contava t_x una volta sola.
  Ho cercato di difendere il piano: non regge (i giri sono MISURATI, e con 7 giri × 10 µs lo scambio supera il ciclo
  del traguardo). Correzione T2/T3: modello di Manticore (valori ricevuti leggibili al ciclo dopo, logica condivisa
  copiata nei core che la usano, divisione per coni dei pozzi), un solo giro dall'host per ciclo; catena D cambiata.
  Disaccordo con il PIANO-v4 scritto apertamente nel progetto.
- MEDIO: prova di callgrind invalida (il programma usciva prima del ciclo). Rifatta: 6.254.730 contro 254.554
  istruzioni, differenza circa 6 per giro (`fase2/risultati/verifiche-16-12.txt`, `prova_perf.c` corretto).
- MEDIO: T5 prometteva "uguale a Verilator senza il limite delle X": corretto, il limite verso Verilator resta.
- MEDIO: T1 e T3 si contraddicevano sulle memorie grandi: ora la divisione per bit alti dell'indirizzo è nel passo 3.
- MEDIO: mancava il traguardo M-GEN: aggiunto l'ordine dei lavori con M-GEN su Rocket piccolo e l'avviso al
  coordinatore.
- MEDIO: regola della stima diversa da ±30% e base senza fonte: ora ±30% (45-83 h su 64 h) e base citata.
- BASSO: URAM per core senza le istruzioni: ora 960 / 5 = 192 e 960 / 2 = 480.
- BASSO: "il più grande che sta qui": ora "il più grande provato che sta", come la fonte.

### plan-eng-review, secondo passaggio sulle correzioni del giro 1 (stessa skill, sezione 1 Architettura)
- Rilievo nuovo [ALTO] (9/10), trovato rileggendo T2/T3 corretti: con "valori ricevuti leggibili solo al ciclo dopo",
  la lettura di una memoria si usa nello stesso ciclo, quindi un cono che legge la memoria M deve stare nel core di M;
  la divisione di `mem/srams/mem` su 2 core (correzione del giro 1) non funziona, perché chi legge avrebbe bisogno
  delle due metà nello stesso ciclo. Correzione: le memorie non si dividono; M e i coni che la leggono sono un solo
  vertice per KaHyPar; la memoria locale per core si sceglie per chip (64 KiB per Rocket grande) e la soglia (T8) usa
  il numero di core che ne esce (192-480, STIMATO); piano B per memorie lette da molti coni: copia della memoria con
  le sue scritture. *Deciso da Claude, da rivedere.*
- Due forme (di nuovo, per la divisione): A = coni con copia (scelta, come Manticore); B = divisore della fase 1 con
  più giri per ciclo dentro la FPGA e copia solo fra FPGA (diventa la catena D). A ha un solo modo di eseguire un
  ciclo (più semplice per il core della fase 3).

### Giro 2 (istanza nuova): NON PULITO, 1 CRITICO, 2 ALTI, 1 BASSO
- CRITICO (provato con FNX-IR dei Rocket, due script): "chi legge una memoria sta nel core della memoria" lega 39
  memorie su 41 e l'85% delle operazioni del Rocket piccolo a un solo core; a 64 core 710.310 operazioni in un core.
- ALTO: il piano B (copiare le memorie) trascina a catena 26-69 memorie e 6.300-9.518 operazioni per copia.
- ALTO: "i chip stanno nelle memorie locali, MISURATO" falso con quella regola (103 KiB nello stesso core).
- BASSO: catena detta "invariata" con D cambiata; 6,20 senza etichetta.
Difesa prima di accettare: ho cercato un modo di tenere il modello a un solo scambio anche dentro la FPGA senza legare
le memorie (letture anticipate) e l'ho misurato (`fase2/analisi/letture_anticipate.py`): i gruppi di memorie legate
scendono a 4-8 memorie, ma la logica da copiare nel core della memoria resta 4.266-39.646 operazioni, troppa per un
core. Quindi il rilievo è giusto per il livello "core".
Correzione (plan-eng-review su T2/T3, *deciso da Claude, da rivedere*): due livelli. Dentro la FPGA più giri di invii
sulla rete interna (divisore della fase 1 com'è, giri MISURATI 3-13, costo = latenza della rete); fra FPGA un solo
scambio per ciclo, taglio solo su registri e letture anticipate, logica copiata, gruppi di memorie (al più 8 memorie,
64 KiB, MISURATO) interi in una FPGA. ISA: `SEND` a metà ciclo dentro la FPGA, `XSEND` per lo scambio di fine ciclo.
Catena: titolo corretto, 6,20 etichettato, D ridefinita con stima motivata. Stima 66 h (±30%: 46-86 h).

### Giro 3 (istanza nuova): PULITO, 0 CRITICI, 0 ALTI, 3 MEDI, 2 BASSI
- MEDIO: T3 passo 3 non diceva che il vertice di una lettura anticipata contiene i coni dei `next` dei registri
  dell'indirizzo e il cono dell'indirizzo, né dove stanno le porte di scrittura. Corretto: definizione del vertice
  scritta; le scritture stanno nel vertice della memoria.
- MEDIO: 960 URAM liberi è ottimistico. Corretto: caso prudente 800 URAM (Manticore sulla U200, nota 4 e §7.2,
  RIPORTATO), cioè 400 core con 1 + 1 URAM e 266 con 2 + 1 (STIMATO).
- MEDIO: mancava come il modello riceve gli ingressi a ogni ciclo; PicoRV32 ha un banco reattivo. Corretto: paragrafo
  "Ingressi e uscite a ogni ciclo" prima di T5; la velocità di PicoRV32 non entra nel primo numero.
- BASSO: etichette: 524.362 bit sono più di 64 KiB (sta in una FPGA, non in un core da 64 KiB); la memoria più grande
  del Rocket piccolo è 8 KiB. Corretto nel testo di T1 e T2.
- BASSO: `letture_anticipate.py` non contava il cono dell'indirizzo e non vedeva un indirizzo che è direttamente un
  ingresso. Corretto e rifatto (MISURATO, `fase2/risultati/letture-anticipate.txt`): Rocket piccolo 4.266 (uguale),
  grande 12.051 (era 12.042, come misurato dal revisore), 64 core 27.007 per i gruppi da 8 memorie (era 26.998), il
  più pesante resta 39.646; letture con un ingresso nell'indirizzo: 0 in tutti.
Le correzioni vanno a un revisore nuovo (giro 4).

### Giro 4 (istanza nuova, sulle correzioni del giro 3): PULITO, 0 CRITICI, 0 ALTI, 1 MEDIO, 1 BASSO
Ha rieseguito lo script (uscita identica), controllato con un suo programma gli ingressi negli indirizzi (0), le
dimensioni delle memorie, il banco di PicoRV32 e la fonte Manticore (nota 4, §7.2, §A.7).
- MEDIO: T8 citava ancora 192 core, tolto da T1, e non aveva il caso prudente. Corretto: C = 8 × (225, 266, 320, 398,
  400, 480) con l'origine di ogni valore.
- BASSO: "arrivava a 398 core" non è la fonte: 398 è il tetto dato dalle URAM, i core realizzati sono 225. Corretto.
Le correzioni vanno a un revisore nuovo (giro 5).

### Giro 5 (istanza nuova, sulle correzioni del giro 4): PULITO, 0 CRITICI, 0 ALTI, 1 MEDIO
Ha riletto la fonte Manticore (nota 4, §7.2, §A.7, abstract: 225 core a 475 MHz) e i valori di T8 contro T1: coerenti.
- MEDIO: riga 47 del registro con ora e durata sbagliate (03:00-10:00, 7 h). Prova: timeline gstack con avvio alle
  01:50:12 UTC e commit dalle 01:50 alle 02:14. Corretto in 01:50-02:14, circa 25 min (dal primo all'ultimo commit
  del lavoro); riga 46 corretta in 00:21-01:47 (avvio della skill nella timeline, ultimo commit), circa 1,5 ore.
  Giro 6 (istanza nuova): PULITO, 2 MEDI e 1 BASSO sulle stesse ore (fine 02:20 prevista e non misurata, durata
  della riga 46 non allineata, inizio da un commit e non dalla skill), corretti come sopra. Rilettura: giro 7.
  Giro 7 (istanza nuova): PULITO, 1 BASSO (la riga 47 del registro non nominava il giro 6): aggiunto. Questa ultima
  riga la rilegge il revisore del passo seguente (contratto ISA v1).

**Esito del progetto della fase 2: PULITO dal giro 3; giri 1-7 di revisori esterni, rilievi tutti corretti.**
