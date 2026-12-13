# M1 — Candidato 1 (memoria a livelli DRAM+NVMe per host KVM): chi compra davvero, prezzi, contratti, limiti, ricavo per host

Ricerca del 13/12/2026 notte, giro 8. Prefisso ID: M1. Ruolo: avvocato del diavolo, poi difensore.
Schede di partenza lette per intero: `temi/J1-memoria-livelli-kvm.md`, `temi/K2-memoria-livelli-mercato.md`,
`temi/A-memoria.md`, memo `docs/memos/ricerca-prodotto-14-12.md`, `registro.md`, `calcoli/R1_vm_in_piu.py`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** listini 2026 di Hetzner (sito ufficiale, tutte e tre le linee), netcup (VPS e Root
  Server), IONOS (DE, IT, US), OVH (VPS 2027), DigitalOcean (anche il prezzo della sola RAM delle Droplet v5),
  Hostinger, Vultr e Linode (da recensioni/guide 2026), Contabo e Aruba (da guide e directory di terzi, perché i siti
  ufficiali sono bloccati); cosa promettono sulla RAM le pagine prodotto e i contratti (Hetzner AGB, OVH Condizioni
  particolari VPS del 10/4/2025, netcup, IONOS); provider che dichiarano già di togliere RAM alle VM (ZAP-Hosting,
  netcup) e il sistema di Azure che lo fa con una parte "garantita" e una "in più" (Coach, ASPLOS 2025); numero di server
  di OVH (documento di registrazione 2025) e di Hetzner (dichiarazione ambientale 2025); ricavo in più per host calcolato
  in due modi.
- **NON verificato:** il numero di host che fanno girare VPS (nessun provider lo pubblica: OVH e Hetzner danno il totale
  dei server, in gran parte dedicati); se un provider accetta un livello NVMe sotto la "RAM garantita" (si sa solo
  parlandoci: serve il sì di Mirko); i prezzi Contabo e Aruba di oggi sul sito ufficiale (bloccati: uso guide di terzi,
  Contabo fermo a febbraio 2026); se la CPU degli host regge le VM in più (nessun provider pubblica l'uso della CPU dei
  suoi host: c'è solo il dato di Azure); quanto è fredda davvero la RAM delle VPS (uso 25-35% di Google e Meta, e il
  +26% di VM misurato da Azure).
- **Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).

## Pagine

**Lette per intero, nuove (26):** M1001-hetzner-cloud, M1002-ovh-vps, M1003-ionos-vps (US, prezzi caricati via script:
non presenti nel testo), M1006-netcup-vps, M1007-do-droplets, M1010-hostinger-vps, M1012-hetzner-regular,
M1013-hetzner-costopt, M1014-hetzner-gp, M1015-hetzner-policies, M1016-hetzner-agb, M1017-bs-do-review,
M1018-bs-vultr-review, M1024-vultr-docs-plans, M1025-zap-ballooning, M1027-hostandtech-ram, M1029-ovh-presskit,
M1034-ovh-kpis-fy25, M1036-whtop-contabo, M1037-onedollar-contabo, M1040-onedollar-linode, M1042-coach-azure,
M1045-netcup-rs-vs-vps, M1050-ovh-cp-vps, M1052-do-q3-2026, M1055-whtop-aruba-o2a4.

**Rilette per intero dalle schede J1/K2 (1):** K2005-betterstack-hetzner.

**Totale lette per intero: 27.** Metodo: nelle pagine commerciali ho tolto le righe ripetute identiche (menù e tabelle
ripetute per ogni regione) e le righe di 1-3 caratteri prima di leggere; il testo dell'articolo e delle FAQ l'ho letto
tutto. Dove questo poteva togliere dati (es. il numero di vCPU nelle tabelle Hetzner), sono tornato al file intero.

**Lette in parte (non contate):** M1030-ovh-plaquette (bilancio H1 FY26, 1.568 righe: solo la tabella delle
immobilizzazioni), M1033-ovh-urd2025 (documento di registrazione 2025, 24.868 righe: solo le parti trovate con
ricerca di parole "serveurs", "VPS", "capex"), M1031-hetzner-rz (pagina dei data center: corpo letto, menù no),
M1043-ionos-de-vps e M1044-ionos-it-vps (tabelle prezzi e FAQ, non i menù), M1046-netcup-root (solo tabella prezzi),
M1047-wiki-hetzner (prima metà), M1048-hetzner-umwelt (ritratto e tabelle dei numeri), M1051-amd-epyc-9645 (solo
scheda tecnica), M1053-do-10k-2026 (solo ricerca di parole: "memory", "supply"), M1056-aruba-listino (listino cloud,
solo le voci RAM/VPS). M1026 è la stessa pagina di M1025 in svedese: non contata.

**Bloccate o vuote (15):** M1004 Contabo VPS (403), M1005 Scaleway prezzi (403), M1008 Vultr prezzi (403), M1009
Linode prezzi (403), M1011 Aruba cloud.it (nessuna risposta), M1019 recensione Linode (404), M1020 Contabo US (403),
M1021 Scaleway docs (403), M1022 aruba.it VPS (404), M1023 arubacloud.com VPS (nessuna risposta), M1028 SolusVM (403),
M1032 igorslab Hetzner (403), M1038 vpsbenchmarks Contabo (vuota), M1041 guida Scaleway (404), M1054 Aruba pricing
(nessuna risposta). **Scaleway resta senza prezzi** (tutte le strade bloccate).

Ricerche web usate: 12 su 40.

## Cosa vendiamo e a chi (una riga)

Un componente software per host KVM che tiene in DRAM solo le pagine calde delle VM e manda le fredde su NVMe, venduto
a hosting provider e MSP che vendono VPS, pagato con una quota del ricavo delle VM in più vendute sulla stessa RAM.
Ogni numero fuori da questa riga è buttato (es. i server dedicati affittati interi: lì la RAM è del cliente).

---

## Fatti nuovi in breve (cosa cambia rispetto al memo)

1. **Ci sono già provider che dichiarano di togliere RAM alle VPS**, e uno lo fa per contratto: netcup scrive che nei
   VPS "RAM ... are allocated dynamically ... when your project is idle, other workloads get to use the headroom", mentre
   nei Root Server "your vCores and your RAM are assigned to you exclusively" [fonte: M1045]; ZAP-Hosting tiene il
   ballooning acceso di default ("your VPS will show less memory than you purchased") con un interruttore per chi vuole
   la RAM fissa [fonte: M1025]. **La domanda "si può vendere RAM non garantita?" ha già una risposta sul mercato: sì,
   come prodotto separato e più economico.**
2. **Azure fa esattamente il nostro metodo in casa** (Coach, ASPLOS 2025): ogni VM ha "a guaranteed and an
   oversubscribed portion", la parte in più è memoria che può andare su disco, "+26% more VMs", e scrive che "users often
   prefer to know if they are oversubscribed. Thus, Coach can be exposed to users as an opt-in feature at a discount"
   [fonte: M1042]. È la prova più forte che il metodo funziona su VM vere e il modello contrattuale da copiare.
3. **Il contratto OVH non promette RAM fisica:** "Une partie de ces Ressources est toutefois virtuellement dédiée au VPS
   de chaque Client" e "OVHcloud n'est soumise qu'à une obligation de moyens"; un agente sull'hypervisor sorveglia l'uso
   [fonte: M1050]. Hetzner AGB: il servizio è quello della descrizione del prodotto, "technical and other changes within
   the scope of what is reasonable" [fonte: M1016]. Le pagine commerciali però dicono "dedicated resources" (OVH
   [M1002], Hostinger [M1010]), "Garantierte Ressourcen" (IONOS [M1043]).
4. **La CPU è un limite vero:** in Azure la CPU è la risorsa che blocca nuove VM il 69% delle volte; se si fa
   overcommit della CPU, il collo di bottiglia passa alla memoria (49%) e alla rete (18%) [fonte: M1042]. Sui piani
   VPS a CPU condivisa (Hetzner, netcup, Contabo, OVH) aggiungere VM aggiunge vCPU su CPU già condivise.
5. **Il ricavo per host dipende 10 volte dal prezzo per GB:** da 0,56 €/GB-mese (Contabo) a 5,07 €/GB-mese (DO, Vultr,
   Linode). Con i listini letti: ricavo lordo 1.100-16.800 € l'anno per host da 512 GB; a noi (25% del netto) da circa
   170 € a circa 3.800 € l'anno per host [calcolo M1, due modi]. Il memo (R1, solo Hetzner CX23) stava nella parte bassa.
6. **Paradosso utile:** chi vende la RAM più a buon mercato non riesce a ripagarla: 1 GB di DRAM a ~47 €/GB si ripaga
   in 83 mesi a Contabo, 49 a OVH VPS, 31 a Hetzner CX, contro 9 a DO/Vultr/Linode [calcolo M1]. È il motivo per cui
   Hetzner ha le linee a basso costo "Currently not available" [M1001, M1013]: il dolore è massimo proprio dove il
   nostro ricavo per host è minimo.

---

## 1. Chi compra davvero, e chi lo vende già

### 1a. I compratori possibili (provider VPS), con quello che dicono sulla RAM

| Provider | Prodotto VPS e prezzo 2026 (letto) | Cosa promettono sulla RAM | Fonte |
|---|---|---|---|
| **Hetzner** | CX23 2 vCPU/4 GB/40 GB 5,99 €/mese (IVA escl., IPv4 incl.), "Currently not available" sul sito ma ordinabile in console a ottobre; CPX22 4 GB 16,99-19,99 € (HEL/NBG); CCX13 8 GB 36,99-43,49 € | Nessuna parola sulla RAM nelle pagine; FAQ: "internally, we allocate full resources to servers regardless of their power state"; tutte le linee cloud "This product is currently unavailable" | [M1001][M1012][M1013][M1014][K2005] |
| **netcup** | VPS 500 G12.5 2 vCore/4 GB/64 GB 8,26 €/mese (12 mesi, IVA escl.); Root Server RS 500 (core dedicati) 4 GB 12,93 € | VPS: "share all resources such as CPU, RAM and storage space with all other users" [M1006]; RAM "allocated dynamically" [M1045]. Root: RAM esclusiva | [M1006][M1045][M1046] |
| **IONOS** | VPS M+ 2 vCore/4 GB/120 GB 12 €/mese (IT, IVA escl.; 4 € per 3 mesi in promo); DE "dauerhaft nur 12 €" | "Garantierte Ressourcen" / "Get guaranteed resources" | [M1043][M1044][M1003] |
| **OVHcloud** | VPS-1 2027: 2 vCore/4 GB/40 GB "from $4.54" | Pagina: "dedicated resources", "Virtually isolated CPU, RAM, and storage"; contratto: risorse "virtuellement dédiée", obbligo di mezzi | [M1002][M1050] |
| **Contabo** | Cloud VPS 10: 4 vCPU/8 GB/75 GB NVMe 4,50 €/mese (guida terzi, prezzi "as of February 2026", 12 mesi); 5,36 € IVA incl. per un'altra fonte | Guida: Cloud VPS "shared vCPU"; terzi: "allocated RAM" [M1036]; misura 6 mesi: RAM reale [J1015] | [M1037][M1036] |
| **Aruba** | Cloud VPS OpenStack O2A4: 2 vCore/4 GB/40 GB 6,29 €/mese IVA escl. (directory, piano aggiunto 12/11/2025); nel listino VPC "RAM (+1 GB) 2,40 €/mese" | Non trovato | [M1055][M1056] |
| **Hostinger** | KVM 1: 1 vCPU/4 GB/50 GB 6,49 $/mese in promo 24 mesi, rinnovo 11,99 $ | "dedicated resources, such as CPU power, RAM, or disk space" | [M1010] |
| **DigitalOcean** | Basic 2 vCPU/4 GB 24 $/mese; v5 Shared: memoria a parte, 0,0162 $/ora per 4 GB | Pagina: "your own set of resources" | [M1007][M1017] |
| **Vultr** | Cloud Compute HP AMD 2 vCPU/4 GB 24 $/mese (recensione marzo 2026); 8 GB 48 $ | — | [M1018] |
| **Linode/Akamai** | 4 vCPU/8 GB 48 $/mese (guida luglio 2026) | — | [M1040] |
| **Scaleway** | **non letto: tutte le pagine bloccate** | — | M1005, M1021, M1041 |
| Piccoli | Host & Tech: "RAM is hard-allocated and reserved ... Other VPS users ... cannot take your RAM, even if they're sitting idle" | RAM fissa come argomento di vendita | [M1027] |

### 1b. Chi lo fa già (concorrenti e "in casa"), nuovi rispetto a J1/K2

- **Azure Coach** (Microsoft, in casa): CoachVM con parte garantita (memoria fisica) e parte "oversubscribed" (memoria
  virtuale che può essere tolta e messa su disco); previsioni a finestre di 4 ore, controllo ogni 20 secondi,
  "trim cold pages", migrazione come ultima risorsa; "+26% more VMs"; peggioramento p99 nei carichi sensibili al massimo
  10% con la sua politica, fino a 1,8 volte se la parte garantita è troppo piccola; costo: 2 hyper-thread per server
  per il tracciamento [fonte: M1042]. È ricerca pubblicata, "before fully deploying Coach, which takes multiple years"
  [fonte: M1042]: **non è un prodotto in vendita a terzi**.
- **ZAP-Hosting** (in casa): ballooning di default sui VPS, il cliente può spegnerlo e avere "the memory you purchased
  as a fixed amount" [fonte: M1025]. È overcommit dichiarato, ma con il meccanismo più semplice (balloon), senza NVMe
  gestito.
- **netcup** (in casa): due prodotti sullo stesso KVM, VPS con RAM in comune e Root Server con RAM esclusiva, prezzo
  per 4 GB 8,26 € contro 12,93 € [fonte: M1045][M1006][M1046]. Come lo fa tecnicamente non è scritto.
- Già nelle schede: Google E2, AWS T [K2010][K2015], VMware, MEXT, Sangfor, memtierd, OpenStack 1,5:1 (J1, K2).

### 1c. Avvocato del diavolo: chi NON compra

- **Hetzner** dichiara di riservare la RAM piena anche alle VM spente [M1013] e vende per descrizione di prodotto
  [M1016]: la cultura è "risorse piene"; inoltre ha i prodotti economici "non disponibili", cioè oggi non vende
  nemmeno le VM che ha già sul listino [M1001]. Un'azienda che non accetta ordini nuovi può volere più capacità
  (difende) oppure scegliere di non crescere a questi prezzi (attacca) [deduzione: non si sa quale delle due].
- **IONOS, Hostinger, OVH (pagina), Host & Tech** scrivono "guaranteed"/"dedicated" [M1043][M1010][M1002][M1027]: per
  loro un livello NVMe sotto la RAM venduta rischia la pubblicità ingannevole [deduzione, non verificata con un parere
  legale].
- **DigitalOcean** sta spostando la crescita sull'AI (ricavi +40% trainati dai clienti AI, ARR AI +288%) [fonte:
  M1052]: le VPS piccole non sono la sua priorità [deduzione].
- **OVH:** 62% dei ricavi 2025 dal "cloud privato" (bare metal + Hosted Private Cloud VMware), 20% dal cloud pubblico che
  comprende i VPS [fonte: M1033, letto in parte]. La parte dove serviamo (VPS e cloud pubblico KVM) è una minoranza; il
  Hosted Private Cloud è VMware, che il tiering ce l'ha già [J1].

### 1d. Difensore: chi compra

- **I provider a due livelli (netcup, ZAP)** hanno già il prodotto "RAM non garantita" e il contratto adatto
  [M1045][M1025]: non devono cambiare promessa, devono solo farlo meglio del ballooning (meno lentezza, più VM).
- **I provider con contratto "virtualmente dedicato" e obbligo di mezzi (OVH)** [M1050]: il contratto lo permette; il
  rischio è solo di reputazione [deduzione].
- **Tutti i provider con RAM cara rispetto al prezzo di vendita**: Contabo, OVH VPS, Hetzner CX, Aruba hanno tempi di
  ritorno di 30-83 mesi per 1 GB di DRAM nuovo [calcolo M1]; per loro liberare RAM su host esistenti è l'unico modo di
  vendere di più senza perdere soldi [deduzione].
- **Il modello Azure** ("guaranteed + oversubscribed, opt-in at a discount") [M1042] è la forma contrattuale che risolve
  il problema "RAM garantita": il provider crea una linea nuova, più economica, invece di cambiare quella esistente.

## 2. Come vendono la RAM: un livello NVMe sotto è permesso?

- **Contratti letti:** Hetzner AGB 2.0.1 (17/11/2026): nessuna clausola sulla RAM; il servizio è "based on the
  product description" e Hetzner si riserva "technical and other changes within the scope of what is reasonable"
  [fonte: M1016]. OVH CP VPS (10/4/2025): risorse "partagés entre les VPS ... Une partie de ces Ressources est toutefois
  virtuellement dédiée", "obligation de moyens", agente sull'hypervisor che sorveglia l'uso [fonte: M1050].
- **Pagine prodotto (che contano come descrizione del prodotto):** IONOS "Garantierte Ressourcen", Hostinger "dedicated
  resources", OVH "dedicated resources" e "Virtually isolated ... RAM" [M1043][M1010][M1002]; netcup VPS RAM in comune
  [M1006][M1045]; Hetzner niente sulla RAM [M1012-M1014].
- [deduzione] Quindi: **permesso senza cambiare niente** per netcup (VPS) e ZAP; **probabilmente permesso dal contratto
  ma non dalla pagina** per OVH; **da evitare sulla linea esistente** per IONOS e Hostinger, possibile solo come linea
  nuova; Hetzner non dice niente (non verificato cosa ne pensi). Nessun parere legale letto: è un punto da verificare.

## 3. Chi paga, chi firma, quanti host, quanto vale

### 3a. Chi firma
- Hostinger: il COO, con delega su infrastruttura, capacità e acquisti hardware [K2062]. Piccoli provider: il
  fondatore [K2063]. Contabo: CEO Stephan Wolfram da luglio 2025, proprietà KKR (maggioranza dal 2022) e Oakley
  [fonte: M1036, directory di terzi]. Hetzner: famiglia del fondatore e direzione con Stephan Konvicka e Günther Müller
  [fonte: M1047, letta in parte]. [deduzione] Nei provider a capitale privato (Contabo/KKR) una leva sul margine si
  presenta al CEO e al fondo; in quelli familiari (Hetzner) alla direzione tecnica.

### 3b. Quanti host (dati pubblici)
- **OVHcloud:** "500 000 serveurs", 44 datacenter, 1,6 M di clienti (2025) [fonte: M1033]; le gamme eco (Kimsufi,
  SoYouStart, Rise) sono "plus de 100 000 serveurs ... environ un quart du parc" [fonte: M1033]; 58.000 server prodotti
  nel 2025, 37.000 nel 2024; capex hardware 227,5 M€ nel 2025 [fonte: M1033]; valore lordo "Servers and other IT"
  1.316 M€ al 28/2/2026 [fonte: M1030]. Quanti di questi siano host di VPS non è scritto.
- **Hetzner:** "mehrere hunderttausend Servern"; server costruiti nel 2024: 28.898 a Gunzenhausen e 27.958 a Falkenstein
  [fonte: M1048, letta in parte]. Quota cloud non scritta.
- **Contabo:** "over 575,000 servers" e oltre 300.000 clienti (directory di terzi, probabilmente conta le istanze, non
  gli host fisici) [fonte: M1036] — numero non verificabile.
- **DigitalOcean:** oltre 680.000 clienti, ~180 MW di capacità impegnata [fonte: M1052]; nessun numero di host trovato.
- Vultr: "Over 80,000,000 Cloud Servers Launched" (istanze create in totale, non host) [fonte: M1024].
- [deduzione] Nessun provider pubblica il numero di host VPS: il mercato in host si può solo stimare. Per OVH, se fra i
  ~400.000 server non eco anche solo il 5% fossero host KVM di VPS/cloud pubblico, sarebbero ~20.000 host: è
  un'ipotesi, non un dato.

### 3c. Quanto vale per host (calcolo M1, due modi)

Programmi: `calcoli/M1_ricavo_host.py` → `M1_ricavo_host.out` (metodo A: VM intere del piano più piccolo, costo NVMe
per VM); `calcoli/M1_ricavo_host.awk` → `M1_ricavo_host_awk.out` (metodo B: GB continui, costo NVMe per GB, e in più
due prezzi della **sola RAM**: DigitalOcean v5 e Aruba VPC). Ipotesi: host da 512 GB, quota fredda 25-35% [J1034,
A029], tutte le VM in più vendute (tetto), NVMe 22.600 $ per 30 TB [J1035] in mirror, ammortizzato in 5 anni; cambio
1 € = 1,1836 $ [K2005]; nostra quota 25%.

| Provider (piano) | €/GB-mese | Ricavo lordo/anno per host, fredda 25-35% (A / B) | Netto dopo NVMe, nostra quota 25% (A) |
|---|---|---|---|
| Contabo VPS 10 | 0,56 | 1.134-1.836 / 1.152-1.861 | 172-279 € |
| OVH VPS-1 | 0,96 | 1.933-3.130 / 1.964-3.172 | 366-592 € |
| Hetzner CX23 | 1,50 | 3.019-4.888 / 3.067-4.954 | 637-1.031 € |
| Aruba O2A4 | 1,57 | 3.170-5.133 / 3.220-5.202 | 675-1.092 € |
| netcup VPS 500 | 2,06 | 4.163-6.740 / 4.229-6.832 | 859-1.391 € |
| Hostinger KVM 1 (rinnovo) | 2,53 | 5.105-8.266 / 5.187-8.378 | 1.132-1.833 € |
| IONOS M+ | 3,00 | 6.048-9.792 / 6.144-9.925 | 1.180-1.911 € |
| Hetzner CPX22 / DO / Vultr / Linode | 5,00-5,07 | 10.075-16.546 / 10.235-16.771 | 2.277-3.773 € |
| Solo RAM (Aruba VPC / DO v5), metodo B | 2,40 / 2,50 | 4.915-8.264 | 1.218-2.048 € |

- I due metodi danno gli stessi numeri entro il 2-4% (la differenza è l'arrotondamento a VM intere e il costo NVMe
  per VM o per GB) [calcolo M1].
- **Scenario prudente Azure (+26% di VM, cioè +133 GB):** ricavo lordo 864 € (Contabo) - 8.098 € (DO) l'anno per host
  [calcolo M1, due modi].
- **Il prezzo della sola RAM** (2,40-2,50 €/GB-mese, due fonti indipendenti [M1056][M1007]) è più alto del prezzo per
  GB dei VPS europei economici (0,56-2,06 €): [deduzione] chi vende VPS economici incassa per la RAM meno di quanto il
  mercato la valuta da sola, cioè ha margini stretti sulla RAM.
- **Mesi di affitto per ripagare 1 GB di DRAM nuovo (~47 €/GB [K2062]):** Contabo 83, OVH VPS 49, Hetzner CX 31, Aruba
  30, netcup 23, Hostinger 18,5, IONOS 15,6, DO/Vultr/Linode 9 [calcolo M1, due modi]. [deduzione] Per i provider
  europei economici comprare RAM nuova oggi si ripaga in 2,5-7 anni, più della vita utile tipica del server: liberarla
  è l'unica crescita che conviene.
- Confronto con il memo: R1 (solo Hetzner CX23) dava 3.067-4.954 € lordi: confermato come caso basso; con i prezzi
  IONOS, Hostinger, DO il ricavo per host sale di 2-3 volte.

## 4. La CPU (o rete e disco) limita le VM in più?

- **Dato pubblico più forte (Azure, oltre un milione di VM, maggio 2024):** la CPU è il collo di bottiglia per nuove VM
  il 69% delle volte, la memoria il 29%, la rete il 2%; facendo overcommit della CPU il collo passa alla memoria (49%) e
  alla rete (18%); "CPU is usually the most underutilized resource", la maggior parte delle VM ha CPU media sotto il 50%
  [fonte: M1042]. [deduzione] Cioè: se il provider vende già CPU condivisa, la memoria diventa il limite e liberarla
  serve; se vende CPU dedicata, la CPU arriva prima.
- **Rapporto vCPU per thread (calcolo M1):** host ipotetico con un EPYC 9645 (96 core, 192 thread [M1051], la CPU dei
  netcup G12 [M1045]) e 512 GB: i piani da 2 vCPU/4 GB portano da 1,33 a 1,77-2,04 vCPU per thread con le VM in più;
  Hostinger (1 vCPU/4 GB) da 0,67 a 0,89-1,02. Il default di OpenStack permette 16 vCPU per core [J1029]. [deduzione]
  Sulle linee a CPU condivisa il limite di regola è lontano; quello vero è la contesa: steal time sopra 5% "red flag"
  [fonte: M1027]. **Da misurare nella prova 1** (aggiungere lo steal time e la p99 della CPU).
- **Rete:** Hetzner: host con 10 Gbit condivisi, "you can expect about 300-500 Mbits" per VM [fonte: M1012][M1014];
  più VM per host = meno banda a testa [deduzione].
- **Disco (nuovo, non considerato nel memo):** ogni VM in più porta il suo disco: 10 GB per GB di RAM (Hetzner CX),
  16 (netcup), 30 (IONOS) [M1013][M1006][M1044]. Nel calcolo il disco in più + il livello di swap costa 444-2.148 €
  l'anno per host con i prezzi NVMe del 2026 (6,5 volte l'anno prima [J1035]) [calcolo M1]: toglie dal 9% al 39% del
  ricavo lordo (il 39% per Contabo). Azure: l'SSD è la risorsa più "avanzata" (54% inutilizzato) [M1042], quindi il
  disco locale spesso c'è già [deduzione, non verificato per i provider VPS].

## 5. Hosting che dichiarano già overcommit o swap della RAM

| Chi | Cosa dichiara | Fonte |
|---|---|---|
| ZAP-Hosting | Ballooning attivo di default: "your VPS will show less memory than you purchased", spegnibile dal pannello; consiglia di lasciarlo acceso | [M1025] |
| netcup | VPS: CPU, RAM e storage "allocated dynamically", in comune; Root Server: RAM esclusiva | [M1006][M1045] |
| OVH | Contratto VPS: risorse condivise, parte "virtuellement dédiée", agente di sorveglianza sull'hypervisor | [M1050] |
| Azure (Coach) | Parte garantita + parte oversubscribed, proposta come opzione scontata | [M1042] |
| Google E2, AWS T | Overcommit dichiarato (schede K2) | [K2010][K2015] |
| Contro: Host & Tech, Hetzner | RAM riservata anche se ferma / anche a VM spente | [M1027][M1013] |

## 6. Domande del giro 4 (sintesi per il tema)

1. **Chi lo vende già:** nessun prodotto commerciale nuovo per provider KVM trovato oltre a quelli delle schede J1/K2;
   nuovi "in casa": Azure Coach, ZAP (ballooning), netcup (VPS a RAM condivisa) [M1042][M1025][M1045].
2. **In casa?** Sì, con il metodo semplice (ballooning, pool) nei provider medi [M1025][M1045], con il metodo completo
   solo nei giganti [M1042]. Nessun provider medio descrive un livello NVMe gestito.
3. **Chi paga e quanto:** sezione 3; a noi 170-3.800 € l'anno per host da 512 GB, secondo il prezzo per GB.
4. **Difendibile?** Il metodo di Azure è pubblico nei dettagli [M1042]: copiarlo è possibile per un gigante, molto
   meno per un provider con pochi ingegneri. Resta difficile da copiare: previsione per finestre + misura della perdita
   per VM + prodotto "linea scontata" chiavi in mano [deduzione].
5. **Perché noi:** i provider medi non hanno il team di Azure; il nostro modo diverso diventa più preciso: **non
   toccare la RAM "garantita" venduta oggi, ma creare con il provider una linea nuova "parte garantita + parte
   elastica", più economica**, come Coach [M1042] e come i VPS netcup [M1045], misurata per VM.
6. **Cosa testare (oltre alle prove 1 e 5 del memo):** (a) nella prova 1 aggiungere CPU condivisa e misurare steal time
   e p99 con +26% e +35% di VM; (b) usura e spazio NVMe con il disco delle VM in più; (c) confronto con il ballooning
   semplice tipo ZAP (è il concorrente in casa più vicino); (d) nella prova 5 (sì di Mirko) chiedere ai provider: avete
   una linea "RAM non garantita"? la accettereste come linea nuova scontata?
7. **Verdetto: regge con condizioni**, con il segmento più stretto e più chiaro (sotto).

## 7. Verdetto: **regge con condizioni**

Non cade: il metodo è provato su VM vere da Azure (+26% di VM [M1042]); provider medi già vendono RAM non garantita
(netcup, ZAP [M1045][M1025]); il contratto di OVH non promette RAM fisica [M1050]; e per i provider europei economici
comprare RAM nuova si ripaga in 2,5-7 anni [calcolo M1], quindi il dolore c'è.

Cosa cambia rispetto al memo, con prove:
1. **Segmento:** prima i provider che hanno già (o accettano) una linea "RAM non garantita" e quelli con prezzo per GB
   alto; non le linee vendute come "garantite" (IONOS, Hostinger) se non come linea nuova [M1043][M1010].
2. **Ricavo per host:** non un numero solo ma 170-3.800 € l'anno a noi per host da 512 GB, 10 volte di differenza tra
   provider [calcolo M1]; i provider con più dolore (Contabo, OVH VPS) danno il ricavo più basso.
3. **Costi dimenticati:** il disco delle VM in più toglie il 9-39% del ricavo; la CPU condivisa va misurata [calcolo M1][M1042].
4. **Numero di host VPS:** non pubblicato da nessuno; OVH ~500.000 server totali, Hetzner "centinaia di migliaia"
   [M1033][M1048].

Condizioni: prova 1 con CPU condivisa e +26-35% di VM a p99 accettabile; un provider che accetta una linea
"garantita + elastica" (prova 5, serve il sì di Mirko); prezzo del pilot tarato sul prezzo per GB del provider.

## Cosa non ho potuto verificare

- Prezzi ufficiali di oggi di Contabo, Scaleway, Aruba, Vultr, Linode (siti bloccati): Contabo da guida di febbraio
  2026, Vultr da recensione di marzo 2026 (prima del secondo aumento di Hetzner di giugno: forse oggi più alti),
  Scaleway non trovato. IONOS DE: non è chiaro se i 12 € includono l'IVA (la pagina IT dice IVA esclusa).
- Numero di host VPS di qualsiasi provider; quota dei server OVH/Hetzner usata per VPS.
- Uso della CPU degli host dei provider VPS (solo il dato Azure, su VM di clienti diversi da quelli delle VPS).
- Se le clausole "dedicated/garantiert" vietano davvero un livello NVMe (nessun parere legale letto).
- Se Hetzner, che riserva la RAM anche alle VM spente [M1013], sarebbe interessato a recuperarla.
- Chi firma da Hetzner, IONOS, OVH, Aruba per acquisti di software di infrastruttura (non trovato).
