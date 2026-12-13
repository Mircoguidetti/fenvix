# Q3 — Candidato 1 (memoria a livelli DRAM+NVMe per host KVM di hosting provider): cosa si vende, quanto costa, come si fa pagare

Ricerca del 13/12/2026, giro 12. Prefisso ID: Q3. Ruolo: prima avvocato del diavolo, poi difensore.
Lette prima: `istruzioni-giro12.md`, `istruzioni-ricercatori.md`, `istruzioni-giro4.md`, memo
`docs/memos/ricerca-prodotto-14-12.md`, schede `temi/O1`, `temi/O2`, `temi/P1`, `temi/M1`, `registro.md`.

**Pagine lette per intero (53):** Q3001, Q3002, Q3003, Q3004, Q3005, Q3008, Q3009, Q3010, Q3011, Q3012, Q3013, Q3015,
Q3016, Q3017, Q3018, Q3019, Q3020, Q3021, Q3022, Q3023, Q3024, Q3025, Q3026, Q3027, Q3028, Q3031, Q3032, Q3033, Q3034,
Q3036, Q3038, Q3039, Q3042, Q3043, Q3044, Q3045, Q3046, Q3048, Q3049, Q3050, Q3052, Q3053, Q3054, Q3055, Q3056, Q3057,
Q3061, Q3063, Q3064, Q3071, Q3072, Q3073, Q3076.
**Lette in parte (4):** Q3047 (Dynatrace, parte sulle metriche e sul prezzo), Q3059 (Virtuozzo, parte licenze),
Q3068 e Q3070 (listini datacenterdisk: righe dei modelli citati). **Scaricata e non letta:** Q3069. **Doppione:** Q3075
(= M3048, già letta e riletta). Rilette da giri precedenti: M3048, M1042 (Coach), P1021, K2035/J1024 (prezzo MEXT).
**Bloccate o vuote (18):** Q3006 (VirtFusion prezzi, pagina vuota senza script), Q3007 (403), Q3014 (vuota), Q3029,
Q3030 (403), Q3035 (newegg, 7 pagine 403), Q3037 (404), Q3040, Q3041 (403), Q3051 (403), Q3058 (403), Q3060, Q3062
(403), Q3065, Q3066 (403), Q3067 (404), Q3074 (404), Q3077 (403).
**Ricerche web usate:** 19 su 40. Calcoli: `calcoli/Q3_prezzi.py` → `Q3_prezzi.out`, rifatto in `calcoli/Q3_prezzi.awk`
→ `Q3_prezzi_awk.out` (stessi risultati; unica differenza di arrotondamento: 2,3% contro 2,2% nello scenario 1 MB/s,
valore vero 2,25%).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** listini ufficiali di Proxmox, cPanel, CloudLinux, Virtualizor, SolusVM, Datadog,
  Tuxis Insights, Microsoft SPLA (regole), pagine VMware sul Memory Tiering (strumento MTAT, risparmi dichiarati,
  dischi richiesti), brief AMD MEXT, prezzi orari AWS/Azure/GCP per piani elastici e normali (pagine ufficiali GCP,
  Vantage per AWS/Azure), schede tecniche TBW Micron 7500, prezzi dischi su Amazon UK (via datacenterdisk), previsioni
  TrendForce SSD/NAND, SNIA sull'usura, offerte "RAM garantita + elastica" di VirMach, Falconcloud, OpenVZ.
- **NON verificato:** prezzi di VirtFusion (pagina vuota; c'è solo la struttura della licenza), Virtuozzo (solo
  struttura, nessun numero), KernelCare e Imunify (403); prezzi di Turbonomic (solo da un sito di terzi, Q3072); prezzo
  attuale di AMD MEXT/RAM View (dopo l'acquisto da AMD si compra tramite OEM, nessun listino); se i provider
  accetterebbero di pagare a percentuale (nessuna fonte: va chiesto a loro, cosa che in questo giro non si fa);
  velocità di scrittura su NVMe di un host Proxmox reale con memoria a livelli (nessuna misura pubblica: solo 1 MB/s
  di TMO di Meta, P1005; gli scenari 10 e 50 MB/s sono ipotesi).
- **Revisione:** questo file NON è ancora passato da gstack né dal revisore esterno (lo fa la sessione principale).

**Cosa vendiamo e a chi:** software che gira su ogni host KVM (Proxmox, OpenStack, pannelli VPS), sposta su NVMe la
RAM fredda delle VM e così permette di vendere più VM per host; lo compra l'hosting provider (VPS e cloud piccoli e
medi). Ogni numero sotto riguarda solo questo.

## (a) Lo strumento "cosa succede se": esiste, quanto costa

**Avvocato del diavolo: esiste già, ma solo per vSphere.**
- VMware Memory Tiering Assessment Tool v3.0: nel repository ufficiale VMware (la pagina non dice il prezzo); legge da vCenter la memoria
  attiva e consumata su 24 ore, 7 e 30 giorni, prova rapporti DRAM:NVMe, dimensiona gli NVMe e calcola il TCO
  [fonte: Q3011]. VMware consiglia anche RVTools e Live Optics [fonte: Q3013] (prezzo non scritto nella pagina). Le stime di risparmio
  (26,6-45,9% sul costo d'acquisto, 16.600-95.000 $ per host) le fa il team commerciale [fonte: Q3012].
- AMD RAM View non è uno strumento gratuito a sé: "comes with MEXT"; la prova di concetto è gratuita [fonte: Q3015].
- La misura della RAM fredda per macchina è già nel kernel: DAMON_STAT dalla 6.17, costo sotto lo 0,1% di una CPU
  [fonte: Q3049].

**Difensore: per KVM nessuno risponde alla domanda vera.**
- MTAT misura il risparmio in hardware nuovo ("TCO" sul solo hardware) e solo per vSphere [fonte: Q3011]; non dice
  "quante VM in più con quale rischio".
- Per Proxmox esistono solo cruscotti e calcolatori: Tuxis Insights per cluster, gratis con 3 giorni di storico,
  18-45 € al mese, controlla anche il ballooning ma non misura la memoria fredda [fonte: Q3044]; Dynatrace e
  Datadog danno metriche e PSI, non memoria fredda [fonte: Q3047, Q3048]; i calcolatori gratuiti trattano lo swap
  come "emergency buffer, not extra capacity" [fonte: Q3045] e dicono "RAM overcommit is risky" [fonte: Q3046].
- OpenStack Watcher (strategia noisy neighbor) è "proof of concept that is not meant to be used in production"
  [fonte: Q3073]; il working set per cgroup non è ancora un'interfaccia standard del kernel [fonte: Q3050]; DAMON_STAT
  dà numeri per macchina, non per VM in una flotta [fonte: Q3049].
- La domanda esiste: un utente Proxmox chiede "can I add more VM's or is it full?" e la risposta è "No one can answer
  this, because 'it depends'"; l'utente insiste: "What they want to know is can I run more workload or not?"
  [fonte: Q3052].
- [deduzione] Lo strumento di misura non si vende caro da solo, ma è il **contenuto naturale del
  pilot a prezzo fisso**: report per VM (fredda/calda, P80 come Coach), VM in più possibili, scritture su disco
  previste. Prezzo di riferimento per un cruscotto per cluster: 0-45 € al mese [fonte: Q3044]; per host:
  15-18 $ al mese [fonte: Q3048].

## (b) Garanzia per VM (parte garantita + parte elastica) e piani "burstable"

- **I piani elastici dei grandi cloud sono venduti come CPU, non come RAM** (dietro, AWS e GCP fanno overcommit anche della memoria [fonte: K2010, K2015]). AWS T3: crediti CPU, memoria fissa per il cliente [fonte: Q3008];
  Azure Bsv2: base CPU 20-40% [fonte: Q3010]; GCP E2: "dynamic resource management", costo complessivo -31% rispetto
  a N1 [fonte: Q3016, Q3017].
- Sconto del piano elastico sul normale (calcolo `Q3_prezzi`, sezione A): AWS t3.large 0,0832 $/h contro m5.large
  0,096 → **13,3%** [fonte: Q3023, Q3022]; Azure B2s v2 contro D2s v5 → **13,3%** [fonte: Q3024, Q3025]; GCP
  e2-standard-2 0,067 contro n2-standard-2 0,0971 → **31,0%** [fonte: Q3020, Q3021]; netcup VPS contro RS →
  **36,1%** (prezzi della scheda M1).
- **Lo schema "RAM garantita + elastica" esiste nell'hosting piccolo:** VirMach "Cheap High RAM VPS": "a minimum of
  50% of your allocation is guaranteed to be RAM, and the remaining 50% may be swap space", 48-96 GB a 34-52 $ al mese
  = 0,54-0,71 $/GB-mese [fonte: Q3057; pagina © 2022, piani "Coming Soon"]; Falconcloud vende RAM con base garantita
  più burst [fonte: Q3054]; l'OpenVZ offriva "up to 5x more RAM" [fonte: Q3056]. Ma la RAM burstabile dell'era OpenVZ
  è diventata "obsolete" quando la RAM è diventata economica [fonte: Q3053]. [deduzione] Con la DRAM tornata cara
  (rincari 2026, scheda O2; DRAM +10-15% nel 4° trim. 2026 [fonte: Q3031]) la ragione per cui era sparita si inverte.
- **Azure Coach** (rilettura M1042): parte garantita = P80 su finestre di 4 ore; il 99% delle VM accede meno del 5%
  alla parte oversubscribed; "CoachVMs can be opt-in and discounted"; sotto-allocare la parte garantita costa fino a
  1,8 volte di peggioramento [fonte: M1042].
- [deduzione] Due modi di venderla per il provider: (1) **nascosta** (overcommit silenzioso, il cliente finale non vede
  niente; il valore resta tutto al provider, come nel calcolo M1); (2) **dichiarata** (piano "RAM garantita X + elastica
  Y" con sconto). Se il provider sconta come i cloud (13-36%), una parte del valore va al cliente finale e la nostra
  percentuale va calcolata sul valore che resta. Il nostro software deve dare in entrambi i casi la **misura per VM**
  di quanta parte garantita è stata rispettata (serve al provider per gli SLA e a noi per la verifica del valore).

## (c) Budget di scrittura del disco

- VMware chiede dischi di classe D con ≥7.300 TBW oppure Mixed Use ≥3 DWPD [fonte: Q3013]; RI con 7% di
  over-provisioning contro MU con 28%, stessa NAND [fonte: M3048]. Micron 7500 PRO 3,84 TB = 7.008 TBW (1 DWPD);
  7500 MAX 3,2 TB = 17.520 TBW (3 DWPD), stessa NAND [fonte: Q3028].
- Calcolo `Q3_prezzi` sezione B (garanzia 5 anni): RI 3,84 TB regge **44 MB/s** continui; MU 3,2 TB regge **111 MB/s**.
- **Il MU costa quasi come il RI per TB nella stessa famiglia:** Solidigm D7-P5520 7,68 TB 5.256,22 £ (684,40 £/TB)
  contro D7-P5620 6,4 TB 4.388 £ (685,62 £/TB) → **+0,2%** [fonte: Q3070]; Kioxia CD8P-R 3,84 TB 3.513,29 £ contro
  CD8-V 3,2 TB 3.347,12 £ → **+14,3%** per TB [fonte: Q3064, Q3070]. Per TB scritto: 0,375 £ (RI) contro 0,125 £ (MU)
  [deduzione: TBW = DWPD × capacità × 1.825 giorni].
- Scenari di scrittura (1 MB/s = TMO di Meta [fonte: P1005]; 10 e 50 MB/s = ipotesi): 1 MB/s = 2,25% del budget RI,
  0,9% del MU, usura 12 £/anno (RI) o 4 £ (MU); 10 MB/s = 22,5% RI, 9% MU, 118 £ o 39 £; **50 MB/s = 112,5% del
  budget RI (fuori garanzia), 45% del MU, 591 £ o 197 £ l'anno**.
- Prezzi: SSD enterprise +15-20% nel 4° trim. 2026 [fonte: Q3031, Q3032]; NAND -0-5% nel 1° trim. 2027 e calo
  generale dal 2° trim. 2027 [fonte: Q3033]. SNIA: con disco pieno sotto il 60% e TRIM il WAF è vicino a 1, si fa
  over-provisioning creando un namespace più piccolo, e l'usura si legge con `nvme smart-log`
  (data_units_written, percentage_used) [fonte: Q3076].
- [deduzione] Il budget di scrittura è un **pezzo del prodotto**, non un costo nascosto: il software deve limitare le
  scritture al budget del disco (come TMO, "down to 1MB/s" [fonte: P1005]) e mostrarlo al provider. Con un disco MU
  l'usura vale 4-197 £/anno per host, piccola rispetto al valore per host (690-9.320 €/anno netti, M1). Con un RI
  senza limite a 50 MB/s il disco esce di garanzia: è un rischio vero da scrivere nel contratto.

## (d) Come si fa pagare il software per hosting provider

- **Tutti a prezzo fisso per unità (nodo, socket, account), nessuno a percentuale:** Proxmox 120-1.100 € per socket
  l'anno, i core non contano [fonte: Q3001]; cPanel 29,99-69,99 $ al mese per numero di account, +0,49 $ per account
  in più [fonte: Q3002]; CloudLinux 7-18 $ al mese per server [fonte: Q3003]; Virtualizor 95-195 $ l'anno per nodo
  [fonte: Q3004]; SolusVM 132,50 l'anno per nodo con VPS illimitate, "64,000+ deployments" (venditore) [fonte: Q3005];
  VirtFusion per cluster con opzioni per hypervisor [fonte: Q3036]; Virtuozzo per core fisici e spazio disco, chiavi
  mensili [fonte: Q3059]; Imunify per server a scaglioni di utenti [fonte: Q3061]; listino rivenditore NodeSpace con
  Proxmox 30-100 $ per socket al mese [fonte: Q3043]; XCP-ng/XO 600 € al mese per qualsiasi numero di server
  [fonte: Q3038].
- **Pagamento a consumo dichiarato ogni mese esiste già nell'hosting:** Microsoft SPLA, il provider dichiara ogni mese
  l'uso e paga quello, minimo 100 $ al mese, contratto 3 anni [fonte: Q3063]; Virtuozzo a consumo [fonte: Q3039].
- **Precedenti a percentuale del risparmio (fuori dall'hosting):** Redress "a fixed fee, or 25% of what we save you",
  "No saving, no fee" [fonte: Q3042]; CloudPilot AI "Pay-as-you-save (% of savings)" [fonte: Q3072].
- **Prodotti di riferimento sullo stesso valore:** MEXT 3,99 $/GB/anno prima di AMD [fonte: K2035, J1024] → 682 $/anno
  per 171 GB spostati; VCF 350 $ per core di listino → 22.400 $/anno per 64 core [fonte: Q3042]; Turbonomic circa
  18,80 $ per VM al mese → 22.560 $/anno per 100 VM [fonte: Q3072, sito di terzi].
- Costo annuo per host (2 socket, 64 core, 100 VPS) dei software che il provider già paga: da 95 $ a 2.200 € l'anno
  (calcolo `Q3_prezzi` sezione C). [deduzione] Il pannello e l'hypervisor costano poco; il nostro prezzo per host
  (sotto) è dello stesso ordine o più alto, quindi va legato al valore misurato, non a un listino.

### Tre modelli di prezzo, calcolati in due modi (`Q3_prezzi` sezione D, quota fredda 25% = 171 GB per host da 512 GB, valore netto da `M1_ricavo_host.out`)

| Piano tipo del provider (M1) | valore netto €/anno per host | **M-A** 30 €/host/mese fissi (360 €) | **M-B** 0,25 €/GB liberato/mese (513 €) | **M-C** 25% del valore verificato | pilot 10 host × 3 mesi |
|---|---|---|---|---|---|
| Contabo Cloud VPS 10 | 690 | 52,2% del valore | 74,3% | 172 € | 431 € |
| OVH VPS-1 | 1.462 | 24,6% | 35,1% | 366 € | 914 € |
| Hetzner CX23 | 2.548 | 14,1% | 20,1% | 637 € | 1.592 € |
| netcup VPS 500 | 3.435 | 10,5% | 14,9% | 859 € | 2.147 € |
| DigitalOcean Basic 4 GB | 9.320 | 3,9% | 5,5% | 2.330 € | 5.825 € |

- **M-A (quota fissa per host)** come Proxmox, SolusVM, Datadog. Facile da comprare, ma per i provider economici
  prende oltre metà del valore (52% su Contabo) e per quelli cari lascia sul tavolo il 96%. Non rispetta la regola
  "percentuale del valore". [deduzione] Va bene solo per lo strumento di misura o come prezzo del pilot.
- **M-B (per GB liberato al mese)**, come SPLA (uso dichiarato ogni mese) e MEXT (per GB). Si conta dalla macchina
  (GB spostati su NVMe, letti dall'host), senza guardare i conti del cliente. Ma il valore di un GB va da 0,34 a
  4,54 € al mese a seconda del listino (calcolo D): un prezzo unico è troppo caro per i provider economici e troppo
  basso per quelli cari. [deduzione] Regge come **unità di misura** della percentuale, non come prezzo unico.
- **M-C (25% del valore verificato)** = (VM in più vendute × prezzo di listino del provider − costo dei dischi
  NVMe) × 25%. Segue la regola alla lettera e ha precedenti (Redress 25%, CloudPilot). Il punto debole è la
  verifica: il numero delle VM vendute in più è del provider. [deduzione] Si chiude combinando M-B e M-C: noi
  misuriamo sull'host i GB liberati (dato nostro, come la dichiarazione SPLA) e li moltiplichiamo per il prezzo per
  GB del listino pubblico del provider (dato pubblico); la percentuale si applica a quel prodotto, meno il costo dei
  dischi. Così il valore è verificabile senza leggere la fatturazione del cliente.
- **Quale regge meglio la regola "pilot fisso, poi percentuale del valore verificato":** **M-C con la misura di M-B**.
  Pilot fisso = strumento di misura + attivazione su 10 host per 3 mesi a 431-5.825 € (25% del valore atteso nel
  periodo). Dopo il pilot, 25% del valore misurato: 172-2.330 € per host l'anno a quota fredda 25%
  (fino a 279-3.773 € a quota 35%, M1). M-A solo se il cliente rifiuta la percentuale (decisione di Mirko).

## Domande 1-7 (istruzioni-giro4)

1. **Concorrenti.** VMware Memory Tiering (solo vSphere/VCF, licenza per core [fonte: Q3042], strumento di misura
   nel repository VMware, prezzo non scritto [fonte: Q3011]); AMD MEXT (solo CPU AMD, tramite OEM [fonte: Q3015]); per KVM gratuito: DAMON_RECLAIM,
   TMO/Senpai, zswap (P1), DAMON_STAT per la misura [fonte: Q3049]. Nessun prodotto a pagamento per KVM/Proxmox
   trovato in questo giro, né per il tiering né per la misura "quante VM in più" [fonte: Q3044, Q3047, Q3073].
2. **Se lo fanno in casa.** Sì, i provider già fanno overcommit e swap a mano (VirMach dichiara 50% swap
   [fonte: Q3057]); Proxmox ha ballooning (controllato da Tuxis [fonte: Q3044]). Ma la risposta della comunità alla
   domanda "posso mettere più VM?" è "it depends" [fonte: Q3052]: manca la misura con il rischio.
3. **Chi paga e quanto.** Paga il provider; 172-2.330 € l'anno per host a quota fredda 25% (M-C), pilot 431-5.825 €
   (tabella sopra). Confronto: oggi paga da 95 $ a 2.200 € l'anno per pannello e hypervisor sullo stesso host (sezione C).
4. **Difendibilità contro "lo rifaccio con Claude e open source".** Debole sul pezzo tecnico (DAMON, zswap, swap su
   NVMe sono gratis). [deduzione] Si difende con: la misura per VM con rischio (P80 garantito come Coach [fonte:
   M1042]); il controllo del budget di scrittura e della garanzia del disco (sezione c); il contatore del valore che
   serve per il prezzo a percentuale; l'integrazione con i pannelli (SolusVM, Virtualizor, VirtFusion, Proxmox).
   Nessuno di questi è un brevetto: è vantaggio di tempo e di dati raccolti.
5. **Domande da investitore / metodo diverso.** "Quanto vale un host?" → 690-9.320 € netti l'anno, a noi 172-2.330 €:
   servono molti host: 429-5.797 host per 1 milione € l'anno a noi (calcolo `Q3_prezzi`, ultima sezione). "Perché Proxmox non lo aggiunge?" → rischio scritto in O1.
   Metodo diverso: vendere prima la **misura** come pilot fisso (la domanda è provata da Q3052), e solo dopo il
   tiering a percentuale.
6. **Cosa va testato.** (i) RAM fredda per VM con DAMON_STAT su un host Proxmox con VPS reali; (ii) MB/s scritti su
   NVMe con memoria a livelli sotto carico reale (decide RI o MU, sezione c); (iii) se il provider vende la RAM
   elastica dichiarata o nascosta (cambia il valore, sezione b); (iv) se un provider accetta il 25% misurato come in
   M-C (si sa solo chiedendo; nel giro 12 non si contatta nessuno).
7. **Verdetto: regge con condizioni.** Cosa vendere: pilot fisso = misura "quante VM in più con quale rischio" +
   attivazione su pochi host; poi 25% del valore misurato come GB liberati × prezzo per GB del listino pubblico del
   provider − dischi. Condizioni: disco MU o limite di scrittura nel software; misura per VM della parte garantita;
   prezzo per host piccolo (servono centinaia di host).

## Fatti nuovi che cambiano il memo

- Lo strumento "cosa succede se" VMware lo dà solo per vSphere (prezzo non scritto nella pagina); per KVM non esiste: è il pilot naturale.
- I piani elastici dei cloud sono venduti come CPU, non come RAM (sconto 13-31%), anche se AWS e GCP dietro fanno overcommit anche della memoria [K2010, K2015]; la RAM elastica esiste solo nell'hosting piccolo
  (VirMach 50% swap) ed era sparita perché la RAM costava poco.
- Il disco MU costa per TB come il RI (Solidigm +0,2%, Kioxia +14,3%) e regge 3 volte le scritture: imporre MU costa
  poco; a 50 MB/s un RI esce di garanzia.
- Nessun software per hosting si fa pagare a percentuale; il precedente utile è SPLA (uso dichiarato ogni mese).

## Cosa non ho potuto verificare

- Prezzi di VirtFusion, Virtuozzo, KernelCare, Imunify (pagine vuote o 403).
- Prezzo attuale di AMD MEXT/RAM View dopo AMD (nessun listino pubblico).
- Velocità di scrittura reale su NVMe per un host di VPS con memoria a livelli (nessuna misura pubblica oltre TMO).
- Se i provider accettano la percentuale o la quota per GB (serve chiedere; vietato in questo giro).
- I prezzi Amazon UK sono al dettaglio con IVA; i prezzi pagati dai provider (contratti) non sono pubblici.
- Q3069 (Kioxia CM7) scaricata e non letta: non usata.
