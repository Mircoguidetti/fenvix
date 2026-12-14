# S1 — Pool di memoria tra server, solo software: chi lo fa già

Data: 14/12/2026. Ricercatore: sottoagente S1. Nessun commit, nessun contatto.

## Fonti

**Lette per intero (19 mie + 2 del giro precedente riaperte):**
S1002-infiniswap, S1003-pond, S1004-nextplat-tidalscale, S1005-hydra, S1006-edm-ethernet,
S1009-carbink, S1010-canvas, S1011-fastswap-gh, S1012-infiniswap-gh, S1013-pve-powerful-vm,
S1014-pve-dram-cost, S1019-memtrade (quasi tutto: saltate solo appendici), S1020-memexchange,
S1021-lwn-idle-reclaim, S1022-disagg-survey, S1023-lwn-tmo, S1024-senpai-readme,
S1025-lwn-swap-net, S1026-flexswap-kvm.
Riaperte dal ramo `origin/claude/agenti`: M2040-kove-hw-pr, A012-ieee-kove.

**Totale lette: 21.**

**Bloccate (rete):**
- S1001-kove-home: kove.com, il proxy risponde 403.
- S1015-memverge-home: memverge.ai, il proxy risponde 403.
- S1007-google-farmem e S1008-meta-tmo: dl.acm.org risponde 403. Per Google ho usato S1021 (LWN); per Meta S1023 (LWN) e S1024 (README).
- S1016-lore-kill-frontswap: lore.kernel.org mostra una pagina anti-bot.
- S1017-kove-pat-virt e S1018-kove-pat-paging: patents.google.com risponde 503 ("automated queries"). Ho riprovato una volta.

Legenda: [fonte: ID] = fatto letto nella pagina. "(venditore)" = numero dichiarato da chi vende. [deduzione] = ragionamento mio. "non verificato" = visto solo nell'anteprima della ricerca o non controllato.

Controllo memo: in `docs/memos/` non c'è un memo sulla memoria in rete. Il giro precedente l'aveva scartata perché "serve hardware" (A-memoria.md sez. 7, M2-concorrenti-memoria.md).

---

## 1. Tabella dei progetti e prodotti

| Nome | Cosa fa davvero | Hardware speciale? | Stato | Clienti dichiarati | Soldi raccolti | Prezzo pubblico | Fonte |
|---|---|---|---|---|---|---|---|
| **Kove:SDM** | Memoria di altri server data ai processi di un host. Componenti software: console, software host, software "XPD" che trasforma server in bersagli di memoria | Sì, rete RDMA. Dati su InfiniBand, "RoCE availability Q1-2025"; controllo su Ethernet. Vende anche le torri "Memory Tower 39i" (server Viking/Sanmina) | Prodotto in vendita. Torre in preordine (nov. 2024). Azienda fondata nel 2003 | Red Hat e Computacenter sono partner, non clienti. Su Red Hat: prova con pool da 2,112 TiB su RoCE con ConnectX-5 (non verificato, host non permesso) | Non trovato | Non pubblico | [fonte: M2040], [fonte: A012] |
| **MemVerge** | Memory Machine X per CXL. Il giro precedente ha visto il passaggio a "MemMachine" (memoria per AI) | Sì, CXL | Ha cambiato direzione | — | non verificato | — | M2036 del giro precedente; S1015 bloccata |
| **ZeroPoint** | Blocco IP di compressione memoria dentro i chip | Sì, silicio | Startup svedese. Serie A da 5 M€ nel 2024 (non verificato, solo anteprima della ricerca) | — | non verificato | — | solo ricerca |
| **TidalScale** (e prima ScaleMP, Virtual Iron, RNA Networks) | "HyperKernel": unisce più server Xeon su Ethernet in una sola macchina NUMA | No hardware speciale, ma solo Intel | ScaleMP comprata in silenzio da SAP (2021). Virtual Iron finita in Oracle, RNA Networks in Dell: "all gone". TidalScale aveva raccolto 43 M$; nessuna notizia trovata dopo il 2022 (non verificato) | "we have not heard of widespread deployments" | 43 M$ (TidalScale) | — | [fonte: S1004] |
| **Infiniswap** (Univ. Michigan, NSDI'17) | Swap remoto: un block device divide lo swap in "slab" sparsi nella RAM libera di altri server | Sì, RDMA obbligatorio ("requires a low-latency, RDMA network"), schede Mellanox | Prototipo di ricerca. Kernel 3.13/4.x, MLNX_OFED 3.2–4.1 | — | — | gratis (codice) | [fonte: S1002], [fonte: S1012] |
| **Fastswap** (Berkeley, EuroSys'20) | Swap remoto più veloce, patch del kernel | Sì: "We only support Mellanox NICs", kernel 4.11 | Prototipo | — | — | gratis | [fonte: S1011] |
| **Hydra** (FAST'22) | Swap remoto con erasure coding (k=8, r=2), latenza di pochi µs | Sì, RDMA (InfiniBand 56 Gbps) | Prototipo | — | — | gratis | [fonte: S1005] |
| **Canvas** (NSDI'23) | Isola swap, cache e RDMA per ogni cgroup quando più app usano lo swap remoto | Sì, RDMA | Prototipo. "took us 17 months to implement Canvas in Linux 5.5" | — | — | — | [fonte: S1010] |
| **Carbink** (Google + Harvard, OSDI'22) | Far memory a livello applicazione (puntatori "remotabili"), erasure coding | Sì: RMA one-sided sullo stack Google PonyExpress, NIC 50 Gbps | Prototipo di ricerca | — | — | — | [fonte: S1009] |
| **Memtrade** (SIGMETRICS'23) | Mercato della memoria: le VM prestano la RAM ferma, esposta come chiave-valore (Redis) | **No**: NIC da 10 Gb, niente RDMA | Ricerca. "We plan to open-source"; MemExchange dice che il codice non era pubblico | — | — | — | [fonte: S1019], [fonte: S1020] |
| **MemExchange** (arXiv 7/2026) | Memcached che prende pagine da altri tenant e altri server | RDMA (ConnectX-5 25 Gbps). Provato anche su RXE (RDMA software) e TCP | Ricerca. Codice su github AAMH/memcached (non aperto da me) | — | — | — | [fonte: S1020] |
| **Swap su NBD/NFS** (kernel Linux) | Swap su un disco di rete normale | No | Patch di Mel Gorman (2011–2012). Se e quando sono state fuse: non verificato | — | — | gratis | [fonte: S1025] |
| **Google far memory** | Zswap: memoria compressa sulla stessa macchina, non remota | No | In produzione | Google | — | — | [fonte: S1021] (S1007 bloccata) |
| **Meta TMO / Senpai** | Sposta la memoria fredda su memoria compressa o SSD locale, guidato da PSI | No | In produzione a Meta. Gran parte nel kernel; Senpai è open source (GPL v2) | Meta | — | gratis | [fonte: S1023], [fonte: S1024] |
| **Microsoft Pond** | Pool di memoria con CXL tra pochi socket (fino a 16 nei conti) | Sì, CXL | Ricerca + emulazione. "Azure currently does not pool memory" | — | — | — | [fonte: S1003] |
| **Flexible Swapping (Huawei)** | Swap in spazio utente per VM KVM (userfaultfd, pagine da 2 MB, SPDK). Il backend può essere NVMe o RDMA | No per NVMe | Ricerca (arXiv 2024) | — | — | — | [fonte: S1026] |
| **Proxmox / OpenStack / QEMU** | Nessuna funzione nativa di pool di RAM tra server | — | Staff Proxmox: "I wouldn't know about any [hypervisor] that claims to interconnect CPU and RAM across physical server borders" | — | — | — | [fonte: S1013] |

Non ho trovato prodotti commerciali per provider KVM che fanno pool di memoria su Ethernet/TCP senza RDMA. L'unico nome commerciale "software" è Kove, che però vuole RDMA. [Una ricerca web non trova tutto: è un "non trovato", non un "non esiste".]

---

## 2. Perché i grandi non l'hanno fatto in software tra server (o l'hanno fatto in altro modo)

- **Microsoft (Azure).** Ha scelto CXL e non il software, per quattro motivi scritti [fonte: S1003]:
  1. Lo swap software passa dai page fault: "adds microseconds of latency".
  2. I pool esistenti "require page faults or changes to the VM guest".
  3. Gli acceleratori di virtualizzazione (SR-IOV, DDA, attivi di default su AWS e Azure) vogliono la memoria della VM fissa: gli approcci a livello hypervisor "bring significant overhead, jitter, and are incompatible with virtualization acceleration".
  4. ATS/PRI (i page fault fatti dalle schede) non sono diffusi.

  Anche con CXL il guadagno è piccolo: 7% di DRAM risparmiata con 16 socket, pari al 3,5% del costo del server. Su un'azienda come Azure sono "hundreds of millions of dollars".
- **Google.** Per Google la memoria più lenta è "persistent memory, in-memory compression, or a real swap device", non la memoria remota [fonte: S1021]. Carbink (con Google) è rimasto prototipo e dice che le modifiche al kernel sono "difficult to maintain" [fonte: S1009].
- **Meta.** TMO manda la memoria fredda su "compressed memory or an SSD" locale, guidato dalla misura del lavoro perso (PSI) [fonte: S1023]. Senpai fa lo stesso per i container [fonte: S1024].
- **Problemi comuni della memoria remota** [fonte: S1022, S1005, S1010, S1002]:
  - Più punti di guasto: se cade il server che presta, Infiniswap perde in media il 34,5% di throughput.
  - Interferenza tra tenant: fino a 6× più lento con app diverse sullo stesso swap remoto.
  - Sicurezza dei dati di un cliente nella RAM di un altro server.
  - Lo swap del kernel aggiunge "tens of microseconds" per pagina da 4 KB.
- **Storia commerciale.** Quattro aziende di "aggregazione software" (ScaleMP, Virtual Iron, RNA Networks, TidalScale) sono sparite o sono state assorbite [fonte: S1004].

[deduzione] I grandi hanno risolto il problema "memoria ferma" in casa, con compressione e SSD locali. Per la memoria tra server hanno puntato su CXL. Il software su rete normale è rimasto nella ricerca.

---

## 3. Numeri chiave sulla rete (tutti letti)

- **Latenza della rete per una lettura remota, a rete scarica** [fonte: S1006]: TCP/IP con offload 3,79 µs; RoCEv2 2,03 µs; Ethernet grezzo 1,11 µs. A rete carica può crescere di "several orders of magnitude". Una DRAM locale sta intorno a 80–140 ns [fonte: S1022].
- **Memcached, GET servito dalla memoria remota** (ConnectX-5 25 Gbps) [fonte: S1020]: locale 22 µs; RDMA 31 µs (1,4×); RXE, cioè RDMA in software su UDP, 62 µs (2,8×); TCP 73 µs (3,3×, p99 115 µs).
- **Swap remoto contro SSD:**
  - Memtrade su TCP 10 Gb con interfaccia swap era *peggio*: latenza media 0,95–2,1× e p99 1,1–3,9× peggiori. Il motivo è lo "hypervisor swapping overhead". Gli autori: con RDMA "is likely to provide a performance benefit" [fonte: S1019].
  - Con un'interfaccia chiave-valore, invece, Memtrade su TCP batte l'SSD di 1,3–2,8× [fonte: S1019].
- **Infiniswap su RDMA** batte il disco di 4×–15,4× in throughput [fonte: S1002]. Ma il paragone è con il disco, non con l'NVMe locale di oggi [deduzione].

---

## 4. Schede dei candidati di prodotto

### Candidato A — Memoria ferma del cluster Proxmox/KVM prestata come livello in più tra la DRAM locale e l'NVMe

**Cosa vendiamo e a chi:** un software che, in un cluster Proxmox/KVM di un provider medio, usa la RAM ferma degli altri nodi come livello di swap più veloce dell'NVMe e più lento della DRAM locale. Si appoggia su TCP o su RoCE se le schede lo supportano. Lo vendiamo al provider che paga i server.

**Avvocato del diavolo (perché cade):**
1. **Chi lo vende già e quanto bene.** Non ho trovato nessun prodotto per KVM su TCP. Ma questa assenza ha una storia: tutti i sistemi trasparenti che funzionano (Infiniswap, Fastswap, Hydra, Canvas) vogliono RDMA, schede Mellanox e kernel vecchi [fonte: S1002, S1011, S1012, S1005, S1010]. L'unico commerciale (Kove) vuole RDMA [fonte: M2040]. Le aziende "software su Ethernet" sono sparite [fonte: S1004].
2. **Su TCP il guadagno contro l'NVMe locale è incerto o negativo.** Memtrade-swap su TCP era peggio dell'SSD [fonte: S1019]. Lo swap del kernel aggiunge decine di µs [fonte: S1022]. Un page fault su NVMe in KVM già costa decine di µs: con 4 KB la parte VMEXIT è il 7,8% del totale [fonte: S1026]. Quindi la rete deve battere un NVMe che è già vicino [deduzione, da misurare].
3. **I clienti se lo fanno in casa?** Il provider medio ha già zram/zswap e KSM gratis nel kernel. Google e Meta, con budget enormi, hanno scelto compressione e SSD locali, non la rete [fonte: S1021, S1023].
4. **Rischio guasti e sicurezza:**
   - Se cade il nodo che presta, la VM si blocca o perde pagine, a meno di avere copie o erasure coding [fonte: S1002, S1005].
   - Proxmox usa proprio la RAM di riserva per l'HA: al guasto di un nodo le VM ripartono sugli altri [fonte: S1014]. Quindi quella RAM va liberata *subito* proprio nel momento peggiore.
   - Mettere pagine di un cliente nella RAM di un altro nodo pone un problema di sicurezza [fonte: S1022].
5. **SR-IOV e memoria fissata.** Le VM con passthrough o SR-IOV non si possono swappare [fonte: S1003]. Una parte delle VM è quindi esclusa (quanta, presso i provider medi: non verificato).
6. **Difendibile contro "lo rifaccio con Claude e open source"?** Poco. Il codice di Infiniswap, Fastswap e Hydra è pubblico. Lo swap su NBD esiste nel kernel dal lavoro di Gorman [fonte: S1025] (se fuso: non verificato). Un admin bravo può mettere uno swap su NBD/NVMe-oF verso un altro nodo con strumenti standard [deduzione, non provato].
7. **Brevetti Kove** su "External memory for virtualization" e "Paging of external memory". Le pagine erano bloccate: rischio non verificato.

**Difensore (perché tiene):**
1. **La memoria ferma è tanta e misurata:**
   - Azure: fino al 25% di DRAM bloccata al 95° percentile; circa il 50% delle VM tocca meno di metà della RAM che affitta [fonte: S1003].
   - Google: circa il 32% di memoria ferma in ogni momento [fonte: S1021].
   - Hyperscaler in generale: utilizzo della memoria intorno al 40–60% [fonte: S1022].
   - Proxmox con HA: la riserva è ferma per costruzione (1,5× la RAM delle VM su 3 nodi, 2× su 2 nodi) [fonte: S1014].
2. **Nessun concorrente diretto trovato** per provider KVM medi: Kove punta a HPC/finanza/AI con RDMA e torri dedicate [fonte: M2040, A012]. Lo staff Proxmox dice che non c'è niente [fonte: S1013].
3. **RDMA non è più un requisito assoluto:**
   - RXE (RDMA software) dà 62 µs contro 73 µs del TCP e gira su schede normali [fonte: S1020].
   - Le ConnectX-5 a 25 Gbps sono le schede usate nei test di MemExchange [fonte: S1020]. Se i provider medi le abbiano già: non verificato.
   - In userspace con userfaultfd e pagine da 2 MB, il costo software di un fault 2 MB è solo il 4,2% [fonte: S1026]. Con 2 MB la rete lavora a blocchi grandi, dove TCP pesa meno ("hundreds-of-µs latency of the TCP/IP stack" ignorabile per oggetti grandi) [fonte: S1005].
4. **Il prezzo della DRAM pesa.** C'è chi progetta cluster "given the current DRAM shortage" [fonte: S1014]. Quanto costi oggi la DRAM: non verificato in questa scheda.

**Il modo diverso (stile Olix):** non vendere "memoria remota" come prodotto a sé. Vendere un livello in più dentro il tiering del candidato 1 (DRAM → *RAM ferma di un altro nodo* → NVMe). Poche regole:
- solo pagine fredde, a blocchi da 2 MB, sempre con una copia anche su NVMe;
- se il nodo che presta serve la RAM (failover HA), le pagine si buttano e si rileggono da NVMe;
- nessuna promessa di latenza, solo "meno letture da NVMe".

Così il guasto remoto non è mai fatale [deduzione]. Il risparmio si misura come "meno RAM comprata a parità di prestazioni", coerente con la vendita a percentuale del risparmio.

**Esito: candidato debole, NON scartato** (la decisione spetta a Mirko). Perché debole: non ho nessun dato che su TCP o RXE batta l'NVMe locale per VM KVM; l'unico dato vicino (Memtrade-swap su TCP) va contro [fonte: S1019]. Non lo scarto perché il mercato vuoto e la RAM ferma sono fatti letti, e il "modo diverso" lo trasforma in un'aggiunta del candidato 1, non in un'idea nuova. **Prossimo passo possibile (serve il "sì" di Mirko):** un test su 2 macchine che confronti un page fault da 2 MB servito da NVMe locale, da RAM remota via TCP e da RAM remota via RXE.

### Candidato B — Pool di memoria remota "stile Kove" su RDMA per provider medi

**Cosa vendiamo e a chi:** un software che dà alle VM di un provider medio la RAM di altri server via RoCE, come fa Kove, ma per Proxmox/OpenStack.

1. **Chi lo vende già:** Kove, sul mercato dal 2003, con operatore certificato Red Hat (non verificato: host non permesso) [fonte: M2040, A012]. In più ci sono i prototipi open source [fonte: S1002, S1005, S1010].
2. **Se lo fanno in casa?** I grandi no: Microsoft sceglie CXL [fonte: S1003], Google e Meta la compressione locale [fonte: S1021, S1023]. I provider medi: non verificato.
3. **Chi paga e quanto:** il provider. Il prezzo di Kove non è pubblico. Hydra stima che RDMA costi 970 $ per macchina in 3 anni e faccia risparmiare il 6,3% con il 30% di memoria sfruttata [fonte: S1005]. È un numero del 2022 con i prezzi Google; per i provider medi non verificato.
4. **Difendibile?** Poco: codice di ricerca aperto e Kove con brevetti (rischio non verificato).

**Il modo diverso:** nessuno trovato che non passi per il candidato A.

**Esito: candidato debole.** Serve RDMA (cioè schede, configurazione e switch lossless), c'è un concorrente con 20 anni di brevetti, e i dati sono per HPC e non per VPS. Non lo scarto da solo: lo assorbirei nel candidato A come opzione "se hai già RoCE".

### Candidato C — Aggregazione di più server in una sola macchina grande (stile TidalScale/ScaleMP)

**Cosa vendiamo e a chi:** un software che unisce più server su Ethernet in una sola VM enorme, per i clienti di un provider che vogliono una macchina con tanta RAM.

1. **Chi lo vende già:** nessuno oggi. Quattro aziende ci hanno provato e sono sparite o sono state assorbite. TidalScale aveva raccolto 43 M$ [fonte: S1004].
2. **Se lo fanno in casa?** No: è un hypervisor speciale.
3. **Chi paga:** pochi. "we have not heard of widespread deployments" [fonte: S1004].
4. **Difendibile?** Sì, tecnicamente difficilissimo, ma non adatto a un fondatore da solo e un hypervisor scritto da Claude [deduzione].

**Esito: debole.** Ha la storia commerciale contro: quattro tentativi finanziati sono finiti male [fonte: S1004]. Non lo uccido, ma non lo proporrei.

---

## 5. Sintesi diavolo / difensore

- **Diavolo.** Venti anni di tentativi dicono che la memoria tra server in solo software vuole RDMA, è lenta su TCP e allarga i guasti. I grandi hanno scelto compressione e SSD locali (Google, Meta) oppure CXL (Microsoft). Le aziende che la vendevano sono sparite, tranne Kove che vuole RDMA.
- **Difensore.** La RAM ferma è il 25–60% e nessuno vende una soluzione per i provider KVM medi. RXE e le pagine da 2 MB riducono il problema di RDMA. Il "modo diverso" (livello in più tra DRAM e NVMe, con copia sempre su NVMe) rende il guasto innocuo e si somma al candidato 1.
- **Cosa decide:** un test di latenza su 2 macchine (vedi candidato A). Senza quel test non si può dire né sì né no.

---

## 6. Cosa non ho potuto verificare

- Pagine ufficiali di Kove e MemVerge (bloccate). Il prezzo di Kove non è pubblico da nessuna parte che ho letto.
- Il testo dei brevetti Kove (patents.google.com bloccato): non so se coprono un pool KVM su TCP.
- Gli articoli originali Google far memory (ASPLOS'19) e Meta TMO (ASPLOS'22), su dl.acm.org bloccato. Ho usato LWN e il README.
- La rimozione di frontswap dal kernel ("mm: kill frontswap", 2023): vista solo nell'anteprima della ricerca.
- Se le patch "swap over NBD/NFS" di Gorman sono state fuse, e in che versione.
- Se TidalScale esiste ancora dopo il 2022.
- I round di ZeroPoint (solo anteprime; host non permessi).
- L'articolo Red Hat 7/2026 su Kove con RoCE (host non permesso).
- Quanti provider medi hanno schede RoCE, quanti usano SR-IOV/passthrough, quanta RAM tengono di riserva per l'HA: nessun dato pubblico trovato.
- Qualsiasi numero di mercato: non ne ho fatti. Prima serve la riga "cosa vendiamo e a chi", e ogni calcolo va fatto con un programma salvato.
- Se su TCP o RXE un fault da 2 MB servito dalla RAM remota batte l'NVMe locale: non esiste un dato pubblico per KVM. Serve il test.
