# Y1 — AMD MEXT, pool di RAM in rete e configurazioni Linux: cosa resta di diverso per noi

Data: 14/12/2026. Ricercatore: sottoagente Y1. Nessun commit, nessun contatto, nessuna registrazione, nessuna spesa.
Idea esaminata: software per provider di VPS (KVM/Proxmox) che sposta la memoria fredda delle VM su NVMe locale e/o
nella RAM libera dei server vicini, così ogni server ospita più VM. Prezzo: pilot fisso, poi % della RAM risparmiata.

## Fonti

**Lette per intero (25):** RV001 (pagina AMD MEXT), RV002 (The Next Platform 29/6/2026), Y1001 (guida di installazione
MEXT v1.2, ottobre 2026), Y1002 (product brief), Y1003 (white paper Azure), Y1004 (white paper agentic AI), Y1007 (NAND
Research, 10/4/2026), Y1008 (The Register, 11/11/2026), Y1011 (TrendForce), Y1012 (Wccftech, comunicato AMD), Y1014
(slide SNIA SDC25 di Smerdon), Y1015 (XPU.pub 2025, articolo sponsorizzato da MEXT), Y1016 (Crypto Briefing 11/11/2026),
Y1018 (BriefGlance, lancio 7/4/2026), Y1019 (mext.ai: oggi è la stessa pagina di RV001, controllato con `diff`), Y1023
(comunicato Kove, 12/9/2025), Y1026 (wiki Proxmox, Dynamic Memory Management), Y1027 (kernel, zswap), Y1031 (README
memtierd di Intel), Y1034 (LWN, RFC swap a code di priorità, 27/10/2026), Y1035 (LKML, swap tiers v10, 23/7/2026),
Y1009 (pagina SNIA sbagliata: sessione Micron, non Smerdon), Y1024 (SiliconANGLE: parla di Aria Networks, non
pertinente), Y1037 (pagina Hetzner Cloud: i piani non mostrano la RAM nel testo, inutile).
**Lette nel corpo (menu e link laterali saltati, controllati a occhio):** Y1010 (blog AMD sull'acquisto: r.1-299 solo
menu), Y1013 (elenco sessioni SDC 2025), Y1021 (The Register 10/12/2026, Panmnesia), Y1022 (The Register 10/5/2026,
"memory godboxes"), Y1028 (kernel, DAMON_RECLAIM: r.1-74 solo menu).
**Lette in parte (dichiarato):** Y1030 (pagina Roadmap di Proxmox, 10.617 righe: letta per intero la sezione "Roadmap"
r.719-815 e le righe sulla memoria delle note 8.4-9.3), Y1032 (cgroup v2: solo la parte memoria r.1060-1140 e
r.1420-1500), Y1033 (DAMON usage: solo azioni e filtri, r.715-760 e r.1085-1130).
**Bloccate (7):** Y1005 e Y1006 (slide FMS 2025 di Smerdon: timeout dopo 60 s), Y1017 (brevetto USPTO 12131065: PDF
immagine, 0 parole; non so se è di MEXT), Y1020 (rapporto IDC su MEXT: HTTP 404), Y1025 (Fierce Network su Kove: 403),
Y1029 (github.com/intel/memtierd: 403, preso il README grezzo come Y1031), Y1036 e Y1038 (comunicato di lancio MEXT su
Raptor e AiThority: 403; lo stesso comunicato è riassunto in Y1018).
**Totale file: 40** (2 RV già presenti + 38 Y1 scaricati; 25 letti per intero, 5 nel corpo, 3 in parte, 7 bloccati; Y1009, Y1024, Y1037 non pertinenti).
**Calcolo:** `calcoli/Y1_prezzi_mext.py` (formule) e `calcoli/Y1_prezzi_mext.awk` (ricerca per passi, metodo
indipendente); uscite `Y1_prezzi_mext.out` e `Y1_prezzi_mext_awk.out`, uguali entro 0,01.

Legenda: [fonte: ID r.N] = letto da me; "(venditore)" = numero di chi vende, non verificabile; [deduzione] = mio
ragionamento; "non trovato dopo N ricerche" = cercato e non trovato (non vuol dire che non esiste).
Nota: il memo `memo-14-12-riferimento.md` aveva già molte di queste risposte (fonti K2030, K2031, M2006). Qui le ho
**rifatte con fonti nuove e indipendenti**; dove coincidono lo dico, dove aggiungo qualcosa lo segno come "nuovo".

---

## Cosa vendiamo e a chi (riga del mercato)

Un software installato sugli host KVM/Proxmox di un provider di VPS che toglie dalla RAM le pagine fredde delle VM
(verso NVMe locale e/o RAM libera di altri host) e così fa entrare più VM per host; lo compra il provider che paga i
server. Si contano solo i provider di VPS/hosting su KVM. Questo file non fa numeri di mercato.

---

## Domanda 1 — AMD MEXT

### 1a. Gira su Intel Xeon o solo AMD EPYC (oggi)?

**Oggi solo AMD, per le fonti ufficiali e la stampa. Prima dell'acquisto anche Intel e ARM.**
- Guida ufficiale v1.2 (8/10/2026), requisiti CPU: "AMD EPYC 7003 Series processors (or newer)" e "AMD Ryzen
  Threadripper 5000 Series processors (or newer)"; servono i flag avx e constant_tsc [Y1001 r.123-128]. Nessuna CPU
  Intel nell'elenco. Attenzione: la stessa guida, nella panoramica, scrive anche "works with any configuration ... with
  any processor" [Y1001 r.111-112]. Le due frasi si contraddicono; vale il requisito scritto [deduzione].
- The Register, 11/11/2026: "The software, we're told, will be exclusive to AMD hardware and will be offered as a
  license sold through OEM partners" [Y1008].
- Prima dell'acquisto: slide SDC 2025 di Smerdon, "Intel, AMD, or ARM Processors" [Y1014]; The Next Platform (giugno
  2026): "only works with Linux systems using X86 or Arm CPUs" e si chiedeva se AMD l'avrebbe chiuso agli Intel [RV002].
  NAND Research (aprile 2026): "runs on standard x86 infrastructure" [Y1007]. **Nuovo:** la chiusura agli Intel è
  avvenuta dopo l'acquisto (giugno → novembre 2026).
- Non verificato: se il binario si rifiuti davvero di partire su Intel (non l'ho provato, non ho il pacchetto: lo dà
  solo il rappresentante AMD [Y1001 cap. 5]).

### 1b. Funziona lato host su KVM/Proxmox o solo dentro il sistema operativo?

**Solo dentro il sistema operativo (nella VM ospite), non nell'hypervisor.**
- "For virtualized environments, MEXT is deployed at the guest operating system level and not at the hypervisor
  level" [Y1001 r.213-214]. Uguale a quanto già scritto nel memo da M2006.
- Requisiti per ogni installazione [Y1001 cap. 2]: 8+ core o vCPU; **64 GB+ di DRAM**; un SSD NVMe **non usato e non
  montato**, visto dal sistema come NVMe nativo (es. /dev/nvme1n1); **nessuno swap su disco configurato**; Secure Boot
  spento; nelle VM la CPU virtuale va messa a tipo "host".
- Sistemi supportati: RHEL, Oracle Linux (solo kernel RHCK), SLES, Ubuntu [Y1001 tab. 2]. **Debian e Proxmox non sono
  nella tabella** (la pagina prodotto cita Debian [RV001], la guida no). Quindi installarlo sull'host Proxmox (kernel
  Proxmox su Debian) è fuori dal supportato [deduzione dalle due fonti].
- The Next Platform dice che funziona "on bare metal machines as well as those that have workloads orchestrated by
  virtual machine hypervisors" [RV002]: si riferisce alle VM come ambiente dove gira, non a una gestione dall'host
  [deduzione, confermata da Y1001].
- Le prove pubblicate sono su una sola grande VM (Azure HX, 1,4 TB di DRAM, Hyper-V) o su macchine fisiche [Y1003,
  Y1004, Y1002]. Nel test Azure il kernel è "Linux 6.17.13-mextpcihv" [Y1003]: sembra un kernel preparato apposta per
  Hyper-V, non uno di serie [deduzione, non verificato].

### 1c. Serve un core per VM?

**Sì: due core per ogni installazione (quindi per ogni VM in cui lo metti).**
- FAQ AMD: "AMD MEXT requires two CPU cores: one for the AI Engine and one for the daemon" [RV001 r.399].
- Test Azure: "174 schedulable CPUs and 2 CPUs reserved for MEXT" [Y1003].
- The Register: "in virtualized environments, the software requires one core per VM or VPC, so the overhead scales
  with virtualization" (AMD non aveva ancora chiarito) [Y1008]. La guida dice che il motore AI gira "on a single CPU
  core" [Y1001 r.243]. Le fonti dicono 1 o 2 core per istanza; il punto comune è che il costo cresce col numero di VM.

### 1d. Prezzo attuale e come si compra

- **Prima dell'acquisto:** abbonamento a **3,99 $ per GB all'anno** [RV002; Y1018] (venditore), cioè 0,33 $/GB-mese
  [calcolo Y1, due modi]. Coincide con K2035 del memo.
- **Prezzo implicito nelle slide SDC 2025** (tabella AWS, colonna "MEXT Revenue Approximate"): 160 $/mese per 256 GB,
  325 per 512, 650 per 1 TB, 2.600 per 4 TB [Y1014] → **7,50-7,62 $/GB-anno** se diviso sulla memoria totale [calcolo
  Y1, due modi]. Non so su quale base contassero (memoria totale o solo la parte su flash): è un dato vecchio (settembre
  2025) e diverso da 3,99.
- **Oggi (dopo AMD):** prezzo non pubblico; non trovato dopo 3 ricerche. Come si compra: "license sold through OEM
  partners"; fase 1 = rendere i sistemi "Mext ready" con OEM "like HPE"; fase 2 = vendere licenze e spedire EPYC con
  RAM View preinstallato [Y1008]. Prova di valutazione: "work with your AMD Sales representative" / "no-cost
  proof-of-concept" [RV001; Y1002]. Su HPE o Dell: nessuna pagina HPE/Dell su MEXT trovata dopo 1 ricerca (il nome HPE
  viene solo da Y1008).
- Caso interno AMD (venditore): 58 TB in più per circa 601.000 $ contro 3,3 M$ di DRAM → **risparmio 82%**, cioè circa
  10,4 $/GB con MEXT contro 56,9 $/GB di DRAM equivalente [Y1016; calcolo Y1, due modi]. Y1016 dice "86 to 145 hosts".

### 1e. Clienti pubblici; venduto a provider VPS/hosting?

- Numeri del venditore: "initial 145 systems", circa 5 M$ di DRAM evitata [Y1008].
- Clienti senza nome: "a premier Hollywood studio" (prova con MoonRay di DreamWorks), "one of the world's leading chip
  manufacturers" (EDA), giochi [Y1018]; "big banks and hedge funds" [RV002]; rendering, EDA, giochi [Y1007]. Nessun nome
  di cliente pagante pubblico (l'unico nome è AMD stessa [Y1016]).
- Carichi indicati: EDA, media, AI agentica, database e analytics [RV001; Y1002]; "needing over 64GB of DRAM" [RV001].
- **Provider VPS/hosting: non trovato dopo 3 ricerche** (risultati: casi AMD/Supermicro di hosting senza MEXT, articoli
  pubblicitari di hosting.com senza MEXT). NAND Research nota che per il cloud "provider-native tooling may reduce the
  need" [Y1007].

### 1f. MEXT fa o annuncia un pool di RAM tra server in rete?

**Non trovato dopo 3 ricerche e lettura di RV002, Y1001-Y1004, Y1008, Y1014.** MEXT usa solo un NVMe locale ("There
are no network or firewall requirements" [RV001 r.401]). Smerdon cita il pooling solo come obiettivo comune ("It's what
everybody was trying to do CXL, increase DRAM utilization through pooling. There are, however, a lot of ways you can do
that" [RV002]). **Rischio da segnalare [deduzione]:** il gruppo MEXT viene in gran parte da TidalScale (che univa più
server su Ethernet) e il capo scientifico è Carl Waldspurger (memoria in ESX e DRS di VMware) [RV002; Y1014]: sanno
fare sia la memoria tra server sia la gestione dall'hypervisor. Oggi non lo vendono.

---

## Domanda 2 — Pool di RAM tra server via rete (TCP/RDMA) senza CXL: chi lo vende

| Nome | Cosa fa | Rete | Prezzo | Clienti | Adatto ai provider VPS? | Fonte |
|---|---|---|---|---|---|---|
| **Kove:SDM** | Memoria di altri server data ai processi/VM; "runs on any x86 hardware supported by Linux", "without application or code changes" (venditore) | RDMA (InfiniBand; RoCE in prova) [S1 da S4002, S4005, M2040] | non pubblico [S1] | SWIFT, Argonne [S1]; prova Redis/Valkey su Oracle Cloud nel 2025 (venditore: GET al p50 42% più veloce con 5x di memoria) [Y1023] | Non trovato nessun cliente di hosting (punta a HPC, finanza, AI) [S1; Y1023] | [Y1023], [S1] |
| **MemVerge** | Oggi soprattutto memoria per agenti AI; "Memory Machine X for CXL" resta in listino | CXL (hardware) | non trovato | — | No: richiede CXL | [S1 da S4003]; 1 ricerca, nessuna fonte nuova letta |
| **Liqid, UnifabriX, Panmnesia (+ One Stop Systems)** | Scatole di memoria condivisa ("memory godboxes"): Liqid fino a 100 TB a 32 host; UnifabriX Max a 16+ sistemi; PanSwitch 256 linee CXL 3.2 | **CXL**, hardware | non trovato | — | No: hardware CXL (le CPU con switch CXL 3.x arrivano ora: Venice EPYC dal Q3 2026, Intel nel 2027) | [Y1022], [Y1021] |
| **AMD MEXT** | Solo NVMe locale, niente rete | — | vedi 1d | vedi 1e | Vedi sopra | [RV001], [Y1001] |
| **Prototipi di ricerca** (Infiniswap, Fastswap, Hydra, AIFM, Memtrade, MemExchange, FluidMem) | Swap remoto o far memory | quasi tutti RDMA; AIFM e Memtrade su TCP | gratis | — | Non sono prodotti | [S1, S2] |

**Risposta:** come prodotto, l'unico pool di RAM tra server senza CXL che ho trovato è Kove:SDM, e vuole RDMA; non ho
trovato prodotti su TCP/Ethernet normale né clienti di hosting (5 ricerche in questo giro, più quelle di S1). Tutti i
prodotti nuovi del 2026 (Liqid, UnifabriX, Panmnesia) sono **hardware CXL**. MEXT non lo fa e non lo annuncia (1f).

---

## Domanda 3 — Cosa ha già un provider KVM/Proxmox con la sola configurazione

| Strumento | Cosa fa | Per singola VM? | Fonte |
|---|---|---|---|
| **KSM** | Unisce le pagine uguali tra VM; in Proxmox dalla 1.5, parte da sola sopra l'80% di RAM usata; da 9.1 si può spegnere per VM | sì (spegnere) | [Y1026; Y1030 r.2759-2763] |
| **Ballooning automatico** | La VM restituisce RAM all'host; obiettivo configurabile per nodo (prima fisso all'80%). **Non funziona con PCI passthrough/vGPU** | sì | [Y1026; Y1030 r.4150-4154] |
| **Swap + zswap sull'host** | zswap comprime in RAM le pagine in uscita, poi le scrive sul disco di swap; "Overcommitted guests ... can dramatically reduce their swap I/O pressure" | sì, per cgroup: `memory.swap.max`, `memory.zswap.max`, `memory.zswap.writeback` | [Y1027; Y1032 r.1441-1491] |
| **memory.reclaim / memory.high (cgroup v2)** | Recupero proattivo: "echo 1G > memory.reclaim" toglie RAM a un cgroup; con chiave `swappiness` | sì: ogni VM di Proxmox ha il suo cgroup (da 9.0 Proxmox mostra la memoria e la pressione PSI del cgroup di ogni VM) | [Y1032 r.1072-1137; Y1030 r.3372-3376] |
| **DAMON_RECLAIM** | Nel kernel: trova zone non toccate da N secondi (default 120 s) e le manda fuori, con limite di velocità e soglie; la doc cita proprio la virtualizzazione con overcommit | su tutto l'host; con DAMON "usage" anche per processo (pid di QEMU) e con filtri per cgroup | [Y1028; Y1033 r.1085-1130] |
| **DAMOS migrate_hot/migrate_cold** | Sposta pagine calde/fredde tra nodi NUMA (serve a memoria CXL, non a NVMe) | per processo/cgroup | [Y1033 r.740-745] |
| **memtierd (Intel, open source)** | Daemon che traccia gli accessi per cgroup e "moves data to different NUMA nodes or swaps it out, based on last access times or access frequency" | sì | [Y1031]; ultima versione 15/3/2024 secondo M2021 (memo, non riletto) |
| **Senpai (Meta, open source)** | Recupero proattivo guidato da PSI per cgroup | sì | [S1 da S1024] |
| **Swap Tiers (livelli di swap per cgroup, es. NVMe/rete)** | **Non nel kernel.** Il 22/7/2026 il manutentore memcg Johannes Weiner: "We will not be merging a memcg swap tier interface until the swap side has a story for indirection and backend migration" (citato nella risposta) | — | [Y1035]; a fine ottobre 2026 ancora "ongoing swap tier work" [Y1034] |
| **Proxmox "memory tiering"** | **Non c'è** nella Roadmap pubblica (sezioni SDN, CRS/HA, Cattle and Pets, Health Checks, Storage, Virtualization, Installation): l'unica voce memoria è quote/limiti per pool | — | [Y1030 r.719-815] |

**Cosa si ottiene con sola configurazione [deduzione dalle fonti sopra]:** un provider può già, gratis, accendere
swap su NVMe + zswap sull'host, limitare lo swap per VM, e con un piccolo script fare recupero proattivo per VM
(`memory.reclaim` guidato dalla PSI della VM, come Senpai) o usare DAMON_RECLAIM/memtierd. **Per la regola di Mirko
("se basta una configurazione non è un prodotto"), il "spostare le pagine fredde su NVMe" in sé NON è un prodotto.**

**Cosa la configurazione NON dà (verificato nelle fonti):**
1. **Riportare le pagine in RAM prima che servano (prefetch).** Lo swap/zswap/DAMON riportano la pagina solo al
   page fault [Y1027 "During a page fault ... the swapin code calls the zswap load"]; DAMON_RECLAIM fa solo "page out"
   [Y1028]. È proprio quello che MEXT vende [RV002; Y1001 cap. 4.2] (e lo dice anche XPU.pub: l'OS "doesn't begin
   fetching a page until it's needed" [Y1015]).
2. **Livelli di swap per VM (es. "prima la RAM di un altro host, poi l'NVMe").** Swap Tiers è fermo [Y1035].
3. **Un livello "RAM di un altro host" su rete normale:** nessun prodotto (Domanda 2).
4. **Una regola che decide quanto togliere a ogni VM senza rovinare il servizio e misura il risparmio** (serve per farsi
   pagare a percentuale): gli strumenti danno le leve, non la misura né la garanzia [deduzione]. Senpai e memtierd
   coprono una parte della regola (open source).

---

## Domanda 4 — Cosa resta di diverso e difendibile per noi

### Scheda: tiering della memoria delle VM dall'hypervisor, per provider VPS (NVMe + opzione RAM di altri host)

**Cosa vendiamo e a chi:** software sugli host KVM/Proxmox (Intel e AMD) che gestisce per ogni VM le pagine fredde
(NVMe, e se serve RAM di altri host), le riporta prima che servano e misura le VM in più; lo compra il provider VPS.

**(1) Chi lo vende già e quanto bene.**
- AMD MEXT: stesso meccanismo (offload + prefetch con AI) [RV001; Y1001], ma **dentro la VM**, una VM grande (64 GB+),
  8+ vCPU, NVMe dedicato visto come nativo, 1-2 core per istanza, swap vietato, solo EPYC/Threadripper, venduto con OEM
  [Y1001; Y1008; RV001]. Numeri buoni ma del venditore: ~87-99,7% delle prestazioni con metà DRAM [Y1002; Y1004], +40%
  di lavoro sulla stessa VM Azure [Y1003].
- Kove: memoria remota su RDMA, prezzo non pubblico [S1; Y1023].
- VMware VCF 9 e Sangfor (dal memo, non riletti qui): tiering su NVMe dentro le loro piattaforme.
- Gratis: zswap, DAMON, memory.reclaim, memtierd, Senpai (Domanda 3).

**(2) I clienti se lo fanno in casa?** Possono fare la parte base con configurazione (Domanda 3). Prove che i provider
medi lo facciano: nessuna nuova in questo giro (il memo dice: nessun post di ingegneria di Hetzner, OVH, Contabo...).

**(3) Chi paga e quanto.** Il provider. Riferimento di prezzo del concorrente: 3,99 $/GB-anno prima di AMD [RV002;
Y1018]; nel caso interno AMD la licenza è costata circa il 18% della DRAM evitata (601 k$ su 3,3 M$) [Y1016; calcolo
Y1]. Nessun numero di mercato qui.

**(4) Difendibile contro "lo rifaccio con Claude e open source"?**
- Debole la parte base (è configurazione).
- Più forte la parte "prefetch dall'host per tante VM piccole": il kernel non la fa [Y1027; Y1028]; MEXT la fa ma
  solo dentro una VM grande e solo su AMD [Y1001; Y1008]. Che un prefetch dall'hypervisor funzioni bene su VM
  piccole e miste: **non verificato** (nessuna misura pubblica trovata).

**Il modo diverso (cosa resta, con le prove):**

| Punto | Noi | MEXT oggi | Prova |
|---|---|---|---|
| Dove gira | sull'host (hypervisor), un solo processo per host | nella VM ospite, "not at the hypervisor level" | [Y1001 r.214] |
| Dimensione VM | anche VPS piccole | 64 GB+ e 8+ vCPU per istanza | [Y1001 r.123-133] |
| Costo CPU | fisso per host [obiettivo, non provato] | 1-2 core per istanza, "scales with virtualization" | [RV001; Y1008; Y1003] |
| CPU dell'host | Intel e AMD | "exclusive to AMD hardware"; requisiti solo EPYC/Threadripper | [Y1008; Y1001] |
| Disco | NVMe già nell'host, condiviso | NVMe dedicato, non montato, "native NVMe" | [Y1001 r.123-133] |
| Swap e zswap esistenti | convive | "No disk swap devices may be configured" | [Y1001 r.197] |
| Sistema | Proxmox/Debian | Debian/Proxmox non nella tabella supportata | [Y1001 tab. 2] |
| RAM di altri host | possibile livello in più | non fa rete | [RV001] |
| Vendita | diretta al provider, a % del risparmio | licenza tramite OEM | [Y1008] |

**Limiti onesti (non gonfiare):**
- Il vantaggio contro MEXT è di **forma e canale**, non di metodo: il prefetch con AI è loro, e il loro gruppo
  (ex TidalScale, ex VMware) sa fare la versione hypervisor e quella tra server [RV002; Y1014]. Se AMD decide di farla,
  arriva con un canale OEM. Nessun annuncio trovato.
- Il livello "RAM di altri host" su TCP resta non misurato (S1-S3); i prodotti seri vogliono RDMA (Kove) o CXL.
- La parte base è configurazione gratis (Domanda 3); il valore deve venire dal prefetch dall'host e dalla misura
  garantita del risparmio. Nessuno dei due è ancora provato da noi.

**Esito: candidato debole-medio, NON scartato.** Motivo: il mercato è validato (AMD ha comprato MEXT, 145 sistemi,
prezzo per GB pubblico prima dell'acquisto [Y1008; RV002]); il segmento VPS con VM piccole, host Intel o Proxmox è
**escluso dalle regole scritte di MEXT** [Y1001; Y1008]; nessun prodotto per quel segmento trovato. Non è "forte"
perché la base è configurazione, il prefetch dall'host non è misurato e il concorrente ha le competenze per coprire il
buco. **Prossimo passo possibile (serve il "sì" di Mirko):** misura gratuita già proposta in `notte-14-12.md`
(confronto con DAMON_RECLAIM/zswap e page fault NVMe vs RAM remota), più una prova di prefetch semplice dall'host su
VM piccole.

---

## Cosa non ho potuto verificare

- Prezzo MEXT dopo l'acquisto (non pubblico); se HPE o Dell lo vendano già (nessuna pagina OEM trovata).
- Se MEXT si rifiuti davvero di partire su Intel, e se si possa installare sull'host Proxmox (non ho il pacchetto).
- Base di calcolo della colonna "MEXT Revenue" delle slide SDC 2025 (memoria totale o solo flash).
- Il brevetto MEXT ("patent-pending" [Y1001]): numero non trovato; il PDF USPTO 12131065 è un'immagine e non so di chi sia.
- Le slide FMS 2025 di Smerdon (timeout).
- Dimensione tipica delle VPS dei provider (la pagina Hetzner non mostra la RAM nel testo): il dato "VPS da 4-32 GB"
  viene dal memo, non riletto qui.
- Se Swap Tiers verrà fuso e quando; se TPP/demozione NUMA serva anche verso NVMe (non letto; DAMOS migrate è tra nodi
  NUMA [Y1033]).
- Prezzo e clienti di Kove; stato attuale di MemVerge Memory Machine X (nessuna fonte nuova letta).
- Che un prefetch dall'hypervisor funzioni su VM piccole e miste: nessuna misura pubblica trovata.
