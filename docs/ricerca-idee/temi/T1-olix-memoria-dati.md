# T1 — Memoria e dati: architetture "stile OLIX" (giro del 14/12/2026)

Ricercatore: istanza di Claude, tema T1. Metodo: `istruzioni-giro-olix.md` + `istruzioni-ricercatori.md`
(WebSearch per trovare, `prendi.py` per scaricare, lettura intera con `sed`/`awk` a blocchi, niente WebFetch).
Ruolo: prima avvocato del diavolo, poi difensore. Nessun commit, nessun contatto, nessuna spesa.

**Aggiornata il 14/12/2026 dopo la revisione esterna** (`revisione-T-giro1.md`; risposta punto per punto in
`risposta-revisione-T-giro1.md`). Le parti cambiate sono segnate "(dopo revisione)".
**Aggiornata ancora dopo il giro 2** (`revisione-T-giro2.md`; risposta in `risposta-revisione-T-giro2.md`). Le parti
cambiate sono segnate "(giro 2)".
**Aggiornata dopo il giro 3** (`revisione-T-giro3.md`; risposta in `risposta-revisione-T-giro3.md`). Le parti
cambiate sono segnate "(giro 3)".

## Fonti

**Lette per intero (27):** T1001, T1003, T1004, T1006, T1008, T1009, T1010, T1011, T1014, T1015, T1016, T1018,
T1019, T1020, T1022, T1025, T1026, T1027, T1028, T1030, T1031, T1032, T1033, T1034, T1035, T1039, T1040.
(T1003 è un articolo lungo: letto tutto il testo; la parte finale è l'elenco dei riferimenti, scorso senza usarlo.
T1031 è la pagina di riassunto arXiv, non il PDF intero: uso solo quello che c'è scritto lì.)

**Bloccate o vuote (11):** T1002 (404), T1005 (429, VentureBeat), T1007 (403, blog SAP), T1012 (403, prezzi
turbopuffer), T1013 (paywall Sacra), T1017 (403, TechSpot), T1021 (403, blog SAP NSE), T1023 (403, sap.com),
T1024 (403, sap.com, caso Denner), T1029 (429, VentureBeat), T1036 (403).

**Scaricate ma non lette e non usate (2):** T1037 (Instaclustr, 5.300 parole), T1038 (indice GPU AIMultiple,
37.000 righe di tabelle).

**Aggiunte dopo la revisione, lette per intero:** T4001 (prezzo RAM DDR5 64 GB, CDW), T4004 (Nvidia: Run:ai open
source, 13/10/2026), T4007 (InferenceX B200 contro H100); usate anche R2001 (Run:ai GPU Memory Swap) e R2003 (Aegaeon,
Alibaba) scaricate dal revisore, rilette da me per intero. Bloccata: T4003 (blog SAP su NSE, 403). Usata da T2: T2021
(costo di possesso H100).

**(giro 2) Aggiunte, lette:** R7001 (Nvidia Dynamo, "agentic inference", marzo 2026, scaricata dal revisore, riletta da
me nelle parti su agent hints e ritenzione), R7002 (Dynamo v1.0.0, guida "agents", righe 150-200), T5002 (Dynamo
v1.0.1, "SGLang for Agentic Workloads", letta per intero), T5003 (Dynamo v1.7.1, ultima versione, stessa pagina di
R7001: grep mirato su TTL, priority, retention), T5004 (TensorRT-LLM, "How to Change Block Priorities", righe 270-540),
T5005 (scheda Nvidia H100: solo la riga del consumo), T5006 (EIA, prezzi dell'elettricità USA, settembre 2026).
Vuota: T5001 (forum vLLM sulla priorità nella ritenzione della KV: la pagina scaricata contiene solo il titolo).

**(giro 3) Aggiunte:** RD001, RD002, RD003 (riassunti arXiv scaricati dal revisore, riletti per intero: sono solo il
riassunto); **RG003** (testo intero HTML di RD002, "Adaptive KV Retention for LLM Agents at Human-Approval Timescales",
letto per intero tranne l'elenco dei riferimenti); **RG004** (testo intero HTML di RD003, Penelope, letto nelle parti
metodo, prove e risultati); **RG002** (forum vLLM, testo grezzo della pagina che in T5001 era vuota, letto per intero).
Bloccate: **RG001** (RFC vLLM #37003 su GitHub, 403: accesso a GitHub non abilitato per questa sessione) e la pagina
del progetto agentic-api (non scaricata). La RFC quindi **non l'ho letta**: so solo quello che ne dicono RG002 e i
risultati di ricerca.

Fatti dalle pagine: [fonte: ID]. Numeri dei venditori: segnati "(venditore)". Mie deduzioni: [deduzione].
Calcoli: `docs/ricerca-idee/calcoli/T1_valore.py` (uscita `T1_valore.out`). (giro 2) `T1_valore.awk` (uscita
`T1_valore_awk.out`) è **solo un controllo aritmetico**, non un secondo modo. (giro 3, rilievo B7) Prima controllava
solo 2 righe di R e niente di C1; ora controlla A, B, C0, C1, C2 (per GB) e tutte le righe di R (T1-A s = 10% e 50%,
T1-B con 9, 7, 6, 5, 1 GPU liberate): tutte uguali al Python. Secondi modi:
- T1-B: `T1_indipendente.awk` parte B (simulazione minuto per minuto): **indipendente** (modello diverso).
- T1-A: `T1_indipendente.awk` parte A **non è indipendente come stima**: non fa pagare la HBM occupata durante la pausa,
  quindi dà solo un **tetto**. (giro 2) Il secondo modo davvero indipendente è `T1_ritenzione.awk` (uscita
  `T1_ritenzione.out`): conta il tempo-GPU e fa pagare la HBM tenuta durante la pausa.
- Regola unica per le GPU proprie liberate (giro 2): `T1_valore.py`, sezione R (la stessa regola è in `T2_calcoli.py`).
  (giro 3, rilievo M2) Le righe "domanda che cresce" di quella sezione sono un **tetto** (la crescita assorbe tutta la
  capacità liberata). La regola applicata **allo stesso modo** a T1-A, T1-B e T2-A, `min(g, k)` con g = 20% come caso
  base, è in `T1_T2_regola_unica.py` (uscita `.out`) con secondo modo `T1_T2_regola_unica.awk` (`_awk.out`; per T1-B
  simulazione minuto per minuto indipendente, per T1-A percorso mese per mese = controllo).
- (giro 3, rilievo M1) Sensibilità del secondo modo di T1-A: `T1_ritenzione_sens.py` (forma chiusa, `.out`) e
  `T1_ritenzione_sens.awk` (turno per turno, `_awk.out`): stesse uscite; stesso modello, quindi è un controllo. Il
  controllo indipendente è la misura di RD002 (sotto).

## La scarsità di fondo (vale per tutte le idee)

- HBM: Micron ha venduto tutta la produzione HBM4 del 2026 con contratti pluriennali; SK hynix ha il 57-62% del
  mercato HBM; un GB di HBM consuma 4 volte il wafer di un GB di DRAM normale [fonte: T1020]. I centri dati AI
  prendono il 70% dei chip di memoria nel 2026 (stima riportata, non verificata alla fonte primaria) [fonte: T1020].
- DRAM dei server: contratti +13-18% nel 3° trimestre 2026, aumenti ogni trimestre fino al 2° semestre 2027,
  carenza attesa nel 2027; offerta di bit RDIMM +15-20% nel 2027, meno della crescita delle CPU [fonte: T1032].
  Kit DDR5 al dettaglio in Germania quasi 5 volte il prezzo di un anno prima [fonte: T1034]. Redis scrive che la
  DRAM dei server è circa raddoppiata a inizio 2026 (venditore) [fonte: T1010].
- GPU: H100 on demand 3,00 $/h (GCP), 3,38 (Spheron), 3,90 (AWS), 6,98 (Azure) [fonte: T1039, pagina di un
  venditore che riporta i listini altrui]; 2,37 $/h a maggio 2025 secondo l'indice Silicon Data [fonte: T1040].
  AWS ha alzato del 15% i Capacity Block H200 a gennaio 2026 [fonte: T1030].

La scarsità è provata. Il problema, idea per idea, è un altro: quasi sempre l'architettura alternativa **esiste già
come opzione gratuita del software che il cliente usa**, o è già venduta da aziende con molti soldi.

---

## Idea T1-A — KV cache a livelli per chi fa inferenza su GPU proprie (cuneo: agenti)

**Già nel registro (dopo revisione):** la base di questa idea **è** la scheda 2 del tema B ("cache KV su CPU/SSD per
chi fa girare modelli aperti sulle proprie GPU", esito "candidato debole", stessi concorrenti: Tensormesh 24,5 M$,
LMCache 15×, Dynamo KVBM gratis). Non l'avevo scritto: errore mio. **Di nuovo** qui c'è solo: (a) il cuneo
"ritenzione della KV durante le pause degli agenti" (Continuum, T1031); (b) la prova con la regola severa che la parte
base è configurazione (T1015, T1001, T1016). Il verdetto "debole" sotto vale **solo per il cuneo** (a); per la base
resta l'esito del registro.

**Cosa vendiamo e a chi:** un servizio software che tiene la KV cache fuori dalla HBM (in DRAM/NVMe) e la tiene
"viva" durante le pause degli agenti, misurando le ore-GPU risparmiate, a chi serve modelli aperti su GPU proprie
o affittate (piccoli cloud GPU, aziende con H100 in casa).

Cosa è la KV cache: i dati intermedi che il modello crea leggendo il testo; crescono con la lunghezza del
contesto e devono stare in memoria GPU durante la generazione; se non ci stanno, si buttano e si ricalcolano
[fonte: T1001]. Esempio calcolato: per Llama-3.1-8B una pagina vLLM è 62,5 KB [fonte: T1003]; che la pagina sia di 16
token e un layer, e che i layer siano 32, è [deduzione dall'architettura nota, non letta in una pagina]: fanno circa
125 KB per token, cioè 16 GB per 128.000 token
(calcolo in `T1_valore.py`, sezione A). Una H100 ha 80 GB [fonte: T1039]; con un 70B in FP8 restano circa 10 GB
per la KV cache (venditore) [fonte: T1039].

**Le 5 caratteristiche OLIX**
1. Grande collo di bottiglia: **sì**. HBM venduta in anticipo [fonte: T1020]; Nvidia scrive che quando la memoria
   GPU finisce si sceglie tra ricalcolare, accorciare il contesto o comprare GPU [fonte: T1001].
2. Architettura alternativa: **sì in teoria**, la KV cache diventa un dato su più livelli (GPU, CPU, disco, rete)
   invece di un sottoprodotto buttato a fine richiesta [fonte: T1003].
3. Vantaggio strutturale: **in parte**. Toglie HBM per il contesto, non per i pesi del modello. LMCache dichiara
   fino a 15 volte il throughput (venditore/autori) [fonte: T1003]; WEKA dichiara 1000 volte la capacità e TTFT
   20 volte più basso a 128.000 token (venditore) [fonte: T1004].
4. Mercato grande: **sì, ma in mano ad altri**. Nvidia Dynamo, LMCache, WEKA, VAST [fonte: T1001]; Tensormesh
   24,5 M$ raccolti da Nvidia, AMD, CoreWeave [fonte: T1009].
5. Nuova economia: **in parte**. Contesti lunghi e sessioni "con stato" serviti con profitto (dichiarazione WEKA)
   [fonte: T1004].

**Regola severa: NON passa per la parte base.** Prove:
- vLLM ha l'offload della KV in RAM come opzione nativa: `--kv-transfer-config` con `OffloadingConnector` e
  `cpu_bytes_to_use` [fonte: T1015].
- Dynamo lo accende con due variabili (`DYN_KVBM_CPU_CACHE_GB`, `DYN_KVBM_DISK_CACHE_GB`); LMCache con
  `ENABLE_LMCACHE=1` e `LMCACHE_MAX_LOCAL_CPU_SIZE` [fonte: T1001].
- llm-d (CNCF, open source) fa già l'instradamento che sa in quale livello sta ogni blocco; IBM conclude che
  "l'offload in CPU è la scelta semplice di default" [fonte: T1016]. SGLang ha HiCache [fonte: T1015].
Quindi "spostare la KV cache su DRAM/NVMe" è una configurazione del software che il cliente usa già.
(giro 2) **E anche una parte del cuneo "agenti" è già configurazione gratuita:**
- Nvidia Dynamo ha le "agent hints": il programma dell'agente allega a ogni richiesta `priority`, `osl` e
  `speculative_prefill` "giving the router and runtime the context they need to make agent aware scheduling and
  caching decisions" [fonte: R7001 righe 129, 189-193]. Nvidia descrive proprio il nostro problema: "A 2-30 second tool
  call pause can age out an agent's entire prefix, forcing full recomputation when it resumes" [fonte: R7001 riga 309].
- Con SGLang si accende con due opzioni: `--enable-priority-scheduling` e `--radix-eviction-policy priority` ("Evicts
  lowest-priority leaf nodes first"); con HiCache i blocchi a bassa priorità scendono prima in RAM [fonte: T5002 righe
  43-79; R7002 righe 160-170]. Nell'ultima versione è "the supported production path" [fonte: T5003 righe 124-125].
- TensorRT-LLM (Nvidia, gratuito) permette priorità per intervalli di token e una durata (`TokenRangeRetentionConfig`,
  `decode_duration_ms`) [fonte: T5004 righe 376-448].
- Il TTL "alla Continuum" Nvidia l'ha già provato: in Dynamo v1.0 "Cache pinning (experimental)" con TTL, che il NeMo
  Agent Toolkit calcola "as the product of how many times a block is expected to be reused and the time between those
  requests" [fonte: R7002 righe 172-183].

**Difensore — cosa resta che non è una riga di configurazione:**
- (giro 2) Il TTL non è in produzione: nell'ultima versione di Dynamo "`nvext.cache_control` is not a supported
  cache-pinning request extension" e "TTL or per-token-range retention directives are future API work" [fonte: T5003
  righe 72, 124; R7001 righe 196-198, 341-344]. La versione sperimentale era "available on development branches only",
  spenta di default e con TTL "clamped to [300, 3600] seconds. You cannot pin for less than 5 minutes" [fonte: T5002
  righe 115, 257-259]: troppo grossolana per pause di 2-30 secondi [R7001 riga 309]. (giro 3) Per vLLM: "in current
  vLLM releases, request priority only affects scheduling order ... not KV cache eviction" (risposta automatica del
  forum, RunLLM, 9/7/2026) [fonte: RG002]; la stessa risposta dice che c'è "active discussion and ongoing work" (issue
  #47802, PR #47837) e cita la **RFC #37003 "Context-Aware KV-Cache Retention API"**, che propone di annotare i blocchi
  con priorità di eliminazione [fonte: RG002]. La RFC **non l'ho letta** (GitHub bloccato, RG001); che proponga anche
  priorità per intervalli di token e una durata lo dicono solo i risultati di ricerca [solo ricerca]. Quindi in vLLM la
  ritenzione per agenti **non è ancora unita, ma è in lavorazione**. Il buco esiste, ma è stretto e dentro ci sono
  Nvidia e la comunità vLLM, che lo hanno in programma: per le regole questo prova la domanda, non scarta.
- Le pause degli agenti: i motori buttano la KV cache di una richiesta finita se ci sono altre richieste in coda;
  con gli agenti (chiamata a uno strumento, poi si riprende) questo rompe il riuso. Continuum (Berkeley, Stoica)
  tiene la KV in GPU per un tempo deciso dal costo di ricarica e dalla coda, e dichiara tempi di completamento
  migliori di oltre 8 volte su SWE-Bench, BFCL, OpenHands [fonte: T1031]. È una ricerca, non un'opzione di vLLM
  (non ho verificato se è già stata unita a vLLM).
- Quando conviene: con rete lenta (32 Gbps) caricare la KV batte il ricalcolo solo sopra 256.000 token, misurato su
  macchine B200 [fonte: T1003, §7.7]. Le impostazioni giuste sono tre e nessuna è accesa di default; due errori di
  configurazione "non danno nessun errore" [fonte: T1015]. Le aziende non entrano nel codice di LMCache e vogliono
  immagini Docker [fonte: T1003, §8.3]. C'è spazio per "accendere bene e misurare".
- Avvocato del diavolo su questo spazio: Tensormesh vende proprio il cruscotto che trasforma i colpi in cache in
  dollari [fonte: T1009], e alcuni autori di Continuum (Hanchen Li, Xiaokun Chen, Qizheng Zhang) compaiono anche tra
  autori e ringraziamenti di LMCache [fonte: T1003, T1031] [deduzione: è lo stesso gruppo, il cuneo "agenti" è nel
  loro piano].

**(1) Chi lo vende già:** (giro 2) Nvidia Dynamo con agent hints e priorità, gratuito, e il TTL in programma
[fonte: R7001, T5003]; (giro 3) **un campo di ricerca affollato**: Continuum [T1031], RD001 (prototipo su vLLM di
"resident KV claims"), RD002 (ritenzione per attese di minuti-ore; batte vLLM del 23-51%, MORI del 22-29% e Continuum
del 41-52% in goodput, con l'offload in RAM pieno), RD003 (Penelope su SGLang), e quelli citati da RD002: MORI,
InferCept, KVFlow, Autellix [fonte: RG003 righe 216, 937-1195, 1786-1820]; vLLM ci lavora (RFC #37003, RG002). Tensormesh (LMCache): 4,5 M$ seed + 20 M$ (Nvidia, AMD, CoreWeave, Laude, Valley),
prodotto SaaS "Tensormesh Inference", clienti con colpi in cache oltre il 70% (venditore), nessun cliente nominato
[fonte: T1009]. WEKA Augmented Memory Grid: incluso in NeuralMesh, provato su Oracle OCI [fonte: T1004]. VAST:
35 GB/s verso una H100 con Dynamo [fonte: T1001]. Nvidia Dynamo KVBM: gratuito [fonte: T1001]. Prezzi: non trovati
(pagina prezzi WEKA non letta).
**(2) In casa?** Sì: "compagnia T" e "F" lo usano in produzione, banche e aziende di raccomandazione (nomi
nascosti) [fonte: T1003]; DeepSeek ha 3FS, ByteDance InfiniStore [fonte: T1003].
**(3) Chi paga e quanto** (`T1_valore.py`, A e R). Si conta: dollari l'anno per una H100 se il riuso della KV toglie
una quota s del tempo-GPU. Per chi **affitta** vale l'affitto 3,00-3,90 $/h [fonte: T1039]: con s = 10-50% [ipotesi]
2.628-17.082 $, a noi 657-4.270 $.
(giro 2) **Per chi ha GPU proprie vale la regola unica** (la stessa di T1-B e T2-A). (giro 3, rilievo M2) Ora applicata
davvero allo stesso modo: `T1_T2_regola_unica.py`; capacità guadagnata k = s/(1-s), crescita della domanda g [ipotesi,
caso base 20% come T2-A]:
- domanda **ferma** (g = 0): la GPU liberata non vale nulla come capacità; al massimo l'energia, se si spegne: 350-700 W
  [fonte: T5005 riga 376] a 9,52-14,27 c/kWh [fonte: T5006, media USA] = 292-875 $ per GPU l'anno. Con s = 10-50%:
  **29-438 $ l'anno, a noi 7-109 $** (in un parco di molte GPU: una quota s di lavoro su 1 GPU non ne spegne nessuna).
  (giro 3, rilievo B4) È un **tetto**: 350-700 W è il consumo massimo (TDP) [T5005 riga 376]; una GPU poco usata
  consuma meno, e spegnendola si risparmia solo quello (quanto, non l'ho verificato: nessuna fonte letta lo dice);
- domanda che **cresce** di g: vale la capacità nuova evitata, **min(g, k)**, al prezzo di quella che si comprerebbe
  davvero, più l'energia (tetto) delle GPU che restano libere. Chi cresce compra B200 [deduzione: nessuna fonte lo
  dice; CoWoS "booked through 2027" [T2030] può renderle introvabili, quindi stampo anche il caso H100], che per token
  costa 4,2-6,3 volte meno dell'H100 [fonte: T4007 righe 51-52, un solo modello grande]: un'ora-H100 liberata vale
  0,19-0,28 $. Con **g = 20%**: s = 10% → **181-271 $ l'anno, a noi 45-68 $**; s = 50% → capacità 325-488 $ (a noi
  81-122 $), con l'energia di 0,4 GPU libere (tetto) 442-838 $ (a noi 111-210 $). Il controllo mese per mese su 3 anni
  (awk) dà 169-1.129 $ (a noi 42-282 $): stesso ordine. Prima scrivevo 163-1.220 $ (a noi 41-305 $): era il **tetto**
  (crescita ≥ s, fino al 50% della GPU). Se si ricomprassero H100: 1.139-2.400 $, a noi 285-600 $.
- 1,17 $/h è il costo di possesso di un **grande** compratore ("Large-hyperscaler-volume ownership" [T4007 riga 45]): un
  piccolo paga di più.
Secondi modi:
- `T1_indipendente.awk` parte A (simulazione di sessioni, tutte ipotesi): s = 5-60% contro un motore con offload già
  configurato. (giro 2) **È un tetto, non una stima**: la HBM tenuta durante la pausa non costa nulla nel modello.
- (giro 2) **Secondo modo davvero indipendente**, `T1_ritenzione.awk`: conta il tempo-GPU e fa pagare la HBM occupata
  durante la pausa (KV × durata / HBM disponibile). Ingressi diversi dal primo modo: prompt di sistema 32.000 token e 20
  turni [R7001 righe 328, 349], pause 2-30 s [R7001 riga 309], ricarica a 4 GB/s (rete da 32 Gbps [T1003]) o 35 GB/s
  (VAST verso una H100 [T1001 riga 40]); velocità di prefill 5.000-20.000 token/s, token per turno: ipotesi. Esito:
  - tenere la KV in HBM batte la **ricarica** da un offload veloce (35 GB/s) solo per pause sotto **1,7 s**; le pause
    degli agenti sono 2-30 s: **s = 0%**. Con offload lento (4 GB/s): s = 0-66% se la ricarica **blocca** la GPU,
    0-0,4% se è **sovrapposta** al calcolo (giro 3, rilievo B1: prima scrivevo solo il primo caso);
  - batte il **ricalcolo** per pause sotto 24-96 s: senza offload s = 0-91%.
  - (giro 3, rilievo M1) **Ipotesi che decide, prima non scritta:** il modello conta la HBM tenuta come tempo-GPU perso
    **1:1** (KV × durata / HBM). È vero solo a GPU **piena** di KV di altre richieste. **Non conta** i tempi di attesa in
    coda né la latenza (TTFT): solo tempo-GPU. E suppone che senza ritenzione il motore butti sempre la KV.
  - (giro 3) **Sensibilità** (`T1_ritenzione_sens.py`, `.awk`; phi = costo vero della HBM tenuta rispetto all'1:1;
    pause anche 1,1 s e 2,03 s, mediana e 90% delle chiamate a strumenti nelle tracce MORI riportate da RD002 [RG003
    riga 154]; HBM per la KV 60 GB su H100 o 160 GB su B200 da 180 GB [T2030 riga 192]; ricarica anche a 57,5 GB/s,
    misurata da RD002 [RG003 riga 1433]). Quota s massima contro un offload già configurato:

    | Caso (pause 1,1-30 s) | ricarica sovrapposta, 35-57,5 GB/s | ricarica che blocca, 57,5 GB/s | ricarica che blocca, 35 GB/s | offload lento 4 GB/s (blocca) |
    |---|---|---|---|---|
    | H100, phi = 1,7 (GPU satura, misura RD002) | 0% | 0% | 0% | 0-67% |
    | H100, phi = 1 (conto 1:1) | 0% | 0% | 0-9,5% | 0-70% |
    | H100, phi = 0,5 / 0,25 (GPU non piena) | 0% | 0-8,6% / 0-13,3% | 0-18% / 0-22% | 0-73% / 22-75% |
    | B200 160 GB, phi = 1 | 0% | 0-13,6% | 0-24,5% | 15-78% |

    Il "circa zero" di prima regge **solo** con la ricarica sovrapposta al calcolo (0% in tutti i casi, anche B200 e GPU
    non piena) oppure con ricarica che blocca ma GPU piena di KV, HBM da H100 e pause di almeno 2 s. Con ricarica che blocca, pause brevi
    (1-2 s), GPU non piena o B200 la ritenzione toglie **fino al 9-25%** del tempo-GPU (i massimi vengono dalle pause di
    1,1-2 s; con le sole pause 2-30 s di R7001 il massimo va da 0% a 19% secondo il caso).
  - (giro 3) **Controllo indipendente, misurato (RD002, testo intero RG003):** RD002 usa **lo stesso conto 1:1** come
    prezzo della HBM ("capacity-accounting price": 0,0176 GPU-s/s [RG003 riga 1417]) e lo misura a GPU satura: 0,023-0,030
    GPU-s/s, "bracketing this accounting price from above" [RG003 riga 1426]; cioè a GPU piena l'1:1 è **prudente a
    favore del cuneo** (phi misurato 1,3-1,7). A GPU non satura la KV tenuta "can consume unused headroom without reducing
    measured goodput" [RG003 riga 1314], ma allora vLLM **non la butta**: a 1,5 richieste/s "both arms retain 97–100%"
    [RG003 riga 1295]: il cuneo vale zero per l'altra ragione. Il pareggio HBM/RAM misurato da RD002, con ricarica DMA
    sovrapposta, è t1 = 1,13 s su H100 NVL, 0,86 s su A100, 0,17 s su L40S [RG003 righe 1577-1630], e RD002 ne conclude
    che "t1 ≈ 1 s is short enough that we offload at suspension" [RG003 righe 672-678]. Caricando invece tutto il
    trasferimento su 4 GPU (0,19 GPU-s [RG003 riga 1447]) t1 sale a 10,8 s (tetto molto prudente).
  - (giro 3) **Cosa resta, dalle fonti nuove (a sfavore del "circa zero"):** il valore che le ricerche trovano **non**
    sta nel tenere la KV in HBM durante pause di secondi, ma nel **governare il livello in RAM quando è pieno**: RD002
    con 380 GB di RAM già accesi migliora il goodput del 23-51% contro vLLM con offload [RG003 righe 216, 845-849], ma
    con attese umane di minuti-ore e il livello RAM saturo apposta (carico doppio della capacità); RD003 (Penelope)
    toglie il 46-76% del TTFT e il 36-60% del tempo di completamento contro SGLang con offload [RG004 righe 875-882],
    ma con le cache "capped ... to create memory pressure" [RG004 riga 754]; quando la cache basta "TTFT and JCT
    differ by less than 3%" [RG004 riga 936]. E sono guadagni di **tempo** (code, TTFT), che il mio modello non conta.
  - Quindi: contro un motore con offload veloce già configurato e **con spazio in RAM** il cuneo "ritenzione in HBM"
    vale **circa zero in tempo-GPU** se la ricarica è sovrapposta al calcolo (come misura RD002) e fino al 9-25% se la
    ricarica blocca la GPU; vale molto (23-76%, ricerche) **sui tempi** e quando la RAM dell'offload è piena. Non ho
    verificato se Dynamo, LMCache o vLLM sovrappongono la ricarica al calcolo.
- **I due modi NON danno lo stesso ordine di grandezza** (prima avevo scritto il contrario): 5-60% (tetto, senza costo
  della HBM) contro 0% (offload veloce, ricarica sovrapposta) - 25% (ricarica che blocca, B200) - 66-78% (offload
  lento). (giro 3) Le parti che decidono sono **se la ricarica blocca la GPU** e la **velocità della ricarica**; la prova
  sotto le misura.
Chi firma: il capo dell'infrastruttura di un piccolo cloud GPU o di un team che serve modelli propri.
**(4) Difendibile contro "lo rifaccio con Claude e open source"?** No per la parte base (è già open source e di
Nvidia). (giro 2) No neanche per il cuneo: priorità per agente in Dynamo + SGLang e in TensorRT-LLM sono gratuite, il
TTL è nel programma di Nvidia [R7001, T5003, T5004]. Forse sì per la misura neutrale "quanto mi fa risparmiare
davvero", ma Tensormesh la regala nel prodotto.

**Prova che decide:** su una H100 affittata, un agente di programmazione aperto (es. SWE-Bench) servito con vLLM
in quattro modi: senza offload, con offload in CPU configurato bene, con ritenzione durante gli strumenti (codice di
Continuum, oggi un fork degli autori, non vLLM: non verificato), e (giro 2) SGLang dentro Dynamo con priorità per
agente (`--enable-priority-scheduling`, `--radix-eviction-policy priority`, HiCache [T5002]). Si misurano ore-GPU per
compito. Se il quarto modo arriva entro il 10% del terzo, il cuneo è configurazione e cade. Costo stimato:
10-20 ore a 3-4 $/h = 30-80 $ [deduzione da T1039].
Non si fa sulla macchina Linux da 4 CPU e 16 GB: serve una GPU. Serve il sì di Mirko.

**Esito: candidato debole (solo il cuneo "agenti"; la base è B scheda 2 del registro, già debole), più debole dopo il
giro 2.** La scarsità è vera e il mercato è validato, ma la parte "architettura diversa" è già una configurazione
gratuita (vLLM, Dynamo, LMCache, llm-d) e (giro 2) **il cuneo è in arrivo come funzione gratuita di Dynamo**: la
priorità per agente è già configurazione (SGLang, TensorRT-LLM), il TTL è "future API work" di Nvidia [R7001, T5003,
T5004]. (giro 3) Il secondo modo indipendente dice che contro un offload veloce già acceso, con spazio in RAM, la
ritenzione in HBM vale **circa zero in tempo-GPU se la ricarica è sovrapposta al calcolo** (lo conferma la misura di
RD002: pareggio HBM/RAM 0,17-1,13 s) e **fino al 9-25%** se la ricarica blocca la GPU (pause di 1-2 s, GPU non piena o
B200); tempi di coda e latenza non contati, e lì le ricerche trovano guadagni grandi (RD002, RD003) quando la RAM
dell'offload è piena. Con GPU proprie il valore è **circa zero a domanda ferma (solo energia, tetto: 7-109 $ a noi per
GPU l'anno)** e, con domanda che cresce del 20%, 45-210 $ a noi per GPU l'anno (prima 41-305 $: era il tetto).
(giro 3) Il campo è **affollato** (RD001-RD003, MORI, InferCept, KVFlow, Autellix) e vLLM ci lavora (RFC #37003, RG002).
Non scartata: oggi il TTL in produzione non c'è (T5003) e vLLM non ha ancora la priorità nella ritenzione (RG002); la
prova sopra dice quanto vale.

---

## Idea T1-B — GPU come "cache dei modelli": modelli parcheggiati in RAM e svegliati a richiesta

**Cosa vendiamo e a chi:** un regolatore che tiene molti modelli poco usati su poche GPU (pesi in RAM o su NVMe,
svegliati in pochi secondi), a chi ha GPU proprie e un modello fermo per ogni GPU.

Vicinanza ai temi già studiati: non è "GPU negli stessi kW" (giro 13, energia) né "ridurre la bolletta a token"
(tema B scheda 1): qui la risorsa è la HBM occupata da pesi di modelli usati poco. (dopo revisione) È però vicina alla
**scheda 3 del tema B** (condividere le GPU in Kubernetes, "debole"), che citava già Run:ai (comprato da Nvidia) e
Automat-it con 54 modelli su una GPU: non l'avevo detto. Di nuovo qui: i pesi parcheggiati in RAM e svegliati a
richiesta (non la divisione della GPU), e le prove nuove sotto (Run:ai GPU Memory Swap, Aegaeon).

**Le 5 caratteristiche OLIX**
1. Collo di bottiglia: **in parte**. GPU care e poco usate: media 5% su "decine di migliaia" di cluster Kubernetes
   nel cloud (Cast AI, dato del venditore) [fonte: T1030]. (dopo revisione) Su "un modello per GPU": Alibaba scrive
   che oltre il 90% dei modelli è usato poco e che la soluzione standard è "riservare almeno un'istanza per modello"
   [fonte: R2003]. (giro 2) Quel 90% si riferisce al **catalogo mondiale** ("Hugging Face now hosts over one million
   models" [R2003 riga 33]), non ai modelli di una singola azienda.
2. Architettura alternativa: **sì**: la GPU diventa una cache dei modelli, la RAM il deposito [fonte: T1026].
3. Vantaggio strutturale: **in parte**. Cambio modello da 30-100 s a 0,1-6 s (venditore/progetto) [fonte: T1026];
   ma serve RAM per i pesi (livello 1), che oggi è cara [fonte: T1032, T1034].
4. Mercato grande: **sì, il problema è provato; chi paga no** (dopo revisione). Alibaba ha messo in produzione
   Aegaeon in Model Studio: fino a 7 modelli per GPU e "GPU consumption" ridotto dell'82% (numero del venditore)
   [fonte: R2003]; Nvidia Run:ai ha la funzione "GPU Memory Swap" per servire più modelli "warm" sulla stessa GPU
   [fonte: R2001]. Questo prova il problema per chi serve **molti modelli** (piattaforme di modelli). Non prova che un
   cliente medio paghi un terzo: Aegaeon è interno ad Alibaba e Run:ai dal 13/10/2026 è open source [fonte: T4004].
5. Nuova economia: **in parte**: tenere 10 modelli specialistici al prezzo di 1-4 GPU.

**Regola severa: NON passa.** vLLM ha `--enable-sleep-mode` con due livelli [fonte: T1026]; llmux (Doubleword, open
source) fa già il multiplexer con 5 livelli di sonno, compreso CRIU, e un'API compatibile OpenAI [fonte: T1027].
(dopo revisione) **E per chi usa Run:ai è un'impostazione:** "GPU memory swap feature enables you to load multiple
models to a single GPU ... the model in use is loaded into the GPU memory and the rest of the models are swapped-out
to the CPU memory"; si accende con `global.core.swap.enabled`, poi `gpuResourceOptimization.swapEnabled` e
`cpuSwapMemorySize` sul gruppo di nodi; "warm start that takes only a fraction of a second to a few seconds"
[fonte: R2001]. Nvidia dal 13/10/2026 dichiara open source "the full platform" Run:ai, gratis come "Community
Product" [fonte: T4004]; che il GPU Memory Swap sia dentro la parte open source **non l'ho verificato** (T4004 non lo
nomina). (giro 2) Anche l'avvio a freddo dei modelli si accorcia con configurazione gratuita: Model Streamer, open
source, "integrated upstream" in vLLM con `--load-format runai_streamer` [fonte: T4004 righe 170-179]. È
configurazione più progetti gratuiti.

**Difensore (cosa resta, dopo revisione):** llmux tiene **un solo modello attivo per volta** e ha una politica FIFO
[fonte: T1027]; le regressioni di vLLM sul sonno (v0.14+) vanno corrette con patch [fonte: T1027]. In Run:ai la scelta
di **dove mandare ogni richiesta** resta all'amministratore: "Using an application load balancer, the administrator
can control to which server each inference request is sent"; lo swap rallenta se più modelli lavorano insieme e
"it is important to evaluate whether memory swapping is suitable" [fonte: R2001]. Quindi un regolatore della flotta
esiste in parte (Run:ai fa lo swap, non la regola su quale modello mettere dove); Aegaeon fa anche la regola, ma è
interno ad Alibaba [fonte: R2003] (se il codice sia pubblico: non verificato). (giro 2) Un limite di Run:ai a favore
del buco: la RAM della CPU per i modelli parcheggiati è "limited" e va limitata dall'amministratore; l'esempio della
pagina suppone GPU condivise da 2-4 carichi ("assuming", è un esempio, non una misura) [fonte: R2001 riga 239], meno
dei 10 modelli su 1-3 GPU dello scenario sotto. Il buco che resta è piccolo: chi serve molti modelli, non usa Run:ai e
non lo vuole installare.

**(1) Chi lo vende già:** Nvidia Run:ai (GPU Memory Swap) [fonte: R2001], venduto come prodotto con supporto e dal
13/10/2026 anche open source [fonte: T4004]; Aegaeon in casa Alibaba [fonte: R2003]. Modal, Baseten: non letti.
**(2) In casa?** Sì, con vLLM + llmux [fonte: T1026, T1027], o con Run:ai open source [fonte: T4004].
**(3) Chi paga e quanto** (`T1_valore.py`, B). Si conta: GPU liberate in un anno mettendo 10 modelli su meno GPU
con obiettivo di uso 60%, **meno la RAM in più** (dopo revisione). RAM: 160 GB per 10 modelli 8B in BF16 [deduzione]
a 47,9 $/GB (DDR5 64 GB a 3.066,99 $ [fonte: T4001]) = 7.667 $, cioè 2.556 $ l'anno in 3 anni [ipotesi].
Prezzo GPU: 3,00-3,90 $/h solo per chi affitta [fonte: T1039]. Per chi ha GPU proprie (giro 2) **vale la regola
unica** (la stessa di T1-A e T2-A, `T1_valore.py` sezione R): a domanda **ferma** le GPU liberate valgono solo
l'energia se si spengono (292-875 $ per GPU l'anno [T5005, T5006]); se la domanda **cresce** (nuovi modelli da
servire) valgono il posto nuovo evitato, al prezzo della scheda che si comprerebbe davvero per un modello 8B: dalla
RTX PRO 6000 a 0,68 $/h [fonte: T2020 riga 57] fino a ricomprare una H100 a 1,17 $/h [fonte: T2021] (costi di
possesso da grande compratore [T4007 riga 45]: un piccolo paga di più).
- Formula (Python), GPU liberate: uso 5% → 10→1; uso 20% → 10→4; uso 50% → 10→9.
- Secondo modo indipendente (`T1_indipendente.awk`, B): simulazione minuto per minuto per 30 giorni, modelli accesi a
  raffiche (media 10 minuti, ipotesi), GPU che bastano nel 99% dei minuti. Uso 5% → servono **3** GPU, non 1; uso 20%
  → 5, non 4; uso 50% → 9, uguale. La formula sopravvalutava i casi a uso basso perché ignorava le raffiche.
- Valori l'anno, già tolta la RAM (2.556 $), simulazione (formula tra parentesi):

| Uso | Affitto (simulazione a 3,90 $/h; formula 3,00-3,90) | GPU proprie, domanda ferma (solo energia) | GPU proprie, domanda che cresce (RTX PRO 6000 - H100) | A noi 25%, domanda che cresce |
|---|---|---|---|---|
| 5% | 236.592 a 3,90 $/h (233.964-304.920) | -513 / 3.569 (71 / 5.320) | 39.142-69.189 (51.055-89.687) | 9.785-17.297 (12.764-22.422) |
| 20% | 168.264 a 3,90 $/h (155.124-202.428) | -1.096 / 1.819 (-805 / 2.694) | 27.228-48.690 (33.185-58.939) | 6.807-12.173 (8.296-14.735) |
| 50% | 31.608 a 3,90 $/h (23.724-31.608) | negativo (-2.264 / -1.681) | 3.401-7.693 | 850-1.923 |

  A domanda ferma la RAM in più può costare più dell'energia risparmiata: valore **circa zero o negativo**.
  (giro 3, rilievo B4) L'energia è un **tetto**: queste GPU erano usate al 5-50%, e spegnendole si risparmia il loro
  consumo a vuoto, sotto il TDP di 350-700 W (quanto sotto, non l'ho verificato).
- (giro 3, rilievo M2) **Le colonne "domanda che cresce" sopra sono un tetto**: valore = GPU liberate × prezzo vuol
  dire che il cliente avrebbe comprato 7-9 GPU nuove su 10 (crescita del 70-90%). Con la regola di T2-A, **min(g, k)**,
  e g = 20% (2 modelli nuovi su 10; RAM per 12 modelli: 3.067 $ l'anno) (`T1_T2_regola_unica.py`; simulazione
  indipendente con 12 modelli in `T1_T2_regola_unica.awk`):

| Uso | GPU nuove evitate (formula / simulazione) | Solo capacità, $ l'anno (RTX PRO 6000 - H100) | A noi 25% | Con l'energia delle GPU libere (tetto), a noi |
|---|---|---|---|---|
| 5% | 2 / 2 | 8.847-17.431 | **2.212-4.358** | 2.795-6.108 (sim. 2.722-5.889) |
| 20% | 2 / 2 | 8.847-17.431 | **2.212-4.358** | 2.577-5.452 (sim. 2.504-5.233) |
| 50% | 2 / 2 | 8.847-17.431 | **2.212-4.358** | uguale (nessuna GPU libera) |

  Circa **4 volte meno** del tetto (a noi 9.785-22.422 $ a uso 5%). Con g = 50%: a noi 6.488-11.853 $ (uso 5-20%),
  2.020-6.728 $ (uso 50%).
Il valore dipende tutto dall'uso reale per modello, che non conosco (il 5% di Cast AI [T1030] è una media di cluster,
non per modello).
**(4) Difendibile?** Debole: un cliente con un ingegnere rifà llmux + un po' di regole.

**Prova che decide:** 4-10 modelli piccoli su 1-2 GPU affittate, traffico sintetico con picchi; misurare latenza in
più e GPU risparmiate rispetto a "un modello per GPU". Costo 20-60 $ di GPU [deduzione da T1039]. Non si fa senza GPU.

**Esito: candidato debole, più debole di prima (dopo revisione e giro 2).** Il problema è provato per le piattaforme
con molti modelli (Aegaeon: oltre il 90% dei modelli del catalogo mondiale usati poco, R2003), ma la soluzione è
un'impostazione di Run:ai (R2001), che Nvidia ha reso open source (T4004), oltre a vLLM sleep mode, llmux e Model
Streamer. Resta solo chi serve molti modelli senza Run:ai. (giro 2) Con GPU proprie il valore è **circa zero a domanda
ferma**; se la domanda cresce, a uso 5% è 39.142-89.687 $ l'anno (prima 236.520-307.476 $ a prezzo d'affitto senza
RAM: da 2,6 a 7,9 volte più basso; con la sola H100 2,6-3,4 volte con la formula, 3,4-4,4 con la simulazione).
(giro 3) Quei 39.142-89.687 $ sono il **tetto** (crescita del 70-90%); con crescita del 20% il valore è 8.847-17.431 $
l'anno per 10 modelli, **a noi 2.212-4.358 $** (fino a 6.108 $ con l'energia, tetto), uguale con formula e
simulazione. Nessuna prova che qualcuno paghi un terzo.

---

## Idea T1-C — SAP HANA: togliere dalla RAM i dati freddi

**Cosa vendiamo e a chi:** un servizio che trova i dati HANA freddi e li sposta fuori dalla memoria (estensione su
disco NSE, archiviazione), alle aziende con S/4HANA o BW su HANA, pagato sul costo di memoria tolto.

Vicinanza ai temi già studiati: è "memoria a livelli", come KVM e JVM; la differenza è che qui il costo non è solo
la RAM ma la licenza e la taglia del sistema.

**Le 5 caratteristiche OLIX**
1. Collo di bottiglia: **sì**: HANA tiene tutto in memoria; HANA Enterprise è venduta a blocchi da 64 GB di memoria e
   non è scontabile [fonte: T1008, articolo di JNC del 7/12/2021: regole e prezzi di 5 anni fa]; TCO 250.000 € per TB
   l'anno: è un'ipotesi ("ASSUMPTION") della slide del venditore SNP [fonte: T1022].
2. Architettura alternativa: **no**: NSE, archiviazione e "nearline" sono strati di SAP e dei partner sopra HANA.
3. Vantaggio strutturale: **in parte**: meno memoria, non meno dipendenza da HANA.
4. Mercato grande: **sì**: SNP (Kyano Outboard, certificato SAP, clienti Delivery Hero, UFA, Grupo El Rosado)
   [fonte: T1025]; SNP dichiara fino al 48% dei dati poco usati e 30% di crescita annua (venditore) [fonte: T1022].
5. Nuova economia: **no**.

**Regola severa: NON passa.** L'archiviazione usa gli strumenti standard di SAP, che SNP automatizza [fonte: T1025].
(dopo revisione) Che NSE sia una funzione di HANA con tabelle "page loadable" e un "NSE Advisor" viene **solo dai
riassunti di ricerca** [solo ricerca, pagina non letta]: T1025 non lo dice (l'avevo citata male) e le pagine SAP su
NSE sono bloccate (T1007, T1021, T4003). Quindi la regola severa qui si regge sull'archiviazione SAP + SNP, non su NSE.
Inoltre la licenza Runtime costa il 15% del valore delle applicazioni SAP e **non dipende dai GB** [fonte: T1008, che
dice che quel valore "usually covers most of the SAP software you own"; che Runtime sia "la più comune" non è scritto,
tolto]: togliere memoria riduce la licenza solo per chi ha Enterprise Edition.

**(1) Chi lo vende già:** SNP Kyano Outboard ("ridurre storage e licenze del 25% in 5 anni", esempio 5 TB, venditore)
[fonte: T1025]; partner SAP come One Consultants "Oxygen" e PBS (pagine bloccate, T1023). Prezzi: non pubblici.
**(2) In casa?** Sì, con consulenti SAP e lo strumento di SAP; Redress vende la trattativa SAP "for a fixed fee, or
25% of what we save you" [fonte: T1006]; JNC (autore di T1008) difende i clienti negli audit HANA [fonte: T1008]
(che JNC lavori a quota del risparmio non è scritto: tolto).
**(3) Chi paga e quanto** (`T1_valore.py`, C, rifatto dopo revisione separando i due tipi di licenza). Sistema da
2-5 TB [esempi SNP: T1022, T1025], tolto 10-30% [ipotesi]:
- **Cliente Runtime:** la licenza non cambia [fonte: T1008]. Resta la RAM, e solo se la macchina si rimpicciolisce:
  a 47,9 $/GB [fonte: T4001] in 3-5 anni, **1.917-23.961 $ l'anno, a noi 479-5.990 $**.
- **Cliente Enterprise (a GB):** supporto 22% sulla licenza dei GB tolti (206-220 $/GB l'anno [fonte: T1008, T1006])
  **se** SAP lascia ridurre i GB in licenza (non verificato): 41.250-330.000 $ l'anno, a noi 10.312-82.500 $.
  (giro 2) 206-220 $/GB è una **media**: la licenza è "a tiered pricing model, meaning the more you buy, the cheaper the
  unit cost becomes" [fonte: T1008 riga 38], quindi gli ultimi GB di un sistema da 2-5 TB costano meno della media e
  questi numeri sono **alti** (quanto, non verificato: listino a gradini non pubblico).
- Il TCO di SNP (250.000 €/TB l'anno, 50.000-375.000 € l'anno, a noi 12.500-93.750 €) resta solo come tetto del
  venditore: non vale per i clienti Runtime.
I prezzi di T1008 sono del 2021.
**(4) Difendibile?** No come software (c'è già lo strumento SAP + SNP); il valore vero è conoscenza dei processi SAP
e della conformità, che un fondatore solo senza esperti non ha.

**Prova che decide:** su HANA Express (gratis fino a 32 GB [fonte: T1008]) caricare un dataset, rendere "page
loadable" le tabelle fredde e misurare memoria e tempi. Gratis, ma non so se HANA Express gira su 16 GB di RAM
(non verificato). La prova non decide il mercato: decide solo se il risparmio tecnico c'è, e SAP dice già di sì.

**Esito: candidato debole.** Soldi veri e mercato validato, ma non è un'architettura alternativa, la leva è già
dentro HANA, e i concorrenti (SNP, partner SAP) hanno certificazioni e clienti.

---

## Idea T1-D — Redis/Valkey su flash invece che tutto in RAM

**Cosa vendiamo e a chi:** cache Redis/Valkey con i dati freddi su SSD, a chi ha grandi cache in RAM.

**5 caratteristiche:** collo di bottiglia **sì** (Redis stesso scrive che la DRAM dei server è raddoppiata a inizio
2026) [fonte: T1010]; architettura alternativa **sì** (RAM+SSD); vantaggio **sì** ("fino all'80% in meno per GB",
venditore) [fonte: T1010]; mercato **sì**; nuova economia **in parte**.

**Regola severa: NON passa.** Su AWS basta scegliere un nodo r6gd/r7gd/r8gd: lo spostamento su SSD si accende da
solo, oltre il 60% di risparmio a pieno uso, nessuna modifica al client (venditore) [fonte: T1028]. Redis Flex
fa lo stesso, con rapporto RAM/flash da 10% a 50% [fonte: T1010, T1014].

**(1)-(4)** Venduto da Redis e AWS [fonte: T1014, T1028]. Il segmento che resta è chi usa Redis/Valkey open source
sui propri server senza Redis Enterprise: non verificato (non ho letto pagine su Kvrocks, Dragonfly o Valkey per
questo). Calcolo non fatto perché l'idea cade prima, sulla regola severa, per chi è in cloud.

**Esito: scartato per chi è su AWS (prova: T1028); segmento "server propri" non verificato.**

---

## Idea T1-E — Ricerca vettoriale su disco/object storage invece che in RAM

**5 caratteristiche:** collo di bottiglia **sì** (1 miliardo di vettori a 768 dimensioni ≈ 2.861 GB) [fonte:
T1033]; architettura alternativa **sì**; vantaggio **sì**; mercato **sì**; nuova economia **sì**.

**Regola severa: NON passa.** OpenSearch ha `"mode": "on_disk"` (compressione 32 volte di default, poi rilettura
precisa da disco) [fonte: T1033]. Ed è già un'azienda: turbopuffer, database su S3, "costi 10 volte più bassi"
(venditore), oltre 500 clienti tra cui Cursor, Notion, Linear, Grammarly, meno di 20 persone [fonte: T1011].

**Esito: scartato.** È proprio un "OLIX del software", ma è già fatto e venduto (turbopuffer) e gratis come opzione
(OpenSearch). Calcolo non fatto.

---

## Idea T1-F — Kafka senza dischi e senza traffico tra zone (rete tra datacenter)

**5 caratteristiche:** è l'esempio più pulito di "architettura diversa": i dati vanno su object storage invece di
essere copiati tra broker in zone diverse, dischi opzionali, niente traffico tra zone per la replica [fonte: T1035].

**Regola severa e concorrenti:** KIP-1150 (Diskless Topics) accettato in Apache Kafka il 2/3/2026 (9 voti
vincolanti); Aiven ha il fork open source Inkless; esistono già WarpStream, Bufstream, Freight Clusters, Redpanda
Cloud Topics [fonte: T1035]. Diventa una funzione gratuita di Kafka.

**Esito: scartato** (già fatto da molti e in arrivo dentro Apache Kafka). Calcolo non fatto.

---

## Nota — Modelli MoE grandi con poche GPU e tanta DRAM (KTransformers)

Esperti "caldi" in GPU, "freddi" in CPU con istruzioni AMX [fonte: T1019]. È open source (Tsinghua + Approaching.AI)
e integrato in SGLang con opzioni da riga di comando (`--kt-num-gpu-experts` ecc.) [fonte: T1018, T1019]; richiede
500 GB+ di DDR5 per modelli tipo DeepSeek-V3 [fonte: T1019], cioè la DRAM che oggi è rincarata [fonte: T1032,
T1034]; throughput misurato 87,58 token/s in uscita su 8×L20 (prova con 1.000 richieste e `--max-running-requests 40`) [fonte: T1019]. **Scartato**
come prodotto per noi: configurazione di software gratuito e scambia una memoria scarsa (HBM) con un'altra che è
diventata scarsa (DRAM).

---

## Sintesi delle idee

| Idea | Regola severa | Esito |
|---|---|---|
| A. KV cache a livelli, cuneo agenti (base = registro B scheda 2) | parte base = configurazione (vLLM, Dynamo, LMCache, llm-d); cuneo: priorità per agente già in Dynamo + SGLang e TensorRT-LLM, TTL in programma (giro 2) | candidato debole (solo il cuneo), più debole dopo il giro 2 |
| B. GPU come cache dei modelli (vicina a registro B scheda 3) | vLLM sleep mode + llmux + Run:ai GPU Memory Swap + Model Streamer | candidato debole, più debole dopo revisione; circa zero con GPU proprie a domanda ferma |
| C. HANA: dati freddi fuori dalla RAM | archiviazione SAP + SNP (NSE: solo ricerca); licenza Runtime non a GB | candidato debole; per i clienti Runtime valore piccolo |
| D. Redis/Valkey su flash | su AWS basta il tipo di nodo | scartato (cloud); server propri non verificato |
| E. Vettori su disco/object storage | OpenSearch on_disk; turbopuffer | scartato |
| F. Kafka senza dischi | KIP-1150 accettato; molti concorrenti | scartato |
| (nota) MoE su CPU+GPU | opzioni di SGLang | scartato |

Nessun candidato forte in T1. Il motivo comune, con prove: in memoria e dati l'architettura alternativa è già
arrivata dentro il software gratuito (vLLM, Kafka, OpenSearch) o è venduta da chi ha raccolto molto (Tensormesh,
WEKA, turbopuffer, SNP). (giro 2) Tolto "la più vicina a OLIX resta A": non regge, perché anche il cuneo di A è in
gran parte configurazione gratuita di Nvidia (Dynamo, SGLang, TensorRT-LLM) e il secondo modo indipendente lo dà
vicino a zero contro un offload veloce. (giro 3) Precisato: "circa zero" vale **in tempo-GPU, con la ricarica
sovrapposta al calcolo o con GPU piena di KV e HBM da H100**; con ricarica che blocca, GPU non piena o B200 la
ritenzione toglie fino al 9-25% del tempo-GPU, e le ricerche nuove (RD002, RD003) trovano guadagni grandi sui tempi
quando la RAM dell'offload è piena. Il verdetto "debole" non cambia: il campo è affollato e vLLM ci lavora (RFC
#37003). Nessuna delle tre deboli è chiaramente sopra le altre: A, B, C hanno ognuna un
buco stretto (A: vLLM e il TTL non ancora in produzione; B: chi serve molti modelli senza Run:ai; C: clienti HANA
Enterprise). La prova di A (30-80 $ di GPU, con il quarto modo) resta la più economica da fare. Dopo i due giri di
revisione nessun verdetto è cambiato di categoria: A, B, C restano "deboli", tutte più deboli nei numeri (costo di
possesso, regola delle GPU proprie, RAM, licenza Runtime, prezzi a gradini). (giro 3) Dopo il terzo giro: con la regola
min(g, k) e crescita del 20%, A vale a noi 45-210 $ per GPU l'anno e B 2.212-4.358 $ per 10 modelli (prima 41-305 $ e
9.785-22.422 $: erano tetti).

## Cosa non ho potuto verificare

- I numeri dei venditori: 15× di LMCache, 1000× e 20× di WEKA, 70% di colpi in cache di Tensormesh, 80% di Redis
  Flex, 60% di AWS, 10× di turbopuffer, 250.000 €/TB e 25-30% di SNP.
- Se Continuum (ritenzione della KV durante gli strumenti) è già dentro vLLM o LMCache. (dopo revisione) Dai soli
  risultati di ricerca: il codice è un fork degli autori (`vllm-continuum`) e l'articolo è stato rinominato "CacheTTL";
  pagine non lette, quindi non verificato.
- Se il GPU Memory Swap di Run:ai è nella parte open source (T4004 non lo nomina).
- Se il codice di Aegaeon (Alibaba) è pubblico.
- Se SAP lascia ridurre i GB della licenza HANA Enterprise e incassare il risparmio sul supporto.
- I parametri delle due simulazioni in `T1_indipendente.awk` (turni, token, probabilità di buttare la KV, raffiche):
  tutte ipotesi. (giro 2) In `T1_ritenzione.awk` sono ipotesi la velocità di prefill (5.000-20.000 token/s per un 8B
  su H100), i token per turno e la HBM libera (60 GB); la velocità per utente viene da un altro modello [T4007].
- (giro 2) Se vLLM ha già la priorità nella ritenzione della KV (forum vLLM scaricato vuoto, T5001; solo ricerca dice
  "non ancora"). Perché il TTL sperimentale di Dynamo v1.0 non è nell'ultima versione (T5002 contro T5003).
- (giro 2) Il consumo vero di una H100 ferma o spenta nel server (uso solo il TDP della scheda, T5005) e il prezzo
  dell'energia fuori dagli USA. (giro 3) Per questo tutti i valori "energia" sono **tetti**.
- (giro 3) In T1-A: il rapporto vero tra HBM tenuta e tempo-GPU perso (phi) nel carico di un cliente (RD002 lo misura
  1,3-1,7 a GPU satura, su un 70B, non sul mio 8B); se Dynamo, LMCache e vLLM sovrappongono la ricarica dalla RAM al
  calcolo (decide tra 0% e 9-25%); i tempi di coda e la latenza (non contati); la HBM libera su B200 (180 GB è un dato
  di un listino [T2030]; 160 GB per la KV è una mia ipotesi).
- (giro 3) Il testo della RFC vLLM #37003 (GitHub bloccato, RG001) e lo stato di issue #47802 / PR #47837 (citati solo
  dalla risposta automatica del forum, RG002).
- (giro 3) "Chi cresce compra B200": nessuna fonte lo dice [deduzione]; con CoWoS "booked through 2027" [T2030] può
  ricomprare H100 (caso stampato in `T1_T2_regola_unica.out`). La crescita della domanda g = 20% è un'ipotesi.
- (giro 2) Il rapporto 4,2-6,3 di costo per token B200/H100 è misurato su un solo modello grande (T4007): per i
  modelli piccoli non verificato.
- Prezzi di WEKA, VAST, Tensormesh, SNP: non pubblici o pagine bloccate.
- Il funzionamento di NSE e il caso Denner: pagine SAP bloccate (T1007, T1021, T1024).
- Quante aziende hanno "un modello per GPU" con uso basso: nessun dato trovato; il 5% di Cast AI è una media di
  cluster cloud (T1030). Il sondaggio VentureBeat sulle GPU ferme è bloccato (T1005, T1029).
- Modal, Baseten, Kvrocks, Dragonfly: citati nelle ricerche, pagine non lette. (Run:ai ora letto: R2001, T4004.)
- Il numero di layer di Llama-3.1-8B (32) e "16 token per pagina" sono deduzioni dall'architettura nota, non da una
  pagina letta qui.
- Il prezzo della RAM (T4001) è un prezzo al dettaglio di un solo rivenditore americano; i grandi compratori pagano meno
  (non verificato quanto).
- Se HANA Express gira su una macchina da 16 GB.
- Il 70% dei chip di memoria ai centri dati AI (T1020) è riportato da un articolo per investitori, non dalla fonte
  primaria.
