# W1 — Shock della RAM: chi è limitato dalla DRAM per come è fatto il suo software

Giro "OLIX da zero", 14/12/2026. Ricerca senza memo, registro o altre schede. Ruolo: prima avvocato del diavolo, poi difensore.

## Fonti

**Lette per intero (34, ID W):** W1001, W1002, W1004, W1006, W1008, W1009, W1010, W1011, W1012, W1014, W1016, W1018,
W1019, W1020, W1021, W1022, W1023, W1024, W1025, W1027, W1029, W1030, W1031, W1032, W1034, W1035, W1036, W1037, W1039,
W1040, W1042, W1043, W1044, W1047.

**Lette in parte (4):** W1045 (letta tutta la parte di contenuto, righe 1378-1566; le righe prima sono l'indice del sito
Cloudera), W1033 (tesi 2025: introduzione e parte costi), W1049 (PLDI 2026: abstract e introduzione), W1038 (scaricata, non
letta: thread Google Groups di 2.300 righe; non uso nessun fatto da lì).

**Fonti già salvate da giri precedenti, rilette per intero (permesso dalle istruzioni):** U1001, U1002, U1020, U1021,
U1023, T1032, T1034, S1014, T1006, T1008.

**Bloccate (9):** W1003 guru3d (403), W1005 tweaktown (403), W1007 techrepublic (403), W1013 e W1026 docs.hetzner listino
(404), W1015 datacenterdynamics (403), W1041 phoronix (403), W1046 businesswire/Azul (403), W1048 GitHub TeraHeap (403:
accesso GitHub non abilitato in questa sessione). Due altri tentativi 404 (FAQ Hetzner, pagina AX162) cancellati. Per ogni
fatto bloccato ho cercato un'altra fonte; dove non c'è, il fatto è in "Cosa non ho potuto verificare".

**Come ho letto:** file scaricati con `prendi.py`; letti tutti dall'inizio alla fine con un piccolo script che stampa per
intero le righe lunghe e unisce su una riga le righe corte (menu, pulsanti), così da vedere anche quelle. Nessun WebFetch.

---

## 1. Lo shock: i numeri verificati

**Cosa vendiamo e a chi (riga obbligatoria prima dei numeri):** software che fa girare applicazioni con meno DRAM, venduto
ad aziende che comprano o affittano server (non iperscalatori), pagato a percentuale dei GB/server non comprati.
I numeri qui sotto contano solo DRAM server e prezzi pagati da chi compra/affitta server. Niente numeri su telefoni o PC,
tranne dove dicono qualcosa sulla scarsità generale (segnato).

### Prezzi contrattuali DRAM per trimestre (TrendForce, previsioni fatte a inizio trimestre)

| Trimestre | Variazione prevista | Su cosa | Fonte |
|---|---|---|---|
| 2Q26 | +58-63% sul trimestre prima | DRAM convenzionale (tutte) | [fonte: U1002] |
| 3Q26 | +13-18% | DRAM server | [fonte: U1001, T1032] |
| 4Q26 | +10-15% | DRAM convenzionale; server "ancora sotto-fornita" | [fonte: W1001] |
| 1Q27 | +3-8% | DRAM convenzionale | [fonte: W1022, che cita TrendForce; il comunicato TrendForce W1019 non ha la tabella in testo] |
| 2H27 | possibile piatto | base case TrendForce | [fonte: W1019, W1008] |
| 1Q28 | calo in tutte le categorie | base case; nel caso peggiore calo già da 4Q27 | [fonte: W1019] |

- Offerta 2027: bit RDIMM solo +15-20% sull'anno, meno della crescita delle CPU server; "carenza di DRAM server già
  prevista per il 2027" [fonte: U1001].
- Chi ha contratti lunghi (LTA) è protetto: dal 3Q26 i rincari cadono soprattutto su **chi non ha LTA** [fonte: U1001].
  [deduzione] È esattamente il nostro cliente: aziende medie, hosting medi, non iperscalatori.
- Previsioni opposte sul 2027: SK hynix "il 2027 sarà l'anno peggiore della storia lato offerta, domanda sopra l'offerta
  oltre il 2030" [fonte: W1004]; IDC "lo squilibrio persiste oltre il 2027" [fonte: W1006]; TrendForce invece vede il
  picco nel 2027 e il calo dal 2028 [fonte: W1019]. Tom's Hardware ricorda che SK hynix ha interesse a dire che la carenza
  dura [fonte: W1004]. **Fonti in contraddizione: non risolvibile oggi.**

### Quanto l'HBM toglie alla DDR5

- Wafer HBM / wafer DRAM totali (primi 3 produttori): ~18% fine 2025, ~22% fine 2026, ~30% fine 2027. In bit l'HBM è solo
  8%, 9%, 13% [fonte: W1020].
- Samsung (vicepresidente Kim Taewoo): HBM "quasi 30% della capacità wafer DRAM" nel 2027, da ~20% oggi; un die HBM occupa
  l'area di ~3 GB di DDR5, quindi la DDR5 viene tolta "due-tre volte più veloce" [fonte: W1021]. Counterpoint: l'HBM
  consuma 3 volte i wafer della DRAM normale [fonte: W1012].
- **Avvocato del diavolo:** TrendForce scrive che dal 1Q26 un wafer di DDR5 RDIMM 64 GB rende **più** di un wafer HBM
  [fonte: W1020]. [deduzione] I produttori hanno un motivo economico per rimettere capacità sulla DDR5 server: questo può
  accorciare lo shock.

### Prezzi pagati (dicembre 2026 e precedenti)

- Modulo RDIMM DDR5 64 GB su Amazon USA: 2.488 $ (38,88 $/GB) e 2.799,99 $ (43,75 $/GB), 13/12/2026; minimo storico
  tracciato di quel modulo 870 $ [fonte: W1009].
- Samsung 64 GB server: "benchmark" 1.240 $ (metà 2026, Reuters via Notebookcheck); CXMT al dettaglio in Cina fino a
  ~2.800 $ [fonte: W1010].
- WWT (rivenditore): DDR5 RDIMM "circa 40 $/GB" a inizio 2026, NVMe enterprise "circa 1 $/GB", rapporto ~40:1
  [fonte: W1043] (numero di venditore).
- Counterpoint, fine 2025: DDR5 server ~1,50 $ al gigabit (= 12 $/GB) [fonte: W1012].
- Consumer, solo come segnale: Germania DDR5 ~4,9 volte l'anno prima ad agosto 2026 [fonte: T1034]; dicembre 2026 "massimo
  storico", nessuna taglia più economica di dicembre 2025 [fonte: W1011].

### Cosa dicono cloud e hosting

- **OVHcloud** (Octave Klaba, acquisti propri, giugno 2025 = 100): RAM 604, SSD 323, dischi 148 a giugno 2026; "x9 a
  settembre 2026, previsioni x12 inizio 2027"; server nuovi +40-59%, server gaming 2026 +87%; "durerà fino al 2028"
  [fonte: U1023]. Nella stessa fonte Klaba dice anche "NVMe a x7": **contraddizione interna** con l'indice SSD 323.
- **AWS**: ha alzato solo le Capacity Blocks GPU (+15% gennaio, ~+20% luglio), "il resto del listino quasi fermo"
  [fonte: U1023, W1016]. Verifica mia: r7i.xlarge è ancora a 0,2646 $/ora on-demand, istanza introdotta il 16/10/2023
  [fonte: W1024]. [deduzione] Gli iperscalatori comprano con LTA e non hanno ancora scaricato lo shock sul listino.
- **Hetzner**: aumenti dal 1/4/2026 anche sui contratti esistenti, "nessuna eccezione questa volta", causa RAM e SSD
  [fonte: W1018]; dal 15/6/2026 nuovi prezzi su ordini nuovi e ridimensionamenti, configurazioni RAM libere eliminate
  [fonte: W1014]. Stesso server AX102 (Ryzen 9 7950X3D, 128 GB DDR5 ECC, 2x1,92 TB NVMe): 104 €/mese in un listino del
  13/2/2026 [fonte: W1029] e 259 €/mese oggi [fonte: W1027] = **+149%**.
- **Leaseweb**: prezzi server e cloud su in Europa nel 2026 per RAM e NAND; le opzioni VPS economiche si restringono in
  modo "strutturale" [fonte: U1021].
- **SHI** (rivenditore): tempi di consegna DRAM oltre 40 settimane; consiglia di comprare server 2026 "con metà memoria"
  [fonte: U1020].
- Un utente Proxmox progetta un cluster minimizzando i GB totali "per via della carenza di DRAM" [fonte: S1014].

### Rapporto prezzo RAM/SSD

- U1023 confermato: da giugno 2025 a giugno 2026 RAM x6,04, SSD x3,23: la RAM è diventata **1,87 volte** più cara
  rispetto all'SSD (calcolo in `calcoli/W1_valore_gb_ram.out`).
- Livello assoluto (venditore WWT): ~40:1 per GB a inizio 2026 [fonte: W1043].
- TrendForce: nel 4Q26 gli SSD enterprise sono l'unica memoria con rincari che **accelerano** [fonte: W1001].
  [deduzione] Il vantaggio "metti su NVMe" resta grande (decine di volte), ma non cresce all'infinito.

---

## 2. Quanto vale 1 GB di RAM non comprato nel 2026 (due metodi)

Calcoli: `calcoli/W1_valore_gb_ram.py` (+ `.out`) e controllo indipendente `calcoli/W1_valore_gb_ram.awk` (+ `_awk.out`).
**Cosa si conta:** solo il prezzo del GB di DRAM. **Non** si contano elettricità, slot, licenze per socket, server in più.
Quindi è un valore **prudente**.

| Metodo | Come | Risultato |
|---|---|---|
| 1. Acquisto (on-prem) | $/GB del modulo 64 GB; Python: per GB; awk: per server da 1 TB poi diviso | **21,3-43,8 $/GB** una tantum = 0,36-0,73 $/GB-mese su 5 anni (0,59-1,22 su 3 anni) |
| 2. Affitto (cloud AWS) | Python: differenza r7i - m7i (stessa CPU, +16 GiB); awk: regressione su c7i/m7i/r7i | on-demand **2,66-2,87 $/GiB-mese** (31,9-34,5 all'anno); riservata 3 anni **1,26-1,32 $/GiB-mese** (15,1-15,9 all'anno) |
| Controllo 3 | indice OVH x6,04 applicato all'indietro | prezzo implicito giugno 2025: 3,5-7,2 $/GB |

Lettura:
- Il valore basso del metodo 1 (21,3 $/GB) è una **stima mia** del contratto 4Q26: 1.240 $ [W1010] +10-15% [W1001];
  non so se i 1.240 $ erano prezzo del 2Q o del 3Q. Il valore alto è prezzo al dettaglio verificato [W1009].
- Comprando in 1Q27: 22-47 $/GB (+3-8% [W1022]).
- Il cloud fa pagare il GB di RAM 4-8 volte più del costo ammortizzato on-prem, **e non ha ancora rincarato** [W1024].
  [deduzione] Per un cliente cloud il GB non affittato vale già 16-34 $/anno anche se AWS non alza mai i prezzi.
- **Controllo 3 non torna bene**: se a fine 2025 il GB server costava ~12 $ [W1012], un x6 da giugno 2025 a giugno 2026
  porterebbe a prezzi più alti di quelli che vedo a dicembre. Possibili motivi (non verificati): OVH compra a prezzi diversi,
  o l'indice misura un mix. Lo segnalo come **fonti in contraddizione**; non cambia l'ordine di grandezza (decine di $/GB).

---

## 3. Chi è limitato dalla RAM per come è costruito il software (mappa)

| Software | Perché è legato alla DRAM | Prova |
|---|---|---|
| JVM con heap grandi (Spark, Elasticsearch, Giraph, servizi Java) | Il garbage collector visita tutto l'heap: se una parte va in swap, una GC può durare "minuti invece di millisecondi". Elastic dice di spegnere lo swap. | [W1031] |
| idem | Heap mappato su disco con mmap: "l'overhead di GC cresce drasticamente"; TMO (swap trasparente di Meta) "non evita le scansioni GC lente sul dispositivo". GC + serializzazione fino all'87% del tempo in Spark/Giraph. | [W1030] |
| HDFS NameNode | Tiene **tutto** lo spazio dei nomi in RAM; ~150 byte per oggetto; regola 1 GB di heap per milione di blocchi. | [W1045, W1044] |
| Redis / cache | Tutto in RAM per scelta; il "Virtual Memory" di Redis fu deprecato in 2.4 e tolto in 2.6. | [W1034] |
| Macchine virtuali | Memoria allocata molto sopra quella attiva ("spesso 40-60%" secondo WWT, numero di venditore). | [W1043] |
| Kubernetes | Uso medio memoria 20% (2025), overprovisioning memoria 79% (dato CAST AI, venditore). | [W1047] |
| SAP HANA | Licenza Enterprise Edition **a GB di memoria**, blocchi da 64 GB, non scontabile: ~1,5 M$ ≈ 1.500-1.600 GB. | [T1008] |

Non ho studiato in questo giro: CI, browser headless, ambienti di sviluppo, simulazione, bioinformatica, server di
videogiochi (solo il segnale OVH "+87% server gaming" [U1023]). Il VDI compare solo nei test VMware (300 → 600 sessioni con
tiering) [W1042].

---

## 4. Le idee

### Idea A — JVM a due heap: heap caldo in DRAM, heap freddo su NVMe con il GC che non lo visita

**Cosa vendiamo e a chi:** una JVM (OpenJDK modificata, compatibile) che sposta gli oggetti a lunga vita su un secondo heap
in NVMe senza farli visitare dal GC, venduta a chi gestisce flotte di app Java con heap grandi (Spark, Elasticsearch/
OpenSearch, servizi Java, ecc.) su server propri, hosting o cloud.

**Le 5 caratteristiche OLIX**
1. Collo di bottiglia: **sì**. DRAM server rincarata e scarsa fino almeno al 2027 (sezione 1); clienti senza LTA i più
   colpiti [U1001].
2. Architettura alternativa: **sì**. Non è tuning del GC: è un secondo heap con regioni, tabella di carte apposta e GC
   "recintato" che non entra nell'heap su NVMe [W1030].
3. Vantaggio strutturale: **in parte, con prove di laboratorio**. A pari prestazioni, da 2 a 8 volte meno DRAM in Spark e
   1,2 volte in Giraph; con la stessa DRAM fino a +73% (Spark) e +28% (Giraph) [W1030]. Sono numeri di un paper
   accademico, non di un cliente.
4. Mercato grande: **in parte**. Prova di domanda: Elastic, Spark, Hadoop sono ovunque; Azul (sondaggio 2026) dice che il
   74% delle organizzazioni ha più del 20% di capacità cloud inutilizzata (dato visto solo nei risultati di ricerca: la
   pagina BusinessWire era bloccata, W1046). **Quanti GB di RAM sono heap Java grandi: non verificato.**
5. Nuova economia: **in parte**. Server con meno GB per core: la tesi FORTH 2025 mostra che aumentare la RAM per core non
   basta e che spostare l'heap su NVMe alza l'uso della CPU e può ridurre il costo cloud "fino al 50%" [W1033, letta in
   parte].

**Regola severa — perché la configurazione esistente non basta**
- Swap/zswap sotto la JVM: il GC tocca tutto l'heap; con lo swap le GC durano minuti; Elastic consiglia di spegnere lo swap
  del tutto [W1031].
- Heap intero o generazione vecchia su storage con mmap (si può già fare): "overhead di collezione drasticamente più alto"
  [W1030].
- Swap trasparente fatto bene (TMO): "non può evitare le scansioni GC lente sul dispositivo" [W1030].
- Off-heap di Spark / out-of-core di Giraph (configurazioni esistenti): costo di serializzazione e GC alto; G1 riduce la GC
  ma lascia fino al 44% di serializzazione [W1030].
- Compact Object Headers (JDK 24/25, flag della JVM): -22% di heap in SPECjbb2015 [W1032]. **Questo è il "risparmio del
  10-20%"**: utile, ma non toglie la dipendenza.
- **Avvocato del diavolo:** TeraHeap richiede "suggerimenti" nel framework (Spark e Giraph sono stati modificati); senza
  suggerimenti funziona peggio (in Giraph il suggerimento migliora le prestazioni del 29-55%) [W1030]. Per un'app Java qualsiasi non è automatico.
  Spostare oggetti che cambiano spesso su NVMe costa molto [W1030]. Il GC usato è Parallel Scavenge su JDK 8 (supporto
  JDK 17 dichiarato nelle slide, non verificato) [W1030]; la maggioranza oggi usa G1/ZGC su JDK 21+.

**(1) Chi lo vende già:** nessun prodotto commerciale trovato. Esistono: TeraHeap (FORTH + Red Hat + ANU, ASPLOS 2023,
codice OpenJDK pubblico; repository non letto perché GitHub bloccato) [W1030]; Panthera (NVM, superato da TeraHeap del 7-69%)
[W1030]; FlexHeap (PLDI 2026, stessi autori: divide la DRAM tra heap e page cache in G1, +30% Elasticsearch, +33% Spark)
[W1049, letta in parte]. Il gruppo di ricerca sta lavorando sullo stesso problema: **è una prova di domanda e un rischio**
(potrebbero farlo loro o Red Hat).
**(2) I clienti se lo fanno in casa?** Solo a livello di framework (off-heap Spark, out-of-core Giraph) con i limiti sopra
[W1030]. Una JVM modificata in casa: non ho trovato esempi fuori dalla ricerca.
**(3) Chi paga e quanto:** il responsabile infrastruttura/piattaforma dati. Cliente tipo (ipotesi): 20 nodi x 512 GB per
JVM grandi. Con -17% (Giraph) fino a -50% (Spark) di DRAM: 1.707-5.120 GB non comprati = **35-208 mila $ una tantum** (netto
NVMe) oppure **27-177 mila $/anno** in cloud; al 30%: 10-62 mila $ (on-prem) o 8-53 mila $/anno (cloud)
(`calcoli/W1_risparmio_idee.py` e `.awk`, rifatto per nodo). **Misura per farsi pagare:** GB di RAM per nodo e numero di
nodi prima/dopo a parità di tempo di job (o latenza p99), letti dalle fatture o dall'inventario.
**Nota sul NameNode (dato, non giudizio):** con la regola Cloudera, 4,8 PB su 200 host richiedono 12-36 GB di heap
[W1045]; due NameNode (attivo + standby) = **0,5-3,2 mila $ di RAM** ai prezzi 2026 (`W1_risparmio_idee.out`). Il valore
in $ del NameNode da solo è piccolo; diventa grande solo con namespace di centinaia di milioni di blocchi (quanti cluster
così esistono: **non verificato**). I GB "grossi" sono negli executor Spark e nei nodi Elasticsearch.
**(4) Difendibile contro "lo rifaccio con Claude e open source"?** In parte. Il codice TeraHeap esiste (licenza non
verificata). Ma portarlo su G1/ZGC e JDK 21/25, toccare barriere di scrittura di interprete, C1 e C2 [W1030], certificarlo
(TCK) e tenerlo aggiornato a ogni rilascio JDK è lavoro continuo che un cliente non vuole fare. Il rischio vero è che lo
faccia Red Hat/OpenJDK gratis.

**Prova che decide:** su Spark (PageRank, regressione logistica di SparkBench) e su Elasticsearch: (a) G1 con DRAM X;
(b) G1 con DRAM X/2 + swap o zswap su SSD; (c) build TeraHeap con DRAM X/2. Misurare tempo totale, tempo GC, I/O su SSD.
Regge se (c) sta entro ~10% di (a) e (b) no. **Costo 0; si fa sulla macchina Linux 4 CPU / 16 GB senza KVM** (limiti di
memoria con cgroup, come nel paper [W1030]), con dataset piccoli (es. 8-20 GB). Non l'ho fatta.

**Esito: candidato forte** (con due rischi chiari: serve un modo per scegliere gli oggetti senza modificare il framework, e
la concorrenza gratuita di ricerca/Red Hat).

### Idea B — Tiering della memoria DRAM → NVMe per cluster KVM/Proxmox/OpenStack (come VMware VCF 9)

**Cosa vendiamo e a chi:** un servizio per host KVM/Proxmox che tiene in DRAM solo le pagine calde delle VM e mette le
fredde su NVMe, coordinato con la migrazione live, venduto a hosting provider medi e aziende che lasciano VMware.

**Le 5 caratteristiche OLIX**
1. Collo di bottiglia: **sì** (sezione 1; Hetzner AX102 +149% [W1029, W1027]).
2. Architettura alternativa: **in parte**. È uno strato sotto le VM; VMware lo ha già come funzione [W1042].
3. Vantaggio strutturale: **in parte**. VMware dichiara 2 volte più VM per host con perdita sotto il 5% (5-10% per SQL e
   MySQL), rapporto 1:1 DRAM:NVMe, "fino al 40% di TCO in meno" [W1042] (numeri del venditore).
4. Mercato grande: **in parte**. Molti host KVM/Proxmox esistono; numero di clienti paganti **non verificato**. WWT stima
   39.000 $ di memoria risparmiati per host da 2 TB [W1043] (venditore).
5. Nuova economia: **in parte**: host con metà DRAM per la stessa densità.

**Regola severa — perché la configurazione esistente non basta**
- A favore: lo swap su NVMe "non va confuso" con il tiering; durante la migrazione live il QEMU rilegge le pagine finite su
  NVMe, le riporta in DRAM e genera molto I/O; manca il coordinamento tra kernel e QEMU [W1040]. VMware: lo swap è
  "l'ultima risorsa" e sceglie pagine a caso, il tiering classifica per recenza e frequenza [W1039].
- **Avvocato del diavolo:** l'argomento "swap sceglie a caso" vale per lo swap di ESXi; Linux ha già LRU multi-generazione,
  controllo per cgroup e zswap [W1040]. Un utente scrive che lo swap su NVMe "funziona bene" [W1040]. Quindi buona parte del
  guadagno su un host Linux **si ottiene già con configurazione**: resta scoperta soprattutto la parte migrazione/gestione.
- Red Hat (Peter Xu, KVM Forum 2026) lavora al tiering in QEMU con mincore() e MADV_PAGEOUT; Proxmox ne beneficerebbe;
  nessuna data di rilascio [W1040]. [deduzione] La finestra per un prodotto a pagamento è di 1-3 anni.

**(1) Chi lo vende già:** VMware VCF 9 / 9.1 (incluso nella licenza VCF) [W1042, W1039]. Per KVM: nessun prodotto trovato in
questo giro. **(2) In casa?** Sì, in forma grezza: swap/zswap su NVMe/Optane [W1040]. **(3) Chi paga:** 10 host da 1 TB,
25-50% della DRAM sostituita da NVMe: 52-208 mila $ una tantum netti, al 30% 16-62 mila $ (`W1_risparmio_idee.*`).
Solo on-prem/hosting (in cloud non si controlla l'hypervisor). Misura: DRAM installata per host e host comprati a parità
di VM e di latenza p99. **(4) Difendibile?** Poco: l'upstream QEMU/kernel lo darà gratis.

**Prova che decide:** quanto della promessa VMware si ottiene con sola configurazione Linux (zswap + MGLRU +
memory.reclaim) su un carico che simula una VM grande, e quanto I/O genera una lettura completa della memoria (simula la
migrazione). Senza KVM non si possono avviare VM vere: si simula con processi in cgroup. Costo 0, risultato solo indicativo.

**Esito: candidato debole** (la regola severa è in parte violata e l'open source sta arrivando).

### Idea C — Cache compatibile Redis su SSD

**Cosa vendiamo e a chi:** un server compatibile Redis che tiene in RAM solo chiavi e valori caldi, il resto su NVMe, a chi
paga cluster Redis/Valkey grandi.

- 5 caratteristiche: collo di bottiglia **sì**; architettura alternativa **sì** (solo valori su SSD, chiavi in RAM);
  vantaggio **sì** (Meesho: 300 GB di dati con 45 GB di RAM, ~70% di costo in meno, numero del venditore) [W1036]; mercato
  **sì**; nuova economia **in parte**.
- Regola severa: la configurazione di Redis non basta (il VM di Redis è stato tolto) [W1034]; ma **i prodotti esistono già**.
- **(1) Chi lo vende già:** Dragonfly SSD tiering (GA, io_uring, "decine di team in produzione") [W1036]; AWS MemoryDB ed
  ElastiCache data tiering (r6gd, +450 µs per letture da SSD, ideale se si usa regolarmente fino al 20% dei dati) [W1037];
  Apache Kvrocks, gratis, su RocksDB, "per ridurre il costo della memoria" [W1035]; Redis Flex (visto solo nei risultati di
  ricerca, non letto). **(2) In casa:** sì, con Kvrocks. **(3) Quanto:** caso Meesho = 255 GB non in RAM = 5-10 mila $ una
  tantum o 4-9 mila $/anno; al 30% 1,2-3 mila $ (`W1_risparmio_idee.out`). **(4) Difendibile:** no.
- **Esito: scartato** — mercato già coperto da prodotti gratuiti o inclusi, e poco valore per cliente.

### Idea D — Rightsizing della memoria in Kubernetes

- Uso medio della memoria 20%, overprovisioning 79% [W1047]: lo spreco è enorme.
- **Regola severa: violata.** Il rimedio sono le `requests`/`limits` giuste: è configurazione di Kubernetes. CAST AI lo vende
  già come automazione [W1047].
- **Esito: scartato** per la regola severa (non per mancanza di domanda).

### Idea E — Meno GB in SAP HANA

- Il GB di HANA Enterprise Edition vale ~940-1.000 $ di licenza + 22%/anno di supporto (206-220 $/GB-anno) [T1008, T1006]:
  è il GB più caro trovato, 20-40 volte la DRAM.
- Ma solo SAP può cambiare l'architettura di HANA; i rimedi esterni sono archiviazione e tiering dei dati. Esistono già
  strumenti SAP e di terzi (non verificati in questo giro).
- **Esito: scartato** per noi (dipendenza da SAP, mercato coperto). Utile come prova che "GB di memoria" è già una metrica
  su cui le aziende pagano.

---

## 5. Difensore: perché A può reggere anche se lo shock finisce

- Anche con prezzi DRAM tornati indietro, il rapporto RAM/NVMe resta di decine di volte [W1043] e in cloud il GB costa
  16-34 $/anno senza alcun rincaro [W1024, calcolo].
- TrendForce prevede il calo dal 2028, non un ritorno ai prezzi 2025 [W1019]; SK hynix vede tensione fino al 2030 [W1004].
- Lo stesso gruppo di ricerca continua (2023 → 2025 → 2026) [W1030, W1033, W1049]: il problema è riconosciuto e non risolto
  da OpenJDK.

## 6. Cosa non ho potuto verificare

- Prezzo **contrattuale** esatto della DDR5 RDIMM server a dicembre 2026 (TrendForce è a pagamento). Il 21,3 $/GB è una
  stima mia; il dato 1Q27 (+3-8%) viene da copertura secondaria [W1022].
- Contraddizione OVH: indice RAM x6 contro prezzi assoluti di altre fonti; "NVMe x7" contro indice SSD 323 [U1023].
- Previsioni 2027-2030 in contraddizione (SK hynix/IDC contro TrendForce): nessuno può verificarle oggi.
- Listini Hetzner ufficiali (pagina 404): ho solo il confronto AX102 104 € → 259 €, con il primo prezzo da un aggregatore.
- Quanti GB di RAM nel mondo sono heap Java grandi; quante aziende hanno NameNode con centinaia di milioni di blocchi.
- Sondaggio Azul 2026 (pagina bloccata): il 74% è visto solo nei risultati di ricerca.
- Licenza del codice TeraHeap e supporto reale a JDK 17/G1 (GitHub bloccato).
- Prestazioni di TeraHeap fuori da Spark/Giraph (es. Elasticsearch, servizi Java generici): **non misurate da nessuno che io
  abbia letto**.
- Numeri VMware (2x densità, -40% TCO), WWT (40:1, 39.000 $/host), Dragonfly/Meesho (-70%), CAST AI (20%): tutti numeri di
  venditori.
- Se un cliente paga davvero a percentuale per una JVM modificata: non verificabile senza parlarci.
- Temi non studiati: CI, browser headless, ambienti di sviluppo, simulazione, bioinformatica, server di gioco.
