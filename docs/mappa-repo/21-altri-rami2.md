## Gruppo 21-altri-rami2

Tutti i 130 file stanno sul ramo remoto `origin/claude/festive-planck-nqs3n9` (letti con `git show`, nessun checkout). Nessuno esiste su `claude/agenti`, quindi non ci sono differenze da descrivere. Il memo è in `docs/memos/`. Gli altri 129 file sono in `docs/ricerca-idee/calcoli/`: sotto sono scritti col solo nome.

**Sintesi.**
- **Memo per investitori (versione 4, 11-12/12/2026).** Descrive l'idea Java: ZGC modificato che separa gli oggetti caldi da quelli freddi e fa comprimere le pagine fredde.
  - Dichiara due errori delle prove di prima: dati quasi tutti zeri e memoria di zram non contata. Per questo i vecchi risparmi sono ottimistici.
  - Riporta il "traguardo 2" misurato su NameNode HDFS e Spark: 20-27% di RAM liberata sulla NameNode, 14-26% su Spark RDD. Sono calcoli fatti da misure: il prodotto non esiste ancora. Condizione: gestire anche i dati freddi che puntano a dati caldi, altrimenti si scende al 7-22%.
  - Risponde alla seconda valutazione del revisore ("KEEP, pre-seed non investibile"). Fissa il traguardo 1 al 31/01/2027 (≥80% del risparmio della classificazione nota, se no ci si ferma) e il traguardo 2 al 15/03/2027.
- **129 file di calcolo, tutti del 14/12/2026 ("giro OLIX" notturno).** Ogni calcolo è fatto in Python e rifatto in awk, come chiede la regola dei "due modi".
  - **Q1-Q5:** temi di ricerca idee. Spark accelerato, acquedotti, commissioni carte/ospedali/AP, inferenza disaggregata su GPU diverse, Spark motore veloce.
  - **REV_*:** verifiche dei revisori sui temi U, V, W2. GTO nei parchi d'impresa olandesi, drawback doganale USA, passkey/SMS, EHUB/CONAI, IVA estera, condoni e MDR. Secondo i messaggi di commit tutti questi temi escono "deboli" o "NON PULITO".
  - **S1-S3, R3, R8, RF, RG, RVY:** candidato "memoria a livelli DRAM+NVMe per provider KVM", più il pool di RAM tra server. Conclusioni: il pool aggiunge poco (da 2,8 a 75 volte meno dei livelli). Il risultato dipende soprattutto dalla latenza NVMe D del provider. Con le quote davvero spostate da Google/Meta (4-19%) il valore a noi scende a circa 10-50 k€/anno per 100 server, contro 88,7 k€ con il 30% del memo.
  - **T1/T2:** GPU e memoria. KV cache, GPU come cache dei modelli, SAP HANA, parco GPU misto, inferenza che segue la potenza, CI. La "regola unica" per le GPU proprie dice: a domanda ferma valgono solo l'energia, cioè 292-875 $/anno per GPU spenta. Con offload veloce la ritenzione della KV vale circa 0.
- **Collegamento con l'idea attiva (Java).** I file S2/RVY/RG mostrano che i provider VPS valgono poco per noi. Il commit "Ricerca W1" dice che la ricerca libera è arrivata da sola all'idea JVM a due heap. Le date dei file non indicano decisioni di Mirko: le decisioni scritte sono di Claude e dei revisori.

### `docs/memos/prodotto-per-investitori.md` (257 righe) — LETTO TUTTO
- Ramo: festive-planck-nqs3n9. Non esiste su claude/agenti. Primo commit 2026-12-11; testo "versione 4, 12 dicembre 2026".
- Cosa contiene: spiegazione per investitori dell'idea Java: ZGC (HotSpot JDK 21) modificato che riconosce gli oggetti vivi ma non letti, li mette in pagine "fredde" (chiuse = comprimibili; aperte = con riferimenti a oggetti caldi, restano in RAM), smette di scansionarle e lascia che il sistema operativo le comprima (zram oggi, NVMe in futuro). Posizionamento: "Run memory-intensive Java applications with less physical DRAM, without changing application code." Stato: pre-prodotto, nessuna riga di codice del prodotto.
- Decisioni con data:
  - "I nostri errori" (dopo versione 2, prima del 12/12): dati di prova quasi tutti zeri (troppo comprimibili) e memoria zram non contata nel cgroup v1 → risparmio e tempi 30-60 µs dichiarati OTTIMISTICI; prove da rifare (Claude).
  - Versione 3→4 (11-12/12/2026): misurato il traguardo 2 chiesto dal revisore (20% DRAM fisica netta) su NameNode Hadoop 3.5.0 e Spark 4.3.0 con dati realistici e RSS totale con zram.
  - Seconda valutazione revisore: "KEEP, pre-seed non ancora investibile" (voti: problema 8, tempismo 8, architettura 8, prove 3, differenziazione 8, mercato iniziale 4, difendibilità 3, potenziale 7). Risposte alle 10 obiezioni: accettati criterio 15 marzo, pilota fisso, misura DRAM netta, segmento heap >100 GB, posizionamento; difesi: niente licenza per nodo (percentuale del risparmio con minimo annuo), esperto HotSpot solo dopo traguardo 1, interviste solo dopo traguardo 1.
  - Traguardo 1 al 31/01/2027: classificazione automatica ≥80% del risparmio della classificazione nota, se no ci si ferma. Traguardo 2 al 15/03/2027 (criterio del revisore accettato): su due programmi ≥20% DRAM netta in meno vs ZGC, throughput -5% max, nessun accumulo di oggetti morti, confronto con ZGC/G1/Azul Prime, zram e NVMe separati, JDK 25. Traguardo 3: piloti.
  - Spark DataFrame escluso: "non è un nostro mercato" (Linux lo fa già).
  - Revisione 12/12: campi delle pagine saltate tengono colori vecchi in ZGC → serve intercettare ogni scrittura nelle pagine chiuse; proposta mprotect, non verificata.
- Numeri:
  - Banco G1: 12 milioni record, 20.000 rich/s, 4 CPU, 16 GB. G1 100% RAM: p99 46-67 µs, p999 1,8-2,2 ms; G1 75%: p99 1,7-1,8 ms, p999 20-30 ms; G1 con freddo fuori heap 70%*: p99 0,6-0,67 ms, p999 2,6-2,9 ms (MISURATO, ma ottimistico).
  - Traguardo 2 (MISURATO, calcolo da byte freddi veri × compressione ÷ RAM, prodotto non esiste): NameNode 4 M file 10% letti → 23,0% compresso / 27,2% su disco; 8 M file 30% letti → 20,1% / 21,3%; Spark RDD 10% letti 23,7-26,3%; 40% letti 14,0-15,6%; DataFrame 6,6-10,3%.
  - Compressione propria 19x vs zram lz4 2,8x sul freddo NameNode (MISURATO). Senza gestire freddi che puntano a caldi: 17-22% (solo file) o 7-9% (solo nomi) (MISURATO).
  - Spark off-heap: toglie 43-45% RAM ma query 2,1-2,4x più lente e 2,8x CPU (MISURATO).
  - Mercato/prezzi (RIPORTATO): TrendForce 30/07/2026 carenza DRAM fino al 2027, capacità da H2 2027/2028; SHI feb 2026 consegne >40 settimane; modulo 64 GB 927 $ Q1 2026, Citi prevede 1.586 $ Q4; memoria 59% del costo server (Gartner mag 2026). Ordini evasi 40-80% (non verificato).
  - Valore: server 1 TB, 30% liberato = 300 GB a 14-25 $/GB = 4.300-7.400 $ per rinnovo, ~1.100-1.850 $/server/anno su 4 anni (STIMATO, tetto).
  - Taboola: ~8.500 server, >30% server front-end e ~50% DB in meno con Azul (DICHIARATO, caso studio Azul 2021). Uber NameNode heap 120-160 GB, >200 GB; eBay 200 GB; Taboola 1 TB heap con pause 15 min; Yahoo 60% dati non letti in 20 giorni; Facebook 2/3 non toccati in 8 giorni (RIPORTATO). TeraHeap fino a 4,6x meno DRAM; OBASE fino a 70% meno memoria con 2-5% costo (RIPORTATO).
- Domande aperte: classificazione automatica non dimostrata (rischio tecnico n.1); disponibilità a pagare non verificata (rischio commerciale n.1); peso file vs blocchi nell'heap NameNode da misurare con Dynamometer; gestione freddi→caldi (una delle tre soluzioni già esclusa nel codice ZGC); mprotect non verificato; zstd nel kernel non provato; licenza GPLv2+CE da avvocato; fine carenza dal 2028; domande al valutatore (le risposte reggono? NameNode basta?).
- Collegamenti: `lab/exp2b-namenode-20/README.md`, `lab/exp3-spark/README.md`, codice `zMark.cpp:1056`, `BlockManager.java:3363-3409`, `BlockInfo.java:329-343`, `StandbyCheckpointer.java:226`, `FSImageFormatPBINode.java:809`; fonti web (TrendForce, SHI, Uber, eBay, Azul/Taboola, TeraHeap, OBASE, HCSGC, JEP 474/490).

### Q1 — `docs/ricerca-idee/calcoli/Q1_calcoli.py` (49), `Q1_calcoli.awk` (25), `Q1_calcoli.out` (19), `Q1_calcoli_awk.out` (12) — LETTO TUTTO (4 file)
- Cosa contiene: calcoli del tema Q1 "software di sistema": (A) Spark accelerato Gluten/Comet, (B) conversione SAS→Python con prova di equivalenza, (C) mainframe costo software per MIPS. awk = secondo modo con formule diverse; risultati uguali.
- Decisioni con data: nessuna decisione esplicita; data primo commit 2026-12-14 (Claude). Quota "a noi 25%" dichiarata IPOTESI.
- Numeri: speedup Comet 1,57x / Gluten 1,63x su TPC-DS 3TB (RIPORTATO, AWS Labs [Q1038]) → risparmio 36,3%/38,7% (STIMATO). Dataproc premium 0,089 vs standard 0,06 $/h → serve speedup ≥1,483x (STIMATO da prezzi RIPORTATI). Lightning add-on 0,0025 $/vCPU/h = 25% della gestione. Cliente ipotetico 1 M$/anno Spark: risparmio 181.529-347.853 $/anno, a noi 45.382-86.963 $ (STIMATO). Corios Enterprise 750.000 $/anno vs 300 $/carico → soglia 2.500 carichi (DICHIARATO). Alchemist 30 flussi SAS: 10 perfetti (33%), 67% non perfetti (DICHIARATO). Mainframe (IBM 2013, DICHIARATO): prima 22.352.000 $/anno, dopo 13.669.955, risparmio 8.682.045; MLC 9.111.553 (66,7%); 1% MLC = 91.116 $/anno (STIMATO, ipotesi proporzionalità).
- Domande aperte: copertura reale senza fallback (50-90% ipotesi); MLC a scaglioni non proporzionale.
- Collegamenti: fonti [Q1007] [Q1010] [Q1025] [Q1027] [Q1031] [Q1038].

### Q2 — `Q2_acqua_valore.py` (46), `Q2_acqua_valore.awk` (13), `Q2_acqua_valore.out` (19), `Q2_acqua_valore_awk.out` (17) — LETTO TUTTO (4 file)
- Cosa contiene: valore dell'ottimizzazione pompaggio acquedotti e aerazione depuratori (software sopra lo SCADA, gestori 100.000-1,5 M abitanti; pilot fisso + quota del risparmio). Due modi coincidono.
- Decisioni: nessuna; 2026-12-14.
- Numeri (casi Suez, DICHIARATO): EMWD 300.000 USD = 11% → spesa 2,73 M; El Paso 620.000 (10%) → 6,2 M; Peel 1,6 M (10%, valuta CAD?) → 16 M; Essex&Suffolk 372.000 GBP (15%) → 2,48 M; Tarragona 830.000 EUR (15%) → 5,53 M. Quote 20/30/50% (STIMATO). Cuxhaven 1,1 GWh/anno (DICHIARATO) → 110-220 k/anno a 0,10-0,20/kWh (prezzi ipotesi). USA 4,0 mld $/anno elettricità acqua+reflue (Derceto 2009, DICHIARATO), pompaggio 90-95%, risparmio 6-15% → 216-570 M$/anno, quota 30% 65-171 M$ (STIMATO).
- Domande aperte: valuta Peel incerta; numeri tutti del venditore.
- Collegamenti: [Q2005] [Q2025] [Q2028].

### Q3 — `Q3_valore_cliente.py` (56), `Q3_valore_cliente.awk` (30), `Q3_valore_cliente.out` (30), `Q3_valore_cliente_awk.out` (22) — LETTO TUTTO (4 file)
- Cosa contiene: valore per cliente di tre candidati: A) ricalcolo commissioni carte per commercianti con 50-1000 M di incasso carte (UE, UK, USA, AU); B) sottopagamenti assicurazioni a ospedali USA; C) recupero pagamenti doppi ai fornitori (AP recovery). Due modi coincidono (differenza di arrotondamento 9.812 vs 9.813).
- Decisioni: nessuna; 2026-12-14.
- Numeri: f USA 1,57% (Nilson 2024, RIPORTATO); f UE 0,5-1,0% (ipotesi); errori 2-10% (ipotesi); quota 25-50% (ipotesi; Redress 25% RIPORTATO). Esempio: USA T=1 mld, e=10%, q=50% → 785.000/anno. Commissioni carte USA 187,20 mld $ (RIPORTATO); UK +170 M GBP/anno scheme fee (PSR); AU 1,8 mld AUD scheme fee 2023/24 (RBA). Ospedali: recupero 0,25-1,25% NPR (Revecore, DICHIARATO) → NPR 2 mld, 1,25% = 25 M$, q30% 7,5 M$ (STIMATO). AP: 0,1% della spesa (apexanalytix, DICHIARATO) → 5 mld = 5 M, fee 25% 1,25 M.
- Domande aperte: dato UE totale non letto; contingenza settore ospedaliero non letta su pagina.
- Collegamenti: [Q3001] [Q3006] [Q3008] [Q3009] [Q3010] [Q3017] [Q3020] [Q3034].

### Q4 — `Q4_costo_prova.py` (128), `Q4_costo_prova.awk` (60), `Q4_costo_prova.out` (28), `Q4_costo_prova_awk.out` (6) — LETTO TUTTO (4 file)
- Cosa contiene: costo di una prima prova su AWS (NON eseguita, NON autorizzata) di un software che divide l'inferenza LLM (prefill/decode) tra GPU di tipi diversi, e valore per un cliente che noleggia H100. awk somma ora per ora e mese per mese; risultati uguali.
- Decisioni: nessuna; prova esplicitamente "non autorizzata"; 2026-12-14. Quota 25% IPOTESI; margine x1,5 IPOTESI.
- Numeri: prezzi AWS on-demand US East 11/12/2026 (RIPORTATO): p5.4xlarge 6,88 $/h (1 H100), p5.48xlarge 55,04, g6e.xlarge 1,861 (L40S), g6e.12xlarge 10,49264, g5.xlarge 1,006 (A10G), g6.xlarge 0,8048 (L4), p4d.24xlarge 21,957642. H100/L40S prezzo 3,70x. Prova 1 (8B): 217,83 $, con margine 326,75 $; Prova 2 (70B): 482,29 $ / 723,44 $; totale 1.050,18 $ (STIMATO). Valore: 16/64/256 H100 = 0,964/3,857/15,429 M$/anno; risparmio 0/10/25% (Splitwise RIPORTATO; vLLM "non migliora" RIPORTATO) → a noi fino a 964,3 k$ (STIMATO). Cache KV classe 8B 128 KiB/token; 16.000 token = 2,1 GB, 839 ms a 20 Gbit/s (STIMATO, config non verificata).
- Domande aperte: risparmio reale 0-25% (vLLM dice 0); prezzi con prenotazioni/neocloud non verificati.
- Collegamenti: [Q4004] [Q4022-Q4027].

### Q5 — `Q5_spark_valore.py` (101), `Q5_spark_valore.awk` (52), `Q5_spark_valore.out` (59) — LETTO TUTTO (3 file; nell'elenco non c'è un _awk.out)
- Cosa contiene: valore per cliente dell'idea Spark "motore veloce (Gluten/Velox o Comet) usato solo dove il risultato è identico", per chi gestisce Spark da solo (EMR, Dataproc, K8s), non Databricks. Pilot fisso poi 25% delle ore macchina risparmiate. awk con formule diverse (spesa_prima - spesa_dopo).
- Decisioni: esclusi Databricks e storage/rete/persone dal conteggio; 2026-12-14.
- Numeri: r5d.4xlarge 1,152 $/h + EMR 0,27 (RIPORTATO) → 0,072 / 0,0889 $/vCPU-h; EMR +23,4%. Spese per segmento (STIMATO da casi DICHIARATI): M1 aerea 456-563 k$/anno; M2 1.000 core 631-779 k$; M3 fintech 1,78 M$ (ipotesi 45%); G1 SF Tech 20.000 core 12,6 M$; G2 ≥10 M$. Valore a noi 25%: da 20.694 $ (M1, 50%, 1,57x) a 1.096.988 $ (G1, 90%, 1,63x). Nostra fee 1,31-2,50 volte Lightning Engine (0,0025 $/vCPU-h). Photon: speedup minimo 1,95x (IPOTESI 2,9X DBU). DataPelago 1,2 M$/anno listino (DICHIARATO). EMR 7.1 vs Spark 3.5.1: costo 2,80x, tempo 3,45x (non 4,5x: incoerenza della fonte). Clienti: 5% Databricks sopra 1 M$/anno → EMR 176-491, Dataproc 132, Cloudera 434 aziende (STIMATO).
- Domande aperte: quota accelerabile 50-90% (ipotesi); SF Tech potrebbe avere server propri (non verificato); Photon 2,9X su Jobs non verificato.
- Collegamenti: [Q5002] [Q5008] [Q5012-Q5014] [Q5018] [Q5020-Q5024] [Q5038] [Q5041] [Q5042] [Q1025] [Q1038]; tema Q1.

### R3 — `R3_sensibilita_D.py` (12), `R3_sensibilita_D.awk` (71), `R3_sensibilita_D.out` (10), `R3_sensibilita_D_awk.out` (30) — LETTO TUTTO (4 file)
- Cosa contiene: revisione S giro 2. Sensibilità del modello S3 (pool di RAM tra server per provider KVM) alla latenza di lettura NVMe D. Il .py riusa S3_latenza_tcp.py con D=80 µs (Micron 7450, mediana 4KB QD1) e D=6 µs (SSD di AIFM); L_nvme = D + 18,2 µs. L'awk è una copia del metodo 2 di S3_latenza_tcp (blocchi discreti, simulazione server per server) con D=80. Risultati coerenti (piccole differenze per discretizzazione).
- Decisioni: nessuna esplicita; 2026-12-14. Mostra che il risultato dipende fortemente da D.
- Numeri (STIMATO): GB vendibili in più oltre i livelli, 100 server, a X=4,3/10,9/51/155 µs di rete: con D=80 → VPS 630/574/240/0; Azure CPU condivisa 8% 3.066/2.776/1.116/0; core dedicati 6.096/5.426/1.443/0. Con D=6 → quasi zero (57-276 GB a X=4,3; 0 oltre). D=80 (RIPORTATO Micron [R3007]); D=6 (RIPORTATO AIFM [S4017]); Zipf a 0,8-1,2 (ipotesi).
- Domande aperte: quale D ha davvero l'NVMe del provider (decide tutto).
- Collegamenti: S3_latenza_tcp.py/.awk, [S2015] [R3007] [S4017] [S3010].

### R8 — `R8_budget_fisso.py` (23), `R8_budget_fisso.awk` (15), `R8_budget_fisso.out` (24), `R8_budget_fisso_awk.out` (9) — LETTO TUTTO (4 file)
- Cosa contiene: revisore S giro 3 (rilievo G3-M2): se il rallentamento ammesso è fisso in valore assoluto (quello del caso D=25 µs con 30% più freddo su NVMe) invece di "30% su NVMe" per ogni D, quanto aggiunge il pool rispetto ai soli livelli (A). Metodo A formula chiusa + bisezione; metodo B awk blocchi discreti M=4000. Coerenti.
- Decisioni: nessuna; 2026-12-14 (rilievo del revisore).
- Numeri (STIMATO, 100 server × 512 GB, a=1): con D=25: VPS pool +265 GB (1,3% di A=19.749 GB), Azure 8% +1.237 (11,5%), core dedicati +1.650 (25,9%) a X=10,9. Con D=80: VPS +575 (7,3%), Azure +2.796 (65,6%), dedicati +3.948 (156,5%). D=120: dedicati +4.537 (259%). D=6: ~0 a X=10,9.
- Domande aperte: latenza NVMe reale del provider.
- Collegamenti: `revisione-S-giro3.md`, S3_pareggio_D.

### REV2_W2 — `REV2_W2_verifica.py` (25), `REV2_W2_verifica.awk` (16), `REV2_W2_verifica.out` (11), `REV2_W2_verifica_awk.out` (8) — LETTO TUTTO (4 file)
- Cosa contiene: revisione W2 giro 2 (esperti scarsi: pratiche edilizie Italia, MDR, condono). Controlli: (a) accessi agli atti per titolo edilizio a Bologna 2018; (b) tetto di spesa RTI in Emilia-Romagna+Toscana; (c) accordi scritti MDR 2024 vs 2025; (d) mercato MDR a prezzo ridotto TEF; (e) velocità smaltimento condono 1985 Bologna. awk nota: somma righe 2018 = 12.897, non 12.785.
- Decisioni: nessuna esplicita; 2026-12-14. Commit collegato: "pratiche edilizie da forte a debole da riformulare".
- Numeri: (a) titoli 2018 = 7.159; 15.919 accessi → 2,22 accessi/titolo (scheda diceva 1,25 su tutte le pratiche) (STIMATO da dati RIPORTATI). (b) 119.914 compravendite NTN 2025 ER+Toscana (RIPORTATO) × 402-2.000 € → tetto 48,2-239,8 M€/anno (STIMATO; quota con RTI non verificata). (c) accordi scritti MDR 2024 = 6.465, 2025 annualizzato 3.904, rapporto 1,66 (RIPORTATO/STIMATO). (d) 4.520-4.840 valutazioni × 2.300 € = 10,4-11,1 M€/anno. (e) condono: 56.000 × 0,9 / 11-13 anni = 3.877-4.582 pratiche/anno; 1,0-1,42 M/anno = 218-366 volte (STIMATO; anni ipotesi non verificata).
- Domande aperte: quota compravendite con RTI; anni di presentazione condono 1986-87 non verificati.
- Collegamenti: [W3015] [W3026] [W3022] [W3023] [RJ012] [W2005] [W3032].

### REV_U1_U3 giro 2 — `REV_U1_U3_giro2.py` (32), `REV_U1_U3_giro2.awk` (12), `REV_U1_U3_giro2.out` (14), `REV_U1_U3_giro2_awk.out` (8) — LETTO TUTTO (4 file)
- Cosa contiene: revisione giro 2 su U1 (GTO: contratti di trasporto di gruppo nei parchi d'impresa olandesi) e U3 (passkey invece di SMS OTP). Controlli: valore 1 kW di crescita vs bolletta; metodo A rifatto con rapporto naturale 0,856; fee×500 hub; Corbado quota login passkey; costo A con sovrapprezzi.
- Decisioni: nessuna esplicita; 2026-12-14. Mostra che la scheda U1 ("1,5-9 volte") va corretta a 0,85-7,11; U3 usava 50-85 punti invece di 29-72.
- Numeri: bolletta potenza 70,32 €/kW/anno (Liander, RIPORTATO); crescita 60-500 €/kW/anno → 0,85-7,11 volte (STIMATO). Metodo A: 4.755-4.946 €/hub/anno vs B 4.702. Fee×500 hub: 0,59-1,06 M€ → metà in GTO 0,29-0,53 M€. Corbado: login passkey 30-72% (DICHIARATO), fai-da-te 0,25-1%; nostro 20% a 1 M OTP/mese = 8.867-21.938 $/anno (STIMATO; U3 v2 diceva 15.288-25.990). Costo A 0,0627 $, A/B 4,92 (U3 diceva 4,58).
- Domande aperte: nessuna scritta.
- Collegamenti: [U1022] [U5006-U5008] [U1028] [U3015] [U3018].

### REV_U1 previsione — `REV_U1_giro2_previsione.py` (112), `REV_U1_giro2_previsione.out` (4) — LETTO TUTTO (2 file)
- Cosa contiene: revisione giro 2 metodo B: quanto è ottimista la simulazione U1 (`U1_gto_fee_sim.py`) che sceglie la soglia del mese conoscendo tutto il mese. Prova: soglia = ottimo del mese prima; EMS senza previsione. Dati `calcoli/dati_U1_kit/LoadProfile_20IPs_2016.csv`, 40 gruppi da 8 aziende, seme 777; secondo modo con ciclo lento su 20 gruppi (0 disaccordi).
- Decisioni: nessuna; 2026-12-14.
- Numeri (MISURATO su dati pubblici, simulazione): phi=5%: soglia del mese prima sforata in 226/440 mesi = 51%, sforo mediano 2,7%; EMS senza previsione ottiene mediana 83% (media 67%, p10 0%) del taglio. phi=10%: 213/440 = 48%, sforo 2,3%; mediana 68% (media 62%, p10 19%).
- Domande aperte: la simulazione U1 è ottimista; quanto vale un EMS reale.
- Collegamenti: `U1_gto_fee_sim.py`, `dati_U1_kit/LoadProfile_20IPs_2016.csv`.

### REV_U1 GTO — `REV_U1_gto_verifica.py` (43), `REV_U1_gto_verifica.awk` (10), `REV_U1_gto_verifica.out` (15), `REV_U1_gto_verifica_awk.out` (2) — LETTO TUTTO (4 file)
- Cosa contiene: revisione U1: rifà il calcolo GTO per kW, componente per componente (kWcontract e kWmax), con dati delle fonti invece di ipotesi; separa il risparmio "naturale" (firmando il GTO, senza software) da quello del coordinamento (attribuibile al software).
- Decisioni: la correzione 1,21 è TOLTA nel codice finale dei gestori [R5001]; la diversità naturale la incassa il gruppo senza software → al software solo il coordinamento. 2026-12-14. (Commit: "GTO da forte a debole con condizioni".)
- Numeri: Liander MS 2026 kWcontract 2,29 + kWmax 3,57 €/kW/mese = 70,32 €/kW/anno (RIPORTATO). U1 su 8 MW: 86.072-225.024 €/anno, fee25% 21.518-56.256. Separando: 83.088-147.569 € (14,8-26,2%). Coordinamento 0,826→0,70: 43.183 €/anno su 8 MW, fee 10.796. Aziende per iniziativa 3.800/480 = 7,92 (U1 usava 20); Bergeijk 2,8 MW/14 = 200 kW per allaccio (U1 usava 400). Hub 7,9×200 kW: fee 2.137 €/anno, ×500 hub = 1,07 M€ (STIMATO).
- Domande aperte: coordinamento 0,70 è ipotetico.
- Collegamenti: [U1022] [U1028] [U1033] [R5001] [R5011].

### REV_U2 giro 2 — `REV_U2_giro2.py` (34), `REV_U2_giro2.awk` (13), `REV_U2_giro2.out` (13), `REV_U2_giro2_awk.out` (4) — LETTO TUTTO (4 file)
- Cosa contiene: revisione U2 giro 2 (drawback doganale USA, rimborso dazi su merce riesportata): verifica del Metodo 2 (drawback rimborsabile e non chiesto) con il tetto dei rimborsi FY2025, del calcolo D (errori per spedizione) e del mercato delle varianti software (pratiche/anno × prezzo).
- Decisioni: nessuna esplicita; 2026-12-14. Commit: "resta aperta solo la variante software ai broker".
- Numeri: riesportazioni 2025 420.840 M$, importazioni 3.414.511 M$, chiesto 2018 1,25 mld$, dazi FY2018 41,3 mld$, rimborsi FY2025 7,49 mld$ (RIPORTATO). Con 232: M1 7,63-10,17, M2 3,23-9,63 mld$; con tetto k=0,5 → -1,09 mld$, k=1 → +5,32; k di pareggio 0,585. Senza 232: M1 5,48-7,31, M2 2,32-6,93; k=0,5 → -2,89; pareggio 0,813 (STIMATO). D: 460.784 $ = 9,2% della spesa se errore su tutte le fatture; 13.824-46.078 $ se 3-10%. V2: 23.440 pratiche/anno × 9,95-1.000 $ = 0,23-23,44 M$/anno (STIMATO).
- Domande aperte: k reale (quota delle riesportazioni con dazi rimborsabili); riesportazioni includono zone franche senza dazi.
- Collegamenti: [U4023] [U4022] [U2034] [J3044] `J3-dati/fy.csv` [U2032] [U2024] [U2017] [R9103].

### REV_U2 giro 3 — `REV_U2_giro3.py` (18), `REV_U2_giro3.awk` (6), `REV_U2_giro3.out` (4), `REV_U2_giro3_awk.out` (2) — LETTO TUTTO (4 file)
- Cosa contiene: revisione U2 giro 3 (rilievo M2): pratiche di drawback all'anno secondo GAO vs chiesto ufficiale 2018 e vs conteggio CBP PRA.
- Decisioni: nessuna; 2026-12-14.
- Numeri: 545 giorni (24/2/2018-23/8/2019); GAO >35.000 pratiche e 2 mld$ (RIPORTATO) → 23.440 pratiche/anno, 1,339 mld$/anno = 1,07 volte il chiesto 2018; PRA 2018 50.836 pratiche = 2,17 volte GAO; pratica media 57.143 $ (GAO) vs 24.599 $ (PRA). awk con 18 mesi: 23.333, 1.333 M$ (coerente).
- Domande aperte: quale conteggio di pratiche usare (differenza 2,17x).
- Collegamenti: [U2024] [U4022] [U6015].

### REV_U3 SMS — `REV_U3_sms_verifica.py` (7), `REV_U3_sms_verifica.awk` (2), `REV_U3_sms_verifica.out` (3), `REV_U3_sms_verifica_awk.out` (2) — LETTO TUTTO (4 file)
- Cosa contiene: revisione U3 idea C: quanto del costo per OTP è tariffa Twilio Verify e quanto è SMS.
- Decisioni: nessuna; 2026-12-14.
- Numeri: Verify 0,05 $ + SMS 0,0083 $ (RIPORTATO Twilio) → Verify = 85,8% del costo. 1 M OTP/mese: SMS 99.600 $/anno, 20 punti incrementali 19.920, nostro 20% = 3.984 $/anno; 10 M: 996.000 / 199.200 / 39.840 (STIMATO).
- Domande aperte: nessuna scritta (valore molto piccolo per il solo SMS).
- Collegamenti: [U3015].

### REV_V giro 2 — `REV_V_giro2.py` (22), `REV_V_giro2.awk` (10), `REV_V_giro2.out` (9), `REV_V_giro2_awk.out` (9) — LETTO TUTTO (4 file)
- Cosa contiene: revisione V giro 2: (1) hub nuovi finanziabili con il fondo EHUB 9,6 M€ (Paesi Bassi); (2) mercato delle scan se il 10-15% del fondo va in scan; (3) contributo CONAI medio con i valori dal 1/10/2026 (idea D: rimborso CONAI export per PMI italiane). awk conta per sottrazione (228 vs 229, 112 vs 113: arrotondamenti).
- Decisioni: nessuna; 2026-12-14. Nota: il docstring dice "40% in scan" ma il codice usa 10-15%.
- Numeri: fondo 9,6 M€ (RIPORTATO); tetto 42.000 € → 229 hub; con scan 8.500 → 190 hub (STIMATO). Scan: 113-288 scan, 0,96-1,44 M€ (STIMATO, quota ipotesi). CONAI (RIPORTATO tariffe): vino 54→57 €/t (+5%), secco 249→288 (+16%), PET 216→280 (+29%) (STIMATO con mix ipotetici).
- Domande aperte: quota del fondo che va in scan.
- Collegamenti: [RE001] [V4005].

### REV_V verifica — `REV_V_verifica.py` (56), `REV_V_verifica.awk` (20), `REV_V_verifica.out` (21), `REV_V_verifica_awk.out` (9) — LETTO TUTTO (4 file)
- Cosa contiene: revisione V1-V3 giro 1: V2a valore dei kW ceduti da un hub realistico (Liander 2026) vs hub esempio V2 (10×500 kW); V2b mercato studi EHUB 2026-27; V1a valore domande IVA estera UE; V1b coda sotto 1.000 €; V1c pareggio dell'agente con costo delle richieste di informazioni.
- Decisioni: nessuna esplicita; 2026-12-14. Commit: "1 critico su V2; tutte le idee V deboli".
- Numeri: hub realistico 7,9 × 200 = 1.583 kW; ceduto 20-40% → 8.702-44.536 €/anno; V2 diceva 70.320-140.640 → sovrastima 1,6-16,2x. Bergeijk Enexis 30-34%: 23.083-26.161 €/anno. V2b: 190-320 hub, spesa studi 13,0 M€; quota software 10-30% (ipotesi) = 1,3-3,9 M€ una tantum. V1a: 670.157 domande × 4.900 € = 3,28 mld (22% sotto l'approvato 4,2 mld RIPORTATO). V1b coda 101-225 M€, fee 20% 20-45 M€/anno. V1c pareggio da 85-190 € di IVA (70% riceve richieste) o 54-68 € (9%, dato fisco): fonti in contraddizione.
- Domande aperte: contraddizione 70% vs 9% sulle richieste; valore medio domande sotto 1.000 €.
- Collegamenti: [V2028] [V2039] [V2042] [V2010] [R5011] [V1006].

### REV_W2 verifica — `REV_W2_verifica.py` (36), `REV_W2_verifica.awk` (16), `REV_W2_verifica.out` (23), `REV_W2_verifica_awk.out` (11) — LETTO TUTTO (4 file)
- Cosa contiene: revisione W2 giro 1: (B) persone necessarie per un nuovo condono con le scadenze delle bozze, effetto Honolulu; (A) coerenza metodo 1/metodo 2 MDR (fascicoli dispositivi medici); (C) penali FERC, MW/pratica Terna; (D) valore lavoro farmacovigilanza FAERS.
- Decisioni: nessuna esplicita; 2026-12-14. Commit: "pratiche edilizie da forte a debole da riformulare".
- Numeri: Sogeea condoni 1985/1994/2003 = 4,261 M pratiche (RIPORTATO). Persone: 6 mesi, 3-4,2 M pratiche, 2-8 h/pratica → 7.500-42.000; 20 mesi → 2.250-12.600 (STIMATO). Honolulu: giorni -55,5%, cicli -58,8%, correzioni -67,2% (DICHIARATO); Denver 920.000 USD/anno. MDR: domande 2024 8.462, 2025 3.271 (RIPORTATO, incluse modifiche); metodo 2 = 799-1.273 M€ vs metodo 1 2024 60,4-385,9 M€ → incoerenza 3,3-34x; ore per domanda 370-958 vs listino 18-179. Terna 55,9 MW/pratica; 120.482 €/MW. FERC penali 60.000-150.000 USD. FAERS 2,5 M casi × 3-8 h × 30-60 €/h = 225-1.200 M€ (STIMATO).
- Domande aperte: metodo 2 MDR incoerente con metodo 1; ore per caso FAERS non in fonte.
- Collegamenti: [W2021] [RA006] [RA007] [W2005] [W2006] [W2008] [W2011] [W2014] [W2019] [W2029] [W2031] [W2032].

### RF — `RF_ancora_budget.py` (21), `RF_ancora_budget.awk` (20), `RF_ancora_budget.out` (6), `RF_ancora_budget_awk.out` (5) — LETTO TUTTO (4 file)
- Cosa contiene: revisione S giro 4 (rilievo G4-M4): candidato 1 (livelli DRAM+NVMe per provider KVM medi), "caso 2" di S3 sez. 6.2 (rallentamento fisso). Quanti GB in più (A) vende il VPS medio (100 server × 512 GB, p=0,90) a seconda del disco su cui si fissa il rallentamento ("ancora" D0) e del disco reale D. S3 usava D0=25 µs "senza fonte". Due metodi coincidono.
- Decisioni: nessuna esplicita; 2026-12-14.
- Numeri (STIMATO; prezzo Hetzner CX23 17,97 €/GB/anno RIPORTATO, a noi 25%): D0=25: da 41.023 GB [184.295 €/anno] con D=6 a 5.435 GB [24.417] con D=120. D0=80, D=80: 19.749 GB [88.720 €]. D0=90, D=6: 180.954 GB [812.935 €].
- Domande aperte: quale D0 giustificare (nessuna fonte).
- Collegamenti: S3_pareggio_D.py, memo S3 sez. 6.2.

### RG — `RG_quote_misurate.py` (21), `RG_quote_misurate.awk` (13), `RG_quote_misurate.out` (8), `RG_quote_misurate_awk.out` (7) — LETTO TUTTO (4 file)
- Cosa contiene: revisione S giro 5 (rilievo G5-A1): valore (A) del candidato 1 se K è la quota di memoria DAVVERO spostata misurata da Google e Meta, non la quota "fredda" del memo (30%). awk riempie 1 GB alla volta (valori leggermente più bassi).
- Decisioni: nessuna esplicita; 2026-12-14. Implica che il 30% del memo S3 è alto rispetto a Google.
- Numeri: Google 32% memoria fredda a 120 s, coverage 15-20% → K 4,8-6,4%; controllo fonte 4,29% di DRAM TCO (fonte dice 4-5%) (RIPORTATO). Meta TMO 20-32% totale, 7-19% applicazioni (RIPORTATO). (A) per 100 server: Google 2.323-3.151 GB = 10.438-14.155 €/anno a noi; Meta app 3.468-10.809 GB = 15.582-48.559 €; Meta totale 11.520-21.685 GB = 51.754-97.419 €; S3 caso 1 (K=30%) 19.749 GB = 88.720 € (STIMATO).
- Domande aperte: quale K reale per i VPS.
- Collegamenti: [RL001] [RL002], memo S3.

### RVY — `RVY_modelli_prezzo.py` (35), `RVY_modelli_prezzo.awk` (21), `RVY_modelli_prezzo.out` (28), `RVY_modelli_prezzo_awk.out` (22) — LETTO TUTTO (4 file)
- Cosa contiene: revisione Y giro 1: coerenza tra il modello di prezzo di Y2 (25% del listino annuo Hetzner, ricorrente) e quello di Y3 (25% del prezzo d'acquisto della RAM, una tantum), confronto con MEXT caso B 3,99 $/GB/anno; prezzo contrattuale 64 GB a dicembre 2026.
- Decisioni: nessuna esplicita; 2026-12-14. Mostra incoerenza ~4,4-4,6x tra Y2 e Y3.
- Numeri: Y2 = 4,72-5,39 $/GB/anno = 1,18-1,35 × MEXT_B (cambio 1,05-1,20 ipotesi). Y3 con RAM 19,38-43,75 $/GB → 0,97-2,19 $/GB/anno = 0,24-0,55 × MEXT_B. Valore Y2 per 100 server 10.436-61.489 €/anno vs modello Y3 2.250-13.861 € (rapporto 4,44-4,64) (STIMATO). Prezzo 64 GB: 1.240 $ (giugno 2026, RIPORTATO) × +13-18% (3Q26) × +10-15% (4Q26) = 1.541-1.683 $ = 24,08-26,29 $/GB (STIMATO); pareggio MEXT_B in 1,51-1,65 anni.
- Domande aperte: cambio €/$ non verificato; quale modello di prezzo usare.
- Collegamenti: `Y2_valore_c1.py`, `Y3_ram_vps_prezzo.py`, [Y3001] [Y3019] [Y3023] [W1010].

### S1 — `S1_blocchi_rete_vs_nvme.py` (24), `S1_blocchi_rete_vs_nvme.awk` (15), `S1_blocchi_rete_vs_nvme.out` (47), `S1_blocchi_rete_vs_nvme_awk.out` (18) — LETTO TUTTO (4 file)
- Cosa contiene: S1 giro 2 (rilievo S1-5): a quale dimensione di blocco la rete (RAM di un altro nodo) batte un NVMe locale; solo tempo di trasferimento. Metodo 2 calcola la banda di pareggio.
- Decisioni: nessuna; 2026-12-14.
- Numeri (STIMATO; D0 NVMe 25 µs RIPORTATO [S2015], banda 5-5,6 GiB/s [S2017]; latenza rete 5/11/50 µs ipotesi con fonti [S4017] [S1020]): 4 KiB: NVMe 25,8 µs; rete 5,3-53,3 µs; pareggio con rete ≥1,6-2,2 Gbit/s se X0 ≤11 µs, mai con TCP kernel 50 µs. 64 KiB: NVMe 36-37 µs; pareggio 16-21 Gbit/s. 2 MiB: NVMe 374-416 µs; serve ≥41-52 Gbit/s (solo banda 42,9-48,1).
- Domande aperte: latenza fissa reale della rete.
- Collegamenti: [S2015] [S2017] [S4017] [S1020].

### S2 — `S2_costo_gb_mese.py` (86), `S2_costo_gb_mese.awk` (42), `S2_costo_gb_mese.out` (44), `S2_costo_gb_mese_awk.out` (18), `S2_costo_gb_mese_hetzner.awk` (46), `S2_costo_gb_mese_hetzner.out` (27) — LETTO TUTTO (6 file)
- Cosa contiene: S2: costo per GB-mese di 1 GB di memoria fredda di una VM KVM in tre posti: (a) DRAM in più, (b) NVMe locale in mirror, (c) RAM di un altro server (c1 ferma, con TCP/RDMA ed EC o copia NVMe; c2 vendibile = costo opportunità). Cliente: provider hosting medi e MSP. Il .awk è solo controllo aritmetico; il secondo modo vero (giro 2, rilievo S2-5) è `_hetzner.awk` con prezzi di affitto mensile Hetzner (pagina 1/12/2026). Giro 3 (rilievo R-B4): con G multiplo di 64 i moduli interi non cambiano nulla.
- Decisioni: nessuna esplicita; 2026-12-14. Giro 2 (rilievo S2-2): se RDMA c'è già, costo 0.
- Numeri: DRAM 47 €/GB (Hostinger, RIPORTATO); NVMe 22.600 $ / 30 TB (RIPORTATO) = 0,64 €/GB; Hetzner CX23 5,99 €/mese per 4 GB; Hydra RDMA 970 $/macchina in 3 anni (RIPORTATO). Costo €/GB-mese (STIMATO): DRAM 1,31 (36 mesi) / 0,78 (60); NVMe mirror 0,035 / 0,021; RDMA+EC 0,089-0,356 (256-64 GB); RAM vendibile 1,87 (EC) / 3,00 (replica). DRAM = 36,9× NVMe. Pareggio RDMA=NVMe a 644-1.073 GB per host. Hetzner affitto: DDR5 1,859, DDR4 1,000, NVMe 0,057-0,080 €/GB-mese; rete 25 GbE 28 €/mese per host; DRAM/NVMe 28×; pareggio rete 25 GbE = NVMe a 351-491 GB per host. Rete 10 Gbit/s: 3,28 µs per pagina 4 KiB, 305.000 pagine/s.
- Domande aperte: CPU per cifrare non verificata (S2011 bloccata); se la rete 25 Gbit Hetzner fa RDMA non verificato; prezzo Hetzner include il margine.
- Collegamenti: [K2062] [J1035] [K2005] [S2001] [S2002] [S4018], calcolo M1.

### S3 caso 2 ancore — `S3_caso2_ancore.py` (85), `S3_caso2_ancore.awk` (57), `S3_caso2_ancore.out` (37), `S3_caso2_ancore_awk.out` (34) — LETTO TUTTO (4 file)
- Cosa contiene: S3 giro 5, risposta ai rilievi G4-M3 e G4-M4: (1) rapporto livelli (A) / pool a X=10,9 µs nel caso 2 (letto dalla tabella 3 di S3_pareggio_D.out; l'awk legge S3_pareggio_D_awk.out); (2) (A) del VPS medio per ancora D0=25 e 80 µs, con e senza tetto K'≤35%; (3) controllo con Meta TMO: D massima per K'≥10%; (4) (A) con K misurato da Meta. I due metodi coincidono.
- Decisioni: nessuna esplicita; 2026-12-14. Mostra che il pool vale 2,8-75 volte meno dei livelli.
- Numeri (STIMATO, 100 server × 512 GB, 17,97 €/GB/anno a noi 25%): (A)/pool caso 2 VPS: D 25-80 → 4,6-74,5 volte; D=120 → 2,8-8,4. Caso 1 (K=30%): 19.749 GB [88.720 €/anno] per ogni D. Ancora D0=25: 41.023 (D=6) → 5.435 GB (D=120). D0=80: 149.841 → 13.292. Con tetto 35%: max 24.812 GB [111.469 €]. Parte 3: K'≥10% solo se D ≤128 µs (D0=25) o ≤314 µs (D0=80); a D=470 µs K' 3,1-6,9% (TMO dice 10-19% con SSD p99 470 µs-9,3 ms: il modello è pessimista rispetto a Meta). Parte 4 (K Meta RIPORTATO): 4% → 1.920 GB [8.626 €]; 7% → 3.468 [15.582]; 10% → 5.120 [23.002]; 12% → 6.284 [28.229]; 19% → 10.809 [48.559].
- Domande aperte: TMO è su container Meta, non VM (indicativo); scelta dell'ancora D0.
- Collegamenti: S3_pareggio_D.out/_awk.out, RF_ancora_budget.py, [S1021] [RL001] [RL002] [R3007].

### S3 FluidMem — `S3_fluidmem_vm.py` (77), `S3_fluidmem_vm.awk` (48), `S3_fluidmem_vm.out` (25), `S3_fluidmem_vm_awk.out` (15) — LETTO TUTTO (4 file)
- Cosa contiene: S3 giro 4 (rilievo G3-A1), corretto nel giro 5 (G4-B1, G4-M1, G4-B5): dalle medie misurate dentro una VM KVM dal paper FluidMem (ICDCS 2020) ricava il tempo di un page fault remoto e il "tempo di rete" X, per confrontarlo con la lettura del disco D. Metodo 1 formula inversa; metodo 2 simulazione di 200.000 accessi con generatore Park-Miller (il vecchio generatore perdeva bit: quota 0,2581 invece di 0,25, corretto nel giro 5).
- Decisioni: giro 5: f=0 escluso (la fonte dice "slightly over 25%"), stampato solo per confronto; f_swap=0,175 per lo swap. Attenzione dichiarata: la sottrazione misura il ritardo visibile, non la rete (per RAMCloud dà 0,0 µs mentre la lettura sincrona è 15,62 µs). 2026-12-14.
- Numeri (RIPORTATO [R8001]: medie FluidMem DRAM 24,84, RAMCloud 24,87, Memcached 65,79; Swap DRAM 26,34, NVMeoF 41,73, SSD 106,56 µs). Ricavati (STIMATO): fault remoto con f=0,25: FluidMem Memcached (TCP kernel) 84,4-87,7 µs vs Swap SSD 138,7-142,1 vs Swap NVMeoF 52,3-55,6. X_tcp_kernel 54,6 µs < D_ssd 107,0 µs (f=0,25). Con f_swap=0,175: Swap SSD 127,0-129,2; NVMeoF 48,5-50,6; Memcached 84,4-94,0.
- Domande aperte: il modello di SSD della fonte non è detto; X non è il tempo di rete vero.
- Collegamenti: [R8001].

### S3 latenza TCP — `S3_latenza_tcp.py` (127), `S3_latenza_tcp.awk` (70), `S3_latenza_tcp.out` (107), `S3_latenza_tcp_awk.out` (75) — LETTO TUTTO (4 file)
- Cosa contiene: S3 giro 2 (rilievi S3-2 e S3-7; prima il valore "C" era scritto 0 a mano): quanti GB in più dà il pool di RAM tra server DOPO i livelli locali DRAM+NVMe (candidato 1), in funzione della latenza di rete X. Modello "stesso rallentamento ammesso" con Zipf (a=0,8-1,2 ipotesi), K=30% su NVMe, L_nvme 43,2-63,2 µs, D=25 µs, L_pool = L_nvme - D + X. Metodo 1 integrale + bisezione; metodo 2 awk blocchi discreti server per server. Coincidono. Giro 3 (rilievo R-M2): tolta la scorciatoia; dichiarato che il pareggio X=D è per costruzione, non un risultato.
- Decisioni: nessuna esplicita; 2026-12-14.
- Numeri (STIMATO; latenze RIPORTATO: RDMA 4,3 µs [S2003], TCP DPDK 10,9 µs [S4017], TCP kernel 51 µs [S1020], 155 µs [S3016]; scenari Azure da Coach [S3010] RIPORTATO, VPS ipotesi): livelli (A) VPS +19.749 GB, Azure condivisa +10.752, dedicati +6.363. Pool caso centrale a=1 a X=10,9: VPS +265 GB = 4.764 €/anno (a noi 1.191), 1,3% di A; VPS s0×3 +762 (3,9%); Azure 8% +1.237 (11,5%); Azure Coach +1.308 (12,2%); dedicati +1.650 GB = 29.643 €/anno (a noi 7.411), 25,9%. Con RDMA 4,3 µs: 2,0-45,7% di A. Per X ≥ 25 µs = 0 GB (TCP kernel 51 µs non serve). Pool senza limite: w = 2,0-20,8%.
- Domande aperte: Zipf per VM KVM non misurato; p usato come quota di server (ipotesi); VPS senza misure.
- Collegamenti: S3_pareggio_D.py/.awk, R3_sensibilita_D, [S2015] [S2003] [S2004] [S4017] [S1020] [S3016] [S3010] [K2005].

### S3 pareggio D — `S3_pareggio_D.py` (206), `S3_pareggio_D.awk` (134), `S3_pareggio_D.out` (140), `S3_pareggio_D_awk.out` (121) — LETTO TUTTO (4 file)
- Cosa contiene: S3 giro 3 (rilievi R-A1, R-M1, R-M2) e giro 4 (G3-A1, G3-M2, G3-B4): pool di RAM tra server contro NVMe del cliente, con la latenza NVMe D e la latenza di rete X come parametri. Tabella 1: pareggio cercato (bisezione nel .py, scansione nell'awk). Tabella 2: GB in più oltre i livelli con percorso P1 "stesso software" (L_pool = S_n + X, LIMITE ALTO) e P2 "FluidMem misurato" (L_pool = 34,9/48,3/86,2 µs, INDICATIVO: InfiniBand nativo, sull'host, non in VM). Tabella 3 caso 2 (rallentamento fisso = quello di D=25). Giro 5: X=41 escluso dalla fonte; X=54,6 limite basso per TCP del kernel in VM; tolto "19 µs NVMe-oF/TCP" (G4-B2). I due metodi coincidono (differenze di 0,05 µs per la scansione).
- Decisioni: nessuna esplicita; 2026-12-14. Dichiarato: pareggio X* = D per costruzione nel percorso P1; D* = F - S_n in P2 (aritmetica).
- Numeri (STIMATO; D con fonte RIPORTATO: 5-6 µs Optane-like (fuori produzione), 25 µs "state-of-art" [S2015], ~30 µs Kioxia CD9P-R, 60-90 µs "most drives", 80 µs Micron 7450, 90 µs Kioxia CM6/CD6, 110-120 µs PCIe 3; S_n 18,2 o 9 µs): P2 pareggio D* = 16,7/30,1/68,0 µs (S_n=18,2) e 25,9/39,3/77,2 (S_n=9). Tabella 2, VPS medio S_n=18,2: D=6 solo 57 GB a X=4,3; D=25 390/265 GB (X=4,3/10,9); D=80 630/574 GB, con TCP kernel X=54,6 210 GB, F=86,2 99 GB; D=120 684/645. Core dedicati D=80: 6.096/5.426 GB; X=54,6 1.216. Tabella 3 (caso 2): D=80 K'=14,5%, (A) VPS 7.828 GB, pool X=10,9 575 GB (7,3%); core dedicati 2.522 → pool 3.948 (156,5%). Valore (A) VPS a noi: caso 1 88.720 €/anno per ogni D; caso 2: 184.295 (D=6), 88.720 (D=25), 35.169 (D=80), 24.417 (D=120). Core dedicati X=4,3: a noi 1.242 (D=6) → 30.633 €/anno (D=120).
- Domande aperte: latenza NVMe reale del provider (decide il valore anche del candidato 1, cfr. commit "la latenza NVMe decide anche il valore del candidato 1"); P1 somma misure di sistemi diversi (ottimista); Zipf a=1 ipotesi.
- Collegamenti: S3_latenza_tcp, S3_fluidmem_vm, S3_caso2_ancore (legge la tabella 3), [S2015] [S4017] [S5002-S5005] [R3007] [S3015] [R8001] [S6001] [S1020] [S3016] [S3010] [K2005].

### S3 confronto — `S3_pareggio_D_confronto.py` (60), `S3_pareggio_D_confronto.out` (5) — LETTO TUTTO (2 file)
- Cosa contiene: confronto automatico tra metodo 1 (S3_pareggio_D.out) e metodo 2 (S3_pareggio_D_awk.out), con assert sul numero di celle.
- Decisioni: nessuna; 2026-12-14.
- Numeri (MISURATO, confronto programmi): 28 pareggi, scarto max 0,05 µs; 780 celle GB, scarto max 4 GB; 0 celle con 0 contro non 0; tabella 3: K' scarto 0,0 punti, (A) 3 GB, pool 80 celle scarto 3 GB.
- Domande aperte: nessuna.
- Collegamenti: S3_pareggio_D.out, S3_pareggio_D_awk.out.

### S3 pool vs tiering — `S3_pool_vs_tiering.py` (104), `S3_pool_vs_tiering.awk` (64), `S3_pool_vs_tiering.out` (72), `S3_pool_vs_tiering_awk.out` (64) — LETTO TUTTO (4 file)
- Cosa contiene: prima versione S3 (giro 1): GB vendibili in più per 100 server KVM: solo livelli locali (DRAM+NVMe) contro livelli + pool di RAM tra server. Modello a due classi di server (limitati da RAM, quota p; limitati da CPU, con RAM bloccata s0). Pool con TCP lenta fissato a 0 A MANO (dichiarato ipotesi; il caso generale è in S3_latenza_tcp, giro 2, rilievo S3-2); RDMA con quota "tiepida" w ipotetica. awk server per server; coincidono.
- Decisioni: nessuna esplicita; 2026-12-14. Avvertenza: RDMA richiede schede/switch che un provider medio di solito non ha (non verificato).
- Numeri (STIMATO; Coach Azure RIPORTATO [S3010]: RAM bloccata 18% / 8% / 24%, memoria collo di bottiglia 29% / 49%; quota fredda 25-35% RIPORTATO Google/Meta; VPS p=0,90 s0=1,6% ipotesi): VPS caso centrale: livelli +19.749 GB = 354.882 €/anno tetto, a noi 88.720; RAM bloccata 819 GB; pool RDMA +819 GB = 14.721 €/anno, a noi 3.680. Azure CPU condivisa: livelli +10.752 GB (193.213 €); pool da solo 4.096; RDMA +2.509 GB = 45.083 € (a noi 11.271). Range livelli 2.475-24.812 GB. Controllo CPU: con 2 GB/vCPU e CPU 1:1 metà RAM bloccata (256 GB); altrimenti 0.
- Domande aperte: w (pagine tiepide) senza misura; p e s0 del VPS medio senza misura.
- Collegamenti: calcolo R1/J1 del memo, [J1034] [A029] [S3003] [S3006] [S3010] [S3012] [S3016] [S3018] [S4017] [K2005], S3_latenza_tcp.

### T1/T2 regola unica — `T1_T2_regola_unica.py` (86), `T1_T2_regola_unica.awk` (61), `T1_T2_regola_unica.out` (38), `T1_T2_regola_unica_awk.out` (30) — LETTO TUTTO (4 file)
- Cosa contiene: giro 3 revisione T (rilievi M2, B3, B4): una regola unica per il valore delle GPU PROPRIE liberate, uguale per T1-A (quota del tempo-GPU tolta su H100), T1-B (più modelli 8B su meno GPU, "parcheggio" in RAM), T2-A (parco misto 128 H100). Valore = capacità nuova evitata min(g,k)·N + energia delle GPU che restano libere (TETTO al TDP). awk: T1-B simulazione minuto per minuto con raffiche (indipendente); T1-A/T2-A percorso di 36 mesi (controllo).
- Decisioni: con g=0 resta solo l'energia (rilievo B3: prima T2-A metteva 0); "chi cresce compra B200" è una deduzione (rilievo B5), per questo si stampa anche "si ricomprano H100". 2026-12-14. Nota del file: la formula ceil sovrastima le GPU liberate a uso basso.
- Numeri (STIMATO; prezzi RIPORTATO: B200 per token 1,17/6,3-1,17/4,2 $ per ora-H100, H100 1,17 $/h, RTX PRO 6000 0,68 $/h, energia 350-700 W × 9,52-14,27 c/kWh, RAM 3.066,99 $/64 GB): energia per GPU spenta 292-875 $/anno. T1-A per H100: g=0 solo 29-438 $/anno (a noi 7-109); g=20% 181-838 $ (a noi 45-210); con H100 ricomprate fino a 5.343 $. T1-B (10 modelli): g=0 → negativo solo capacità (-2.556 $, costo RAM); g=20% 8.847-17.431 $ (a noi 2.212-4.358); g=50% fino a 47.412 $ (a noi 11.853). Simulazione awk: a u=5% servono 3 GPU (non 1-2 come la formula). T2-A 128 H100: g=0 3.211-42.877 $/anno (a noi 803-10.719); k=25% g=20% 34.777-54.352 $ (a noi 8.694-13.588); k=64% g=50% fino a 133.693 $ (a noi 33.423). Percorso awk coerente (es. k=0,64 g=0,20 → 63.320-105.145 vs 43.242-79.728 del .py: differenza dovuta al percorso mensile).
- Domande aperte: consumo reale di GPU poco usata (non verificato); crescita g ipotesi; cosa compra chi cresce.
- Collegamenti: T1_valore.py, T2_calcoli.py, T1_indipendente.awk, [T2020] [T2021] [T2030] [T4001] [T4007] [T5005] [T5006].

### T1 indipendente — `T1_indipendente.awk` (59), `T1_indipendente.out` (38) — LETTO TUTTO (2 file)
- Cosa contiene: T1 secondo metodo (giro 2 della revisione, rilievo M4) a simulazione. Parte A: quota s del lavoro GPU tolta tenendo la KV cache durante le pause degli agenti (simulazione sessioni turno per turno) — dichiarata TETTO, non stima, perché la KV in HBM non costa nulla qui. Parte B: GPU come cache dei modelli, simulazione minuto per minuto di 10 modelli a raffiche (99% dei minuti).
- Decisioni: parte A declassata a tetto; il secondo modo indipendente per A è T1_ritenzione.awk. 2026-12-14.
- Numeri (STIMATO, tutti i parametri ipotesi): A: s = 5,5%-88,4%; valore 559-30.211 $/GPU/anno a 1,17-3,90 $/h. B: u=5% servono 3 GPU su 10 → 69.189-236.592 $ meno RAM, a noi 17.297-59.148; u=20% 5 GPU → a noi 12.173-42.066; u=50% 9 GPU → a noi 1.923-7.902.
- Domande aperte: tutti i parametri di A senza fonte.
- Collegamenti: T1_valore.py, T1_ritenzione.awk, [T1031] Continuum, [T4001].

### T1 ritenzione — `T1_ritenzione.awk` (78), `T1_ritenzione.out` (23) — LETTO TUTTO (2 file)
- Cosa contiene: T1-A secondo modo davvero indipendente (giro 2, rilievo M4): conta il tempo-GPU e fa pagare la HBM occupata durante la pausa dello strumento. Pausa di pareggio (tenere vs ricalcolare/ricaricare) e quota s tolta dalla "ritenzione furba" (sceglie il minimo a ogni pausa) per i casi senza offload / offload che blocca / offload sovrapposto.
- Decisioni: il caso giusto per la "regola severa" è con offload già configurato; 2026-12-14.
- Numeri (STIMATO; ingressi RIPORTATO: KV Llama-3.1-8B 125.000 byte/token, H100 80 GB, prompt di sistema ~32.000 token, 20 turni, pause 2-30 s, BW 4-35 GB/s, v 71-176 token/s; P, D, O ipotesi): pareggio vs ricalcolo 24-96 s; vs ricarica che blocca 1,7-15 s; vs ricarica sovrapposta 0,18-1,56 s. s senza offload: 55,7-90,7% (P=5.000) / 0-80,7% (P=20.000); con offload: 0-65,9% (a 35 GB/s = 0%). Valore per H100: energia 0-577 $/anno (a noi 0-144); capacità B200 0-1.608 (a noi 0-402); H100 ricomprate 0-6.754 (a noi 0-1.688).
- Domande aperte: P, D, O non letti in fonti; con offload veloce il valore è zero.
- Collegamenti: T1_valore.py sez. R, T1_indipendente.awk, [T1001] [T1003] [T1031] [T1039] [T2002] [T2004] [T2021] [T4007] [T5005] [T5006] [R7001].

### T1 ritenzione sensibilità — `T1_ritenzione_sens.py` (110), `T1_ritenzione_sens.awk` (50), `T1_ritenzione_sens.out` (103), `T1_ritenzione_sens_awk.out` (73) — LETTO TUTTO (4 file)
- Cosa contiene: giro 3 revisione T (rilievo M1): sensibilità di T1_ritenzione al costo vero della HBM tenuta (phi 0,25/0,5/1/1,7), alla HBM libera (H100 60 GB, B200 160 GB) e alla velocità di ricarica (4/35/57,5 GB/s). Python in forma chiusa; awk turno per turno (stesso modello, controllo; risultati identici). Controllo esterno vero: pareggio HBM/RAM misurato dall'articolo RD002.
- Decisioni: dichiarato FAVOREVOLE AL CUNEO (si suppone che senza ritenzione la KV venga sempre buttata; RD002 misura che a carico basso vLLM la tiene al 97-100%). Non contati coda e TTFT. 2026-12-14.
- Numeri: pareggio ricarica che blocca: H100 0,6-60 s, B200 1,6-160 s; ricarica sovrapposta (100.000 token, 12,5 GB) 0,06-6,25 s; vs ricalcolo 14-1.024 s (STIMATO). RD002 (RIPORTATO): t1 = 1,13 s H100 NVL, 0,86 s A100, 0,17 s L40S; "t1 ~ 1 s, offload at suspension". Pause agenti MORI 1,1 s mediana, 2,03 s al 90% (RIPORTATO). Quota s: senza offload 0-93,5%; con offload sovrapposto a 35-57,5 GB/s sempre 0,0%; offload che blocca a 57,5 GB/s 0-20,3% (B200, phi 0,25), 0% con phi ≥1 su H100 (STIMATO).
- Domande aperte: phi reale; carico reale (a carico basso la ritenzione già avviene).
- Collegamenti: T1_ritenzione.awk, [RG003] (articolo RD002), [T1001] [T1003] [T2030] [T4007] [R7001].

### T1 valore — `T1_valore.py` (109), `T1_valore.awk` (43), `T1_valore.out` (77), `T1_valore_awk.out` (57) — LETTO TUTTO (4 file)
- Cosa contiene: giro OLIX T1 (memoria e dati): valore per cliente e per noi (25%) di tre idee: A) KV cache a livelli su GPU proprie; B) GPU come cache dei modelli (modelli poco usati parcheggiati in RAM); C) SAP HANA, memoria tolta (archiviazione/estensione su disco: C0 TCO SNP tetto, C1 cliente Runtime, C2 cliente Enterprise). Sezione R: "regola unica" per le GPU proprie liberate (giro 2, rilievo M1). L'awk è solo controllo aritmetico (rilievo B7), dal giro 3 controlla tutte le righe di R e C1.
- Decisioni: giro 2 (M1): GPU propria liberata vale 0 di capacità a domanda ferma (solo energia), a domanda che cresce il costo della capacità nuova (B200 per token; RTX PRO 6000/H100 per posti modello); B200 per un 8B "non è un acquisto credibile: non la uso". Giro 3 (M2): le righe "domanda che cresce" sono TETTO; i numeri con min(g,k) sono in T1_T2_regola_unica. HANA Runtime: licenza non dipende dai GB → resta solo la RAM. 2026-12-14.
- Numeri: KV Llama-3.1-8B: 8.000/32.000/128.000 token = 1/4/16 GB (STIMATO da 62,5 KB [T1003] e 32 layer). Prezzi H100 (RIPORTATO): possesso 1,17 $/h; affitto 3,00 GCP, 3,38 Spheron, 3,90 AWS. A: 1.025-17.082 $/GPU/anno (a noi 256-4.270) (STIMATO, s ipotesi). B: RAM 160 GB = 7.667 $ (2.556 $/anno); u=5% 10→1 GPU: 89.687-304.920 $/anno (a noi 22.422-76.230); u=50%: 7.693-31.608. C0: HANA TCO 250.000 €/TB/anno (DICHIARATO SNP) → 50.000-375.000 €/anno. C1 Runtime: 1.917-23.961 $/anno (a noi 479-5.990). C2 Enterprise: licenza 1,5 M$ per 1.500-1.600 GB (RIPORTATO, articolo 2021) → 938-1.000 $/GB, supporto 22% = 206-220 $/GB/anno → 41.250-330.000 $/anno (se SAP lascia ridurre i GB: non verificato). R: energia 292-875 $/anno per GPU spenta; T1-A s=10-50%: domanda ferma 29-438 $/anno, B200 163-1.220, H100 1.025-5.125; T1-B simulazione: 27.228-69.189 $ a domanda che cresce.
- Domande aperte: s, u, dimensioni sistemi sono ipotesi; SAP permette di ridurre i GB? (non verificato); costi da grande compratore (un piccolo paga di più).
- Collegamenti: T1_indipendente.awk, T1_ritenzione.awk, T1_T2_regola_unica, T2_calcoli.py, [T1003] [T1006] [T1008] [T1022] [T1025] [T1030] [T1039] [T2020] [T2021] [T4001] [T4007] [T5005] [T5006].

### T2 — `T2_calcoli.py` (120), `T2_calcoli.awk` (47), `T2_calcoli.py.out` (133), `T2_calcoli.awk.out` (65) — LETTO TUTTO (4 file)
- Cosa contiene: giro OLIX T2 "calcolo ed energia" (14/12/2026): A) inferenza su parco misto (decode su GPU meno care); B) inferenza che segue la potenza (allaccio flessibile ottenuto spostando l'inferenza); C) CI che non ricalcola (cache verificata senza migrare a Bazel). L'awk dichiara cosa è davvero indipendente: A spesa×quota solo controllo aritmetico; A parco già pagato simulazione mensile (controllo, non indipendente); B fonte diversa (Accenture); C stessa formula.
- Decisioni (2026-12-14, Claude con revisore): i 25%/39% di Spheron sono "representative, actual results vary" (illustrativi); il conto con i token "NON è una conferma"; chi deve crescere compra GPU nuove (B200 costa 4,2-6,3 volte meno per token) → il parco misto vale solo per GPU già pagate (rilievo M5); idea B: ricavi LORDI e RINVIATI, 24 mesi = caso con batteria, non del nostro prodotto; idea C: vale zero se le macchine proprie restano accese.
- Numeri: prezzi H100 (RIPORTATO): TCO 1,17 $/h, affitto Spheron 2,86, neocloud mediana dic 2026 4,29. A: 32-512 GPU, spesa 262.380-15.392.932 $/anno; risparmio 10-39% → a noi 6.559-1.500.811 $/anno (STIMATO su numeri DICHIARATI Spheron). Token: 0,892 vs 0,538 $/Mtok = -39,7%. B200 vs RTX PRO 6000 -86% per token; H100 costa 4,2/6,3/5,9 volte la B200 (RIPORTATO, un solo modello Qwen 3.5 397B). Parco già pagato 128 H100: g=0 → 0; k=25% g=20% → 209.904 $ (TCO) / 513.098 (affitto); al costo B200 33.318-49.977 $ (a noi 8.330-12.494). Simulazione awk: k=0,25 g=0,20 → 181.235 GPU-ora evitate/anno. B: Occam 0,7-0,9 mld $/GW-mese, sviluppatore 150 M$/GW-mese (RIPORTATO) → 5-100 MW, 6-24 mesi: 21-2.160 M$ lordi; 1% a noi 0,04-3,6 M$ (1% ipotesi); Accenture >10 M$/MW-anno. C: 1,75 M min/mese (RIPORTATO, un utente) × 0,002-0,022 $/min × 20-50% → 8.400-231.000 $/anno, a noi 2.100-57.750.
- Domande aperte: misura vera del guadagno k sul traffico reale (non esiste nelle fonti); margine dei ricavi B non noto; prezzi Emerald/GridCARE non trovati; costo vero runner propri non verificato; modelli piccoli non verificati.
- Collegamenti: T1_valore.py sez. R, T1_T2_regola_unica, [T2004] [T2005] [T2010] [T2016] [T2020] [T2021] [T2030] [T2035] [T2036] [T4005] [T4007].

Conteggio: 130 file LEGGI letti per intero su 130; 0 file DATI catalogati su 0; non letti: nessuno.
(Per brevità i file della stessa sigla — .py, .awk, .out, _awk.out — sono raggruppati in una voce; ogni percorso compare nel titolo della sua voce. Le uscite lunghe (S3_pareggio_D*.out, S3_pool_vs_tiering*.out, T1_ritenzione_sens*.out, T2_calcoli.py.out) sono state lette riga per riga; per S3_pool_vs_tiering_awk.out un primo comando con filtro ha mostrato solo alcune righe, poi il file è stato riletto intero.)
