# K2 — Seconda passata su J1 (memoria a livelli DRAM+NVMe per host KVM): mercato, concorrenti, chi paga

Ricerca del 13/12/2026 sera. Candidato: J1 (`temi/J1-memoria-livelli-kvm.md`, da `temi/A-memoria.md` idea 1).
Prefisso ID: K2. Ruolo: avvocato del diavolo, poi difensore.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** chi fa già overcommit della memoria sulle VM e come (Google E2, AWS burstable,
  DigitalOcean caso singolo, Contabo, IONOS, Hetzner, Akamai); numeri 2026 sull'uscita da VMware (CloudBolt,
  Virtified, Rimini/Unisphere, Gartner via Register) e crescita Proxmox; MEXT prima e dopo AMD (clienti dichiarati,
  prezzo di listino, caso AMD IT con costi, licenza via OEM, solo EPYC, 1 core per VM); conti OVHcloud FY2026 e IONOS
  9M 2026; Hostinger (prezzo RAM, chi firma gli acquisti); nuovi pezzi tecnici 2026 (memtierd di Intel, swap tiers per
  cgroup nel kernel, Samsung Cognos, discussione kernel sul tiering).
- **NON verificato:** il rapporto di overcommit della RAM di Hetzner, OVH, Scaleway, Vultr, Linode, Aruba (nessuna
  pagina ufficiale lo dice; vedi domanda 1); cosa fa davvero il tiering di Sangfor (tutte le pagine bloccate, conosco
  solo i titoli); bilancio Aruba (non trovato); quota RAM nel capex di OVH (non pubblicata: nel calcolo è un'ipotesi);
  se un provider paga una percentuale (serve parlarci: chiede il sì di Mirko).
- **Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).

## Pagine

**Lette per intero, nuove (40):** K2001-servers-expert-oversell, K2002-do-oom-hypervisor, K2003-do-ksm,
K2004-hetzner-tech-faq, K2005-betterstack-hetzner, K2008-hostscore-ram, K2010-gce-e2-blog, K2011-akamai-plans,
K2013-spacenode-contabo, K2015-aws-nitro-sidechannel, K2016-aws-evs-tiering, K2020-heise-exodus, K2021-nww-dropping,
K2022-reg-usage-reduction, K2023-ciodive-cloudbolt, K2024-cloudmagazin-proxmox, K2025-proxmox-247,
K2026-storagenl-48, K2028-amd-it-82-pdf, K2029-amd-hpe-pr, K2030-itwire-venice, K2031-amd-mext-page, K2033-tom-mext,
K2034-trendforce-mext, K2035-mext-launch-pr, K2036-briefglance-mext, K2038-ovh-fy26-sn, K2039-itbrief-ovh,
K2040-ovh-q3fy26, K2041-wht-ionos-q3, K2042-ionos-9m, K2043-ovh-h1fy26, K2044-memtierd-docs, K2045-vmw-not-swap,
K2050-vergeio-bf, K2057-nutanix-ahv-new, K2062-wht-hostinger-64gb, K2063-hackernoon-smallvps, K2065-wht-cheapvps-over,
K2067-samsung-uamat.

**Rilette per intero dalla scheda J1/A (7):** J1015, J1023, J1024, J1026, J1030, J1033, A009.

**Totale lette per intero: 47.** Nota sul metodo: per le pagine con molto menù ho tolto le righe molto corte (voci di
menù) prima di leggere; il corpo dell'articolo l'ho letto tutto. Dove questo può aver tagliato contenuto, la pagina è
nella lista "in parte".

**Lette in parte (non contate):** K2009-gce-drm (documentazione: corpo sì, 1.300 righe di indice no),
K2017-ionos-vps e K2018-ovh-vps8 (pagine commerciali: solo righe lunghe), K2019-reg-nine-in-10 (righe lunghe),
K2046-lwn-1078347 e K2047-lwn-1092001 (prime 60-70 righe di testo), K2048-arxiv-flexswap e K2052-arxiv-2506 (solo
abstract e introduzione), K2027 (versione HTML del PDF K2028, non riletta), K2069 (parla di Unidata, non di Aruba:
inutile).

**Bloccate o vuote (16):** K2006 SolusVM (403), K2007 Virtualizor (pagina vuota), K2012 Linode community (403),
K2014 LowEndTalk (403), K2032 Phoronix (403), K2037 SemiWiki (403), K2049 Red Hat developers (403), K2051 Red Hat
Jira (vuota), K2053-K2056 e K2059-K2061 Sangfor (tutte 403), K2060 LinkedIn (999), K2064 blog Contabo (403),
K2066 HostingAdvice (403), K2068 (vuota).

Ricerche web usate: 24 su 40.

## Cosa vendiamo e a chi (una riga)

Un componente software per host KVM (Proxmox, OpenStack, KVM dei provider di VPS) che tiene in DRAM solo le pagine
calde delle VM e manda le fredde su NVMe, venduto a hosting provider e MSP; pagato con una quota della DRAM non comprata
o delle VM in più vendute sulla stessa DRAM. Ogni numero fuori da questa riga è buttato.

---

## Domanda 1 (Mirko): i provider fanno già overcommit della RAM sulle VM?

**Prove che fanno cadere (avvocato del diavolo):**

- **I grandi lo fanno già da soli, con software proprio.** Google Compute Engine, famiglia E2: "la RAM virtuale è
  mappata su pagine fisiche … popolate quando una pagina è toccata la prima volta", balloon virtio, migrazione live
  guidata dalle prestazioni, "possiamo far girare più VM su meno server" e vendere E2 a prezzo più basso [fonte: K2010]
  [fonte: K2009]. AWS: le istanze "burstable" (T3, T3a, T4g) "possono usare CPU e memoria in overcommit"; "le pagine
  fisiche possono essere riusate, rimappate e mandate in swap" [fonte: K2015]. Quindi il "metodo" esiste ed è usato
  dai giganti, fatto in casa [deduzione].
- **Si fa anche senza prodotti a pagamento, con KVM e swap.** Un utente DigitalOcean: il supporto gli scrive che la sua
  droplet "è stata uccisa dall'OOM sull'hypervisor" (2018) [fonte: K2002]. Questo dice che l'host di DO può finire la
  memoria, cioè che le VM non hanno tutta la RAM riservata [deduzione; un caso solo, del 2018].
- **I siti di recensioni dicono che "tutti" fanno overselling 2-3x** (Hetzner, OVH, Contabo nominati) [fonte: K2001],
  ma **senza nessuna misura**: è un'affermazione, non un dato. QDE (venditore) scrive che la RAM è "la risorsa più
  venduta due volte" [fonte: J1030]. Space-Node (concorrente di Contabo) dice che Contabo vende in overselling CPU e RAM
  [fonte: K2013], ma la misura di sei mesi su Contabo trova overcommit della **CPU** e scrive "la RAM è reale"
  [fonte: J1015].
- **Molti vendono proprio "RAM garantita".** IONOS VPS+: "Get guaranteed resources" [fonte: K2017, letta in parte];
  QDE: "RAM dedicata" [fonte: J1030]. Akamai/Linode parla solo di CPU condivisa, niente sulla RAM [fonte: K2011].
  Hetzner: hypervisor KVM, nessuna parola sulla RAM [fonte: K2004].

**Prove che difendono:**

- [deduzione] Che Google e AWS lo facciano in casa **prova la domanda** (regola di Mirko: il concorrente non scarta):
  l'overcommit della memoria fa guadagnare abbastanza da costruirci una famiglia di VM più economica [fonte: K2010].
  I provider medi non hanno il team di Google: è il vuoto.
- [deduzione] Chi vende "RAM garantita" (IONOS, QDE) non può fare overcommit "stupido" (swap a caso), perché il cliente
  lo vede [fonte: J1030]. Gli serve un modo che non si veda: esattamente quello che VMware vende come "non è swap"
  [fonte: K2045].
- **Il dolore 2026 è capacità, non solo prezzo.** Hetzner dal 26/6/2026 limita la creazione di nuovi server cloud "per
  alta domanda e scarsità di hardware"; le linee CPX e CCX sono salite del 144% e 169% a giugno [fonte: K2005].
  Hostinger: 64 GB di DDR5 da 300-400 € a oltre 3.000 €, costo server 5-6 volte, consegne a ~30 settimane, 3.000+ server
  ordinati nel 2026 [fonte: K2062]. Il fondatore di un piccolo VPS host: un server da 2.500 $ ora ne costa 5.000, "RAM
  alone is $2500" [fonte: K2063]. Contabo non alza i prezzi e "assorbe" i costi [fonte: K2065]. [deduzione] Per chi non
  può comprare server, ogni GB liberato su un host **esistente** è una VM in più da vendere: ricavo, non solo capex.

**Risposta:** Sì per i giganti (Google E2, AWS burstable, con software proprio) [K2010][K2015]; per i provider medi
(Hetzner, OVH, Contabo, IONOS, Aruba, Scaleway, DO, Linode, Vultr) **nessuna pagina ufficiale dà un rapporto**; l'unica
misura indipendente (Contabo, 6 mesi) dice che la RAM è reale [J1015]. Quindi: o non lo fanno, o lo fanno in modo
grezzo e nascosto. In entrambi i casi il posto per un "overcommit che non si vede" resta [deduzione].

## Domanda 2: quante aziende escono da VMware verso Proxmox/KVM/Nutanix nel 2026

**Prove che fanno cadere:**

- **L'esodo è lento e va soprattutto verso il cloud pubblico e Hyper-V.** CloudBolt (gennaio 2026, 302 decisori USA,
  aziende con 1.000+ dipendenti): solo il **4%** ha sostituito VMware del tutto; l'86% sta riducendo; chi ha spostato
  carichi è andato per il **72% su IaaS pubblico, 43% su Hyper-V/Azure Stack, 34% su SaaS**; Proxmox, Nutanix,
  OpenShift, Harvester, OpenStack solo "nominati" [fonte: K2020][fonte: K2021]. Solo il 2% ha spostato il 75% o più
  [fonte: K2021]. Tempi: 18-24 mesi per sciogliere le dipendenze [fonte: K2020][fonte: K2023].
- [deduzione] Se il 72% va su cloud pubblico, quella RAM la compra AWS/Azure, non il cliente: per noi è fuori dalla riga.
  E Hyper-V non è KVM.

**Prove che difendono:**

- Virtified (450 professionisti, 14 paesi, dic 2025-feb 2026): il **48%** dei clienti VMware vuole ridurre l'uso entro
  il 2028 [fonte: K2026][fonte: K2022]. Rimini Street/Unisphere (269 persone): 9 su 10 valutano alternative; 60%
  pensa a più hypervisor; 48% non ha piani per VCF [fonte: K2019, letta in parte]. Gartner (citato): quota VMware dal
  ~70% (2024) al ~40% (2029) [fonte: K2020]; 55% delle aziende farà prove di alternative entro il 2029 [fonte: K2019].
- **Proxmox cresce forte:** 1,5 milioni di host (2025) → oltre **2,3 milioni di server attivi** (2/9/2026), più di
  **60.000 aziende** con contratto di supporto, 3.000+ partner, supporto 24/7 dal 19/10/2026 [fonte: K2025][fonte:
  K2024]. Calcolo: +53% [`calcoli/K2_mercato.py` → `.out`, punto D; le due definizioni "host" e "server attivi"
  potrebbero non coincidere].
- **Il segmento hosting esce da VMware per primo:** OVHcloud scrive che nel Hosted Private Cloud c'è "churn di alcuni
  clienti Starters e Scalers colpiti dagli aumenti di Broadcom" [fonte: K2040] e che ottimizzano l'infrastruttura
  [fonte: K2043]; i provider di hosting passano da OnApp/VMware a Proxmox+WHMCS [fonte: J1033].
- Nuovi venditori KVM con fondi: VergeIO (finanziamento non rivelato, ex dirigenti VMware nel consiglio) punta ai
  "diverse centinaia di migliaia" di clienti VMware [fonte: K2050].

**Risposta:** in numeri di aziende **non esiste** un conteggio "quante escono verso KVM" (cercato: i sondaggi danno
percentuali di intenzione, non di arrivo per hypervisor). I numeri veri sono: 4% uscite complete, 48-86% che riducono,
Proxmox +53% di server in circa un anno [K2020][K2026][K2025]. Il mercato KVM cresce, ma la massa dell'esodo enterprise
va su cloud pubblico; il nostro segmento più denso è hosting/MSP già su KVM [deduzione].

## Domanda 3: clienti di MEXT prima di AMD, e cosa fa oggi AMD

- **Clienti dichiarati al lancio (7/4/2026), tutti senza nome:** "uno studio di Hollywood" (rendering; whitepaper con
  MoonRay di DreamWorks: prestazioni quasi uguali con metà DRAM), "uno dei principali produttori di chip" (EDA),
  un'azienda di videogiochi [fonte: K2035][fonte: K2036]. Banche e hedge fund citati da Smerdon [fonte: J1024].
  **Nessun hosting provider né MSP.** Nessuna recensione indipendente trovata (cercato: escono solo comunicati e
  articoli che li riprendono).
- **Prezzo prima di AMD:** abbonamento a listino **3,99 $/GB/anno** [fonte: K2035][fonte: J1024]; "funziona su server
  nuovi o esistenti, on-prem o cloud (AWS, GCP)" [fonte: K2035].
- **Oggi con AMD:**
  - **Solo EPYC**, licenza a pagamento venduta tramite partner OEM; HPE è il primo ("MEXT Ready": core liberi e un vano
    NVMe libero; fase 2: licenza e RAM View preinstallati); prezzo non pubblicato, Smerdon indica "risparmi del 75% o
    più" come cornice; RAM View è gratis [fonte: K2030][fonte: A009][fonte: K2029].
  - **In VM chiede un core per ogni VM ospite** [fonte: K2030][fonte: A009]. Requisiti: NVMe dedicato, swap
    disattivato, 2 core sull'host [fonte: K2031].
  - Carichi dichiarati: EDA, analisi dati, agenti AI; "beneficiano di più i carichi con oltre 64 GB di DRAM" [fonte:
    K2031][fonte: K2029].
  - **Caso AMD IT (cliente zero):** 86 host, 58 TB di memoria aggiunta, DRAM equivalente 3,3 M$ contro **601.000 $ di
    costo MEXT** → risparmio 82%; piano 700 server a marzo 2027, 2.000 a fine 2027, "oltre 60 M$" previsti; MEXT
    installato **anche su server esistenti** [fonte: K2028]. Al convegno: 145 server, 4,9 M$ evitati [fonte: K2030].
    Calcolo: DRAM 55,6 $/GB, MEXT 10,1 $/GB (18% della DRAM; software e flash non separati); il listino pre-AMD su 3
    anni sarebbe 12,0 $/GB (21,5%) [`calcoli/K2_mercato.py`, punto A; rifatto per host in `K2_mercato.awk`, stesso
    risultato]. Dati AMD, non verificabili.
- **Perché MEXT non va sull'hosting? (domanda di Mirko: "se non lo fa, perché?")**
  - Non per mancanza di soldi: gli hosting comprano migliaia di server con la RAM a 47 €/GB (Hostinger) [fonte:
    K2062], OVH ha messo 49,5 M€ solo in scorte di memoria e dischi per il 2027 [fonte: K2039].
  - Per come è fatto e venduto: un core per VM ospite [K2030] su host con decine o centinaia di VPS piccole costa
    troppa CPU (le VPS sono spesso 4-32 GB [fonte: K2005][fonte: K2013], sotto la soglia "oltre 64 GB" [K2031]);
    canale OEM con server EPYC nuovi [K2030], mentre i provider tengono Intel e ARM nel parco (Hetzner usa Intel, AMD e
    Ampere [fonte: K2004]); serve swap disattivato [K2031], mentre i provider usano swap/balloon [fonte: K2009]
    [deduzione da fatti letti].

## Domanda 4: chi firma e quanto valgono i margini

- **Chi firma:** da Hostinger risponde il **COO**, con delega su "infrastruttura, pianificazione della capacità e
  acquisti hardware" [fonte: K2062]. Nei piccoli provider il fondatore/CEO [fonte: K2063]. OVH ordina i componenti 12
  mesi prima senza sapere il costo finale [fonte: K2065].
- **OVHcloud FY2026 (fine agosto 2026):** ricavi 1.145,1 M€, EBITDA rettificato 42%, **utile netto 9,4 M€**, capex
  rettificato 32,6% dei ricavi esclusi **~49,5 M€ di memoria e dischi comprati in anticipo per il FY2027**; aumenti di
  prezzo "mirati" su server recenti e nuovi [fonte: K2039][fonte: K2038]. Nel primo semestre il capex di crescita era il
  29,9% dei ricavi e gli ammortamenti 185,6 M€ [fonte: K2043]. **La quota RAM del capex non è pubblicata.**
- **IONOS 9M 2026:** ricavi 1.054,6 M€, EBITDA rettificato 37% (margine in calo per il marketing), 7,0 milioni di
  clienti; nessuna voce sulla memoria [fonte: K2042][fonte: K2041]. Taglia il 12% della forza lavoro [fonte: K2041].
- **Aruba:** bilancio non trovato (cercato; esce solo un finanziamento da 500 M€ per data center, pagina vuota K2068).
- **Calcolo (con ipotesi dichiarate, `calcoli/K2_mercato.py` e `K2_mercato.awk`, stessi risultati):** capex di crescita
  OVH stimato 342 M€/anno. Se i server sono il 50-70% di quel capex, la DRAM il 60-75% del costo server [J1024] e il
  tiering toglie il 20-37,5% della DRAM, il risparmio lordo va da **20,5 a 67,4 M€/anno, cioè 2,2-7,2 volte l'utile
  netto**. È lordo: **non conta il costo degli NVMe del livello**, che nella scheda J1 può annullare il risparmio sugli
  host piccoli. [deduzione] Anche nel caso basso, per OVH è una cifra che pesa più del suo utile: il dolore c'è.

## Domanda 5: prodotti o progetti 2026 di tiering software per KVM che J1 poteva aver perso

| Chi | Cosa (letto) | Effetto su J1 |
|---|---|---|
| **Sangfor HCI/aSV** (hypervisor su KVM) | Titoli trovati: "AI memory crisis: Sangfor memory tiering, VMware alternative", "Gartner: Sangfor aSV memory tiering", "NVMe memory tiering RAM expansion virtualization" [ricerche web]; **tutte le pagine bloccate** (K2053-K2061) | **Concorrente commerciale su KVM**: "su KVM nessuno lo vende" non è più vero (non ho potuto leggere cosa fa) |
| **Intel memtierd** (open source, Go) | Demone che traccia le pagine inattive per cgroup/pid e le manda in swap con politica "age", intervalli e limite di banda (es. 50 MB/s) [fonte: K2044] | Il "controllore" base è già gratis; si attacca anche ai processi QEMU [deduzione] |
| **Kernel: swap tiers per cgroup** (patch v8, 2026) | Raggruppa i dispositivi di swap per classi (NVMe, HDD, rete); caso d'uso dichiarato: **"selezione dello swap per VM"** (scenario di Chris Li, Google); "quando e come muovere le pagine tra livelli non è ancora definito" [fonte: K2046, letta in parte] | L'upstream si muove verso il tiering per VM; finestra che si stringe |
| **Kernel: promozione (pghot)** | "Demozione relativamente facile … riconoscere le pagine calde nella memoria lenta si è dimostrato più difficile"; un manutentore: "non credo che sia un caso d'uso che i clienti vogliono"; otto versioni, nessuna review [fonte: K2047, letta in parte] | La parte difficile (riportare su in tempo) **non arriverà presto nel kernel**: spazio per un prodotto |
| **Samsung Cognos** | Orchestratore SLA per DRAM+CXL/NVMe; scrive che DAMON e TPP "sono più reattivi che predittivi … non permettono il prefetch"; è una **"Research PoC"** [fonte: K2067] | Conferma il buco "prefetch"; non è un prodotto |
| **FlexSwap** (articolo accademico) | "Gli swap generici del SO non sono ottimizzati per le VM"; framework in user space con politiche per VM [fonte: K2048, solo abstract e introduzione] | Prova che serve un controllo specifico per VM; rifacibile da chi ha un team |
| **Nutanix AHV** | Ultime novità (NCI 7.5): nessun tiering della memoria [fonte: K2057] | Il buco su Nutanix resta |
| **AWS (EVS)** | Rivende il tiering VMware sui suoi bare metal: "la memoria attiva è di solito il 10-30% di quella consumata" [fonte: K2016] | Valida il prodotto e dà il numero di memoria fredda |
| **Micron, Intel (software flash-come-DRAM)** | Cercato, non trovato (escono CXL e hardware) | — |

## Domande del giro 4

### 1. Chi lo vende già (aggiornato)
VMware VCF/VVF (incluso, anche su AWS EVS [K2016]); AMD MEXT (solo EPYC, OEM, 1 core per VM [K2030]); **Sangfor
(KVM, non letto)**; Google e AWS in casa [K2010][K2015]; Nutanix/OpenShift/Virtuozzo/OpenStack solo swap con regole
(scheda J1). Gratis e open source: memtierd [K2044], DAMON/MGLRU/zswap (scheda J1). Soldi: MEXT seed ~2,4 M$ (voce)
[J1024], VergeIO finanziamento non rivelato [K2050].

### 2. I clienti se lo fanno in casa?
I giganti sì (Google E2 [K2010], AWS T [K2015], Meta TMO [A029]). Gli altri hanno a disposizione memtierd [K2044] e
gli strumenti del kernel, ma il kernel stesso non sa ancora fare bene la promozione [K2047] e chi lo studia scrive che
lo swap generico non va bene per le VM [K2048]. Nessuna prova che un provider medio l'abbia fatto da sé in produzione
(cercato: nessun post di ingegneria di Hetzner, OVH, Contabo, IONOS, Scaleway, Aruba sul tema).

### 3. Chi paga, chi firma, quanto
COO/CTO o fondatore [K2062][K2063]. RAM a 47 €/GB (Hostinger) [K2062]; 55,6 $/GB nel caso AMD [K2028]. OVH: 20-67 M€
lordi l'anno nelle ipotesi del calcolo, contro 9,4 M€ di utile [calcolo K2]. Riferimento di prezzo: MEXT ~18-22%
della DRAM evitata [calcolo K2, punto A] → una quota del 20-25% del risparmio è in linea con il mercato [deduzione].

### 4. Difendibile contro "lo rifaccio con Claude e open source"?
**Più debole di quanto diceva J1** sul meccanismo: memtierd fa già "pagine inattive da N secondi → swap con limite di
banda" per cgroup [K2044]. Cosa resta non copiabile in fretta: (a) la promozione/prefetch, che il kernel non ha
[K2047] e che Samsung e MEXT indicano come il cuore [K2067][K2030]; (b) la migrazione live (scheda J1); (c) la misura e
la garanzia per VM che rende vendibile "RAM garantita" anche con il livello NVMe; (d) i dati su molti host di hosting.
[deduzione] Se il prodotto è solo (a)-(b) fatto da una persona sola, il rischio tecnico è alto; se è solo (c), è
copiabile con memtierd + PSI.

### 5. Domande da investitore
- **Perché noi e non VMware?** Chi è su KVM non può usarlo senza tornare a VCF/VVF [scheda J1].
- **Perché noi e non MEXT?** MEXT è solo EPYC, venduto con server nuovi via OEM, e in VM costa un core per VM [K2030];
  i suoi clienti sono grandi applicazioni singole (EDA, rendering, giochi) [K2035][K2036], non host con centinaia di
  VPS. Noi: a livello di host, qualsiasi CPU, su server già installati.
- **Perché noi e non Sangfor?** Sangfor vende tutta la sua piattaforma HCI [titoli, non letto]: un provider su Proxmox o
  OpenStack dovrebbe cambiare piattaforma. Noi ci installiamo sotto quello che c'è [deduzione, da verificare quando
  Sangfor è leggibile].
- **Perché noi e non memtierd/kernel gratis?** Perché quello è swap con regole: senza prefetch e senza garanzia per VM
  [K2047][K2067]. Va dimostrato con la prova T1 (sotto).
- **Il metodo diverso, "stile Olix":** non vendere "risparmio sul preventivo" (che arriva solo quando il provider
  compra, ogni 12 mesi), ma **"più VM sulla RAM che hai già"**: in un mercato dove Hetzner non riesce a creare server
  nuovi [K2005] e Hostinger aspetta 30 settimane [K2062], ogni GB liberato su un host esistente si vende subito come VPS.
  Pagati su una quota del ricavo delle VM in più, misurato dal pannello del provider (es. WHMCS [J1033]). AMD IT mostra
  che l'installazione su server esistenti funziona [K2028].

### 6. Cosa va testato (oltre a T1-T6 della scheda J1)
- **T7 — memtierd contro un controllo nostro:** stessi host e carichi di T1; se memtierd tarato fa uguale, il
  prodotto non si difende.
- **T8 — Prefetch semplice:** misura su VM tipo hosting (web+DB piccoli) di quante pagine riportate su in anticipo
  servono davvero; soglia: latenza p99 entro il 10% della DRAM piena con metà DRAM.
- **T9 — Densità su host esistente:** su un host con VPS da 4-32 GB, quante VPS in più a parità di p99 (è il numero che
  il provider vende).
- **T10 (sì di Mirko):** chiedere a 3-5 provider se vendono "RAM garantita" e se accetterebbero un livello NVMe sotto,
  e come lo direbbero ai clienti (rischio contrattuale).

### 7. Verdetto aggiornato: **regge con condizioni** (più strette di J1)

Non cade: il dolore è forte e documentato (RAM da 5-6 a 10 volte, Hetzner che non riesce a creare server, OVH con
49,5 M€ di scorte) [K2062][K2005][K2039]; la domanda è provata da chi lo fa in casa (Google, AWS) e da chi lo vende
(VMware, AMD, Sangfor) [K2010][K2015][K2016][K2028]; MEXT non va sull'hosting per motivi di prodotto e canale, non
perché lì manchino i soldi [K2030][K2062].

Cosa è cambiato rispetto a J1 (con prove):
1. **C'è un concorrente commerciale su KVM (Sangfor)** [titoli trovati; pagine bloccate]: "su KVM non c'è niente"
   va corretto in "su Proxmox/OpenStack non c'è niente che si installa sotto".
2. **Il controllore base è già open source (memtierd)** [K2044]: il valore deve stare nel prefetch e nella garanzia
   per VM, cioè nella parte più difficile.
3. **L'esodo da VMware va soprattutto su cloud pubblico** (72%) [K2020]: il segmento giusto sono hosting/MSP già su
   KVM, non le aziende che escono da VMware.
4. **Il modo di vendere migliore è "più VM sulla RAM esistente"**, non "meno RAM nel preventivo" [K2005][K2062][K2028].

Condizioni: T1+T7 devono battere nettamente memtierd e il kernel tarato; T8 deve mostrare che un prefetch fatto da noi
regge la p99; T10 deve dire che un provider "RAM garantita" accetta il livello NVMe; Sangfor va letto appena si trova
una fonte leggibile.

## Cosa non ho potuto verificare

- Rapporti di overcommit RAM di Hetzner, OVH, Scaleway, Vultr, Linode, DigitalOcean, Aruba, IONOS: nessuna pagina
  ufficiale, nessuna misura indipendente oltre a Contabo (RAM reale) [J1015]; il caso DO è un singolo episodio del 2018
  [K2002]; K2001 afferma 2-3x senza dati.
- Cosa fa il tiering di Sangfor: 8 pagine bloccate (403 Cloudflare).
- Numero di aziende che passano da VMware a KVM: nessun sondaggio lo conta per hypervisor di arrivo.
- Prezzo della licenza MEXT con AMD (non pubblicato [K2030]); nel caso AMD IT software e flash non sono separati
  [K2028].
- Quota RAM nel capex di OVH, IONOS, Aruba (non pubblicata): nel calcolo è un'ipotesi dichiarata.
- Bilancio Aruba: non trovato.
- Tutti i numeri AMD/MEXT, VMware, Samsung sono dei venditori.
