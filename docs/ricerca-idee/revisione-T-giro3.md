# Revisione esterna delle schede T1, T2, T3 - giro 3 (14/12/2026)

Revisore: istanza di Claude nuova, esterna alle schede. Ruolo: trovare errori, non confermare.
Niente modifiche alle schede, niente commit. Lette: `revisione-T-giro1.md`, `revisione-T-giro2.md`,
`risposta-revisione-T-giro1.md`, `risposta-revisione-T-giro2.md`, le tre schede intere, tutti i calcoli T1_*, T2_*, T3_*.
Fonti nuove scaricate con `prendi.py` (pagine arXiv, solo il riassunto):
- **RD001** (arXiv 2605.24259, "Resident KV Claims", prototipo su vLLM, 22/5/2026);
- **RD002** (arXiv 2608.30830, "Adaptive KV Retention for LLM Agents at Human-Approval Timescales", 31/8/2026);
- **RD003** (arXiv 2611.00391, "Rethinking KV Cache Eviction for Agentic LLM Serving", Penelope su SGLang, 30/10/2026).
Ricerche WebSearch: 2 (ritenzione della KV per agenti in vLLM; PR vLLM sulla priorità nella ritenzione).

## In breve

- **Controlli fatti: 58 su fonti (file e riga) + 14 programmi rilanciati + 9 blocchi di numeri delle schede contro le
  uscite.**
- Rilievi: **0 critici, 0 alti, 3 medi, 11 bassi.**
- **Verdetto finale: NON PULITO** (3 medi).
- Le correzioni del giro 2 sono fatte quasi tutte e bene: A1 (Dynamo, SGLang, TensorRT-LLM) fatta con fonti giuste;
  T3-1 con motore al secondo giusta e coi numeri giusti; T3_pentest aritmeticamente giusto; il respingimento parziale di
  M3(c) **regge** (prova sotto). Restano tre problemi medi: la regola "domanda che cresce" non applicata allo stesso modo
  (M2), la conclusione "circa zero" di `T1_ritenzione.awk` più forte di quanto il modello regge (M1), una citazione
  tagliata di T3022 riga 89 nell'idea 5 (M3).
- **Nessun verdetto cambia categoria. Nessun candidato forte.** Tutte le idee restano deboli o scartate come OLIX con
  motivo e prova.

---

## 1. Calcoli rilanciati (`python3 -I`, `mawk 1.3.4`)

Uscite rifatte in scratchpad e confrontate con `diff`: **tutte identiche** ai file salvati (14 programmi):
`T1_valore.py`, `T1_valore.awk`, `T1_indipendente.awk`, `T1_ritenzione.awk`, `T2_calcoli.py`, `T2_calcoli.awk`,
`T3_oracle_java.py/.awk`, `T3_snowflake_bi.py/.awk`, `T3_snowflake_configurato.py/.awk`, `T3_pentest.py/.awk`.

Numeri delle schede contro le uscite:
| Punto della scheda | Uscita | Esito |
|---|---|---|
| T1:157-162 (29-438, 7-109; 163-1.220, 41-305; 1.025-5.125) | `T1_valore.out` sezione R | OK |
| T1:172-174 (pareggio 1,7 s, 24-96 s; s = 0%, 0-66%, 0-91%) | `T1_ritenzione.out` | OK (ma vedi B1) |
| T1:276-278 (tabella T1-B) | `T1_valore.out` R, A-B | OK |
| T2:149-158 (105-210, 257-513; 33-50, 17-25, 83-125; awk 15-127) | `T2_calcoli.py.out`, `.awk.out` | OK |
| T2:339-340 (8.400-231.000; 2.100-57.750) | `T2_calcoli.py.out` idea C | OK |
| T3:169-175 (tabella con i due motori e rho) | `T3_snowflake_configurato.out` | OK |
| T3:177 "la simulazione awk dà gli stessi numeri entro l'1-2%" | righe rho 0,5: 120 contro 125, 268 contro 276, 107 contro 111 | **3-4%, non 1-2%** (B6) |
| T3:181-186 (1.944-8.075; 124-514; 324-6.455; 155-3.086) | `T3_snowflake_configurato.out` A' | OK |
| T3:311-312, T3:391-395 | `T3_oracle_java.out`, `T3_pentest.out` | OK |

**`T1_ritenzione.awk` è un secondo modo davvero indipendente?** Sì: modello diverso (tempo-GPU con costo della HBM
occupata), ingressi diversi (R7001, T1001, T1003). L'idea di fondo, "la KV tenuta in GPU costa capacità", è confermata da
una fonte nuova: RD002 riga del riassunto, "retaining suspended KV ... can consume enough GPU capacity to reduce
active-serving goodput by 41%" e "GPU opportunity cost ... in a common GPU-time cost". Ma la conclusione che la scheda
ne tira è più forte di quanto il modello regge: rilievo M1.

**`T1_valore.awk` "controllo di tutte le righe" (T1:40):** controlla A, B, C0, C2 (per GB) e solo 2 righe di R
(energia, ora-B200, T1-B "domanda che cresce" con la formula). Non controlla le righe R di T1-A, le righe T1-B "domanda
ferma" e quelle con la simulazione, né C1 (B7).

---

## 2. Le correzioni del giro 2: fatte? Le prove reggono?

| Rilievo giro 2 | Esito autore | Controllo del revisore |
|---|---|---|
| A1 Dynamo agent hints | accettato | **Fatto bene.** Tutte le righe citate esistono e dicono quello che dice la scheda (controlli 1-11). Il TTL sperimentale è davvero "development branches only", spento di default e "clamped to [300, 3600]" (T5002:115, 257-259). Nuovo: una RFC vLLM "Context-Aware KV-Cache Retention API" e due ricerche nuove (RD001, RD003) non sono citate (B2) |
| M1 GPU proprie al costo pieno | accettato | **Fatto in parte.** La regola unica c'è in T1-A, T1-B, T2-A, T2-C e i numeri sono giusti, ma la parte "domanda che cresce" non è applicata allo stesso modo (M2); T2-A a domanda ferma mette 0 senza energia (B3); l'energia al TDP per GPU quasi ferme è alta (B4) |
| M2 crescita al prezzo H100 | accettato | **Fatto.** 209.904 / 6,3 = 33.318; / 4,2 = 49.977 (`T2_calcoli.py.out`). T4007:51-52 dice "4.2×" e "6.3×" |
| M3(a) motore al secondo | accettato | **Fatto.** T3025:113-119: 21.120 query × 4 s = 23,47 CU-ora × 0,25 = 5,87 $; 4 CU = 23,48 $. Ricalcolo a mano della riga "interna 5 min": (117,3 - 23,47) × 12 × 0,25 = 282; (176 - 5,87) × 12 × 0,25 = 510. OK |
| M3(b) result cache non garantito | accettato | **Fatto.** T4002:172 "does not guarantee"; rho stampato a 1; 0,5; 0 |
| M3(c) costo del motore in A' | **in parte** | **Il respingimento REGGE.** Prova del revisore: contro il cliente già configurato del Metodo B' (58,7 crediti = 117-176 $/mese) il motore al secondo costa 5,87-23,47 $/mese: il risparmio per query è (117,3-23,47)/117,3 = 80% fino a (176-5,87)/176 = 97%. Quindi l'80-95% usato in A' è già netto del motore se il motore è al secondo, come dice T3025:119 ("over 95%"). Con la macchina sempre accesa il costo è tolto (6.480 $): 324-6.455 $, coincide con il mio calcolo del giro 2 |
| M4 secondi modi | accettato | **Fatto.** T1-A: `T1_indipendente.awk` A ora "tetto" (righe 2-4); `T1_ritenzione.awk` nuovo. T2-A: dichiarato "controllo" (T2:31-35, awk righe 4-9) |
| B1-B14 | accettati | **Fatti**, controllati: T2:48-50 (4,2-6,3); T2:202-204 (riga 257, "discriminatory"); T3:117 (riga 725); T3:115-120 (R2005:90, :499); T2:304, 333-334 ("rinviata"); T1:292-293 (rapporti); `T1_valore.awk` righe 1-3; T1:163-164; T1:335-337; T1:220-221; T3:307-308; T3:388-395; T2:19-21; T2:218-220. `T3_snowflake_bi.py` righe 21, 71 e `.awk` riga 16 con 6,23 (T3033:283 "6.23 billion") |
| Model Streamer, R2001:239 | accettato / precisato | **Fatto.** T4004:170-179 "integrated upstream ... --load-format runai_streamer"; R2001:239 "assuming each GPU is shared between 2-4 workloads" in un esempio: la lettura dell'autore è giusta |
| T3 idea 5 (T3_pentest) | accettato | **Aritmetica giusta** (100 M$ / 7.300 = 13.699; / 7.200 = 13.889; × 2,2 = 30.556). Ma la stessa riga di fonte già citata contiene un fatto che toglie la base al "Modo 2" (M3) |

---

## 3. Rilievi

### MEDI

#### M1. T1-A: "il cuneo vale circa zero contro un offload veloce" è più forte di quanto il modello regge
- **Dove:** T1:172-176 ("s = 0%", "il cuneo vale **circa zero**"), T1:198 (esito), T1:426-427 (sintesi: "il secondo modo
  indipendente lo dà vicino a zero"); `T1_ritenzione.awk` righe 10-12, 29-32.
- **Problema 1, ipotesi non dichiarata che decide:** il modello conta la HBM occupata come tempo-GPU perso **in
  proporzione 1:1** (riga 10 e 12: `KV × durata / HBM_KV`). È vero solo se la GPU è sempre piena di KV di altre richieste
  (batch limitato dalla HBM). A carico basso tenere la KV non costa nulla. L'elenco delle ipotesi (righe 18-26 e T1:443-445)
  non lo dice.
- **Problema 2, risultato sul filo:** "s = 0%" con 35 GB/s viene dal pareggio HBM/BW = 60 GB / 35 GB/s = **1,7 s**, appena
  sotto la pausa minima di 2 s. Con più HBM libera il pareggio sale (70 GB → 2,0 s; una B200 da circa 180 GB → oltre 4 s
  [deduzione del revisore, HBM B200 non letta nelle fonti]): allora le pause di 2-4 s danno s > 0. Il caso "sovrapposta"
  dipende anche lui da HBM e BW.
- **Problema 3, cosa non conta:** il modello misura solo il tempo-GPU, non i tempi di attesa in coda, che Continuum mette
  tra i due costi principali ("increasing queueing delays after eviction from GPU" [T1031 riga 48], che considera anche
  "reloading (if offloading enabled)"). Fonte nuova **RD003** (Penelope, SGLang, tracce di agenti vere): "with a two-tier
  GPU-CPU cache" riduce il tempo di completamento fino al 60% e il TTFT fino al 76% contro SGLang. Cioè una politica di
  ritenzione/eliminazione più furba vale ancora molto **anche con l'offload in CPU acceso**, almeno sui tempi.
- **A favore dell'autore:** RD002 conferma che tenere la KV ha un costo vero (fino al 41% di goodput): il modello non è
  sbagliato nel principio. E l'esito "debole" resta giusto.
- **Correzione:** scrivere "circa zero **in tempo-GPU, a GPU piena di KV, con 60 GB liberi e 35 GB/s**"; dichiarare
  l'ipotesi 1:1 tra HBM e tempo-GPU e che tempi di coda e latenza non sono contati; aggiungere la sensibilità alla HBM
  libera (H100 contro B200); citare RD002 (a favore) e RD003 (contro). Nella sintesi T1:426-427 togliere "vicino a zero"
  come fatto, o scriverlo con le stesse condizioni.

#### M2. Regola unica, "domanda che cresce": in T1-A e T1-B si suppone che la crescita assorba **tutta** la capacità liberata; in T2-A no
- **Dove:** T1:159-162, T1:262-267, tabella T1:274-278 (colonne "domanda che cresce"), T1:291-292 (esito: "a uso 5% è
  39.142-89.687 $"); `T1_valore.py` righe 94-106.
- **Problema:** in T2-A il valore è `min(g, k) × N` (`T2_calcoli.py` riga 80): si evita solo la capacità che la crescita g
  avrebbe chiesto. In T1-B invece il valore è `GPU liberate × prezzo` (riga 104): vuol dire che il cliente avrebbe
  comprato **7-9 GPU nuove su 10** (crescita del 70-90%). In T1-A `s × 8.760 × ora-B200` suppone crescita ≥ s (fino al 50%).
  Non è scritto che è un tetto né quale crescita serve. È la stessa regola applicata in due modi.
- **Calcolo del revisore (stesse formule e ingressi, g = 20% come in T2-A):** T1-B, 10 GPU, crescita 2 GPU:
  2 × 0,68 × 8.760 - 2.556 = **9.358 $**; 2 × 1,17 × 8.760 - 2.556 = **17.942 $**; a noi **2.340-4.486 $** l'anno, contro
  9.785-17.297 $ (simulazione) e 12.764-22.422 $ (formula) della scheda: **circa 4 volte meno**. T1-A con s = 50% e
  g = 20%: a noi 81-122 $ invece di 203-305 $.
- **Correzione:** in T1-A e T1-B scrivere `min(crescita, capacità liberata)` come in T2-A, con g = 20% come caso base, e
  chiamare "tetto" i numeri attuali. Esiti invariati (deboli), numeri più bassi.

#### M3. T3 idea 5: citazione tagliata di T3022 riga 89; il "Modo 2" (25% della spesa evitata) poggia su un'ipotesi che la stessa riga smentisce
- **Dove:** T3:365-367 ("al posto dei giorni-uomo di un pentester"; "percentuale della spesa di pentest evitata"),
  T3:376-377 ("Il vero concorrente ... è il modello esistente" [T3022]), T3:394-395 ("131-292 clienti"); `T3_pentest.py`
  righe 27-28.
- **Fonte:** T3022:89, la stessa frase citata dalla scheda, continua: "Most companies hire human security firms to run
  annual tests **and those won't disappear** ... What's shifting is what clients demand after signing up: Instead of
  sampling 5% of infrastructure once yearly, they now want to scan everything monthly or weekly".
- **Problema:** per il venditore stesso il test automatico **si aggiunge** al pentest umano, non lo sostituisce. Quindi la
  "spesa evitata" su cui prendere il 25% può essere vicina a zero; il "Modo 2" (spesa evitata = prezzo di Horizon3) non ha
  base, e il modello di pagamento "percentuale della spesa evitata" è indebolito. NIS2/DORA possono anzi chiedere test
  fatti da persone (non verificato dal revisore).
- **Correzione:** citare la frase intera; scrivere che il "Modo 2" è contraddetto dalla fonte; il pagamento realistico è
  il "Modo 1" (prezzo del servizio, come Horizon3: 33-73 clienti per 1 M$), che però non è "percentuale del risparmio"
  (vincolo di CLAUDE.md: "poi percentuale del risparmio verificato"). Esito invariato (debole), motivo in più.

### BASSI

| # | Dove | Scheda dice | Fonte / calcolo dice | Correzione |
|---|---|---|---|---|
| B1 | T1:173 | "Con offload lento (4 GB/s) s = 0-66%" | `T1_ritenzione.out`: 0-65,9% se la ricarica **blocca** la GPU; 0-0,4% se è **sovrapposta** | scrivere tutti e due i casi |
| B2 | T1:127-129, 144-147, 446 | vLLM: priorità nella ritenzione "non risulta" (solo ricerca); concorrenti: Nvidia, Tensormesh | WebSearch: il forum vLLM rimanda a una RFC "Context-Aware KV-Cache Retention API"; RD001 (prototipo vLLM con "hard protected resident claims"), RD002 (batte Continuum del 41-52% su attese lunghe), RD003 (Penelope su SGLang) | aggiungere: la ritenzione per agenti è un campo di ricerca affollato e in arrivo anche in vLLM (RFC, non verificata alla fonte). Rafforza "debole" |
| B3 | T2:153, `T2_calcoli.py` riga 74 | domanda ferma "0 (il mix non spegne H100: energia non contata)" | la regola unica (T1_valore.py righe 79-81, risposta giro 2 §0) dà a domanda ferma l'energia delle GPU spente; con k = 25% a domanda ferma si spengono circa 26 H100 su 128 [deduzione]: 26 × 292-875 = 7.592-22.750 $ l'anno, a noi 1.898-5.688 $. "Il mix non spegne H100" è una frase senza fonte | applicare la stessa regola o motivare con una fonte; va nel verso prudente |
| B4 | T1:156-158, 263-264; `T1_valore.py` righe 89-90 | energia di una GPU spenta = TDP 350-700 W | T5005:376-378 è il **massimo** (TDP). Per T1-B le GPU liberate erano usate al 5-50%: spegnendole si risparmia il consumo a vuoto, molto sotto il TDP (non verificato quanto); per T1-A una quota s di lavoro non spegne una GPU | scrivere "tetto"; la conclusione "circa zero" ne esce più forte |
| B5 | T1:160, T2:154 | "Chi cresce compra B200" | nessuna fonte lo dice; T2030 (citata in T2:60) dice CoWoS "booked through 2027": chi cresce può non trovare B200 | segnare [deduzione]; il caso "si ricomprano H100" non è solo teorico |
| B6 | T3:177 | awk "entro l'1-2%" | righe rho 0,5: 120 contro 125 $ (4%), 268 contro 276 (3%), 107 contro 111 (4%) | "entro il 4%" |
| B7 | T1:39-41 | `T1_valore.awk` controlla "tutte le righe del Python (A, B, C0, R)" | l'awk controlla 2 righe di R su 10 e niente di C1 (sopra, §1) | scrivere cosa controlla davvero, o completarlo |
| B8 | T3:225-229 contro T3:230-232 | esito: "per un cliente già configurato il risparmio è **zero** sulle dashboard interne" e poi subito "era l'effetto dell'ipotesi" | tabella T3:169: 282-510 $ con motore al secondo | togliere la frase vecchia dall'esito |
| B9 | T3:392; `T3_pentest.py` riga 23 | "**fino a** circa 30.556 $ se l'ARR è cresciuto ancora del 120%" | T3022:85: "120% year-over-year growth, and **expects to accelerate** growth this year": +120% è il minimo atteso dal venditore, non il massimo. Anche T3:379 "vicino a 100 M$" omette "last year" | "almeno circa 30.556 $ a fine 2026 se il venditore ha ragione"; aggiungere "l'anno prima" a T3:379 |
| B10 | `T1_valore.py` riga 87 | B200 1,73 $/h "[T2020 riga 55]" | T2020:55 è "·"; il prezzo è a T2020:54 | riga 54 |
| B11 | T1:199 contro T1:157-158 | esito: "Con GPU proprie il valore è **zero** a domanda ferma" | sezione R: 29-438 $ l'anno (a noi 7-109 $) | "circa zero (7-109 $ a noi)" |

Nota (non rilievo): T3:207 cita R2005:697 per "mascheramento come proprietà della tabella". La riga è nell'elenco delle
"ALTER TABLE operations" delle **interactive tables** (R2005:689-697), non delle tabelle in generale. La scheda la usa
solo come contesto e segna la sua conclusione come [deduzione]: nessun effetto.

---

## 4. Controlli fatti (58)

Formato: punto della scheda → fonte:riga → esito.

**Parti nuove del giro 2 (T1-A, regola unica)**
1. T1:111-112 agent hints, "A 2-30 second tool call pause can age out" → R7001:129, :309 OK
2. T1:110 `priority`, `osl`, `speculative_prefill` → R7001:189-193 OK
3. T1:113-115 `--enable-priority-scheduling`, `--radix-eviction-policy priority`, "Evicts lowest-priority leaf nodes first" → T5002:43-79 OK
4. T1:115 "The supported production path is priority-driven" → T5003:125 OK
5. T1:123-124 "`nvext.cache_control` is not a supported cache-pinning request extension" → T5003:72 OK
6. T1:124 "TTL or per-token-range retention directives are future API work" → T5003:124 (fine riga), R7001:341 OK
7. T1:126 "available on development branches only" → T5002:115 OK
8. T1:126-127 spento di default, "clamped to [300, 3600] seconds" → T5002:257-259 OK
9. T1:116-117 `TokenRangeRetentionConfig`, `decode_duration_ms` → T5004:424, :448 OK (quarto argomento = durata; `None` = "never lapses")
10. T1:118-120 "Cache pinning (experimental)", TTL "as the product of how many times..." → R7002:172, :183 OK
11. T1:115 opzioni SGLang in v1.0.0 → R7002:160-170 OK
12. T1:157 350-700 W → T5005:376-378 ("Up to 700W", "350-400W") OK (TDP: B4)
13. T1:157 9,52-14,27 c/kWh → T5006:716-721 ("U.S. Total", settembre 2026: commerciale 14.27, industriale 9.52) OK
14. T1:160 4,2-6,3 volte → T4007:51 "4.2×", :52 "6.3×", :53 "83% lower" OK
15. T1:163 "Large-hyperscaler-volume ownership" → T4007:45 OK
16. T1:266 RTX PRO 6000 0,68 $/h → T2020:57 OK
17. `T1_valore.py`:87 B200 1,73 $/h "T2020 riga 55" → T2020:54 (B10)
18. T1:266 H100 1,17 $/h → T2021:57, T4007:60 OK
19. T1:170 32.000 token, 20 turni → R7001:328 ("~32K-token"), :349 ("20+ turns") OK
20. T1:171 35 GB/s → T1001:40 (Vast e WEKA, "35 GB/s to a single H100 GPU") OK
21. T1:170 32 Gbps, 256.000 token → T1003:1323-1325 OK
22. T1:240-241 Model Streamer `--load-format runai_streamer` → T4004:170-179 OK
23. T1:251-252 "limited", "assuming ... 2-4 workloads" → R2001:239 OK
24. T1:220-221 catalogo mondiale → R2003:33 OK
25. T1:226 7 modelli per GPU, -82% → R2003:49, :52 OK
26. T1:335-336 "tiered pricing model" → T1008:38 OK
27. T1:320 Runtime 15% → T1008:35-36 OK
28. T1:333 supporto 22% → T1006:153 OK
29. T1:153 3,00-3,90 $/h → T1039:141, :153 OK
30. T1:217 5% su "tens of thousands" di cluster → T1030:165 OK
31. T1:136-137 tre impostazioni, nessun errore → T1015:157, :375 OK
32. T1:81 62,5 KB → T1003:432 OK
33. T1:261 3.066,99 $ → T4001:26 OK
34. T1:131-133 Continuum, "selectively pins", >8× → T1031:48-49 OK (riga 48 conta anche le code: M1)
35. T1:128 vLLM senza priorità nella ritenzione → T5001 vuota (4 righe) e WebSearch: il forum dice che oggi la priorità cambia solo l'ordine; RFC citata (B2) OK come "solo ricerca"

**T2**
36. T2:202-204 FERC, "appears to be discriminatory", 12/10/2026 → T2012:257, :258, :260 OK
37. T2:217-218 0,7-0,9 mld $ per GW-mese, "defers" → T2036:21, :30 OK
38. T2:333-334 "We're postponing", "only that it's postponing" → T2016:105, :110 OK
39. T2:339 3.500 $/mese → T2016:122 OK
40. T2:336 0,002 / 0,006 / 0,012 / 0,022 $/min → T4005:131-164 OK
41. T2:137-138 "representative"; 1.000 req/h, 512 token → T2004:300, :273 OK
42. T2:105-106 "Heterogeneous prefill-decode (PD) inference is now in production" → T2027:62 OK
43. T2:101-102 "Not supported", "Technology Preview" → T2029:291, :317 OK
44. T2:211 batteria 31 MW, due anni prima → T2010:151-153 OK
45. T2:48-50 rapporti → T4007:51-53 OK

**T3**
46. T3:109, 164-165 "does not guarantee"; acceso di default → T4002:172-174 OK
47. T3:163, 178 0,25 $/CU-ora, 21.120 query, 5,87 $, 23,48 $, "over 95%" → T3025:113-119 OK
48. T3:112, 107 20-40%; result cache → T3025:45, :52 OK
49. T3:115-117 casi d'uso, "low cost per query" per un altro caso → R2005:84-90 OK
50. T3:117-120 tabelle normali; 100 tabelle solo per il cache warming; 1 ora; 5 s → R2005:725, :499, :237, :385, :745 OK
51. T3:390-391 ARR "last year", 7.200-7.300 clienti → T3022:85, :95 OK
52. T3:373, 376-377 5% una volta l'anno; "the existing model" → T3022:89 OK, ma frase tagliata (M3)
53. T3:398, 402 Amsterdam giugno 2026; 100 M$ di ricerca → T3022:92, :86 OK
54. T3:289 28.000 × 6,75 × 12 → T3015:47-48 OK
55. T3:86 15.129 clienti, 6,23 mld $ → T3033:248, :283 OK
56. T3:85 0,75 $/h ipotesi del blogger → T3036:129 OK
57. T3:75 60 s minimi → T3027:125-126 OK; T3:150 50-100 k$ → T3012:103 OK
58. Bloccate o vuote dichiarate: R2006 (HTTP 403), T5001 (4 righe, solo il titolo) → intestazioni OK

---

## 5. Verdetto per idea

Regola usata: un'idea cade solo con prove; un concorrente prova la domanda e non scarta.

| Idea | Esito della scheda | Verdetto del revisore | Rilievi |
|---|---|---|---|
| T1-A KV cache, cuneo agenti | debole, più debole | **sostenuto**. La prova che il cuneo è in gran parte configurazione Nvidia è solida (T5002-T5004, R7001-R7002). Il "circa zero" del secondo modo è troppo forte (M1); le ricerche nuove (RD001-RD003) mostrano un campo affollato: resta debole, non scartato | M1, M2, B1, B2, B11 |
| T1-B GPU come cache dei modelli | debole, più debole | **sostenuto**; numeri "domanda che cresce" circa 4 volte troppo alti con g = 20% | M2, B4 |
| T1-C HANA | debole | **sostenuto** | — |
| T1-D, E, F, nota MoE | scartati (D solo per AWS) | **sostenuti** (nessun cambio dal giro 2) | — |
| T2-A parco misto | debole, più debole | **sostenuto**; regola applicata bene sulla crescita; domanda ferma senza energia (prudente) | B3, B5 |
| T2-B inferenza che segue la potenza | debole | **sostenuto** (T2010:151-153, T2012:257-258, T2036:21) | — |
| T2-B2 AI grid | debole | **sostenuto** | — |
| T2-C CI senza ricalcolo | scartato come OLIX | **sostenuto** (manca la risorsa scarsa; "zero per runner propri accesi" scritto) | — |
| T2 lasciate / da approfondire | invariate | **sostenute** | — |
| T3-1 Snowflake → DuckDB | debole, più debole | **sostenuto**; calcoli giusti, respingimento M3(c) regge; esito ancora con una frase vecchia | B6, B8 |
| T3-2 log fuori dal SIEM | scartato per Sentinel | **sostenuto** | — |
| T3-3 Oracle Java | scartato come OLIX | **sostenuto** | — |
| T3-4 migrazione con agenti | debole | **sostenuto** | — |
| T3-5 pentest con agenti | debole | **sostenuto, più debole**: per il venditore stesso il test automatico non toglie il pentest umano (T3022:89), quindi la "percentuale della spesa evitata" non ha base | M3, B9 |
| T3 egress, filtri prima del SIEM | da approfondire | **sostenuti** | — |

Scarti senza prove: nessuno. Promozioni troppo generose: nessuna. **Nessun candidato forte**: tutte le idee sono deboli
o scartate come OLIX, ognuna con motivo e prova.

## 6. Verdetto finale

**NON PULITO**: 0 critici, 0 alti, **3 medi** (M1 conclusione "circa zero" di T1-A più forte del modello; M2 regola
"domanda che cresce" applicata in due modi, numeri T1-B circa 4 volte alti; M3 citazione tagliata di T3022:89 nell'idea
5), 11 bassi. Calcoli rilanciati: 14 su 14 identici ai file salvati. Nessun verdetto cambia categoria con i fatti
trovati; la conclusione "nessun candidato forte" regge.
