# Revisione esterna delle schede T1, T2, T3 - giro 2 (14/12/2026)

Revisore: istanza di Claude nuova, esterna alle schede. Ruolo: trovare errori, non confermare.
Niente modifiche alle schede, niente commit. Fonti nuove scaricate con `prendi.py`: R7001 (Nvidia Dynamo,
"Full-Stack Optimizations for Agentic Inference", marzo 2026), R7002 (Dynamo v1.0.0, guida "agents"). Lette per
intero (righe sopra 30 caratteri per R7001; grep mirato per R7002).

## In breve

- **Controlli fatti: 73 su fonti (file e riga) + 11 calcoli rilanciati.**
- Rilievi: **0 critici, 1 alto, 4 medi, 14 bassi.**
- **Verdetto finale: NON PULITO** (1 alto, 4 medi).
- Le correzioni del giro 1 sono fatte quasi tutte e bene. Le quattro parti respinte (A2, A3, M4, M7) **reggono** con
  le prove indicate. Il respingimento del basso "T3 idee 4 e 5 senza calcolo" regge solo per l'idea 4.
- La conclusione "nessun candidato forte" regge. Nessun verdetto cambia categoria; il fatto nuovo più importante
  (Dynamo "agent hints", rilievo A1) indebolisce l'unico cuneo di T1-A, che la sintesi T1 chiama "la più vicina a OLIX".
- Nota sul compito: l'elenco dei deboli dato al revisore contiene "T3-3". Nella scheda T3 l'idea 3 (Oracle Java) è
  **scartata come OLIX** (T3:293) e l'idea **4** è debole (T3:332). Manca anche T2-B2 (debole, T2:253). Errore del
  riassunto, non della scheda.

---

## 1. Calcoli rilanciati (`python3 -I`, `mawk 1.3.4`)

Uscite rifatte in scratchpad e confrontate con `diff`: **tutte identiche** ai file salvati.
`T1_valore.py`, `T1_valore.awk`, `T1_indipendente.awk`, `T2_calcoli.py`, `T2_calcoli.awk`, `T3_oracle_java.py`,
`T3_oracle_java.awk`, `T3_snowflake_bi.py`, `T3_snowflake_bi.awk`, `T3_snowflake_configurato.py`,
`T3_snowflake_configurato.awk`.

Numeri delle schede contro le uscite (tutti OK): T1:121-122, 125-127, 199-203, 253-256; T2:42, 135-137, 141-144,
231-236, 316-317; T3:157-164, 285-286. Unica differenza di testo: B8 (T1:215).

**I secondi modi sono davvero indipendenti?**
| Calcolo | Dichiarato | Giudizio del revisore |
|---|---|---|
| `T1_indipendente.awk` A (sessioni di agenti) | indipendente | metodo diverso, ma **non modella il costo della ritenzione** (HBM occupata durante la pausa), che è proprio il compromesso di Continuum: dà un tetto, non una stima (M4) |
| `T1_indipendente.awk` B (minuto per minuto) | indipendente | sì: modello diverso (concorrenza a raffiche) e ha corretto la formula (1→3 GPU) |
| `T1_valore.awk` | controllo aritmetico | ok, ma riga 1 dice ancora "secondo metodo indipendente" e le righe B non controllano più il Python (B7) |
| `T2_calcoli.awk` "parco già pagato" | metodo diverso | **stesso modello** (capacità ×(1+k), domanda +g, prezzo H100) integrato mese per mese: controlla la formula, non gli ingressi né il modello (M4) |
| `T2_calcoli.awk` idea B (Accenture) | fonte diversa | sì (T2035 contro T2036) |
| `T2_calcoli.awk` idea C | stessa formula | dichiarato, ok |
| `T3_snowflake_configurato.awk` | simulazione | stesse regole di fatturazione, calcolo diverso; ha trovato un errore vero: accettabile |
| `T3_oracle_java.awk` | controllo | ok; nota: scritto alle 02:02, dopo il suo `.out` (01:40), quindi ricostruito per riprodurre l'uscita (B11) |

---

## 2. Le correzioni del giro 1: fatte? Le prove reggono?

| Rilievo giro 1 | Esito autore | Controllo del revisore |
|---|---|---|
| A1 T1-A già nel registro | accettato | **Fatto.** T1:55-60. Registro `B-gpu-inferenza.md` righe 106-133 verificate (scheda 2, "candidato debole") |
| A2 T1-B Run:ai | in parte | **Regge.** T4004:22 (13/10/2026), :37 "full platform", :83 "No paid NVIDIA Run:ai subscription". R2001:117 "Using an application load balancer, the administrator can control...". La parte respinta è provata. Nota: T4004:83 chiede anche l'accettazione della licenza Nvidia per il pacchetto NGC e dice "enterprise support is not included" |
| A3 T3-1 tre leve | in parte | **Regge** sulla parte respinta: T4002:174 "By default, result reuse is enabled"; R2005:745 "minimum billable period ... one hour", :237 AUTO_SUSPEND minimo 3600 s. Ma il nuovo calcolo ha due ipotesi che decidono l'esito (M3) |
| M1 secondi modi | accettato | Fatto in parte: vedi tabella sopra e M4 |
| M2 prezzo GPU propria, RAM | accettato | **Fatto** (T1_valore.py righe 33-52; T4001:26 = 3.066,99 $). Ma il valore delle GPU proprie liberate è contato al TCO pieno: incoerente con la logica accettata in M5 (M1 nuovo) |
| M3 T1-C | accettato | **Fatto.** T1:238-249, 252-258. NSE segnato "solo ricerca"; T4003 bloccata (403, verificato) |
| M4 cornice nuovo/vecchio | in parte | **Regge.** T4007:51-54 stessa traccia "agentic-traces · fp8"; T2020:51 è "8k/1k · fp4". Il revisore del giro 1 citava T2021 riga 51 per 0,091: in realtà T2021:51 dice 0,054 a 71 tok/s. Il rapporto 1,9× mescolava tracce. Piccolo errore residuo: B1 |
| M5 T2-A | accettato | **Fatto.** T2:97-99 (T2027:62 letta giusta), T2:128-131 (T2004:273, :300), T2:119-122. Ma vedi M2 nuovo |
| M6 T2-B | accettato | **Fatto.** T2_calcoli.py:77 usa 0,7-0,9 mld $/GW-mese (T2036:21, :30); T2:192-195, 229 |
| M7 T2-C | in parte | **Regge.** T2016:137 "The cheapest standard GitHub hosted runners using a 1-core Linux system come in at the same price as $0.002"; T4005:131-164 (0,002 / 0,006 / 0,012 / 0,022) |
| M8 pagine filtrate | accettato | Fatto (intestazioni T2:10-17, T3:11-17). Non posso verificare la rilettura "con righe unite" (script non salvato). Citazione FERC sbagliata di riga (B2) |
| B1-B11 | accettati | **Fatti**, controllati uno per uno (T1:68-70, 103, 159, 323; T2:251-252, 185-186, 26; T3:82, 83, 99-101, 236-237, 380) |
| "T3 idee 4 e 5 senza calcolo" | respinto | **Regge per l'idea 4** (T3014:416 "Get a Custom Quote"). **Non regge per l'idea 5**: un ingresso pubblico c'è già nelle fonti lette (B12) |

---

## 3. Rilievi

### ALTO

#### A1. T1-A: il cuneo "pause degli agenti" è già in Nvidia Dynamo (in parte come impostazione) e la scheda non lo dice
- **Dove:** T1:96-101 (difensore), T1:130-131 (difendibile), T1:139-143 (esito), T1:341-344 (sintesi: "La più vicina a
  OLIX resta A (il cuneo 'agenti')").
- **Scheda:** il cuneo che resta è la ritenzione della KV durante le chiamate agli strumenti; "È una ricerca, non
  un'opzione di vLLM"; concorrente citato solo il gruppo LMCache/Tensormesh.
- **Fonte nuova R7001** (documentazione Nvidia Dynamo, marzo 2026):
  - riga 309: "A 2-30 second tool call pause can age out an agent's entire prefix, forcing full recomputation when it
    resumes" (è esattamente il problema del cuneo);
  - riga 129: "agent hints extension ... giving the router and runtime the context they need to make agent aware
    scheduling and caching decisions";
  - riga 227 e 334: priorità per richiesta e "priority-based radix eviction" in SGLang (blocchi a bassa priorità
    buttati per primi): **già disponibile**;
  - riga 193 e 332: avvio della cache prima che lo strumento risponda ("prefetch hooks"), in costruzione;
  - riga 341: "TTL or per-token-range retention directives are future API work".
- **Fonte nuova R7002** (Dynamo v1.0.0): riga 172-183 "Cache pinning (experimental)" con TTL in SGLang, e riga
  168-170 le opzioni `--enable-priority-scheduling`, `--radix-eviction-policy priority`; riga 183: il TTL "is
  dynamically computed as the product of how many times a block is expected to be reused and the time between those
  requests" (stessa idea di Continuum).
- **Cosa cambia:** per la regola severa una parte del cuneo è già **configurazione** di software gratuito (priorità
  + eliminazione per priorità); la parte TTL è nella tabella di marcia di Nvidia. Il buco oggi esiste (il TTL non è
  supportato in produzione: R7001:196-198, 342-344), ma è stretto e con Nvidia dentro. Prova anche la domanda (Nvidia
  ci lavora), che per le regole non è motivo di scarto.
- **Correzione:** aggiungere R7001/R7002 a regola severa, (1) e (4) di T1-A; esito "debole" invariato ma con "il
  cuneo è in arrivo come funzione gratuita di Dynamo"; nella sintesi T1 togliere o motivare "la più vicina a OLIX".
  La prova che decide (T1:133-137) deve includere un quarto modo: SGLang/Dynamo con priorità per agente.

### MEDI

#### M1. GPU proprie: il valore di T1-A e T1-B è contato al costo pieno, contro la logica accettata per T2-A
- **Dove:** T1:119-122, T1:195-204, `T1_valore.py` righe 33-38, 47-52; `T1_indipendente.awk` riga 53.
- **Problema:** per chi ha GPU **proprie** e già pagate, liberare GPU (T1-B) o ore-GPU (T1-A) vale 1,17 $/h solo se
  quelle GPU vengono vendute, riusate o se si evita di comprarne altre. È proprio la correzione M5 accettata per T2-A
  (T2:139-144: "con g = 0 il valore è 0"). In T1 la stessa regola non è applicata. In più 1,17 $/h è il TCO di
  "Large-hyperscaler-volume ownership" (T4007:45, T2021:45, :57), che comprende l'acquisto: se la GPU resta in casa
  spenta, si risparmia solo l'energia.
- **Correzione:** per GPU proprie scrivere "valore solo se la domanda cresce o le GPU si rivendono"; aggiungere la riga
  "domanda ferma: solo energia" (dato da cercare). Lo stesso vale per T2-C (T2:313-317): i runner propri sempre
  accesi non costano meno se si evitano minuti; è già detto "tetto", va detto anche "zero se le macchine restano
  accese".

#### M2. T2-A, "parco già pagato": la crescita evitata è valutata al prezzo H100, ma la scheda stessa dice che chi cresce compra B200
- **Dove:** T2:139-144; `T2_calcoli.py` righe 59-67 (stampa anche, riga 56: "chi deve CRESCERE compra GPU nuove");
  `T2_calcoli.awk` riga 31.
- **Problema:** il risparmio vero è il costo della capacità in più che il mix evita. Se quella capacità si compra
  nuova (B200), per token costa 4,2-6,5 volte meno dell'H100 (T4007:51-53, citato dalla scheda a T2:42). Calcolo:
  128 H100, k ≥ 20%, g = 20%, TCO: 209.904 $ / 4,2-6,5 = **32-50 k$ l'anno** (a noi 8-12,5 k$) invece di 105-210 k$.
- **Correzione:** valutare la capacità evitata al costo per token della B200 (T4007) oltre che dell'H100; il valore
  per il parco già pagato scende di 4-6 volte. Esito invariato (debole), motivo (c) rafforzato.

#### M3. T3-1, calcolo "cliente configurato": i due metodi non sono riconciliati e ognuno ha un'ipotesi che decide
- **Dove:** T3:154-164, T3:203-209 (esito), `T3_snowflake_configurato.py` righe 29, 62-65, 68-76.
- **(a) "Risparmio zero" sulle dashboard interne dipende da una scelta:** il confronto è con una macchina DuckDB
  sempre accesa a 0,75 $/h, che è un'ipotesi di un blogger (T3036:129). La fonte usata per lo scenario, T3025:114-118,
  confronta invece con calcolo al secondo: 21.120 query × 4 s = 23,47 CU-ora = **5,87 $/mese** (venditore MotherDuck).
  Con calcolo al secondo la dashboard interna con dati ogni 5 minuti risparmia 111-170 $/mese, a noi circa
  334-510 $ l'anno, non 0-132; la dashboard esterna a 0,2 query/min risparmia circa 275-413 $/mese invece di 0.
  Restano numeri piccoli: il verdetto non cambia, ma "zero" non è un risultato, è l'effetto di un'ipotesi.
- **(b) Il result cache non è garantito:** il calcolo assume che ogni refresh su dati invariati sia gratis. T4002
  (sezione condizioni, dopo la riga 169) dice: "Meeting all these conditions does not **guarantee** that Snowflake
  reuses the query results"; servono anche stesso ruolo e nessuna funzione non riutilizzabile. Ipotesi a favore di
  Snowflake, non dichiarata.
- **(c) Metodo A' è ottimista:** non toglie il costo del motore DuckDB né la parte "dashboard interne = 0" trovata dal
  Metodo B'. Esempio: spesa 100 k$, caso basso: 100.000 × 0,6 × 0,3 × 0,54 × 0,8 = 7.776 $ di risparmio; meno la
  macchina sempre accesa 6.480 $ = 1.296 $, a noi 324 $ (non 1.944 $). I "124-514 clienti per 1 M$" (T3:164, 208)
  sono quindi un limite basso, non una stima.
- **Correzione:** rifare B' anche con calcolo al secondo (T3025:118); scrivere che il result cache è un'ipotesi
  favorevole a Snowflake; in A' togliere il costo del motore e scrivere che 124-514 è il minimo dei clienti necessari.

#### M4. "Secondi modi indipendenti": due su cinque non lo sono come dichiarato
- **Dove:** T1:32-33, 123-128 ("I due modi danno lo stesso ordine di grandezza"); T2:26-29, 143.
- `T1_indipendente.awk` A (righe 26-33): con ritenzione il costo è solo `D` token nuovi; la HBM occupata durante la
  pausa (che toglie posto ad altre richieste, il compromesso che Continuum calcola: T1031:49 "selectively pins") non
  costa nulla. Quindi s = 5-60% è un **tetto**; che coincida con il 10-50% supposto non è una conferma.
- `T2_calcoli.awk` righe 20-32: stesso modello della formula Python (capacità ×(1+k), stesso k, stesso g, stesso
  prezzo). È un controllo dell'integrazione nel tempo, non un metodo indipendente.
- **Correzione:** chiamarli "tetto" e "controllo"; per T2-A un metodo indipendente vero userebbe un ingresso diverso
  (per esempio la capacità per token da T4007 o T2005 invece di Spheron).

### BASSI

| # | Dove | Scheda dice | Fonte dice | Correzione |
|---|---|---|---|---|
| B1 | T2:42, T2:82, T2:164; `T2_calcoli.py` 54-55 | H100 costa "4,2-6,5 volte" la B200 | T4007:52 "B200 delivers 6.3× the tokens per dollar"; 6,5 viene dai prezzi arrotondati. Inoltre vale per un solo modello (Qwen 3.5 397B MoE) | "4,2-6,3 volte, su un modello grande"; non generalizzare ai modelli piccoli |
| B2 | T2:186-187; risposta:193 | titolo FERC a "T2012 riga 247" | T2012:247 è l'iscrizione alla newsletter; il titolo è a T2012:257, data :260; :258 dice che il piano PJM "appears to be discriminatory" | riga 257; aggiungere che questo indebolisce la prova "PJM interrompibili" |
| B3 | risposta:101 | "riga 721: leggono anche le tabelle normali" | la frase è a R2005:725 ("query standard tables and Iceberg tables directly, without copying") | riga 725 |
| B4 | T3:111-114 | interactive warehouse per dashboard con "low cost per query"; "fino a 100 tabelle tenute in cache" come limite | R2005:90: "low cost per query" è scritto per "Alerting and selective agentic AI workloads"; R2005:499: 100 tabelle solo per il "cache warming", "You can query any table without attaching it" | attribuire bene la citazione; togliere il limite delle 100 tabelle |
| B5 | T2:283 contro T2:312 | "rinviata" e poi "GitHub ha ritirato" | T2016:105 "We're postponing"; :110 "only that it's postponing" | "rinviata" in tutti e due i punti |
| B6 | T1:215 | valore con GPU proprie "circa 2,6-3,3 volte più basso" | prima 236.520-307.476 $; ora 89.687 $ (formula) o 69.189 $ (simulazione): 2,6-3,4 o 3,4-4,4 volte | correggere i rapporti |
| B7 | `T1_valore.awk` riga 1; T1:30-31 | "secondo metodo indipendente"; "controllo delle righe affitto" | la scheda lo dichiara solo controllo; le righe B dell'awk (236.520, 307.476) non tolgono la RAM e non coincidono più con il Python (233.964, 304.920) | aggiornare commento e righe B, o dire che controlla solo A e C0 |
| B8 | T1:119-120, `T1_valore.py` riga 12 | 1,17 $/h "costo di possesso" per "piccoli cloud GPU, aziende con H100 in casa" | T4007:45, T2021:45: "Large-hyperscaler-volume ownership TCO" | segnare "TCO da grande compratore; un piccolo paga di più" (va nel verso prudente) |
| B9 | T1:254-255; `T1_valore.py` 68-75 | 206-220 $/GB l'anno di supporto evitato | T1008:38: Enterprise ha "a tiered pricing model ... the more you buy, the cheaper the unit cost": i GB marginali di un sistema da 2-5 TB costano meno della media 938-1.000 $/GB | scrivere che 206-220 $/GB è una media che sovrastima i GB marginali |
| B10 | T1:162, T1:212 | oltre il 90% dei modelli è usato poco | R2003:33: il dato si riferisce al catalogo globale ("Hugging Face now hosts over one million models"), non ai modelli di un'azienda | dire il contesto; la scheda lo limita già alle "piattaforme di modelli" a T1:169 |
| B11 | T3:281-282 | script awk "rilanciato, uscita identica a quella salvata" | `T3_oracle_java.awk` creato alle 02:02, `T3_oracle_java_awk.out` alle 01:40: lo script è stato riscritto dopo per riprodurre un'uscita già esistente | scrivere "ricostruito"; l'uscita coincide (verificato) |
| B12 | risposta:226-229; T3:361-362 | idea 5: calcolo impossibile, manca l'ingresso pubblico | T3022:85 "approached $100 million in annual recurring revenue", :95 "roughly 7,200 to 7,300 customers": circa 13,7-13,9 k$ per cliente l'anno (Horizon3, venditore, ARR dell'anno prima) | fare il calcolo dell'idea 5 con questo ingresso, segnato come venditore |
| B13 | T2:16-17 | fatti dalle pagine filtrate "ricontrollati dal revisore (controlli 50-85, tutti OK)" | il giro 1 non aveva controllato T2016:105 e :137, usati dopo la revisione (li ho controllati ora: OK); e i controlli 59, 69, 79 non erano "OK" | togliere "tutti OK" |
| B14 | T2:198-200, `T2_calcoli.py` 71-86 | ricavi di mercato come valore dell'anticipo | T2036:21 "defers": i ricavi sono **rinviati**, non persi; il valore dell'anticipo è il valore nel tempo di quei ricavi, molto più piccolo | aggiungere "rinviati, non persi" accanto a "ricavi lordi" |

Altri bassi senza riga precisa:
- `T3_snowflake_bi.py` righe 21 e 71 usano ancora 6,232 mld $ (B9 del giro 1 corretto nella scheda, non nel
  programma); effetto trascurabile.
- T1-B regola severa: T4004:96-116 (Model Streamer, open source, integrato in vLLM con `--load-format runai_streamer`)
  accorcia anche l'avvio a freddo dei modelli: altra configurazione gratuita, non citata. A favore del buco: R2001:239
  dice che di solito ogni GPU è condivisa tra 2-4 carichi, meno dei 3-10 modelli per GPU dello scenario T1-B.

---

## 4. Controlli fatti (73)

Formato: punto della scheda → fonte:riga → esito.

**Parti nuove (T4, R2, costo di possesso, Run:ai, Snowflake, H100 contro B200, T2-C)**
1. T2:42 0,013 contro 0,054 a 71 tok/s → T4007:51 OK
2. T2:42 0,014 contro 0,091 a 123 → T4007:52 OK; "6,5×" → la pagina dice 6,3× (B1)
3. T2:42 0,022 contro 0,13 a 176 → T4007:53 OK
4. T2:40 "stessa traccia agentica fp8" → T4007:54 OK
5. T2:47-48 "Unofficial Deployment" anche per T4007 → T4007:25-26 OK
6. T2:44 B200 1,73, H100 1,17 $/h → T4007:57, :60 OK
7. 1,17 $/h è TCO da grande compratore → T4007:45, T2021:45 (B8)
8. Rifiuto M4: il giro 1 citava T2021:51 per 0,091 → T2021:51 dice 0,054 a 71 tok/s; tracce diverse T2021:54 / T2020:51 → rifiuto REGGE
9. T2:43 B200 0,049 contro RTX PRO 6000 0,35, 86% → T2020:50 OK
10. T1:170, T1:179 Run:ai open source dal 13/10/2026 → T4004:22 OK
11. "the full platform" → T4004:37 OK
12. "No paid ... subscription ... Community Product" → T4004:83 OK (con licenza Nvidia per NGC e senza supporto)
13. GPU Memory Swap non nominato tra i 4 componenti → T4004:105 OK ("non verificato" corretto)
14. T1:175-177 "load multiple models to a single GPU ... swapped-out to the CPU memory" → R2001:117 OK
15. T1:185-187 "application load balancer ... administrator" → R2001:117 OK
16. T1:187 "evaluate whether memory swapping is suitable" → R2001:120 OK
17. T1:177-178 `global.core.swap.enabled`, `swapEnabled`, `cpuSwapMemorySize` → R2001:125, :129, :135 OK
18. T1:178 "fraction of a second to a few seconds" → R2001:146 OK
19. T1:161-162 oltre 90% dei modelli usati poco, "reserve at least one" → R2003:33 OK (contesto: B10)
20. T1:167 fino a 7 modelli per GPU → R2003:49 OK
21. T1:167-168 GPU ridotte dell'82% → R2003:52 OK (venditore)
22. T3:105-106 solo query identiche, alias e minuscole → T4002:114, :148 OK
23. T3:106 dati e micro-partizioni invariati → T4002:162, :169 OK
24. T3:106 acceso di default → T4002:174 OK
25. Result cache "garantito" (ipotesi del calcolo) → T4002, nota dopo riga 169: "does not guarantee" (M3)
26. T3:113 AUTO_SUSPEND minimo 1 ora → R2005:237 OK
27. T3:113-114 query oltre 5 s rimandate → R2005:385 OK
28. T3:114 100 tabelle → R2005:499 PARZIALE (B4)
29. T3:113 minimo fatturato 1 ora → R2005:745 OK
30. T3:112 "real-time dashboards" → R2005:84-85 OK; "low cost per query" → R2005:90, altro caso d'uso (B4)
31. Risposta:101 tabelle normali senza copia, "riga 721" → R2005:725 (B3)
32. T3:185 mascheramento come proprietà della tabella → R2005:697 OK
33. T3:111 GA 11/12/2025 → R2004:5, :145 OK
34. R2006, T4003, T4006 bloccate → intestazioni "HTTP: 403" OK
35. T2:314 1 core 0,002, 2 core 0,006 $/min → T4005:131-137 OK
36. T2:314 4 core 0,012, 8 core 0,022 → T4005:159-164 OK
37. Rifiuto M7: 1 core allo stesso prezzo → T2016:137 OK, rifiuto REGGE
38. T2:283 "rinviata" → T2016:105, :110 OK; T2:312 "ritirato" (B5)
39. T2:316 3.500 $/mese → T2016:122 OK
40. T2:316-317 8.400-231.000 $, a noi 2.100-57.750 $ → `T2_calcoli.py.out` idea C OK
41. T1:197 DDR5 64 GB a 3.066,99 $ → T4001:26 OK
42. T1:197 7.667 $, 2.556 $ l'anno → `T1_valore.out` sezione B OK

**Correzioni del giro 1 e numeri che reggono verdetti**
43. Registro B scheda 2 e 3 → `origin/claude/agenti` `B-gpu-inferenza.md` 106-161 OK (scheda 3 diceva già "Run:ai ... reso open source")
44. Registro D-6 → `D-risparmio-percentuale.md` 222-236 OK
45. Registro K3-B (copia locale DuckDB) → `K3-mercati-mancanti.md` 199-230 OK
46. T1:241 Runtime 15%, "usually covers most" → T1008:35-36 OK
47. T1:229 blocchi da 64 GB, non scontabile → T1008:38 OK; a gradini (B9)
48. T2_calcoli/T1_valore 1.500-1.600 GB per 1,5 M$ → T1008:38 OK
49. T1:254 supporto 22% → T1006:153 OK
50. T1:248 Redress "25% of what we save you" → T1006:194 OK
51. T1:248 JNC autore di T1008 → T1008:26 OK
52. T1:120 3,00-3,90 $/h → T1039:141, :153 OK
53. T1:159 "decine di migliaia" di cluster, 5% → T1030:165 OK
54. T1:68 62,5 KB per pagina → T1003:432 OK (resto segnato deduzione)
55. T1:102-103 256.000 token a 32 Gbps su B200 → T1003:1323-1325 OK
56. T1:103-104 tre impostazioni, nessuna di default; nessun errore → T1015:157, :375 OK
57. T1:98-100 Continuum, ritenzione per le chiamate a strumenti → T1031:49 OK
58. T2:198-199 0,7-0,9 mld $ per GW-mese; ~150 M$ sviluppatore → T2036:21, :30 OK ("defers": B14)
59. T2:199 oltre 1 mld $ su 100 MW per un anno → T2035:246 OK
60. T2:193-194 batteria da 31 MW, due anni prima → T2010:151-153 OK
61. T2:185 "is moving toward"; T2:195 "in exchange for faster power" → T2013:157, :179 OK
62. T2:186-187 FERC e PJM → T2012:257-260 (riga citata sbagliata: B2)
63. T2:97-98 "Heterogeneous prefill-decode (PD) inference is now in production" → T2027:62 OK
64. T2:93-94 "Not supported", "Technology Preview" → T2029:291, :317 OK
65. T2:128-131 "representative"; 1.000 req/h × 512 token → T2004:300, :273 OK; 39% → T2004:296 OK
66. T2:88-90 Dynamo 1.0 "heterogeneous worker pools" → T2004:371 OK
67. T2:251-252 1,72 / 0,72 (8× H200) / 0,76 (8× H100) → T2022:119, :175 OK
68. T2:286, 296-297 da oltre 24 ore a minuti; "BuildXL on GitHub" → T2033:81-82 OK
69. T2:50-52 A100 +9%, H200 +143%; A100 fino al 2029; CoWoS fino al 2027; 4,29 $/h → T2031:54-62; T2030:174, :293, :124 OK
70. T3:72-75, 109-110 60 s minimi; 20-40%; result cache "especially effective for BI dashboards"; 720 ore = 2.160 $ → T3027:125-126; T3025:45, :52, :112 OK; alternativa al secondo T3025:114-118 (M3)
71. T3:82, 168 0,75 $/h ipotesi; 54% su 37 query; 80-90% Greybeam → T3036:129, :152, :164 OK
72. T3:83, 144 15.129 clienti, 6,23 mld $; 50-100 k$, ~300 k$ → T3033:248, :283; T3012:103 OK
73. T3:233-238, 263-266 Sentinel lake (firewall/proxy, 12 anni, 1/4/2026, query a parte); 1.520,40 / 202,20 / 257,20 $; listino Oracle 28.000 × 6,75 × 12 → T3018:114, :124, :133, :183; T3020:165, :168, :169; T3015:47-48 OK

Altri controlli rapidi: T2003:99 "We are running out of watts" OK; T2006:671-672 licenza GeForce OK; T3022:85, :95
(B12) OK.

Ricerche fatte (WebSearch): prezzo degli interactive warehouse di Snowflake (non trovato: resta "non verificato"
come nella scheda); Continuum/CacheTTL in vLLM (solo fork `vllm-continuum`, rinomina CacheTTL arXiv 2511.02230v4:
coerente con la scheda; trovata anche Dynamo, A1); codice di Aegaeon pubblico (nessun repository trovato: resta
"non verificato").

---

## 5. Verdetto per idea

Regola usata: un'idea cade solo con prove; un concorrente prova la domanda e non scarta.

| Idea | Esito della scheda | Verdetto del revisore | Rilievi |
|---|---|---|---|
| T1-A KV cache, cuneo pause degli agenti | debole (solo il cuneo) | **sostenuto, ma più debole**: Dynamo ha già priorità ed eliminazione per priorità per gli agenti e lavora al TTL (R7001, R7002). Resta debole, non scartato: il TTL in produzione non c'è ancora | A1, M1, M4 |
| T1-B GPU come cache dei modelli | debole, più debole | **sostenuto**; valore con GPU proprie sopravvalutato se le GPU restano in casa | M1, B6, B10 |
| T1-C HANA dati freddi | debole | **sostenuto**; C2 un po' alto (prezzi a gradini) | B9 |
| T1-D, T1-E, T1-F, nota MoE | scartati (D solo per AWS) | **sostenuti** con prove (T1028, T1033/T1011, T1035, T1019) | — |
| T2-A parco misto | debole, più debole | **sostenuto**; valore sul parco già pagato ancora 4-6 volte troppo alto | M2, M4, B1 |
| T2-B inferenza che segue la potenza | debole | **sostenuto**; i ricavi sono rinviati, non persi | B2, B14 |
| T2-B2 AI grid siti piccoli | debole | **sostenuto** | — |
| T2-C CI senza ricalcolo | scartato come OLIX | **sostenuto** (nessuna prova di scarsità di CPU per la CI: è un'assenza di prova del collo di bottiglia, che è un criterio richiesto); valore "decine di migliaia" è un tetto anche per M1 | M1, B5 |
| T2 GeForce, AMD | lasciate | **sostenute** (T2006:671-672; T2008) | — |
| T2 calcolo inattivo, spostare nel tempo | da approfondire | **sostenuto** (corretto non scartarle) | — |
| T3-1 Snowflake → DuckDB | debole, più debole | **sostenuto come debole**, ma "risparmio zero sulle dashboard interne" e "124-514 clienti" dipendono da ipotesi (M3) | M3 |
| T3-2 log fuori dal SIEM | scartato per Sentinel | **sostenuto** (T3018:114, :124, :133) | — |
| T3-3 Oracle Java | scartato come OLIX | **sostenuto** (T3034 venditore Azul; architettura alternativa "no" è un fatto, non una stima). Il compito lo elenca tra i deboli: è un errore del riassunto | B11 |
| T3-4 migrazione con agenti | debole | **sostenuto** (calcolo davvero impossibile senza prezzo HeroDevs) | — |
| T3-5 pentest con agenti | debole | **sostenuto**; manca un calcolo che si poteva fare | B12 |
| T3 egress (Tigris), filtri prima del SIEM | da approfondire | **sostenuto** (scarti rapidi tolti come chiesto) | — |
| T3 Kafka, VMware | scartate | **sostenute** | — |

Scarti senza prove: nessuno trovato. Promozioni troppo generose: nessuna. La frase di sintesi T1:342-343 ("La più
vicina a OLIX resta A") va rivista dopo A1.

## 6. Verdetto finale

**NON PULITO**: 1 rilievo alto (A1: Dynamo agent hints non considerato per l'unico cuneo di T1-A) e 4 medi (M1 valore
delle GPU proprie, M2 crescita valutata al prezzo H100, M3 ipotesi decisive nel calcolo Snowflake configurato, M4
secondi modi non indipendenti). Nessun critico. Calcoli rilanciati: tutti identici ai file salvati. La conclusione
"nessun candidato forte" regge; nessun verdetto cambia categoria con i fatti trovati.
