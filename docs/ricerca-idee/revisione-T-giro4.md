# Revisione esterna delle schede T1, T2, T3 - giro 4 (14/12/2026)

Revisore: istanza di Claude nuova, esterna alle schede. Ruolo: trovare errori, non confermare.
Niente modifiche alle schede, niente commit. Lette: `revisione-T-giro3.md`, `risposta-revisione-T-giro3.md`, le parti
nuove "(giro 3)" delle tre schede (T1 per intero), tutti i calcoli T1_*, T2_*, T3_* (rilanciati), le fonti citate dalle
parti nuove (RG002, RG003, RG004, RD001-RD003, T2030, T3022 e le vecchie usate dai numeri).

Fonti nuove scaricate con `prendi.py` (prefisso RN):
- **RN001** blog vLLM "Inside vLLM's New KV Offloading Connector" (8/1/2026);
- **RN002** guida vLLM "KV Offloading Usage Guide" (ultima versione);
- **RN003** pagina KVBM "latest" di Dynamo: **pagina non trovata** (rimanda alla v1.4.2);
- **RN004** Dynamo, "Native KV Offloading" per vLLM (ramo dev);
- **RN005** LMCache, "Configuring LMCache";
- **RN006** LMCache, "Layerwise KV Transfer" (modo "in-process", segnato deprecato);
- **RN007** Dynamo v1.4.2, "KVBM design";
- **RN008** LMCache, "Async Loading".
Ricerche WebSearch: 5 (LMCache pipelining; vLLM OffloadingConnector asincrono; Dynamo KVBM onboarding; LMCache
`use_layerwise`; LMCache async loading).

## In breve

- **Calcoli: 18 programmi rilanciati (`python3 -I`, `mawk 1.3.4`), 18 su 18 identici ai `.out` salvati.**
- **Controlli fatti: 46** (file e riga, sotto, §4).
- **Il punto aperto che decide T1-A ha una risposta, e in parte era già nelle fonti dell'autore:** vLLM (connettore
  nativo, quello che usa anche Dynamo con vLLM) carica la KV dalla RAM **in parallelo al calcolo, di default**; LMCache
  **blocca** con le impostazioni di default (modo non "layerwise") ma la sovrapposizione è **un'opzione**. Quindi contro
  un offload **configurato bene** vale il ramo **0%**; il ramo "9-25%" vale solo per LMCache lasciato di default, cioè
  un errore di configurazione (che è la parte base, già nel registro).
- Rilievi: **0 critici, 0 alti, 3 medi, 6 bassi.**
- **Verdetto finale: NON PULITO** (3 medi). Nessun verdetto cambia categoria. Nessuna idea scartata senza prova.

---

## 1. Correzioni del giro 3: fatte?

| Rilievo giro 3 | Cosa chiedeva | Controllo del revisore |
|---|---|---|
| M1 ipotesi 1:1 e sensibilità | scrivere l'ipotesi, sensibilità a HBM, phi, BW | **Fatto in gran parte.** Ipotesi scritta (T1:210-212); `T1_ritenzione_sens.py/.awk` rilanciati, uguali; tabella T1:218-223 uguale all'uscita. **Ma** la frase di sintesi "fino al 9-25%" non è il massimo dell'uscita stessa (M2 sotto) e il punto "blocca o sovrapposta" era risolvibile con le fonti già lette (M1 sotto) |
| M2 regola unica min(g, k) + energia | una sola formula per T1-A, T1-B, T2-A | **Fatto.** `T1_T2_regola_unica.py` riga 35-36 è la stessa formula per i tre; numeri delle schede uguali all'uscita (controlli 3-11). La differenza col revisore del giro 3 (k = s/(1-s) invece di s) è motivata e giusta. Resta che il "controllo" awk usa un'altra definizione di g (B2) |
| M3 T3-5, T3022 riga 89 intera | citazione intera, Modo 2 contraddetto | **Fatto bene.** T3:381-385 riporta la frase intera (manca solo la coda ", tracking whether they're actually getting safer", senza effetto); `T3_pentest.py` righe 28-32 segnano il Modo 2 "contraddetto dalla fonte"; esito T3:417-420 aggiornato |
| B1-B11 bassi | — | **Fatti.** B1 (T1:207-208), B2 (T1:145-152, 168-171), B3 (T2:164-168), B4 (T1:187-188, T1:359-360), B5 (T1:190-191, T2:157-159), B6 (T3:179-180), B7 (`T1_valore_awk.out` ora con R e C1), B8 (T3:231), B9 (T3:388, 401-405), B10 (`T1_valore.py` riga 87: "T2020 riga 54"), B11 (T1:275-276) |

---

## 2. Il punto che decide T1-A: la ricarica dalla RAM blocca la GPU o va in parallelo?

**Risposta: dipende dal motore, ma contro un offload configurato bene va in parallelo. Ramo che vale: 0%.**

| Motore | Cosa dice la fonte | Ramo |
|---|---|---|
| vLLM, `OffloadingConnector` (nativo) | "Transfers between GPU and CPU use DMA (cudaMemcpyAsync) and run asynchronously alongside model computation" [RN002 righe 564-566]; "Originally, the connector API was synchronous ... the vLLM engine was blocked ... vLLM 0.9.0 extended the connector API to support asynchronous loading" e il connettore "allows for asynchronous offloading and loading" [RN001 righe 71-76]; "our transfers are running asynchronously with respect to the model computation" [RN001 riga 135]. Il caricamento nello stesso passo (che ferma il passo) è un'opzione **spenta di default**: `sync_load_budget_bytes`, default 0, "0 disables" [RN002 righe 951-956] | **sovrapposta → 0%** |
| Dynamo con vLLM, "native KV offloading" (la configurazione che la scheda cita, T1015) | usa lo stesso `OffloadingConnector` di vLLM [RN004 righe 67, 101] | **sovrapposta → 0%** |
| Dynamo KVBM | "TransferManager: Asynchronous transfer orchestrator" [RN007 riga 49]; il worker "performs async onboarding/offloading at the end of the forward pass" [RN007 riga 256]; lo scheduler "gates transfer execution relative to model progress (iteration/layer completion)" [RN007 riga 41] | probabile sovrapposta; **non verificato** nel codice |
| LMCache | **Di default blocca**: "In the case of non-layerwise pipelining ... start_load_kv is called to load the entire KV cache to GPU memory in a blocking manner" [T1003 righe 934-936] e `use_layerwise` "Default: false" [RN005 righe 218-220]. **Ma sovrapporre è un'opzione**: "overlaps KV cache transfers with inference computation through layer-wise pipelining" [T1003 righe 733-740]; "With request asynchronization, LMCache overlaps KV cache loading and inference computation" [T1003 righe 1052-1054, 1297-1306]; `async_loading` "allowing overlap between I/O and computation" [RN008] | default: **blocca → 0-30%**; configurato: **0%** |

**Le fonti dell'autore lo dicevano già:** T1003 (LMCache, "letto per intero", T1:16-18) righe 733-740, 934-936,
1052-1054, 1297-1306, 1373; T1001 riga 94 ("transfer latency is lower and can overlap with compute"); e RD002, cioè la
misura che la scheda usa come controllo indipendente, gira su **vLLM v0.27.1 con `OffloadingConnector`** [RG003 righe
1886-1893] e scrive che il costo di ripresa conta l'overhead di sincronizzazione "rather than DMA transfer time that can
overlap GPU execution" [RG003 riga 505]. Quindi il "non l'ho verificato" di T1:247-248 e T1:552-553 era risolvibile.

**Limiti di questa risposta (dichiarati):** non ho letto il codice di vLLM, LMCache o Dynamo; RN002 è la guida
dell'ultima versione (le versioni vecchie, prima di 0.9.0, bloccavano [RN001 riga 71]); il modo "in-process" di LMCache
(dove vale il "blocking") è segnato deprecato a favore del modo "MP" [RN006], e se il modo MP sovrapponga non l'ho
verificato; il caricamento sovrapposto fa comunque **aspettare** la richiesta dell'agente (latenza), che il modello
della scheda non conta.

**Effetto su T1-A:** contro vLLM o Dynamo+vLLM con offload acceso, il cuneo "tenere la KV in HBM durante pause di
secondi" vale **circa 0 in tempo-GPU** (ramo sovrapposto, 0% in tutti i casi di `T1_ritenzione_sens.out`). Il ramo
"blocca" resta solo per LMCache lasciato di default: lì il guadagno si ottiene **con una riga di configurazione**
(`use_layerwise: true` o caricamento asincrono), quindi è la parte base (registro B scheda 2), non il cuneo. Questo
**non scarta** T1-A: resta il regime "RAM dell'offload piena" dove RD002 misura un guadagno di **capacità** (M3).

---

## 3. Rilievi

### MEDI

#### M1. T1-A: il punto "ricarica sovrapposta o che blocca" è lasciato "non verificato", ma le fonti già lette lo risolvono
- **Dove:** T1:245-248 ("Non ho verificato se Dynamo, LMCache o vLLM sovrappongono la ricarica al calcolo"), T1:271-276
  (esito con i due rami), T1:522-525 (sintesi), T1:552-553; risposta giro 3 righe 41 e 72-73.
- **Prova:** §2 sopra. T1003:733-740, 934-936, 1052-1054, 1297-1306; T1001:94; RG003:505, 1886-1893 (fonti già nel
  repo e dichiarate lette); in più RN001:71-76, 135; RN002:564-566, 951-956; RN005:218-220; RN007:41, 49, 256.
- **Problema:** l'esito tiene vivo un ramo "fino al 9-25% del tempo-GPU" che contro un offload configurato bene non
  si applica: vale solo per LMCache di default, che si corregge con un'opzione (regola severa: configurazione).
- **Correzione:** scrivere che con vLLM nativo (anche dentro Dynamo) la ricarica è asincrona di default → ramo 0%;
  con LMCache di default blocca → 0-30%, ma la correzione è una riga di configurazione (parte base, non cuneo); Dynamo
  KVBM: asincrono secondo la documentazione, codice non letto. Togliere "non verificato" per vLLM e LMCache; lasciarlo
  per KVBM e per il modo MP di LMCache. Esito T1-A: il cuneo "ritenzione in HBM per pause di secondi" vale circa 0 in
  tempo-GPU contro un offload configurato; resta debole per il regime "RAM piena" (M3), non scartato.

#### M2. T1-A: "fino al 9-25%" e "da 0% a 19%" non sono i massimi dell'uscita della sensibilità
- **Dove:** T1:226-228 ("toglie fino al 9-25% ... con le sole pause 2-30 s di R7001 il massimo va da 0% a 19%"),
  T1:273, T1:524 ("fino al 9-25%"), tabella T1:218-223 (mancano le righe B200 con phi < 1).
- **Uscita:** `T1_ritenzione_sens.out` riga 70: B200, phi 0,25, blocca, 35 GB/s: **0-30,3%** (pause 1,1-30 s) e
  **0-28,7%** (pause 2-30 s); riga 79: B200, phi 0,5: **0-28,4% / 0-25,2%**; riga 71: B200, phi 0,25, 57,5 GB/s:
  0-20,3% / 0-18,4%. La frase dice "GPU non piena **o** B200": la combinazione B200 **e** GPU non piena, che il programma
  calcola, dà 28-30%.
- **Correzione:** "fino al 9-30%" e "con le sole pause 2-30 s fino al 29%"; aggiungere alla tabella la riga B200 phi
  0,25-0,5. Effetto pratico piccolo dopo M1 (vale solo per LMCache di default).

#### M3. T1-A: il guadagno di RD002 è di **capacità** (richieste al secondo), non di "tempi"
- **Dove:** T1:238-244 ("E sono guadagni di **tempo** (code, TTFT), che il mio modello non conta"), T1:247 ("vale molto
  (23-76%, ricerche) **sui tempi**"), T1:274, T1:524-525 ("guadagni grandi sui tempi").
- **Fonte:** RD002 misura il **goodput**, "the rate of completed active requests" [RG003 righe 284-285], in "req/s"
  [RG003 riga 1331; riga 851: "0.83 req/s versus 1.07 req/s"]; "Under saturation, capacity occupied by suspended KV
  appears directly as lost goodput" [RG003 riga 278]; "retention into a capacity-allocation problem" [RG003 riga 932].
  Il +23-51% contro vLLM con 380 GB di offload [RG003 righe 216, 845-849] è quindi più lavoro sulle stesse GPU, cioè
  tempo-GPU. Per RD003 (Penelope) invece è giusto: TTFT e JCT sono tempi [RG004 righe 879-881].
- **Problema:** la scheda mette la sola misura indipendente di un guadagno di capacità tra i "tempi che il mio modello
  non conta", e così il cuneo sembra valere meno di quanto la fonte dice nel regime "RAM piena". Va contro la regola
  "mai ritirare senza prova".
- **Correzione:** scrivere: "nel regime con attese di minuti-ore e RAM dell'offload satura (carico doppio della
  capacità, scelto apposta) RD002 misura +23-51% di richieste servite al secondo contro vLLM con offload: è capacità,
  non solo tempo". Il campo resta affollato (RD002 stesso, MORI, Continuum): l'esito "debole" non cambia, ma il cuneo
  che resta va scritto come "governare la RAM dell'offload piena", con la sua misura.

### BASSI

| # | Dove | Scheda / programma dice | Fonte / calcolo dice | Correzione |
|---|---|---|---|---|
| B1 | `T1_ritenzione_sens.py` righe 53-59; `.awk` righe 18-22 | nel ramo "sovrapposta" la HBM tenuta costa phi × ..., la HBM occupata durante la ricarica costa senza phi | è HBM in tutti e due i casi: phi va su tutti e due. Ricalcolo del revisore (scratchpad): a 35-57,5 GB/s resta 0% ovunque; a 4 GB/s H100 phi 1,7 dà 0-9,0% invece di 0-0,8%, phi 0,25 0-1,8% invece di 0-16,7% | applicare phi anche a `alt` nel ramo sovrapposto; conclusione a 35-57,5 GB/s invariata |
| B2 | `T1_T2_regola_unica.awk` riga 14 contro `.py` righe 35-36; T1:194-195, T2:168-169 | il "controllo" mese per mese dà "lo stesso ordine" | nell'awk g è **crescita annua composta per 3 anni** (domanda +73% al terzo anno), nel Python g è **una crescita sola**: sono due quantità diverse. Per questo T1-A s = 50%, g = 20%: Python 442-838 $, awk 658-1.129 $; T2-A k = 64%, g = 20%: 43,2-79,7 k$ contro 63,3-105,1 k$ | dire se g è totale o all'anno; nel controllo usare la stessa g, altrimenti non controlla niente |
| B3 | T1:179-180, 193-196, 276 | valore di T1-A con s = 10-50% [ipotesi] | il secondo modo dà s = 0% (ramo sovrapposto, che vale con vLLM, §2) e al massimo 30% (ramo che blocca): s = 50% non ha appoggio contro un offload configurato | scrivere che 45-210 $ a noi è un tetto; con s = 0 il valore del cuneo in tempo-GPU è 0 |
| B4 | T1:186 | "(in un parco di molte GPU: una quota s di lavoro su 1 GPU non ne spegne nessuna)" | la risposta al giro 3 (riga 47) dice il contrario: in un parco si spengono GPU intere (`T1_T2_regola_unica_awk.out` riga 2: 0,10 per GPU) | riscrivere: "su 1 GPU non se ne spegne nessuna; in un parco di molte sì, 0,1 per GPU con s = 10%" |
| B5 | T1:62-64, 229-237; `T1_ritenzione_sens.py` righe 20-22 | RD002 è "il controllo indipendente" del modello | RD002 misura solo il ramo **sovrapposto** (beta2 = overhead di sincronizzazione, "rather than DMA transfer time" [RG003 riga 505]); il ramo "blocca" (0-30%) non ha nessun controllo indipendente | scriverlo |
| B6 | `T1_valore.awk` riga 38 | `split("9 7 6 5 1 1", ...)` | stampa "T1-B liberate 1" due volte (`T1_valore_awk.out`) | togliere il doppione (solo forma) |

---

## 4. Controlli fatti (46)

Formato: punto → fonte o uscita → esito.

**Calcoli rilanciati** (scratchpad, `diff` con i file salvati): `T1_valore.py/.awk`, `T1_indipendente.awk`,
`T1_ritenzione.awk`, `T1_ritenzione_sens.py/.awk`, `T1_T2_regola_unica.py/.awk`, `T2_calcoli.py/.awk`,
`T3_oracle_java.py/.awk`, `T3_snowflake_bi.py/.awk`, `T3_snowflake_configurato.py/.awk`, `T3_pentest.py/.awk`:
**18 su 18 identici.**

**Numeri delle schede contro le uscite**
1. T1:218-223 tabella → `T1_ritenzione_sens.out` righe 51-101 → OK riga per riga (70,5% scritto "70%": arrotondamento)
2. T1:226-228 "9-25%", "0-19%" → `.out` righe 70, 71, 79, 80 → **errato** (M2)
3. T1:193-194 181-271 $, a noi 45-68 → `T1_T2_regola_unica.out` riga 6 → OK
4. T1:194 325-488, 442-838, 111-210 → riga 12 → OK
5. T1:195 awk 169-1.129 (42-282) → `_awk.out` righe 3, 9 → OK, ma g diverso (B2)
6. T1:196 H100 1.139-2.400 (285-600) → `.out` righe 6, 12 → OK
7. T1:368-370 tabella T1-B → `.out` righe 19, 22, 25; `_awk.out` righe 13, 16, 19 → OK
8. T1:372-373 g = 50% → `.out` righe 20, 23, 26; `_awk.out` riga 20 → OK (unisce formula 2.020 e simulazione 6.728)
9. T2:160-161 33-50 k$, 17-25 k$ → `.out` righe 31, 34 → OK
10. T2:167-169 3,2-42,9 k$; 34,8-54,4; 43,2-79,7 → `.out` righe 30, 33, 34, 36, 37 → OK
11. T2:157-159 105-534 k$ (H100) → `.out` righe 31-38 → OK
12. T2:169-170 awk 15,6-105,1 k$ → `_awk.out` righe 23, 29 → OK
13. T3:399-405 13.699-13.889; 30.556; 33-73 → `T3_pentest.out` → OK
14. T3:179-180 "entro il 4%" → `T3_snowflake_configurato.out` contro `_awk.out` → OK
15. T1:180 2.628-17.082 $ → `T1_valore_awk.out` sezione A → OK

**Fonti delle parti nuove**
16. T1:214 1,1 s e 2,03 s → RG003:154 → OK
17. T1:215 B200 180 GB → T2030:192 → OK
18. T1:216 57,5 GB/s → RG003:1433 → OK
19. T1:230-232 0,0176; 0,023-0,030; "bracketing this accounting price from above" → RG003:1417-1426 → OK
20. T1:233 "can consume unused headroom" → RG003:1314 → OK
21. T1:234 "both arms retain 97–100%" → RG003:1295 → OK
22. T1:235 t1 1,13 / 0,86 / L40S → RG003:1577-1630 → OK
23. T1:236 "t1 ≈ 1 s is short enough that we offload at suspension" → RG003:672-678 → OK
24. T1:237 0,19 GPU-s → RG003:1447 → OK
25. T1:240 +23-51%, 380 GB → RG003:216, 845-849 → numeri OK, lettura "tempi" errata (M3; RG003:278, 284-285)
26. T1:242 46-76% TTFT, 36-60% JCT → RG004:879-881 → OK
27. T1:243 "capped ... to create memory pressure" → RG004:754-755 → OK
28. T1:244 "differ by less than 3%" → RG004:936 → OK
29. T1:146-150 RunLLM, "only affects scheduling order", #47802, #47837, RFC #37003 → RG002:25-31 → OK
30. T1:149 RFC non letta → RG001: HTTP 403 → OK
31. T1:171 MORI, InferCept, KVFlow, Autellix → RG003 (righe 86-1961, più punti) → OK
32. T1:168 RD001 "resident KV claims" su vLLM → RD001 titolo → OK
33. T3:381-385 frase intera → T3022:89 → OK (manca la coda finale, senza effetto)
34. T3:388, 401-402 "last year", "expects to accelerate" → T3022:85 → OK
35. T3:400 7.200-7.300 clienti → T3022:95 → OK
36. T1:185 700 W → T5005:376 → OK (tetto, scritto)
37. T1:185 14,27 / 9,52 c/kWh → T5006:714-722 ("U.S. Total") → OK
38. T1:192 4,2× e 6,3× → T4007:51-52 → OK
39. T1:197 "Large-hyperscaler-volume ownership" → T4007:45 → OK
40. T1:204 32.000 token, 20 turni, pause 2-30 s → R7001:328, 349, 309 → OK
41. T1:205 35 GB/s → T1001:40 → OK
42. T1:158-159, 204 32 Gbps, 256.000 token → T1003:1323-1325 → OK
43. T1:344 0,68 $/h, 1,17 $/h → T2020:57, T2021:57 → OK; `T1_valore.py` riga 87 "T2020 riga 54" → T2020:54 "$1.73" → OK
44. T1:339 3.066,99 $ → T4001:26 → OK
45. T1:159-160 tre impostazioni, nessun errore → T1015:157, 375 → OK
46. T1:247-248, 552-553 "non verificato se sovrappongono" → T1003:733-740, 934-936, 1052-1054, 1297-1306; T1001:94;
    RG003:505, 1886-1893; RN001:71-76; RN002:564-566, 951-956; RN005:218-220; RN007:41, 49, 256 → **risolvibile** (M1)

**I secondi modi sono davvero indipendenti?**
- `T1_ritenzione_sens.awk`: stesso modello, calcolo turno per turno contro forma chiusa. **Non indipendente**, e la scheda
  lo dice (T1:62-64). Uscite uguali riga per riga. Il controllo indipendente è RD002, che però copre solo il ramo
  sovrapposto (B5).
- `T1_T2_regola_unica.awk`: per **T1-B indipendente** (simulazione minuto per minuto, raffiche): dà le stesse GPU evitate
  con g = 20% (2/2) e diverse a uso 50%, g = 50% (3 contro 2): è un controllo vero. Per **T1-A e T2-A** è dichiarato
  "controllo", ma usa un'altra g (B2): non controlla il Python.
- `T1_indipendente.awk` parte B e `T1_ritenzione.awk`: come al giro 3, indipendenti (invariati, uscite identiche).
- T3: `T3_pentest.awk` controllo aritmetico, dichiarato; `T3_snowflake_configurato.awk` simulazione, entro il 4%.

---

## 5. Verdetto per idea

Regola usata: un'idea cade solo con prove; un concorrente prova la domanda e non scarta.

| Idea | Esito della scheda | Verdetto del revisore | Rilievi |
|---|---|---|---|
| T1-A KV cache, cuneo agenti | debole | **sostenuto "debole"**. Con §2 il cuneo "tenere la KV in HBM per pause di secondi" vale circa 0 in tempo-GPU contro vLLM (anche in Dynamo) con offload acceso: è più debole di quanto scritto. Ma **non va scartato**: nel regime "attese lunghe e RAM dell'offload piena" RD002 misura +23-51% di capacità (M3), e il TTL non è in produzione (T5003). Il cuneo che resta è "governare la RAM piena", in un campo affollato | M1, M2, M3, B1, B3, B4, B5 |
| T1-B GPU come cache dei modelli | debole | **sostenuto** (numeri con g = 20% giusti e uguali con simulazione) | B2 |
| T1-C HANA | debole | **sostenuto** (invariato) | — |
| T1-D, E, F, nota MoE | scartati (D solo per AWS) | **sostenuti** (invariati, prove nei giri precedenti) | — |
| T2-A parco misto | debole | **sostenuto**; numeri giusti; controllo awk con g diversa | B2 |
| T2-B, T2-B2 | deboli | **sostenuti** (invariati) | — |
| T2-C CI senza ricalcolo | scartato come OLIX | **sostenuto** (manca la risorsa scarsa) | — |
| T3-1 Snowflake → DuckDB | debole | **sostenuto** (correzioni B6, B8 fatte) | — |
| T3-2 log fuori dal SIEM | scartato per Sentinel | **sostenuto** | — |
| T3-3 Oracle Java | scartato come OLIX | **sostenuto** (non è l'idea Java di Mirko: qui è la licenza, non la JVM a oggetti caldi/freddi) | — |
| T3-4 migrazione con agenti | debole | **sostenuto** | — |
| T3-5 pentest con agenti | debole, più debole | **sostenuto**: citazione ora intera; il pagamento a percentuale non ha base nella sola fonte letta | — |

**Scartate troppo in fretta:** nessuna. L'unico rischio di "ritiro senza prova" è la lettura di RD002 come "solo
tempi" (M3), che sottovaluta T1-A nel regime RAM piena: va corretta, ma non cambia la categoria.
**Promozioni troppo generose:** nessuna. **Nessun candidato forte.**

## 6. Verdetto finale

**NON PULITO**: 0 critici, 0 alti, **3 medi** (M1 il punto "blocca o in parallelo" era risolvibile con le fonti già
lette, e la risposta è: in parallelo con vLLM, ramo 0%; M2 "9-25%" sotto il massimo dell'uscita, che è 30%; M3 il
guadagno di RD002 è capacità, non tempi), 6 bassi. Calcoli: 18 su 18 identici. Correzioni del giro 3 fatte quasi tutte
e bene. Nessun verdetto cambia categoria; "nessun candidato forte" regge.
