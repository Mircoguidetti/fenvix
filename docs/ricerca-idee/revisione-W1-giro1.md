# Revisione esterna W1 — giro 1 (14/12/2026)

Oggetto: `docs/ricerca-idee/temi/W1-shock-ram.md` (sotto: "scheda"), calcoli `calcoli/W1_*`, fonti `fonti/W1*`,
U1001, U1002, U1020, U1021, U1023, T1006, T1008, T1032, T1034, S1014. Criteri: `istruzioni-giro-olix-da-zero.md`.
Ruolo: revisore severo. Non ho modificato la scheda, nessun commit.

**Fonti nuove scaricate da me (prefisso RB):** RB001 (Red Hat Research, pagina TeraHeap), RB003 (slide ASPLOS'23 TeraHeap),
RB004 (StorageNewsletter, abstract TOPLAS 2024), RB005 (JEP draft 8359211 G1 automatic heap sizing), RB006 (OBASE, arXiv
2603.00378), RB007 (Clove, arXiv 2605.20370), RB008 (Elastic, JVM settings), RB010 (comunicato Azul 2026 via
FinancialContent), RB013 (arXiv 2305.17723, HANA data volume management). **Bloccate:** RB002 (tesi Univ. Creta, porting
TeraHeap su G1: connection reset), RB009 (vmblog 403), RB011 (blog SAP 403), RB012 (SAP learning 404).
**Repository TeraHeap:** letto con `git clone --depth 1 --filter=blob:none` (accesso in sola lettura, copia in
scratchpad, non nel repo): commit master `e3fa6d4` del 27/1/2024; rami `jdk17` e `develop` fermi al 7/8/2024; ramo `pebs`
fuso l'1/9/2024.

Severità: **ALTA** = cambia un esito o un numero usato per decidere; **MEDIA** = fatto sbagliato o attribuito male, va
corretto; **BASSA** = precisione, contabilità delle fonti.

---

## 1. Calcoli rilanciati

| # | Comando | Esito |
|---|---|---|
| C1 | `python3 -I calcoli/W1_valore_gb_ram.py \| diff - W1_valore_gb_ram.out` | identico |
| C2 | `awk -f calcoli/W1_valore_gb_ram.awk \| diff - W1_valore_gb_ram_awk.out` | identico |
| C3 | `python3 -I calcoli/W1_risparmio_idee.py \| diff - W1_risparmio_idee.out` | identico |
| C4 | `awk -f calcoli/W1_risparmio_idee.awk \| diff - W1_risparmio_idee_awk.out` | identico |
| C5 | Hetzner 259/104−1 (python e awk) | +149,0%: giusto |
| C6 | Rapporto cloud/on-prem: 2,66..2,87 $/GiB-mese contro 0,355..0,729 (5 anni) | 3,6..8,1 (scheda: "4-8", riga 122: arrotonda in su il minimo) |
| C7 | Catena TrendForce dall'indice OVH x6,04 (giugno 2026): ×1,13..1,18 (3Q26) ×1,10..1,15 (4Q26) ×1,03..1,08 (1Q27) | 6,8..7,1 a settembre; 7,7..8,9 a inizio 2027. Klaba dice x9 e x12 [U1023:212]: **non torna**, la scheda non lo segnala |
| C8 | Rapporto RAM/NVMe con il "NVMe x7" della stessa fonte [U1023:216] | 6,04/7 = 0,86: la RAM sarebbe diventata **meno** cara dell'NVMe in proporzione, non 1,87 volte di più |
| C9 | Hetzner con costo di attivazione: 1° anno (104×12+269) contro (259×12+129) [W1029:80-81, W1027:195] | +113% il primo anno, +136% su 36 mesi: resta grande |
| C10 | Stima 4Q26 se i 1.240 $ erano prezzo 2Q26 (articolo 27/7/2026, "circa lo stesso periodo" di Computex [W1010:37,67-71]): 1240×1,13..1,18×1,10..1,15/64 | 24,1..26,3 $/GB (scheda: 21,3..22,3): il valore basso è sottostimato fino al 19% (direzione prudente) |

**Indipendenza dei "due metodi" (punto 2 della richiesta).** I due metodi della tabella (acquisto e affitto) misurano due
cose diverse (prezzo del modulo e listino cloud): non si controllano a vicenda. Il controllo "awk" del metodo 1
(`W1_valore_gb_ram.awk:7-10`) usa gli **stessi cinque prezzi**, moltiplicati per 16 e divisi per 1024: è la stessa divisione
per 64 scritta in un altro ordine, non un secondo modo indipendente. Idem `W1_risparmio_idee.awk:3-10` (per nodo × 20 =
totale flotta: proprietà distributiva). Il controllo awk di `W1_risparmio_idee` **non rifà** il cloud, l'idea C, HANA e il
NameNode. Solo la regressione su c7i/m7i/r7i aggiunge un dato nuovo. L'unico controllo davvero indipendente (indice OVH,
controllo 3) **non torna** (scheda riga 124-126).

---

## 2. Controlli puntuali (fonte e riga)

| # | Affermazione della scheda (riga) | Fonte verificata (file:riga) | Esito |
|---|---|---|---|
| 1 | 2Q26 +58-63% DRAM convenzionale (39) | U1002:126,129 | OK |
| 2 | 3Q26 +13-18% DRAM server (40) | U1001:127; T1032:127 | OK |
| 3 | 4Q26 +10-15%, server sotto-fornita (41) | W1001:126-131 | OK. Ma il +10-15% è DRAM **convenzionale**: per il server TrendForce non dà un numero 4Q26 (W1001:131). Il calcolo lo applica al server (W1_valore_gb_ram.py:16-17) senza dirlo |
| 4 | 1Q27 +3-8% (42) | W1022:25-30 ("via TechPowerUp") | Vero, ma è di **terza** mano (KitGuru → TechPowerUp → TrendForce), non "seconda". W1019 non ha il numero (verificato: grep "1Q27" solo in un titolo MLCC, W1019:147) |
| 5 | 2H27 piatto, 1Q28 calo; caso peggiore 4Q27 (43-44) | W1019:129,133,135; W1008:44,54 | OK |
| 6 | "previsioni fatte a inizio trimestre" (35) | W1001 è del 30/9, W1019 del 27/11 (URL) | Impreciso (BASSA) |
| 7 | RDIMM 2027 +15-20%, carenza 2027 (46-47) | U1001:128-129 | OK |
| 8 | Rincari su chi non ha LTA (48) | U1001:131 | OK |
| 9 | U1001 stesso dice rincari "fino al 2H27" | U1001:132 vs W1019:129 | Revisione interna di TrendForce (giugno → novembre) **non segnalata** (BASSA) |
| 10 | SK hynix "anno peggiore 2027, domanda sopra offerta oltre il 2030" (50-51) | W1004:571,582 (11/7/2026, W1004:549) | Citazione OK |
| 11 | IDC "squilibrio oltre il 2027" (51) | W1006:148 (22/6/2026, W1006:111), "in key segments" | OK ma IDC dice "in alcuni segmenti" (non per forza DDR5 server) |
| 12 | "Previsioni opposte sul 2027... non risolvibile" (50-53) | W1004:571; W1019:129 | **Sbagliato in parte (MEDIA)**: sul 2027 SK hynix ("anno peggiore") e TrendForce (picco nel 2027) **concordano**. Il disaccordo è solo 2028-2030. Inoltre TrendForce è di novembre, SK hynix di luglio, IDC di giugno: la fonte più recente ha dati nuovi (CSP cinesi che tagliano, W1019:130). Non è "non risolvibile": si può dire quale è più recente e su cosa diverge |
| 13 | Tom's: SK hynix ha interesse (52-53) | W1004:591 | OK; manca anche il CEO Acer (W1004:599) che dice lo stesso |
| 14 | Wafer HBM 18/22/30%, bit 8/9/13% (57-58) | W1020:134 | OK |
| 15 | Kim Taewoo: ~30% nel 2027 da ~20% (59) | W1021:118 | OK |
| 16 | "un die HBM = ~3 GB di DDR5, DDR5 tolta 2-3 volte più veloce" attribuito a Samsung (59-60) | W1021:123-124 | **Attribuzione sbagliata (MEDIA)**: lo dice **ijiwei**, non Kim Taewoo |
| 17 | Counterpoint HBM = 3× wafer (60-61) | W1012:105 | OK |
| 18 | Wafer DDR5 RDIMM 64 GB rende più di HBM dal 1Q26 (62-63) | W1020:128 | OK |
| 19 | Amazon RDIMM 2.488 $ e 2.799,99 $, minimo 870 $ (68-69) | W1009:24,220-221,290 | OK. Sono moduli NEMIX (compatibili OEM) al dettaglio; il 2.799,99 è la variante "Red" "13% sopra i pari" (W1009:24) |
| 20 | Samsung benchmark 1.240 $ (70) | W1010:71 | OK (Reuters via Notebookcheck) |
| 21 | WWT 40 $/GB, NVMe 1 $/GB, 40:1 (72-73) | W1043:205 (30/3/2026, W1043:170) | OK come venditore. **Non segnalato**: 40 $/GB a inizio 2026 contro 19,4 $/GB (1.240/64) a metà 2026 e 12 $/GB a fine 2025 [W1012:106]: fattore 2-3 tra fonti quasi contemporanee, mentre TrendForce dice che i prezzi salivano. Il metodo 1 mescola prezzi OEM/contratto e dettaglio/canale senza dire chi paga quale (MEDIA) |
| 22 | Counterpoint 1,50 $/Gbit = 12 $/GB fine 2025 (74) | W1012:85,106 | OK (20/11/2025) |
| 23 | Germania DDR5 ×4,9 (75) | T1034:139 | OK |
| 24 | OVH indice 604/323/148, x9, x12, +87%, +40-59%, 2028 (80-82) | U1023:211-220 (InfoQ, agosto 2026, cita Klaba su acquisti OVH di giugno 2026) | OK. Contraddizione interna: la scheda segnala NVMe x7, **non** segnala HDD x3,5 contro indice 148 (U1023:216) (BASSA) |
| 25 | AWS solo Capacity Blocks +15% gen, ~+20% lug; resto fermo (83-84) | U1023:227; W1016:132-133 | U1023 OK. **W1016 (6/2/2026) non dice "resto fermo"**: parla solo del +15% di gennaio (MEDIA per citazione) |
| 26 | r7i.xlarge 0,2646 $/h, introdotta 16/10/2023 (84-85) | W1024:23,341 | OK. "Invariato" è deduzione: la pagina non mostra lo storico (BASSA) |
| 27 | Prezzi AWS per il metodo 2 | W1023:23-32, W1024:23-32, W1025:24-32 (valore prima dell'etichetta) | OK: OD 0,2016/0,2646/0,1785; 3 anni 0,091/0,120/0,079 |
| 28 | Hetzner dal 1/4/2026, anche contratti esistenti, nessuna eccezione (86-87) | W1018:64,75,91 | OK |
| 29 | Hetzner 15/6/2026: ordini nuovi e ridimensionamenti, niente RAM libera (87-88) | W1014:177-180,186 | OK |
| 30 | AX102 104 € (13/2/2026) → 259 € (88-89) | W1029:28-30,74; W1027:173-190 | OK sui numeri. "13/2/2026" è la data in cui l'aggregatore ha **aggiunto** il piano, non una data di listino verificata; il costo di attivazione è passato da 269 € a 129 € (W1029:81, W1027:195): vedi C9 (BASSA) |
| 31 | Leaseweb "strutturale" (90-91) | U1021:107 | OK |
| 32 | SHI >40 settimane, server "con metà memoria" (92-93) | U1020:106,118 | OK |
| 33 | Utente Proxmox (94) | S1014:51 | OK |
| 34 | "U1023 confermato... RAM 1,87 volte più cara dell'SSD" (98-99) | U1023:211,216; U1002:126,130; W1001:126,138 | **Troppo sicuro (MEDIA)**: con il "NVMe x7" della stessa fonte il rapporto si inverte (C8); TrendForce dà NAND sopra DRAM in 2Q26 (+70-75% contro +58-63%) e in 4Q26 (+15-20% contro +10-15%). "Confermato" va tolto |
| 35 | Elastic: swap → GC "minuti invece di millisecondi", spegnere lo swap (134, 172-173) | W1031:23-24 | OK. Riguarda lo swap classico, non zswap/MGLRU |
| 36 | TMO non evita scansioni GC lente (135, 176) | W1030:173-179, 2227 | È un'affermazione degli **autori** di TeraHeap nei lavori correlati, non un esperimento (BASSA) |
| 37 | GC+S/D fino all'87% (135) | W1030:181 | OK |
| 38 | NameNode 150 byte/oggetto, 1 GB per milione di blocchi (136) | W1045:1441,1453,1460; W1044:24-25 | OK |
| 39 | 4,8 PB su 200 host → 12-36 GB (198-199) | W1045:1499-1525 | OK (Cluster B 12 GB, Cluster A 36 GB) |
| 40 | Redis VM deprecato 2.4, tolto 2.6 (137) | W1034:6,174 | OK |
| 41 | WWT memoria allocata 40-60% sopra l'attiva (138) | W1043:225 | OK (venditore) |
| 42 | CAST AI 20%, 79% (139, 269) | W1047:128,133 | OK (venditore) |
| 43 | HANA EE a GB, blocchi da 64, non scontabile, 1,5 M$ ≈ 1.500-1.600 GB (140, 276) | T1008:38 | OK, ma l'articolo è del **dicembre 2021** (URL) e il prezzo è "a scaglioni": la data non è dichiarata (BASSA) |
| 44 | Supporto 22% (276) | T1006:45 | OK |
| 45 | VMware 300 → 600 sessioni VDI (143-144) | W1042:92 | OK |
| 46 | TeraHeap: 2-8× meno DRAM in Spark, 1,2× in Giraph, +73%/+28% (161-162) | W1030:78-88, 1613-1636 | Numeri presenti, ma vedi rilievo A1 (ALTA): il confronto è contro **Spark-SD**, una configurazione con heap piccolo e cache già spostata su NVMe (W1030:1203-1205, 1382-1385). Le slide ASPLOS (RB003:194,248,269) danno **+54% e 4,6×**, non +73% e 8× |
| 47 | Regioni, carte, GC recintato (159-160) | W1030 (sez. 4) e README del repo | OK |
| 48 | Off-heap Spark / OOC Giraph; G1 lascia fino al 44% di S/D (177-178) | W1030:1671 | OK. Omesso: a pari DRAM TeraHeap batte G1 su JDK17 del **21-48%** (W1030:1671-1674), dato a favore |
| 49 | Compact Object Headers −22% heap SPECjbb2015 (179) | W1032:49-50 | OK (anche −8% CPU) |
| 50 | Serve modificare il framework; hint Giraph +29-55% (181-182) | W1030:195, 463, 1741 | OK. Precisazione: framework modificato, applicazioni dell'utente no (W1030:195) |
| 51 | "Parallel Scavenge su JDK 8 (JDK 17 nelle slide, non verificato)" (183-184) | W1030:844-845; RB003:181-182; RB004:114; repo `jdk17u067/src/hotspot/share/gc/teraHeap/*`, `psParallelCompact.cpp` (96 riferimenti TeraHeap), `g1CollectedHeap.cpp` e `g1FullCollector.cpp` (0) | **Superato (MEDIA)**: JDK 17 è **verificato** (codice nel ramo master, articolo TOPLAS 2024), ma solo con Parallel GC; **G1 no**. Un porting su G1 esiste come tesi dell'Università di Creta (solo risultato di ricerca, RB002 bloccata: non verificato) |
| 52 | TeraHeap FORTH + Red Hat + ANU (186) | W1030:26,36; RB001:11-24 | OK |
| 53 | Panthera superato del 7-69% (187) | W1030:78-88 ("up to 69%") | OK |
| 54 | FlexHeap PLDI 2026: G1, heap contro page cache, +30% ES, +33% Spark, stessi autori (188-189) | W1049:5-26,37-48 | OK. Precisare: FlexHeap è OpenJDK 21, **non** ha un secondo heap su NVMe; codice pubblico (W1049:1333) |
| 55 | Elasticsearch come bersaglio per i "GB grossi" (153, 164, 201) | RB008:86,93,95,101 | **Sbagliato (MEDIA)**: Elastic raccomanda heap ≤50% della RAM e ≤26-30 GB (compressed oops); il resto è page cache del sistema. I GB grossi di Elasticsearch **non** sono nell'heap: TeraHeap non li tocca. Va tolto ES dal bersaglio di A (resta Spark) |
| 56 | Azul 74% (165-166) | RB010:36 | Ora verificato (vedi rilievo A5), ma riguarda **capacità di calcolo** inutilizzata, non RAM |
| 57 | Tesi FORTH 2025 "fino al 50%" (167-169) | W1033:15-23 (abstract) | OK; è una tesi studentesca su arXiv, non revisionata (BASSA) |
| 58 | Licenza TeraHeap "non verificata" (202, 302) | repo: nessun LICENSE in cima; `jdk17u067/LICENSE` e `jdk8u345/LICENSE` = GPLv2 (+ eccezione Classpath dove indicato); file nuovi `gc/teraHeap/*.hpp` senza intestazione di licenza; `allocator/` e `tera_malloc/` senza file di licenza | Ora verificata: vedi rilievo A3 (ALTA) |
| 59 | VMware 2× VM, <5% (5-10% SQL/MySQL), 1:1, −40% TCO (223-224) | W1042:62,73,79-89 | Quasi OK: per VDI la perdita è **0-8%**, non "sotto il 5%" (BASSA) |
| 60 | Swap NVMe "non va confuso"; migrazione rilegge le pagine (230-232) | W1040:108-117,149 | OK |
| 61 | Swap "pagine a caso", tiering recenza/frequenza (232) | W1039:63,67-68 | OK (affermazione di VMware) |
| 62 | Linux ha MGLRU, cgroup **e zswap** [W1040] (233-234) | W1040:106 | zswap **non** è in W1040 (MEDIA-BASSA: attribuzione) |
| 63 | "Un utente scrive che lo swap su NVMe funziona bene" (234) | W1040:149 | È l'**autore** del blog, non "un utente" (BASSA) |
| 64 | Red Hat Peter Xu, KVM Forum 2026, mincore/MADV_PAGEOUT, nessuna data (236-237) | W1040:71,88-89,118-120,149 | OK, ma letto di seconda mano (blog); "finestra 1-3 anni" è deduzione senza nessun dato (MEDIA) |
| 65 | Dragonfly GA, io_uring, "decine di team", Meesho 300 GB/45 GB/−70% (256-261) | W1036:64-88,102 | OK. Dragonfly è "source-available" (W1036:80), non open source |
| 66 | AWS MemoryDB **ed ElastiCache** data tiering, r6gd, +450 µs, 20% (261-262) | W1037:12-19 | MemoryDB OK; **ElastiCache non c'è** in W1037 (BASSA) |
| 67 | Kvrocks "per ridurre il costo della memoria" (262-263) | W1035:11 | OK |
| 68 | W1017 (OVH pricing 2026) | `fonti/W1017-*` esiste | Non dichiarata in nessuna lista (lette/parziali/bloccate) della scheda (BASSA) |

Totale: 10 calcoli rilanciati + 68 controlli su fonte.

---

## 3. Rilievi per idea

### Sezione "shock" e valore del GB

- **S1 (MEDIA)** — riga 50-53: la "contraddizione non risolvibile" è più stretta di come scritta (controllo 12).
  Correzione: "Sul 2027 tutti concordano (picco/anno peggiore). Divergono sul 2028-2030: TrendForce (27/11/2026) vede
  calo dal 1Q28; SK hynix (11/7/2026, parte interessata) e IDC (22/6/2026, 'in alcuni segmenti') vedono tensione oltre.
  La fonte più recente è TrendForce."
- **S2 (MEDIA)** — riga 59-60: attribuire a ijiwei, non a Kim Taewoo (controllo 16).
- **S3 (MEDIA)** — riga 98-99: togliere "confermato" e il 1,87 come fatto; scrivere che la stessa fonte dà anche NVMe x7
  (rapporto 0,86) e che TrendForce vede NAND salire più della DRAM in 2Q26 e 4Q26 (controllo 34, C8).
- **S4 (MEDIA)** — riga 80-82: aggiungere che x9/x12 di Klaba non torna con la catena TrendForce (6,8-7,1 e 7,7-8,9, C7).
- **S5 (MEDIA)** — riga 112-126 e `W1_valore_gb_ram.*`: i "due metodi" non sono un controllo incrociato e l'awk del metodo
  1 non è indipendente (sezione 1). Correzione: dichiararlo; come secondo metodo vero usare una fonte di prezzo diversa
  (es. listino upgrade RAM di un OEM o un preventivo pubblico) o la catena TrendForce da un prezzo base datato; dire per
  ogni prezzo chi lo paga (OEM/contratto, canale, dettaglio). Segnalare lo scarto WWT 40 $/GB (marzo) contro 19,4 $/GB
  (luglio) (controllo 21).
- **S6 (BASSA)** — riga 119-120 e `W1_valore_gb_ram.py:16-17`: se i 1.240 $ sono di giugno (W1010:67-71), manca il +13-18%
  del 3Q26: basso reale 24-26 $/GB (C10). Il +10-15% è DRAM convenzionale, non server.
- **S7 (MEDIA)** — riga 84 cita W1016 per "resto fermo": W1016 non lo dice (controllo 25).
- **S8 (BASSA)** — riga 42 "seconda mano" → terza; riga 35 "inizio trimestre" impreciso; W1017 non dichiarata.

### Idea A — JVM a due heap (TeraHeap)

- **A1 (ALTA)** — riga 161-162 e `W1_risparmio_idee.py:22-25`. "Da 2 a 8 volte meno DRAM a pari prestazioni" è misurato
  contro **Spark-SD**: heap volutamente piccolo e RDD in cache serializzati **già su NVMe** (W1030:1203-1205, 1382-1385);
  la dimensione di H1 è "regolata a mano per ogni carico" (W1030:1405-1407). Non è "meno DRAM rispetto a come il cliente
  gira oggi". Le slide ufficiali ASPLOS dicono 4,6× e +54% (RB003:248,267-269), non 8× e +73%. I carichi sono solo
  SparkBench ML/grafi e LDBC (W1030:1429-1434), con RDD in cache: un job Spark SQL/ETL tipico non è provato.
  Correzione: scrivere "contro Spark con cache su NVMe e heap piccolo; 4,6× nella versione pubblicata"; nel calcolo
  chiamare il −17%/−50% "ipotesi non misurata rispetto alla configurazione del cliente". Il risultato 35-208 mila $
  resta un'ipotesi, non un dato.
- **A2 (MEDIA)** — riga 153, 164, 201: togliere Elasticsearch come bersaglio dei "GB grossi" (controllo 55: heap ≤50% RAM e
  ≤26-30 GB, RB008:86,101). Il bersaglio provato resta Spark (e Giraph). Per ES l'idea pertinente è FlexHeap (W1049), già
  pubblica.
- **A3 (ALTA)** — riga 202-205 e 302 (licenza). Verificato sul repository: niente LICENSE in cima; le parti JDK sono GPLv2
  (OpenJDK); i file TeraHeap nuovi non hanno intestazione; `allocator/` e `tera_malloc/` non hanno licenza (quindi, di
  default, tutti i diritti riservati agli autori). Ultimo commit pubblico 1/9/2024. Conseguenze da scrivere: (a) una JVM
  modificata distribuita al cliente deve essere GPLv2 con sorgenti: il "fossato" non può essere il codice; (b) per usare
  `allocator`/`tera_malloc` serve permesso degli autori o riscrittura; (c) il progetto è fermo da 2 anni, quindi il
  rischio "lo fa Red Hat gratis domani" è **più basso** di come scritto (vedi A4). Questo non fa cadere l'idea: cambia il
  modello (servizio + manutenzione + misura del risparmio, non licenza del codice), coerente con "pilot e percentuale".
- **A4 (MEDIA)** — riga 183-184 e 186-190, 204-205. JDK 17 è verificato (repo `jdk17u067`, RB004:114) ma **solo Parallel
  GC**; G1 e ZGC no (controllo 51). Upstream: nessuna JEP per un secondo heap su storage trovata; OpenJDK lavora invece
  sul ridimensionamento automatico dell'heap (JEP draft 8359211 per G1, aggiornata 6/4/2026, RB005); Red Hat compare
  solo come coautore (RB001, W1049:9). "Assenza di JEP" è una ricerca negativa, non una prova: scrivere "non trovato".
- **A5 (MEDIA, a favore)** — riga 186 "nessun prodotto commerciale" e (3) "chi paga". Manca una prova di domanda forte:
  Azul vende una JVM commerciale (Platform Prime) con l'argomento "meno risorse cloud"; nel suo sondaggio (venditore, 2.000+
  professionisti, Dimensional Research) il **41%** usa "piattaforme Java ad alte prestazioni" per tagliare la spesa cloud
  (RB010:35,53,57). Prova che le aziende **pagano già per una JVM diversa** per risparmiare. Non prova il prezzo né il
  modello a percentuale. Va aggiunto in (1) e (3).
- **A6 (MEDIA)** — riga 211-213 "il rischio è scegliere gli oggetti senza modificare il framework". Esiste già ricerca che
  lo fa: **Clove** (OpenJDK 21, ZGC, oggetti caldi/freddi per profilo, "senza modifiche al codice sorgente", ma su CXL,
  non NVMe) (RB007:126,221-225,846-852). È sia una via tecnica sia un concorrente di ricerca: va citato. OBASE (Google,
  RB006:137,143,152) fa lo stesso per C/C++ e mostra che "fino al 97% dei byte nelle pagine attive è freddo": prova che il
  problema "pagina mista" è riconosciuto.
- **A7 (BASSA)** — Prova che decide (riga 207-210): il README del repo richiede gcc/g++ ≤ 8.5 per compilare la JVM e il
  paper ha usato 256 GB DRAM + 2 TB NVMe; "costo 0 sulla macchina 4 CPU/16 GB" è plausibile ma **non verificato**
  (serve un compilatore vecchio e un disco veloce). La prova (a)/(b)/(c) proposta è però quella giusta: misura proprio il
  punto A1 (G1 con DRAM piena contro TeraHeap con metà DRAM) e la regola severa (G1 + zswap).
- **A8 (MEDIA)** — calcolo cloud (riga 195, `W1_risparmio_idee.py:15`): in cloud l'NVMe locale **non è netto** (servono
  istanze con disco locale, es. famiglie "d"/"i", più care); il prezzo NVMe 3,2 $/GB (`W1_risparmio_idee.py:11`) non ha
  fonte nel commento.
- **Regola severa e 5 criteri (verifica del punto 3):** la regola severa è **sostenuta** dalle fonti (swap: W1031:23-24;
  mmap: W1030:358; off-heap: W1030:1671; JEP 519 −22%: W1032:49-50), ma solo con documenti e affermazioni del paper:
  nessuno ha misurato G1/JDK 21 + zswap + MGLRU. Il "sì" al criterio 2 regge (secondo heap = architettura, non flag).
  Criterio 3 "in parte" regge (con A1). Criterio 4 resta "in parte"; con A5 migliora.
- **NameNode (riga 198-201):** numeri giusti (controlli 38-39) e la conclusione "valore piccolo" è corretta dato il calcolo
  (0,5-3,2 mila $). Manca: il namespace del NameNode è letto a ogni operazione (è dato caldo per natura?) e TeraHeap
  richiederebbe hint in HDFS: **non verificato** da nessuno.

**Verdetto A:** resta il **candidato principale**: nessuna prova lo fa cadere, e due fatti nuovi lo rafforzano (JDK 17
verificato; Azul prova che si paga per una JVM diversa). Ma "forte" oggi poggia su un numero (2-8×) letto con il confronto
sbagliato e su un cliente tipo inventato. Etichetta proposta: **"candidato forte da provare"**, con A1-A4 corretti; il
passo che decide è la prova (a)/(b)/(c) su Spark, non su Elasticsearch.

### Idea B — tiering pagine VM su NVMe (KVM/Proxmox)

- **B1 (MEDIA)** — riga 237 "finestra 1-3 anni": nessun dato; la fonte dice solo "nessuna data" (W1040:149). Scrivere
  "data ignota".
- **B2 (BASSA)** — riga 233-234: zswap non in W1040; "un utente" è l'autore del blog.
- **B3 (BASSA)** — riga 223: VDI 0-8%, non <5%.
- La debolezza è motivata dalla regola severa (configurazione Linux copre gran parte, W1040:106) e dalla difendibilità
  (riga 243), non dal solo concorrente VMware: corretto.

**Verdetto B:** **debole confermato**, con la finestra temporale da togliere.

### Scarti C, D, E

- **C (MEDIA sul ragionamento)** — riga 265: "mercato già coperto" è un concorrente, e per le regole un concorrente **prova
  la domanda** e non scarta. Il motivo valido è il criterio (4): Kvrocks è Apache e gratis (W1035:6,11), AWS lo include
  (W1037:12). Il valore per cliente (5-10 mila $) è calcolato su **un solo carico** di Meesho, non su un cliente intero:
  non prova "poco valore". ElastiCache non è nella fonte. Correzione: "scartato per difendibilità (4): alternativa
  gratuita Apache già pronta", togliere "poco valore" o rifarlo su un cliente vero. **Verdetto C: scarto regge, per il
  motivo (4).**
- **D** — riga 269-272: regola severa provata (requests/limits; CAST AI venditore, W1047:133). **Verdetto D: scarto regge.**
- **E (MEDIA, prova mancante)** — riga 278-280: "solo SAP può cambiare HANA" e "strumenti esistenti (non verificati)":
  lo scarto era senza prova. Prova trovata: HANA ha già **Native Storage Extension**, magazzino "warm" su disco integrato,
  tabelle "page loadable", fino a 1:4 caldo:tiepido (RB013:263-273): è configurazione del software che il cliente ha
  già → regola severa. Aggiungere anche che T1008 è del 2021. **Verdetto E: scarto regge, con la prova RB013.**

---

## 4. Riepilogo

| Severità | Numero | Rilievi |
|---|---|---|
| ALTA | 2 | A1 (confronto 2-8× contro Spark-SD; 4,6× nella versione pubblicata), A3 (licenza GPLv2 + parti senza licenza; repo fermo dal 2024) |
| MEDIA | 14 | S1, S2, S3, S4, S5, S7, A2, A4, A5, A6, A8, B1, C, E |
| BASSA | 8 | S6, S8, A7, B2, B3, controlli 26, 30, 43 |

Nessun rilievo fa cadere un'idea. Le correzioni cambiano: il numero chiave di A, il bersaglio di A (Spark sì, ES no), il
modello di difesa di A (servizio, non codice), le motivazioni degli scarti C ed E.

## Verdetto finale: **NON PULITO**

Motivo: 2 rilievi ALTI su Idea A (il numero di risparmio e la licenza) e 14 MEDI (attribuzioni sbagliate, "confermato" non
sostenuto, controllo indipendente dei calcoli non indipendente). Dopo le correzioni A resta candidato principale.
