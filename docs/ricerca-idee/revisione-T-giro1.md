# Revisione esterna delle schede T1, T2, T3 (giro OLIX, 14/12/2026)

Revisore: istanza di Claude esterna alle schede. Ruolo: trovare errori, non confermare.
Niente modifiche alle schede, niente commit.

## In breve

- **Controlli fatti: 113** (numero o frase della scheda contro la riga della fonte, più 5 calcoli rilanciati).
- Rilievi: **0 critici, 3 alti, 8 medi, 11 bassi**.
- **Verdetto finale: NON PULITO.**
- La conclusione comune delle tre schede ("nessun candidato forte") **regge**: nessun fatto trovato rafforza un'idea;
  tre idee deboli diventano più deboli (T1-A, T1-B, T3-1).

## Cosa ho fatto

1. Aperto ogni fonte citata per i numeri che reggono un verdetto, con `grep -n` e lettura del contesto (`sed -n`).
2. Rilanciato tutti i calcoli: `python3 -I` e `awk -f` su T1_valore, T2_calcoli, T3_snowflake_bi, T3_oracle_java.
   Le uscite rifatte sono **identiche** ai file `.out` salvati (diff vuoto). I numeri nelle schede coincidono con le
   uscite (controllati riga per riga: T1:101-102, 148-149, 189-190; T2:114-121, 196-203, 264-265; T3:118-126, 224-226).
3. Letto il registro (`origin/claude/agenti:docs/ricerca-idee/registro.md`) e la scheda B del primo giro
   (`temi/B-gpu-inferenza.md` sullo stesso ramo).
4. Cercato fatti mancanti con WebSearch e scaricato con `prendi.py`:
   - R2001-runai-memswap (documentazione Nvidia Run:ai "GPU Memory Swap"): letta per intero ma con filtro sulle righe
     corte (sotto 30 caratteri).
   - R2002-nv-blog-memswap: scaricata, **non letta, non usata**.
   - R2003-aegaeon-alibaba (blog Alibaba Cloud su Aegaeon, SOSP 2025): letta per intero.
   - R2004-snowflake-interactive-ga (note di rilascio Snowflake): è un indice; usata solo per la data "Dec 11, 2025
     ... General availability" (riga 97).
   - R2005-snowflake-interactive-doc (documentazione "interactive analytics"): letta con filtro sulle righe corte
     (sotto 50 caratteri).
   - R2006-snowflake-interactive-prod: **bloccata (403)**. Il prezzo "0,6 crediti/ora" degli interactive warehouse
     viene solo dal riassunto della ricerca: **non verificato**, non lo uso.

---

## Rilievi ALTI

### A1. T1-A è un'idea già nel registro, e la scheda non lo dice
- **Dove:** `temi/T1-olix-memoria-dati.md` righe 43-114.
- **Scheda:** presenta "KV cache a livelli per chi fa inferenza su GPU proprie" come idea del giro; dice la vicinanza ai
  temi studiati solo per T1-B (riga 123: "non è ... tema B").
- **Registro:** tema B, scheda 2, "cache KV su CPU/SSD per chi fa girare modelli aperti sulle proprie GPU", esito
  "candidato debole", stessi concorrenti e stessi argomenti (Tensormesh 24,5 M$, LMCache 15x, Dynamo KVBM gratis,
  "il software è gratis e i concorrenti sono gli autori stessi"). Le istruzioni del giro (`istruzioni-giro-olix.md`,
  sezione "Cosa NON riproporre") chiedono di dirlo e spiegare cosa c'è di diverso.
- **Correzione:** scrivere che la base di T1-A **è** B scheda 2; l'unica parte nuova è il cuneo "ritenzione durante le
  pause degli agenti" (Continuum, T1031). Il verdetto "debole" va dato solo a quel cuneo.

### A2. T1-B: la cosa "non trovata" esiste già come impostazione di un prodotto Nvidia; e la domanda è provata
- **Dove:** T1 righe 132 ("Mercato grande: non provato"), 139-142 ("Un regolatore per una flotta ... non l'ho trovato;
  Run:ai di Nvidia potrebbe farlo, non verificato"), 144, 157.
- **Fonte nuova R2001** (Run:ai, documentazione SaaS): "GPU memory swap feature enables you to load multiple models
  to a single GPU ... the model in use is loaded into the GPU memory and the rest of the models are swapped" (sezione
  "Serving Inference Warm Models"); si accende con `gpuResourceOptimization.swapEnabled` e
  `cpuSwapMemorySize` sul node pool; "warm start that takes only a fraction of a second to a few seconds". Quindi
  per i clienti Run:ai è **configurazione** (regola severa).
- **Fonte nuova R2003** (Alibaba Cloud, 28/10/2025): "over 90% of models see infrequent use. The current de facto
  standard solution is to reserve at least one inference instance per model"; Aegaeon "deployed in Alibaba Cloud
  Model Studio ... reducing GPU consumption by 82%" (numero del venditore), fino a 7 modelli per GPU. Questo prova la
  domanda per chi serve **molti modelli** (piattaforme di modelli), cosa che la scheda dichiara "non provata".
- **Registro:** tema B scheda 3 aveva già Run:ai (comprato da Nvidia) e "Automat-it ha messo 54 modelli su una GPU".
  La scheda non lo cita.
- **Correzione:** punto 4 → "sì (Run:ai a pagamento, Aegaeon in produzione)"; regola severa → "non passa anche per chi
  ha Run:ai"; togliere "regolatore per una flotta non trovato". Esito: resta **debole**, ma il buco che restava è più
  piccolo (solo chi non ha Run:ai e serve molti modelli; nessuna prova che paghi).

### A3. T3 idea 1 (Snowflake → DuckDB): la regola severa ignora tre leve di configurazione di Snowflake, due già nelle fonti lette
- **Dove:** T3 righe 57-61, 77-86, 120-122, 328-330 ("la configurazione di Snowflake non basta per un motivo scritto
  nella documentazione (60 secondi minimi)").
- **Fonte già letta T3025 riga 52:** "Result Cache: ... Snowflake returns the results instantly from a global result
  cache. No warehouse starts. That's free compute. It's especially effective for BI dashboards".
- **T3025 riga 45:** le correzioni interne (AUTO_SUSPEND 60 s, taglia giusta) "can often reduce spend by 20-40%".
- **T3017 riga 308** (letta con filtro) e **R2004 riga 97 / R2005**: Snowflake ha gli "interactive warehouses",
  disponibili dal 11/12/2025, fatti apposta per "real-time dashboards ... thousands of user requests with low-latency,
  high concurrency" (R2005). Il prezzo non l'ho verificato (pagina R2006 bloccata).
- **Calcolo:** il Metodo B (`T3_snowflake_bi.py`) prende come base 720 ore al mese "sempre acceso"
  (T3025:112 lo chiama lo scenario mal gestito). Quella parte del risparmio la toglie la configurazione, quindi per la
  regola severa non è nostra. Con base 176 ore e 1 warehouse il risparmio è già 0 (uscita del programma).
- **Correzione:** rifare Metodo A e B partendo da un cliente già configurato (auto-suspend 60 s, result cache, eventuale
  interactive warehouse); dire che la regola severa passa solo per le query non ripetute e non servibili dal result
  cache. Esito: resta **debole**, più debole di come è scritto; "il migliore del tema" va rivisto dopo il ricalcolo.

---

## Rilievi MEDI

### M1. Il "secondo modo indipendente" spesso è lo stesso conto riscritto
- `calcoli/T1_valore.awk`: stesse formule di `T1_valore.py` (cambia solo l'unità: mese×12 invece di ore/anno, GB invece
  di TB, ciclo invece di `ceil`). Controlla l'aritmetica, non gli ingressi. Nessun metodo indipendente per T1.
- `T2_calcoli.py` "Controllo con i token" e scheda T2 riga 120-121 ("coerente con la riga 128 GPU"): il conto per token
  usa lo stesso 39,7% di Spheron moltiplicato per la spesa; la coincidenza è automatica (128 × 2,57 × 8760 × 0,8 ×
  0,397 = 915 k$). Non è una conferma.
- `T2_calcoli.awk` idea C: `3500*12*f` è lo stesso conto di Python (minuti × 0,002).
- **T3 Oracle Java:** esiste `T3_oracle_java_awk.out` ma **non esiste lo script awk** (`ls calcoli/T3_oracle*`: solo
  `.py`, `.out`, `_awk.out`). Il secondo calcolo non è salvato, contro CLAUDE.md ("fatto da un programma salvato").
- Buono: T2 idea B (Occam in Python, Accenture in awk) e T3 idea 1 (Metodo A dall'alto, B dal basso) sono davvero
  indipendenti.
- **Correzione:** per T1 un secondo metodo con un ingresso diverso (es. costo per token da InferenceX T2021 invece di
  $/h); salvare lo script awk di T3 Oracle; togliere "coerente" in T2 riga 120.

### M2. T1-A e T1-B: prezzo della GPU sbagliato per il cliente dichiarato
- **Dove:** T1 righe 101-102, 147-149; `T1_valore.py` sezioni A e B.
- **Scheda:** il cliente è "chi ha GPU proprie" (righe 47, 121), ma il valore usa solo l'affitto on demand dei grandi
  cloud, 3,00-3,90 $/h (T1039:141,153).
- **Fonti:** il costo orario di possesso di una H100 è 1,17 $/h (T2021:57, la stessa fonte usata da T2); Spheron spot
  1,30 $/h (T1039:111). Con 1,17 $/h i valori di T1-A e T1-B scendono di 2,6-3,3 volte (es. T1-B u=5%:
  9 × 1,17 × 8760 = 92.242 $/anno invece di 236.520-307.476).
- T1-B non sottrae il costo dei 160 GB di RAM in più (riga 149), che la scheda stessa dice rincarata (T1032, T1034).
- **Correzione:** aggiungere la riga "GPU proprie a 1,17 $/h" e il costo della RAM; lasciare 3-3,9 $/h solo per chi
  affitta.

### M3. T1-C (HANA): calcolo in contraddizione con la scheda, citazione sbagliata, fonte vecchia
- **Dove:** T1 righe 178-182, 188-191.
- La scheda dice (riga 180-181) che la licenza Runtime "non dipende dai GB", poi calcola il valore con il TCO di SNP
  per TB (250.000 €, T1022:149, un'"ASSUMPTION" della slide del venditore) per tutti i clienti. Per un cliente Runtime
  togliere 1 TB non toglie la licenza; il valore va contato solo su hardware (e solo se si riduce la macchina) o sulla
  quota Enterprise.
- Riga 178-179: "NSE è una funzione di HANA (tabelle 'page loadable') con un suo consigliere (NSE Advisor) ...
  [fonte: T1025]". **T1025 non contiene "NSE", "Native Storage", "Advisor" né "loadable"** (grep). Il fatto è vero
  (risultati di ricerca su blog SAP), ma la citazione è sbagliata e la pagina che lo dice non è stata letta.
- Riga 180: "la licenza più comune, Runtime": T1008 non dice "più comune" (riga 35 dice solo che Runtime "usually
  covers most of the SAP software you own"). T1008 è del 7/12/2021 (URL): prezzi e regole di 5 anni fa.
- Riga 186: "Redress e JNC ... (25%) [fonte: T1006]": Redress sì (T1006:194, 297), **JNC non compare** in T1006.
- **Correzione:** calcolo C separato per Runtime ed Enterprise; citazione NSE come "[solo ricerca, pagina non letta]";
  togliere "più comune" e JNC; segnare la data 2021.

### M4. T2, "fatto di cornice": il confronto usato non è "nuovo contro vecchio"
- **Dove:** T2 righe 33-37, 72-73, 300-302; `T2_calcoli.py` "Contro-prova".
- **Scheda:** "per token l'hardware nuovo vince di molto ... B200 86% cheaper" → "usare hardware vecchio ... non regge".
- **Fonte T2020:50:** il confronto è B200 contro **RTX PRO 6000**, due schede Blackwell dello stesso anno (HBM contro
  GDDR), non nuovo contro vecchio. Per l'H100 (vecchio) la fonte T2021 riga 51 dà 0,091 $/Mtok a 123 tok/s per utente,
  contro 0,049 della B200 a 118 tok/s (T2020:50): circa 1,9 volte, non 7. Attenzione: tracce diverse (T2021 è
  "agentic"), quindi neanche questo è un confronto pulito.
- **Correzione:** riscrivere la cornice come "HBM batte GDDR sui modelli grandi" (vero per T2020/T2022) e per "vecchio
  contro nuovo" usare H100 contro B200 sulla stessa traccia, oppure dire che non c'è il dato.

### M5. T2-A: una fonte letta al contrario, numeri Spheron non misurati, e un buco di logica sul segmento
- Riga 86-87: "un'altra ricerca dice che le affermazioni cross-vendor sono 'design guidance', non prodotto
  [T2027]". **T2027 riga 62-64** dice che sono le affermazioni *del proprio articolo* a essere "design guidance
  grounded in industrial deployment observations", e apre con "Heterogeneous prefill-decode (PD) inference is now in
  production". La fonte va nel verso opposto.
- Righe 114-121: il 39% e lo 0,89 → 0,54 $/Mtok vengono da una tabella che Spheron stessa chiama "representative.
  Actual results vary" (T2004:300). Inoltre la tabella dichiara un carico di 1.000 richieste/ora × 512 token in uscita
  (T2004:273), cioè circa 142 token/s, ma riporta 3.200-4.800 token/s: non è una misura. La scheda dice solo
  "venditore".
- Righe 127-129 e 139-140: il "segmento scoperto" sono le aziende su OpenShift, che comprano proprio per avere un
  supporto. Un componente di un fondatore solo che fa ciò che Red Hat dichiara "Not supported" (T2029:291) toglie loro il
  motivo per cui hanno comprato. La scheda non discute questo punto.
- Calcolo: per il "parco già pagato" (riga 139) il risparmio non è "spesa × 39%" ai prezzi d'affitto, ma l'acquisto o
  affitto di H100 **in più** evitato, solo se la domanda cresce.
- **Correzione:** correggere la lettura di T2027; segnare "numeri illustrativi, non misurati" per T2004; aggiungere
  l'obiezione sul supporto; ricalcolare il valore sul parco già pagato.

### M6. T2-B: il valore contato è ricavo, non margine, e i 24 mesi vengono da un caso con hardware
- **Dove:** T2 righe 193-203; `T2_calcoli.py` idea B.
- Il caso Aligned/PGE (T2010:151-153) ha anticipato di due anni **con una batteria da 31 MW** che PGE comanda, non con
  lo spostamento del software. Usarlo come scenario per il nostro prodotto non è provato.
- Si contano ricavi (di mercato e dello sviluppatore), non il margine; e Occam (T2036:21, 30) applica l'80-90% di
  utilizzo (0,7-0,9 mld $ per GW-mese), il programma no (10-12 mld/12 = 0,83-1,0): sovrastima del 10-20%.
- La quota "1%" è ipotesi dichiarata (va bene).
- **Correzione:** applicare l'utilizzo di Occam; contare il margine o dire che è ricavo lordo; tenere 24 mesi solo
  come caso "con batteria", non come caso del software.

### M7. T2-C: il valore dei minuti CI è calcolato al prezzo sbagliato
- **Dove:** T2 righe 247, 253, 264-266, 279; `T2_calcoli.py` idea C.
- Si valuta ogni minuto evitato a 0,002 $/min, cioè la **tassa** che GitHub voleva aggiungere sui runner propri e che
  poi ha ritirato (T2016:5 e 93, "GitHub walks back"). Il costo vero di un minuto evitato su un runner proprio è la
  macchina (CPU, cloud), che il calcolo non conta. "Il valore per cliente è piccolo" è quindi stimato per difetto.
- Lo scarto "come idea OLIX" regge lo stesso (la CPU per la CI non è una risorsa scarsa: argomento della riga 245-247).
- **Correzione:** rifare il conto con il costo della macchina per minuto (dato da cercare) e togliere "il valore per
  cliente è piccolo" finché non c'è.

### M8. Metodo: verdetti appoggiati a pagine lette con filtro o a fatti "solo ricerca"
- Pagine lette togliendo le righe corte che reggono un verdetto: T3017 e T3034 (scarto Oracle Java e regola severa
  Snowflake), T3018 (scarto Sentinel), T2010, T2012, T2013 (T2-B), T2033 (T2-C). Le schede lo dichiarano (T2:11-13,
  T3:17-19), ma contano queste pagine tra le "lette per intero". Prova che il rischio è reale: in T3025, letta per
  intero, la riga 52 sul result cache (rilievo A3) è sfuggita.
- Fatti "[solo ricerca, pagina non letta]" o non letti usati per decidere:
  - T3 riga 321: scarto dei "filtri prima del SIEM" (Realm, DataBahn, Axoflow) solo su risultati di ricerca.
  - T3 riga 134-135: "controlli di accesso di Snowflake non valgono per DuckDB ... per banche e sanità è un blocco".
  - T1 riga 178-182: funzionamento di NSE (vedi M3).
  - T2 riga 97-98: sostenitori di llm-d "dalla ricerca"; T2 riga 223-224: durata 1,7 ore dal PDF Duke non letto.
  - T2 riga 259-260: "codice BuildXL pubblico su GitHub (visto nei risultati)".
  - T2008 letta in parte (righe 1-70 e 255-345): i fatti usati stanno in quelle righe (35, 286, 309, 311), va bene.
- **Correzione:** contare a parte le pagine filtrate; non scartare (SIEM) né porre "blocchi" (DuckDB) su fatti non letti.

---

## Rilievi BASSI

| # | Dove | Scheda dice | Fonte dice | Correzione |
|---|---|---|---|---|
| B1 | T1:51 | "pagina vLLM è 62,5 KB per 16 token e un layer [T1003]" | T1003:432: solo "vLLM uses 62.5-KB page in Llama-3.1-8B-Instruct"; "16 token e un layer" non c'è | segnare come [deduzione]; il risultato (~16 GB a 128.000 token) è plausibile, non verificato su una pagina |
| B2 | T1:84-85 | ricarica batte il ricalcolo solo sopra 256.000 token a 32 Gbps | T1003:1318-1325: misurato su macchine **B200** | aggiungere "su B200" |
| B3 | T1:127 | "circa 23.000 cluster" | T1030:165: "tens of thousands" | togliere 23.000 |
| B4 | T1:256 | 87,58 token/s "con 8 richieste insieme" | T1019:242, 262: `--max-running-requests 40`, 1000 richieste ShareGPT; "8 richieste" non c'è | togliere "8 richieste" |
| B5 | T2:218 | "1,72 contro 0,72 $/Mtok a 8 GPU" | T2022:119: 0,72 è di 8× **H200** | dire contro chi |
| B6 | T2:159 | "in PJM gli allacci nuovi saranno interrompibili" | T2013:155-157: "is moving toward" | "si sta orientando a" |
| B7 | T2:111 vs T1/T3 | quota nostra 20% | T1 e T3 usano 25% | una sola quota per tutto il giro |
| B8 | T3:67 | "macchina DuckDB 8 vCPU circa 0,75 $/ora [T3036]" | T3036:129: è un'ipotesi del blogger ("flat $0.75/hr") | segnare come ipotesi altrui |
| B9 | T3:68-69 | "6,232 mld $" | T3033:283: "$6.23 billion" (la cifra in più viene da T3032, bloccata) | usare 6,23 |
| B10 | T3:84-85 | Okta come esempio di chi fa da sé lo spostamento delle dashboard | T3024:40-51: Okta ha spostato il **pre-trattamento dei dati** (pipeline), non le dashboard | cambiare esempio |
| B11 | T3:180-181; T3:319, T2:295-296 | 202,20 $/mese nel lake; scarti Tigris ("serve hardware") e "spostare nel tempo" ("il cloud costa uguale a ogni ora") | T3020:168: "$202.20 (without compute)"; Tigris: non è provato che la via solo software (servizi senza costi di uscita) sia impossibile; i prezzi spot cambiano nel tempo | aggiungere "senza calcolo"; scarti da riscrivere come "non approfonditi" |

Altri bassi senza riga precisa: Keebo letta da un aggregatore (T3029, toolradar) e non dal sito; T2-C senza le sezioni
(1) e (2); T3 idee 4 e 5 senza calcolo (dichiarato nella scheda).

---

## Controlli fatti (113)

Formato: riga della scheda → fonte:riga → esito. "OK" = valore, unità e contesto coincidono.

**T1 (44 controlli)**
1. T1:27 Micron HBM4 2026 venduta → T1020:278 OK
2. T1:28 SK hynix 57-62% → T1020:289 OK
3. T1:28 HBM 4× wafer → T1020:274 OK
4. T1:28-29 70% dei chip → T1020:5 (titolo) OK, giustamente segnato "non verificato"
5. T1:30 DRAM server +13-18% 3T26 → T1032:127 OK
6. T1:31 bit RDIMM +15-20% 2027 → T1032:129 OK
7. T1:32 DDR5 Germania ~5× → T1034:5 OK
8. T1:33 DRAM raddoppiata (Redis) → T1010:355 OK
9. T1:34 H100 3,00/3,38/3,90/6,98 $/h → T1039:141,134,153,165 OK
10. T1:35 2,37 $/h 27/5/2025 → T1040:142 OK
11. T1:36 AWS +15% H200 → T1030:203 OK
12. T1:51 62,5 KB per 16 token e un layer → T1003:432 PARZIALE (B1)
13. T1:54 70B FP8, ~10 GB di KV → T1039:489 OK
14. T1:58 Nvidia: ricalcolare/accorciare/più GPU → T1001:66-69 OK
15. T1:62 LMCache fino a 15× → T1003:167, 276 OK
16. T1:62-63 WEKA 1000×, 20×, 128.000 token → T1004:20, 28, 39 OK
17. T1:65 Tensormesh 24,5 M$ (Nvidia, AMD, CoreWeave) → T1009:61-62 OK
18. T1:71-72 OffloadingConnector, cpu_bytes_to_use → T1015:199 OK
19. T1:73 DYN_KVBM_*, ENABLE_LMCACHE, LMCACHE_MAX_LOCAL_CPU_SIZE → T1001:137, 140, 207, 213 OK
20. T1:74-75 llm-d CNCF; "CPU offloading is the simpler default" → T1016:12-13 OK
21. T1:81-82 Continuum >8× su SWE-Bench, BFCL, OpenHands → T1031:49 OK
22. T1:84-85 256.000 token a 32 Gbps → T1003:1323-1325 OK con contesto mancante (B2)
23. T1:85-86 tre impostazioni nessuna di default; errori silenziosi → T1015:157, 375 OK (sono impostazioni dell'instradamento verso il livello CPU, non dell'offload in sé)
24. T1:89-91 autori in comune → T1003:118, 1498, 1500; T1031:21-44 OK
25. T1:96 VAST 35 GB/s → T1001:40 OK
26. T1:127 5% su "circa 23.000 cluster" → T1030:165 ERRORE (B3)
27. T1:130 30-100 s → 0,1-6 s → T1026:69, 306, 319 OK
28. T1:136 llmux 5 livelli, CRIU → T1027:639, 655 OK
29. T1:139-140 un solo modello attivo, FIFO, regressione v0.14+ → T1027:549, 1138, 1349-1352 OK (FIFO è il valore di default)
30. T1:170 HANA EE a blocchi da 64 GB, non scontabile → T1008:38 OK (fonte del 2021)
31. T1:171 TCO 250.000 €/TB → T1022:149 OK (è un'ipotesi della slide SNP)
32. T1:174 clienti SNP → T1025:131, 404 OK
33. T1:175 48% e 30% → T1022:139 OK
34. T1:178-179 NSE e NSE Advisor [T1025] → T1025: assente ERRORE (M3)
35. T1:180 Runtime 15% → T1008:36 OK; "più comune" non trovato (M3)
36. T1:186 Redress e JNC al 25% → T1006:194 OK per Redress; JNC assente (M3)
37. T1:190 supporto 22% → T1006:153 OK
38. T1:195 HANA Express gratis fino a 32 GB → T1008:28 OK
39. T1:213 r6gd/r7gd/r8gd, oltre 60% → T1028:18, 76 OK
40. T1:214 Redis Flex 10-50% → T1010:390 OK
41. T1:226 2.861 GB → T1033:119 OK
42. T1:231 turbopuffer 500 clienti, meno di 20 persone → T1011:193, 199 OK
43. T1:243 KIP-1150 2/3/2026, 9 voti vincolanti → T1035:60 (= T3010:60) OK
44. T1:255-256 500 GB+, 87,58 token/s su 8×L20 → T1019:184, 217, 262 OK; "8 richieste" ERRORE (B4)

**T2 (36 controlli)**
45. T2:34 B200 0,049 / RTX PRO 6000 0,35, 86% → T2020:50 OK ma usato male (M4)
46. T2:35 1,73 / 1,17 / 0,68 $/h → T2020:54, 57; T2021:57, 60 OK
47. T2:38 "Unofficial Deployment" → T2020:25 OK
48. T2:41-42 A100 +9%, H200 +143% → T2031:54, 62 OK
49. T2:42-43 CoreWeave A100 fino al 2029; CoWoS fino al 2027 → T2030:174, 293 OK
50. T2:63 "prefill is compute-bound, decode is memory-bound" → T2002:67 OK
51. T2:64 1.979 TFLOPS FP8 ferme → T2004:137 OK
52. T2:65-66 3,2× e 4,8× → T2005:34 OK (modelli 4B-32B)
53. T2:69-70 Gimlet 300 M$, 3 mld, 392 M$, "billions ... orders" → T2001:60, 63, 71 OK
54. T2:71 ricavi "eight figures" → T2002:75 OK
55. T2:73-74 Rubin 10× → T2030:340 OK
56. T2:78-80 Dynamo 1.0 "heterogeneous worker pools" → T2004:371 OK
57. T2:82-84 Red Hat 3.5 "Not supported", "Technology Preview" → T2029:128, 284-293, 317 OK
58. T2:85-86 citazione MemHA cross-vendor → T2005:34 OK
59. T2:86-87 "design guidance, non prodotto" → T2027:62-64 LETTO AL CONTRARIO (M5)
60. T2:95-96 Modular 250 M$, 1,6 mld, 380 M$, +20-50% → T2032:62, 63, 76 OK
61. T2:99-100 "not the moat", GEAK, Hyperloom, ATOMesh → T2008:286, 311, 316-323 OK
62. T2:105 2,5 ingegneri → T2008:309 OK
63. T2:115 25% (FAQ Spheron) → T2004:368 OK
64. T2:115, 120 39% e 0,89 → 0,54 $/Mtok → T2004:283, 293, 296 OK, ma "representative" (T2004:300) non detto (M5)
65. T2:135 2,86 + 2 × 1,06 $/h → T2004:155, 165 OK
66. T2:153 "can't be slowed" → T2010:127 OK
67. T2:157-158 "cannot be expedited" → T2035:229 OK
68. T2:158-159 quasi metà in ritardo o cancellati → T2036:20 OK
69. T2:159 PJM interrompibili → T2013:155-157 PARZIALE (B6)
70. T2:159-160 Texas 75 MW "kill switch" → T2010:143 OK
71. T2:161-162 "highly portable" → T2014:92 OK
72. T2:165 Aligned/PGE due anni prima con batteria → T2010:151-153 OK (batteria 31 MW, M6)
73. T2:166 GridCARE "hundreds of megawatts" → T2036:43 OK
74. T2:168-169 10-12 mld $/GW-anno; oltre 1 mld $ per un anno su 100 MW → T2036:21, 30; T2035:238, 246 OK
75. T2:175-176 SVP "non-negotiable"; "regulatory fiction" → T2012:166; T2010:138 OK
76. T2:180-181 Emerald Virginia → Illinois, "halfway across the country" → T2012:142, 153 OK
77. T2:188 "curtailment terms ... siting decisions" → T2013:192 OK
78. T2:214-215 100.000 siti, 100 GW, Akamai 4.400 siti → T2023:29, 52 OK
79. T2:218 1,72 contro 0,72 $/Mtok → T2022:119 PARZIALE (B5)
80. T2:247 0,002 $/min, 96% → T2016:115, 128 OK
81. T2:249 da oltre 24 ore a minuti → T2033:81 OK
82. T2:252 Namespace 42 M$ → T2018:62 OK
83. T2:264 3.500 $/mese → T2016:122 OK
84. T2:287 EULA GeForce → T2006:671-672 OK
85. T2:291 Anthropic 2 GW di chip AMD → T2008:35 OK
86. T2:21-23 uscite Python e awk → rilanciate, identiche ai `.out` OK

**T3 (27 controlli)**
87. T3:57-58 minimo di 60 s → T3027:125-126 OK
88. T3:59-60 720 crediti, 2.160 $ a 3 $ → T3025:112 OK
89. T3:60-61 prima o seconda voce di spesa → T3012:97 OK
90. T3:63-64 Parquet nel bucket, query su DuckDB → T3012:154 OK
91. T3:67 0,75 $/h → T3036:129 PARZIALE (B8)
92. T3:68-69 15.129 clienti; 6,232 mld $ → T3033:248 OK; 283 PARZIALE (B9)
93. T3:70, 93-94 piani Keebo Silver/Gold/Diamond → T3029:84-122 OK (aggregatore)
94. T3:80 AUTO_SUSPEND sotto 60 s peggiora → T3025:47 OK
95. T3:82 Iceberg per motori esterni dal 6/2/2026 → T3017:627 OK
96. T3:84-85 Okta → T3024:40-51 CONTESTO DIVERSO (B10)
97. T3:86 79% → T3025:143-144 OK
98. T3:90-91 Greybeam: febbraio, 6-7 cambi, stringa di connessione, 86%, 71-95% → T3012:19-25, 148, 181, 190 OK
99. T3:111-112 50-100 k$, 300 k$, 1-25 M$ → T3012:103 OK
100. T3:118 54% su un account di prova, 80-90% Greybeam → T3036:152, 164 OK (54% su 37 query)
101. T3:177-180 Sentinel data lake GA, 12 anni, federazione dal 1/4/2026 → T3018:32, 124, 133 OK
102. T3:180-181 1.520,40 e 202,20 $/mese → T3020:165, 168 OK ("without compute", B11)
103. T3:206-207 28.000 × 6,75 × 12 = 2.268.000 $ → T3015:47-48 OK (listino 2023)
104. T3:207-208 9 su 10 preoccupati; un quinto con audit → T3006:97, 124 OK
105. T3:211 81% → T3006:113 OK
106. T3:216-218 JAVA_HOME, 99% al primo tentativo → T3034:319-321 OK (venditore Azul)
107. T3:249 HeroDevs oltre 800 aziende, quasi un terzo delle Fortune 100 → T3014:337 OK
108. T3:253-254 HeroDevs 125 M$; Moderne 30 M$, cliente più piccolo 6 sviluppatori → T3004:61; T3011:101, 130 OK
109. T3:262 Copilot e AWS Q usano OpenRewrite → T3011:94-96 OK
110. T3:286, 292-293 5% una volta l'anno; quasi 100 M$ ARR; 7.200-7.300 clienti; 250 M$ a 2 mld → T3022:75, 85, 89, 95 OK
111. T3:303, 307 Amsterdam giugno 2026; 100 M$ in ricerca → T3022:86, 92 OK
112. T3:171, 191 Vega 65 M$, 400 M$, 60 persone → T3005:62, 63, 67 OK
113. T3:29, 318-320 WarpStream 20 M$ e Confluent; "settimo progetto"; Tigris 3 data center; VMware 9 su 10 (Rimini Street); Proxmox importazione live → T3001:89; T3010:97; T3019:92; T3007:95-114; T3031:66 OK

Calcoli rilanciati (contati sopra in 86 e nelle sezioni): `T1_valore.py`, `T1_valore.awk`, `T2_calcoli.py`,
`T2_calcoli.awk`, `T3_snowflake_bi.py`, `T3_snowflake_bi.awk`, `T3_oracle_java.py`: tutte le uscite identiche ai file
salvati. Lo script awk di T3 Oracle manca (M1).

---

## Verdetto per idea

| Idea | Esito della scheda | Verdetto del revisore | Rilievi |
|---|---|---|---|
| T1-A KV cache, cuneo pause degli agenti | debole | **regge con correzioni** (è B scheda 2 del registro; nuovo solo il cuneo) | A1, M1, M2, B1, B2 |
| T1-B GPU come cache dei modelli | debole | **regge con correzioni** (Run:ai lo fa come impostazione; domanda provata da Aegaeon; resta debole) | A2, M2 |
| T1-C HANA dati freddi | debole | **regge con correzioni** (calcolo, citazione NSE, fonte 2021) | M3 |
| T1-D Redis su flash | scartato (AWS) | **regge** | — |
| T1-E vettori su disco | scartato | **regge** | — |
| T1-F Kafka senza dischi | scartato | **regge** | — |
| T1 nota MoE CPU+GPU | scartato | **regge** | B4 |
| T2-A parco GPU misto | debole | **regge con correzioni** (T2027 letto al contrario; numeri Spheron illustrativi; obiezione sul supporto) | M1, M4, M5 |
| T2-B inferenza spostabile per allacci flessibili | debole | **regge con correzioni** (valore = ricavo; 24 mesi da un caso con batteria) | M6, M8 |
| T2-B2 AI grid siti piccoli | debole | **regge** | — |
| T2-C CI senza ricalcolo | scartato come OLIX | **regge con correzioni** (scarto OLIX regge; calcolo al prezzo sbagliato) | M1, M7 |
| T2 GeForce, AMD | lasciate | **regge** | — |
| T2 calcolo inattivo in azienda | non scartato | **regge** (dichiarato non approfondito) | — |
| T2 spostare il calcolo nel tempo | lasciato | **regge con correzioni** (scarto per sola deduzione) | B11 |
| T3-1 Snowflake → DuckDB | debole, migliore del tema | **regge con correzioni** (più debole: result cache, interactive warehouse, configurazione 20-40%) | A3, M8, B8-B10 |
| T3-2 log fuori dal SIEM (Sentinel) | scartato per Sentinel | **regge** (prova T3018) | M8 |
| T3-3 uscire da Oracle Java | scartato come OLIX | **regge con correzioni** (script awk mancante) | M1 |
| T3-4 migrazione con agenti | debole | **regge** (senza calcolo, dichiarato) | — |
| T3-5 pentest con agenti | debole | **regge** | — |
| T3 Kafka, VMware | scartate | **regge** | — |
| T3 egress (Tigris) | scartata | **regge con correzioni** (scarto troppo rapido) | B11 |
| T3 filtri prima del SIEM | scartata | **regge con correzioni** (scarto su fatti non letti) | M8 |

Promozioni troppo generose: nessuna idea è stata promossa a "forte". T3-1 è descritta come "il migliore del mio tema"
senza aver tolto le leve di configurazione (A3). Scarti troppo rapidi: Tigris, filtri SIEM, "spostare nel tempo"
(bassi/medi, nessuno cambia la conclusione).

## Cosa manca (fatti che cambierebbero un verdetto)

- Run:ai GPU Memory Swap (R2001) e Aegaeon (R2003) per T1-B: trovati e letti qui (A2).
- Result cache e interactive warehouse di Snowflake per T3-1 (A3); prezzo degli interactive warehouse **non verificato**
  (R2006 bloccata).
- Per T3-1, **non verificato**: se i clienti con contratti di capacità annuale (crediti prepagati) vedono un risparmio
  in cassa prima del rinnovo. Se no, la "percentuale del risparmio verificato" arriva solo al rinnovo.
- Per T1-A, **non verificato**: se la ritenzione della KV durante le chiamate agli strumenti (Continuum, poi
  rinominato "CacheTTL" secondo il riassunto di una ricerca) è già entrata in vLLM o SGLang. Esiste un fork
  `vllm-continuum` degli autori (solo dal riassunto della ricerca, pagina non letta).

## Verdetto finale

**NON PULITO**: 3 rilievi alti (A1, A2, A3) e 8 medi. Nessun rilievo critico. La conclusione delle tre schede
("nessun candidato forte; deboli: ...") regge con i dati controllati; le correzioni rendono più deboli T1-A, T1-B e
T3-1, non più forti.
