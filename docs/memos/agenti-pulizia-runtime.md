# Decision memo: il modo diverso per gli agenti è "pulire prima di comprimere"

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- La misura sull'esperimento 0: la pulizia del garbage collector su Node **non** riduce la memoria (188,0 contro 190,7 MB, 3 prove per tipo, rifatto con awk).
- I paper letti sul testo originale e controllati con la ricerca di parole, segnati [fonte] nel corpo (Ambar, TideSand, AgentZip, TenonAgent, SpecBox, DeltaBox, Uvac, Desiccant); nessuna parte del corpo è segnata [riassunto] (controllato con grep).

**NON verificato (o non trattato):**
- Quanta parte dell'heap è spazzatura negli agenti veri (P2): solo il dato del serverless (53-63%).
- Python: non misurato (P4, proposta mai fatta).
- Che nessun prodotto lo faccia: non trovato nelle ricerche, non escluso.
- Se la pulizia rompe la condivisione delle pagine tra sandbox (P5).

Generato da /office-hours (gstack) il 12 dicembre 2026, sessione memo, modalità Discovery.
Branch: claude/agenti. Stato: BOZZA.
Autorizzazione di Mirko: "sì, leggi i paper con gstack e trova il modo diverso". Ho letto e cercato, senza fare esperimenti.
Le scelte marcate "deciso da Claude, da rivedere" sono di Claude e vanno riviste da Mirko.

Etichette: [fonte] = letto sul testo originale e ricontrollato con grep sul file scaricato; [riassunto] = letto solo
tramite il riassunto di uno strumento; [misurato] = nostro esperimento; [calcolo] = programma salvato e rifatto con awk;
[non verificato].

## Risultato della misura (12 dicembre 2026, dopo il "sì" di Mirko)

Sull'esperimento 0 la pulizia **non** riduce la memoria. Solo compressione: 188,0 MB. Pulizia completa: 190,7 MB.
Pulizia leggera: 187,6 MB. L'obiettivo era 154,4 MB o meno [misurato, 3 prove per tipo, rifatto con awk; dettagli e
dati in `lab/exp0-agenti/README.md`, sezione "Misura della pulizia"].

- Il motivo misurato: all'inizio dell'attesa la spazzatura nei programmi Node è poca (circa 4 MB per pulizia), perché
  Node la toglie già mentre lavora. La pulizia completa in più riporta dalla zram le pagine degli oggetti vivi.
- Il programma più grande (il language server di TypeScript 7, circa 270 MB) è in Go e qui non è stato pulito.
- Cosa vale e cosa no: vale per questo ambiente simulato con programmi Node. Non dice niente su agenti in Python
  (Ambar misura che lì l'heap è l'81% delle pagine usate) né su runtime con spazzatura "congelata" come in Desiccant.
- Come dice il KILL/CONTINUE qui sotto, su Node la "pulizia" esce dalla lista delle differenze. L'idea "pagine per
  agenti" resta, e resta aperta la prova su Python.

## Cosa vendiamo e a chi (una riga)

Un componente software per chi fa girare sandbox di agenti AI (piattaforme come E2B, Daytona, Modal, Blaxel e aziende
che hanno agenti in casa). Libera la RAM mentre l'agente aspetta il modello. Si paga con un pilot a prezzo fisso, poi
con una percentuale della RAM risparmiata verificata.

## Cosa abbiamo imparato

- **Il campo è pieno, quindi la domanda esiste.** Ho letto 5 paper per intero e ne ho controllati altri 2 con la ricerca
  di parole: Ambar, TideSand, AgentZip, TenonAgent, SpecBox, DeltaBox e Uvac, tutti del 2026 [fonte].
  Tra gli autori ci sono Meta e Berkeley. Ci sono anche prodotti: Blaxel, E2B, Modal, Daytona.
- **Tutti trattano la memoria come pagine mute.** Spostano, comprimono o ricostruiscono la memoria senza sapere cosa
  c'è dentro. Nel testo dei 7 paper le parole "garbage", "GC", "V8" e "JVM" non compaiono mai nel senso di runtime.
  DeltaBox usa "garbage collection" solo per buttare i propri checkpoint, non per l'heap dei programmi [fonte, grep].
- **Dentro quelle pagine c'è tanta roba da buttare.** Ambar misura quanto pesa l'heap dei programmi sulle pagine usate
  a ogni passo: 31% con SWE-agent e 81% con DABStep [fonte]. È la memoria degli oggetti del programma, dove il
  garbage collector butta quelli morti. Ambar però non dice quanta parte di quell'heap sia spazzatura.
- **Altrove la tecnica funziona già.** Desiccant (EuroSys 2024, Shanghai Jiao Tong, codice pubblico) lavora sulle
  funzioni serverless "congelate", con JVM e Node:
  - spazzatura media: 63,2% per Java e 53,5% per JavaScript [fonte];
  - memoria di picco ridotta "fino a 6,72×" [fonte];
  - lo swap normale "lacks runtime semantic guidance", cioè non sa cosa c'è nelle pagine, ed è 2,37 volte più lento
    su una funzione [fonte].
  - Chiamare solo il GC non basta: serve anche restituire le pagine al sistema. Desiccant fa ancora 1,36× (Java)
    e 1,55× (JavaScript) meglio di un semplice GC [fonte].
- **La parte "pagine" l'hanno già fatta altri. Non la rifacciamo, la usiamo.**
  - Il segnale del modello (aspetta oppure chiama un tool): TideSand, Ambar, SpecBox [fonte].
  - Prevedere quali pagine servono: Ambar riporta solo le pagine calde, perché un tool tocca il 4-6% della sandbox
    [fonte]. AgentZip usa i ricordi dei passi precedenti [fonte].
  - Le pagine uguali tra sandbox sorelle: AgentZip le condivide in copy-on-write e le comprime "per differenza".
    Misura dal 76% al 96% di pagine uguali o quasi [fonte]. Il candidato "condividere le pagine uguali" del memo
    `agenti-modo-diverso.md` è quindi già fatto: è tolto dalla lista, e il resto di quel memo resta valido.
  - TideSand ha il codice open source [fonte].

## La decisione

**Il modo diverso è guardare dentro i programmi: prima pulire, poi comprimere** (deciso da Claude, da rivedere).

1. L'agente smette di lavorare e aspetta il modello. È lo stesso segnale dei paper.
2. Chiediamo ai programmi nella sandbox di fare pulizia. Gli strumenti esistono già:
   - Node e V8: `LowMemoryNotification` e `MemoryPressureNotification` [fonte, header V8];
   - Java: G1 con `G1PeriodicGCInterval` e ZGC con uncommit [fonte, JEP 346 e 351];
   - Go: `debug.FreeOSMemory` [fonte];
   - Python: `gc.collect` e `malloc_trim` [fonte].
3. Restituiamo al sistema le pagine diventate vuote. La spazzatura sparisce invece di essere compressa e conservata.
4. Solo quello che resta, gli oggetti vivi, va compresso. Lo fa il codice open source o le piattaforme.
5. Quando arriva la chiamata al tool, riportiamo indietro le pagine calde, come fanno Ambar e AgentZip.

Perché è "più clever" e non solo diverso:
- **Si somma ai concorrenti invece di combatterli.** TideSand, Ambar e AgentZip possono usarlo sopra il loro sistema.
- **Vale per più runtime.** Il sapere sui garbage collector (oggetti vivi e morti) si porta su Node, Python, Go e
  gli altri runtime delle sandbox.
- **La storia è chiara.** "La memoria che capisce il programma" contro "la memoria a pagine mute" (MEXT, TideSand,
  Ambar).

## Premesse (Fase 3)

| # | Premessa | Stato |
|---|---|---|
| P1 | Nelle sandbox degli agenti l'heap dei programmi è una parte grande della memoria | Sostenuta: Ambar misura 31% e 81% [fonte] |
| P2 | Una parte grande di quell'heap è spazzatura nel momento in cui l'agente aspetta | **Non verificato per gli agenti.** Per il serverless sì: 53-63% [fonte] |
| P3 | Nessuno lo fa per le sandbox degli agenti | Vero nei 7 paper controllati [fonte, grep]. Prodotti: non trovato, ma non posso escluderlo |
| P4 | Python funziona bene quanto Node e Java | **Dubbio.** CPython libera quasi tutto subito (conteggio dei riferimenti). Un blocco da 1 MiB torna al sistema solo quando è vuoto del tutto (detto da Desiccant, non letto nella documentazione di Python). Desiccant non ha fatto Python. Gli agenti usano molto Python (DABStep 81%) |
| P5 | La pulizia non rompe la condivisione tra sandbox sorelle | **Rischio aperto.** Un GC che sposta gli oggetti scrive sulle pagine e può rompere il copy-on-write di AgentZip [non verificato] |

## Alternative (Fase 4)

- **A) Prima la misura minima** (scelta, deciso da Claude, da rivedere). Nell'esperimento 0 aggiungiamo la pulizia
  all'inizio di ogni attesa. Misuriamo quanta memoria resta dopo la compressione con e senza pulizia, su Node, poi su
  un agente Python. Sforzo piccolo, rischio basso, risponde a P2 e P4 con numeri nostri.
- **B) Architettura completa.** Prendiamo TideSand come base per le pagine e aggiungiamo lo strato "runtime" (pulizia
  e pagine calde guidate dal GC). Sforzo grande. Ha senso solo dopo A.

Raccomando A perché trasforma la domanda di Mirko ("in che cosa siamo diversi?") in un numero nostro entro pochi giorni.

## L'unica azione

Se Mirko dice "sì", entro il 23 dicembre 2026: nell'esperimento 0 aggiungo la pulizia del programma Node all'inizio di
ogni attesa, prima della compressione, e misuro la memoria rimasta.
Obiettivo: arrivare a 154,4 MB o meno invece dei 193 MB di oggi, cioè almeno il 20% in meno. Il risparmio totale
passerebbe da −65,9% a −72,7% [calcolo: `lab/exp0-agenti/script/confronto_paper.py`, rifatto con awk].
Nessun esperimento parte senza quel "sì".

## KILL/CONTINUE

Entro il 31 gennaio 2027 (dopo il "sì"):
- **CONTINUE** se la pulizia dà almeno il 20% in meno di memoria dopo la compressione su Node **e** su un agente
  Python, con il tempo di lavoro non peggiore di oggi (+14,7%).
- Se va bene su Node ma non su Python, restringiamo il prodotto agli agenti e ai tool in Node, Java e Go, e cerchiamo
  per Python un'altra via, per esempio un allocatore che restituisca meglio la memoria.
- Se non va bene nemmeno su Node, togliamo solo la "pulizia" dalla lista, non l'idea "pagine per agenti". Si torna
  alle alternative del memo `agenti-modo-diverso.md` con i dati in mano.

## Prima settimana (solo dopo il "sì")

1. Nell'esperimento 0: pulizia V8 (GC + restituzione delle pagine) all'inizio di ogni attesa, prima di squeeze.
2. Le stesse 3 ripetizioni di prima, con lo stesso confronto in due modi (programma + awk).
3. Un agente Python semplice: `gc.collect` + `malloc_trim` e misura della memoria restituita.
4. Controllo del rischio P5: 4 sandbox sorelle in copy-on-write, prima e dopo la pulizia.

## Cosa ho notato di come pensa Mirko

- "un competitor è anche un buon segno": ha ragione per gli agenti. Sette paper e quattro piattaforme confermano che
  il problema costa.
- "Non voglio trovare l'idea che nessuno fa, voglio ... farla in modo diverso, più clever": la risposta è la tecnica
  dei garbage collector, messa dove nessuno l'ha portata.
- "mi sembra qualcosa troppo collegato al linguaggio": giusto come rischio. La pulizia lo riduce, perché vale per
  tutti i runtime.

## Fonti

- Paper sugli agenti: arxiv.org/abs/2611.35212 (Ambar), 2611.31118 (TideSand), 2609.11294 (AgentZip),
  2611.00051 (TenonAgent), 2607.23933 (SpecBox), 2605.22781 (DeltaBox), 2612.13915 (Uvac).
- Desiccant: "Characterization and Reclamation of Frozen Garbage in Managed FaaS Workloads", EuroSys 2024,
  ipads.sjtu.edu.cn/_media/publications/zhao-eurosys24.pdf; codice su github.com/SJTU-IPADS/Desiccant-artifacts.
- Strumenti dei runtime:
  - V8: include/v8-isolate.h;
  - Java: openjdk.org/jeps/346 e /351;
  - Go: pkg.go.dev/runtime/debug;
  - Python: docs.python.org/3/library/gc.html e man7.org malloc_trim(3).
- Altri lavori che usano il GC: CRaC (PR 148 e 243 su github.com/openjdk/crac), Marvin (ATC 2020), Fleet (ASPLOS 2024).
  Lavorano sul GC ma non per le sandbox degli agenti.
