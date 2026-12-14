# Risposta alla revisione W1 — giro 1 (14/12/2026)

Autore della scheda `temi/W1-shock-ram.md`. Per ogni rilievo: prima ho cercato prove contro l'obiezione; ho dato ragione
solo con la prova. Scheda corretta: stessa posizione (versione 2). Nessun commit. **La prova TeraHeap non è stata fatta
(non autorizzata): è solo descritta nella scheda.**

**Fonti nuove (W4001-W4023):** W4002 paper ASPLOS 2023 pubblicato (typeset.io), W4005-W4007 documentazione Spark, W4008-W4009
blog OVHcloud, W4010 Clubic, W4011 The Register, W4012-W4015 listini AWS m6i/m6id/r6i/r6id (Vantage), W4016 listino
componenti Hetzner, W4017 tracker prezzi RDIMM, W4020 indice VDURA, W4021 tracker SSD, W4022 Databricks, W4023 listino EMR.
**Bloccate:** W4001 TOPLAS (403), W4003 tesi del porting su G1 (connessione chiusa), W4004 ANU (403), W4019 Zones (403);
W4018 pagina Dell senza prezzo. **Repository TeraHeap:** clonato in sola lettura nello scratchpad (fuori dal repo).

**Calcoli nuovi** (ognuno con `.out`, e un secondo modo awk con **altri dati o altri conti**):
`calcoli/W1_valore_gb_v2.*`, `calcoli/W1_rapporto_ram_nvme.*`, `calcoli/W1_risparmio_A_v2.*`.
I vecchi `W1_valore_gb_ram.*` e `W1_risparmio_idee.*` restano come storico (validi per B, C, NameNode).

---

## 1. Idea A — le quattro domande

### (a) Il "2-8×" contro quale configurazione? Il numero giusto

**Difesa (in parte riuscita):**
- Spark-SD **non** ha un heap piccolo rispetto alla DRAM: heap = DRAM meno 16 GB (PageRank 64 GB su 80) [W4002:555,
  tabella 3; DR2 = 16 GB, W4002:615-617]. È "piccolo" rispetto ai dati: per tenere in heap tutta la cache di PageRank
  servirebbe 1 TB (colonna Spark-MO) [W4002:555]. Nessun cliente compra 1 TB per 32 GB di dati.
- La cache di Spark-SD (in heap fino al 50%, il resto serializzato su NVMe) è il livello "memoria e disco" di Spark
  [W4005:2653-2654] e la cache serializzata che la guida di Spark consiglia contro il GC [W4006:303-308]: è una
  configurazione che i clienti usano.
- Il confronto "meno DRAM" **è** contro Spark con molta più DRAM: in figura 6 Spark-SD gira con 48/80/144 GB (PageRank) e
  50/84/152 GB (CC), TeraHeap con 32-33 GB [W4002:671]; testo: "usando tra 1,3× e 4,6× meno DRAM, TeraHeap fa meglio fino
  al 65%" [W4002:794-797]. Il 4,6× è quindi "TeraHeap con 33 GB contro Spark con 152 GB e cache su disco".
- Il +73% (stessa DRAM) è nel paper pubblicato [W4002:37, 606]: le slide dicono +54% perché mostrano solo 3 carichi
  [RB003:194-213]. **Respinto** il "+73% sbagliato".

**Accettato (con prova):**
- Il numero da usare è quello **pubblicato: 1,3-4,6× (Spark), 1,2× (Giraph)** [W4002:38, 794]; il "2-8×" veniva dal
  preprint arXiv [W1030:83-88, 1613-1627]. Corretto.
- Il paper non dice l'heap di Spark-SD nei punti con più DRAM (presumo DRAM − 16 GB: non verificato). H1 di TeraHeap è
  regolato a mano [W4002:613-615].
- **Mancano:** confronto contro Spark tutto in DRAM (non esiste: Spark-MO usa Optane in Memory Mode, TeraHeap +48% in media,
  nessun dato di DRAM [W4002:1145]); confronto di DRAM contro G1 (solo a pari DRAM: +21-48% [W4002:907]); Spark SQL/ETL
  (la cache SQL è colonnare e compressa [W4007:78-84]); JDK 21+.
- Altri paper: **FlexHeap** (W1049) confronta solo a pari DRAM contro G1 (+33% Spark TPC-DS, +30% Elasticsearch
  [W1049:24-25, 861-890]): nessun numero di DRAM risparmiata. **Clove** (RB007) confronta con "tutto in DRAM locale" ma su
  CXL, con Java non-Spark (Ehcache, JGraphT, H2) e nel testo dà solo la riduzione del rallentamento rispetto ad altri
  sistemi (22-84%), non il rallentamento assoluto [RB007:126, 895, 958-1000]. **Tesi FORTH 2025** (W1033): Spark nativo
  "MEMORY-AND-DISK" con cache su NVMe, la stessa base di Spark-SD [W1033:333-347]. **TOPLAS 2024:** abstract senza il
  numero (StorageNewsletter lo ha perso [RB004:114]); testo bloccato (W4001).
- **Risposta:** il numero giusto è **1,3-4,6× contro Spark con cache su disco e DRAM fino a 144-152 GB, solo ML/grafi con
  RDD in cache, Parallel GC**; **contro G1 e contro Spark SQL il numero manca**. Nel calcolo il −17%/−50% è ora scritto come
  ipotesi (`W1_risparmio_A_v2.py`, intestazione).

### (b) Licenza e stato del codice: cosa significa per un prodotto

**Verificato sul repo** (copia in sola lettura): niente licenza in cima; `jdk17u067/LICENSE` GPLv2; `gc/teraHeap/*.cpp/hpp`
senza intestazione; `allocator/` e `tera_malloc/` (30 file, ~81 KB) senza licenza. Rami: `master` 27/1/2024
(`e3fa6d48`), `develop` 7/8/2024, `jdk17` 1/9/2024, **`pebs` 17/7/2025**.
**Correzione al revisore:** il codice non è "fermo dal 1/9/2024": l'ultimo commit pubblico è del **17/7/2025** (ramo
`pebs`, commit `a0ce602e`). Il resto del rilievo A3 è **accettato**.
**Per un prodotto (servizio + misura del risparmio, codice proprio):**
1. La JVM consegnata al cliente è opera derivata di OpenJDK: sorgenti sotto GPLv2 al cliente, che può ridistribuirli. Il
   codice JVM non può essere il fossato.
2. `allocator`/`tera_malloc` sono piccoli: o li riscriviamo o chiediamo un permesso scritto agli autori. Il nome "TeraHeap"
   non va usato.
3. Resta nostro, e lo vendiamo: strumento di misura del risparmio (GB/istanze per job prima/dopo dalle fatture),
   integrazione con Spark, scelta degli oggetti, manutenzione a ogni rilascio JDK/Spark. È il modello dei venditori di
   build OpenJDK supportate [RB010:59] ed è coerente con "pilot fisso + percentuale".
4. Rischio "lo fa Red Hat gratis": più basso di come scritto nel giro 1 (nessun porting su G1/JDK 21 pubblicato in ~3 anni;
   nessuna JEP trovata [RB005]), ma il codice è pubblico per tutti.

### (c) G1/ZGC: cosa servirebbe

Conteggio nel repo: righe che citano TeraHeap in `gc/parallel` 225, `gc/g1` 0, `gc/z` 0. Quindi **solo Parallel GC**
(rilievo A4 accettato). Cosa servirebbe (dal codice e dal paper, non provato): H2 fuori dalle regioni G1; barriera di
scrittura H2→H1 in interprete, C1, C2 [RB003:183]; escludere H2 dalla marcatura concorrente e dalle raccolte miste;
spostare in H2 durante l'evacuazione; usare H2 per gli oggetti humongous [W4002:910-922]. ZGC: barriere di lettura e
puntatori colorati devono riconoscere H2. **Difesa:** per Spark batch G1 non è un prerequisito: Spark 4 usa G1 solo perché è
il default di JDK 17 [W4006:361], cambiare GC è un flag, e a pari DRAM TeraHeap batte G1 del 21-48% [W4002:907]. Il porting
serve per i servizi a bassa latenza. Mattone vicino: FlexHeap in G1/JDK 21, codice pubblico [W1049:1333-1335].

### (d) Chi paga: Spark; Elasticsearch fuori

- **Elasticsearch: accettato (A2).** Heap ≤50% della RAM e ≤26-30 GB [RB008:86,101]: i GB grossi sono cache del sistema
  operativo, non heap. Tolto dal bersaglio, dalla prova e dalla mappa. Per ES l'idea pertinente è FlexHeap [W1049].
- **Spark, numeri nuovi:** Databricks 7 miliardi $ annualizzati, >1.000 clienti sopra 1 M$/anno [W4022:165-170] (le macchine
  cloud si pagano in più); EMR fa pagare la memoria a parte, 0,0057785 $/GB-ora in Serverless [W4023:282] = 50,6 $/GB-anno;
  la memoria è il 45% del costo di un worker 4 vCPU/30 GB e il 47-48% del prezzo di r6i.xlarge
  (`W1_valore_gb_v2.out`). Spark su Kubernetes in azienda: RAM comprata, 19,8-43,2 $/GB netti.
- **Risparmio per 1 TB di RAM executor** (`W1_risparmio_A_v2.out`, riduzione 17-50% ipotizzata): on-prem 3,4-22,1 mila $
  una tantum; cloud con NVMe locale già presente 2,5-17,7 mila $/anno; cloud senza NVMe 1,0-4,1 mila $/anno; EMR Serverless
  8,6-25,9 mila $/anno (lordo).
- **Etichetta:** adotto "**candidato forte da provare**" del revisore.

---

## 2. Prezzi DRAM/NAND, OVH, Hetzner, AWS e rapporto RAM/SSD

- **OVH:** trovata la fonte di **prima mano** per x6 (blog di Klaba, 17/8/2026 [W4008:1355]). x9, x12, "NVMe x7", "dischi
  x3,5" restano di seconda mano (post su X letto da The Register [W4011:104], InfoQ [U1023:216], Clubic [W4010:138]): ora
  scritto così. Trovato anche un blog OVH più vecchio con previsione +250-300% a fine 2026 su settembre 2025 [W4009:473],
  superata dai fatti.
- **NVMe x7 contro SSD 323 nella stessa fonte (spiegazione):** i due numeri non possono avere stessa base e stessa data.
  x7/3,23 = 2,17 e x3,5/1,48 = 2,36 sono simili a x12/6,04 = 1,99 (`W1_rapporto_ram_nvme.out`): [deduzione] "x7" e "x3,5"
  sono probabilmente valori più recenti (agosto o previsione) dell'indice di giugno, o l'indice SSD è un mix. Una fonte
  indipendente (VDURA, SSD enterprise) dà x5,46 al 2Q26 e x6,53 al 3Q26 sul 3Q25 [W4020:59-85]: più vicina a "x7". Non
  risolvibile senza il post originale.
- **Rapporto RAM/SSD: rilievo S3 accettato, "1,87 confermato" ritirato con questi dati:** OVH grafico 1,87; OVH testo 0,86;
  VDURA ~1,1; TrendForce contratti 2Q-4Q26 0,86-1,10. Il livello assoluto resta 18-91:1 a seconda del canale.
- **Hetzner:** aggiunto il listino componenti di prima mano (W4016); AX102 con attivazione +113%/+136% (C9, rifatto in
  `W1_valore_gb_v2.*`); data 13/2/2026 riscritta come data dell'aggregatore.
- **AWS:** "resto fermo" citato solo da U1023:227; W1016 tolto da quella frase (S7). "Invariato" dichiarato come deduzione.
- **TrendForce:** 1Q27 "terza mano" (S8); 4Q26 = DRAM convenzionale, applicato al server come ipotesi (S6); revisione
  luglio→novembre segnalata.

## 3. Valore del GB: metodi davvero indipendenti

Rilievo S5 **accettato**. Rifatto in `W1_valore_gb_v2.*` con dati di fonte, canale e data diversi, tutti **netti NVMe**:
A moduli (contratto Samsung+TrendForce e dettaglio Amazon; NVMe 0,50-0,75 $/GB [W4021, W4020]) = 19,8-43,2 $/GB;
B listino del fornitore di server Hetzner [W4016] = 24,5-36,3 $/GB-anno; C listino AWS con l'NVMe locale prezzato dalle
istanze "d" = 14,8-34,5 $/GiB-anno se l'NVMe c'è già. Il secondo modo (awk) usa altri dati (Counterpoint 12 $/GB come base,
pacchetti Hetzner) o altri conti (minimi quadrati su 4 istanze). A e B, indipendenti, si spiegano a vicenda: 7-20 mesi di
noleggio Hetzner pagano il modulo. Il "3,2 $/GB" NVMe senza fonte (A8) è tolto.

---

## 4. Tabella dei rilievi

| Rilievo | Esito | Prova | Correzione |
|---|---|---|---|
| S1 contraddizione 2027 | **Accettato** | W1004:571; W1019:129-130; W1006:148 | concordano sul 2027, divergono 2028-2030; TrendForce più recente |
| S2 ijiwei | **Accettato** | W1021:123-124 | attribuito a ijiwei |
| S3 "1,87 confermato" | **Accettato** | U1023:216; W4020; calcolo | ritirato, range 0,86-1,87 |
| S4 x9/x12 non tornano | **Accettato** | `W1_rapporto_ram_nvme.out` sez. 4 | scritto, con possibile motivo (compratore senza LTA, deduzione) |
| S5 metodi non indipendenti | **Accettato** | W1_valore_gb_ram.awk:7-10 | tre metodi nuovi, chi paga quale prezzo |
| S6 1.240 $ senza 3Q26 | **Accettato** | W1010:37,67-71 | basso 24,1-26,3 $/GB; 4Q26 server = ipotesi |
| S7 W1016 "resto fermo" | **Accettato** | W1016:130-133 | citato solo U1023 |
| S8 terza mano, date, W1017 | **Accettato** | W1022:25-30; URL | corretti; W1017 dichiarata |
| A1 2-8× contro Spark-SD | **In parte** | W4002:555, 671, 794; W4005:2653; W4006:303-308 | 4,6× (pubblicato) accettato; "+73%" respinto (W4002:37,606); "non è la configurazione del cliente" respinto in parte (Spark-SD = cache memoria+disco, provato con DRAM fino a 152 GB); mancanze SQL/G1 accettate |
| A2 Elasticsearch | **Accettato** | RB008:86,101 | tolto dal bersaglio |
| A3 licenza | **Accettato, con correzione** | repo; ramo `pebs` 17/7/2025 | conseguenze per il prodotto scritte; "fermo dal 2024" corretto |
| A4 JDK17 sì, G1 no | **Accettato** | repo (225/0/0 righe); RB004:114 | scritto; cosa servirebbe per G1/ZGC |
| A5 Azul | **Accettato** (a favore) | RB010:35,59 | aggiunto in (1) e (4) |
| A6 Clove/OBASE | **Accettato** | RB007:126,225; RB006 | aggiunti |
| A7 prova non a costo 0 verificato | **Accettato** | README.md:37 del repo; W4002 tabella 1 | "non verificato"; prova descritta solo su Spark |
| A8 NVMe in cloud | **Accettato** | W4012-W4015 | in cloud: 5,8% di risparmio senza NVMe, 21,5% con NVMe già presente |
| NameNode dato caldo | **Accettato** | — | segnato come non verificato |
| B1 finestra 1-3 anni | **Accettato** | W1040:149 | "data ignota" |
| B2 zswap, "un utente" | **Accettato** | W1040:106,149 | corretti |
| B3 VDI 0-8% | **Accettato** | W1042:79 | corretto |
| C motivo dello scarto | **Accettato**; ElastiCache **respinto come fatto** | T1028:18 (fonte già salvata) | scartato per (4); ElastiCache citato con T1028 |
| D | Nessuna correzione richiesta | — | — |
| E prova dello scarto | **Accettato** | RB013:263-273; T1008 del 2021 | scarto con prova NSE |
| Controllo 13 CEO Acer | **In parte** | W1004:599 è solo il titolo di un articolo collegato | citato come titolo, non come fatto |
| Controlli 26, 30, 43 | **Accettati** | W1024; W1029; T1008 | deduzione / data aggregatore / data 2021 |
| Controlli 62, 63, 65, 66, 68 | **Accettati** | W1040; W1036:80; W1037; W1017 | corretti |
| C6 "4-8 volte" | **Accettato** | calcolo del revisore 3,6-8,1 | frase tolta; nuovi numeri in sezione 2 |
| C7-C10 | **Accettati** | `W1_rapporto_ram_nvme.out`; `W1_valore_gb_v2.out` | inseriti |

**Esiti delle idee dopo la revisione:** A **candidato forte da provare** (nessuna prova lo fa cadere); B **debole**
confermato; C, D, E **scartati**, con i motivi corretti (C per difendibilità, D ed E per regola severa con prova).
**Nessuna idea scartata senza prove.**
