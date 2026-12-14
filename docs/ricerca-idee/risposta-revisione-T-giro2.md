# Risposta alla revisione esterna T1, T2, T3 - giro 2

Data: 14/12/2026. Autore delle schede T1, T2, T3. Revisione a cui rispondo: `revisione-T-giro2.md`.
Nessun commit fatto da me.

Metodo: per ogni rilievo ho prima cercato prove che fosse sbagliato (fonti riaperte alla riga, ricerche nuove, pagine
nuove scaricate con `strumenti/prendi.py`, ID T5001-T5006). Ho dato ragione solo con la prova in mano (file e riga).
Nessun verdetto ritirato.

## 0. Riepilogo

| | Accettati | Accettati in parte | Respinti |
|---|---|---|---|
| Alto (A1) | 1 | 0 | 0 |
| Medi (M1-M4) | 3 (M1, M2, M4) | 1 (M3) | 0 |
| Bassi (B1-B14) | 14 | 0 | 0 |
| Bassi senza riga (2) | 1 (6,232) | 1 (Run:ai: Model Streamer sì; lettura di R2001:239 precisata) | 0 |
| **Totale (21)** | **19** | **2** | **0** |

Nei 2 "in parte" la parte respinta è provata: M3(c) (con motore al secondo il "risparmio per query 80-95%" è già
netto del motore, T3025 riga 119; il costo va tolto solo con la macchina sempre accesa) e R2001 riga 239 (il "2-4
carichi per GPU" è un esempio con "assuming", non un dato su cosa succede di solito).

**Come cambiano i verdetti: nessuno cambia di categoria. Nessuno ritirato.**
- T1-A debole → **debole, più debole**: il cuneo "agenti" è in gran parte già configurazione gratuita di Nvidia
  (priorità per agente in Dynamo + SGLang, TensorRT-LLM) e il TTL è nel programma di Nvidia. Il secondo modo davvero
  indipendente (nuovo) dà il cuneo **circa zero** contro un offload veloce già acceso. Tolto "la più vicina a OLIX".
- T1-B debole → debole; con GPU proprie **circa zero a domanda ferma**.
- T2-A debole → debole; parco già pagato **33-50 k$** l'anno (non 105-210 k$) con +20% di domanda.
- T3-1 debole → debole; "risparmio zero sulle dashboard interne" era l'effetto di un'ipotesi: con motore al secondo
  282-510 $ a noi l'anno per dashboard. "124-514 clienti" ora è un **minimo** sotto ipotesi.
- T3-5 debole → debole, ora con un calcolo: 33-73 clienti per 1 M$ al prezzo di Horizon3 (131-292 al 25%).

**Regola unica delle GPU proprie liberate**, ora uguale in T1-A, T1-B, T2-A (e T2-C per i runner):
- domanda **ferma** → 0 come capacità; al massimo l'energia se la GPU si spegne: 350-700 W [T5005 riga 376] ×
  9,52-14,27 c/kWh [T5006, media USA settembre 2026] = 292-875 $ per GPU l'anno;
- domanda che **cresce** → costo evitato della capacità **nuova**, al prezzo di quella che si comprerebbe davvero:
  lavoro a token (T1-A, T2-A) al costo per token della B200, 4,2-6,3 volte sotto l'H100 [T4007 righe 51-52]; posti per
  modelli piccoli (T1-B) dalla RTX PRO 6000 (0,68 $/h [T2020 riga 57]) alla H100 (1,17 $/h [T2021]).
- Programmi: `calcoli/T1_valore.py` sezione R, `calcoli/T2_calcoli.py` (blocco "REGOLA UNICA"), controlli in
  `T1_valore.awk` e `T2_calcoli.awk`.

**Secondi modi (regola 4):**
| Calcolo | Prima | Ora |
|---|---|---|
| T1-A | `T1_indipendente.awk` A "indipendente" | dichiarato **tetto** (non fa pagare la HBM); **nuovo** `T1_ritenzione.awk`, davvero indipendente (tempo-GPU con costo della HBM, ingressi diversi: R7001, T1001, T1003) |
| T1-B | `T1_indipendente.awk` B | invariato, indipendente |
| T1 controllo | `T1_valore.awk` "secondo metodo indipendente" | dichiarato **controllo aritmetico**; righe B ora con 1,17 $/h e RAM tolta, coincidono con il Python |
| T2-A parco già pagato | awk "metodo diverso" | dichiarato **non indipendente** (stesso modello). Un metodo indipendente vero richiede una misura del guadagno k del mix, che nelle fonti non c'è (Spheron illustrativo [T2004], HMA-Serve "up to" su modelli 4-32B [T2005]); e con g ≤ k il valore non dipende da k |
| T3-5 | nessuno | `T3_pentest.awk`, controllo aritmetico dichiarato (un solo ingresso pubblico) |

Tutti i programmi rilanciati alla fine, uscite identiche ai file salvati (`diff` vuoto, 14 programmi).

File nuovi o cambiati:
- Schede: `temi/T1-olix-memoria-dati.md`, `temi/T2-olix-calcolo-energia.md`, `temi/T3-olix-ricerca-libera.md`.
- Calcoli nuovi: `calcoli/T1_ritenzione.awk` (+ `.out`), `calcoli/T3_pentest.py` (+ `.out`), `calcoli/T3_pentest.awk`
  (+ `_awk.out`).
- Calcoli cambiati (e uscite rifatte): `T1_valore.py`, `T1_valore.awk`, `T1_indipendente.awk` (solo commento),
  `T2_calcoli.py`, `T2_calcoli.awk`, `T3_snowflake_configurato.py`, `T3_snowflake_configurato.awk`,
  `T3_snowflake_bi.py`, `T3_snowflake_bi.awk` (6,23; uscite invariate).
- Fonti nuove: T5002 (Dynamo v1.0.1, SGLang per agenti), T5003 (Dynamo v1.7.1, ultima versione, pagina agentic),
  T5004 (TensorRT-LLM, priorità dei blocchi), T5005 (scheda Nvidia H100), T5006 (EIA, prezzi dell'elettricità).
  Vuota: T5001 (forum vLLM: solo il titolo, pagina fatta in JavaScript).

---

## 1. Rilievo alto

### A1. T1-A: il cuneo "pause degli agenti" è già in Nvidia Dynamo - **ACCETTATO**
- Difesa cercata:
  - Il TTL non è in produzione: ultima versione di Dynamo (v1.7.1) "`nvext.cache_control` is not a supported
    cache-pinning request extension" e "TTL or per-token-range retention directives are future API work" [T5003 righe
    72, 124]. La versione sperimentale di v1.0 era "available on development branches only", spenta di default
    (`SGLANG_HICACHE_MAX_PINNED_RATIO` = 0) e con TTL "clamped to [300, 3600] seconds. You cannot pin for less than 5
    minutes" [T5002 righe 115, 257-259]: troppo grossolana per pause di 2-30 s [R7001 riga 309].
  - vLLM: la priorità nella ritenzione della KV non risulta unita [solo ricerca: il forum vLLM dice che la priorità
    oggi cambia solo l'ordine di esecuzione; pagina T5001 scaricata vuota, quindi non verificato].
  - La priorità non è un TTL deciso dal costo (come Continuum, T1031).
- Perché non basta (prove):
  - La priorità per agente è **configurazione gratuita oggi**: SGLang `--enable-priority-scheduling` e
    `--radix-eviction-policy priority`, "Evicts lowest-priority leaf nodes first" [T5002 righe 43-79]; "The supported
    production path is priority-driven" [T5003 riga 125].
  - TensorRT-LLM ha priorità per intervalli di token con durata (`TokenRangeRetentionConfig`, `decode_duration_ms`)
    [T5004 righe 376-448]: è già un TTL per blocchi, gratis.
  - Il TTL calcolato "as the product of how many times a block is expected to be reused and the time between those
    requests" Nvidia l'ha già provato con il NeMo Agent Toolkit [R7002 riga 183].
  - Il mio secondo modo nuovo (`T1_ritenzione.awk`) dice che contro un offload veloce (35 GB/s, T1001 riga 40) tenere
    la KV in HBM conviene solo per pause sotto 1,7 s: per pause di 2-30 s **s = 0%**. Con offload lento (4 GB/s) 0-66%.
- Correzione (T1-A): R7001, R7002, T5002-T5004 in regola severa, difensore, (1), (4); prova che decide con il quarto
  modo (SGLang in Dynamo con priorità per agente; se arriva entro il 10% di Continuum, il cuneo è configurazione e
  cade); esito "debole, più debole: il cuneo è in arrivo come funzione gratuita di Dynamo".
- "La più vicina a OLIX": **tolta**. Non regge: A, B, C hanno ognuna un buco stretto e nessuna è chiaramente sopra.
  Resta scritto che la prova di A è la più economica (30-80 $).
- Non chiudo l'idea: oggi il TTL in produzione non c'è e per vLLM la priorità non risulta (solo ricerca). Che Nvidia ci
  lavori prova la domanda.

---

## 2. Rilievi medi

### M1. GPU proprie contate al costo pieno in T1-A e T1-B - **ACCETTATO**
- Difesa cercata: per chi **affitta** il prezzo pieno è giusto (si smette di pagare l'ora). Ma il cliente di T1-B è
  "chi ha GPU proprie" e T1-A lo include: per loro vale il rilievo. 1,17 $/h è "Large-hyperscaler-volume ownership
  TCO" [T4007 riga 45]: comprende l'acquisto, che è già fatto.
- Prova: è la stessa logica che avevo accettato per T2-A (T2: "con g = 0 il valore è 0").
- Correzione: regola unica (sopra) in T1-A, T1-B, T2-A; l'energia l'ho cercata e trovata (T5005, T5006).
  - T1-A, GPU propria: domanda ferma 29-438 $ l'anno (a noi 7-109 $); domanda che cresce 163-1.220 $ (a noi 41-305 $).
  - T1-B, uso 5%: domanda ferma da -513 a 5.320 $ (la RAM in più può costare più dell'energia); domanda che cresce
    39.142-89.687 $ (a noi 9.785-22.422 $).
  - T2-C: scritto "zero se le macchine proprie restano accese" (scheda, (3) ed esito).

### M2. T2-A: crescita evitata valutata al prezzo H100 - **ACCETTATO**
- Difesa cercata: per chi ricompra H100 il prezzo H100 sarebbe giusto; ma la scheda stessa dice che chi cresce compra
  GPU nuove (`T2_calcoli.py`: "chi deve CRESCERE compra GPU nuove").
- Prova e calcolo (`T2_calcoli.py`): 128 H100, g = 20%, k ≥ 20%: 209.904 $ / 6,3 - / 4,2 = **33.318-49.977 $ l'anno,
  a noi 8.330-12.494 $** (il revisore aveva 32-50 k$ con 6,5: vedi B1). g = 50%, k = 64%: 83-125 k$.
- Correzione: T2-A (3) ed esito (c). Esito invariato (debole), motivo (c) rafforzato.

### M3. T3-1, cliente configurato: ipotesi che decidono - **ACCETTATO IN PARTE**
- (a) **Accettato.** T3025 righe 113-119 usa proprio il motore al secondo (0,25 $/CU-ora): 21.120 query × 4 s =
  23,47 CU-ora = 5,87 $/mese. Rifatto (`T3_snowflake_configurato.py` e `.awk`): dashboard interna, dati ogni 5 min,
  **a noi 282-510 $ l'anno** (1-4 CU; il revisore 334-510 con 1 CU); esterna 0,2 query/min 801-1.238 $ (prima 0).
  "Zero" era l'effetto dell'ipotesi della macchina sempre accesa: scritto così.
- (b) **Accettato.** T4002: "does not guarantee that Snowflake reuses the query results". Aggiunto rho (quota servita
  davvero dal cache): con rho 50% le dashboard con dati ogni ora o una volta al giorno danno 107-268 $ a noi l'anno,
  con rho 0% 282-510 $. Scritto che rho = 100% era un'ipotesi favorevole a Snowflake.
- (c) **In parte.** Respinto: con motore al secondo il "risparmio per query 80-95%" è già netto del costo del motore
  ("reducing costs by over 95%" con fatturazione al secondo, T3025 riga 119), quindi A' non va ridotto; e la parte
  "dashboard interne = 0" cade con (a). Accettato: con la macchina sempre accesa va tolta (6.480 $ l'anno): cliente da
  100 k$ 324-6.455 $ a noi (il revisore 324 $ nel caso basso: coincide), 155-3.086 clienti per 1 M$.
- Correzione: tabella nuova in T3-1 con i due motori e i tre rho; "124-514" scritto come **minimo** sotto ipotesi.
  Verdetto invariato (debole).

### M4. Secondi modi non indipendenti - **ACCETTATO**
- Difesa cercata per T1-A: il modello di `T1_indipendente.awk` è diverso dalla formula; ma non fa pagare la HBM
  durante la pausa (righe 26-33), cioè il compromesso di Continuum (T1031 "selectively pins"). Non regge come stima.
- Difesa cercata per T2-A: nessuna. `T2_calcoli.awk` righe 20-32 usa capacità × (1+k), stessi k, g e prezzi.
- Correzione:
  - T1-A: nuovo `T1_ritenzione.awk` (vedi A1). **I due modi non danno lo stesso ordine di grandezza**: 5-60% (tetto)
    contro 0% (offload veloce) - 66% (offload lento). Scritto nella scheda; tolto "stesso ordine di grandezza".
  - T2-A: dichiarato "controllo", non indipendente, con il motivo (manca un ingresso indipendente per k; con g ≤ k il
    valore non dipende da k).

---

## 3. Rilievi bassi

| # | Esito | Prova | Correzione |
|---|---|---|---|
| B1 | accettato | T4007 riga 52 "6.3×"; riga 53 "83% lower" = 5,9×; un solo modello (Qwen 3.5 397B) | "4,2-6,3 volte, su un modello grande" in T2:42, :82 e programma |
| B2 | accettato | T2012 riga 247 = newsletter; titolo a riga 257, data riga 260; riga 258 "appears to be discriminatory" | T2 con riga 257 e "indebolisce la prova PJM"; la risposta del giro 1 (riga 193) resta com'era, corretta qui |
| B3 | accettato | R2005 riga 725 | riga 725 (in T3 ora citata) |
| B4 | accettato | R2005 riga 90 ("Alerting and selective agentic AI workloads"), riga 499 ("You can query any table without attaching it") | citazione attribuita bene; tolto il limite delle 100 tabelle |
| B5 | accettato | T2016 righe 105, 110 | "rinviata" anche in T2-C (3) |
| B6 | accettato | 236.520/89.687 = 2,6; 307.476/89.687 = 3,4; /69.189 = 3,4-4,4 | rapporti corretti nell'esito di T1-B (e con la regola nuova: 2,6-7,9) |
| B7 | accettato | `T1_valore.awk` riga 1 e righe B | commento "controllo aritmetico"; righe B con 1,17 $/h e RAM tolta: ora coincidono con il Python |
| B8 | accettato | T4007 riga 45, T2021 riga 45 | "costo di possesso da grande compratore; un piccolo paga di più" in T1-A, T1-B, regola R |
| B9 | accettato | T1008 riga 38 "tiered pricing model ... the cheaper the unit cost" | T1-C: 206-220 $/GB è una media, numeri alti |
| B10 | accettato | R2003 riga 33 "Hugging Face now hosts over one million models" | T1-B: "catalogo mondiale" |
| B11 | accettato | orari dei file: `.awk` 02:02, `_awk.out` 01:40 (verificato con `ls --time-style=full-iso`) | T3: "ricostruito" |
| B12 | accettato | T3022 righe 85, 95 | calcolo fatto: `T3_pentest.py` (13.699-13.889 $ per cliente; 33-73 o 131-292 clienti per 1 M$) |
| B13 | accettato | giro 1: controlli 59, 69, 79 con errori | T2: tolto "tutti OK", scritto quali |
| B14 | accettato | T2036 riga 21 "defers" | T2-B e programma: "rinviati, non persi"; la tabella è un tetto molto alto |

Bassi senza riga:
- `T3_snowflake_bi.py` righe 21 e 71 (e `.awk` riga 16) con 6,232: **accettato**, ora 6,23 [T3033 riga 283];
  uscite rilanciate, invariate (effetto sotto l'arrotondamento).
- T1-B, Model Streamer: **accettato**, ma le righe giuste sono T4004 170-179 (non 96-116): "integrated upstream" in
  vLLM con `--load-format runai_streamer`; aggiunto alla regola severa. R2001 riga 239: **precisato** e aggiunto al
  difensore: dice "assuming each GPU is shared between 2-4 workloads" in un esempio di dimensionamento, e che la RAM
  per lo swap è "limited"; è un limite di Run:ai a favore del buco, non un dato su cosa fanno di solito i clienti.

Nota sul compito (revisore, riga 17): l'errore "T3-3 debole" è nel riassunto dato al revisore, non nella scheda: T3
idea 3 resta "scartata come OLIX" (T3:293), idea 4 debole. Nessuna correzione nelle schede.

---

## 4. Cosa non ho potuto verificare (nuovo)

- Se vLLM ha già la priorità nella ritenzione della KV (forum vuoto, T5001; solo ricerca dice di no).
- Perché il TTL sperimentale di Dynamo v1.0 (T5002) non c'è nell'ultima versione (T5003): tolto o rinviato.
- Velocità di prefill di un 8B su H100 e token per turno (ipotesi in `T1_ritenzione.awk`).
- Consumo reale di una H100 spenta o ferma nel server (uso il TDP della scheda) e prezzo dell'energia fuori USA.
- Il rapporto B200/H100 per token sui modelli piccoli (T4007 misura un solo modello grande).
- rho (riuso vero del result cache di Snowflake); mediana dei ricavi per cliente di Horizon3.

## 5. Cosa non ho fatto

- Nessun commit, nessuna spesa, nessun contatto. Non ho toccato la risposta del giro 1 (le correzioni che la
  riguardano, B2 e B3, sono scritte qui).
