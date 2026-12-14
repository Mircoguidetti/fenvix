# T1 — Memoria e dati: architetture "stile OLIX" (giro del 14/12/2026)

Ricercatore: istanza di Claude, tema T1. Metodo: `istruzioni-giro-olix.md` + `istruzioni-ricercatori.md`
(WebSearch per trovare, `prendi.py` per scaricare, lettura intera con `sed`/`awk` a blocchi, niente WebFetch).
Ruolo: prima avvocato del diavolo, poi difensore. Nessun commit, nessun contatto, nessuna spesa.

**Aggiornata il 14/12/2026 dopo la revisione esterna** (`revisione-T-giro1.md`; risposta punto per punto in
`risposta-revisione-T-giro1.md`). Le parti cambiate sono segnate "(dopo revisione)".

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

Fatti dalle pagine: [fonte: ID]. Numeri dei venditori: segnati "(venditore)". Mie deduzioni: [deduzione].
Calcoli: `docs/ricerca-idee/calcoli/T1_valore.py` (uscita `T1_valore.out`). (dopo revisione) `T1_valore.awk` era
solo lo stesso conto riscritto: lo tengo come controllo aritmetico delle righe "affitto", non come secondo modo. Il
**secondo modo indipendente** ora è `T1_indipendente.awk` (uscita `T1_indipendente.out`): simulazione di sessioni di
agenti (A) e simulazione minuto per minuto dei modelli accesi (B), invece delle formule.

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

**Difensore — cosa resta che non è una riga di configurazione:**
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

**(1) Chi lo vende già:** Tensormesh (LMCache): 4,5 M$ seed + 20 M$ (Nvidia, AMD, CoreWeave, Laude, Valley),
prodotto SaaS "Tensormesh Inference", clienti con colpi in cache oltre il 70% (venditore), nessun cliente nominato
[fonte: T1009]. WEKA Augmented Memory Grid: incluso in NeuralMesh, provato su Oracle OCI [fonte: T1004]. VAST:
35 GB/s verso una H100 con Dynamo [fonte: T1001]. Nvidia Dynamo KVBM: gratuito [fonte: T1001]. Prezzi: non trovati
(pagina prezzi WEKA non letta).
**(2) In casa?** Sì: "compagnia T" e "F" lo usano in produzione, banche e aziende di raccomandazione (nomi
nascosti) [fonte: T1003]; DeepSeek ha 3FS, ByteDance InfiniStore [fonte: T1003].
**(3) Chi paga e quanto** (`T1_valore.py`, A). Si conta: dollari di ore-GPU l'anno per una H100 se il riuso della
KV toglie una quota s del lavoro. (dopo revisione) Il cliente dichiarato ha **GPU proprie**: per lui conta il costo di
possesso, 1,17 $/h [fonte: T2021]; l'affitto 3,00-3,90 $/h [fonte: T1039] vale solo per chi affitta. Con s = 10-50%
[ipotesi]: GPU propria **1.025-5.125 $ per GPU l'anno, a noi (25%) 256-1.281 $**; in affitto 2.628-17.082 $, a noi
657-4.270 $.
Secondo modo indipendente (`T1_indipendente.awk`, A): invece di supporre s, la ricavo simulando sessioni di agenti
(10-30 turni, 2.000-5.000 token nuovi per turno, KV buttata durante lo strumento nel 30-80% dei casi, un token di
uscita costa 10-30 volte uno di ingresso: tutte ipotesi). Contro un motore **senza** offload s = 22-89%; contro un
motore con **offload in CPU già configurato** (il caso giusto per la regola severa: ricaricare costa il 20% del
ricalcolo, ipotesi) s = **5-61%**, a 1,17 $/h **548-6.207 $ per GPU l'anno**. I due modi danno lo stesso ordine di
grandezza: centinaia o poche migliaia di dollari a noi per GPU l'anno. Serve un cliente con decine di GPU.
Chi firma: il capo dell'infrastruttura di un piccolo cloud GPU o di un team che serve modelli propri.
**(4) Difendibile contro "lo rifaccio con Claude e open source"?** No per la parte base (è già open source e di
Nvidia). Forse sì per la misura neutrale "quanto mi fa risparmiare davvero", ma Tensormesh la regala nel prodotto.

**Prova che decide:** su una H100 affittata, un agente di programmazione aperto (es. SWE-Bench) servito con vLLM
in tre modi: senza offload, con offload in CPU configurato bene, con ritenzione durante gli strumenti (codice di
Continuum, oggi un fork degli autori, non vLLM: non verificato). Si misurano ore-GPU per compito. Costo stimato:
10-20 ore a 3-4 $/h = 30-80 $ [deduzione da T1039].
Non si fa sulla macchina Linux da 4 CPU e 16 GB: serve una GPU. Serve il sì di Mirko.

**Esito: candidato debole (solo il cuneo "agenti"; la base è B scheda 2 del registro, già debole).** La scarsità è
vera e il mercato è validato, ma la parte "architettura diversa" è già una configurazione gratuita (vLLM, Dynamo,
LMCache, llm-d) e il cuneo che resta (agenti) è studiato dallo stesso gruppo che ha la società con 24,5 M$. Con il
costo di possesso il valore per GPU scende di circa 2,6-3,3 volte. Non scartata: un cuneo resta finché la prova sopra
non dice quanto vale.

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
   [fonte: R2003].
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
nomina). È configurazione più progetti gratuiti.

**Difensore (cosa resta, dopo revisione):** llmux tiene **un solo modello attivo per volta** e ha una politica FIFO
[fonte: T1027]; le regressioni di vLLM sul sonno (v0.14+) vanno corrette con patch [fonte: T1027]. In Run:ai la scelta
di **dove mandare ogni richiesta** resta all'amministratore: "Using an application load balancer, the administrator
can control to which server each inference request is sent"; lo swap rallenta se più modelli lavorano insieme e
"it is important to evaluate whether memory swapping is suitable" [fonte: R2001]. Quindi un regolatore della flotta
esiste in parte (Run:ai fa lo swap, non la regola su quale modello mettere dove); Aegaeon fa anche la regola, ma è
interno ad Alibaba [fonte: R2003] (se il codice sia pubblico: non verificato). Il buco che resta è piccolo: chi serve
molti modelli, non usa Run:ai e non lo vuole installare.

**(1) Chi lo vende già:** Nvidia Run:ai (GPU Memory Swap) [fonte: R2001], venduto come prodotto con supporto e dal
13/10/2026 anche open source [fonte: T4004]; Aegaeon in casa Alibaba [fonte: R2003]. Modal, Baseten: non letti.
**(2) In casa?** Sì, con vLLM + llmux [fonte: T1026, T1027], o con Run:ai open source [fonte: T4004].
**(3) Chi paga e quanto** (`T1_valore.py`, B). Si conta: GPU liberate in un anno mettendo 10 modelli su meno GPU
con obiettivo di uso 60%, **meno la RAM in più** (dopo revisione). RAM: 160 GB per 10 modelli 8B in BF16 [deduzione]
a 47,9 $/GB (DDR5 64 GB a 3.066,99 $ [fonte: T4001]) = 7.667 $, cioè 2.556 $ l'anno in 3 anni [ipotesi].
Prezzo GPU: 1,17 $/h per chi ha GPU proprie [fonte: T2021], 3,00-3,90 $/h solo per chi affitta [fonte: T1039].
- Formula (Python): uso 5% → 10→1 GPU: GPU proprie **89.687 $ l'anno, a noi 22.422 $**; in affitto 233.964-304.920 $,
  a noi 58.491-76.230 $. Uso 20% → 10→4: proprie 58.939 $ (a noi 14.735 $). Uso 50% → 10→9: proprie 7.693 $ (a noi 1.923 $).
- Secondo modo indipendente (`T1_indipendente.awk`, B): simulazione minuto per minuto per 30 giorni, modelli accesi a
  raffiche (media 10 minuti, ipotesi), GPU che bastano nel 99% dei minuti. Uso 5% → servono **3** GPU, non 1: GPU
  proprie 69.189 $ (a noi 17.297 $); uso 20% → 5 GPU, non 4: 48.690 $ (a noi 12.173 $); uso 50% → 9 GPU, uguale.
  La formula sopravvalutava i casi a uso basso perché ignorava le raffiche contemporanee.
Il valore dipende tutto dall'uso reale per modello, che non conosco (il 5% di Cast AI [T1030] è una media di cluster,
non per modello).
**(4) Difendibile?** Debole: un cliente con un ingegnere rifà llmux + un po' di regole.

**Prova che decide:** 4-10 modelli piccoli su 1-2 GPU affittate, traffico sintetico con picchi; misurare latenza in
più e GPU risparmiate rispetto a "un modello per GPU". Costo 20-60 $ di GPU [deduzione da T1039]. Non si fa senza GPU.

**Esito: candidato debole, più debole di prima (dopo revisione).** Il problema ora è provato (Aegaeon: oltre il 90%
dei modelli usati poco, R2003), ma la soluzione è un'impostazione di Run:ai (R2001), che Nvidia ha reso open source
(T4004), oltre a vLLM sleep mode e llmux. Resta solo chi serve molti modelli senza Run:ai, e il valore con GPU proprie
è circa 2,6-3,3 volte più basso di quanto scritto prima. Nessuna prova che qualcuno paghi un terzo.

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
| A. KV cache a livelli, cuneo agenti (base = registro B scheda 2) | parte base = configurazione (vLLM, Dynamo, LMCache, llm-d) | candidato debole (solo il cuneo) |
| B. GPU come cache dei modelli (vicina a registro B scheda 3) | vLLM sleep mode + llmux + Run:ai GPU Memory Swap | candidato debole, più debole dopo revisione |
| C. HANA: dati freddi fuori dalla RAM | archiviazione SAP + SNP (NSE: solo ricerca); licenza Runtime non a GB | candidato debole; per i clienti Runtime valore piccolo |
| D. Redis/Valkey su flash | su AWS basta il tipo di nodo | scartato (cloud); server propri non verificato |
| E. Vettori su disco/object storage | OpenSearch on_disk; turbopuffer | scartato |
| F. Kafka senza dischi | KIP-1150 accettato; molti concorrenti | scartato |
| (nota) MoE su CPU+GPU | opzioni di SGLang | scartato |

Nessun candidato forte in T1. Il motivo comune, con prove: in memoria e dati l'architettura alternativa è già
arrivata dentro il software gratuito (vLLM, Kafka, OpenSearch) o è venduta da chi ha raccolto molto (Tensormesh,
WEKA, turbopuffer, SNP). La più vicina a OLIX resta A (il cuneo "agenti"); la prova sopra (30-80 $ di GPU) dice se
vale qualcosa. Dopo la revisione nessun verdetto è cambiato di categoria: A, B, C restano "deboli", B e C più deboli
nei numeri (costo di possesso delle GPU, RAM, licenza Runtime).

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
  tutte ipotesi.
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
