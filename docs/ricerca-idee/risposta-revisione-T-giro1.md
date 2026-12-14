# Risposta alla revisione esterna T1, T2, T3 - giro 1

Data: 14/12/2026. Autore delle schede T1, T2, T3. Revisione a cui rispondo: `revisione-T-giro1.md`.
Nessun commit fatto da me.

Metodo: per ogni rilievo ho prima cercato prove che fosse sbagliato (fonti riaperte, contesto riletto, pagine filtrate
rilette con le righe corte riunite alle frasi, nuove fonti scaricate con `strumenti/prendi.py`, ID T4001-T4007). Ho dato
ragione al revisore solo con la prova in mano (file e riga).

## 0. Riepilogo

| | Accettati | Accettati in parte | Respinti |
|---|---|---|---|
| Alti (A1-A3) | 1 (A1) | 2 (A2, A3) | 0 |
| Medi (M1-M8) | 6 | 2 (M4, M7) | 0 |
| Bassi (B1-B11) | 11 | 0 | 0 |
| Bassi senza riga (3) | 2 | 0 | 1 (T3 idee 4 e 5 senza calcolo) |
| **Totale (25)** | **20** | **4** | **1** |

Nei 4 "in parte" la parte respinta è dimostrata con una fonte: M4 (il rapporto 1,9× del revisore mescola due tracce
diverse: sulla stessa traccia l'H100 costa 4,2-6,5 volte la B200, T4007), M7 (0,002 $/min è anche il prezzo del runner
ospitato da 1 core, T2016:137; il valore era sottostimato per i runner a più core, non sbagliato in assoluto), A2 (Run:ai
non è solo "a pagamento": dal 13/10/2026 è open source, T4004, e lascia all'amministratore la scelta di dove mandare le
richieste, R2001), A3 (il result cache è acceso di default, T4002, quindi è già nella bolletta; gli interactive
warehouse hanno un minimo fatturato di 1 ora, R2005).

**Come cambiano i verdetti: nessuno cambia di categoria.**
- T1-A debole → debole **solo per il cuneo "agenti"** (la base è B scheda 2 del registro); valore per GPU propria 2,6-3,3
  volte più basso.
- T1-B debole → **debole, più debole**: il problema è provato (Aegaeon), ma la soluzione è un'impostazione di Run:ai,
  ora open source.
- T1-C debole → debole; per i clienti Runtime il valore è piccolo (479-5.990 $ l'anno a noi).
- T2-A debole → **più debole** (numeri Spheron illustrativi; zero sul parco già pagato se la domanda non cresce;
  obiezione sul supporto). T2-B debole → debole (anticipo di 2 anni solo con batteria; ricavi lordi). T2-C scartata
  come OLIX → regge; valore per cliente più alto (2.100-57.750 $ l'anno a noi, tetto).
- T3-1 debole → **più debole**: per un cliente già configurato il risparmio è 0 sulle dashboard interne; resta solo
  sulle dashboard date ai clienti 24/7, dove Snowflake vende gli interactive warehouse (prezzo non verificato).
  Tolto "il migliore del tema".
- Scarti rapidi riportati a **"non verificato / da approfondire"**: Tigris (egress), filtri prima del SIEM, "spostare
  il calcolo nel tempo".

File nuovi o cambiati:
- Schede: `temi/T1-olix-memoria-dati.md`, `temi/T2-olix-calcolo-energia.md`, `temi/T3-olix-ricerca-libera.md`.
- Calcoli nuovi: `calcoli/T1_indipendente.awk` (+ `.out`), `calcoli/T3_snowflake_configurato.py` (+ `.out`),
  `calcoli/T3_snowflake_configurato.awk` (+ `_awk.out`), `calcoli/T3_oracle_java.awk`.
- Calcoli cambiati: `calcoli/T1_valore.py` (+ `.out`), `calcoli/T2_calcoli.py` (+ `.py.out`), `calcoli/T2_calcoli.awk`
  (+ `.awk.out`).
- Fonti nuove: T4001 (CDW, RAM DDR5 64 GB), T4002 (Snowflake, persisted query results), T4004 (Nvidia, Run:ai open
  source), T4005 (GitHub, listino runner), T4007 (InferenceX B200 contro H100). Bloccate: T4003 (blog SAP su NSE, 403),
  T4006 (GitHub BuildXL, 403). Rilette per intero da me: R2001, R2003, R2005 (scaricate dal revisore).

---

## 1. Rilievi alti

### A1. T1-A è già nel registro - **ACCETTATO**
- Difesa cercata: il cuneo "ritenzione durante le pause degli agenti" (Continuum, T1031) non è nella scheda B2 del
  registro; la prova con la regola severa (T1015, T1001, T1016) è nuova.
- Prova: `git show origin/claude/agenti:docs/ricerca-idee/temi/B-gpu-inferenza.md` righe 106-133: "Scheda 2: cache KV
  su CPU/SSD per chi fa girare modelli aperti sulle proprie GPU", Tensormesh 24,5 M$, LMCache 15x, Dynamo KVBM gratis,
  "Esito: candidato debole". Le istruzioni (`istruzioni-giro-olix.md`, "Cosa NON riproporre") chiedevano di dirlo.
- Correzione: T1-A ora apre con "Già nel registro"; il verdetto "debole" vale solo per il cuneo; sintesi aggiornata.
- Ricerca aggiuntiva: Continuum non risulta unito a vLLM (solo un fork degli autori, `vllm-continuum`, e rinomina
  "CacheTTL", dai soli risultati di ricerca): resta "non verificato".

### A2. T1-B: Run:ai lo fa come impostazione; la domanda è provata - **ACCETTATO IN PARTE**
- Accettato, con prova:
  - R2001 (letta per intero): "GPU memory swap feature enables you to load multiple models to a single GPU ... the
    rest of the models are swapped-out to the CPU memory"; si accende con `global.core.swap.enabled`,
    `gpuResourceOptimization.swapEnabled`, `cpuSwapMemorySize`; "warm start ... a fraction of a second to a few
    seconds". Per chi ha Run:ai è configurazione.
  - R2003 (letta per intero): "over 90% of models see infrequent use ... reserve at least one inference instance per
    model"; Aegaeon in Model Studio, fino a 7 modelli per GPU, "reducing GPU consumption by 82%". Il problema è provato.
  - Registro, B scheda 3 (righe 138-161): Run:ai e Automat-it (54 modelli su una GPU) già citati. Non l'avevo detto.
- Respinto in parte, con prova:
  - "Run:ai a pagamento": T4004 (Nvidia, 13/10/2026, letta per intero): "NVIDIA is releasing the full platform as open
    source", "No paid NVIDIA Run:ai subscription ... is required for the Community Product". Il rilievo va quindi
    **oltre** quanto scritto dal revisore: la soluzione può essere anche gratis. Che il GPU Memory Swap sia nella parte
    open source non è scritto in T4004: non verificato.
  - "Togliere 'regolatore per una flotta non trovato'": R2001 dice "Using an application load balancer, the
    administrator can control to which server each inference request is sent" e "it is important to evaluate whether
    memory swapping is suitable". Run:ai fa lo swap, non la regola su quale modello mettere dove. Ho tolto "non trovato"
    e scritto "esiste in parte".
  - "Domanda provata": è provato il **problema** (Aegaeon), non che un cliente paghi un terzo (Aegaeon è interno ad
    Alibaba; Run:ai ora è gratis). Punto 4 scritto così.
- Correzione: T1-B riscritta (vicinanza a B scheda 3, punti 1 e 4, regola severa, difensore, (1), (2)); esito "debole,
  più debole di prima".

### A3. T3-1: tre leve di configurazione ignorate - **ACCETTATO IN PARTE** (accettato nella sostanza)
- Accettato: la regola severa e il calcolo partivano da un cliente non configurato (Metodo B con 720 ore "sempre
  acceso", che T3025 riga 112 chiama "A more common scenario", non quello ben gestito).
- Difesa trovata, con prova (precisa il rilievo, non lo smentisce):
  - Result cache: T4002 (documentazione Snowflake, letta per intero): vale solo se "The new query matches the
    previously executed query exactly", "The table data contributing to the query result has not changed", e anche
    "The table's micro-partitions have not changed"; "By default, result reuse is enabled". Quindi il result cache è
    **già dentro la bolletta di oggi**: nel Metodo A (dall'alto) non va tolto una seconda volta. Toglie però le
    dashboard che rileggono la stessa vista su dati caricati di rado (Metodo B).
  - Interactive warehouse: R2005 (riletta per intero): minimo AUTO_SUSPEND 3600 s (riga 237), "minimum billable period
    ... is one hour" (riga 745), query oltre 5 s rimandate a un warehouse normale (riga 385), massimo 100 tabelle in
    cache (riga 499). Per le dashboard usate poco costano **di più**; per le dashboard date ai clienti 24/7 sono la
    risposta di Snowflake (righe 81-90, "low cost per query"; riga 721: leggono anche le tabelle normali senza copia).
    Prezzo non verificato (R2006 bloccata, ricerca senza risultato).
- Calcolo rifatto (`T3_snowflake_configurato.py`, formule; `T3_snowflake_configurato.awk`, simulazione evento per
  evento della fatturazione; uscite identiche entro l'1% dopo aver corretto un mio errore trovato proprio dal confronto):
  - dashboard interna (esempio T3025: 10 query × 4 s ogni 5 minuti, 8 h × 22 giorni): dati ogni 5 min → a noi 0-132 $
    l'anno; dati ogni ora o una volta al giorno → **0**;
  - dashboard ai clienti 24/7, filtri diversi: 0,2 query/min → 0; 1 → 1.213-2.630 $; 5 → 2.679-4.829 $;
    20 → 4.140-7.020 $ a noi l'anno per dashboard;
  - Metodo A' (togliendo prima il 20-40% della configurazione, T3025:45): cliente da 100 k$ 1.944-8.075 $ a noi l'anno
    (prima 3.240-10.094); 124-514 clienti per 1 M$ (prima 100-300).
- Correzione: regola severa di T3-1 con le tre leve; nuovo calcolo; esito "più debole"; tolto "il migliore del tema".
- Ricerca aggiuntiva (regola 5): T3-1 è vicina a D-6 e K3-B del registro (ramo `origin/claude/agenti`, `temi/D-*.md`
  righe 222-236; `temi/K3-*.md` righe 199-230, che già proponeva "una copia locale (DuckDB)"). Ora scritto nella scheda,
  con cosa c'è di nuovo.

---

## 2. Rilievi medi

### M1. Il secondo modo spesso è lo stesso conto - **ACCETTATO**
- Difesa cercata: per Oracle Java l'unico ingresso pubblico è il listino (T3015; il listino PMI T3016 è bloccato):
  un metodo con ingressi diversi non esiste. Lo dichiaro, ma il rilievo (script mancante) è giusto.
- Prova: `ls calcoli/T3_oracle*` prima della correzione: solo `.py`, `.out`, `_awk.out`.
- Correzioni:
  - T1: nuovo `T1_indipendente.awk` (simulazioni, non formule). A: ricava la quota di lavoro tolta simulando sessioni
    di agenti (s = 5-60% contro un motore con offload già configurato; a 1,17 $/h 559-6.193 $ per GPU l'anno, stesso
    ordine del primo modo, 1.025-5.125 $). B: simulazione minuto per minuto con raffiche; ha trovato che la formula
    sopravvalutava i casi a uso basso (uso 5%: servono 3 GPU, non 1). `T1_valore.awk` resta solo come controllo
    aritmetico, dichiarato.
  - T2: tolto "coerente"; il conto per token è dichiarato "non è una conferma". Nuovo metodo indipendente per il parco
    già pagato (simulazione mensile in awk contro formula in Python). Idea C: dichiarato che awk usa la stessa formula.
  - T3: salvato `T3_oracle_java.awk`, rilanciato, uscita identica (`diff` vuoto) a `T3_oracle_java_awk.out`.

### M2. Prezzo GPU sbagliato per chi ha GPU proprie; RAM non sottratta - **ACCETTATO**
- Difesa cercata: il cliente di T1-A include anche "GPU affittate" (riga 47 della vecchia scheda), quindi l'affitto non
  era sbagliato per tutti; ma per T1-B il cliente è "chi ha GPU proprie" (riga 121).
- Prova: T2021 riga 57, "H100 $1.17/chip/hr" (possesso). Prezzo RAM: T4001 (CDW, 14/12/2026), DDR5 64 GB RDIMM
  3.066,99 $ = 47,9 $/GB.
- Correzione (`T1_valore.py`): righe a 1,17 $/h in A e B; in B sottratti 7.667 $ di RAM (2.556 $ l'anno in 3 anni).
  T1-B uso 5% con GPU proprie: 89.687 $ l'anno (a noi 22.422 $) invece di 236.520-307.476 $. Affitto lasciato solo
  per chi affitta.

### M3. T1-C: calcolo contro la scheda, citazione NSE sbagliata, fonte del 2021 - **ACCETTATO**
- Difesa cercata: JNC compare (è l'autore di T1008, riga 26: "JNC have observed..."), quindi non è inventato; ma non
  è scritto che JNC lavori a quota del risparmio.
- Prova: `grep -i -E "native storage|advisor|loadable" T1025` vuoto; T1008 riga 35 dice "usually covers most of the SAP
  software you own", non "più comune"; URL di T1008 del 7/12/2021; `grep JNC T1006` vuoto; T1022 riga 146
  "ASSUMPTIONS". Tentata la lettura di una pagina su NSE: T4003 bloccata (403).
- Correzione: NSE segnato "[solo ricerca, pagina non letta]" e tolto dalla regola severa (che ora si regge su
  archiviazione SAP + SNP, T1025); tolti "più comune" e "JNC a quota"; segnata la data 2021; calcolo C diviso: Runtime
  (solo RAM: a noi 479-5.990 $ l'anno), Enterprise (supporto sui GB tolti, se SAP lascia ridurli: a noi
  10.312-82.500 $), TCO SNP solo come tetto del venditore.

### M4. T2, fatto di cornice: il confronto non è nuovo contro vecchio - **ACCETTATO IN PARTE**
- Accettato: T2020 riga 50 confronta B200 e RTX PRO 6000 (HBM contro GDDR, stessa generazione).
- Respinto, con prova: il rapporto "circa 1,9 volte" del revisore mette insieme T2021 (traccia agentica fp8) e T2020
  (traccia 8k/1k fp4). Sulla **stessa** traccia e la stessa pagina, T4007 (InferenceX B200 contro H100, letta per
  intero): "$0.013 for B200 and $0.054 for H100" a 71 tok/s/utente; "B200 costs $0.014 ... H100 costs $0.091" a 123;
  "$0.022 ... versus $0.13" a 176. L'H100 costa 4,2-6,5 volte la B200. La cornice "il nuovo vince di molto" regge.
- Correzione: cornice riscritta con le due frasi separate (nuovo contro vecchio: T4007; HBM contro GDDR: T2020); stessa
  avvertenza "Unofficial Deployment" anche per T4007; `T2_calcoli.py` stampa le due contro-prove.

### M5. T2-A: T2027 letto al contrario, Spheron illustrativo, supporto, parco già pagato - **ACCETTATO**
- Difesa cercata per il supporto: nessuna fonte su clienti OpenShift che installano componenti non supportati.
- Prove: T2027 righe 62-64 ("Heterogeneous prefill-decode (PD) inference is now in production"; "design guidance" è
  riferito al proprio articolo); T2004 riga 300 ("throughput numbers are representative. Actual results vary") e riga
  273 (1.000 req/h × 512 token ≈ 142 token/s, contro 3.200-4.800 riportati); T2029 riga 291 ("Not supported").
- Correzioni: lettura di T2027 corretta; numeri Spheron "illustrativi, non misure"; obiezione sul supporto aggiunta;
  nuovo calcolo sul parco già pagato: con domanda ferma il valore è **0**; con +20% di domanda 105-210 k$ l'anno a TCO
  per 128 H100 (formula), 97-356 k$ (simulazione mensile su 3 anni).

### M6. T2-B: ricavo e non margine; 24 mesi con batteria - **ACCETTATO**
- Difesa cercata: T2010 riga 151 chiama il caso PGE "software-driven flexibility", ma lo strumento è "a 31 MW battery":
  il software comanda una batteria, non sposta il calcolo. Non salva il caso.
- Prova: T2036 righe 21 e 30 (0,7-0,9 mld $ per GW-mese con utilizzo 80-90%).
- Correzione: `T2_calcoli.py` usa 0,7-0,9 mld $ per GW-mese (ricavi di mercato -10/-20%); tutto etichettato "ricavi
  lordi"; 24 mesi solo come "caso con batteria"; a noi 0,04-0,9 M$ per sito a 6 mesi.

### M7. T2-C: minuti valutati al prezzo sbagliato - **ACCETTATO IN PARTE**
- Respinto in parte, con prova: 0,002 $/min non era solo la tassa ritirata. T2016 riga 137: "The cheapest standard
  GitHub hosted runners using a 1-core Linux system come in at the same price as $0.002 per minute", e il programma lo
  diceva già ("al runner ospitato da 1 core (stesso prezzo)"). Era un prezzo di macchina, ma solo per 1 core.
- Accettato: i runner reali hanno più core; T4005 (listino GitHub, letto per intero): Linux 2 core 0,006, 4 core
  0,012, 8 core 0,022 $/min. Il valore era sottostimato fino a 11 volte.
- Correzione: calcolo rifatto per 1-8 core (tetto per i runner propri): risparmio 8.400-231.000 $ l'anno, a noi
  2.100-57.750 $; tolto "il valore per cliente è piccolo"; lo scarto come OLIX regge (manca la risorsa scarsa).

### M8. Pagine filtrate e fatti "solo ricerca" che reggono verdetti - **ACCETTATO**
- Pagine filtrate rilette per intero con le righe corte riunite alle frasi (script in scratchpad, non salvato nel
  repo perché è solo un aiuto di lettura): T3018, T3034, T2010, T2012, T2013, T2033. Esito: **nessun fatto usato è
  smentito**; trovati fatti nuovi: T3018 riga 114 (firewall e proxy "best suited for data lake tier") e 183 (query sul
  lake a pagamento); T2013 righe 178-179 (sviluppatori disposti ad accettare interruzioni per avere potenza prima);
  T2012 riga 247 (titolo: FERC ha respinto gran parte del piano di PJM, 12/10/2026, articolo non letto); T2033 riga 82
  ("You can check out BuildXL on GitHub"). T3017: ricontrollata solo la riga usata (627) e il contesto.
- Conteggi separati nelle intestazioni di T2 e T3 (tutte le righe / filtrate poi rilette / solo filtrate).
- Fatti "solo ricerca" che reggevano decisioni:
  - filtri prima del SIEM: scarto riportato a **"non verificato, da approfondire"**;
  - controlli di accesso Snowflake in DuckDB: ora "[deduzione]", non più "blocco";
  - NSE (T1-C): segnato "solo ricerca" e tolto dalla regola severa (M3);
  - sostenitori di llm-d: segnati "solo ricerca", non reggono verdetti;
  - 1,7 ore (Duke): tolto, sostituito da un'ipotesi dichiarata;
  - BuildXL su GitHub: ora con fonte letta (T2033 riga 82); licenza non verificata (T4006 bloccata).

---

## 3. Rilievi bassi

| # | Esito | Prova | Correzione |
|---|---|---|---|
| B1 | accettato | T1003 riga 432: solo "vLLM uses 62.5-KB page in Llama-3.1-8B-Instruct" | "16 token e un layer" segnato [deduzione] |
| B2 | accettato | T1003 righe 1318-1325: "prefill delay on B200 machines" | aggiunto "su B200" |
| B3 | accettato | T1030 riga 165: "tens of thousands" | tolto 23.000 |
| B4 | accettato | T1019 righe 242, 254: `--max-running-requests 40`, `--num-prompts 1000` | tolto "8 richieste" |
| B5 | accettato | T2022 riga 119: "8x H200 cost $0.72"; riga 175: 8× H100 a 0,76 $ | scritto contro chi (H200, e H100 a 0,76) |
| B6 | accettato | T2013 riga 157: "is moving toward" | "si sta orientando a" (+ titolo FERC, T2012:247) |
| B7 | accettato | T1 e T3 al 25% | T2 portato al 25% (Python e awk rilanciati) |
| B8 | accettato | T3036 riga 129: "flat $0.75/hr" | "ipotesi del blogger" |
| B9 | accettato | T3033 riga 283: "$6.23 billion" | 6,23 |
| B10 | accettato | T3024 riga 49: "shift some data pre-processing tasks upstream of the warehouse" | Okta descritto come pipeline, non dashboard |
| B11 | accettato | T3020 riga 168: "(without compute)"; Tigris e "spostare nel tempo" scartati per sola deduzione | "senza il costo delle query"; Tigris e "spostare nel tempo" → "non verificato, da approfondire" |

Bassi senza riga:
- Keebo letta da un aggregatore (T3029): **accettato**, scritto nell'esito di T3-1 e in "Cosa non ho potuto
  verificare".
- T2-C senza sezioni (1) e (2): **accettato**, aggiunte con le fonti già lette (T2019, T2018, T2033).
- T3 idee 4 e 5 senza calcolo: **respinto**. Il calcolo manca perché manca l'ingresso pubblico, ed è dichiarato con
  il motivo: HeroDevs "Get a Custom Quote" (T3014 riga 416); tariffe pentest UE solo da pagina bloccata (T3023,
  HTTP 403). Un calcolo con un prezzo inventato violerebbe CLAUDE.md ("ogni calcolo ... fatto da un programma salvato
  con i dati").

---

## 4. "Cosa manca" del revisore

- Run:ai e Aegaeon: letti e usati (A2).
- Result cache e interactive warehouse: letti e usati (A3); prezzo interactive warehouse **non verificato**.
- Clienti Snowflake con crediti prepagati: **non verificato**, aggiunto in T3 "Cosa non ho potuto verificare".
- Continuum in vLLM: **non verificato** (solo risultati di ricerca: fork degli autori, rinomina "CacheTTL").

## 5. Nota sui programmi

Tutti i programmi sono stati rilanciati alla fine e le uscite coincidono con i file salvati (`diff` vuoto). Le due
simulazioni awk usano un generatore di numeri casuali scritto nel programma (Park-Miller), perché `srand()` di mawk
1.3.4 qui dava risultati diversi a ogni lancio.

## 6. Cosa non ho fatto

- Non ho riletto per intero T2002, T2003, T2016, T2018, T2023, T2025, T2032, T2035, T3030, T3031, T3035 (lette con
  filtro): i fatti presi da queste li aveva già ricontrollati il revisore nel contesto, e nessuno regge da solo un
  verdetto. Sono contate a parte nelle intestazioni.
- Nessuna spesa, nessun contatto, nessun commit.
