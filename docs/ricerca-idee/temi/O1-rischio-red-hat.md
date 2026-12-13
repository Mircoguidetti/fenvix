# O1 — Il rischio più grande del candidato 1: Red Hat o la comunità KVM/QEMU/Proxmox lo rendono gratis

Ricerca del 13/12/2026 sera (giro 10). Prefisso ID: O1. Schede di partenza: `temi/M2-concorrenti-memoria.md`,
`temi/M3-perche-non-in-casa.md` (fonti M2072, M2091, M3043 rilette). Ruolo: avvocato del diavolo, poi difensore
(istruzioni giro 4). Revisione gstack e revisore esterno: **non ancora fatte** (le fa la sessione principale).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** lo stato interno di Red Hat sul tiering e sullo swap delle VM, letto dalle schede
  Jira pubbliche via API (RFE CNV-75356, VIRTSTRAT-440, -491, -492, -550, -566, -695, -717, CNV-70550, CNV-72743 e
  altre) con commenti e date; le date ufficiali delle versioni di OpenShift Virtualization (CNV) dall'API Jira; le
  patch di Peter Xu su qemu-devel da ottobre al 13 dicembre 2026 (indici della lista); lo stato degli "swap tiers"
  nel kernel (v12 del 2/12/2026, thread su linux-mm); la roadmap Proxmox e le note di 9.3; le specifiche Nova
  2026.2 e 2027.1; la documentazione swap di Kubernetes e di KubeVirt; le date delle versioni QEMU.
- **NON verificato:** il contenuto di VIRTSTRAT-548 (la feature Red Hat per il tiering NVMe a cui rimanda la
  ricerca chiusa: risponde 404, quindi non pubblica); la documentazione OpenShift 4.21/4.22 e developers.redhat.com
  (403); Phoronix (403); bugzilla Proxmox e wiki QEMU (protezione anti-robot Anubis); l'archivio pve-devel
  (indirizzo 404); la lista linux-mm completa (letta solo tramite la ricerca di marc.info). Le misure su cui Red Hat
  dice "il kernel tarato è competitivo" non sono pubbliche (documenti Google interni). Le date future (CNV 5.3, 5.4,
  QEMU 12.x, Proxmox) sono deduzioni.

## Pagine

**Lette per intero, nuove (30):** O1004-rh-blog-ocpv421, O1006-jira-VIRTSTRAT-492, O1007-jira-VIRTSTRAT-491,
O1008-jira-VIRTSTRAT-79, O1011-devconf-SU3SCD, O1014-jira-CNV-75356, O1015-jira-VIRTSTRAT-695,
O1016-jira-VIRTSTRAT-717, O1017-jira-VIRTSTRAT-541, O1018-jira-VIRTSTRAT-566, O1019-jira-VIRTSTRAT-440,
O1020-jira-VIRTSTRAT-290, O1021-jira-RFE-8470, O1022-jira-CNV-70550, O1024-jira-VIRTSTRAT-550,
O1028-jira-CNV-72743, O1029-jira-cnv-versions (dati), O1038/O1039/O1040/O1041 (thread swap tiers v12 su linux-mm),
O1043-pve-forum-swap-thrash, O1044-jira-VIRTSTRAT-542, O1045-bleevht-vmware-not-exclusive, O1047-kvmforum-talk-QPSFWD,
O1049-nova-specs-2026-2, O1050-nova-specs-2027-1, O1053-lwn-1055985-swaptiers, O1055-marc-swaptier-v12-1of3-barry,
O1061-qemu-download.
Le schede Jira sono JSON: le ho lette per intero (descrizione, tutti i commenti, collegamenti) con un programma che
le stampa in chiaro (`/tmp/o1/jira.py`, solo formattazione).

**Rilette per intero (5):** M2072 (= O1014 aggiornata), M2073, M2091, M3043 (slide Peter Xu), O1042 (= M3035, stesso
thread Proxmox).

**Totale lette per intero: 35.**

**Lette in parte (non contate):** O1005 (roadmap Proxmox: sezione Roadmap e note 9.3 sulle VM lette; il resto, 77.000
parole di storico, solo con ricerca di parole: swap, balloon, KSM, tier, overcommit); O1012 (guida KubeVirt: sezioni
swap e KSM); O1048 (note Nova 2026.2, circa l'80%); O1051 (doc swap di Kubernetes fino a "Evictions"); O1054 (MGLRU-FG
v9, lettera di presentazione fino ai primi test).

**Dati e indici (usati con programmi, non "letti"):** O1031-O1033 (ricerche Jira), O1034 (indici qemu-devel
ottobre-dicembre 2026, analizzati per autore e oggetto), O1035-O1036 (risultati marc.info), O1062 (tag QEMU).

**Bloccate o vuote (17 ID, 19 file perché O1052 sono tre file; corretto dopo la revisione):** O1001 Phoronix (403); O1002, O1003, O1013 docs.redhat.com (403); O1010 developers.redhat.com
(403); O1009, O1023, O1025, O1026, O1027 Jira (404, non pubbliche: CNV-28178, VIRTSTRAT-548, VIRTSTRAT-452,
HPSTRAT-50, HPSTRAT-51); O1030 (API Jira v2 tolta, 410); O1052 (tre indici pve-devel, 404); O1056, O1057 bugzilla
Proxmox (Anubis); O1058-O1060 wiki QEMU (Anubis). O1046 è un doppione di J1012, non riletto. O1037 (indice lkml di
500.000 parole) scaricato per errore e cancellato senza leggerlo.

**Ricerche web:** 10 riuscite; l'11ª è stata rifiutata perché il tetto condiviso della sessione era finito. Ho
continuato solo con indirizzi noti e link nelle pagine (API Jira, marc.info, lists.gnu.org, gitlab QEMU).

**Calcoli:** `calcoli/O1_tempi.py` → `O1_tempi.out`; secondo modo `calcoli/O1_tempi.awk` (giorni giuliani a mano,
senza librerie di date) → `O1_tempi_awk.out`. Risultati identici.

## Cosa vendiamo e a chi (una riga)

Come nel memo: un componente software per host KVM (Proxmox, OpenStack, VPS) che tiene in RAM solo le pagine calde
delle VM e manda le fredde su NVMe, venduto a hosting provider e MSP, pagato con una quota delle VM in più. La domanda
di questa scheda: **quando e quanto** una soluzione gratuita lo rende inutile per un provider medio su Proxmox o
OpenStack.

---

## Risposta breve

Il rischio è reale e su due fronti diversi, con tempi diversi:

1. **Oggi, gratis, per chi ha un ingegnere:** la "ricetta" memcg per VM + swap su NVMe + MGLRU funziona già in regime
   stabile (Peter Xu [M3043]) e Red Hat ha concluso internamente che "the Linux kernel today, with the necessary
   tunings can reach competitive memory tiering performance" [O1019]. Questo è il concorrente gratuito **attuale**, e
   la prova 1 del memo deve batterlo così com'è.
2. **"Accendi e funziona" con regolazione per VM, su Proxmox o OpenStack:** non esiste e nessuno lo sta scrivendo.
   Le patch QEMU di Red Hat al 13/12/2026 non sono state pubblicate [O1034]; Proxmox non ha il tema in roadmap e
   tratta l'overcommit come un problema da segnalare [O1005]; Nova non ha specifiche fino al ciclo 2027.1 [O1049,
   O1050]; l'interfaccia del kernel per lo swap per cgroup è ferma a una "fase 1" tramite debugfs [O1039].
   [deduzione, calcolo O1_tempi] Finestra: da 5 mesi (scenario ottimista, poco probabile) a circa 11-22 mesi
   (centrale e lento) per la sola correzione della migrazione su Proxmox; la regolazione per VM non ha data da nessuna
   parte.
3. **OpenShift Virtualization** è il solo posto dove Red Hat sta costruendo davvero "accendi e funziona": swap in
   anteprima in CNV 5.0 (3/11/2026) e GA in arrivo [O1006, O1015], autopilot che configura swap e KSM, overcommit di default 110% in 5.1 e 150% in 5.2; il
   tiering CXL in anteprima in 5.2 (8/6/2027), GA "probabilmente" 5.4, e "sequenced after memory tiering with NVMe"
   [O1024]. Ma i provider medi di hosting non stanno su OpenShift (nessuna prova contraria trovata).

---

## 1. Chi lo regala (o lo regalerà) e a che punto è davvero

### Red Hat / OpenShift Virtualization (fatti dalle schede Jira, lette per intero)

- **La richiesta del cliente** (CNV-75356, ex RFE-8136): "In Progress", etichette `5.2-candidate`,
  `customer-blocker`, `pm-approved`; nessuna versione fissata; divisa in due lavori: VIRTSTRAT-550 (CXL) e
  VIRTSTRAT-440 (memtierd) [fonte: O1014]. Il cliente: "A large financial services private cloud customer growing by
  thousands of VMs per quarter" [fonte: O1024]. **Non è un hosting provider.**
- **memtierd scartato, kernel "competitivo":** VIRTSTRAT-440 chiusa "Obsolete". Hildenbrand (luglio 2025): con
  memtierd "no policy seems to actually implement swapin… the workload pays the price for swapin"; "I am not
  convinced yet that memtierd provides a real value for the use case of (a) VMs… (b) swap handling". Deutsch
  (27/2/2026): "Given the conclusion that the Linux kernel today, with the necessary tunings can reach competitive
  memory tiering performance. memtierd was not necessariy and did no provide any additional benefits… With this I am
  going to close this feature" [fonte: O1019]. Nella stessa scheda: "We lack benchmark results for KVM using NVMe swap"
  (agosto 2025) e "we're blocked on hardware" (11/8/2025) [fonte: O1019].
- **Il tiering NVMe ha una sua feature (VIRTSTRAT-548) che non è pubblica** (404) [O1023]. Si sa solo, dalla scheda
  CXL: "CXL tiering is sequenced after NVMe memory tiering"; CXL: "Developer Preview — CNV v5.2… Tech Preview — CNV
  v5.3. GA — CNV v5.4 (likely)", "Expectation, not a commitment"; "consistent with the CY2027 roadmap theme for CXL
  tiering" [fonte: O1024, commento del 3/12/2026].
- **Swap:** VIRTSTRAT-492 (DP) chiusa Done il 3/7/2026; VIRTSTRAT-695 (GA): "CNV-83420 (GA) is done, so CNV-88792
  [documentazione sullo storage per lo swap] is the only gate left" (26/11/2026); la documentazione è ferma per una
  migrazione di piattaforma fino all'11/12 [fonte: O1015]. Fuori ambito di 492: "Automatic configuration of swap on
  nodes (swap must be pre-enabled at installation time of the node)" [fonte: O1006]. Il disco dedicato per lo swap
  all'installazione (RFE-8470) è in "Backlog" [fonte: O1021].
- **"Accendi e funziona" = autopilot:** VIRTSTRAT-566, "As a cluster administrator, I do not want to run through dozens
  of pages of docs and yamls"; "autopilot as a framework as been already GAed" (12/11/2026); configura swap, KSM,
  descheduler [fonte: O1018].
- **Densità di default:** VIRTSTRAT-491 "Enable memory overcommit by default", motivo: "existing hypervisors i.e.
  (1.5:1) and OCPv (1:1 by default)"; "We had 2 customers asking for making higher density simpler" [fonte: O1007].
  CNV-70550: il 24/11/2026 deciso "Set 110% memory overcommit ratio by default" in 5.1 e 150% spostato a 5.2, legato a
  KSM solo-pagine-zero, a sua volta bloccato da un backport RHEL 10 [fonte: O1022, O1028].
- **Misura e allarmi:** VIRTSTRAT-717 "Memory overcommit observability and monitoring for VM admins": stato "New",
  testo "AI-generated and should be validated by the PM", unico commento "should this be owned by the Observation
  team?"; fuori ambito "Automatic remediation (auto-migration, auto-cordon)" [fonte: O1016].
- **Date delle versioni (API Jira):** CNV 5.0 GA 3/11/2026; 5.1 GA 25/2/2027; 5.2 GA 8/6/2027 (fase "Concept"); 5.3 e
  5.4 senza data [fonte: O1029]. Il blog di 4.21 (marzo 2026) non nomina tiering né swap [fonte: O1004].
- **Comunità:** a DevConf.CZ (19/6/2026) Red Hat ha presentato il passaggio da wasp-agent allo "newly GA'ed native
  Kubernetes swap" [fonte: O1011]; la doc Kubernetes descrive `LimitedSwap` e le metriche di swap per container
  [fonte: O1051, in parte]; la guida KubeVirt upstream dice ancora "Enabling swap is in general not recommended"
  [fonte: O1012, in parte].

### QEMU (patch di Peter Xu)

- Al KVM Forum (12/11/2026): "We can also easily achieve per-VM tiering by leveraging functions like memcg. It means
  QEMU can fully offlload the whole tiering logic to Linux" [fonte: O1047]; lavori futuri: "More tests, on real
  NVMes… We lost old hardwares", "Polish/Publish QEMU/kernel patches", "Any potential users beside us? Let me know.",
  "Dynamic tiering ratio per VM" [fonte: M3043].
- **Su qemu-devel, dal 1/10 al 13/12/2026, nessun oggetto contiene "tier", "PAGEOUT" o "mincore"** (le uniche
  corrispondenze sono il cognome "Devantier"); le patch di Peter Xu del periodo sono su migrazione postcopy, VFIO,
  "handshake", VMSTATE_VALIDATE [fonte: O1034, analisi con programma degli indici di ottobre, novembre, dicembre].
- Su linux-mm (ricerca marc.info, dicembre 2026) nessuna patch "MADV_PAGEOUT_FULL"; ci sono altri lavori su
  `madvise` cold/pageout (Meta) e una correzione a `mincore` [fonte: O1035]. [deduzione] La piccola patch kernel
  dell'opzione 3+ non è ancora stata mandata.
- Cadenza QEMU: 11.0 il 21/4/2026, 11.1 l'11/8/2026, 11.2 in rc4 il 10/12/2026 [fonte: O1062, O1061]; le patch di
  Peter Xu di novembre portano già la sigla "for-12.0" [fonte: O1034].

### Kernel (swap per cgroup)

- Swap tiers: RFC v1 9/11/2025, v2 26/1/2026 con l'interfaccia memcg [fonte: O1053]; v10 fermata da Weiner il
  22/7/2026 [fonte: M2091]; **v12 (2/12/2026): "swap tier phase 1: priority as tier, per-cgroup via debugfs"**, "I
  would like to first land the parts that do not affect users, before anything touches memcg"; "the debugfs limit
  becomes the memcg interface" più avanti [fonte: O1039]. La revisione automatica ha trovato un errore "High" (le
  limitazioni rompono l'allocazione veloce e "exhaust free clusters"), che l'autore riconosce: "All are valid… In v13
  I will fix" [fonte: O1041]. Barry Song chiede di togliere del tutto l'astrazione "tier" dal codice [fonte: O1055].
- [deduzione] Un'interfaccia stabile "questa VM fa swap su quel disco" non arriva nel kernel prima che finisca lo
  swap virtuale (già in M3074: "may take longer than usual"); intanto ci sarà al massimo un file di debugfs, che una
  distribuzione non usa in produzione.
- Il kernel di base migliora gratis: MGLRU-FG v9 dichiara IO ridotto "roughly 10% to over 50%" e, con swap su disco e
  swappiness 200, compilazione da 10m30s a 6m03s (numeri dell'autore, Tencent) [fonte: O1054, in parte].

### Proxmox

- Roadmap attuale: nessuna voce su tiering, swap per VM o overcommit; l'unica menzione è un controllo di salute che
  segnala come "problematic configurations… oversubscription" [fonte: O1005]. Le note di 9.3 (25/11/2026, QEMU 11.1,
  kernel 7.0) non hanno novità di memoria per le VM [fonte: O1005, ricerca di parole]; 9.2 ha aggiunto KSM spegnibile
  per VM; 9.1 i grafici di pressione (PSI) per VM [fonte: O1005].
- Forum: utenti che chiedono "Is there no metric that can predict this?" e la risposta "PVE will invoke the OOM
  killer and terminate random VMs" [fonte: O1042 = M3035]; VM che si bloccano con lo swap su host da 64 GB, risolto
  "by allocating more RAM" o swappiness=10, discussione senza risposte [fonte: O1043]. Un blog di settore: "I don't
  expect this to suddenly appear as a polished Proxmox feature tomorrow" [fonte: O1045].

### OpenStack

- Specifiche Nova 2026.2 Hibiscus (implementate): SEV-SNP, TDX, MDEV Cyborg, arresto ordinato, zone, virtiofs
  [fonte: O1049]; 2027.1 Indri approvate: migrazione tra celle, arresto ordinato parte 3, gruppi PCI [fonte: O1050].
  Nessuna su tiering o swap. Le note di 2026.2 non hanno novità sulla memoria delle VM [fonte: O1048, in parte].

---

## 2. I clienti se lo fanno in casa?

- **Avvocato del diavolo:** sì, ed è il fatto più forte trovato: Red Hat, dopo un anno e mezzo di studio, ha deciso
  che serve configurare bene il kernel, non un demone in più [O1019]; Peter Xu mostra che la ricetta funziona già in
  regime stabile [M3043]. Un provider con un ingegnere Linux può farlo oggi: un cgroup per VM con `memory.high`, swap
  su NVMe con priorità, MGLRU.
- **Difensore:** (a) la stessa Red Hat non ha pubblicato numeri ("We lack benchmark results"; "blocked on hardware";
  nel 2026 "We lost old hardwares") [O1019, M3043]; (b) l'ingegnere ce l'hanno i grandi; nel forum Proxmox chi ci
  prova va in crash e torna a "più RAM" [O1043]; (c) la ricetta non risolve la migrazione (la patch non è uscita) né
  sceglie il rapporto per VM ("Dynamic tiering ratio per VM" è lavoro futuro) [M3043].

## 3. Chi paga e quanto (effetto del rischio sul valore)

- Nessun numero di valore nuovo: il ricavo per host resta quello del memo (R1, M1). Cambia la **durata** del valore:
  calcolo `O1_tempi` (due modi, stessi risultati):
  - durate osservate: RFE aperta da 460 giorni; swap tiers 388 giorni senza essere uniti; VIRTSTRAT-440 515 giorni
    per concludere "basta il kernel"; 31 giorni dal KVM Forum senza patch pubblicate;
  - ritardo tra una versione QEMU e la Proxmox che la include: 30 e 106 giorni;
  - cadenza CNV: media 120 giorni → [deduzione] 5.3 circa ottobre 2027, 5.4 circa febbraio 2028;
  - scenari per la sola correzione della migrazione su Proxmox [deduzione]: ottimista 21/5/2027 (5,2 mesi da oggi),
    centrale 25/11/2027 (11,4 mesi), lento 28/9/2028 (21,5 mesi).
- [deduzione] La regolazione per VM non ha un progetto pubblico in nessuno dei tre (Red Hat la mette in "future
  works", Proxmox non ne parla, Nova nemmeno): il valore che dipende da quella dura oltre questi scenari.

## 4. Difendibile contro "lo rifaccio con Claude e open source"? Cosa resta da vendere anche dopo

Cosa diventa gratis (non vendibile da solo): lo swap per VM con memcg (già oggi), la correzione della migrazione
(quando esce), KSM e overcommit di default (OpenShift), il kernel migliore (MGLRU-FG).

Cosa resta, con le prove che nessuno dei "gratuiti" lo fa:
1. **Misura prima di accendere ("cosa succede se").** Red Hat la tiene come feature "New", non assegnata, senza
   rimedi automatici [O1016]; gli utenti Proxmox chiedono la metrica [O1042]; VMware ha dovuto costruire uno
   strumento di valutazione [M3].
2. **Garanzia per VM (p99, uscita sicura).** Nessuno la offre; Red Hat accetta per contratto "Minimal performance
   degradation from swap usage is acceptable compared to workload eviction" [O1006]: per un hosting che vende "RAM
   garantita" non basta [deduzione].
3. **Budget di scrittura del disco.** In Red Hat la documentazione dei requisiti di storage per lo swap è l'ultimo
   blocco ancora aperto [O1015] e il disco dedicato è in backlog [O1021]; il conto DWPD è già in M3.
4. **Regolazione dinamica per VM.** Lavoro futuro anche per Red Hat [M3043]; il kernel non ha l'interfaccia memcg
   [O1039].
5. **Integrazione e supporto su Proxmox/OpenStack**, dove la piattaforma non ha nulla in programma [O1005, O1049,
   O1050], e la responsabilità del risultato (il prezzo a percentuale la incorpora).
[deduzione] Dopo l'arrivo del gratuito il prodotto diventa "misura + garanzia + regolatore" sopra pezzi gratuiti:
più facile da installare (meno codice nostro nel percorso critico), ma con meno margine sul "perché pagare".

## 5. Domande da investitore

- *"Perché non aspettate Red Hat?"* Perché Red Hat lavora per OpenShift e per un cliente bancario [O1024]; per
  Proxmox/OpenStack non esiste niente in programma [O1005, O1049, O1050]; e la parte che vendiamo (regolatore per VM,
  misura, garanzia) è "future work" anche per loro [M3043, O1016].
- *"E se la ricetta gratuita basta?"* È la domanda giusta, e la stessa Red Hat dice che basta "with the necessary
  tunings" [O1019]. Il metodo diverso deve dimostrarsi contro quella ricetta, non contro lo swap di default.
- *Metodo stile Olix:* non vendere "il tiering" (diventa una casella gratuita), ma "più VM vendibili con garanzia
  misurata", pagato a percentuale: il valore è la differenza misurata tra la ricetta gratuita e noi.

## 6. Cosa va testato

1. **Prova 1 con la "ricetta Red Hat" come avversario:** un memcg per VM con `memory.high` al 50%, swap su NVMe
   aziendale, MGLRU (la configurazione delle slide [M3043]); noi dobbiamo dare più VM a parità di p99 e di scritture.
   Se non c'è differenza netta, il candidato 1 si riduce a servizio di configurazione (serve il sì di Mirko: spesa).
2. **Controllo mensile gratuito** (già T11 in M2): API Jira (CNV-75356, VIRTSTRAT-550, -695, -717, CNV-70550) e indici
   qemu-devel per "tier/PAGEOUT/mincore"; il segnale vero di accelerazione è la prima patch "ram-tiering" su
   qemu-devel prima del congelamento di QEMU 12.0 [deduzione: marzo 2027 dalla cadenza].
3. Verificare con un provider (sì di Mirko: scrivere a terzi) se accetterebbe la ricetta gratuita senza garanzia.

## 7. Verdetto: **regge con condizioni** (il rischio non fa cadere il candidato, ma ne cambia la forma)

Fatti nuovi che cambiano il memo:
1. Red Hat ha concluso internamente che il kernel tarato è "competitivo" e ha chiuso memtierd [O1019]: la soluzione
   gratuita di oggi è una configurazione, non un prodotto. Il nostro vantaggio va misurato contro quella.
2. Le patch QEMU di Peter Xu al 13/12/2026 non sono ancora state pubblicate [O1034]; l'interfaccia del kernel per lo
   swap per cgroup è scesa a "fase 1 via debugfs" [O1039]; Proxmox e Nova non hanno nulla in programma [O1005,
   O1049, O1050].
3. In OpenShift lo "accendi e funziona" sta arrivando davvero (swap in anteprima in 5.0 e GA in arrivo, autopilot, overcommit di default dal
   2027; tiering NVMe prima del CXL, che ha anteprima in 5.2, giugno 2027) [O1015, O1018, O1022, O1024, O1029].
4. [deduzione, calcolo O1_tempi] Per un provider medio su Proxmox: la correzione della migrazione gratis tra circa 5
   (improbabile) e 22 mesi; "accendi e funziona con regolazione per VM": nessuna data, non prima del 2028.

Condizioni: vincere la prova 1 contro la ricetta Red Hat (non contro lo swap di default); vendere misura, garanzia,
budget di scrittura e regolazione per VM, non il meccanismo; partire subito (la finestra centrale è circa un anno).

## Cosa non ho potuto verificare

- VIRTSTRAT-548 (tiering NVMe in Red Hat): non pubblica (404); versione e date ignote.
- Le misure interne Red Hat dietro "competitive memory tiering performance" (documenti Google privati).
- Documentazione OpenShift 4.21/4.22 su swap e densità (403); Phoronix (403).
- Richieste di funzionalità nel bugzilla Proxmox e archivio pve-devel (anti-robot, 404).
- La lista linux-mm completa (solo ricerca marc.info) e la lista lore (anti-robot).
- Se qualche provider medio usa OpenShift Virtualization: nessuna prova trovata in nessun senso.
- Le date di QEMU 12.x, CNV 5.3/5.4 e delle prossime Proxmox: deduzioni dalla cadenza.
