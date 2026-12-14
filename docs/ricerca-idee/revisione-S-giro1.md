# Revisione esterna dei temi S1, S2, S3 (pool di memoria tra server) - giro 1

Data: 14/12/2026. Revisore esterno. Non ho scritto le schede. Non ho modificato le schede, non ho fatto commit.

## 0. Cosa ho fatto

- **Controlli sulle fonti: 74.** Ogni controllo = una frase o un numero delle schede confrontato con il file della
  fonte (file e riga citati sotto). 58 confermati, 16 con problemi (elencati nei rilievi).
- **Calcoli rilanciati (4 programmi):**
  - `python3 -I calcoli/S2_costo_gb_mese.py` e `awk -f calcoli/S2_costo_gb_mese.awk < /dev/null`: danno gli stessi
    numeri tra loro e con la tabella di S2 (0,0354 / 0,0212 / 0,3557 / 0,1778 / 0,0889 / 1,8719 / 2,995; pareggio
    644 e 1.073 GB; 2,5x e 4,2x; 14,7x e 8,8x). **Coincidono.**
  - `python3 -I calcoli/S3_pool_vs_tiering.py`: uscita identica a `S3_pool_vs_tiering.out` (diff vuoto).
    `awk -f calcoli/S3_pool_vs_tiering.awk`: uscita identica a `S3_pool_vs_tiering_awk.out`. Ho confrontato riga per
    riga le 48 combinazioni con uno script mio: 48 su 48 uguali (scarto <= 1 GB). Gli intervalli della scheda
    (+1,7%..+30%; 6.670..45.083 EUR/anno; a noi 1.668..11.271) **coincidono** con l'uscita.
- **Ricerca di cose mancanti:** 6 ricerche web; scaricate 7 pagine nuove con `prendi.py` (R1001-R1007).
  R1002/R1003 (kove.com) e R1004 (memverge, che rimanda a memverge.ai) e R1007 (patents.google.com, 503)
  **bloccate di nuovo**: i file contengono solo l'errore.
- Conto mio di verifica (trasferimento di 2 MiB), fatto in due modi (python e awk), riportato nel rilievo S1-5.

Legenda severità: **critico** = ribalta un verdetto; **alto** = un pilastro del verdetto è sbagliato o non provato;
**medio** = errore o omissione che cambia il peso di un argomento; **basso** = imprecisione che non cambia nulla.

---

## 1. Rilievi su S3 (valore)

### S3-1 (ALTO) Pond citato per il contrario di quello che dice
- **Scheda:** `S3-pool-memoria-valore.md` r.56-57: "Pond stesso dice che l'oversubscription dei core lascia affittare
  più RAM [S3001 r.127-130]"; r.84-86: "quello che **toglie** davvero la RAM bloccata è l'oversubscription della
  CPU, che è gratis e già usata dai VPS".
- **Fonte:** S3001 (Pond v2) colonna destra r.128-132 e r.167-168: "oversubscribing cores enables more memory to be
  rented. However, oversubscription only applies to a subset of VMs for performance reasons. Oversubscription also
  requires a few unrented cores and, thus, **cannot address memory stranding**. In fact, our stranding measurements at
  Azure include multiple clusters that enable oversubscription and **still show significant memory stranding**."
  La versione finale S1003 (v4) r.194-199 dice lo stesso.
- **Problema:** la scheda cita la prima metà della frase e tace la seconda, che dice il contrario della conclusione.
  L'unico appoggio rimasto è Coach (S3010), che però è una simulazione (vedi S3-4).
- **Correzione:** scrivere che le fonti sono in contraddizione: Pond (misure Azure) dice che l'oversubscription non
  risolve lo stranding; Coach (simulazione su tracce Azure) lo vede scendere da 18% a 8%. Togliere "toglie davvero".

### S3-2 (ALTO) "+0 GB su TCP" è un'ipotesi scritta nel programma, non un risultato; e le fonti sulla latenza TCP sono in contraddizione
- **Scheda:** r.154 "(C) = 0 perché la RAM remota TCP è più lenta dell'NVMe [deduzione]"; r.169 "(C) è sempre 0";
  r.199-200 (verdetto) "RAM remota (155-500 µs [S3016]) è più lenta dell'NVMe locale (10-100 µs) ... GB in più oltre
  i livelli: **0** [calcolo, deduzione]". In entrambi i programmi il valore è scritto a mano
  (`pool_tcp = 0.0` nel .py r.58; `d = 0` nel .awk r.23): il secondo modo non lo verifica.
- **Fonti:**
  - S3016 r.505-508: i 155 µs sono l'RTT di un banco CloudLab c6220 (Xeon E5-2650 v2, del 2013) su 10 GbE; i
    "~500 µs" sono un ordine di grandezza in tabella (r.77). L'SSD a "~100 µs" (r.76) è un SATA (rif. r.1075,
    "Nytro 1370 SATA SSD"), non un NVMe.
  - S2009 r.367-368: "TCP/IP option reported **up to 10 µs overhead compared to RDMA**". Con RDMA a 4-5 µs
    (S2015 r.699) fa circa 14-15 µs, cioè meno dei 20-25 µs di una lettura NVMe (S2015 r.699).
  - S1020 r.500-504: GET memcached remoto via TCP 73 µs contro 22 µs locale (+51 µs, con un salto memcached in più).
  - S1005 r.248: "hundreds-of-µs latency of the TCP/IP stack".
  - **S3016 stessa, r.890-892 (omesso):** "using REMON [memoria remota TCP in user space] as the swap backend
    **outperforms disk-based spilling across all workloads**". La scheda cita S3016 solo per dire che Infiniswap
    fa peggio del disco (r.98), e tace il risultato principale su TCP.
- **Problema:** le fonti vanno da +10 µs a +500 µs. S3 sceglie il valore più alto (banco vecchio) e lo confronta con
  un SSD SATA. La regola del CLAUDE.md chiede di dichiarare le fonti in contraddizione. Lo "0" è una deduzione da un
  dato contestato, poi presentata come "calcolo".
- **Correzione:** scrivere "(C) non misurato: tra 0 e (D), dipende dalla latenza TCP reale, che le fonti danno tra
  +10 e +500 µs". Aggiungere il risultato REMON. Il test proposto in S1 (r.127) è proprio quello che decide.

### S3-3 (MEDIO) Default OpenStack 16:1 superato
- **Scheda:** r.55, r.75, r.105, r.202 "default OpenStack 16:1 [S3006]", usato per dire che i VPS condividono molto
  la CPU.
- **Fonte:** S3006 è la pagina "updated 2022-09-14". Le note di rilascio Nova 2023.1, scaricate ora in
  `fonti/R1001-nova-2023-1-relnotes.txt` r.404-407 e r.508-511: "the default values for the initial ram and cpu
  allocation ratios have been updated to **1.0 and 4.0**". Dal 2023 il default è CPU 4:1 e RAM 1:1.
- **Effetto sul conto:** con 4:1 e 2 GB per vCPU il conto di S3 dà ancora 0% bloccato (128 x 4 x 2 = 1.024 > 512),
  quindi il numero non cambia; ma l'argomento "16:1 è la norma" è un dato vecchio.
- **Correzione:** citare 4:1 / 1:1 (default dal 2023.1) e dire che il rapporto vero dei provider medi non è noto.

### S3-4 (MEDIO) Coach: simulazione presentata come misura; "p" ricavato da un'altra grandezza
- **Scheda:** r.57 "Coach misura il calo da 18% a 8%"; r.41-43 e r.157 usano 69% / 29% / 49% come "quota p di server
  limitati dalla RAM".
- **Fonte:** S3010 r.207-212: lo stranding è calcolato mettendo "**hypothetical VMs** of the most typical VM
  configuration (4GB/core)" su ogni server; r.295-297: "Figure 4 shows the **hypothetical** impact of oversubscribing
  CPU". Il 69/29/49% è la "percentage of **time** each resource is the bottleneck" (r.227, r.281), non la quota di
  server.
- **Correzione:** scrivere "simulazione su tracce Azure con VM ipotetiche da 4 GB/core"; dichiarare che p = "quota di
  tempo" usata come "quota di server" è un'ipotesi.

### S3-5 (MEDIO) Pond: versione vecchia, con numeri più bassi sullo stranding
- **Scheda:** r.39 "3-16%, alcuni cluster 30%" e r.99 "−9-10% di DRAM = −4-5% del costo server" [S3001, v2 di marzo
  2022].
- **Fonte:** la versione finale S1003 (v4, 21/10/2022, r.17) r.317-318: "**3-27%** of stranded memory in production at
  the 95th percentile, with some outliers at **36%**"; r.1292-1296: 7% di DRAM, 3,5% del costo server. S1 usa la v4,
  S3 la v2: le due schede danno numeri diversi per lo stesso articolo.
- **Correzione:** usare la v4 in tutte e due le schede. Per S3 lo stranding misurato è più alto di quanto scritto.

### S3-6 (MEDIO) Caso forum S3018 letto al contrario
- **Scheda:** r.58 "cluster Proxmox ... RAM al 96%, 'CPU load is very low'" come indizio che finisce prima la RAM.
- **Fonte:** S3018 r.49 l'autore stesso: "I assume then its basically caching with all available unused RAM"; le
  risposte nel thread: "you're using about half for actual 'something' and the rest is cache" e "the suspicion that
  its suggesting your using all your RAM but actually you aren't its just filling it with cache appears to be
  correct".
- **Correzione:** togliere il caso o dire che il 96% era cache (ZFS ARC / cache delle VM), non RAM venduta.

### S3-7 (MEDIO) Il modello tiene fissa la RAM bloccata, ma la scheda stessa dice che dopo i livelli cresce
- **Scheda:** r.113-114 (difensore): con CPU+RAM oversubscribed la RAM bloccata passa da 8% a 24% [S3010 r.308-311],
  "dopo il candidato 1 ci sarà più RAM ferma". Il calcolo (r.152-155) usa invece s0 = 1,6% / 8% / 18% fisso anche
  nei casi (C) e (D), cioè dopo i livelli.
- **Problema:** l'offerta del pool dopo i livelli è sottostimata proprio nello scenario che conta. Nel caso "Azure
  CPU condivisa" passare da 8% a 24% triplica l'offerta (4.096 -> 12.288 GB); per (D) il tetto diventa la domanda
  p x 51.200 x w.
- **Correzione:** aggiungere una riga con s0 dopo i livelli (es. 24% per Azure, ipotesi per i VPS) o scrivere che il
  calcolo è un limite basso.

### S3-8 (MEDIO) Kove "senza hardware speciale" contraddice S1
- **Scheda:** r.107 e r.181 "Kove (SDM, 'senza hardware speciale', numeri del venditore)".
- **Fonte:** M2040 (ramo `origin/claude/agenti`) r.483: "Available today with command and control on Ethernet and
  **data-plane on InfiniBand**, with RoCE availability Q1-2025". S1 r.34 lo riporta correttamente.
- **Correzione:** allineare a S1: Kove vuole RDMA (InfiniBand, RoCE dal 2025).

### S3-9 (BASSO) "(A) e (B) uguali con u = 1" vale solo con b = 0
- **Scheda:** r.170-171 "Per i core dedicati (A) e (B), con u = 1, sono uguali (4.949-7.995 GB)".
- **Calcolo:** `S3_pool_vs_tiering.out`, core dedicati, k=35% u=1 b=0,5: livelli 7.995 GB, pool da solo 4.608 GB.
- **Correzione:** "con u = 1 e b = 0".

---

## 2. Rilievi su S2 (fattibilità)

### S2-1 (ALTO) "Non può costare meno dell'NVMe" è contraddetto dalla tabella della scheda stessa
- **Scheda:** r.17-18 "nel caso migliore costa uguale"; r.182-183 "La RAM remota **non può** costare meno
  dell'NVMe".
- **Calcolo:** tabella r.150 e uscita del .py: "(c1) RAM ferma, TCP, ridondanza EC 1,25x: **0,0000**" €/GB-mese,
  cioè meno di 0,0354 (NVMe). La scheda scarta questo caso senza dire perché.
- **Correzione:** "costa tra 0 e il costo dell'NVMe (0,02-0,035 €/GB-mese). La differenza è al massimo 0,035
  €/GB-mese: trascurabile rispetto alla DRAM (0,78-1,31). Il pool non si giustifica col risparmio sul disco".
  La sostanza ("il risparmio sul costo non conta") regge; la frase com'è scritta è falsa.

### S2-2 (ALTO) Il costo RDMA contraddice la condizione 1 del verdetto
- **Scheda:** r.141 e r.152 caricano 970 $ di scheda+switch per macchina (Hydra, S2002 r.1286-1288 nel file S1005,
  confermato). Ma la condizione 1 del verdetto (r.188) è "Il cliente ha **già** schede RDMA".
- **Problema:** se le schede ci sono già, il loro costo è già pagato come la RAM ferma: il costo RDMA+EC è circa 0,
  cioè meno dell'NVMe. Con le condizioni del verdetto, il conto dà l'opposto della frase "non più economico".
- **Correzione:** aggiungere la riga "RDMA già presente: ~0 €/GB-mese" e scrivere che il confronto di costo dipende
  da chi paga la rete.

### S2-3 (ALTO) Latenza TCP: fonti in contraddizione non dichiarate; contraddizione con S3
- **Scheda:** r.43 "RAM remota su TCP: fino a +10 µs rispetto a RDMA [S2009]"; r.22-23 e r.184-185 "sulla rete TCP
  normale non ho trovato nessuna misura che lo dia più veloce dell'NVMe".
- **Fonti:** S2009 r.367-368 (+10 µs, dato di seconda mano da [26,30]) porta a ~14-15 µs per pagina, meno dei 20-25
  µs dell'NVMe che la stessa tabella riporta (r.35). Altre fonti dicono molto di più: S1005 r.248 "hundreds of µs";
  S3016 r.508 155 µs RTT; S3 usa 155-500 µs. S2 e S3 usano numeri incompatibili per decidere lo stesso punto.
- **Correzione:** in S2 e S3 scrivere la stessa riga: "latenza TCP per pagina: le fonti dicono da +10 µs a +500 µs,
  nessuna misura diretta su KVM con NVMe moderno; serve il test". Dire anche che la misura citata (+10 µs) è di
  seconda mano.

### S2-4 (MEDIO) L'unica misura "TCP peggio dell'SSD" (Memtrade) ha condizioni non dette
- **Scheda:** r.23-25 e r.185 "una misura che la dà più lenta [S2008]"; S1 r.83 e r.127 la usano allo stesso modo.
- **Fonte:** S2008 r.636-641: hypervisor **Xen 4.9.2**, SSD Intel DC S3520 (SATA) e HDD a 7200 giri; r.955-961: lo
  swap è "fully-secure remote paging", "built on top of Infiniswap", cioè con cifratura e integrità, che da sole
  costano +24,3% e +19,8% in mediana (r.842-850). Il testo non dice in modo esplicito che il confronto è con l'SSD
  (dice "drops", contro la base). L'intervallo parte da 0,95x, cioè in un caso è il 5% **migliore**.
- **Correzione:** "una misura su Xen, con cifratura, contro una base non chiarita (SSD SATA o HDD): 0,95-2,1x".
  S2 stessa (r.119-120) dice che tra nodi dello stesso provider il rischio è più stretto: senza cifratura il
  risultato potrebbe cambiare (non verificato).

### S2-5 (MEDIO) Il secondo modo non è indipendente
- **Scheda:** r.9-10 e r.155-157 "rifatto in modo indipendente".
- **Calcolo:** il .awk usa le stesse costanti e la stessa formula riordinata (per host e poi diviso per G): il
  rapporto per GB è identico per costruzione; nella riga del pareggio (r.25 del .awk) il cambio `usd` si moltiplica e
  si divide. Controlla solo l'aritmetica, non le ipotesi (mirror x2, prezzo 30 TB, 36/60 mesi).
- **Correzione:** come secondo modo, partire da un'altra fonte di prezzo (es. prezzo di un NVMe più piccolo, o costo
  di un server intero diviso per GB) o almeno dichiarare che è solo un controllo aritmetico.

### S2-6 (BASSO) Imprecisioni sulle fonti
- r.94 Canvas "funziona solo con driver Mellanox": S2007 r.58-59 dice che Linux 5.5 è l'ultimo kernel compatibile
  col driver Mellanox della loro scheda; non che Canvas funziona solo con Mellanox.
- r.78 "Riavvii programmati sono più frequenti dei guasti [S2006]": S2006 r.50-56 dice "many of these faults are
  planned ... However, many server faults are unpredictable". Non dice "più frequenti".
- r.37 "NVMe, page fault major 57-60 µs [S2014]": S2014 r.583-585 dice "swap in a page from **SSD**", tipo non
  indicato.
- r.69-70 "Hydra quasi 90% di calo con la copia su SSD": S2002 r.155-157 dice "disk-based fault-tolerance".
- r.101-102 "Hetzner ... senza RDMA": S2019 r.107-121 riporta 1 GB uplink e 10 GB interni; di RDMA non parla.
  Assenza di menzione, non prova.
- r.103-104 "Un hosting (skysilk)": S2013 r.464 è l'utente "alexskysilk"; che sia un hosting è una deduzione.

---

## 3. Rilievi su S1 (chi lo fa)

### S1-1 (MEDIO) "Quattro aziende sparite": la fonte dice tre; TidalScale forse comprata da HPE
- **Scheda:** r.72, r.146, r.151 "Quattro aziende ... sono sparite o sono state assorbite".
- **Fonte:** S1004 r.47 "those **other three** software companies ... are all gone"; TidalScale nel 2022 era attiva
  (r.63-67). La scheda stessa (r.37, r.170) dice che di TidalScale dopo il 2022 non sa nulla.
- **Ricerca mia:** un articolo Futuriom (marzo 2023, host non permesso, **non verificato**) dice che HPE ha comprato
  TidalScale. Se vero, è un'uscita per acquisizione, non un fallimento.
- **Correzione:** "tre sparite o assorbite; TidalScale forse acquisita da HPE nel 2023 (non verificato)". Il verdetto
  sul candidato C (debole) non cambia, ma "quattro tentativi finanziati sono finiti male" va tolto.

### S1-2 (MEDIO) Kove: cliente dichiarato omesso, componente senza fonte
- **Scheda:** r.34 "Clienti dichiarati: Red Hat e Computacenter sono partner, non clienti"; "software XPD".
- **Fonte:** A012 (ramo `origin/claude/agenti`) r.174-176: "One client of Kove's, the global finance messaging
  network **Swift**, tested Kove's approach and achieved a 60-fold improvement" (numero del venditore); r.145-147 un
  altro cliente senza nome. "XPD", "console", "software host" **non compaiono** né in M2040 né in A012.
- **Correzione:** aggiungere "Swift (dichiarato dal venditore, non verificato)"; togliere "XPD" o citarne la fonte.
  Per la regola 5, un concorrente con clienti prova la domanda: va scritto.

### S1-3 (MEDIO) "RAM ferma 25-60%" mescola RAM bloccata e RAM affittata ma non usata
- **Scheda:** r.108-112 e r.158 "La RAM ferma è il 25-60%" come offerta del pool.
- **Fonte/contraddizione:** 25% è lo stranding Azure al 95° percentile (S1003 r.223); 32% è RAM inattiva dentro i
  processi Google (S1021 r.61); 40-60% è l'utilizzo (S1022 r.48-49). S3 r.48-50 spiega giustamente che la RAM affittata
  ma non toccata **non** è prestabile: va prima recuperata con i livelli. S1 e S3 si contraddicono.
- **Correzione:** in S1 separare: RAM bloccata (prestabile) 3-27% al p95 in Azure (S1003 r.317); RAM inattiva
  (recuperabile dai livelli) 32-60%.

### S1-4 (MEDIO) TCP "3,79 µs": manca il contesto
- **Scheda:** r.80 "TCP/IP con offload 3,79 µs".
- **Fonte:** S1006 r.759-784 e didascalia: è **TCP in hardware su FPGA**, letture da **64 byte**, solo latenza del
  tessuto di rete ("only include data path latency"). Non è il TCP del kernel e non è una pagina da 4 KB.
- **Correzione:** dirlo; altrimenti il lettore crede che il TCP normale stia a 4 µs.

### S1-5 (MEDIO) L'idea "blocchi da 2 MB" favorisce l'NVMe, non la rete
- **Scheda:** r.117 "Con 2 MB la rete lavora a blocchi grandi, dove TCP pesa meno"; r.121 "solo pagine fredde, a
  blocchi da 2 MB"; il test proposto (r.127) è proprio a 2 MB.
- **Conto mio (due modi, python e awk):** 2 MiB sul filo: 1,678 ms a 10 GbE, 0,671 ms a 25 GbE, 0,168 ms a 100 GbE.
  Un NVMe a 5-5,6 GiB/s (dato di S2, r.49, da S2017) legge 2 MiB in 0,35-0,39 ms. Con blocchi grandi conta la banda,
  e un solo NVMe batte 10 e 25 GbE; la rete vince solo da circa 50 GbE in su. Inoltre S1026 r.662: un fault da 2 MB
  costa 11 volte un fault da 4 KB.
- **Fonte di supporto:** S2017 r.308-311: a 1 MiB TCP e RDMA si equivalgono, il limite diventa il mezzo o il link.
- **Correzione:** nel test misurare anche 4 KB/64 KB, e scrivere che a 2 MB la rete deve avere almeno 50 GbE per
  battere un NVMe. Questo rafforza il "debole" ma va detto.

### S1-6 (BASSO) Imprecisioni
- r.59 "Lo swap software passa dai page fault: 'adds microseconds of latency'": S1003 r.29-31 dice questo della
  **compressione di memoria** a livello di processo, non dello swap. (Il punto 2, r.60, invece è corretto.)
- r.50 e r.113 "Lo staff Proxmox dice che non c'è niente": S1013 r.60-73 la domanda era unire CPU **e** RAM di più nodi
  in una sola VM (stile TidalScale), non uno swap remoto.
- r.85 "Infiniswap batte il disco di 4x-15,4x": S2001 r.82 "between 4x (0.94x) to 15.4x (7.8x)": in un caso è
  peggio del disco (0,94x).
- r.81 MemExchange: S1020 r.508-511 dice che nel caso TCP c'è "an additional full Memcached hop", quindi 73 µs non è
  solo il costo del TCP. E nella scrittura (SET) TCP è più veloce di RXE (21 contro 26 µs, r.513-514).
- r.45, r.104, r.169 "swap su NBD/NFS: se fuso non verificato": ora verificabile. LWN luglio 2026
  (`fonti/R1006-lwn-swap-ops.txt` r.55-61): "later still, the kernel gained the ability to swap to networked
  filesystems". Lo swap su filesystem di rete è nel kernel.

---

## 4. Cose importanti che mancano (ricerca mia)

1. **"Swap Tiers" nel kernel (patch v5, marzo 2026)** - `fonti/R1005-lwn-swap-tiers.txt` r.80-81: "Swap Tiers group
   swap devices into performance classes (e.g. NVMe, HDD, **Network**) and allow per-memcg selection"; r.109-116: LG
   l'ha provata con **NBD** come livello di swap separato (numeri di chi propone, non verificati). Conta per S1
   (punto 6, difendibilità: il kernel sta aggiungendo da solo un "livello rete" per cgroup, quindi difendibilità
   ancora più bassa) e per S2 (fattibilità: un pezzo in più arriva gratis). Non ribalta i verdetti.
2. **`swap_ops` (LSFMM+BPF 2026)** - `R1006` r.64-118: interfaccia comune per i backend di swap in arrivo. Stesso
   effetto del punto 1.
3. **REMOP/REMON (S3016, arXiv giugno 2026)** - memoria remota TCP in user space che batte lo spill su disco
   (r.890-892). Già scaricata da S3 ma non usata (vedi S3-2). Riguarda un database (DuckDB), non VM KVM.
4. **TidalScale-HPE (2023)** - solo un articolo, host non permesso: non verificato (vedi S1-1).
5. **Prodotti commerciali TCP 2024-2026 per KVM**: anche io **non ho trovato** nessun prodotto. Le ricerche su arXiv
   2025-2026 (Atlas, Joyride, Machnet) riguardano RDMA o reti in user space, non memoria remota per VM su TCP.
   "Non trovato" resta "non trovato", non "non esiste".
6. **Non sono riuscito** a leggere i brevetti Kove (patents.google.com risponde ancora 503) né kove.com o
   memverge.ai (proxy 403): il rischio brevetti resta non verificato.

Nessuna di queste cose ribalta un verdetto da sola. La 1 e la 2 rendono più facile farlo (S2) e più difficile
difenderlo (S1).

---

## 5. Contraddizioni tra le schede

| Punto | S1 | S2 | S3 | Da fare |
|---|---|---|---|---|
| Latenza TCP per pagina | 3,79 µs (FPGA), 73 µs (memcached), "centinaia di µs" (Hydra) | +10 µs su RDMA | 155-500 µs | Una sola riga comune: "da +10 a +500 µs, fonti in contraddizione" |
| Kove vuole hardware? | Sì, RDMA | - | "senza hardware speciale" | Allineare a S1 (M2040 r.483) |
| Pond risparmio | 7% DRAM, 3,5% costo (v4) | - | 9-10%, 4-5% (v2) | Usare v4 |
| RAM prestabile | 25-60% "ferma" | 40-60% uso (S2004) | solo la bloccata | Usare la distinzione di S3 |
| Oversubscription | - | - | "toglie la RAM bloccata" | Pond dice di no (S3-1) |

---

## 6. Verdetti

- **S1 "debole ma vivo come aggiunta al candidato 1": REGGE CON CORREZIONI.** Il quadro (nessun prodotto TCP per
  KVM trovato; i sistemi funzionanti vogliono RDMA; i grandi hanno scelto compressione/SSD o CXL) è sostenuto dalle
  fonti. Da correggere: S1-1 (tre aziende, non quattro), S1-2 (Swift), S1-3 (RAM ferma), S1-4, S1-5 (2 MB favorisce
  l'NVMe: il test va disegnato anche su blocchi piccoli). Nessuna correzione rende l'idea più forte; S1-5 la rende un
  po' più debole.
- **S2 "fattibile con condizioni, non più economico dell'NVMe, su TCP nessuna prova che sia più veloce": REGGE CON
  CORREZIONI.** "Fattibile con condizioni" è sostenuto. "Non più economico" va riscritto (S2-1, S2-2): costa da 0 al
  costo dell'NVMe, e la differenza è trascurabile. "Su TCP nessuna prova" va riscritto come "prove poche e in
  contraddizione, nessuna misura diretta su KVM con NVMe moderno" (S2-3, S2-4).
- **S3 "il pool aggiunge poco": NON REGGE NELLA FORMA ATTUALE.** I due pilastri sono deboli: (1) "+0 GB su TCP" è
  un'ipotesi scritta nei due programmi, basata sul valore più alto di latenza TCP tra fonti in contraddizione, e
  omette il risultato REMON (S3-2); (2) "RAM bloccata bassa nei VPS" si appoggia su Pond letto al contrario (S3-1),
  su un default OpenStack superato (S3-3), su una simulazione presentata come misura (S3-4) e su un caso forum letto
  male (S3-6); il modello inoltre non fa crescere la RAM bloccata dopo i livelli, che la scheda stessa prevede (S3-7).
  La conclusione "poco" **può essere vera**, ma oggi non è dimostrata. Va riscritta come: "non dimostrato; dipende da
  due misure: latenza TCP contro NVMe su KVM (il test di S1) e RAM bloccata reale in un provider medio". Questo non è
  un motivo per chiudere l'idea, e non lo è neanche il contrario.

## 7. Verdetto finale

**NON PULITO.** Rilievi: 0 critici, 6 alti (S3-1, S3-2, S2-1, S2-2, S2-3, e la contraddizione sulla latenza TCP
condivisa da S2/S3 conta una volta sola: quindi 5 alti distinti), 13 medi, 3 gruppi di bassi.
Conteggio preciso: alti S3-1, S3-2, S2-1, S2-2, S2-3 = 5; medi S3-3, S3-4, S3-5, S3-6, S3-7, S3-8, S2-4, S2-5,
S1-1, S1-2, S1-3, S1-4, S1-5 = 13; bassi S3-9, S2-6, S1-6.

File nuovi scaricati per questa revisione (in `docs/ricerca-idee/fonti/`): R1001-nova-2023-1-relnotes,
R1005-lwn-swap-tiers, R1006-lwn-swap-ops (letti); R1002-kove-home, R1003-kove-sdm, R1004-memverge-home,
R1007-kove-pat-virt (bloccati, contengono solo l'errore).
