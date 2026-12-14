# S1 — Pool di memoria tra server, solo software: chi lo fa già

Data: 14/12/2026. Ricercatore: sottoagente S1. Nessun commit, nessun contatto.
**Versione 5**, dopo le revisioni esterne `revisione-S-giro1.md` ... `revisione-S-giro4.md`.
Le risposte ai rilievi, una per una, sono in `risposta-revisione-S-giro1.md` ... `risposta-revisione-S-giro4.md`.
Giro 5: corretti X in VM (55-59 µs, ritardo visibile) e Graph500 (rilievi G4-M1, G4-M2).

## Fonti

**Lette per intero (19 mie + 2 del giro precedente riaperte):**
S1002-infiniswap, S1003-pond, S1004-nextplat-tidalscale, S1005-hydra, S1006-edm-ethernet,
S1009-carbink, S1010-canvas, S1011-fastswap-gh, S1012-infiniswap-gh, S1013-pve-powerful-vm,
S1014-pve-dram-cost, S1019-memtrade (quasi tutto: saltate solo appendici), S1020-memexchange,
S1021-lwn-idle-reclaim, S1022-disagg-survey, S1023-lwn-tmo, S1024-senpai-readme,
S1025-lwn-swap-net, S1026-flexswap-kvm.
Riaperte dal ramo `origin/claude/agenti`: M2040-kove-hw-pr, A012-ieee-kove.

**Aggiunte nel giro 2 (rete aperta, lette tutte):**
- Kove: S4001 (home), S4002 (pagina del software), S4005 (FAQ), S4006 (Memory Tower), S4007 (soluzioni),
  S4008 (chi siamo), S4009 e S4010 (due notizie 2025).
- Brevetti Kove: S4004 (US 10,372,335 B2, PDF immagine: rivendicazioni lette a vista e trascritte nel file),
  S4011 (US 11,379,131 B2, idem), S4012 (testo della domanda US 2017/0147227 A1).
- MemVerge: S4003 (memverge.ai, sito attuale).
- TidalScale/HPE: S4014 (pagina MIT CSAIL di un seminario del fondatore), S4015 (ITPro).
- Kove contro AWS: S4016 (The Register, 2024).
- AIFM (TCP in user space): S4017. Kernel: R1005 (Swap Tiers), R1006 (swap_ops), dal revisore.
- Calcolo nuovo: `calcoli/S1_blocchi_rete_vs_nvme.py` e `.awk` (blocchi 4 KiB / 64 KiB / 2 MiB, due modi).

**Totale lette: 21 + 17 = 38.**

**Aggiunte nel giro 3 (lette):** R3007 (Micron 7450, dal revisore), S5002 (latenza dello stack TCP di Linux, SIGCOMM
2026), S5003 (Optane P5810X), S5004 (Kioxia CM6/CD6), S5005 (prova StorageReview di NVMe Gen5, 2026), S5007 (ublk).
Calcolo nuovo (in comune con S3): `calcoli/S3_pareggio_D.py` e `.awk`.

**Aggiunte nel giro 4 (lette):** R8001 (FluidMem, ICDCS 2020, dal revisore), S6001 (StarWind, NVMe-oF su TCP e RDMA,
4 KiB a coda 1; venditore). Calcolo nuovo (in comune con S3): `calcoli/S3_fluidmem_vm.py` e `.awk`.

**Ancora bloccate (rete):**
- S1007-google-farmem e S1008-meta-tmo: dl.acm.org risponde 403. Per Google ho usato S1021 (LWN); per Meta S1023 (LWN) e S1024 (README).
- S1016-lore-kill-frontswap: lore.kernel.org mostra una pagina anti-bot.
- patents.google.com risponde ancora 503 (S1017, S1018, R1007, riprovato nel giro 2). Ho preso i PDF dalla USPTO (S4004, S4011): sono immagini; le rivendicazioni le ho lette a vista.
- kove.com/sdm (indirizzo vecchio) dà 404: le pagine giuste sono S4002 e S4005.

Legenda: [fonte: ID] = fatto letto nella pagina. "(venditore)" = numero dichiarato da chi vende. [deduzione] = ragionamento mio. "non verificato" = visto solo nell'anteprima della ricerca o non controllato.

Controllo memo: in `docs/memos/` non c'è un memo sulla memoria in rete. Il giro precedente l'aveva scartata perché "serve hardware" (A-memoria.md sez. 7, M2-concorrenti-memoria.md).

---

## 1. Tabella dei progetti e prodotti

| Nome | Cosa fa davvero | Hardware speciale? | Stato | Clienti dichiarati | Soldi raccolti | Prezzo pubblico | Fonte |
|---|---|---|---|---|---|---|---|
| **Kove:SDM** | Memoria di altri server data ai processi e alle VM di un host. Tre componenti software: Management Console, "Kove Host Software", "XPD® Software that converts servers into memory targets" [S4005 r.40]. Fa anche "VM più grande dell'hypervisor": host da 64 GiB, VM da 512 GiB [S4005 r.36] | Server normali: "you do not need to purchase new or specialized servers" [S4005 r.122]. **Ma rete RDMA:** "data plane over InfiniBand", "you just need an RDMA compatible technology" [S4002 r.58, r.70; S4005 r.118]; RoCE "availability Q1-2025" [M2040 r.483], visto in un test "Oracle RoCE test environment" [S4010 r.95]. Vende anche le torri "Memory Tower 39i" (39 TiB su InfiniBand, server Viking/Sanmina) [S4006 r.35] | In vendita; consegne dal 2020 [S4008 r.86]. Azienda fondata nel 2003 [S4008] | **SWIFT** (caso di studio in home page; "partnership" dal 2021; "client" per IEEE Spectrum; risultato "60x" del venditore) [S4001 r.81-113; S4008 r.89; A012 r.174-176]. Argonne National Laboratory ("working with Kove for more than a decade") [S4001 r.60-64]. Red Hat e Computacenter sono partner, non clienti [A012; S4006] | Non trovato | Non pubblico: "licensing and subscription models", "contact us" [S4002 r.112-114] | [S4001-S4010], [M2040], [A012] |
| **MemVerge** | Oggi: "MemoryBox" e "MemMachine" (memoria per agenti AI). Nel menu resta "Memory Machine X for CXL" [S4003] | Sì, CXL (per il prodotto di memoria) | Ha cambiato direzione verso l'AI [S4003] | — | non verificato | — | [S4003] |
| **ZeroPoint** | Blocco IP di compressione memoria dentro i chip | Sì, silicio | Startup svedese. Serie A da 5 M€ nel 2024 (non verificato, solo anteprima della ricerca) | — | non verificato | — | solo ricerca |
| **TidalScale** (e prima ScaleMP, Virtual Iron, RNA Networks) | "HyperKernel": unisce più server Xeon su Ethernet in una sola macchina NUMA | No hardware speciale, ma solo Intel | ScaleMP comprata in silenzio da SAP (2021). Virtual Iron finita in Oracle, RNA Networks in Dell: "all gone" [S1004]. **TidalScale comprata da HPE nel dicembre 2022** [S4014 r.53-54; S4015 r.137] (due fonti secondarie; comunicato HPE e prezzo non trovati) | "we have not heard of widespread deployments" [S1004] | 43 M$ (TidalScale) | — | [S1004], [S4014], [S4015] |
| **Infiniswap** (Univ. Michigan, NSDI'17) | Swap remoto: un block device divide lo swap in "slab" sparsi nella RAM libera di altri server | Sì, RDMA obbligatorio ("requires a low-latency, RDMA network"), schede Mellanox | Prototipo di ricerca. Kernel 3.13/4.x, MLNX_OFED 3.2–4.1 | — | — | gratis (codice) | [fonte: S1002], [fonte: S1012] |
| **Fastswap** (Berkeley, EuroSys'20) | Swap remoto più veloce, patch del kernel | Sì: "We only support Mellanox NICs", kernel 4.11 | Prototipo | — | — | gratis | [fonte: S1011] |
| **Hydra** (FAST'22) | Swap remoto con erasure coding (k=8, r=2), latenza di pochi µs | Sì, RDMA (InfiniBand 56 Gbps) | Prototipo | — | — | gratis | [fonte: S1005] |
| **Canvas** (NSDI'23) | Isola swap, cache e RDMA per ogni cgroup quando più app usano lo swap remoto | Sì, RDMA | Prototipo. "took us 17 months to implement Canvas in Linux 5.5" | — | — | — | [fonte: S1010] |
| **Carbink** (Google + Harvard, OSDI'22) | Far memory a livello applicazione (puntatori "remotabili"), erasure coding | Sì: RMA one-sided sullo stack Google PonyExpress, NIC 50 Gbps | Prototipo di ricerca | — | — | — | [fonte: S1009] |
| **AIFM** (OSDI'20) | Far memory a livello applicazione su **TCP in user space** (DPDK, Shenango) | **No**: schede 25 GbE (ConnectX-4 Lx), niente RDMA | Prototipo di ricerca | — | — | — | [S4017 r.579-618] |
| **Memtrade** (SIGMETRICS'23) | Mercato della memoria: le VM prestano la RAM ferma, esposta come chiave-valore (Redis) | **No**: NIC da 10 Gb, niente RDMA | Ricerca. "We plan to open-source"; MemExchange dice che il codice non era pubblico | — | — | — | [fonte: S1019], [fonte: S1020] |
| **MemExchange** (arXiv 7/2026) | Memcached che prende pagine da altri tenant e altri server | RDMA (ConnectX-5 25 Gbps). Provato anche su RXE (RDMA software) e TCP | Ricerca. Codice su github AAMH/memcached (non aperto da me) | — | — | — | [fonte: S1020] |
| **Swap su rete nel kernel Linux** | Swap su filesystem di rete (NFS) e su disco di rete (NBD) | No | Swap su filesystem di rete: **nel kernel** ("the kernel gained the ability to swap to networked filesystems") [R1006 r.59-61, r.109-115]; versione non verificata. Patch originali di Mel Gorman (2011–2012) [S1025]. **Swap Tiers** (patch v5, LG, marzo 2026): livelli di swap "(e.g. NVMe, HDD, Network)" scelti per cgroup, provata con NBD [R1005 r.80-81, r.109-113]; fusione non verificata. **swap_ops**: interfaccia comune per i backend, forse in 7.3 [R1006 r.156-161] | — | — | gratis | [S1025], [R1005], [R1006] |
| **Google far memory** | Zswap: memoria compressa sulla stessa macchina, non remota | No | In produzione | Google | — | — | [fonte: S1021] (S1007 bloccata) |
| **Meta TMO / Senpai** | Sposta la memoria fredda su memoria compressa o SSD locale, guidato da PSI | No | In produzione a Meta. Gran parte nel kernel; Senpai è open source (GPL v2) | Meta | — | gratis | [fonte: S1023], [fonte: S1024] |
| **Microsoft Pond** | Pool di memoria con CXL tra pochi socket (fino a 16 nei conti) | Sì, CXL | Ricerca + emulazione. "Azure currently does not pool memory" | — | — | — | [fonte: S1003] |
| **Flexible Swapping (Huawei)** | Swap in spazio utente per VM KVM (userfaultfd, pagine da 2 MB, SPDK). Il backend può essere NVMe o RDMA | No per NVMe | Ricerca (arXiv 2024) | — | — | — | [fonte: S1026] |
| **Proxmox / OpenStack / QEMU** | Nessuna funzione nativa per unire CPU **e** RAM di più nodi in una sola VM | — | Staff Proxmox, a una domanda su una VM unica sopra più nodi: "I wouldn't know about any [hypervisor] that claims to interconnect CPU and RAM across physical server borders" [S1013 r.60-73]. Non è una risposta sullo swap remoto | — | — | — | [fonte: S1013] |

Non ho trovato prodotti commerciali per provider KVM che fanno pool di memoria su Ethernet/TCP senza RDMA. L'unico nome commerciale "software" è Kove, che usa server normali ma vuole RDMA (InfiniBand, RoCE in arrivo). [Una ricerca web non trova tutto: è un "non trovato", non un "non esiste".] Il kernel però sta aggiungendo da solo un livello di swap "rete" per cgroup (Swap Tiers) [R1005].

---

## 2. Perché i grandi non l'hanno fatto in software tra server (o l'hanno fatto in altro modo)

- **Microsoft (Azure).** Ha scelto CXL e non il software, per questi motivi scritti [fonte: S1003]:
  1. La compressione di memoria a livello di processo passa dai page fault, "which adds microseconds of latency" [S1003 r.29-31]. (Nel giro 1 l'avevo riferito allo swap: sbagliato.)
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
- **Storia commerciale.** La fonte S1004 dice che tre aziende di "aggregazione software" (ScaleMP, Virtual Iron, RNA Networks) "are all gone" (sparite o assorbite) [S1004 r.47]. La quarta, TidalScale, è stata comprata da HPE nel dicembre 2022 [S4014, S4015]: un'uscita per acquisizione, a condizioni non note. Nel giro 1 avevo scritto "quattro" citando S1004: la citazione era sbagliata.

[deduzione] I grandi hanno risolto il problema "memoria ferma" in casa, con compressione e SSD locali. Per la memoria tra server hanno puntato su CXL. Il software su rete normale è rimasto nella ricerca.

---

## 3. Numeri chiave sulla rete (tutti letti)

- **Latenza del solo tessuto di rete, a rete scarica** [fonte: S1006 r.759-790]: TCP/IP **in hardware su FPGA** 3,79 µs; RoCEv2 2,03 µs; Ethernet grezzo 1,11 µs. Attenzione: letture da **64 byte**, solo "data path latency" (niente software, niente connessioni). Non è il TCP del kernel e non è una pagina da 4 KB. A rete carica può crescere di "several orders of magnitude". Una DRAM locale sta intorno a 80–140 ns [fonte: S1022].
- **Memcached, GET servito dalla memoria remota** (ConnectX-5 25 Gbps) [fonte: S1020 r.500-514]: locale 22 µs; RDMA 31 µs (1,4×); RXE, cioè RDMA in software su UDP, 62 µs (2,8×); TCP 73 µs (3,3×, p99 115 µs). Attenzione: nel caso TCP c'è "an additional full Memcached hop" sul server che presta, quindi i 73 µs non sono solo il costo del TCP. Nelle scritture (SET) TCP fa 21 µs contro 26 µs di RXE.
- **TCP in user space** (AIFM, DPDK, 25 GbE): una lettura remota da 4 KiB costa 10,9 µs al p90, contro 6,9 µs di RDMA nello stesso test [S4017 r.877-887].
- **TCP del kernel senza contesa** (SIGCOMM 2026, 400 Gbit/s, kernel 5.10, 1 thread, messaggi da 64 B): media 12,9 µs, p99,9 19 µs; con 48 thread su un core il p99,9 sale a 1.139 µs [S5002 r.324-326, r.343]. Il "+51 µs" di MemExchange non è un minimo (c'è un salto memcached in più).
- **Riga comune S2/S3 sulla latenza (versione 5):** la soglia non è fissa: è la lettura di 4 KiB dell'NVMe **del cliente** (D), da ~5 µs (SSD tipo Optane, fuori produzione) a 60-120 µs (NVMe NAND da datacenter comuni) [S4017 r.219-221; S5005 r.228; R3007 r.169; S5004 r.49]. La rete va da ~11 µs (TCP fuori dal kernel) e 13-19 µs (TCP del kernel senza contesa) a ~500 µs e oltre sotto carico. FluidMem con RAMCloud fa 35-86 µs [S3015 r.528-538], ma su InfiniBand nativo e fuori dalla VM [R8001 r.321-327; S3015 r.555-560]: non è una prova "senza RDMA" (giro 4, rilievo G3-A1). **Una sola misura del TCP del kernel dentro una VM KVM** (FluidMem con Memcached su IP-su-InfiniBand, 2020): media 65,79 µs in VM [R8001 r.402], cioè X ≈ 55-59 µs per pagina (quota locale 25-30% [R8001 r.452-454]; è il ritardo che resta visibile nel percorso FluidMem con letture asincrone, non il tempo di rete [R8001 r.445-448]; giro 5, rilievo G4-M1) e 84-88 µs per page fault remoto, contro 139-142 µs dello swap su SSD locale nello stesso banco [calcolo `S3_fluidmem_vm`]. Fonti poche e vecchie. Dettagli in S2 sezione 1 e S3 sezione 3; calcolo del pareggio in `calcoli/S3_pareggio_D.py`/`.awk`.
- **Swap remoto contro SSD:**
  - Memtrade su TCP 10 Gb con interfaccia swap (cifrata, su Xen, SSD SATA) era *peggio* in quasi tutti i casi: latenza media 0,95–2,1× e p99 1,1–3,9×. Il motivo è lo "hypervisor swapping overhead". Gli autori: con RDMA "is likely to provide a performance benefit" [fonte: S1019; S2008 r.636-641].
  - Con un'interfaccia chiave-valore, invece, Memtrade su TCP batte l'SSD di 1,3–2,8× [fonte: S1019].
- **Infiniswap su RDMA** migliora il throughput di 4×–15,4× rispetto al disco, e di 0,94×–7,8× rispetto a nbdX (lo swap remoto di Mellanox su RDMA) [S2001 r.82-84: "4× (0.94×) to 15.4× (7.8×) over disk (Mellanox nbdX)"]. Quindi contro il disco è sempre meglio; lo 0,94× è contro nbdX. Il paragone è con il disco, non con l'NVMe locale di oggi [deduzione].
- **Blocchi grandi favoriscono l'NVMe, non la rete** [calcolo `S1_blocchi_rete_vs_nvme.py`, due modi]: 2 MiB passano sul filo in 1,68 ms a 10 GbE e 0,67 ms a 25 GbE; un NVMe da 5-5,6 GiB/s li legge in 0,37-0,42 ms. A 2 MiB la rete pareggia l'NVMe solo da circa 41-52 Gbit/s. A 4 KiB invece conta la latenza fissa: la rete vince se resta sotto la lettura dell'NVMe del cliente (25 µs nel calcolo S1; da ~5 a ~120 µs secondo il disco, riga comune), con qualsiasi banda da 2,2 Gbit/s in su.

---

## 4. Schede dei candidati di prodotto

### Candidato A — Memoria ferma del cluster Proxmox/KVM prestata come livello in più tra la DRAM locale e l'NVMe

**Cosa vendiamo e a chi:** un software che, in un cluster Proxmox/KVM di un provider medio, usa la RAM ferma degli altri nodi come livello di swap più veloce dell'NVMe e più lento della DRAM locale. Si appoggia su TCP (meglio fuori dal kernel) o su RoCE se le schede lo supportano. Lo vendiamo al provider che paga i server.

**Avvocato del diavolo (perché cade):**
1. **Chi lo vende già e quanto bene.** Non ho trovato nessun prodotto per KVM su TCP. Ma questa assenza ha una storia: tutti i sistemi trasparenti che funzionano (Infiniswap, Fastswap, Hydra, Canvas) vogliono RDMA, schede Mellanox e kernel vecchi [fonte: S1002, S1011, S1012, S1005, S1010]. L'unico commerciale (Kove) vuole RDMA, ha un cliente dichiarato grande (SWIFT) e fa già la "VM più grande del server" [S4001, S4005]. Delle aziende "software su Ethernet", tre sono sparite e una (TidalScale) è stata comprata da HPE [S1004, S4014].
2. **Su TCP del kernel il guadagno contro l'NVMe locale è incerto o negativo.** Memtrade-swap su TCP (Xen, cifrato) era peggio dell'SSD [fonte: S1019]. Lo swap del kernel aggiunge decine di µs [fonte: S1022]. Un page fault su NVMe in KVM già costa decine di µs: con 4 KB la parte VMEXIT è il 7,8% del totale [fonte: S1026]. Quindi la rete deve battere la lettura dell'NVMe del cliente (D): con un SSD tipo Optane (5-6 µs) il TCP del kernel non ce la fa in nessuna misura che ho; con un SSD da 20-30 µs ce la fa, come limite alto, il TCP del kernel senza contesa (12,9-19 µs, ma per 64 B [S5002]); a 4 KiB le misure che ho stanno al limite o sopra (34 µs in tutto su NVMe-oF/TCP [S6001], 55-59 µs in VM [R8001]); con un NVMe comune (60-120 µs) ce la fanno tutte e due, ma sotto carico il TCP del kernel sale a centinaia di µs [S5002; deduzione, da misurare]. (Giro 4, rilievo G3-M1: prima scrivevo "5-30 µs ... in nessuna misura", ma 12,9 µs sta sotto 25-30.)
3. **I clienti se lo fanno in casa?** Il provider medio ha già zram/zswap e KSM gratis nel kernel. Google e Meta, con budget enormi, hanno scelto compressione e SSD locali, non la rete [fonte: S1021, S1023].
4. **Rischio guasti e sicurezza:**
   - Se cade il nodo che presta, la VM si blocca o perde pagine, a meno di avere copie o erasure coding [fonte: S1002, S1005].
   - Proxmox usa proprio la RAM di riserva per l'HA: al guasto di un nodo le VM ripartono sugli altri [fonte: S1014]. Quindi quella RAM va liberata *subito* proprio nel momento peggiore.
   - Mettere pagine di un cliente nella RAM di un altro nodo pone un problema di sicurezza [fonte: S1022].
5. **SR-IOV e memoria fissata.** Le VM con passthrough o SR-IOV non si possono swappare [fonte: S1003]. Una parte delle VM è quindi esclusa (quanta, presso i provider medi: non verificato).
6. **Difendibile contro "lo rifaccio con Claude e open source"? Meno di quanto pensavo nel giro 1.** Il codice di Infiniswap, Fastswap e Hydra è pubblico. Lo swap su filesystem di rete è già nel kernel [R1006 r.59-61]; il kernel sta aggiungendo Swap Tiers, cioè un livello "Network" scelto per cgroup (quindi per VM) [R1005 r.80-81, r.150-158], e un'interfaccia comune per i backend (swap_ops) [R1006]. Un admin bravo può già mettere uno swap su NBD verso un altro nodo; con Swap Tiers potrà farlo per singola VM [deduzione, non provato]. Quello che resterebbe nostro: le regole (cosa mandare in rete, quando restituire la RAM, sicurezza) e un percorso TCP fuori dal kernel, se il test dice che serve.
7. **Brevetti Kove (letti nel giro 2; lettura mia, non parere legale).**
   - **US 10,372,335 B2 "External memory for virtualization"** [S4004, trascrizione nel file; testo della domanda S4012 r.2263-2318]. Le rivendicazioni indipendenti 1, 13 e 23 richiedono un accesso "client-side memory access in which a communication interface of the memory appliance is configured to access the external primary memory", cioè la lettura fatta dalla **scheda di rete** del server che presta, senza la sua CPU (la descrizione dice "may bypass the processor ... For example ... RDMA" [S4012 r.755-771]). Un pool su TCP dove un programma sul server che presta copia le pagine sembra fuori da queste; un pool su RoCE/RDMA no. **Limite (giro 3, rilievo R-B5):** la descrizione è più larga di RDMA: RDMA è "for example", e "alternatively ... any other protocol and/or interconnect that may be used for accessing memory" [S4012 r.757-775]; l'accesso è "independent of the processor" se il trasferimento lo esegue la scheda o un controller DMA, anche se il processore lo avvia [S4012 r.796-812]. Un server TCP con invio **zero-copy** (la scheda legge le pagine via DMA) potrebbe rientrarci; con copia normale nel buffer del socket mi sembra di no. Lettura mia, non parere legale.
   - **Ma le rivendicazioni 18 e 19 non chiedono RDMA:** descrivono un metodo per "limiting local primary memory usage": memoria "backed by a file", strutture per pagina in RAM locale, togliere la voce dalla tabella delle pagine, svuotare la TLB, segnare la pagina "dirty" e scriverla sul file. La 18 è per una "virtualization instance", la 19 è generica. A me sembra molto vicino a quello che fa qualsiasi sistema che pagina memoria su file (compreso il candidato 1 se usa file mappati) [deduzione]. Non so se esiste arte anteriore che le invalida (Linux faceva cose simili prima del 2014: non verificato) né lo stato legale (Google Patents 503).
   - **US 11,379,131 B2 "Paging of external memory"** (concesso il 5/7/2022) [S4011, trascrizione nel file]: le indipendenti 1, 7 e 17 richiedono di "register the virtual address with the communication interface" del server che presta, cioè la registrazione di memoria tipica di RDMA. Un pool TCP senza registrazione sulla scheda sembra fuori; uno su RoCE no.
   - **Kove fa valere i brevetti:** nel 2024 una giuria ha condannato AWS a pagare 525 M$ per tre brevetti di storage distribuito (altri brevetti, non questi); AWS ha detto che farà appello [S4008 r.91; S4016 r.102-113, r.132].
   - Conseguenza: il rischio brevetti **non è chiuso**. Su RDMA/RoCE è alto; su TCP con copia fatta dal software è più basso; le rivendicazioni 18-19 del primo brevetto vanno guardate anche per il candidato 1. Niente esperti pagati: resta un rischio dichiarato, da rivedere leggendo l'arte anteriore.

**Difensore (perché tiene):**
1. **La memoria ferma è tanta e misurata, ma va divisa in due:**
   - **RAM bloccata** (non affittata perché i core sono finiti; è quella che un pool può prestare): Azure 3–27% al 95° percentile, con casi fino al 36% [S1003 r.317-318]; "up to 25% ... as more cores become allocated" [S1003 r.22-25].
   - **RAM affittata ma inattiva** (la recuperano i livelli locali, il candidato 1, non il pool): circa il 50% delle VM tocca meno di metà della RAM che affitta [S1003]; Google circa il 32% di memoria inattiva [S1021]; utilizzo 40–60% negli iperscalatori [S1022].
   - **Riserva HA di Proxmox**: ferma per costruzione (1,5× la RAM delle VM su 3 nodi, 2× su 2 nodi) [fonte: S1014]: prestabile solo se si restituisce subito.
2. **Nessun concorrente diretto trovato** per provider KVM medi su rete normale: Kove punta a HPC/finanza/AI con InfiniBand e torri dedicate [S4002, S4006, S4007]; la sua pagina "Enterprise & Cloud Providers" esiste [S4007] ma senza clienti di hosting nominati. Lo staff Proxmox, a una domanda su CPU **e** RAM unite tra nodi, dice di non conoscere nulla [S1013]: non è una risposta sullo swap remoto.
3. **RDMA non è più un requisito assoluto:**
   - TCP fuori dal kernel (DPDK) legge 4 KiB remoti in 10,9 µs al p90 su schede normali da 25 GbE, quasi come RDMA (6,9 µs) [S4017 r.877-887]; ma è un oggetto in una libreria, senza page fault, e per una VM servirebbe userfaultfd. Il TCP del kernel senza contesa fa 12,9 µs per 64 B [S5002]. Tutti e due stanno sotto la lettura di un NVMe comune (60-90 µs [S5005 r.228; R3007]), non sotto quella di un SSD tipo Optane (5-6 µs).
   - **Il TCP del kernel dentro una VM KVM ha già battuto un SSD locale** in un banco del 2020: FluidMem con Memcached su IP-su-InfiniBand, 84-88 µs per page fault remoto contro 139-142 µs dello swap su SSD (127-129 se lo swap ha meno DRAM per i dati, rilievo G4-B5) [R8001 r.402, r.434; calcolo `S3_fluidmem_vm`]. In Graph500 FluidMem con Memcached vince anche, ma la fonte lo attribuisce alle pagine del kernel tolte dalla DRAM, non alla rete ("primarily because FluidMem allows more unused kernel pages to be removed from DRAM" [R8001 r.511-519]; giro 5, rilievo G4-M2): è un argomento per il modo (gestione fine delle pagine, tipo FluidMem), non per il TCP. Limiti: un solo banco, vecchio, schede InfiniBand, SSD di modello ignoto; contro RDMA (NVMe-oF, 52-56 µs) ha perso.
   - RXE (RDMA software) dà 62 µs contro 73 µs del TCP e gira su schede normali [fonte: S1020].
   - Le ConnectX-5 a 25 Gbps sono le schede usate nei test di MemExchange [fonte: S1020]. Se i provider medi le abbiano già: non verificato. Hetzner affitta schede e switch da 25 GbE [S4018].
   - In userspace con userfaultfd e pagine da 2 MB, il costo software di un fault 2 MB è solo il 4,2% [fonte: S1026]. **Ma** un fault da 2 MB costa circa 11 volte uno da 4 KB (porta però 512 volte i dati) [S1026 r.662-663], e a 2 MB conta la banda: la rete batte l'NVMe solo da circa 41-52 Gbit/s [calcolo S1, due modi]. Nel giro 1 avevo scritto che a 2 MB "TCP pesa meno": vero per la latenza fissa, ma a 2 MB vince l'NVMe su 10 e 25 GbE.
4. **Il prezzo della DRAM pesa.** C'è chi progetta cluster "given the current DRAM shortage" [fonte: S1014]. Hetzner affitta 64 GB di DDR5 Reg. ECC a 119 €/mese, cioè 1,86 €/GB-mese [S4018 r.110-112].
5. **Il kernel porta pezzi gratis** (stesso fatto del punto 6 del diavolo, visto dall'altra parte): Swap Tiers con livello di rete per cgroup e swap_ops rendono più facile costruirlo [R1005, R1006].

**Il modo diverso (stile Olix):** non vendere "memoria remota" come prodotto a sé. Vendere un livello in più dentro il tiering del candidato 1 (DRAM → *RAM ferma di un altro nodo* → NVMe). Poche regole:
- solo pagine fredde, a blocchi **piccoli (4-64 KiB)** su reti da 10-25 GbE; blocchi da 2 MB solo con reti da almeno 50 GbE [calcolo S1]; sempre con una copia anche su NVMe;
- se il nodo che presta serve la RAM (failover HA), le pagine si buttano e si rileggono da NVMe;
- nessuna promessa di latenza, solo "meno letture da NVMe";
- usare Swap Tiers (se fusa) per scegliere il livello per VM invece di scriverlo da zero.

Così il guasto remoto non è mai fatale [deduzione]. Il risparmio si misura come "meno RAM comprata a parità di prestazioni", coerente con la vendita a percentuale del risparmio.

**Esito: candidato debole, NON scartato** (la decisione spetta a Mirko). Perché debole: nessuna misura con TCP del kernel su Ethernet e NVMe moderno; l'unica misura in VM con TCP del kernel è vecchia e su IP-su-InfiniBand [R8001]; Memtrade-swap su TCP (Xen, cifrato) va contro [fonte: S1019]; il kernel sta rendendo il pezzo base una funzione standard; i brevetti Kove sono un rischio aperto. Perché non lo scarto: il mercato per i provider KVM medi resta vuoto, la RAM bloccata è misurata (Azure), e con gli NVMe da datacenter comuni (60-120 µs) l'asticella è più alta di come la scrivevo nel giro 2: la passano un TCP fuori dal kernel a ~11 µs [S4017], il TCP del kernel senza contesa [S5002] e anche l'unica misura del TCP del kernel in VM (55-59 µs, ritardo visibile [R8001]; con un NVMe da 60 µs al limite), che in quel banco ha battuto lo swap su SSD (calcoli `S3_pareggio_D`, `S3_fluidmem_vm`). (Nel giro 3 mettevo qui anche FluidMem con RAMCloud: è su InfiniBand nativo, tolto, rilievo G3-A1.) Con SSD da 20-30 µs passano, come limite alto, RDMA, il TCP in user space e il TCP del kernel senza contesa; con SSD tipo Optane solo RDMA. **Prossimo passo possibile (serve il "sì" di Mirko):** un test su 2 macchine che confronti un page fault servito da NVMe locale, da RAM remota via TCP del kernel (NBD) e, se possibile, via TCP fuori dal kernel o RXE, **a 4 KiB, 64 KiB e 2 MiB**, misurando **anche la lettura a 4 KiB dell'NVMe del provider** (coda 1 e sotto carico), che decide dove sta l'asticella. Riferimento da battere per il TCP del kernel in VM: 65,79 µs di media con un quarto di accessi locali, cioè circa 84-88 µs per page fault remoto [R8001 r.402] (con pmbench, come lì, per poter confrontare).

### Candidato B — Pool di memoria remota "stile Kove" su RDMA per provider medi

**Cosa vendiamo e a chi:** un software che dà alle VM di un provider medio la RAM di altri server via RoCE, come fa Kove, ma per Proxmox/OpenStack.

1. **Chi lo vende già:** Kove, sul mercato dal 2003, consegne dal 2020, su InfiniBand e RoCE in prova [S4005, S4008, S4010]; cliente dichiarato SWIFT [S4001]; integrato con Red Hat [S4002]. In più ci sono i prototipi open source [fonte: S1002, S1005, S1010].
2. **Se lo fanno in casa?** I grandi no: Microsoft sceglie CXL [fonte: S1003], Google e Meta la compressione locale [fonte: S1021, S1023]. I provider medi: non verificato.
3. **Chi paga e quanto:** il provider. Il prezzo di Kove non è pubblico (licenza o abbonamento) [S4002 r.112-114]. Hydra stima che RDMA costi 970 $ per macchina in 3 anni e faccia risparmiare il 6,3% con il 30% di memoria sfruttata [fonte: S1005]. È un numero del 2022 con i prezzi Google; per i provider medi non verificato.
4. **Difendibile?** Poco: codice di ricerca aperto, e Kove ha brevetti che richiedono proprio l'accesso fatto dalla scheda di rete (RDMA) [S4004, S4011] e li fa valere [S4016].

**Il modo diverso:** nessuno trovato che non passi per il candidato A.

**Esito: candidato debole.** Serve RDMA (cioè schede, configurazione e switch lossless), c'è un concorrente con 20 anni di storia e brevetti scritti proprio per l'accesso RDMA, e i dati sono per HPC e non per VPS. Non lo scarto da solo: lo assorbirei nel candidato A come opzione "se hai già RoCE", sapendo che è la parte più esposta ai brevetti.

### Candidato C — Aggregazione di più server in una sola macchina grande (stile TidalScale/ScaleMP)

**Cosa vendiamo e a chi:** un software che unisce più server su Ethernet in una sola VM enorme, per i clienti di un provider che vogliono una macchina con tanta RAM.

1. **Chi lo vende già:** nessuna azienda indipendente oggi. Tre ci hanno provato e "are all gone" [S1004]; TidalScale (43 M$ raccolti) è stata comprata da HPE nel dicembre 2022 [S4014, S4015]. Se HPE la venda ancora: non verificato. Kove fa la parte "RAM più grande del server" (non la CPU) su InfiniBand [S4005 r.36].
2. **Se lo fanno in casa?** No: è un hypervisor speciale.
3. **Chi paga:** pochi. "we have not heard of widespread deployments" [fonte: S1004].
4. **Difendibile?** Sì, tecnicamente difficilissimo, ma non adatto a un fondatore da solo e un hypervisor scritto da Claude [deduzione].

**Esito: debole.** Ha la storia commerciale contro: nessun prodotto indipendente è rimasto sul mercato (tre spariti o assorbiti, uno comprato da HPE a condizioni non note) [S1004, S4014]. Non lo uccido, ma non lo proporrei.

---

## 5. Sintesi diavolo / difensore

- **Diavolo.** Venti anni di tentativi dicono che la memoria tra server in solo software vuole RDMA, è lenta su TCP del kernel e allarga i guasti. I grandi hanno scelto compressione e SSD locali (Google, Meta) oppure CXL (Microsoft). Le aziende che la vendevano sono sparite o state comprate, tranne Kove che vuole RDMA e ha brevetti. Il kernel sta aggiungendo da solo il livello di swap "rete".
- **Difensore.** La RAM **bloccata** (prestabile) è 3-27% al p95 in Azure; quella inattiva (32-60%) la prendono i livelli locali. Nessuno vende una soluzione per i provider KVM medi su rete normale. Un TCP fuori dal kernel è già misurato a ~11 µs per 4 KiB e il TCP del kernel senza contesa a ~13 µs per 64 B: sotto un NVMe comune (60-120 µs), non sotto un SSD tipo Optane. Dentro una VM il TCP del kernel (IP-su-InfiniBand, 2020) ha battuto lo swap su SSD locale [R8001]. Il "modo diverso" (livello in più tra DRAM e NVMe, blocchi piccoli, copia sempre su NVMe) rende il guasto innocuo e si somma al candidato 1.
- **Cosa decide:** un test di latenza su 2 macchine (vedi candidato A), a 4 KiB, 64 KiB e 2 MiB, con la lettura dell'NVMe del provider misurata insieme alla rete. Senza quel test non si può dire né sì né no.

---

## 6. Cosa non ho potuto verificare

- Il prezzo di Kove: non pubblico ("contact us").
- Lo stato legale dei brevetti Kove e se esiste arte anteriore che invalida le rivendicazioni 18-19 di US 10,372,335 (Google Patents 503; niente esperti pagati). Le rivendicazioni le ho lette a vista da PDF immagine: la trascrizione è mia.
- Gli articoli originali Google far memory (ASPLOS'19) e Meta TMO (ASPLOS'22), su dl.acm.org bloccato. Ho usato LWN e il README.
- La rimozione di frontswap dal kernel ("mm: kill frontswap", 2023): vista solo nell'anteprima della ricerca.
- Da quale versione il kernel fa swap su filesystem di rete; se Swap Tiers e swap_ops sono stati fusi.
- Se HPE venda ancora la tecnologia TidalScale; prezzo e condizioni dell'acquisto (solo due fonti secondarie).
- I round di ZeroPoint (solo anteprime; host non permessi).
- L'articolo Red Hat 7/2026 su Kove con RoCE (host non permesso).
- Quanti provider medi hanno schede RoCE, quanti usano SR-IOV/passthrough, quanta RAM tengono di riserva per l'HA: nessun dato pubblico trovato.
- Qualsiasi numero di mercato: non ne ho fatti. Prima serve la riga "cosa vendiamo e a chi", e ogni calcolo va fatto con un programma salvato.
- Se su TCP (del kernel o fuori dal kernel) o RXE, **su Ethernet e con un NVMe moderno**, un fault servito dalla RAM remota batte l'NVMe locale su KVM: nessun dato pubblico trovato. L'unico dato in VM è del 2020, su IP-su-InfiniBand e contro un SSD di modello ignoto [R8001]. Serve il test.
- Quale NVMe (e con quale latenza di lettura) usano i provider medi: non verificato.
