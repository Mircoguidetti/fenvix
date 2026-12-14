# Y2 - RAM ferma delle VM e latenza NVMe: due incognite di S3 sostituite con dati pubblici

Data: 14/12/2026. Ricercatore Y2. Idea: tiering/pool della memoria delle VM per provider VPS (schede `S3-*.md`).

**Fonti (21 file in `fonti/`: 18 letti da me + 3 ripresi da S3 senza rileggerli):** Y2001 (schema Azure V2), Y2003 (schema Alibaba 2018), Y2004 (documento Alibaba
2018), Y2005 (schema Azure V1), Y2006 (schema Google 2011), Y2008 (Reiss et al., analisi traccia Google, SoCC 2012),
Y2009 (Micron 7500, product brief: testo quasi tutto in immagini), Y2010 (Micron 7500/7450, tech brief), Y2011
(Samsung PM9A3, datasheet), Y2012 (PM9A3 whitepaper: grafici per coda, valori solo in immagine), Y2013 (Kioxia CD8P,
comunicato), Y2014 (StorageReview PM9A3), Y2015 (Micron 7500, datasheet), Y2016 (pagina Micron CPG 7500: nessun dato),
Y2018 (linuxblog.io, fio a coda 1 su 3 VPS), Y2020 (Hetzner AX162), Y2021 (Cloud Mercato, Hetzner CCX12), Y2022
(Hetzner Volumes). Riprese da S3 senza rileggerle: R3007 (Micron 7450), S5004 (Kioxia CM6/CD6), S5005 (StorageReview
Gen5).
**Bloccate o inutili:** Y2002 (archivio GWA TU Delft, Bitbrains: DNS non risolto; anche `atlarge-research.com`:
connessione chiusa dal proxy, 3 tentativi), Y2007 (rapporto tecnico Bitbrains TU Delft: HTTP 403), Y2017 (Raff vs
Hetzner: 404), Y2019 (VPSBenchmarks: pagina di controllo anti-bot).
**Dati scaricati** (fuori dal repo, in `/tmp/claude-0/s/445034045660/scratchpad/y2-dati/`, circa 0,9 GB scaricati):
Google 2011 (2 parti di task_usage, 3 di task_events, machine_events), Alibaba 2018 (container_meta intero, primi
500 MB di container_usage e primi 300 MB di machine_usage, cioè una parte), copia GIFT-Eval di Bitbrains Rnd (121 MB,
cancellata: vedi sotto). Comandi esatti nella testa di `calcoli/Y2_ram_ferma.py`. Dopo il calcolo ho cancellato i CSV Alibaba decompressi
(3,4 GB) per stare sotto i 2 GB: per rilanciare `Y2_ram_ferma.*` vanno riscaricati e decompressi con quei comandi.

---

## 1. RAM allocata ma non usata, dalle tracce pubbliche

### 1.1 Quali dataset hanno la memoria USATA per VM

| Dataset | Unità | Memoria usata? | Esito |
|---|---|---|---|
| Azure Public Dataset V1 (2017) e V2 (2019) | VM | **No**: solo CPU ogni 5 minuti; la memoria è solo la taglia (V1 "VM memory (GBs)", V2 una fascia) [Y2005; Y2001] | non utilizzabile |
| Bitbrains GWA-T-12 (fastStorage 1.250 VM, Rnd 500 VM) | VM | Sì, nell'originale: "Memory capacity provisioned [KB]" e "Memory usage [KB]" (colonne citate da un progetto di terzi, non dalla fonte originale: non verificato sulla fonte) | **bloccato**: sito GWA non raggiungibile da qui (Y2002). La copia su Hugging Face (GIFT-Eval, Salesforce) ha la memoria usata in KB ma **non la memoria assegnata** (2 serie CPU + 5 covariate: memoria usata, disco r/w, rete in/out; ho controllato i valori): la quota non si può calcolare. Cancellata |
| Materna GWA-T-13 | VM | probabilmente sì (non verificato) | bloccato (stesso sito GWA) |
| Alibaba cluster-trace-v2018 | contenitori (servizi online) e server | Sì: `mem_util_percent` per contenitore e per server, `mem_size` normalizzato per contenitore [Y2003] | **usato** (una parte) |
| Google cluster 2011 | task Borg (contenitori Linux) e server | Sì: "canonical memory usage", "assigned memory usage", page cache, request di memoria, capacità del server [Y2006] | **usato** (2,8 ore) |
| Google cluster 2019 | task Borg | sì, ma solo in BigQuery: serve un progetto con fatturazione | non scaricato (regola: niente registrazioni) |
| Huawei Cloud | VM | No per quanto trovato: dataset di piazzamento (richieste di creazione/cancellazione) e funzioni serverless | non utilizzabile (solo dal motore di ricerca, pagine non lette) |

**Nessun dataset pubblico raggiungibile da qui ha VM vere con memoria usata e assegnata.** Le misure sotto sono su
contenitori (Alibaba, Google), non VM: lo scrivo ogni volta.

### 1.2 Risultati (programma `calcoli/Y2_ram_ferma.py`, secondo modo `Y2_ram_ferma.awk`)

Cosa si conta: per ogni contenitore, quota della memoria **assegnata** che il carico **non usa**, mediata nel tempo;
poi la stessa quota sull'intero parco (pesata con la memoria assegnata) e la memoria libera per server.

| Misura | Google 2011 (Python / awk) | Alibaba 2018 (Python / awk) |
|---|---|---|
| Unità contate | 197.029 task con request, finestra 2,83 ore | 67.436 contenitori online (parte del file) |
| Per contenitore, non usata: media | 64,0% / (-0,7%, vedi nota) | 19,7% / 19,7% |
| mediana | 71,3% / 72,1% | 8,1% / 8,1% |
| p10 - p90 | 18,3-96,5% / 8,7-96,7% | 0,9-57,9% / 0,9-57,9% |
| p25 - p75 (solo Python) | 44,2-92,2% | 1,9-31,0% |
| **Parco, pesato con la memoria assegnata** | **49,3% / 44,0%** | **22,9% / 22,9%** |
| Parco, senza page cache non mappata (solo Python) | 55,0% | non nel dataset |
| Server: memoria libera, mediana (p10-p90) | 51,3% (30,4-77,2%) / uguale | 9,3% (8,2-12,5%) / uguale (vedi nota su Memtrade) |
| Server: parco | 53,8% della capacità / uguale | media 11,9% |

Note di lettura:
- **Google, perché i due metodi differiscono:** il Python usa l'**ultima** request del task, l'awk la **prima**. Il 15%
  dei task (37.275 su 243.512) cambia request nella traccia e 6.168 partono con una request meno di 1/10 di quella
  finale: con la prima request l'uso sembra molto sopra la request e la media dell'awk crolla (-0,7%). Mediana e
  percentili alti coincidono entro 1 punto; il parco va da 44,0% a 49,3%. La lettura giusta è l'ultima (Python); la
  differenza mostra quanto pesa la scelta. Controllo con la fonte: Reiss et al. scrivono che la differenza tra memoria
  usata e allocata è "about 50% of the memory allocation" e che l'uso di memoria del cluster "does not exceed about
  50% of the capacity" [Y2008]: i miei 49,3% e 53,8% tornano.
- **Alibaba:** i due metodi danno gli stessi numeri (prima o ultima `mem_size` non cambia nulla). Ipotesi non verificata
  nella documentazione: che `mem_util_percent` del contenitore sia in percentuale della sua `mem_size` (lo schema non
  lo dice [Y2003]). Sono contenitori Java di servizi online, già compattati insieme a lavori batch: il server ha solo il
  9% di memoria libera (mediana).
- **Alibaba, 9,3% libero contro "almeno 30%" di Memtrade (nota, revisione Y giro 1, M6):** Memtrade, sulla stessa
  traccia 2018 [S3002 r.1041], scrive "at least 30% of the total memory capacity always remains unused" [S3002
  r.199-201], su 36 ore [S3002 r.196-198]. Io ho letto solo l'inizio di `machine_usage` (primi 300 MB) e uso
  `mem_util_percent` del server, che lo schema non definisce [Y2003]. Le cause possibili (finestra di tempo diversa,
  definizione diversa di "usata", page cache dentro o fuori) **non le ho verificate**: servirebbe riscaricare il file
  intero. S3 r.70 usa il numero di Memtrade: lo segnalo, non modifico S3.
- **"Non usata" non vuol dire "fredda".** Nella traccia Google l'uso misurato **include la page cache** del kernel
  [Y2008]; per Alibaba non si sa (Y2003 e Y2004 non nominano la cache; corretto dopo la revisione, M4). Nessuna
  traccia dà gli accessi alle pagine. Quindi: (a) la quota "usata ma poco cambiata" **non si può
  stimare** da questi dati; l'unica cosa vicina è la page cache non mappata di Google (porta la quota da 49% a 55%);
  (b) Reiss et al. aggiungono che l'uso di memoria dei task lunghi "changes very little" nel tempo [Y2008]: stabile non
  vuol dire freddo, ma è coerente con molta memoria toccata una volta e poi ferma [deduzione].
- **Per una VM KVM vale con un'avvertenza [deduzione]:** la RAM che l'ospite non ha mai toccato non occupa RAM
  dell'host; ma un Linux ospite riempie la RAM libera di page cache, che per l'host diventa "usata". Quindi una quota
  "non usata dall'applicazione" è un limite basso di ciò che l'host vede occupato e freddo, e il tiering può spostare
  anche pagine usate ma fredde: **come limite alto del tiering il "non usato" è prudente, non sicuro**.

---

## 2. Latenza di lettura casuale 4 KiB a coda 1 dei dischi NVMe

| Disco / ambiente | Valore | Condizioni | Fonte |
|---|---|---|---|
| Micron 7450 (Gen4, datacenter) | 80 µs lettura | mediana, 4 KB, coda 1, FIO | [R3007 r.169, r.222] (già in S3) |
| Micron 7500 (Gen4, datacenter) | **non trovato** sulle pagine lette | datasheet: solo IOPS a coda 128/256 e "sub-1ms" al 99,9999% fino a coda 128 [Y2015]; tech brief: 0,24 ms in RocksDB, non coda 1 [Y2010] | un distributore riporta 70 µs "typical" (solo dal motore di ricerca, pagina non letta: non verificato) |
| Samsung PM9A3 (Gen4) | **non trovato** in numeri | datasheet: IOPS a coda 32 [Y2011]; whitepaper: grafici per coda 1-256 solo in immagine [Y2012]; StorageReview: 562 µs a 905.366 IOPS (carico pieno, non coda 1) [Y2014] | - |
| Kioxia CD8P (Gen5) | **non trovato** a coda 1 | 99,999° percentile < 250 µs a **coda 32** [Y2013] | - |
| Kioxia CM6/CD6 | 90 µs | coda 1, blocco e tipo di media non indicati | [S5004] (già in S3) |
| NVMe Gen5 2026 | "60-90 µs" i più comuni, CD9P-R circa 30 µs | coda 1, 4K | [S5005] (già in S3) |
| **VPS, 3 provider anonimi, "NVMe"** (fio, libaio, direct, 4K, coda 1, 1 job, 70% letture) | **lettura media 119 / 89 / 38 µs; p99,9: 268 / 157 / 561 µs** | file da 2 GiB nel file system della VM; con 50% letture la media del terzo sale a 88 µs | [Y2018]; l'autore vende hosting (conflitto di interesse) |
| Hetzner Cloud, disco "local" e Volume da 100 GB (CCX12) | solo IOPS per numero di thread, coda per thread non indicata: **non convertibile in latenza a coda 1** | | [Y2021] |
| Hetzner Volumes (disco di rete) | limiti 5.000 IOPS sostenuti / 7.500 a raffica, 200-300 MB/s; ogni blocco su 3 server | nessuna latenza dichiarata | [Y2022] |
| Hetzner server dedicati (AX162) | "Gen4 NVMe SSD Datacenter Edition", **modello non dichiarato** | | [Y2020] |

**Dedicati con NVMe locale vs VPS:**
- Server dedicato con NVMe locale (il caso del provider che usa il candidato 1 sui suoi host): la D giusta è quella
  della scheda tecnica a coda 1, **80-90 µs per i Gen4 comuni** (Micron 7450, Kioxia CD6), 30 µs per i Gen5 migliori.
  Quale modello monti Hetzner non è pubblico (solo "Datacenter Edition").
- VPS: il disco che vede il cliente può essere locale o di rete (Hetzner Cloud offre tutti e due; i Volumes sono di
  rete, con 3 copie [Y2022]). Nei 3 VPS misurati la lettura a coda 1 sta tra 38 e 120 µs di media, ma la coda (p99,9)
  arriva a 157-561 µs [Y2018]. Per il candidato 1 conta il disco **dell'host**, non quello del VPS: il dato del VPS è
  solo un limite alto (aggiunge virtualizzazione ed eventuale rete) [deduzione].
- Conclusione per M3 di S3: la D "da scheda tecnica" (60-90 µs) è confermata **in media da due VPS su tre (89-119
  µs)**. Il terzo (38 µs di media, ma 0,56 ms al p99,9) sta sotto la latenza tipica di un NVMe Gen4 e probabilmente
  risponde la cache dell'host [deduzione, non verificata: un Gen5 veloce arriva a ~30 µs, S5005]; lo tolgo dalla
  conferma (revisione, M5). La coda lunga non c'è nelle schede tecniche e va misurata sull'host del cliente.

---

## 3. Valore del candidato 1 (100 server) col modello di prezzo unico

(Riscritta dopo la revisione Y giro 1, rilievi C1, A1, M7. La versione precedente usava il 25% del **listino** annuo
CX23, cioè 4,49 €/GB/anno, più caro di MEXT caso B: era un modello diverso da Y3. I numeri vecchi, 9.700-61.500
€/anno, sono superati.)

**Cosa vendiamo e a chi:** livelli DRAM + NVMe (candidato 1) a un provider VPS KVM che paga i server. **Cosa si conta:**
solo la RAM che il provider non deve più comprare, su 100 server, con 90 server limitati dalla RAM (ipotesi di S3).

**Modello di prezzo unico (uguale in Y1, Y2, Y3):** risparmio verificato all'anno = GB liberati × prezzo d'acquisto
contrattuale della RAM (24,1-26,3 $/GB a dicembre 2026, vedi Y3) / 5 anni; a noi il 25%, dopo un pilot a prezzo fisso.
Fa **1,20-1,32 $ per GB liberato per anno**. Tutto in dollari: nessun cambio euro/dollaro da indovinare.
Formula dei GB liberati (S3/RG): GB = 0,9 × 100 × R × K/(1−K), con R = RAM per server.

- **K, scenari (non limiti):** quote spostate dagli iperscalatori (RG): Google 4,8-6,4%, Meta 7-19% (applicazioni) e
  20% (con i sidecar); 22,9% è la quota di RAM assegnata e non usata di Alibaba (punto 1), usata come **scenario
  alto**, non come limite fisico: su KVM la RAM mai toccata dall'ospite si recupera già con overcommit, ballooning e
  KSM, e quello che conta è la RAM **usata ma fredda**, che queste tracce non misurano (rilievo M7, accettato).
- **R = 256-768 GB per server** (nessuna fonte dà il valore tipico; vedi Y3 sezione 2).

**Risultato (programma `calcoli/Y_modello_unico.py`, sezione 3; secondo modo `Y_modello_unico.awk`, bisezione server
per server; uscite uguali):**

| K | R = 256 GB | R = 512 GB | R = 768 GB |
|---|---|---|---|
| Google 4,8% | 1.399-1.527 $/anno | 2.798-3.054 | 4.197-4.581 |
| Meta app. 7% | 2.088-2.280 | 4.176-4.560 | 6.265-6.839 |
| Meta app. 19% | 6.508-7.105 | 13.016-14.209 | 19.523-21.314 |
| Alibaba non usata 22,9% (scenario alto) | 8.240-8.996 | 16.481-17.992 | 24.721-26.988 |

**TETTO (tiering intero), 100 server: circa 1.400-27.000 $/anno; con 512 GB per server 2.800-18.000 $/anno.**

**Attenzione: questo è il valore del tiering intero, non il nostro.** Le quote Google (zswap) e Meta (TMO = Senpai +
zswap/SSD) sono ottenute con strumenti che Y1 classifica come configurazione gratuita. **Il nostro valore è solo il
guadagno IN PIÙ rispetto a zswap/DAMON/Senpai gratuiti** (a parità di rallentamento), cioè la parte di K che la
configurazione da sola non raggiunge, più l'eventuale livello "RAM di altri host". Il modello di prezzo unico conta
proprio solo quella parte. Valore a noi = tetto × (ΔK / K), con
**Δ rispetto alla configurazione gratuita: vedi lab/pool-misura/README.md** (misura in corso, non ancora disponibile).

Lettura: anche nello scenario più basso (Google 4,8%, 256 GB) il tiering intero vale circa 1.400 $/anno per 100 server.
Non è un motivo per chiudere il candidato 1: per sapere quanto è nostro serve il Δ misurato (lab/pool-misura) e la RAM
davvero fredda del provider (pilot).

## Cosa non ho potuto verificare

- Una traccia pubblica di **VM vere** con memoria usata e assegnata: Bitbrains e Materna bloccati da qui (sito GWA),
  la copia GIFT-Eval senza memoria assegnata, Azure senza memoria usata. Tutti i numeri del punto 1 sono di contenitori.
- Quanta memoria è "usata ma fredda": nessuna traccia scaricata ha accessi per pagina.
- Che `mem_util_percent` di Alibaba sia relativo a `mem_size` (la documentazione non lo dice).
- Rappresentatività delle parti scaricate: Google 2,83 ore su 29 giorni; Alibaba la parte iniziale del file (67.436
  contenitori, tempo non completo per ciascuno).
- La latenza a coda 1 di Micron 7500, Samsung PM9A3 e Kioxia CD8/CD8P: non trovata in numeri nelle pagine lette.
- Quali dischi montano Hetzner, OVH, Scaleway: non dichiarato (OVH e Scaleway non cercati per mancanza di tempo).
- Nomi dei 3 VPS di Y2018 (anonimi) e se il loro disco fosse locale o di rete.
- Il 90% di server limitati dalla RAM è un'ipotesi presa da S3, non riletta qui (il prezzo CX23 non è più usato).
- Il guadagno in più rispetto alla configurazione gratuita (Δ): vedi lab/pool-misura/README.md.
