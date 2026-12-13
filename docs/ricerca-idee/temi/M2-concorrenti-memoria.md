# M2 — Concorrenti del candidato 1 (memoria a livelli DRAM+NVMe / più VM sulla stessa RAM)

Ricerca del 13/12/2026 notte, giro 8. Prefisso ID: M2. Schede di partenza: `temi/K2-memoria-livelli-mercato.md`,
`temi/J1-memoria-livelli-kvm.md`. Ruolo: avvocato del diavolo, poi difensore (istruzioni giro 4).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** MEXT dopo l'acquisto (guida di installazione AMD v1.2 di ottobre 2026, brief, white
  paper di novembre 2026, comunicato AMD-HPE del 2/12/2026, analisi NAND Research, articoli sull'acquisto del
  15/6/2026); stato di memtierd (versioni nel proxy Go e chi lo importa); prestazioni di VMware (studio VMware, Lenovo,
  VKS, WWT, un forum di utenti); MemVerge, Kove, Liqid, UnifabriX, Panmnesia, ZeroPoint, Enfabrica, XCENA, Majestic
  Labs, TeRAM; Red Hat (richiesta RFE-8136 sul tiering delle VM, blog 2026), Nutanix .NEXT 2026, VergeIO; discussione
  kernel sugli swap tier (luglio 2026); Microsoft Memstrata, Google OBASE (OSDI 2026), Meta Vistara (via Blocks&Files).
- **NON verificato:** cosa fa Sangfor (tutte le pagine ancora bloccate, 403 Cloudflare, anche in 5 lingue e
  dall'archivio web); prezzo di MEXT dopo AMD (non pubblicato da nessuno); se il plugin memtierd esiste ancora in
  nri-plugins v0.15 (GitHub non raggiungibile da questa sessione, la pagina della doc v0.15 dà 404); una misura
  **indipendente** (non VMware, non partner) del tiering VMware (trovato solo un forum di homelab; il thread Reddit
  "literally unusable" è bloccato); i soldi raccolti da Kove e MemVerge (pagine bloccate o 429).
- **Strumenti:** un tentativo di leggere Sangfor tramite un servizio esterno di lettura pagine è stato **bloccato dal
  sistema di permessi** (auto mode); non l'ho ripetuto né aggirato.
- **Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).

## Pagine

**Lette per intero, nuove (45):** M2006-mext-install-guide, M2007-mext-brief, M2008-amd-acquires-mext-blog (corpo;
tolte le voci di menù), M2009-businesstoday-mext, M2011-mext-wp-agentic, M2019-memtierd-pkggo-versions,
M2022-memtierd-pkggo-importedby, M2030-vmw-tips-success, M2031-wwt-tco, M2036-memverge-bf-memmachine,
M2037-vmw-sizing-p1, M2040-kove-hw-pr, M2042-kove-sn-bench, M2043-liqid-bf-2026, M2044-liqid-fms2026,
M2046-unifabrix-aiinfra-2026, M2047-unifabrix-bf-2025, M2048-panmnesia-sn-202611, M2049-panmnesia-bf-202606,
M2051-zeropoint-tc, M2052-enfabrica-bf-nvidia, M2053-enfabrica-tom-emfasys, M2054-xcena-tc, M2057-teram-seed,
M2058-sa-755613 (Graphon: non pertinente), M2059-sa-733577 (Zymtrace: non pertinente), M2061-vergeio-itpt70,
M2063-sr-skhynix-fms26, M2065-nutanix-next26-pr, M2067-sa-768252, M2068-amd-hpe-pr-1308, M2072-rh-rfe-8136-api,
M2073-rh-rhel-123710-api, M2081-msr-memstrata, M2084-vmw-tiering-vks, M2086-broadcom-community-memtier-problem
(thread; molte ripetizioni della pagina), M2088-sa-amd-buys-mext, M2089-wccf-mext, M2091-lkml-swaptiers-v10-re,
M2092-nandresearch-5677, M2093-itbrief-amd-mext, M2095-rh-blog-hw-costs-ocpv, M2097-returninf-small-vps,
M2098-majestic-600m, M2099-webhostingtoday-cheapvps.
Più due file di dati brevi del proxy Go (M2020, M2021), letti, non contati.

**Rilette per intero dalle schede J1/K2 (4):** J1001 (= M2029, stesso URL), J1002 (= M2033), K2044 (= M2018), K2031.

**Totale lette per intero: 49.** Metodo: nelle pagine con molti menù ho tolto le righe corte prima di leggere; il
corpo l'ho letto tutto.

**Lette in parte (non contate):** M2032 (= J1008 Lenovo, circa 60%), M2038 (studio VMware: tutto fino ai test MySQL;
non la parte di monitoraggio), M2069 (comunicato EPYC 6: corpo sì, note a piè di pagina in parte), M2070/M2071
(cercato solo "MEXT": nessuna menzione utile), M2082 (OBASE: abstract, introduzione, inizio sezione 2), K2030 (solo la
parte su MEXT), M2090 (doppione di M2088).

**Bloccate, vuote o sbagliate (40):** Sangfor M2001-M2005, M2027, M2028 (403); archivio web Sangfor M2012-M2015
(nessuna risposta); M2010 Notebookcheck (403); M2016-M2017 GitHub (403, accesso GitHub non abilitato in questa
sessione); M2023 (vuota); M2025-M2026 (404); M2034 e M2100 MemVerge Form D (429); M2035 yespress (403); M2041 Fierce
(403); M2045 BusinessWire (403); M2050 e M2055 (pagina sbagliata: home page / altro intervento); M2056 HPE VM
Essentials (nessuna risposta); M2060 (403); M2062 Jira (vuota senza JS; letta via API in M2072); M2064 (403); M2066
HPCwire (403); M2074 (404); M2075 (nessuna risposta); M2076 Gartner (403); M2077 StarWind (403); M2078 (403); M2080
Red Hat developers (403); M2083 G2 (403); M2085 Gartner (403); M2087 KB Broadcom (vuota senza JS); M2094 Reddit (403);
M2096 The New Stack (403). M2079 è un doppione di A019, non riletto.

Ricerche web usate: 32 su 40.

Calcoli: `calcoli/M2_concorrenti.py` → `M2_concorrenti.out`; secondo modo `calcoli/M2_concorrenti.awk` →
`M2_concorrenti_awk.out`. Stessi risultati.

## Cosa vendiamo e a chi (una riga)

Come nel memo: un componente software per host KVM (Proxmox, OpenStack, VPS) che tiene in RAM solo le pagine calde
delle VM e manda le fredde su NVMe, venduto a hosting provider e MSP, pagato con una quota delle VM in più vendute
sulla stessa RAM. Ogni concorrente fuori da questa riga (memoria per GPU, cache KV, chip) è elencato ma non pesa.

---

## 1. Chi lo vende già (concorrente per concorrente)

### AMD MEXT dopo l'acquisto — il fatto nuovo più importante

- **Acquisto:** 15/6/2026, condizioni non rese note ("likely small") [fonte: M2088 "the terms of the deal were not
  disclosed"; M2093 "No financial terms were disclosed"].
- **Dove gira (guida ufficiale v1.2, 8/10/2026):** "For virtualized environments, MEXT is deployed at the **guest
  operating system level and not at the hypervisor level**" [fonte: M2006, cap. 3.1]. NAND Research lo conferma:
  "rather than at the application or hypervisor level" [fonte: M2092].
- **Requisiti per ogni installazione** [fonte: M2006, cap. 2]: CPU "AMD EPYC 7003 Series processors (or newer)" o
  Threadripper, "8+ physical cores or vCPUs", in VM la vCPU deve essere di tipo host; **"DRAM: 64GB+"**; un NVMe
  "unused/unmounted … presented to the operating system as a native NVMe device"; "No disk swap devices may be
  configured"; "Secure Boot must be disabled"; distribuzioni: RHEL, Oracle Linux (solo kernel RHCK), SLES, Ubuntu.
  Default: +20% della DRAM; fermare `mextd` "is not permitted" (serve disabilitare e riavviare).
  Nota: la stessa guida all'inizio scrive "with any processor" e la pagina prodotto elenca anche Debian [fonte:
  K2031], ma la tabella dei requisiti chiede EPYC e non elenca Debian: le due cose si contraddicono; vale la tabella
  [deduzione].
- **CPU Intel?** No, secondo la tabella dei requisiti [M2006]; iTWire: "MEXT runs only on EPYC" [fonte: K2030].
- **Partner:** solo HPE annunciato: "HPE's planned support on selected AMD EPYC CPU-powered HPE ProLiant systems"
  (2/12/2026) [fonte: M2068]. Dell, Lenovo, Supermicro: cercato, niente trovato.
- **Prezzo:** non pubblicato ("AMD hasn't published a licence price") [fonte: K2030]; licenza a pagamento via
  partner; PoC gratuito ("no-cost proof-of-concept") [fonte: M2007].
- **Carichi e clienti:** EDA, agentic AI, database e analisi, media [fonte: M2007]; casi: rendering, EDA, giochi;
  "no disclosed revenue figures or customer counts" [fonte: M2092]. **Nessun hosting provider.**
- **Prestazioni (dati AMD):** agentic AI con metà DRAM 100,3% (AMD scrive 99,7%, i suoi numeri danno 3,921/3,910 =
  100,28%: piccolo errore nel documento), con un quarto 85,3% [fonte: M2011; calcolo M2, punto C]; EDA 87% con metà
  DRAM [fonte: M2007].
- **Perché non vende all'hosting su KVM (con prove):** (a) non gira sull'hypervisor ma dentro ogni ospite [M2006];
  (b) ogni ospite deve avere ≥64 GB e ≥8 vCPU [M2006]: una VPS da 4-32 GB non è ammessa [calcolo M2, punto D];
  (c) solo EPYC [M2006, K2030]; (d) un core per ospite [K2030]; (e) un provider di VPS non gestite non controlla il
  sistema operativo del cliente, quindi non può installare un modulo kernel, togliere lo swap e spegnere Secure Boot
  in ogni VM [deduzione]. **Il motivo è di prodotto, non di soldi**: è la conferma, con il documento ufficiale, di
  quanto il memo diceva in forma più debole.

### VMware VCF/VVF 9.x (prestazioni misurate)

- Dati VMware (luglio 2025): con densità doppia "loss of less than 10%" [fonte: M2038]; VDI −3,5% su un nodo, −8% in
  vSAN [M2038; calcolo M2, punto A]. VCF 9.1: "+16%" HammerDB rispetto a 9.0, mirror software, niente riavvio
  [fonte: J1002]. VKS (Kubernetes in VM): "within 10%" [fonte: M2084].
- Dati partner (Lenovo+Intel): SQL Server 68-87%, MongoDB 76-82%, VDI −2,2% e −10,2% [fonte: J1008; calcolo M2,
  punto B].
- Regole d'uso: memoria attiva ≤50% della DRAM, NVMe ≥3 DWPD, VM "monster" e sensibili alla latenza escluse in 9.0
  [fonte: M2030][fonte: M2037]; parte solo all'~80% di DRAM occupata [fonte: J1008].
- **Misura indipendente:** non trovata (cercato). Solo un forum di homelab: con 8.0U3 (anteprima) su hardware non
  supportato, VM Windows 11 che si bloccano con il tiering acceso [fonte: M2086]; il thread Reddit "ESX 9 NVMe tiering
  literally unusable performance" è bloccato [M2094].
- Rivenditore WWT: DRAM ~40 $/GB contro NVMe ~1 $/GB; host da 2 TB: 39.936 $ in meno [fonte: M2031; calcolo M2,
  punto E] (numeri di un partner VMware).

### memtierd di Intel

- Ultima versione con tag: **v0.1.1 del 15/3/2024** [fonte: M2021][fonte: M2019]; moduli noti che lo importano: 2,
  pacchetti 1, cioè `containers/nri-plugins` [fonte: M2022]. nri-plugins è attivo (v0.15.2 del 20/11/2026) [fonte: M2024, file dati],
  ma non ho potuto verificare se il plugin memtierd c'è ancora (GitHub bloccato, doc v0.15 in 404).
- Utenti in produzione: nessuno trovato (cercato). [deduzione] È codice libero riusabile, non un prodotto mantenuto.

### Sangfor (aSV/HCI su KVM)

- Ancora illeggibile: 7 URL in 5 lingue e l'archivio web, tutti bloccati (M2001-M2005, M2012-M2015, M2027, M2028).
  Nessuna fonte esterna a sangfor.com (cercato due volte). Si sa solo che esistono un comunicato "AI memory crisis:
  Sangfor memory tiering, VMware alternative" e blog "Sangfor memory tiering explained" (titoli dei risultati).

### Red Hat / OpenShift Virtualization (concorrente gratuito in arrivo)

- **RFE-8136 "Virtual Machine Memory Tiering to Support High Workload Density": stato "In Progress"**, creata il
  9/9/2025, aggiornata il 27/11/2026; il cliente scrive che "cold versus warm pages [were] around a 4 to 1 ratio" e
  chiede "a NVME or CXL backed memory tiering solution" [fonte: M2072]. La pagina scaricata non mostra versione né scadenza (non le chiedeva).
- Lavoro QEMU di Peter Xu (guest-memfd come backend delle VM): RHEL-123710 in stato "New" [fonte: M2073].
- Oggi Red Hat offre: right-sizing, free page reporting via balloon, overcommit provato al 25% [fonte: M2095].

### Kernel Linux

- Swap tier per cgroup (l'aggancio "swap per VM"): il manutentore memcg Johannes Weiner, 22/7/2026: "We will not be
  merging a memcg swap tier interface until the swap side has a story for indirection and backend migration"
  [fonte: M2091]. [deduzione] Il pezzo upstream che renderebbe facile il tiering per VM è fermo.

### Gli altri nomi chiesti (tutti fuori dalla riga "software su host KVM di hosting")

| Chi | Cosa fa (letto) | Soldi | Clienti | Prezzo | Vende a hosting KVM? Perché no |
|---|---|---|---|---|---|
| MemVerge | Ora "MemMachine", memoria a lungo termine per agenti AI, open source [M2036] | non letto (Form D 11/2026 bloccata) | non dichiarati | non pubblico | No: ha cambiato prodotto (memoria per LLM, non RAM delle VM) [M2036] |
| Kove | Kove:SDM, memoria in comune tra server via InfiniBand/RoCE; "Memory Tower" con Viking/Sanmina, Red Hat, Computacenter [M2040]; benchmark Redis/Valkey su OCI [M2042] | non trovato | finanza, scienze della vita, energia, difesa [M2040] | non pubblico | No: servono server di memoria e rete RDMA [M2040] |
| Liqid | Matrix: memoria e GPU componibili via CXL, fino a 160 TB per pool; PNNL Abaco [M2044] | 150 M$ in totale, ultimo round dic. 2021; nuovo CEO e dirigenti nel 2026 [M2043] | OEM, enterprise, neocloud, PNNL [M2043][M2044] | non pubblico | No: hardware CXL, mercato AI/HPC [M2043] |
| UnifabriX | MAX, memoria CXL in comune con chip proprio (MPU) [M2047][M2046] | 11 M$ seed (gen. 2025) [M2047] | "a few hyperscaler customers", laboratori nazionali, farmaceutica [M2047] | non pubblico | No: appliance hardware |
| Panmnesia | Switch e controller CXL in silicio; MOU con Intel Corea 12/11/2026 [M2048][M2049] | 60 M$ (solo titolo, non letto) | partner, campioni pre-serie [M2049] | — | No: chip |
| ZeroPoint | Compressione della memoria in hardware, IP da integrare nei chip [M2051] | 5 M€ serie A (2024) [M2051] | chipmaker (licenza) | — | No: "this needs to be included on the chip" [M2051] |
| Enfabrica | EMFASYS: pool di DDR5 via Ethernet/RDMA per server GPU [M2053] | 290 M$; comprata da Nvidia per oltre 900 M$ (set. 2025) [M2052] | clienti in prova [M2053] | — | No: memoria per GPU, ora Nvidia |
| XCENA | MX1, memoria CXL con migliaia di core RISC-V [M2054][M2067] | 135 M$ serie B a 570 M$ di valutazione, 185 M$ in totale [M2054] | ricavi dal 2027 | — | No: chip per iperscalatori |
| Majestic Labs | Server AI con fino a 256 TB di memoria [M2098] | ~100 M$; ordini dichiarati >600 M$ [M2098] | laboratori AI, neocloud, cloud, banche | — | No: server interi, consegne 2027 |
| TeRAM | SRAM 3D sui chip AI [M2057] | 37 M$ seed (set. 2026) | produzione 2029 | — | No: chip |
| SK hynix | "Tiered memory" HBM/DRAM/HBF/SSD; CMM-Hybrid che fa prefetch della cache KV [M2063] | — | — | — | No: memoria per AI |
| Software CXL generale | Microsoft: "Cloud providers are reluctant to deploy software-based tiering due to high overheads in virtualized environments" → Flat Memory Mode in hardware + Memstrata [M2081]; Meta Vistara: CXL con DDR4 riciclate e TPP [M2049]; AMD Venice: CXL per riusare DDR4, "87% lower cost per gigabyte" (slide AMD) [K2030] | — | interni | — | Strada **hardware** alternativa per chi ha DDR4 vecchie (serve un espansore CXL) |
| Nutanix, VergeIO | .NEXT 2026: nessun tiering della memoria [M2065]; VergeIO: tiering dello **storage**, "25-30% more VMs" per minore overhead, nuovo CEO ex VMware [M2061] | — | — | — | Nessuno dei due vende tiering della RAM (letto) |

**Startup 2025-2026 di memory tiering o overcommit per VM (cercate apposta, 4 ricerche):** nessuna nuova trovata
oltre a MEXT (comprata). Le startup "memoria" finanziate nel 2025-2026 sono tutte hardware o memoria per AI (XCENA,
Majestic, TeRAM, Enfabrica, Graphon, Mem0). Un approccio diverso per la densità delle VPS: unikernel/exokernel
(Return Infinity: "a competitive modern server can cost $20,000, with $10,000 … in RAM") [fonte: M2097].

## 2. I clienti se lo fanno in casa?

- **Sì, i giganti, e con altri metodi:** Google studia l'ordinamento degli oggetti perché "up to 97% of the bytes in
  active pages are cold" e il tiering per pagine ha reso solo il 20% (Google) e il 20-32% (Meta) [fonte: M2082, in
  parte]; Meta ricicla DDR4 via CXL con TPP [M2049]; Microsoft fa il tiering in hardware [M2081].
- **Red Hat lo sta costruendo** per OpenShift Virtualization su richiesta di un cliente (RFE "In Progress") [M2072].
- **Provider medi:** nessuna prova che lo facciano in casa (come K2). Il loro modo di reagire nel 2026 è alzare i prezzi
  (Hetzner, OVHcloud, netcup, Scaleway, IONOS, 18-49% secondo l'articolo) o assorbire (Contabo) [fonte: M2099].

## 3. Chi paga e quanto (solo i numeri nuovi)

- Il dolore dei provider europei è confermato: "Six of Europe's largest hosting and cloud providers have raised prices
  since the start of 2026. Some by as much as 49%"; i provider "must commit to component orders" in anticipo [M2099].
  Red Hat: DRAM e NAND sono "more than half the bill-of-materials cost of a traditional server" [M2095].
- Riferimenti di prezzo dei concorrenti: VMware lo include in VVF/VCF (J1); MEXT: prezzo non pubblicato [K2030];
  WWT stima 39.936 $ risparmiati su un host da 2 TB [M2031; calcolo M2, punto E].
- Il conto del valore per host resta quello del memo (R1); non lo rifaccio.

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Avvocato del diavolo:** (a) Red Hat sta facendo il tiering delle VM [M2072]: quando esce, OpenShift (e forse
  QEMU, quindi Proxmox) lo avranno gratis; (b) Microsoft scrive che i cloud non amano il tiering software nelle VM per
  l'overhead [M2081]; (c) il tiering per pagine recupera meno di quanto la memoria fredda promette (frammentazione) [M2082].
- **Difensore:** (a) l'RFE è aperta da 15 mesi e la pagina scaricata non mostra una data (non chiede versioni né scadenza), e il pezzo kernel per lo swap per VM è stato fermato dal
  manutentore il 22/7/2026 [M2072][M2091]: la finestra c'è ancora; (b) l'obiezione di Microsoft riguarda CXL (memoria
  solo un po' più lenta, dove l'overhead per pagina pesa); con NVMe un tiering in hardware a livello di riga di cache
  non esiste, e VMware dimostra che il tiering software per pagine nelle VM si vende [M2038][deduzione]; (c) memtierd
  non ha versioni nuove dal marzo 2024 (ultima con tag; i commit non sono leggibili, M2016 e M2017 bloccate) [M2021]: non c'è un prodotto libero mantenuto da battere, solo codice.

## 5. Domande da investitore: perché noi e non loro

| Concorrente | Perché un hosting su KVM non lo usa oggi (prova) | Cosa facciamo noi |
|---|---|---|
| VMware | Serve VVF/VCF [J1] | stesso risultato su KVM |
| AMD MEXT | Solo nell'ospite, ospiti ≥64 GB e ≥8 vCPU, solo EPYC, niente swap, Secure Boot spento [M2006] | sull'host, VM di qualsiasi taglia, qualsiasi CPU, il cliente della VPS non vede nulla |
| Sangfor | Bisogna adottare tutta la loro piattaforma (dai titoli; non letto) | ci si installa sotto Proxmox/OpenStack esistenti |
| Red Hat | Non ancora uscito; solo OpenShift [M2072][M2095] | arrivare prima, su Proxmox e KVM "nudo" |
| Kove, Liqid, UnifabriX, CXL | Serve hardware nuovo [M2040][M2043][M2047] | solo software, sui server che ci sono |

"Stile Olix": lo stesso mercato in cui VMware e AMD dimostrano che si paga, attaccato dal punto in cui loro non possono
stare: sotto le VPS piccole di un host KVM già installato.

## 6. Cosa va testato (in aggiunta alle prove del memo)

- **T11 (gratis, si può fare subito):** guardare ogni mese lo stato di RFE-8136 e del lavoro QEMU (API Jira pubblica
  [M2072]) per misurare la finestra.
- **T12:** nella prova 1 del memo aggiungere il caso "VPS piccole" (4-32 GB), cioè proprio quello che MEXT non
  copre [M2006]: se lì non battiamo il kernel tarato, il vantaggio su MEXT non vale.
- **T13:** misurare quanta memoria resta "calda" per colpa della frammentazione delle pagine nelle VPS vere (la
  critica di OBASE [M2082]): è il tetto del nostro guadagno.
- **T14 (sì di Mirko, scrivere a terzi):** chiedere a 2-3 provider se usano già swap/zswap sotto le VM e con che
  rapporto.

## 7. Verdetto: **regge con condizioni** (il candidato 1 non cambia posto)

Cosa cambia nel memo, con prove:
1. **Il "perché MEXT non va sull'hosting" ora è provato dal documento AMD**: MEXT gira dentro l'ospite, non
   sull'hypervisor, e ogni ospite deve avere ≥64 GB, ≥8 vCPU e CPU EPYC [M2006]. Il memo lo diceva con fonti di
   giornali; ora è la guida ufficiale. Rafforza il candidato.
2. **memtierd non ha versioni nuove dal 15/3/2024** (ultima con tag) e tra i moduli che lo importano è noto nri-plugins (2 moduli, 1 pacchetto) [M2021][M2022]: il "controllore base gratis"
   esiste come codice, non come prodotto mantenuto.
3. **Il rischio più grande è Red Hat**: RFE "Virtual Machine Memory Tiering" in corso [M2072]. Va aggiunto al memo
   come minaccia alla finestra, insieme al fatto che lo swap per cgroup nel kernel è fermo [M2091].
4. **Nessuna startup nuova** di tiering o overcommit per VM nel 2025-2026 (cercato); MemVerge è passata alla memoria
   per agenti AI [M2036]; tutti gli altri nomi chiesti sono hardware CXL/chip.
5. **VMware: nessuna misura indipendente trovata**; i numeri (<10% di perdita a densità doppia) sono di VMware e dei
   partner [M2038][J1008].
6. Sangfor resta da leggere (bloccato).

Condizioni: le stesse del memo, più T12 (vincere sulle VPS piccole, dove MEXT non arriva) e arrivare prima che Red Hat
renda il tiering gratuito.

## Cosa non ho potuto verificare

- Sangfor: nessuna pagina leggibile, nessuna fonte esterna.
- Prezzo di MEXT dopo AMD; altri OEM oltre HPE (cercato, niente).
- Se nri-plugins v0.15 contiene ancora memtierd (GitHub bloccato in questa sessione).
- Misure indipendenti del tiering VMware (solo un forum di homelab; Reddit bloccato).
- Soldi raccolti da Kove e MemVerge (pagine bloccate); Panmnesia 60 M$ è solo un titolo di risultato di ricerca.
- Tutti i numeri di VMware, AMD, Lenovo, WWT, Liqid, Majestic sono dei venditori o dei loro partner.
