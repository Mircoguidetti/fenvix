# Q4 - Capo linea software per l'inferenza su GPU diverse (giro Q, 14/12/2026)

Ricercatore: prefisso Q4. Istruzioni seguite: `istruzioni-ricercatori.md` e `istruzioni-giro-Q.md`.
Idea da OLIX [fonte: Q0001]: ogni fase della produzione di un token sulla macchina adatta, con un "line manager".
Qui la versione solo software: il capo linea divide il lavoro tra le GPU che il cliente ha già (o noleggia).
Niente commit, nessun contatto, nessuna spesa. AWS **non toccato**: solo prezzi pubblici letti.

## Pagine

- **Lette per intero (32):** Q4001 (Helix, articolo intero), Q4002 (Vidur, README), Q4003 (Vidur, articolo intero;
  saltate solo le righe fatte di un solo segno di punteggiatura), Q4004 (Splitwise, articolo intero; dei riferimenti
  bibliografici letti i numeri 1-44 e l'appendice), Q4005 (DistServe, pagina del riassunto), Q4006 (Mélange, pagina
  del riassunto), Q4009 (P/D su GPU di fornitori diversi, riassunto), Q4010 (PDD, riassunto), Q4011 (Dynamo, guida
  del Planner), Q4012 (Dynamo, README), Q4013 (llm-d, README), Q4014 (Dynamo, guida del Global Planner), Q4015
  (DigitalOcean, Kimi K3), Q4016 (a16z su Gimlet), Q4017 (SiliconANGLE, Gimlet 300 M$), Q4018 (Inferact), Q4019
  (RadixArk), Q4020 (Futurum, modelli aperti), Q4021 (Techstrong/ETR, modelli aperti), Q4022 (AWS G6e), Q4023 (AWS P5),
  Q4024 (AWS G5), Q4025 (AWS G6), Q4027 (vLLM, prefill separato), Q4028 (AWS + llm-d, P/D), Q4029 (Callosum), Q4030
  (OpenRelay), Q4031 (TechCrunch, Gimlet), Q4032 (Mooncake, riassunto), Q4033 (P/D su acceleratori nuovi, riassunto),
  Q4034 (HAWK, riassunto), Q4035 (SplitwiseSim, README).
  Nelle pagine AWS (Q4023-Q4025) e nelle pagine di arXiv ho saltato il menu del sito, identico a quello già letto in
  Q4022 e Q4005.
- **File di dati (non "letto", estratto con programma):** Q4026, listino prezzi AWS EC2 On-Demand, Linux, US East
  (N. Virginia), pubblicato 2026-12-11T17:48:25Z (campo `hawkFilePublicationDate`). `prendi.py` salvava il file
  compresso (gzip) illeggibile: l'ho riscaricato con `curl --compressed` e salvato con la stessa testata.
- **Bloccate o vuote (2):** Q4007 (Dynamo, vecchio indirizzo del Planner: "Page Not Found"; sostituita da Q4011),
  Q4008 (Intel, llm-d con prefill su NVIDIA e decode su Gaudi 3: pagina di login, testo vuoto).
- **Calcoli:** `calcoli/Q4_costo_prova.py` (uscita `Q4_costo_prova.out`) e `calcoli/Q4_costo_prova.awk` (uscita
  `Q4_costo_prova_awk.out`). Stessi totali con i due metodi (vedi sezione "Prima prova").

## Prima di cercare: cosa c'era già

**L'idea è già nei nostri file:** `temi/T2-olix-calcolo-energia.md`, **idea T2-A** "inferenza su parco misto (prefill
e decode su GPU diverse, anche di fornitori diversi)", esito "candidato debole (più debole dopo revisione)", passata da
tre giri di revisione. Lì ci sono già Gimlet (392 M$), Spheron (ricetta Dynamo con prefill H100 e decode L40S),
Red Hat OpenShift ("P/D Disaggregation: Not supported" con acceleratori misti) e la regola "sul parco già pagato il
valore è solo la capacità nuova evitata" [T2001, T2004, T2029, T4007: lette da T2, non rilette da me].

Quindi qui **non ripropongo T2-A**. Aggiungo solo quello che il giro Q chiede in più e che T2 non aveva:
(a) i concorrenti e gli strumenti che T2 non aveva letto (Splitwise, Helix, Vidur, Mélange, Dynamo Planner e Global
Planner, llm-d 1.0, Inferact, RadixArk, Callosum, OpenRelay); (b) il criterio "5-6 mesi anche con Claude";
(c) la prima prova gratis con un simulatore e il costo di una prova su AWS. Il verdetto finale tiene conto di T2-A.

---

## Fatti trovati (servono a tutte e due le schede)

### 1. Chi lo fa già e quanto bene

**Ricerca (gratuita, codice aperto):**
- **Splitwise** (Microsoft, ISCA 2024): prefill e decode su macchine diverse; tracce vere di Azure. Con prefill su
  H100 e decode su A100 ("Splitwise-HA"): "1.18× more throughput at 10% lower cost and the same power" rispetto a un
  parco di sole A100. Con sole A100 divise in due gruppi ("Splitwise-AA"): "the same throughput as Baseline-H100 at
  25% lower cost". Nella tabella IV la A100 ha "better or equal inference cost and energy" della H100 su Llama-70B
  [fonte: Q4004]. Limiti scritti dagli autori: tra H100 e A100 la rete InfiniBand "is not readily available";
  "fragmenting a data center with different types of GPUs ... may bring its own challenges"; se cambia il traffico,
  le configurazioni miste perdono il 7% di portata [fonte: Q4004]. Codice: modifica di vLLM e simulatore SplitwiseSim
  (licenza MIT) [fonte: Q4004, Q4035].
- **DistServe** (OSDI 2024): prefill e decode su GPU diverse ma dello stesso tipo; "7.4x more requests or 12.6x
  tighter SLO" [fonte: Q4005].
- **Helix** (CMU, ASPLOS 2025): un modello diviso a strati su GPU di 7 tipi (A100, V100, L4, T4...), piazzamento
  scelto con un programma di ottimizzazione (MILP, Gurobi). "Up to 3.3×" di portata rispetto ad altri sistemi
  [fonte: Q4001]. Ma su LLaMA 30B, dove ogni tipo di GPU regge una copia intera, contro "una copia per tipo di GPU"
  solo +4% / +14%; su LLaMA 70B, dove nessun tipo da solo basta, 1,86 / 1,69 volte, con latenza media più alta
  [fonte: Q4001]. Gli autori scrivono che nessun sistema per GPU miste era usabile come confronto [fonte: Q4001].
  Per cluster sopra i 40 nodi il calcolo "may still take hours"; per cluster grandi serve una licenza Gurobi a
  pagamento [fonte: Q4001].
- **Mélange** (Berkeley): non divide le fasi, sceglie il miscuglio di tipi di GPU per richieste di dimensioni
  diverse: costo -77% (conversazione), -33% (documenti), -51% (misto) rispetto a un solo tipo di GPU [fonte: Q4006].
- **Mooncake** (Moonshot, Kimi): cluster separati per prefill e decode, in produzione: "75% more requests" con
  traffico vero [fonte: Q4032].
- **PDD** (7/2026): prefill su H100 e decode su H200 in due data center: rapporto beneficio/costo "up to 37.5%
  higher" [fonte: Q4010]. **HAWK** (10/2026): prefill su GPU, decode su NPU; prestazioni entro il 7,88% del sistema
  solo GPU, "1.72× higher cost efficiency" [fonte: Q4034]. Una ricerca su GPU di fornitori diversi deve costruire un
  "heterogeneous compatible transmission module" [fonte: Q4009]. Su acceleratori nuovi i guadagni del P/D misto
  dipendono da "workload and network conditions" [fonte: Q4033].

**Software gratuito usato in produzione:**
- **NVIDIA Dynamo** (Apache 2.0): separa prefill e decode "into independently scalable GPU pools ... each phase runs on
  hardware tuned for its workload"; Planner che dimensiona i gruppi per rispettare TTFT/ITL; simulatore AISimulate
  [fonte: Q4012]. Nel Planner ogni ruolo (prefill, decode) ha il proprio campo `system` (es. `h200_sxm`) [fonte:
  Q4011] [deduzione: si può descrivere hardware diverso per i due ruoli; non ho visto un esempio con tipi diversi].
  Il Global Planner gestisce più gruppi dietro un solo indirizzo, ma "assembled manually today" e il budget è in
  **numero di GPU** (`max_total_gpus`), non in dollari né per tipo [fonte: Q4014]. **Dynamo porta con sé "agent
  skills" per Claude Code, Codex e Cursor** per installare, provare e ottimizzare [fonte: Q4012].
- **llm-d** (CNCF, fondato da Red Hat, Google Cloud, IBM Research, CoreWeave, NVIDIA; versione 1.0 a ottobre 2026):
  P/D separati, "validated in production across NVIDIA, AMD, and Intel GPUs and Google TPUs" [fonte: Q4013].
  DigitalOcean lo usa "because it includes native support for GPU type heterogeneity" per servire Kimi K3 su AMD e
  NVIDIA [fonte: Q4015]; nel testo però l'unità è un server intero da 8 GPU di un solo tipo [deduzione: eterogeneo
  tra copie del modello, non prefill su un tipo e decode sull'altro]. AWS: P/D con llm-d "+70%" token/s su B200, e
  "you can also place these two phases on different types of hardware", ma "it is not for all workloads" [fonte:
  Q4028].
- **vLLM**: il prefill separato è ancora "experimental" e la pagina scrive "Disaggregated prefill DOES NOT improve
  throughput"; per la produzione si appoggia a connettori di terzi (NIXL, Mooncake...) [fonte: Q4027].

**Chi lo vende (soldi raccolti):**
- **Gimlet Labs**: 392 M$ in tutto, Serie B 300 M$ a 3 mld $ (a16z, 9/2026) [fonte: Q4017]; divide prefill e decode,
  o il modello per strati od operazioni, su chip diversi; clienti un laboratorio "frontier" e un hyperscaler [fonte:
  Q4016]; "billions of dollars' worth of customer orders" (numero del venditore) [fonte: Q4017]; a marzo 30
  dipendenti, ricavi "eight figures" al lancio, "isn't for the rank-and-file AI app developer" [fonte: Q4031].
  Prezzi: non pubblicati (non trovati).
- **Callosum** (Londra): 10,25 M$ (2/2026), orchestra il lavoro su NVIDIA, AMD, Trainium, Cerebras, SambaNova;
  dichiara costo 4 volte più basso (numero del venditore) [fonte: Q4029].
- **OpenRelay** (YC estate 2026): 10 M$ seed; mette ogni lavoro "onto the cheapest accelerator that meets latency
  and throughput targets"; dichiara "up to 20%" di costo in meno (numero del venditore) [fonte: Q4030].
- **Inferact** (vLLM): 150 M$ a 800 M$; vLLM su "more types of data center hardware" [fonte: Q4018]. **RadixArk**
  (SGLang): 100 M$ a 400 M$, con NVIDIA e AMD; SGLang "can spread the calculations ... across chips with different
  architectures" [fonte: Q4019].

### 2. I clienti se lo fanno in casa?

Sì, chi ha una squadra: DigitalOcean ha costruito il suo stack su llm-d; IBM Research, Mistral, Google li usano in
produzione [fonte: Q4013, Q4015]. Dynamo dà ricette pronte e il "zero-config deploy" (modello + SLA in un file)
[fonte: Q4012]. **Quanto è difficile:** per GPU NVIDIA di generazioni diverse è soprattutto configurazione (vedi anche
T2-A); il difficile è altrove: la cache KV tra macchine diverse (formati e reti diverse [fonte: Q4034, Q4009]),
e la correttezza del modello servito: DigitalOcean ha avuto 30 errori nella verifica di Moonshot, 26 da una sola
funzione mancante [fonte: Q4015].

### 3. Chi paga e quanto spende (solo modelli aperti su GPU proprie o noleggiate)

**Cosa vendiamo e a chi (una riga):** software che divide prefill e decode tra GPU di tipi diversi, a chi fa girare
modelli aperti su GPU proprie o noleggiate, pagato con una percentuale del costo per token risparmiato.

- Il 42% di 200 aziende (soprattutto USA) ha modelli aperti in produzione; portano il 34% dei loro token; dove li
  ospitano: cloud gestito da loro 46%, in casa 42% (risposte multiple) [fonte: Q4020, Q4021].
- **Spesa totale in dollari: non trovata.** I modelli aperti sono il 5% della spesa AI misurata, ma "self-hosted
  models generate no vendor bill" [fonte: Q4020]: la spesa finisce in server e GPU, e non ho un numero.
- Segnali utili: i costi dell'ospitarli da sé bloccano il 50% dei piloti; il 52% di chi non li usa dice di non
  avere le competenze; i progetti fatti in casa hanno ritorno stabile solo nel 10% dei casi [fonte: Q4020]. Il 57%
  dei piloti sposterebbe un lavoro per un risparmio del 25% o meno [fonte: Q4021].
- **Risparmio nei risultati pubblicati, solo GPU con GPU:** 10% di costo (H100 + A100) e 25% (A100 al posto di H100),
  Splitwise [fonte: Q4004]; 0% di portata secondo vLLM [fonte: Q4027]; fino a 37,5% di rapporto beneficio/costo con
  H100 + H200 [fonte: Q4010]. Con NPU: 1,72 volte l'efficienza di costo [fonte: Q4034]. Numeri dei venditori:
  Gimlet 3-10 volte [fonte: Q4031], Callosum 4 volte [fonte: Q4029], OpenRelay fino al 20% [fonte: Q4030].
- **Valore per cliente** (`Q4_costo_prova.py`, rifatto in `.awk`; prezzo H100 AWS on-demand 6,88 $/GPU-ora
  [fonte: Q4026], 24 ore su 24, quota nostra 25% come in T1/T2):

| Parco H100 noleggiato | Spesa annua | Risparmio 10% (Splitwise-HA) | 25% (Splitwise-AA) | A noi (25% del risparmio) |
|---|---|---|---|---|
| 16 GPU | 0,96 M$ | 96 k$ | 241 k$ | 24-60 k$ |
| 64 GPU | 3,86 M$ | 386 k$ | 964 k$ | 96-241 k$ |
| 256 GPU | 15,4 M$ | 1.543 k$ | 3.857 k$ | 386-964 k$ |

  Il prezzo on-demand AWS è un **tetto**: chi prenota o usa un neocloud paga meno (non verificato in questo giro).
  Sul parco **già comprato** vale la regola di T2-A: a domanda ferma il risparmio è quasi zero (solo energia delle GPU
  spente), e chi cresce compra hardware nuovo, che per token costa 4,2-6,3 volte meno dell'H100 [T4007, letto da T2].

---

## Scheda Q4-A: capo linea P/D su GPU di tipi diversi (versione giro Q di T2-A)

**Cosa vendiamo e a chi:** programma che decide e gestisce quale GPU fa il prefill e quale il decode (e, più avanti,
attenzione e strati MoE), sopra vLLM/SGLang/Dynamo, per chi serve modelli aperti su un parco misto proprio o
noleggiato; pilot a prezzo fisso, poi % del costo per token risparmiato.

**(1) Chi lo vende già e quanto bene:** vedi "Fatti 1". In breve: la base gratuita (Dynamo, llm-d, vLLM, SGLang)
copre già P/D separati e gruppi su hardware diverso [fonte: Q4012, Q4013, Q4028]; la parte difficile (fornitori
diversi, strati su chip diversi) è venduta da Gimlet con 392 M$ ai clienti più grandi [fonte: Q4016, Q4017, Q4031];
più piccoli Callosum e OpenRelay (10 M$ ciascuno) [fonte: Q4029, Q4030].

**(2) Se lo fanno in casa:** sì, chi ha ingegneri (Fatti 2). Dynamo arriva perfino con le istruzioni per Claude Code
[fonte: Q4012].

**(3) Chi paga e quanto:** firma il responsabile della piattaforma AI o chi paga le GPU. Tabella sopra: 24-964 k$
l'anno a noi per 16-256 H100 noleggiate, **se** il risparmio è 10-25% e il cliente noleggia a prezzo pieno.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Per GPU NVIDIA di generazioni diverse: **poco**. Un
cliente con Claude Code e le skill di Dynamo fa un gruppo prefill H100 e un gruppo decode L40S in poche settimane
[fonte: Q4012, Q4014; T2004 letto da T2]. Non si copia in fretta solo: i dati di prestazione misurati su ogni tipo di
GPU, la verifica di correttezza tra hardware diversi, la misura del risparmio accettata dal cliente.

**(5) Perché 5-6 mesi anche con Claude** (motivi concreti, non "tanto codice"):
- **Modelli di prestazione da calibrare su hardware vero.** Vidur ha profili solo per A100, H100 e A40 [fonte: Q4002];
  la configurazione migliore cambia con il traffico e sbagliarla costa fino a 2 volte; persino il tipo di GPU migliore
  cambia (H100 per chat, A100 per testi lunghi in uscita) [fonte: Q4003]. Ogni coppia (tipo di GPU, modello, versione
  del motore) va misurata: servono ore di GPU, non righe di codice.
- **Correttezza difficile da dimostrare.** La cache KV passa tra macchine con formati e reti diversi [fonte: Q4034,
  Q4009]; vLLM ha aggiunto i checksum dei blocchi KV proprio per questo [fonte: Q4027]; un errore di servizio
  peggiora le risposte senza dare errori (caso DigitalOcean/Kimi K3 [fonte: Q4015]).
- **Coda lunga di casi:** rete senza RDMA (p5.4xlarge: "GPUDirect RDMA is not supported" [fonte: Q4023];
  g6e.xlarge "Up to 20" Gbit/s [fonte: Q4022]): con un modello da 8B spostare la cache di un prompt da 4.000 token
  richiede circa 210 ms a 20 Gbit/s, 840 ms a 16.000 token [calcolo in `Q4_costo_prova.py`; architettura del modello
  non verificata in questo giro]. Quindi bisogna decidere richiesta per richiesta se dividere o no.
- **Perché un cliente non lo rifà in 2-3 settimane:** la configurazione sì, la rifà; non rifà in 2-3 settimane la
  calibrazione su più tipi di GPU (servono le GPU) né mesi di prove di correttezza. **Ma** questo vale anche contro
  di noi: Gimlet ha già soldi e clienti per farlo, e NVIDIA sta mettendo il simulatore e il "retune" nel Planner
  gratuito [fonte: Q4011, Q4012].

**(6) Prima prova gratis:** vedi sezione "Prima prova" sotto (SplitwiseSim su CPU, 1-2 giorni).

**Il modo diverso (stile Olix):** non vendere "P/D eterogeneo" (lo regalano NVIDIA e llm-d), ma vendere a chi
**noleggia** GPU per modelli aperti un **piano dei costi** misurato: quale miscuglio di tipi di GPU noleggiare per il
decode (su AWS una L40S costa 3,7 volte meno l'ora di una H100, una A10G 6,8 volte [calcolo da Q4026]) e la messa in
opera con Dynamo/llm-d, pagato sul risparmio verificato. Funzionerebbe solo se la prova mostra che il decode su GPU
economiche abbassa davvero il costo per token rispettando i tempi.

**Esito: candidato debole.** Motivi: (a) è già T2-A, giudicata debole dopo tre revisioni; (b) la parte base è
configurazione gratuita, con istruzioni pronte per Claude Code [fonte: Q4012]; (c) la parte difficile è di Gimlet
(392 M$) e la seguono Callosum e OpenRelay [fonte: Q4017, Q4029, Q4030]; (d) i risparmi pubblicati GPU-con-GPU sono
moderati (10-25% [fonte: Q4004]; nessun guadagno di portata per vLLM [fonte: Q4027]). Non lo scarto: non ho prove
che la fascia media che noleggia GPU non paghi un piano dei costi verificato, e i segnali dicono che i costi
dell'ospitare da sé bloccano metà dei piloti [fonte: Q4020].
**Cosa lo renderebbe forte:** la simulazione gratuita (sotto) con almeno il 15% di costo per token in meno, ai
prezzi AWS, rispettando TTFT/ITL; poi la prova AWS che lo conferma.

---

## Scheda Q4-B: pianificatore del parco misto (solo calcolo, senza gestire il traffico)

**Cosa vendiamo e a chi:** un programma che, dato il traffico di un cliente, dice quante GPU di ogni tipo noleggiare
per prefill e decode al costo minimo rispettando i tempi; pagato sul risparmio della bolletta GPU.

**(1) Chi lo fa già:** Vidur-Search, gratuito (MIT): trova la configurazione migliore "in one hour on a CPU machine"
invece di 42.000 ore-GPU [fonte: Q4003]; Mélange (Berkeley) per il miscuglio di tipi [fonte: Q4006]; Dynamo DGDR +
AISimulate ("rapid" circa 30 secondi di simulazione) [fonte: Q4011, Q4012]; OpenRelay lo fa in automatico sul suo
servizio [fonte: Q4030].
**(2) In casa:** sì, con questi strumenti gratuiti. **(3) Chi paga:** come Q4-A, ma una tantum: valore più basso.
**(4)-(5) Difendibile / 5-6 mesi:** solo i dati di calibrazione per tipo di GPU, che però NVIDIA e Microsoft
pubblicano gratis per i tipi principali [fonte: Q4002, Q4011]. **(6) Prova:** la stessa di Q4-A.
**Il modo diverso:** nessuno chiaro rispetto a strumenti gratuiti di NVIDIA e Microsoft.
**Esito: candidato debole** (più debole di Q4-A): strumenti gratuiti dei due giganti già lo fanno; resta solo come
primo passo commerciale di Q4-A, non come prodotto.

---

## Prima prova (non eseguita: serve il sì di Mirko per ogni passo)

### Passo 1, gratis, su un computer senza GPU (1-2 giorni)
- **SplitwiseSim** (Microsoft, MIT): simulatore a eventi, gira su CPU, ha già i dati misurati di DGX-A100 e DGX-H100 e
  lo script `run_splitwise_ha_example.sh` (prefill H100, decode A100); usa le tracce vere di Azure [fonte: Q4035,
  Q4004]. È lo strumento giusto per la domanda "quanto si risparmia dividendo su GPU diverse".
- **Vidur** (Microsoft, MIT) esiste ed è serio (errore sotto il 9%), ma simula una replica alla volta con i suoi
  scheduler (vLLM, Orca, Sarathi...) e profili per A100, H100, A40; il P/D separato non compare tra le funzioni del
  README né dell'articolo, dove Splitwise e DistServe sono solo citati [fonte: Q4002, Q4003] [deduzione: serve per la
  base omogenea, non per il misto]. Il ramo "canary" aggiunge altre politiche di instradamento (non letto).
- Cosa misurare: costo per milione di token, con TTFT e TBT entro soglia, per (tutto H100), (tutto A100), (prefill
  H100 + decode A100), con i prezzi AWS al posto di quelli del 2023 nel simulatore. Soglia: almeno il 15% in meno.
- Limite: i dati di SplitwiseSim sono del 2023 (A100/H100, BLOOM-176B e Llama-70B) [fonte: Q4004]; L40S e A10G non ci
  sono, vanno aggiunti con misure vere [fonte: Q4035].

### Passo 2, su AWS (solo dopo il sì; NON sui server di Mirko; prezzi on-demand US East, Linux [fonte: Q4026])

Istanze (GPU per istanza dalle pagine AWS [fonte: Q4022-Q4025]):

| Istanza | GPU | $/ora | Ruolo nella prova |
|---|---|---|---|
| p5.4xlarge | 1 H100 80 GB (100 Gbit/s EFA, senza GPUDirect RDMA) | 6,88 | prefill, base H100 |
| g6e.xlarge | 1 L40S 48 GB (fino a 20 Gbit/s) | 1,861 | decode economico |
| g5.xlarge | 1 A10G 24 GB | 1,006 | decode ancora più economico |
| g6.xlarge | 1 L4 24 GB | 0,8048 | (riserva) |
| p5.48xlarge | 8 H100 | 55,04 | prova 2 (modello 70B) |
| g6e.12xlarge | 4 L40S | 10,49264 | prova 2, decode |
| p4d.24xlarge | 8 A100 40 GB | 21,957642 | non usata: AWS non ha A100 singole nel listino letto |

Controllo: p5.48xlarge / 8 = 6,88 $ = p5.4xlarge, stesso prezzo per GPU [calcolo].

**Prova 1** (modello classe 8B, una GPU per istanza; ore = pianificazione, IPOTESI):
messa a punto 1 H100 + 1 L40S, 8 h = 69,93 $; base 2 × H100, 4 h = 55,04 $; base 2 × L40S, 4 h = 14,89 $;
misto H100 + 2 L40S, 4 h = 42,41 $; misto H100 + 2 A10G, 4 h = 35,57 $.
**Totale 217,83 $; con il 50% in più per ripetizioni 326,75 $.**
**Prova 2 facoltativa** (classe 70B): misto 8 H100 + 4 L40S, 4 h = 262,13 $; base 8 H100, 4 h = 220,16 $; totale
482,29 $, con margine 723,44 $. **Tutte e due con margine: 1.050,18 $.**
Python (ore × prezzo per fase) e awk (somma ora per ora istanza per istanza) danno gli stessi numeri
[`Q4_costo_prova.out`, `Q4_costo_prova_awk.out`]. Non contati: dischi, traffico, tasse.

---

## Classifica dei candidati

1. **Q4-A capo linea P/D su GPU diverse: candidato debole.** Mercato vero (Gimlet 392 M$), ma è già T2-A; la base è
   gratuita e pronta per Claude Code; i risparmi GPU-con-GPU pubblicati sono 10-25%.
2. **Q4-B pianificatore del parco misto: candidato debole (più debole).** Vidur-Search, Mélange e Dynamo AISimulate
   fanno già il calcolo gratis.

## Cosa non ho potuto verificare

- La **spesa totale** in dollari per l'inferenza di modelli aperti su GPU proprie o noleggiate: nessuna fonte letta
  la dà; Futurum spiega che non appare nelle bollette AI [fonte: Q4020].
- Se Dynamo o llm-d **in produzione** fanno prefill su un tipo di GPU e decode su un altro tipo (non solo copie
  intere su tipi diversi): non ho visto un esempio scritto; Q4008 (Intel, prefill NVIDIA + decode Gaudi) era bloccata.
  T2 aveva fonti in contraddizione (Spheron sì, Red Hat "not supported").
- Se NIXL trasferisce la cache KV su TCP tra p5.4xlarge e g6e.xlarge (niente RDMA) a velocità utile: non verificato.
- L'architettura del modello 8B usata nel calcolo della cache KV (32 strati, 8 teste KV, dimensione 128): non letta
  in questo giro.
- Se un account AWS nuovo ha quote per istanze P5 o serve una prenotazione (Capacity Blocks): non verificato.
- Prezzi prenotati, spot o dei neocloud: non letti in questo giro; la tabella del valore usa il prezzo pieno AWS.
- Numeri dei venditori non verificabili: Gimlet (3-10 volte, "billions" di ordini), Callosum (4 volte), OpenRelay
  (20%), DigitalOcean (prestazioni "internal testing").
- Prezzi e clienti medi di Gimlet, Callosum, OpenRelay: non pubblicati.
- Se Vidur nel ramo "canary" simula il P/D separato: non letto.
