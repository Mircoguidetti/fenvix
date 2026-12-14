# W1 — Shock della RAM: chi è limitato dalla DRAM per come è fatto il suo software

Giro "OLIX da zero", 14/12/2026. Ricerca senza memo, registro o altre schede. Ruolo: prima avvocato del diavolo, poi difensore.
**Versione 2 (14/12/2026):** corretta dopo `revisione-W1-giro1.md`. Rilievo per rilievo: `risposta-revisione-W1-giro1.md`.

## Fonti

**Lette per intero (34, ID W, giro 1):** W1001, W1002, W1004, W1006, W1008, W1009, W1010, W1011, W1012, W1014, W1016, W1018,
W1019, W1020, W1021, W1022, W1023, W1024, W1025, W1027, W1029, W1030, W1031, W1032, W1034, W1035, W1036, W1037, W1039,
W1040, W1042, W1043, W1044, W1047.

**Lette in parte (4, giro 1):** W1045 (righe 1378-1566), W1033 (introduzione, configurazione, costi), W1049 (abstract,
introduzione, sezioni 3 e 6), W1038 (scaricata, non usata).

**Lette nel giro 2 (risposta alla revisione):** W4002 (paper ASPLOS 2023 di TeraHeap, versione pubblicata: configurazione,
figura 6, sezioni 7.1-7.5), W4005-W4007 (documentazione Spark: livelli di cache, tuning, cache SQL; letti i paragrafi
pertinenti), W4008 e W4009 (blog OVHcloud di prima mano), W4010 (Clubic), W4011 (The Register), W4012-W4015 (listini AWS
m6i/m6id/r6i/r6id), W4016 (listino componenti Hetzner), W4017 (tracker prezzi RDIMM), W4020 (indice VDURA SSD), W4021
(tracker prezzi SSD), W4022 (Databricks), W4023 (listino EMR). Più le fonti del revisore RB001, RB003, RB004, RB005, RB007,
RB008, RB010, RB013 e T1028 (già salvata in un giro precedente). Repository TeraHeap letto in sola lettura (copia nello
scratchpad, non nel repo).

**Fonti già salvate da giri precedenti, rilette per intero (permesso dalle istruzioni):** U1001, U1002, U1020, U1021,
U1023, T1032, T1034, S1014, T1006, T1008. **W1017** (blog OVH US "Cloud Infrastructure Pricing in 2026") era scaricata nel
giro 1 ma non dichiarata: letta nel giro 2.

**Bloccate:** W1003 guru3d (403), W1005 tweaktown (403), W1007 techrepublic (403), W1013 e W1026 docs.hetzner (404),
W1015 datacenterdynamics (403), W1041 phoronix (403), W1046 businesswire/Azul (403), W1048 GitHub (403, giro 1);
W4001 articolo TOPLAS su dl.acm.org (403), W4003 tesi Charalambous "TeraHeap su G1" (connessione chiusa, come RB002),
W4004 portale ANU (403), W4019 Zones (403). W4018 (pagina Dell del modulo 64 GB) scaricata ma senza prezzo.

**Come ho letto:** file scaricati con `prendi.py`; letti a blocchi con `sed -n`. Nessun WebFetch.

---

## 1. Lo shock: i numeri verificati

**Cosa vendiamo e a chi (riga obbligatoria prima dei numeri):** software che fa girare applicazioni con meno DRAM, venduto
ad aziende che comprano o affittano server (non iperscalatori), pagato a percentuale dei GB/server non comprati.
I numeri qui sotto contano solo DRAM server e prezzi pagati da chi compra/affitta server. Niente numeri su telefoni o PC,
tranne dove dicono qualcosa sulla scarsità generale (segnato).

### Prezzi contrattuali DRAM per trimestre (TrendForce; data del comunicato tra parentesi)

| Trimestre | Variazione prevista | Su cosa | Fonte |
|---|---|---|---|
| 2Q26 | +58-63% sul trimestre prima | DRAM convenzionale (tutte) | [fonte: U1002, 31/3/2026] |
| 3Q26 | +13-18% | DRAM server | [fonte: U1001, 9/7/2026; T1032] |
| 4Q26 | +10-15% | DRAM **convenzionale**; per la DRAM server solo "ancora sotto-fornita", **nessun numero** | [fonte: W1001, 30/9/2026] |
| 1Q27 | +3-8% | DRAM convenzionale | [fonte: W1022, di **terza mano**: KitGuru che cita TechPowerUp che cita TrendForce; il comunicato W1019 non ha il numero nel testo] |
| 2H27 | possibile piatto | base case TrendForce | [fonte: W1019, 27/11/2026; W1008] |
| 1Q28 | calo in tutte le categorie | base case; nel caso peggiore calo già da 4Q27 | [fonte: W1019] |

- TrendForce ha **rivisto** la sua previsione: a luglio scriveva rincari trimestrali "fino al 2H27" [fonte: U1001:132]; a
  novembre vede il 2H27 piatto [fonte: W1019:129].
- Offerta 2027: bit RDIMM solo +15-20% sull'anno, meno della crescita delle CPU server; "carenza di DRAM server già
  prevista per il 2027" [fonte: U1001].
- Chi ha contratti lunghi (LTA) è protetto: dal 3Q26 i rincari cadono soprattutto su **chi non ha LTA** [fonte: U1001:131].
  [deduzione] È esattamente il nostro cliente: aziende medie, hosting medi, non iperscalatori.
- **Sul 2027 le fonti concordano:** SK hynix "il 2027 sarà l'anno peggiore lato offerta" [fonte: W1004, 11/7/2026] e
  TrendForce vede il picco nel 2027 [fonte: W1019]. **Divergono sul 2028-2030:** TrendForce (27/11/2026, la fonte più
  recente, con un dato nuovo: i CSP cinesi tagliano gli ordini dal 4Q26 [W1019:130]) vede il calo dal 1Q28; SK hynix
  (parte interessata, "domanda sopra l'offerta oltre il 2030" [W1004]) e IDC (22/6/2026, "oltre il 2027 in alcuni
  segmenti" [W1006:148]) vedono tensione più lunga. Tom's Hardware ricorda che SK hynix ha interesse a dirlo [W1004:591];
  la stessa pagina ha un titolo collegato "il CEO di Acer dice che i produttori gonfiano la paura del 2030" [W1004:599]
  (solo il titolo: articolo non letto).

### Quanto l'HBM toglie alla DDR5

- Wafer HBM / wafer DRAM totali (primi 3 produttori): ~18% fine 2025, ~22% fine 2026, ~30% fine 2027. In bit l'HBM è solo
  8%, 9%, 13% [fonte: W1020].
- Samsung (vicepresidente Kim Taewoo, via Reuters): HBM "quasi 30% della capacità wafer DRAM" nel 2027, da ~20% oggi
  [fonte: W1021:118]. Secondo **ijiwei** (non Samsung) un die HBM occupa l'area di ~3 GB di DDR5, quindi la DDR5 viene tolta
  "due-tre volte più veloce" [fonte: W1021:123-124]. Counterpoint: l'HBM consuma 3 volte i wafer della DRAM normale
  [fonte: W1012].
- **Avvocato del diavolo:** TrendForce scrive che dal 1Q26 un wafer di DDR5 RDIMM 64 GB rende **più** di un wafer HBM
  [fonte: W1020]. [deduzione] I produttori hanno un motivo economico per rimettere capacità sulla DDR5 server.

### Prezzi pagati, con chi li paga

| Prezzo | Chi lo paga (canale) | Data | Fonte |
|---|---|---|---|
| 64 GB RDIMM "benchmark" Samsung 1.240 $ (19,4 $/GB) | contratto grandi clienti (Reuters) | articolo 27/7/2026, "circa lo stesso periodo" di Computex | [W1010:37,67-71] |
| DDR5 server ~1,50 $/Gbit = 12 $/GB | mercato contratto (Counterpoint) | 20/11/2025 | [W1012:85,106] |
| DDR5 RDIMM ~40 $/GB, NVMe enterprise ~1 $/GB (40:1) | rivenditore (WWT, **venditore**) | 30/3/2026 | [W1043:170,205] |
| NEMIX 64 GB 2.488 $ e 2.799,99 $ (38,9 e 43,8 $/GB) | dettaglio Amazon USA, moduli compatibili OEM | 13/12/2026 | [W1009] |
| 64 GB RDIMM 2.537 $ (39,6 $/GB); mediana 40,9 $/GB | dettaglio Amazon USA (tracker) | 11/12/2026 | [W4017:92,100-101] |
| NVMe enterprise U.2 più economico 504 $/TB | dettaglio Amazon USA (tracker) | 2/12/2026 | [W4021:223] |
| SSD enterprise 30 TB TLC 22.600 $ (0,75 $/GB), era 3.460 $ nel 3Q25 | indice di un **venditore** di storage (VDURA) | 3Q26 | [W4020:52,59-85] |

- **Scarto tra fonti quasi contemporanee (segnalato dal revisore):** 40 $/GB a marzo (WWT) contro 19,4 $/GB a luglio
  (Samsung, contratto). Non è una contraddizione sui prezzi ma una differenza di **canale**: il contratto dei grandi
  clienti contro il prezzo di un rivenditore. Il dettaglio di dicembre (39-44 $/GB) è vicino al rivenditore.
- Consumer, solo come segnale: Germania DDR5 ~4,9 volte l'anno prima ad agosto 2026 [fonte: T1034]; dicembre 2026 "massimo
  storico" [fonte: W1011].

### Cosa dicono cloud e hosting

- **OVHcloud, di prima mano:** "la DDR5 costa sei volte un anno fa" (blog di Klaba, 17/8/2026) [fonte: W4008:1355]. Un blog
  precedente (in vigore dal 1/4/2026, oggi "superato") prevedeva +250-300% a fine 2026 su settembre 2025 [fonte:
  W4009:473,488]: la previsione è stata superata dai fatti. Rincari server da settembre: Gen 2026 +51% in media, Gen 2024
  +28%, Game 2026 +87% [fonte: W4010:121-122]; per le opzioni già installate un passaggio pieno del costo avrebbe richiesto
  RAM +127% e dischi +89% [fonte: W4010:132].
- **OVHcloud, di seconda mano** (post di Klaba su X, letto da giornalisti, tradotto dal francese): indice giugno 2026 su
  giugno 2025 RAM 604, SSD 323, dischi 148 (grafico); "x9 a settembre, x12 inizio 2027"; "NVMe x7, dischi x3,5" senza data;
  "durerà fino al 2028" [fonte: U1023:211-220; W4011:104; W4010:138].
  - **x9 e x12 non tornano con TrendForce:** partendo da x6,04 a giugno, la catena TrendForce dà x6,8-7,1 a settembre e
    x7,7-8,9 a inizio 2027: Klaba sta 26-32% e 36-55% sopra (`calcoli/W1_rapporto_ram_nvme.out`, sezione 4).
    [deduzione, non verificata] Possibile motivo: OVH compra "mese per mese, senza garanzia sul prezzo" [U1023:224-226;
    W4010:132], cioè è un compratore senza LTA, e TrendForce dice che i rincari cadono su chi non ha LTA [U1001:131]; la
    media dei contratti TrendForce sottostima quindi chi compra come OVH.
- **AWS**: ha alzato solo le Capacity Blocks GPU (+15% gennaio, ~+20% luglio) e "ha lasciato il resto del catalogo" [fonte:
  U1023:227]; W1016 conferma solo il +15% di gennaio [W1016:130-133]. Listino attuale: r7i.xlarge 0,2646 $/ora
  [W1024:23], r6i.xlarge 0,252 $/ora [W4014:23]. [deduzione] Il listino non mostra lo storico: "invariato" è dedotto dal
  fatto che AWS non ha annunciato rincari. Gli iperscalatori comprano con LTA.
- **Hetzner**: aumenti dal 1/4/2026 anche sui contratti esistenti, "nessuna eccezione questa volta" [fonte: W1018]; dal
  15/6/2026 nuovi prezzi su ordini nuovi e ridimensionamenti [fonte: W1014]. AX102 (Ryzen 9 7950X3D, 128 GB DDR5 ECC,
  2x1,92 TB NVMe): 104 €/mese in un aggregatore che ha **aggiunto** il piano il 13/2/2026 (non è una data di listino
  verificata) [W1029] e 259 €/mese oggi [W1027]: +149% al mese; con il costo di attivazione (269 € prima, 129 € oggi)
  **+113% il primo anno, +136% su 36 mesi** (`calcoli/W1_valore_gb_v2.out`, ultima sezione).
  **Listino componenti Hetzner (prima mano, 1/12/2026):** RAM DDR5 Reg. ECC 140 $/mese ogni 64 GB, NVMe Datacenter
  7,68 TB 300 $/mese [fonte: W4016].
- **Leaseweb**: prezzi su per RAM e NAND, opzioni VPS economiche in calo "strutturale" [fonte: U1021].
- **SHI** (rivenditore): tempi di consegna DRAM oltre 40 settimane; consiglia server 2026 "con metà memoria" [fonte: U1020].
- Un utente Proxmox progetta un cluster minimizzando i GB "per via della carenza di DRAM" [fonte: S1014].

### Rapporto prezzo RAM/SSD (corretto)

- **Il giro 1 scriveva "RAM 1,87 volte più cara dell'SSD, confermato": ritirato.** Il dato 1,87 viene solo dal grafico OVH
  (RAM 604 / SSD 323). Nella **stessa** fonte Klaba dice "NVMe x7": con quello il rapporto è 0,86. Altre fonti
  (`calcoli/W1_rapporto_ram_nvme.out`):
  - VDURA (SSD enterprise): x5,46 dal 3Q25 al 2Q26, x6,53 al 3Q26 [W4020]; contro RAM OVH x6,04 → ~1,1.
  - TrendForce contratti 2Q-4Q26: DRAM x1,96-2,21, NAND x2,02-2,27 → DRAM/NAND 0,86-1,10 [U1002, U1001, W1001, W4021:95].
  - **Conclusione:** dal 2025 la RAM **non** è diventata chiaramente più cara dell'SSD: le fonti vanno da 0,86 a 1,87, e
    quelle concordi (VDURA, TrendForce, "NVMe x7") stanno intorno a 0,9-1,1. Il grafico OVH (SSD 323) è il valore isolato.
- **Perché "NVMe x7" e "SSD 323" nella stessa fonte** (non risolvibile senza il post originale, non letto): i due numeri
  hanno base o data diversa. Prove: x7/3,23 = 2,17 e dischi x3,5/1,48 = 2,36, simili a x12/6,04 = 1,99: [deduzione] "x7" e
  "x3,5" sono probabilmente valori più recenti (agosto o previsione) dell'indice di giugno, oppure l'indice "SSD" è un mix
  (SATA, NVMe, contratti vecchi). VDURA (x6,5 ad agosto) è più vicino a "x7" che a "3,23".
- **Livello assoluto oggi** (stesso canale, `calcoli/W1_valore_gb_v2.out`): dettaglio Amazon 79:1; contratto/VDURA
  28-35:1; listino Hetzner 30-91:1; AWS NVMe locale 18-25:1; WWT (marzo) 40:1 [W1043]. **Il vantaggio "metti su NVMe" resta
  di decine di volte; non è cresciuto nel 2026.**
- TrendForce: nel 4Q26 gli SSD enterprise sono l'unica memoria con rincari che accelerano [fonte: W1001]; a novembre ha
  ridotto il 4Q26 NAND a +8-13% e prevede NAND −0-5% nel 1Q27 [fonte: W4021:95, di seconda mano].

---

## 2. Quanto vale 1 GB di RAM non comprato (tre metodi con dati diversi, netti del costo NVMe)

Calcoli: `calcoli/W1_valore_gb_v2.py` (+ `.out`) e secondo modo `calcoli/W1_valore_gb_v2.awk` (+ `_awk.out`).
**Cosa si conta:** prezzo del GB di DRAM tolto **meno** il costo di k = 1-2 GB di NVMe messi al suo posto (k è
un'ipotesi). **Non** si contano elettricità, slot, licenze per socket, server in più: valore prudente.
**Correzione del giro 1:** i "due metodi" del giro 1 (acquisto e affitto) misuravano cose diverse e l'awk rifaceva la
stessa divisione. Ora ogni metodo ha **dati di fonte, canale e data diversi**, e l'awk usa altri dati o altri conti.

| Metodo | Dati | Python | Secondo modo (awk) |
|---|---|---|---|
| A. Moduli (acquisto) | contratto: Samsung 1.240 $ [W1010] × 3Q26 [U1001] × 4Q26 [W1001]; dettaglio: Amazon [W1009, W4017]; NVMe 0,50-0,75 $/GB [W4021, W4020] | **19,8-43,2 $/GB** una tantum netto (lordo 21,3-43,8) | catena da Counterpoint 12 $/GB [W1012] (manca il 1Q26: limite basso): 22,1-26,0 $/GB netto |
| B. Listino fornitore server (Hetzner, noleggio) | passi RAM DDR5 Reg. ECC e NVMe DC dello stesso listino [W4016] | **24,5-36,3 $/GB-anno** netto (2,19-3,06 $/GB-mese lordo) | pacchetti di upgrade e NVMe non-DC: 34,4-41,2 $/GB-anno |
| C. Listino cloud (AWS) | r7i-m7i, r6i-m6i; NVMe = variante "d" meno quella senza disco [W1023-W1025, W4012-W4015] | RAM **2,74-2,87 $/GiB-mese** on-demand, 1,23-1,32 riservata 3 anni; NVMe locale 0,05-0,16 $/GB-mese | minimi quadrati su 4 istanze: 2,85 e 1,25 $/GiB-mese |
| C'. EMR Serverless | prezzo memoria separato [W4023:282] | 4,22 $/GB-mese = 50,6 $/GB-anno (lordo) | stesso numero |

Lettura:
- **A contro B (fonti indipendenti):** il noleggio Hetzner vale 1,8-5,2 volte il modulo ammortizzato su 36 mesi; 7-20 mesi
  di noleggio pagano il modulo. [deduzione] Coerente con un fornitore che ripaga il modulo in 1-2 anni e copre energia e
  rischio. I due metodi non danno lo stesso numero (non devono: uno è acquisto, l'altro noleggio), ma si spiegano a vicenda.
- **A, valore basso:** se i 1.240 $ erano prezzo di giugno (articolo del 27/7), mancava il +13-18% del 3Q26: il basso sale
  da 21,3 a **24,1-26,3 $/GB** (rilievo S6, accettato). Il +10-15% del 4Q26 è DRAM convenzionale: applicarlo al server è
  un'**ipotesi** (TrendForce non dà il numero server per il 4Q26).
- **Cloud, il punto nuovo (rilievo A8):** l'NVMe in cloud non è gratis né libero. Su AWS dimezzare la RAM di un'istanza
  r6i.xlarge passando a m6id.xlarge (che ha 237 GB di NVMe locale) fa risparmiare solo il **5,8%** on-demand (9,6% riservata
  3 anni); se il cliente ha **già** istanze con NVMe locale (r6id → m6id) il risparmio è **21,4-21,5%** dell'istanza. Quindi
  in cloud l'idea A conviene a chi usa già istanze con disco locale.
- **Quota della RAM nella bolletta:** in r6i.xlarge la RAM vale il **47-48%** del prezzo; in EMR Serverless, per un worker
  4 vCPU/30 GB, la memoria è il **45%** del costo (`W1_valore_gb_v2.out`).
- Controllo indice OVH (giro 1): resta in contraddizione; vedi sezione 1.

---

## 3. Chi è limitato dalla RAM per come è costruito il software (mappa)

| Software | Perché è legato alla DRAM | Prova |
|---|---|---|
| JVM con heap grandi (Spark, Giraph, servizi Java) | Il GC visita tutto l'heap: con lo swap una GC può durare "minuti invece di millisecondi"; Elastic dice di spegnere lo swap. | [W1031:23-24] (swap classico, non zswap/MGLRU) |
| idem | Heap su disco con mmap: "l'overhead di GC cresce drasticamente"; GC + serializzazione fino all'87% del tempo in Spark/Giraph. Secondo gli **autori** di TeraHeap (lavori correlati, non un loro esperimento) TMO "non evita le scansioni GC lente". | [W1030:181, 358; 173-179] |
| Elasticsearch | **Non** è un caso di heap grande: Elastic raccomanda heap ≤50% della RAM e ≤26-30 GB; il resto è cache del sistema operativo. | [RB008:86,101] |
| HDFS NameNode | Tiene **tutto** lo spazio dei nomi in RAM; ~150 byte per oggetto; 1 GB di heap per milione di blocchi. | [W1045, W1044] |
| Redis / cache | Tutto in RAM per scelta; il "Virtual Memory" di Redis fu deprecato in 2.4 e tolto in 2.6. | [W1034] |
| Macchine virtuali | Memoria allocata molto sopra quella attiva ("spesso 40-60%", venditore). | [W1043:225] |
| Kubernetes | Uso medio memoria 20%, overprovisioning 79% (CAST AI, venditore). | [W1047] |
| SAP HANA | Licenza Enterprise Edition a GB, blocchi da 64 GB, ~1,5 M$ ≈ 1.500-1.600 GB (articolo del **dicembre 2021**, prezzo "a scaglioni"). | [T1008:38] |

Non studiati in questo giro: CI, browser headless, ambienti di sviluppo, simulazione, bioinformatica, server di gioco.

---

## 4. Le idee

### Idea A — JVM a due heap: heap caldo in DRAM, heap freddo su NVMe con il GC che non lo visita

**Cosa vendiamo e a chi:** un **servizio**: una JVM OpenJDK modificata (codice GPLv2, sorgenti consegnati al cliente),
l'integrazione con Spark e la **misura del risparmio**, a chi esegue Spark con heap grandi e dati in cache (ML, grafi,
API RDD) su server propri, in hosting o in cloud con NVMe locale; pilot a prezzo fisso, poi percentuale dei GB/istanze
non pagati.

**Le 5 caratteristiche OLIX**
1. Collo di bottiglia: **sì**. DRAM server rincarata e scarsa almeno per tutto il 2027 (sezione 1); clienti senza LTA i più
   colpiti [U1001:131].
2. Architettura alternativa: **sì**. Non è tuning del GC: secondo heap con regioni, tabella di carte apposta e GC
   "recintato" che non entra nell'heap su NVMe [W1030; W4002].
3. Vantaggio strutturale: **in parte, con prove di laboratorio** (numeri della versione **pubblicata**, ASPLOS 2023):
   - **Meno DRAM: 1,3-4,6 volte in Spark, 1,2 volte in Giraph** a prestazioni pari o migliori [W4002:38, 794-797]. Il
     "2-8×" del giro 1 veniva dal preprint arXiv (W1030) e va sostituito.
   - **Contro cosa:** Spark-SD = heap in DRAM (DRAM meno 16 GB: es. 64 GB su 80), RDD in cache nell'heap fino al 50%, il
     resto serializzato su NVMe [W4002:536-538, 555]: è il comportamento di Spark con cache "memoria e disco"
     [W4005:2650-2654] e con la cache serializzata che la guida di Spark consiglia contro il GC [W4006:303-308]. Nella
     figura 6 Spark-SD è provato anche con **molta più DRAM** (PageRank 48/80/144 GB, CC 50/84/152 GB) mentre TeraHeap
     usa 32-33 GB [W4002:671]: il 4,6× è "TeraHeap con 33 GB contro Spark con 152 GB e cache su disco".
   - **Cosa manca:** nessun confronto contro Spark con tutto in DRAM (servirebbe ~1 TB di heap per 32 GB di dati
     [W4002:555]: nessuno lo fa); nessun confronto di **DRAM** contro G1 (solo a pari DRAM: TeraHeap +21-48% su G1/JDK17
     [W4002:902-907]); carichi solo SparkBench ML/grafi e LDBC, con RDD in cache; Spark SQL/ETL non provato. La dimensione
     di H1 è regolata a mano per ogni carico [W4002:613-615].
   - A pari DRAM: fino a +73% (Spark, BC) e +28% (Giraph) [W4002:37, 606]; le slide mostrano +54% su soli 3 carichi
     [RB003:194]. Versione TOPLAS 2024: anche Neo4j Graph Data Science +26% [RB004:114] (testo completo bloccato, W4001).
4. Mercato grande: **in parte, migliorato**. Spark: Databricks 7 miliardi $ di ricavi annualizzati, >1.000 clienti sopra
   1 M$/anno [W4022:165-170] (ricavi Databricks, a cui si aggiungono le macchine cloud); AWS EMR fa pagare la memoria degli
   executor a parte (EMR Serverless 0,0057785 $/GB-ora) [W4023:282]; la RAM vale il 45-48% del costo di calcolo
   (sezione 2). Azul vende già una JVM commerciale "per spendere meno in cloud": il 41% degli intervistati usa una
   "piattaforma Java ad alte prestazioni" per tagliare la spesa cloud [RB010:35] (sondaggio di un venditore, 2.039
   persone). **Non verificato:** quanta parte dei job Spark tiene oggetti Java nell'heap (ML, grafi, RDD) e quanta usa
   formati binari (la cache di Spark SQL è colonnare e compressa [W4007:78-84]).
5. Nuova economia: **in parte**. Server con meno GB per core: la tesi FORTH 2025 (studentesca, non revisionata) stima costo
   cloud "fino al 50%" più basso [W1033:21-23].

**Regola severa — perché la configurazione esistente non basta**
- Swap/zswap sotto la JVM: il GC tocca tutto l'heap; con lo swap le GC durano minuti; Elastic consiglia di spegnere lo swap
  [W1031:23-24]. **Nessuno ha misurato G1/JDK 21 + zswap + MGLRU**: va nella prova.
- Cache serializzata o off-heap di Spark (configurazione esistente): è proprio Spark-SD; costo di serializzazione fino al
  47% del tempo [RB003:51]; G1 riduce la GC ma lascia fino al 44% di serializzazione [W4002:902-907].
- Heap su storage con mmap: "overhead di GC drasticamente più alto" [W1030:358; RB003:59-64].
- Compact Object Headers (JDK 24/25): −22% di heap in SPECjbb2015 [W1032:49-50]: è il "risparmio del 10-20%".
- **Avvocato del diavolo:** TeraHeap richiede suggerimenti nel **framework** (Spark e Giraph modificati; le applicazioni
  dell'utente no) [W1030:195]; senza suggerimenti va peggio [W1030:1741]. Esiste ricerca che sceglie gli oggetti **senza**
  modificare il codice: **Clove** (OpenJDK 21, ZGC, profilo caldo/freddo, ma su CXL e non su NVMe) [RB007:126,225]; OBASE
  (Google, C/C++) mostra fino al 97% di byte freddi nelle pagine attive [RB006]. Sono una via tecnica e un concorrente di
  ricerca.

**G1 e ZGC: stato e cosa servirebbe**
- **Stato verificato:** il codice pubblico supporta JDK 8 e **JDK 17** (cartelle `jdk8u345`, `jdk17u067`; TOPLAS: "OpenJDK8 e
  OpenJDK17" [RB004:114]) **solo con Parallel GC**: nel repo, righe che citano TeraHeap in `gc/parallel` 225, in `gc/g1` 0,
  in `gc/z` 0 (lettura del repo, commit `e3fa6d48`). Un porting su G1 esiste come tesi (W4003/RB002 bloccate: non
  verificato).
- **Serve davvero G1?** Spark 4.0 usa JDK 17 e quindi G1 come predefinito [W4006:361]; per i job batch cambiare GC è un
  flag. A pari DRAM TeraHeap (Parallel) batte G1 del 21-48% [W4002:907]. [deduzione] Per Spark batch il porting su G1
  **non** è un prerequisito; lo è per servizi Java a bassa latenza.
- **Cosa servirebbe per G1** (dal codice e dal paper, non provato): spazio H2 fuori dalle regioni G1; barriera di scrittura
  per i riferimenti H2→H1 in interprete, C1 e C2 (già fatto per Parallel [RB003:183]); escludere H2 dalla marcatura
  concorrente e dalle raccolte miste; spostare oggetti in H2 durante l'evacuazione (G1 fa raramente GC completi). Il paper
  propone di usare H2 anche per gli oggetti "humongous" che in G1 frammentano l'heap [W4002:910-922].
- **Per ZGC**: barriere di lettura e puntatori colorati; H2 dovrebbe stare fuori dallo spazio gestito e le barriere
  dovrebbero riconoscerlo. Nessuna fonte lo ha provato. Mattone vicino: FlexHeap (stessi autori) è in G1/OpenJDK 21, codice
  pubblico [W1049:1333-1335], ma **non** ha un secondo heap su NVMe.
- **Upstream:** nessuna JEP per un secondo heap su storage **trovata** (ricerca negativa, non prova); OpenJDK lavora al
  ridimensionamento automatico dell'heap di G1 (JEP draft 8359211, aggiornata 6/4/2026) [RB005].

**(1) Chi lo vende già:** nessun prodotto commerciale trovato. Esistono: TeraHeap (FORTH + Red Hat + ANU, ASPLOS 2023,
TOPLAS 2024) [W4002; RB001; RB004]; Panthera (superato del 7-69%) [W4002]; FlexHeap (PLDI 2026, heap contro page cache in
G1, +30% Elasticsearch, +33% Spark a pari DRAM) [W1049]; Clove (ricerca, CXL) [RB007]. Azul vende una JVM commerciale per
risparmiare risorse cloud [RB010]: **prova che si paga per una JVM diversa**.
**(2) I clienti se lo fanno in casa?** Solo a livello di framework (cache serializzata, off-heap Spark, out-of-core Giraph)
con i limiti sopra. Una JVM modificata in casa: nessun esempio trovato fuori dalla ricerca.
**(3) Chi paga e quanto** (`calcoli/W1_risparmio_A_v2.py` e `.awk`; sostituisce la parte A di `W1_risparmio_idee.*`):
il responsabile piattaforma dati di chi esegue Spark: clienti Databricks ed EMR (le macchine sono pagate a parte, la
memoria è ~45-48% del costo), Spark su Kubernetes in azienda (RAM comprata, metodo A). Riduzione di DRAM **ipotizzata**
17-50% (misurata 17-78% solo su ML/grafi con cache).

| Per 1 TB di RAM executor | Risparmio cliente | Nostra quota 30% |
|---|---|---|
| on-prem, acquisto | 3,4-22,1 mila $ una tantum | 1,0-6,6 mila $ |
| hosting, noleggio | 4,2-18,6 mila $/anno | 1,3-5,6 mila $/anno |
| cloud, NVMe locale già presente | 2,5-17,7 mila $/anno | 0,8-5,3 mila $/anno |
| cloud, NVMe da aggiungere | 1,0-4,1 mila $/anno | 0,3-1,2 mila $/anno |
| EMR Serverless (lordo, storage non contato) | 8,6-25,9 mila $/anno | 2,6-7,8 mila $/anno |

Cliente esempio 10 TB (ipotesi del giro 1): on-prem 34-221 mila $; cloud con NVMe 25-177 mila $/anno; cloud senza NVMe
10-41 mila $/anno. Esempio del listino EMR su EKS (100 × r5.2xlarge = 6.400 GB [W4023:270], esempio di AWS, non un cliente):
cloud con NVMe 16-110 mila $/anno. **Tutto questo è un'ipotesi, non un dato:** nessuno ha misurato la riduzione sulla
configurazione reale di un cliente. **Misura per farsi pagare:** GB di RAM (o istanze) per job prima/dopo, a parità di
tempo del job, letti dalle fatture cloud o dall'inventario.
**Nota sul NameNode:** con la regola Cloudera, 4,8 PB su 200 host richiedono 12-36 GB di heap [W1045]; due NameNode =
0,5-3,2 mila $ di RAM (`W1_risparmio_idee.out`): valore piccolo. Non verificato: se il namespace (letto a ogni operazione)
abbia parti fredde, e quali suggerimenti servirebbero in HDFS.
**(4) Difendibile contro "lo rifaccio con Claude e open source"?** In parte, e **non con il codice**:
- **Licenza (verificata sul repo):** nessun file di licenza in cima; le parti JDK sono GPLv2 (`jdk17u067/LICENSE`); i file
  nuovi `gc/teraHeap/*` non hanno intestazione di licenza; `allocator/` e `tera_malloc/` (30 file, ~81 KB) non hanno
  licenza: per legge restano degli autori.
- **Cosa significa per il prodotto:** (a) la JVM consegnata al cliente è un'opera derivata di OpenJDK: va data con i
  sorgenti sotto GPLv2; il cliente può ridistribuirla. Il codice non è un segreto né un fossato. (b) `allocator` e
  `tera_malloc` vanno riscritti (piccoli) o serve un permesso scritto degli autori; il codice nostro (servizio di misura,
  strumenti di scelta degli oggetti, integrazione Spark fuori dalla JVM) può restare nostro. (c) Modello coerente con
  "pilot e percentuale": si vende **la misura del risparmio, l'integrazione e la manutenzione a ogni rilascio JDK/Spark**,
  come fanno i venditori di build OpenJDK supportate [RB010:59]. (d) Il nome "TeraHeap" è dei ricercatori: non usarlo.
- **Stato del codice:** ramo principale fermo al 27/1/2024 (`e3fa6d48`); rami `develop` 7/8/2024, `jdk17` 1/9/2024;
  ultimo commit pubblico nel ramo `pebs` il **17/7/2025** (verificato). Il gruppo pubblica ancora (FlexHeap, giugno 2026)
  ma non ha portato TeraHeap su G1/JDK 21. [deduzione] Il rischio "lo fa Red Hat/OpenJDK gratis domani" è **più basso** di
  come scritto nel giro 1, ma il codice resta pubblico e chiunque può partire da lì.

**Prova che decide (descritta, NON fatta: non autorizzata da Mirko):** solo Spark (non Elasticsearch). Carichi: due
SparkBench con RDD in cache (PageRank, regressione logistica) **e** una query TPC-DS con DataFrame in cache.
Configurazioni: (a) G1/JDK 17 con DRAM X (il default di Spark 4); (a') Parallel GC con DRAM X; (b) G1 con DRAM X/2 +
zswap/MGLRU su SSD; (c) TeraHeap (Parallel, JDK 17) con DRAM X/2. Misurare tempo totale, tempo GC, serializzazione, I/O
su SSD. Regge se (c) sta entro ~10% di (a) e (b) no. **Costo e fattibilità sulla macchina 4 CPU/16 GB: non verificati.** Il
README chiede gcc/g++ ≤ 8.5 per compilare la JVM [repo README.md:37] e il paper usava 256 GB di DRAM e 2 TB NVMe
[W4002, tabella 1]; su 16 GB servono dataset piccoli (8-12 GB) e i limiti di memoria con cgroup.

**Esito: candidato forte da provare.** Nessuna prova lo fa cadere. Il numero chiave corretto è 1,3-4,6× contro Spark con
cache su disco (misurato solo su ML/grafi). Da verificare con la prova: (1) il guadagno su Spark SQL/ETL; (2) il confronto
con G1, il default dei clienti; (3) in cloud conviene solo a chi ha già NVMe locale.

### Idea B — Tiering della memoria DRAM → NVMe per cluster KVM/Proxmox/OpenStack (come VMware VCF 9)

**Cosa vendiamo e a chi:** un servizio per host KVM/Proxmox che tiene in DRAM solo le pagine calde delle VM e mette le
fredde su NVMe, coordinato con la migrazione live, venduto a hosting provider medi e aziende che lasciano VMware.

**Le 5 caratteristiche OLIX**
1. Collo di bottiglia: **sì** (sezione 1; Hetzner AX102 +113% il primo anno, attivazione compresa).
2. Architettura alternativa: **in parte**. È uno strato sotto le VM; VMware lo ha già come funzione [W1042].
3. Vantaggio strutturale: **in parte**. VMware dichiara 2 volte più VM per host con perdita sotto il 5% (5-10% per SQL e
   MySQL; **0-8% per il VDI**), rapporto 1:1 DRAM:NVMe, "fino al 40% di TCO in meno" [W1042:62-92] (venditore).
4. Mercato grande: **in parte**. Numero di clienti paganti **non verificato**. WWT: 39.000 $ di memoria per host da 2 TB
   [W1043] (venditore).
5. Nuova economia: **in parte**: host con metà DRAM per la stessa densità.

**Regola severa — perché la configurazione esistente non basta**
- A favore: lo swap su NVMe "non va confuso" con il tiering; durante la migrazione live QEMU rilegge le pagine finite su
  NVMe e genera molto I/O; manca il coordinamento tra kernel e QEMU [W1040:108-117,149]. VMware: lo swap sceglie pagine a
  caso, il tiering classifica per recenza e frequenza [W1039:63,67-68] (affermazione di VMware).
- **Avvocato del diavolo:** Linux ha già LRU multi-generazione e controllo per cgroup [W1040:106] (zswap esiste ma **non** è
  citato in W1040). L'**autore** del blog scrive che lo swap su NVMe gli ha dato "ottimi risultati" nei suoi test
  [W1040:149]. Buona parte del guadagno su un host Linux **si ottiene già con configurazione**.
- Red Hat (Peter Xu, KVM Forum 2026) lavora al tiering in QEMU con mincore() e MADV_PAGEOUT; nessuna data di rilascio
  [W1040:71,88-89,118-120,149], letto di seconda mano (blog). **Data di arrivo upstream: ignota** (il giro 1 scriveva
  "finestra 1-3 anni": deduzione senza dati, tolta).

**(1) Chi lo vende già:** VMware VCF 9 / 9.1 (incluso nella licenza VCF) [W1042, W1039]. Per KVM: nessun prodotto trovato.
**(2) In casa?** Sì, in forma grezza: swap su NVMe [W1040]. **(3) Chi paga:** 10 host da 1 TB, 25-50% della DRAM sostituita
da NVMe: 52-208 mila $ una tantum netti, al 30% 16-62 mila $ (`W1_risparmio_idee.*`, prezzi del giro 1; con il valore
netto aggiornato 19,8-43,2 $/GB l'ordine di grandezza non cambia). Solo on-prem/hosting. **(4) Difendibile?** Poco:
l'upstream QEMU/kernel lo darà gratis (data ignota).

**Prova che decide:** quanto della promessa VMware si ottiene con sola configurazione Linux (zswap + MGLRU +
memory.reclaim) su un carico che simula una VM grande, e quanto I/O genera una lettura completa della memoria (simula la
migrazione). Senza KVM si simula con processi in cgroup. Costo 0, risultato solo indicativo.

**Esito: candidato debole** (la regola severa è in parte violata e l'open source sta arrivando, senza data).

### Idea C — Cache compatibile Redis su SSD

**Cosa vendiamo e a chi:** un server compatibile Redis che tiene in RAM solo chiavi e valori caldi, il resto su NVMe, a chi
paga cluster Redis/Valkey grandi.

- 5 caratteristiche: collo di bottiglia **sì**; architettura alternativa **sì**; vantaggio **sì** (Meesho: 300 GB di dati con
  45 GB di RAM, ~70% di costo in meno, venditore) [W1036]; mercato **sì**; nuova economia **in parte**.
- Regola severa: la configurazione di Redis non basta (il VM di Redis è stato tolto) [W1034]; ma i prodotti esistono già.
- **(1) Chi lo vende già:** Dragonfly SSD tiering (GA, "source-available", decine di team in produzione) [W1036:64-88];
  AWS MemoryDB data tiering (r6gd, +450 µs) [W1037:12-19] ed ElastiCache data tiering (r6gd/r7gd/r8gd, ideale fino al 20%
  dei dati usati spesso) [T1028:18]; Apache Kvrocks, gratis, "per ridurre il costo della memoria" [W1035:6,11].
  **(2) In casa:** sì, con Kvrocks. **(3) Quanto:** solo un esempio su **un carico** di Meesho (5-10 mila $ una tantum), non
  su un cliente intero: non prova né molto né poco valore. **(4) Difendibile:** no.
- **Esito: scartato per il criterio (4)**: alternativa gratuita Apache (Kvrocks) già pronta e funzione inclusa da AWS. I
  concorrenti provano la domanda; il motivo dello scarto è la difendibilità, non la domanda.

### Idea D — Rightsizing della memoria in Kubernetes

- Uso medio della memoria 20%, overprovisioning 79% [W1047] (venditore).
- **Regola severa: violata.** Il rimedio sono le `requests`/`limits` giuste: è configurazione di Kubernetes; CAST AI lo
  vende già come automazione [W1047:133].
- **Esito: scartato** per la regola severa (non per mancanza di domanda).

### Idea E — Meno GB in SAP HANA

- Il GB di HANA Enterprise Edition vale ~940-1.000 $ di licenza + 22%/anno di supporto [T1008:38, articolo del dicembre
  2021; T1006:45]: è il GB più caro trovato (prezzo di 5 anni fa, non verificato oggi).
- **Regola severa: violata, con prova.** HANA ha già **Native Storage Extension**: magazzino "warm" su disco integrato,
  tabelle "page loadable", fino a 1:4 tra dati caldi in memoria e dati tiepidi su disco, da HANA 2.0 SP04 [RB013:263-273].
  È configurazione del software che il cliente ha già.
- **Esito: scartato** per la regola severa (prova RB013). Resta utile come prova che "GB di memoria" è già una metrica su
  cui le aziende pagano.

---

## 5. Difensore: perché A può reggere anche se lo shock finisce

- Anche con prezzi DRAM tornati indietro, il GB di RAM costa 18-91 volte il GB di NVMe a seconda del canale
  (`W1_valore_gb_v2.out`), e in cloud la RAM vale 15-35 $/GiB-anno senza alcun rincaro [W1024, W4014].
- TrendForce prevede il calo dal 2028, non un ritorno ai prezzi 2025 [W1019]; OVH dice "non prima del 2028" [W4009:466].
- Lo stesso gruppo di ricerca continua (2023 → 2024 → 2025 → 2026) [W4002, RB004, W1033, W1049] e altri gruppi lavorano allo
  stesso problema [RB007, RB006]: il problema è riconosciuto e non risolto da OpenJDK.

## 6. Cosa non ho potuto verificare

- Prezzo **contrattuale** esatto della DDR5 RDIMM server a dicembre 2026; la variazione server del 4Q26 (TrendForce dà solo
  la DRAM convenzionale); il dato 1Q27 (+3-8%) è di terza mano [W1022].
- Il post originale di Klaba su X: x9, x12, "NVMe x7", "dischi x3,5" sono di seconda mano; perché "NVMe x7" non torna con
  l'indice SSD 323.
- Previsioni 2028-2030 (TrendForce contro SK hynix/IDC).
- Listino Hetzner storico ufficiale: il 104 € dell'AX102 viene da un aggregatore.
- Quanta parte dei job Spark tiene oggetti Java nell'heap (ML, grafi, RDD) rispetto ai formati binari di Spark SQL; se il
  motore Photon di Databricks usi l'heap della JVM (non letto).
- Prestazioni di TeraHeap su Spark SQL/ETL, contro G1 a DRAM ridotta, su JDK 21+, su Elasticsearch o servizi Java generici:
  **non misurate da nessuno che io abbia letto**. Testo completo TOPLAS 2024 (bloccato) e tesi del porting su G1 (bloccata).
- Se la prova TeraHeap si possa fare gratis sulla macchina 4 CPU/16 GB (compilatore vecchio, dataset piccoli).
- Numeri VMware, WWT, Dragonfly/Meesho, CAST AI, Azul, VDURA: tutti numeri di venditori.
- Se un cliente paga davvero a percentuale per una JVM modificata: non verificabile senza parlarci.
- Temi non studiati: CI, browser headless, ambienti di sviluppo, simulazione, bioinformatica, server di gioco.
