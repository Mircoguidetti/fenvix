# R2: candidato 1 (memoria a livelli DRAM+NVMe per host KVM di hosting provider). Chi sono i primi 10-20 clienti, canali, eventi, quanti host

Ricerca del 13/12/2026, giro 13. Prefisso ID: R2. Ruolo: prima avvocato del diavolo, poi difensore.
Lette prima: `istruzioni-giro13.md`, `istruzioni-ricercatori.md`, `istruzioni-giro4.md`, memo
`docs/memos/ricerca-prodotto-14-12.md` (sezioni 1-6), schede `temi/M1`, `temi/O2`, `temi/Q3`, `temi/O1`, `registro.md`.

**Pagine lette per intero (60):** R2002, R2004, R2006, R2007, R2008, R2009, R2010, R2013, R2014, R2015, R2016, R2018,
R2019, R2020, R2022, R2027 (partners-explore), R2029, R2030, R2031, R2032, R2033, R2034, R2035, R2036, R2037, R2039,
R2040, R2042, R2043, R2045, R2046, R2047, R2049, R2050, R2052, R2053, R2054, R2055, R2056, R2058, R2059, R2060, R2061,
R2062, R2063, R2064, R2065, R2069, R2070, R2072, R2073, R2075, R2076, R2077, R2078, R2079, R2080, R2081, R2082, R2083
(elenco NOC Virtualizor: 423 voci, contate con uno script e lette per gli stati UE).
**Lette in parte (2):** R2026 (elenco di tutti i partner Proxmox, prima parte e righe Seeweb e Cyllene), R2068 Keyweb (solo righe "RAM
guaranteed" dei piani). **Scaricata e non letta:** R2057.
**Rilette da giri precedenti:** O2053 (forum netcup, messaggio del CEO), O2047 (pagina prezzi netcup), O2037 (sondaggio
WebPros, fasce di flotta).
**Bloccate o vuote (22):** R2001, R2003, R2005, R2011, R2012, R2017, R2038, R2041, R2048, R2067, R2071, R2074 (403);
R2021, R2023, R2024, R2026-proxmox-stories, R2027-proxmox-reseller, R2028 (404); R2025 (vuota); R2044 (archive.org, nessuna risposta);
R2051 (PDF DHH, 403); R2066 (openstack-discuss, blocco anti-robot). LowEndTalk è sempre bloccato (403): le citazioni
dai suoi thread arrivano solo tramite LowEndBox (R2042, R2043).
**Ricerche web usate:** 34 su 40.
**Calcoli:** `calcoli/R2_host_kvm.py` → `R2_host_kvm.out`, rifatto in `calcoli/R2_host_kvm.awk` →
`R2_host_kvm_awk.out` (stessi risultati, a meno di 1 host di arrotondamento). Dati: `calcoli/R2_dati/eurostat_sbs_J631_turnover_2023.json`
(Eurostat SBS_SC_OVW, fatturato J63.1 per classe di addetti, 2023).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):**
  - rincari 2026 legati alla RAM e le frasi dei capi azienda: OVH, Infomaniak, Scaleway, Leaseweb, IONOS, Hetzner,
    Prepaid-Host, netcup, ITLDC, Worldstream;
  - chi usa KVM, Proxmox o OpenStack, per dichiarazione pubblica: Seeweb, Servereasy, Aruba, OVH, Infomaniak, HostSlim,
    ZAP, First2Host, e i partner di hosting Proxmox;
  - chi vende RAM garantita e chi vende RAM condivisa o ballooning;
  - come fanno pagare i partner Virtualizor, Softaculous, cPanel, WHMCS e VirtFusion;
  - l'elenco pubblico dei partner NOC di Virtualizor;
  - il resoconto di CloudFest 2026 scritto da un espositore (LumaDock);
  - i dati Eurostat del fatturato J63.1.
- **NON verificato:**
  - quanti host ha ciascun provider dell'elenco: nessuno lo pubblica, tranne Infomaniak (D4 circa 6.000 server) e OVH
    ("decine di migliaia");
  - se i partner NOC di Virtualizor usano KVM: Virtualizor gestisce anche OpenVZ, Xen e LXC;
  - LowEndTalk e WebHostingTalk direttamente (403);
  - il programma partner Proxmox: niente numeri di sconto;
  - il programma partner SolusVM (404);
  - se qualcuno di questi provider comprerebbe: nessun contatto, per regola.

## Cosa vendiamo e a chi

Software installato sull'host KVM (Proxmox, OpenStack o KVM con pannello) che tiene in DRAM le pagine calde delle VM e
manda le fredde su NVMe, con una misura che garantisce le prestazioni. Lo comprano provider di VPS e cloud piccoli e
medi dell'UE (20-249 addetti), che fanno girare le VM dei clienti sui propri server. Non contano gli hyperscaler, i
rivenditori senza server propri e chi vende solo hosting condiviso.

## Domanda centrale: i primi 10-20 clienti possibili, con segnali pubblici

Legenda dei segnali:
- K = KVM, Proxmox o OpenStack dichiarato;
- P = prezzi alzati o piani sospesi nel 2026 citando la RAM;
- B = vende già RAM non garantita (ballooning, overcommit, condivisa);
- T = squadra tecnica o kernel pubblica.

Chi firma: ruolo [deduzione], tranne dove c'è la fonte.

| # | Provider (paese) | Segnali | Prova con citazione | Dimensione (pubblica) | Chi firma |
|---|---|---|---|---|---|
| 1 | netcup (DE, gruppo Anexia) | P, B | CEO nel forum: "We also briefly considered simply increasing our overbooking ratios … That's not our strategy" [fonte: O2053]. Il vServer a RAM condivisa esiste già (M1). | "our over 100 employees manage over 300,000 customers" [fonte: R2075] | CEO Alexander Windbichler: "Our CEO, Alexander Windbichler … will personally answer questions" [fonte: O2047] |
| 2 | Prepaid-Host (DE) | P, B | "RAM isn't a minor line item but the central, most expensive resource of every server"; "our platform runs on DDR4"; rinnovi fino a +35% [fonte: R2058]. Vende anche "Book a RAM pool, create as many servers as you like" (solo game server) [fonte: R2058] | piccolo (non pubblicato) | titolare [deduzione] |
| 3 | ZAP-Hosting (DE) | K, B | "You can configure ballooning on your VPSs — ideal for apps that require constant reserved RAM without memory sharing" [fonte: R2045]: di base la memoria è condivisa | non letto | CTO o CEO [deduzione] |
| 4 | Leaseweb (NL) | P | piano base USA da 3,50 a 6,99 $, aumento medio NL/DE +16%; "Leaseweb points to rising costs, above all the memory shortage" [fonte: R2009] | grande (non letto) | VP prodotto cloud [deduzione] |
| 5 | Infomaniak (CH, quotata dall'1/10/2026) | K, P, T | "RAM makes up 61% of such a server's cost, up from 37% in January 2025"; host tipo "128 cores, 2.3 TB of memory and 61 TB of NVMe"; listino ≥16 GB fino a 3 volte dall'1/1/2027 [fonte: R2015]. OpenStack [fonte: R2020] | 330 dipendenti, D4 circa 6.000 server [fonte: R2078]; ricavi 55,9 M CHF nel 2025 [fonte: R2076] | CTO René Luria o VP Infrastructure Martial Fol [fonte: R2077]. Fuori UE27 |
| 6 | Seeweb / gruppo DHH (IT) | K, T | "no CPU, RAM, or Storage overbooking" [fonte: R2013]; partner Proxmox: "Italian web agency emmecubo successfully migrates from VMware to Proxmox VE in less than a month, supported by Seeweb" [fonte: R2027]; Seeweb nell'elenco partner [fonte: R2026]. Segmento cloud fermo: "ricavi pari a 11,0 milioni (+1%)" in 9 mesi, margini in calo [fonte: R2052] | DHH 36,0 M€ in 9 mesi [fonte: R2052] | CTO di Seeweb o CEO di DHH [deduzione] |
| 7 | Servereasy (IT, Settimo Milanese) | K | "infrastructure based on Proxmox VE"; mette in guardia dai provider "with aggressive overselling (> 1:4)" [fonte: R2064] | piccolo, dal 2007 [fonte: R2064] | titolare [deduzione] |
| 8 | Aruba (IT) | K | VPS "powered by OpenStack"; anche "Private cloud based on Proxmox VE" [fonte: R2049]; Cloud Server "Consistent and reliable performance, independent of server load" [fonte: R2050]; VPS 4 GB a 5,49 € + IVA [fonte: R2007] | grande | direttore tecnico cloud [deduzione] |
| 9 | ITLDC (VDS, UE/USA) | P, T | "it's no longer unusual for RAM to cost more than the CPU, motherboard, and chassis combined"; ha aggiunto "high-density compute nodes" [fonte: R2037] | non pubblicato | fondatore [deduzione] |
| 10 | HostSlim (NL/EE) | K, B | "Choose KVM for full isolation … or OpenVZ for the lowest price" [fonte: R2072]: ha già due linee, garantita e economica | non pubblicato | titolare [deduzione] |
| 11 | First2Host (UK, Proxmox) | K, B | "you can oversell memory by using … KSM … save between 30% to 60%" (numero del venditore); "Extreme care should be taken" [fonte: R2046] | piccolo. Fuori UE27 | titolare [deduzione] |
| 12 | Worldstream (NL, DC proprio) | P | "Server memory (DDR5) has seen sharp price increases" [fonte: R2054] | medio (non letto) | CTO [deduzione] |
| 13 | Partner di hosting Proxmox: kapper.net (AT), Tuxis (NL), servinga (DE), partimus (DE), IPAX (AT) | K | "kapper.net offers virtual and dedicated servers with pre-installed Proxmox VE" [fonte: R2029] | piccoli (non pubblicato) | titolare o CTO [deduzione] |
| 14 | Provider OpenStack UE del marketplace: Cleura (SE), Cloud&Heat (DE), NETWAYS Cloud (DE) | K | elencati come cloud pubblici OpenStack [fonte: R2020] | medi (non letto) | CTO [deduzione] |
| 15 | Partner NOC Virtualizor UE: LiteServer (NL, secondo per volume), Serverion (NL), Virtono (RO), INTROSERV (SI), SSDvps (DK), cyber_Folks (PL), o2switch (FR); italiani SeFlow, CDLAN, VENUS LABS, INCUBATEC, Private-Hosting, LocLix, DominiOK, Space Hosting | K? | 87 delle 423 voci sono nell'UE27, elencate per volume di licenze [fonte: R2083, R2081] | programma NOC pensato per "roughly 10+" licenze, ma con fascia anche fino a 10 e minimo di 20 $ al mese [fonte: R2081] | titolare [deduzione] |
| 16 | Private-Hosting.eu (DE/IT) | K | "DDR5 memory allocated to your VPS" [fonte: R2069]; è anche nell'elenco NOC Virtualizor [fonte: R2083] | piccolo | titolare (ditta individuale) [fonte: R2083] |

**Segnali contrari (avvocato del diavolo):**
- **Molti vendono la RAM garantita come pregio.** Seeweb (n. 6), Servereasy (n. 7), Aruba (n. 8) e Space-Node la
  promettono. Space-Node: "KVM virtualisation with dedicated RAM = guaranteed RAM. This is what Space-Node VPS provides"
  [fonte: R2010].
- **netcup ha detto di no in pubblico ad alzare l'overbooking** [fonte: O2053].
- **UpCloud ha abbassato i prezzi dei piani piccoli (Starter, che sostituiscono i Developer)**: "on average 25% lower prices" [fonte: R2055].
- **Il ballooning fatto in casa a volte va male.** Su SSD Nodes "the host was repeatedly reclaiming up to 45GB"; il
  provider "acknowledged the ballooning was beyond their normal range" [fonte: R2047].

**Difesa:**
- I contrari dicono "non vogliamo peggiorare la qualità". Non dicono "non ci serve più RAM" [deduzione]. Il prodotto va
  venduto come "più VM con prestazioni misurate", non come overbooking.
- R2047 mostra anche il caso opposto: chi fa già ballooning lo fa senza misure. Un cliente chiede "a small utility
  monitor for this" [fonte: R2047]. È il pezzo che manca [deduzione].
- **I primi clienti più probabili sono quelli con B (RAM già non garantita): netcup, ZAP, HostSlim, First2Host,
  Prepaid-Host** [deduzione]. Per loro il prodotto non cambia la promessa al cliente: la rende più sicura.

## (a) Canali che arrivano a molti provider insieme, e come pagano i partner

| Canale | Quanti provider raggiunge | Come paga o fa pagare i partner |
|---|---|---|
| **SolusVM (WebPros)** | "powered thousands of VPS providers"; "Join 64,000+ deployments" (numeri del venditore) [fonte: R2031] | licenza per nodo; integrazione WHMCS [fonte: R2031]; promo 30% [fonte: R2036]. Programma partner: pagina 404 |
| **Virtualizor (Softaculous)** | 423 partner NOC con nome e indirizzo, 87 nell'UE27 [fonte: R2083] | "Volume slab pricing … built for fleets of roughly 10+ Unlimited VPS licenses"; anticipo di 50 $ e minimo di 20 $ al mese [fonte: R2081]; stesso schema per Softaculous [fonte: R2080] |
| **VirtFusion** | non pubblicato | "licensed on a per cluster basis", con opzioni per hypervisor: VM illimitate, al massimo 35, 5 o 1 [fonte: R2032]. [deduzione] Più VM per host spingono il provider verso la licenza illimitata: VirtFusion ci guadagna, quindi è un alleato possibile |
| **WHMCS Marketplace** | fatturazione di gran parte dei provider piccoli (non contato) | "free to post listings for developers"; nessuna commissione scritta [fonte: R2033]. Rivenditori WHMCS: "15-55% off" sulle licenze [fonte: R2035]. MarketConnect: il provider rivende servizi di terzi al prezzo che decide lui [fonte: R2034] |
| **cPanel partner** | non pubblicato | "Exclusive discounts up to 38%" [fonte: R2082] |
| **Proxmox** | "over 3,000 trusted IT companies" [fonte: R2027] | rivenditori: "Receive attractive discounts" (senza numeri) [fonte: R2022]. Esiste una vetrina "Solution providers" con 19 aziende, tra cui StorPool e Lightbits (storage) [fonte: R2030]: un precedente per un software di terzi che si aggancia a Proxmox. Lista separata di partner di hosting (6 aziende) [fonte: R2029] |

Conclusione [deduzione]:
- **Il canale più veloce è un modulo gratuito su WHMCS Marketplace più un'integrazione con Virtualizor e SolusVM**: nessun
  costo di ingresso, nessuna commissione scritta.
- L'elenco NOC di Virtualizor è il primo elenco pubblico e nominativo di provider UE con licenze in volume (programma pensato per circa 10 licenze o più). Per regola non
  li abbiamo contattati.
- I pannelli si fanno pagare per nodo o per licenza, con sconti a volume del 15-55%. Nessuno dei canali letti lavora a
  percentuale del risparmio.

## (b) Eventi e forum dove i provider parlano di RAM nel 2026

- **CloudFest 2026** (23-26 marzo, circa 10.000 persone). Resoconto di un espositore: "RAM and storage prices are
  climbing, and providers of all sizes are feeling it … How do we absorb this without passing it all to customers? How
  do we plan capacity when we can't predict pricing six months out? Nobody had a clean answer, which is why people
  kept talking about it." [fonte: R2062]
- **LowEndTalk** (tramite LowEndBox, perché LET è bloccato):
  - c'è un thread "How Will Ram Price Inflation Affect Hosting Provider Prices";
  - Klaba "predicted a 5-10% rise in cloud pricing heading into 2026" [fonte: R2042];
  - DDR4 2x32GB: "something like $130 back in August of 2024 is going for nearly $600 today" [fonte: R2043].
- **Forum netcup** (marzo 2026): il CEO risponde a lungo. Un cliente scrive che preferirebbe ridurre la RAM del 18,51%
  piuttosto che pagare di più [fonte: O2053].
- **Forum Cloudron**: problema di ballooning del provider, con richiesta di uno strumento di misura [fonte: R2047].
- **Blog dei provider**: Prepaid-Host [fonte: R2058], ITLDC [fonte: R2037], Worldstream [fonte: R2054], fondatore di
  Fourplex: "servers which used to cost $2500 on Newegg now cost $5000. RAM alone is $2500 now" [fonte: R2039].
- **Capi dei provider grandi:**
  - OVH: "in June 2026, we're paying 6x … x9 in September 2026"; "will last until 2028" [fonte: R2002];
  - Infomaniak: "absorbed the higher hardware costs by running its own data centers and optimizing resource management"
    [fonte: R2015].
- **WebHostingTalk:** non letto (403 o mai trovato). La testata webhosting.today ha scritto su Leaseweb e Infomaniak
  [fonte: R2009, R2015].

## (c) Quanti host KVM hanno i provider medi dell'UE (calcolo R2, due modi)

Si contano gli host fisici che fanno girare VPS e cloud KVM del provider stesso, nei provider dell'UE27 con 20-249
addetti. Come base si usa N = 250-380 provider (calcolo O2_provider_medi, due modi). Ipotesi migliorate rispetto a O2:
si usano la flotta per fascia dal sondaggio e il fatturato reale per classe.

- **Modo A, dalla flotta.**
  - Tra chi ha più di 50 server, il 16% ne ha 51-200 e il 17% più di 200 [fonte: O2037].
  - Server per provider: 75-150 nella prima fascia e 300-1.000 nella seconda (IPOTESI). Infomaniak, con 330 dipendenti
    e 6.000 server [fonte: R2078], è sopra la fascia, quindi 1.000 fa da tetto.
  - Quota di server che sono host KVM VPS/cloud: 0,30-0,60 (IPOTESI). Il resto sono hosting condiviso, dedicati,
    storage e rete; per netcup i best seller sono web hosting e vServer [fonte: R2075].
  - Risultato: **14.300-134.000 host**.
- **Modo B, dai ricavi.**
  - Fatturato J63.1 UE27 2023 delle imprese con 20-249 addetti: 39.253 M€ su 2.632 imprese, cioè 14,9 M€ a impresa
    [Eurostat, `R2_dati`].
  - Quota da VPS/cloud KVM: 0,15-0,35 (IPOTESI).
  - Ricavo per host: 512 GB × 85% venduto × 1,50-3,00 €/GB-mese (listini M1) = 7.800-15.700 € l'anno.
  - Risultato: 143-666 host per provider, **35.700-253.000 host**.
- **Dove i due modi si sovrappongono: 35.700-134.000 host.**
  - Valore per noi su tutti gli host, a 637-1.911 € per host l'anno (M1): **23-256 M€ l'anno**. È un tetto teorico,
    non una previsione.
  - Primi 10-20 clienti da 50-300 host: **0,3-11,5 M€ l'anno**, a seconda di provider e prezzo.
- **Controllo con dati veri:**
  - DHH ha un segmento cloud di circa 14,7 M€ l'anno (11,0 M€ in 9 mesi [fonte: R2052]). Con 7.800-15.700 € per host
    sono circa 940-1.900 host equivalenti [deduzione, conto a mano: 14,7 M€ diviso 15.700 € e diviso 7.800 €]. È dentro la fascia per
    provider del modo B.
  - Un host Infomaniak da 2,3 TB, venduto all'85% al listino a16_ram64, rende circa 23.900 € l'anno prima del rincaro
    e circa 67.100 € dopo [calcolo R2]. **Il rincaro di Infomaniak quasi triplica il valore di ogni GB liberato.**
- **Novità rispetto a O2:** O2 contava provider, non host. Qui i due modi stanno nello stesso ordine di grandezza (decine
  di migliaia di host), ma la fascia resta larga (1 a 4). Pesano soprattutto due ipotesi non verificate: quanti server
  ha un provider "oltre 200" e che quota del fatturato viene dalle VPS.

## Domande 1-7 (istruzioni giro 4)

1. **Chi lo vende già?**
   - Nessun prodotto per provider piccoli e medi è apparso nelle pagine lette di questo giro.
   - I precedenti restano quelli di M1, M2 e Q3: VMware Memory Tiering, MEXT (ora AMD), memtierd di Intel, KSM e
     ballooning gratis nel kernel e in Proxmox.
   - Nuovo: i provider fanno da soli. KSM ("save between 30% to 60%" [fonte: R2046]), ballooning configurabile [fonte:
     R2045], OpenVZ come linea economica [fonte: R2072], RAM pool per i game server [fonte: R2058].
2. **I clienti lo costruiscono in casa?**
   - Sì, ma in modo rozzo: KSM, ballooning, overbooking.
   - Il caso SSD Nodes mostra che senza misure va storto: fino a 45 GB tolti, sistemato al secondo tentativo [fonte:
     R2047].
   - Chi ha una squadra kernel (OVH: "the Kernel teams prepared and backported the patch" [fonte: R2073]) è grande e
     non è un primo cliente [deduzione].
3. **Chi paga, chi firma, quanto?**
   - Nei provider medi firma il CEO o il fondatore. netcup ha un CEO che risponde di persona [fonte: O2047]; Infomaniak
     ha CTO e VP Infrastructure con nome pubblico [fonte: R2077].
   - Quanto: 637-1.911 € per host l'anno (M1); primi 10-20 clienti 0,3-11,5 M€ l'anno; tetto UE 23-256 M€ l'anno
     [calcolo R2, due modi].
4. **Si difende da "lo rifaccio con Claude e open source"?**
   - Il pezzo facile (KSM, balloon, zswap) è già gratis e i provider lo usano.
   - Il pezzo difendibile è la misura con garanzia: SLA sulle prestazioni e prova del risparmio per il pagamento a
     percentuale [deduzione]. Nessuno dei provider letti la pubblica.
   - L'integrazione con i pannelli (WHMCS, Virtualizor, SolusVM, VirtFusion) è lavoro noioso che un provider piccolo
     non fa [deduzione].
5. **Domande da investitore, metodo diverso stile Olix.**
   - Domanda: "Il dolore durerà?" Risposta: OVH dice "will last until 2028" [fonte: R2002]; Leaseweb prevede pressione
     fino all'inizio del 2027 [fonte: R2009].
   - Domanda: "Se i prezzi della RAM scendono?" Risposta: il valore per GB si dimezza o peggio [deduzione].
   - Metodo diverso: entrare dal canale (modulo WHMCS gratuito più un "cosa succede se" gratis), invece che vendere uno
     a uno. Il provider vede quanti GB freddi ha prima di pagare [deduzione]. Q3 propone già lo strumento "cosa succede
     se" come pilot.
6. **Cosa va provato.**
   - Su un host Proxmox vero, quanta RAM è fredda e quanto si perde in latenza (è già nelle prove P1 e M1).
   - Se un modulo WHMCS o Virtualizor può leggere le misure dall'host.
   - Se i 5 provider di tipo B accettano un pilot: si può sapere solo contattandoli, cosa che serve il sì di Mirko.
7. **Verdetto: regge con condizioni.**
   - Ci sono clienti con segnali pubblici: rincari citando la RAM, KVM o Proxmox dichiarato, RAM già non garantita.
   - C'è un canale gratuito: WHMCS Marketplace, più l'elenco NOC di Virtualizor.
   - Il dolore è dichiarato a CloudFest.
   - Condizioni:
     - vendere come "più VM con prestazioni misurate", non come overbooking, perché i provider "RAM garantita" e netcup
       lo rifiutano;
     - partire dai provider che già vendono RAM condivisa;
     - accettare che il valore dipende da quanto resta alto il prezzo della RAM.

## Cosa non ho potuto verificare

- LowEndTalk, WebHostingTalk, DCD, i blog di Contabo e Scaleway, alphavps, ishosting, hostingadvice e vmblog (403).
- Il programma partner di SolusVM (404) e gli sconti Proxmox (nessun numero).
- I prezzi di VirtFusion (pagina vuota, come in Q3).
- Il numero di host di ogni provider in tabella, tranne Infomaniak e OVH.
- Se i partner NOC di Virtualizor usano KVM o OpenVZ.
- Il PDF di bilancio DHH 2025 (403).
- Le ipotesi del calcolo (c): server per provider "oltre 200", quota di server KVM, quota del fatturato da VPS. Sono
  scritte come IPOTESI nel programma.
- Se qualcuno dei provider comprerebbe: nessun contatto, per regola.
