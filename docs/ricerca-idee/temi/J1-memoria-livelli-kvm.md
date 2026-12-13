# J1 — Memoria a livelli DRAM+NVMe per host KVM/Proxmox/OpenStack (giro 4, avvocato del diavolo poi difensore)

Ricerca del 13/12/2026 sera. Candidato: tema A, idea 1 (`temi/A-memoria.md`). Prefisso ID: J1.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** cosa fa VMware (VCF 9.0/9.1) e i risultati di terzi (Lenovo); cosa offrono gratis
  Nutanix AHV, OpenShift Virtualization, Virtuozzo, OpenStack, Proxmox (KSM, ballooning, swap); cosa c'è nel kernel
  (zswap, DAMON_RECLAIM, MGLRU, memory.reclaim, PSI/Senpai, TPP); stato del lavoro Red Hat su QEMU; roadmap Proxmox
  (25/11/2026); MEXT prima di AMD (prezzo, squadra, finanziamento); prezzi RDIMM e SSD dicembre 2026; prezzi VCF/VVF.
- **NON verificato:** se Hetzner, Contabo, IONOS, Aruba, Register.it fanno overcommit della RAM (cercato, nessuna
  pagina ufficiale lo dice; vedi domanda C); se un provider pagherebbe una percentuale (serve parlarci, cioè scrivere a
  terzi: chiede il sì di Mirko); quanto rende un controllo "nostro" rispetto ai default del kernel (serve la prova T1);
  se Sangfor (HCI su KVM) ha già il tiering (pagina bloccata).
- **Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).

## Pagine

**Lette per intero, nuove (27):** J1001-vcf-perf-2026, J1002-vcf91-tiering, J1005-okd-wasp (la parte di contenuto;
il resto è il menù della documentazione), J1006-pve-ksm, J1007-credativ-ksm, J1008-lenovo-tiering (PDF 35 pagine),
J1009-ahv-overcommit, J1010-vz-memory, J1012-pbx-qemu-tiering, J1013-vz7-policies (contenuto; il resto è menù),
J1015-contabo-overcommit, J1016-server-mem-prices, J1017-pcgh-ddr5-dic, J1020-damon-reclaim, J1021-lwn-zswap,
J1022-lkml-zswap-pw, J1023-lapedus-mext, J1024-nextplatform-mext, J1026-siliconangle-mext, J1028-lenovo-lp2518,
J1029-openstack-overcommit, J1030-qde-oversell, J1033-wht-proxmox-market, J1035-sr-ssd-prices, J1046-snia-smerdon,
J1054-tpp-arxiv, J1056-aruba-kb-vps.

**Rilette per intero dalla scheda A (19):** A001, A002, A004, A005, A009, A010, A011, A013, A017, A018, A019, A021,
A029, A032, A035, A037, A045, 001, 006.

**Totale lette per intero: 46.**

**Lette in parte (dichiarato, non contate):** J1032-starwind-tiering (prime ~90 righe di contenuto su 598),
J1034-google-farmem (sezioni 1-6 sì, figure e bibliografia no), J1038-vh-7-tweaks, J1039-pve-forum-swap (primi 50
paragrafi), J1040-hetzner-faq (paragrafi lunghi + ricerca "RAM"), J1042-pve-zram, J1043/J1044 OVH (solo ricerca di
parole: "garanti", "shared"), J1047/J1048 prezzi VCF (prime 40-45 righe), J1050-pve-roadmap (sezione "Roadmap"
intera; il resto, 10.000 righe di storico versioni, solo ricerca di parole), J1051-mglru-doc, J1052-kvmforum-speakers.

**Bloccate (15):** J1003 e J1004 (Red Hat developers, 403), J1011 (Red Hat 2026, 403), J1014 (Contabo blog, 403),
J1018 (MemVerge, 403), J1019 (prezzo RDIMM NZ, 403), J1025 (DCD, 403), J1027 (Sangfor, 403), J1031 e J1045
(Phoronix, 403), J1041 (Hetzner FAQ, 404), J1049 (GitHub Senpai, 403), J1053 e J1057 (KVM Forum 2024, 404),
J1055 (Aruba, nessuna risposta).

Ricerche web usate: 34 su 40.

## Cosa vendiamo e a chi (una riga)

Un componente software per host KVM (Proxmox, OpenStack, KVM "nudo" dei provider di VPS) che sposta le pagine fredde
delle VM dalla DRAM a un NVMe e le riporta su quando servono, venduto a hosting provider e MSP **nel momento in cui
comprano host nuovi**; pagato con una quota della DRAM che non comprano. Ogni numero fuori da questa riga è buttato.

---

## 1. Chi lo vende già, cosa fa davvero, soldi, clienti, prezzo

| Chi | Cosa fa (pagina letta) | Prezzo / modello | Clienti, soldi |
|---|---|---|---|
| **VMware VCF/VVF 9.x** | Livello NVMe sotto l'hypervisor, pagine calde/fredde, 1:1 di default fino a 1:4; parte solo quando la DRAM dell'host è all'~80% (soglia fissa) [J1008]; vMotion funziona ma è più lento (4 migrazioni: 82 s contro 23,5 s) perché le pagine tornano in DRAM prima del trasferimento [J1008]; mirror software, cruscotto e analisi "what-if" in 9.1 [J1002]; cifratura AES-XTS delle pagine sul disco [J1008] | Incluso in VVF e VCF, nessun costo a parte [J1008]. VCF ~350 $/core/anno di listino, VVF ~135 $/core/anno, minimo 72 core per ordine [J1048]; pagato 158-315 $/core dopo sconti [J1047] | SS&C (dato VMware) [A018]; Lenovo e SHI lo spingono [J1028][A032] |
| **Risultati di terzi su VMware (Lenovo + Intel)** | 512 GB DRAM + 512 GB NVMe contro 1 TB DRAM: VDI al 97% e 88% dell'esperienza utente; SQL Server 68-87% del throughput; MongoDB 76-82%; il risultato segue la memoria attiva [J1008] | — | Studio Lenovo, dicembre 2026 [J1008] |
| **AMD MEXT** (ex startup) | Driver Linux + modelli AI che riportano in DRAM le pagine prima che servano; serve swap disattivato e NVMe dedicato, 2 core [A011]; funziona su bare metal, VM e Kubernetes [J1024] | **Prima di AMD: 3,99 $/GB/anno in abbonamento** [J1024]; ora licenza tramite OEM, solo CPU AMD [A009] | Fondata 2023, uscita dal riserbo ad aprile 2026, 39 dipendenti, seed "si dice 2,4 milioni $" [J1024]; banche e hedge fund [J1024]; 145 sistemi, 5 milioni $ di DRAM evitata (stima del venditore) [A009] |
| **Nutanix AHV** | Overcommit con ballooning e poi swap dell'host (LRU semplice); ogni VM tiene almeno il 25% in RAM; fino a 4x senza HA, 1,33x con HA; "non raccomandiamo l'overcommit in produzione"; la migrazione live riporta in RAM le pagine in swap ed è più lenta [J1009] | Incluso nella piattaforma | — |
| **Red Hat OpenShift Virtualization** | "wasp-agent": swap sui nodi e densità di memoria dal 100% al 400% a passi del 25%; "l'overcommit può abbassare le prestazioni" [J1005] | Incluso nell'abbonamento OpenShift | — |
| **Virtuozzo** (molto usato dagli hosting) | Politica "density" di default: garanzia VM al 40%, KSM, bilanciamento NUMA [J1013]; nella versione Infrastructure overcommit consigliato fino a 1,5 con swap [J1010] | Incluso | — |
| **OpenStack** | Rapporto RAM di default 1,5:1; senza swap sufficiente interviene l'OOM killer [J1029] | Gratis | OVH Public Cloud e Aruba usano OpenStack [J1044][J1056] |
| **Proxmox VE** | KSM e ballooning automatico (bersaglio 80% della RAM, ora configurabile) [J1006][J1050]; nessun tiering; **la roadmap del 25/11/2026 non lo nomina** [J1050] | — | 1,5 milioni di host nel 2025 [J1033] |
| **Red Hat / QEMU upstream** | Presentato al KVM Forum 2026 (Peter Xu, "QEMU memory tiering") [J1052]; tre strade, favorita quella che usa interfacce esistenti; "fase esplorativa, non è qualcosa che gli amministratori possono installare oggi" [J1012] | — | — |
| MemVerge, Kove | MemVerge: pagina bloccata [J1018]; Kove: memoria in rete con hardware (scheda A) | — | — |

**Concorrenti che il giro rapido non aveva visto:** Nutanix AHV overcommit, OpenShift wasp-agent, Virtuozzo
"density", OpenStack 1,5:1. Tutti gratis dentro la piattaforma. **Nessuno di questi è un tiering "intelligente"**: sono
swap dell'host con regole (Nutanix lo scrive: l'host usa un LRU semplice e "non raccomandiamo in produzione" [J1009]).
Possibile concorrente non verificato: Sangfor HCI (su KVM) ha un articolo sul tiering NVMe, pagina bloccata [J1027].

**Perché VMware lo vende e Proxmox no** (la domanda di Mirko: se l'altro non lo fa, perché?):
- Non perché manchino i soldi: VMware lo usa come argomento principale per giustificare i prezzi [A019], AMD ha
  comprato MEXT [A005], Lenovo e Intel fanno studi e configurazioni dedicate [J1008][J1028], SHI lo consiglia [A032].
- È un problema tecnico che Proxmox non risolve da sola: Proxmox prende QEMU e kernel da upstream [A019], e lì la
  migrazione live con pagine su NVMe non è risolta (lettura di tutta la memoria, picchi di I/O) [J1012][A019]; Nutanix
  ha lo stesso problema e lo dichiara [J1009]. VMware ha messo anni di sviluppo nel suo kernel proprietario [A019];
  il capo scienziato di MEXT era l'ex responsabile della gestione memoria di ESX [J1024].
- Le priorità di Proxmox oggi sono rete, scheduler, operazioni su grandi cluster, storage [J1050].
- Cultura: sul forum Proxmox "in produzione metti abbastanza RAM" e "Proxmox non supporta davvero l'overcommit"
  (utenti, non Proxmox ufficiale) [J1039].
- [deduzione] Quindi il buco su Proxmox non è "mercato senza soldi": è "lavoro difficile che aspetta upstream".

## 2. I clienti se lo fanno in casa?

- **I giganti sì.** Meta TMO: 20-32% di memoria risparmiata, PSI + Senpai, pezzi già nel kernel [A029]. Google:
  zswap come "far memory" dal 2016, 20% della memoria fredda coperta, **4-5% di costo DRAM risparmiato** [J1034]. Meta TPP
  per CXL, in gran parte nel kernel 5.18 [J1054].
- **Cosa dà il kernel gratis oggi:** swap + zswap; DAMON_RECLAIM, che il kernel stesso descrive come pensato per "sistemi
  di virtualizzazione con overcommit della memoria" (pagine non toccate da N secondi mandate fuori, con limite di
  velocità e soglie) [J1020]; MGLRU con stima del working set e reclaim proattivo per cgroup [J1051]; memory.reclaim per
  cgroup [A029]; nel 2026 è in discussione il writeback proattivo di zswap per cgroup [J1021][J1022].
- **Cosa manca al kernel (e c'è nei prodotti):** (a) un controllore che decide quanto spostare per VM senza rovinarla
  (Senpai lo fa per i container di Meta [A029], ma Meta sceglie a mano il backend per applicazione [A029]);
  (b) il prefetch, cioè riportare su le pagine prima del fault: è il cuore di MEXT, che dichiara 95% di prestazioni con
  metà DRAM su EDA e 94-96% su Redis/Memcached/Neo4j [A009][J1046]; (c) la migrazione live consapevole delle pagine
  su disco [J1012]; (d) cruscotto, misura e analisi "prima di comprare" (VMware la vende come "What-If" [J1002]).
- **Un MSP/hosting medio se lo fa?** Gli smanettoni mettono swap su NVMe e dicono che va [A019]; in produzione il
  consiglio prevalente è "compra RAM" [J1039]; un utente professionale scrive che con la crisi dei prezzi non riesce ad
  aggiungere RAM e pensa a zram/zswap [J1039]. [deduzione] Il fai-da-te esiste ma senza garanzie, ed è proprio il motivo
  per cui chi vende "garantito" non lo usa.

## 3. Chi paga, chi firma, quanto vale un GB non comprato

- **Chi firma:** il fondatore/CTO del provider o dell'MSP, nel momento dell'ordine dei server (i nuovi prezzi colpiscono
  i server nuovi, non quelli esistenti [A002][A001]); i provider ordinano i componenti 12 mesi prima [A035].
- **Prezzo di un GB oggi:** RDIMM DDR5 nuova al dettaglio 31,6-40,6 $/GB, mediana 40,89 $/GB (11/12/2026), 64 GB =
  2.537 $ [J1016]. Prezzo OEM usato da VMware (ottobre 2026, sconto 50%): 68-78 $/GB [A017]. Counterpoint: DIMM 64 GB
  x3,5 da Q3 2025 a Q1 2026, x5 previsto a Q3 2026 [J1024]. Contratti DRAM ancora +10-15% nel Q4 2026 [J1016].
- **Ma anche l'NVMe è salito:** SSD enterprise 6,5 volte l'anno prima (30 TB TLC: 22.600 $) [J1035]; OVH: NVMe x7 [A001].
  Lenovo: "256 GB di DRAM costano circa come due 7600 MAX da 1,6 TB" e "NVMe 4-6 volte meno per GB della DDR5"
  [J1008][J1028]; "i livelli piccoli fanno risparmiare poco" [J1008].
- **Calcolo** (`calcoli/J1_valore_gb.py` → `.out`; secondo metodo indipendente per GB `calcoli/J1_valore_gb.awk` →
  `_awk.out`; i due metodi danno gli stessi numeri sull'host da 1 TB):
  - Host da 1 TB logico, 1:1, prezzi al dettaglio, un disco: **15.702 $ risparmiati per host** (37,5% della memoria);
    con mirror 10.468 $. Con prezzi OEM VMware: 26.112-29.952 $. Controllo con il dato VMware (55.878 → 33.792 $):
    22.086 $ [A018].
  - Host da 2 TB logici: 31.404-36.637 $ al dettaglio, fino a 69.888 $ ai prezzi OEM.
  - **Scenario peggiore** (NVMe solo 4x meno caro per GB, mirror, host da 1 TB con disco da 1,6 TB): **il risparmio è
    negativo** (−11.776 $). Il risparmio esiste solo se il disco è dimensionato bene e l'host è grande. Lo dice anche
    Lenovo [J1008].
  - Cliente tipo (ipotesi, non verificata): 10-50 host nuovi l'anno → 157.000-785.000 $ di DRAM non comprata nello
    scenario centrale; con il 25% a noi: 39.000-196.000 $ una tantum per quella tornata di host.
  - Prezzo di riferimento del mercato: MEXT 3,99 $/GB/anno = 2.043 $/anno per host da 512 GB spostati [J1024]; in 3
    anni 6.129 $, cioè ~39% del risparmio centrale. VMware: incluso in VVF (135 $/core/anno di listino → 8.640 $/anno
    per un host a 64 core) [J1048].

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

- **Debole sul meccanismo:** i mattoni sono nel kernel e documentati (DAMON_RECLAIM [J1020], MGLRU [J1051],
  memory.reclaim/PSI [A029], zswap [J1034]); OpenShift ha già lo swap per VM in un DaemonSet [J1005]. Un team con
  competenze kernel mette insieme un "Senpai per VM" in settimane [deduzione].
- **Cosa non si copia facilmente:**
  1. il **prefetch** che tiene le prestazioni vicine alla DRAM (MEXT: tre anni di lavoro, una squadra ex VMware/
     TidalScale [J1024][A037]); senza questo è "swap con un nome nuovo" e il cliente lo sa [J1009][J1039];
  2. la **migrazione live** con pagine su disco: Red Hat, Nutanix e VMware la trattano come il problema difficile
     [J1012][J1009][J1008];
  3. **misura e garanzia del risultato**: chi vende "risorse garantite" (OVH [J1043]) non può rischiare; un prodotto
     che misura per VM la perdita (PSI) e la certifica è diverso da uno swap;
  4. **dati su molti carichi di hosting** (quanto è fredda la memoria delle VPS vere): li ha chi è installato.
- **Rischio vero:** quando QEMU/Red Hat chiude il lavoro upstream, Proxmox lo eredita gratis [A019][J1012]. Oggi è in
  fase esplorativa (novembre 2026) [J1012] e non è nella roadmap Proxmox [J1050]: [deduzione] finestra 2027-2028.

## 5. Domande da investitore

- **Perché un'azienda compra noi e non VMware?** Perché è già uscita o sta uscendo da VMware: il tiering VMware si
  ottiene solo dentro VVF/VCF (da ~135 a ~350 $/core/anno, minimo 72 core) [J1048]; chi è su Proxmox/OpenStack oggi
  non ha niente di equivalente [J1050][J1012].
- **Perché noi e non AMD MEXT?** MEXT ora è solo per CPU AMD e si compra come licenza con il server nuovo tramite OEM
  [A009]; Intel ha ancora i due terzi delle unità vendute [A042]; in virtualizzazione MEXT chiede un core per VM, quindi
  il costo cresce con le VM (la Register lo segnala, AMD non ha chiarito) [A009]. Noi: qualsiasi CPU, a livello di host.
- **Perché noi e non lo swap/overcommit gratis di Nutanix/OpenShift/Virtuozzo/OpenStack?** Perché quello è swap senza
  controllo della qualità: Nutanix lo sconsiglia in produzione [J1009], OpenShift avverte del calo [J1005]; i provider
  premium vendono proprio "nessun overselling" [J1030][J1043]. Il valore che VMware fa pagare è la gestione (classi di
  pagine, soglie, cruscotto, migrazione) [J1008], non lo swap.
- **Cosa facciamo in più / il metodo diverso ("stile Olix")**: (1) si vende **prima dell'ordine dei server**: misura
  gratuita sul parco esistente (quanta memoria è davvero fredda), poi pilot a prezzo fisso, poi quota dei GB tolti dal
  preventivo, che è un numero sul documento d'acquisto; (2) **qualità garantita per VM**: un controllo a retroazione
  sulla perdita misurata (PSI) per ogni VM, con tetto concordato, invece di uno swap a soglia; (3) segmento iniziale
  scelto apposta dove il problema più duro pesa meno: VPS/hosting con storage locale, dove la migrazione live è rara
  [deduzione, non verificato]. 
- **Perché saremmo più forti?** Oggi non lo siamo: è da dimostrare con le prove sotto. Onestamente: VMware ha il
  prodotto finito e studi di terzi [J1008]; MEXT ha il prefetch e la squadra [J1024]. Il nostro vantaggio è solo il
  posto (KVM senza tiering) e il tempo (prima di upstream).

## 6. Cosa va testato (il prodotto non è finito con la ricerca)

Tutte gratis su questa macchina o su un host di prova, ma alcune richiedono il sì di Mirko (pacchetti di sistema, swap,
cgroup oltre a quelli creati da me: punto 4 di "Autorizzazione").

- **T1 — Il kernel gratis contro un controllo nostro.** Su un host KVM con N VM e carichi tipo hosting (web+DB piccolo,
  VDI leggera), rapporto 1:1: (a) solo swap NVMe; (b) swap+zswap+MGLRU+DAMON_RECLAIM tarati a mano; (c) controllo per
  VM con memory.reclaim + PSI (stile Senpai). Misura: perdita di throughput e latenza p99 per VM. **Soglia di
  successo:** (c) entro il 10% della DRAM piena dove (b) perde molto di più. Se (b) fa già come (c), il prodotto non
  vale (il cliente lo fa da sé).
- **T2 — Quanto è fredda la memoria delle VM vere.** DAMON/MGLRU working set su VM reali (dati pubblici o di un pilot):
  se sotto il 30-40% il risparmio non c'è (Google trova in media 32% di freddo a 2 minuti [J1034]; Meta 35% a 5 minuti [A029]).
- **T3 — Migrazione live.** Tempo e I/O di una migrazione con metà memoria su NVMe, con e senza "pre-caricamento
  mirato" (mincore + lettura sequenziale prima della migrazione). VMware: 82 s contro 23,5 s [J1008].
- **T4 — Usura dell'NVMe.** TB scritti al giorno per GB spostato, contro 3 DWPD [J1008].
- **T5 — Prefetch.** Una prova semplice (lettura anticipata delle pagine vicine a quelle in fault) contro nessun
  prefetch, per capire se serve un modello alla MEXT o basta un'euristica.
- **T6 (mercato, chiede il sì di Mirko perché è scrivere a terzi):** 5 provider/MSP: ordinate host nel 2027? quanta RAM?
  accettereste un pilot a prezzo fisso e una quota dei GB tolti?

## 7. Verdetto: **regge con condizioni**

Non cade: il mercato è validato con soldi veri (VMware lo usa per giustificare i prezzi [A019], AMD ha comprato MEXT
[A005], Lenovo/Intel fanno studi [J1008]), il buco su Proxmox/KVM è confermato a novembre 2026 [J1050][J1012], e il
motivo per cui Proxmox non lo fa è tecnico, non di soldi (vedi domanda 1).

Condizioni, tutte da dimostrare:
1. **T1 deve mostrare un margine chiaro sul kernel gratis.** Gli altri KVM hanno già lo swap gratis [J1005][J1009][J1029];
   se il nostro controllo non batte nettamente zswap+DAMON tarati, il prodotto non si difende.
2. **Host grandi e dischi dimensionati bene:** con host da 1 TB, mirror e NVMe caro il risparmio può essere negativo
   (calcolo); il segmento sono gli host da 1-2 TB logici in su [J1008].
3. **Migrazione live risolta o evitata** (segmento VPS con storage locale come primo passo).
4. **Finestra:** prima che QEMU upstream renda il tiering gratuito su Proxmox (oggi esplorativo [J1012]).
5. **Disponibilità a pagare una quota:** non verificata (T6).

## Cosa non ho potuto verificare

- Se Hetzner, Contabo, IONOS, Aruba, Register.it fanno overcommit della RAM. Cercato: Hetzner FAQ parla solo di CPU
  condivisa e non mostra la RAM usata [J1040]; OVH vende linee "risorse garantite" e linee condivise, senza dire il
  rapporto RAM [J1043][J1044]; Contabo: la prova di sei mesi parla di overcommit della CPU, la RAM risulta "reale"
  [J1015], il blog Contabo è bloccato [J1014]; QDE (venditore, senza dati) dice che l'overselling della RAM è "estremamente
  comune" [J1030]; Aruba ha VMware, OpenStack e VPS ma la pagina tecnica non dice il rapporto [J1056]. Per IONOS e
  Register.it non ho trovato niente. Nessun numero di rapporto per nessuno di loro.
- I risultati VMware/Lenovo/MEXT sono numeri dei venditori o dei loro partner [J1008][A009][J1046].
- Il prezzo reale di un NVMe mixed use 3 DWPD a dicembre 2026 (uso la stima Lenovo [J1008][J1028]).
- Se Sangfor HCI (KVM) ha già il tiering [J1027 bloccata]; lo stato di MemVerge [J1018 bloccata].
- Quanto è comune la migrazione live negli hosting VPS (è la base della condizione 3).
- Nota a margine per l'idea attiva: al KVM Forum 2026 ByteDance presenta "EPT-Based CoW and Incremental Snapshot for
  Agentic Sandbox Memory Oversubscription" [J1052] (solo il titolo; non letto).
