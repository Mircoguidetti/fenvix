# Ricerca di un prodotto da costruire: risultato del 13/12/2026 sera, aggiornato nella notte (giri 8-13)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- 13 giri di ricerca con 50 ricercatori (giri 8-13 nella notte: schede M1-M5, N1-N3, O1-O3, P1-P3, Q1-Q3, R1-R3) (istanze di Claude): ogni pagina usata è scaricata intera con
  `docs/ricerca-idee/strumenti/prendi.py` e salvata in `docs/ricerca-idee/fonti/` (2.933 file dopo il giro 13, di cui 601 con risposta diversa da HTTP 200: 596 vuoti o bloccati e 5 registri di comandi git letti). Ogni fatto qui sotto rimanda a una scheda in `docs/ricerca-idee/temi/`, dove c'è la fonte con l'ID.
- I calcoli dei candidati sono in `docs/ricerca-idee/calcoli/`, ognuno rifatto in un secondo modo (Python e awk).
- L'elenco di tutte le idee guardate, con l'esito, è in `docs/ricerca-idee/registro.md`.

**NON verificato:**
- Nessun prodotto è stato provato: le prove che decidono (sezione 6) costano o sono lavoro nuovo, quindi aspettano il
  sì di Mirko.
- Nessun cliente è stato contattato: se qualcuno paga una percentuale lo dice solo una conversazione (serve il sì).
- I numeri dei venditori (risparmi, clienti, ricavi) restano numeri dei venditori.
- Le pagine lette per intero sono circa 2.010 (142 al giro 13, più 11 riletture non contate: 5 di R1, 3 di R2, 3 di R3; 149 al giro 12 comprese 31 riletture; 96 al giro 11 comprese 9 riletture; prima: 1.150 nei giri 1-7, 244 al giro 8 comprese 15 riletture, 125 al giro 9 comprese 3 riletture, più 7 riletture di fonti del giro 8 non contate, 104 al giro 10 comprese 6 riletture): è la somma di quanto dichiarato dai ricercatori, comprese alcune
  riletture; non le ho ricontate una per una.

**Cosa vendiamo e a chi:** cambia per candidato; ogni sezione ha la sua riga.

Regole usate (dal CLAUDE.md e dai messaggi di Mirko del 13/12 sera): solo software costruito da Claude; pilot a prezzo
fisso poi percentuale del risparmio o del valore; un concorrente prova la domanda e non scarta; se diciamo "il
concorrente non lo fa" serve il perché, con prove; un'idea "cade" solo con prove, e la decisione di ritirarla resta a
Mirko.

## 1. Risposta breve (consolidata dopo i giri 1-13)

Nessun candidato è "da costruire domani": tutti reggono solo a condizioni che vanno provate, e le prove che decidono
costano o sono lavoro nuovo (sezione 6, serve il sì di Mirco). Ordine, dal più forte; i dettagli e le fonti sono nelle
sezioni 2-5.

1. **Memoria a livelli per host KVM di hosting provider** ("più VM con la RAM che hai già"). Resta il più forte.
   - Perché: è la scarsità che Mirco aveva indicato e i capi dei provider la dichiarano (OVH, netcup, Hetzner,
     Infomaniak: RAM al 61% del costo di un server); su Proxmox e OpenStack un "accendi e funziona" con regolazione per
     VM oggi non c'è (stima: la sola correzione della migrazione su Proxmox in 11-22 mesi, 5 nel caso
     più rapido e poco probabile; la regolazione per VM non ha data); Red Hat lo costruisce solo in OpenShift; nessuno ha misurato
     pubblicamente le VM in più su KVM con swap NVMe (Red Hat: "We lack benchmark results"; le misure pubbliche contano
     la memoria liberata, non le VM in più).
   - Il rischio: il concorrente gratuito è il kernel tarato (1,25-1,59 volte la densità nelle misure pubbliche, contro
     le 2 volte dichiarate da VMware); il prodotto deve batterlo senza peggiorare la latenza.
   - Cosa vendere (proposta, il prezzo lo decide Mirco): pilot a prezzo fisso con la misura "cosa succede se" su 10 host
     per 3 mesi (431-5.825 €), poi il 25% del valore verificato, contato sui GB liberati e sul listino pubblico del
     provider (172-2.330 € per host l'anno).
   - Primi clienti con segnali pubblici: chi vende già RAM non garantita (netcup, ZAP-Hosting, HostSlim, First2Host,
     Prepaid-Host); canale: l'elenco pubblico dei partner di Virtualizor (87 provider nell'UE27), WHMCS, la vetrina
     Proxmox. Mercato dei provider medi UE27: 35.700-134.000 host KVM (stima in due modi, ipotesi larghe).
   - Prova che decide: la prova 1 (circa 40-185 $ a settimana di noleggio): serve il sì.
2. **Manutenzione del kernel per i produttori soggetti al Cyber Resilience Act.** Regge con condizioni, più piccolo.
   - Perché: date certe sul testo (segnalazioni dall'11/9/2026, piena applicazione dall'11/12/2027, supporto per almeno
     5 anni, multe fino a 15 M€ o 2,5% del fatturato); il prodotto è "unire le stable sui rami BSP del fornitore del
     chip, poi i backport".
   - Il rischio: chi compra moduli PHYTEC, embeddedTS o Toradex ha già il merge incluso; le ore vere di un merge non
     sono pubbliche (ipotesi da 136 a 2.816 h l'anno per ramo).
   - Cosa vendere (proposta): pilot fisso 3.600-10.800 €, poi il 30% del valore verificato con tetto: 3,6-13,5 k€ per
     ramo l'anno; diventa interessante solo vendendo lo stesso ramo NXP a più clienti (132 k€ l'anno con 20).
   - Prove che decidono: la prova 6 (unire una stable sul ramo NXP e contare i conflitti e le ore: gratis, ma lavoro nuovo) e la
     prova 2 (backport fatti da agenti su casi pubblici già risolti a mano, chiamate API: spesa): serve il sì per tutte e due.
3. **Fenvix contro ScaleOps**: più debole. Google (Agent Compute Engine, annunciato) e Blaxel coprono la stessa nicchia
   dentro le loro piattaforme; resta solo chi ha server propri e attese del modello tra circa 5 e 30 secondi, con ripresa
   misurata sotto circa 100 ms.

**Nuovo al giro 13, da tenere d'occhio:** "più GPU negli stessi kW" per le flotte Hopper, A100 e AMD che il software di
Nvidia non copre (regge con condizioni; concorrente diretto Hammerhead con lo stesso prezzo a quota del valore). Usa lo
stesso motore del candidato 1 (agente sul server, regolatore, misura): può essere il secondo prodotto se Mirco sceglie
il candidato 1.

**Gli altri** (tabella della sezione 5):
- reggono con condizioni, ma più deboli dei primi due: provare le patch su copia del server per le banche; modelli
  piccoli addestrati per il cliente ("perché noi" non trovato); perdite di refrigerante F-gas nei supermercati; rimborso
  CONAI (piccolo); kW "interrompibili" dei colocation (più incerto); recupero delle somme pagate in più ai fornitori
  dalle fatture SdI (debole come servizio a percentuale, regge come strumento per commercialisti o con pilot fisso);
- deboli: bolletta Datadog, freddo industriale, aiuti energia per le PMI, CBAM per l'acciaio, batterie in Italia, dazi
  UE (piccoli per cliente), rete olandese; e le scarsità guardate al giro 13 senza un candidato buono: CPU,
  SSD/NAND, dischi, acqua, tecnici, IPv4;
- quattro idee sono cadute con prove (la decisione di ritirarle resta a Mirco).

**Decisioni per Mirco:** quale candidato seguire; il sì alla prova 1 (spesa) e, se interessa il CRA, alle prove 2
(spesa) e 6 (gratis, lavoro nuovo); i prezzi del pilot.

## 2. Candidato 1: memoria a livelli DRAM+NVMe per host KVM (hosting e MSP)

**Cosa vendiamo e a chi:** un componente software per host KVM (Proxmox, OpenStack, VPS) che tiene in RAM solo le
pagine calde delle VM e manda le fredde su NVMe, venduto a hosting provider e MSP; pagato con una quota delle VM in
più vendute sulla stessa RAM. Schede: `temi/A-memoria.md`, `temi/J1-memoria-livelli-kvm.md`,
`temi/K2-memoria-livelli-mercato.md`.

**(1) Chi lo vende già e quanto bene.**
- VMware lo include in VCF 9 (tiering su NVMe) e AWS lo rivende sui suoi bare metal [K2016].
- AMD ha comprato MEXT: oggi solo su CPU EPYC, licenza a pagamento venduta tramite partner (HPE è il primo), e dentro
  le VM chiede un core per VM [K2030, K2031]. Si installa anche su server e istanze cloud già esistenti ("no changes
  required to your existing infrastructure" [K2031]). Ma la guida ufficiale AMD v1.2 (ottobre 2026) dice che nelle VM
  MEXT si installa "at the guest operating system level and not at the hypervisor level", e chiede 64 GB o più di RAM
  e 8 o più vCPU su EPYC o Threadripper (CPU AMD) [M2006 r.124-129, 214]: una VPS da 4-32 GB è esclusa. Giro 8: `temi/M2-concorrenti-memoria.md`.
- Red Hat ha aperto la richiesta "Virtual Machine Memory Tiering" (RFE-8136, "In Progress", aperta il 9/9/2025; la pagina scaricata non mostra versione né scadenza) [M2072] e al
  KVM Forum del 12/11/2026 ha mostrato una correzione piccola a QEMU per la migrazione live con pagine su disco [M3043]:
  **è il rischio più grande**: la richiesta è per OpenShift Virtualization (CNV), e se le patch entrano in QEMU
arriverebbero gratis a tutti gli utenti KVM [M2072, M3043 r.268-274]. La stessa richiesta è anche una prova di
domanda: un cliente Red Hat con pagine fredde e calde in rapporto circa 4 a 1, e la DRAM al 50-70% del costo del
server quando servono i moduli più densi [M2072]. memtierd di Intel non ha versioni nuove (ultima versione con tag
  15/3/2024) [M2021]. Nessuna startup nuova del 2025-2026 trovata per le VM (cercata apposta) [M2]. Prima di AMD costava 3,99 $/GB/anno [K2035].
- Google (E2) e AWS (istanze T) fanno overcommit della memoria con software proprio [K2010, K2015]: la domanda è
  provata da chi lo fa in casa.
- Sangfor (su KVM) vende un tiering della memoria: **le sue pagine erano tutte bloccate**, so solo i titoli [K2053-K2056, K2059, K2061].
  Giro 10, da fonti di terzi (stampa italiana: comunicato e intervista): modulo proprio nel kernel, riporta in RAM le pagine
  solo quando servono (senza anticipare), al massimo raddoppia la RAM vista, si sceglie VM per VM, adatto a web server e
  uffici; venduto tramite rivenditori ad aziende dentro la sua piattaforma [O2026, O2030]; che non punti ai provider di VPS è una
deduzione.
- Gratis: zswap, DAMON, MGLRU nel kernel; memtierd di Intel (open source) fa già "pagine ferme da N secondi → swap con
  limite di banda" per cgroup [K2044]. OpenShift (wasp-agent), Nutanix e OpenStack fanno solo swap con regole (J1).

**Perché MEXT non va sull'hosting** (regola di Mirko): non perché manchino i soldi (Hostinger compra migliaia di server
con la RAM a circa 47 €/GB; OVH ha 49,5 M€ di scorte di memoria e dischi per il 2027 [K2062, K2039]), ma per come è
fatto e venduto: si installa dentro ogni VM e solo in VM da 64 GB in su [M2006], un core per VM su host con decine di
VPS piccole, solo EPYC, venduto tramite partner, swap disattivato [K2030, K2031]. **Perché Proxmox non lo fa:** limite tecnico di QEMU e del kernel (migrazione live con pagine su disco; la
"promozione" delle pagine calde nel kernel è ferma) [J1, K2047]. Giro 8: la parte della migrazione la sta risolvendo
Red Hat [M3043]; la promozione dal disco nel kernel manca ancora [M3]; e Proxmox non ha date per il tiering [M3].

**(2) I clienti se lo fanno in casa?** I giganti sì. Per i provider medi nessuna pagina ufficiale dà un rapporto di
overcommit; l'unica misura indipendente (Contabo, 6 mesi) dice "la RAM è reale" [J1015]. Nessun post di ingegneria di
Hetzner, OVH, Contabo, IONOS, Scaleway o Aruba sul tema (cercato) [K2]. Giro 8 (`temi/M3-perche-non-in-casa.md`):
la regola del mestiere è "mai overcommit" (Proxmox, Nutanix), le scelte di default portano fuori strada (nel forum Proxmox si
rimanda alla pagina wiki su zram [M3014], e a Cloudflare zram ha causato blocchi di 20-30 minuti [M3]) e non esiste nessuna misura pubblica che confronti una buona configurazione gratuita con un prodotto
commerciale sulla stessa macchina [M3]. Il metodo invece è studiato da Azure: Coach dà fino a circa il 26% di VM in più in una simulazione sulle tracce di produzione
(sul server vero hanno misurato solo il calo di prestazioni) [M1042 r.1846-1847, 1882-1883],
con una parte di memoria garantita e una "in più", e Microsoft propone di venderlo come opzione scontata scelta dal
cliente [M1042 r.188, 360]; non è venduto a terzi. Alcuni provider medi vendono già RAM non garantita: netcup sui
VPS ("allocated dynamically"), ZAP-Hosting con ballooning acceso [M1045, M1025]; il contratto VPS di OVH dice risorse
"virtuellement dédiée" [M1050].

**(3) Chi paga e quanto.** Firma il COO o il fondatore [K2062, K2063]. Il dolore 2026 è capacità oltre al prezzo:
Hetzner limita la creazione di server nuovi dal 26/6/2026 per scarsità di hardware [K2005]; Hostinger: 64 GB di DDR5
da 300-400 € a oltre 3.000 €, consegne a circa 30 settimane [K2062]. Calcolo J1 (due modi): circa 15.700 $ risparmiati
per host da 1 TB (10.500 $ con mirror), 31.000-70.000 $ per host da 2 TB; con host piccoli e NVMe caro (6,5 volte
l'anno prima) il risparmio può diventare negativo [J1]. Questo calcolo però conta la DRAM non comprata con i server nuovi. Il metodo
che proponiamo (VM in più sulla RAM che il provider ha già) si conta in un altro modo (calcolo
`calcoli/R1_vm_in_piu.py`, rifatto in `R1_vm_in_piu.awk`): host da 512 GB, quota fredda 25-35% [J1034, A029], prezzo
Hetzner CX23 5,99 €/mese per 4 GB [K2005] → al massimo circa **3.000-5.000 € l'anno di ricavo in più per host** (tetto: il prezzo della VM comprende anche CPU e disco), cioè 770-1.240 €
l'anno per host a noi con una quota del 25%; per un provider con 1.000 host circa 1 M€ l'anno a noi. Non verificato:
che la CPU dell'host regga le VM in più. Giro 8 (`calcoli/M1_ricavo_host.py` e `.awk`, 11 listini letti): togliendo
il costo dei dischi delle VM in più e del livello NVMe, a noi restano da 172 € (Contabo, 25% freddo) a 3.773 € l'anno
per host (DigitalOcean e Linode, 35% freddo); il caso Hetzner CX23 sta in basso [M1]. In Azure la CPU è il limite che
blocca le VM nuove nel 69% dei casi [M1042 r.600]: le VM in più valgono solo dove la CPU è condivisa. Riferimento di prezzo: MEXT costa circa il 18% della DRAM
evitata nel caso AMD IT (dato AMD) [K2028, calcolo K2]; con il listino pre-AMD per 3 anni sarebbe circa il 22%
(ipotesi del calcolo K2).

**(4) Difendibile contro "lo rifaccio con Claude e open source"?** Debole sul meccanismo base (memtierd lo fa già).
Il valore deve stare nella parte difficile: riportare in RAM le pagine prima che servano (prefetch), che il kernel non
ha e che Samsung chiama il buco [K2047, K2067]. Attenzione: il prefetch è proprio il cuore di MEXT (un modello che
prevede le pagine circa 150 microsecondi prima [K2030]), quindi ci distingue dal kernel e da memtierd, non da MEXT;
contro MEXT restano solo forma e canale (qualsiasi CPU, nell'hypervisor e non dentro ogni VM, anche VM piccole,
venduto direttamente al provider); la garanzia per VM che permette di vendere ancora "RAM garantita". Giro 8: la
migrazione live non è più un nostro vantaggio (la risolve Red Hat [M3043]); restano il regolatore per ogni VM (Red Hat
stessa lo mette tra i lavori futuri [M3043]), un budget di scrittura per non consumare i dischi (memtierd con la
configurazione d'esempio della documentazione, 50 MB/s [K2044], se scrivesse di continuo, farebbe 4,32 scritture complete al giorno su un disco da 1 TB, oltre le 3 che
VMware chiede [M3, calcolo M3]) e la misura "cosa succede se" prima di accendere.

**Domande da investitore.** *Perché noi e non VMware?* Chi è su KVM non può usarlo senza tornare a VCF. *Perché noi e
non MEXT?* Qualsiasi CPU (anche Intel e ARM), lavora nell'hypervisor e quindi anche sulle VPS piccole che MEXT
esclude (sotto 64 GB) [M2006]. *Perché noi e non Red Hat?* Solo se arriviamo prima e misuriamo meglio: è il rischio
principale. *Perché noi e non il kernel gratis?*
Solo se la prova 1 lo dimostra (sezione 6). *Il metodo diverso:* non "meno RAM nel preventivo" (risparmio che
arriva una volta l'anno, quando si compra), ma "più VM vendibili sulla RAM che il provider ha già", in un mercato dove i
server nuovi non arrivano.

**Verdetto: regge con condizioni.** Condizioni: battere nettamente memtierd e il kernel tarato senza peggiorare la
latenza p99, con CPU condivisa e misurando lo steal time; partire dai provider che hanno o accettano una linea "RAM
garantita più parte elastica" scontata (come netcup e il modello Azure), non dalle linee vendute come "garantite";
arrivare prima di Red Hat; leggere Sangfor appena si apre (bloccata anche al giro 8; al giro 10 letta solo da terzi).

**Giro 13: i primi clienti, con segnali pubblici** (`temi/R2-primi-clienti-memoria.md`, calcolo `R2_host_kvm` in due
modi). Trovati 16 provider o gruppi con segnali pubblici (nessuno contattato). I più probabili sono quelli che vendono già
RAM non garantita: netcup (oltre 100 dipendenti e 300.000 clienti [R2075]; vServer a RAM condivisa, M1), ZAP-Hosting
("You can configure ballooning on your VPSs" [R2045]), HostSlim (linea KVM più linea OpenVZ "for the lowest price"
[R2072]), First2Host (KSM per "oversell" [R2046]), Prepaid-Host ("RAM ... the central, most expensive resource" [R2058]).
Infomaniak scrive che la RAM è il 61% del costo di un server e porta il listino sopra 16 GB fino a 3 volte dall'1/1/2027
[R2015]: lì il valore di un GB liberato quasi triplica. Segnali contrari: Seeweb, Servereasy, Aruba e Space-Node vendono
la RAM garantita come pregio [R2013, R2064, R2050, R2010]; UpCloud ha abbassato in media del 25% i prezzi dei piani piccoli (Starter) [R2055]; quindi si
vende "più VM con prestazioni misurate", non overbooking. Il dolore è detto in pubblico (CloudFest 2026: "Nobody had a
clean answer" [R2062]) e c'è chi fa ballooning senza misure e lo sbaglia (fino a 45 GB tolti a un cliente [R2047]).
Canale: l'elenco dei partner NOC di Virtualizor è pubblico e nominativo, 423 provider, 87 nell'UE27, in un programma pensato per circa 10 licenze o più
[R2083, R2081]; WHMCS Marketplace pubblica moduli senza commissioni scritte [R2033]; Proxmox ha una vetrina di software
di terzi (StorPool, Lightbits) [R2030]. Host KVM dei provider medi UE27: 35.700-134.000 (dove i due modi si
sovrappongono; ipotesi pesanti non verificate: server dei provider "oltre 200" e quota VPS del fatturato).

**Giro 11: nessuno ha misurato quello che vogliamo vendere** (`temi/P1-misure-kernel-tarato.md`). Red Hat stessa
scrive "We lack benchmark results for KVM using NVMe swap" [O1019]. Le misure gratuite pubbliche contano la memoria
liberata, non le VM in più: Amazon (DAOS, VM QEMU/KVM, zram nel guest) 25% con perdita dello 0,6-2% o 37,1% con
perdita del 13,66% [P1014]; Meta (TMO, container) 20-32% [P1005]; cioè 1,25-1,59 volte la densità, contro le 2 volte
dichiarate da VMware con perdita sotto il 10% quando la memoria attiva sta sotto metà della DRAM [M2038, calcolo P1].
Il kernel gratuito ha limiti misurati: con MGLRU tempi di TPC-H da 700 a 2.000 secondi tra un'esecuzione e l'altra
[P1013]; lo swap Linux si ferma intorno a 4 GB/s qualunque sia il numero di SSD [P1012]. La prova 1 costa poco a
listino: circa 40 $ per una settimana su un server da 128 GB con 2 NVMe, circa 185 $ con 512 GB (phoenixNAP, IVA
esclusa) [P1025]; benchmark HammerDB con licenza GPLv3 [P1032]. È comunque una spesa: serve il sì di Mirco.

**Giro 10: il rischio Red Hat e il dolore dei provider, misurati meglio** (`temi/O1-rischio-red-hat.md`,
`temi/O2-dolore-provider.md`).
- Red Hat ha chiuso la sua richiesta interna su memtierd il 27/2/2026 concludendo che "the Linux kernel today, with the
  necessary tunings can reach competitive memory tiering performance" [O1019]: il concorrente gratuito di oggi è una
  configurazione tarata del kernel, e la prova 1 deve battere quella, non lo swap di default.
- "Accendi e funziona" con regolazione per VM su Proxmox o OpenStack oggi non esiste: le patch QEMU di Peter Xu al
  13/12/2026 non sono pubblicate [O1034], Proxmox non ha il tema in roadmap [O1005], OpenStack Nova non ha specifiche
  fino al 2027.1 [O1049, O1050], lo swap per cgroup nel kernel è fermo a una "fase 1" [O1039]. Stima (deduzione,
  calcolo `O1_tempi` in due modi): la sola correzione della migrazione su Proxmox tra 5 mesi (poco probabile) e 11-22
  mesi; la regolazione per VM non ha data. Red Hat costruisce "accendi e funziona" solo in OpenShift Virtualization
  (swap in anteprima in CNV 5.0 e GA in arrivo, autopilot già GA, overcommit di default 110% in 5.1 e 150% in 5.2) [O1006, O1015, O1018, O1022], dove i provider di VPS non stanno.
- Il dolore lo dichiarano i capi dei provider: OVH, DDR5 "six times as much as it did a year ago" e opzioni RAM dal
  +68% al +652% per i nuovi ordini, il CEO prevede 12 volte nel 2027 [O2]; netcup, fornitori che chiedono sovrapprezzi
  "a tre cifre", "o niente server nuovi per 1-2 anni o alzare i prezzi" [O2053]; Hetzner, in media +99% sui nuovi
  ordini in Germania dal 15/6/2026 [O2]. Fatti contrari: Hetzner il 10/11/2026 abbassa del 15% i prezzi cloud a
  Helsinki e dice che in Germania il limite è la rete elettrica [O2070]; Contabo ha tagliato i prezzi VPS del 5-11%
  [O2019]. netcup ha valutato e rifiutato di alzare l'overbooking come "qualità annacquata" [O2053]: il prodotto va
  presentato come linea elastica dichiarata e misurata, non come overbooking nascosto.
- Provider medi nell'UE27: circa 250-380 (due modi indipendenti, ipotesi scritte nel calcolo `O2_provider_medi`).
  Nessun piano "RAM elastica" annunciato nel 2026 nelle pagine lette [O2]. Fatto in più: IDC dice che la
scarsità di memoria dura oltre il 2027 in alcuni segmenti [M5036 r.148].

**Giro 12: cosa vendere e a che prezzo** (`temi/Q3-cosa-vendere-memoria.md`, calcolo `Q3_prezzi` in due modi).
- Lo strumento "cosa succede se" per KVM non esiste: VMware MTAT sta nel repository ufficiale VMware ma vale solo per
  vSphere e conta il risparmio in hardware, non le VM in più [Q3011] (il prezzo la pagina non lo dice); AMD RAM View "comes with MEXT" [Q3015]; DAMON_STAT è nel kernel e gratis ma misura
  la macchina intera, non la singola VM [Q3049]; per Proxmox ci sono solo cruscotti a 0-45 € al mese per cluster [Q3044].
  Da solo non si vende caro: è il contenuto naturale del pilot a prezzo fisso.
- La RAM "garantita più parte elastica" nei grandi cloud non si vende al cliente: i piani elastici sono descritti come
  CPU di base più burst e scontati del 13,3% (AWS, Azure) e del 31% (GCP), ma dietro AWS e GCP fanno overcommit anche
  della memoria [K2010, K2015], quindi lo sconto paga anche quello; nell'hosting piccolo esiste (VirMach, "minimum of 50%" RAM e il resto swap, pagina del 2022
  [Q3057]; Falconcloud [Q3054]), ma la RAM "burstable" dell'epoca OpenVZ era diventata "obsolete" quando la RAM costava
  poco [Q3053]. Se il provider la sconta, una parte del valore va al suo cliente.
- Il disco conta: un NVMe Mixed Use costa per TB quasi come un Read Intensive (+0,2% Solidigm, +14,3% Kioxia) e regge 3
  volte le scritture; se il prodotto scrivesse 50 MB/s continui (ipotesi; l'unica misura pubblica è circa 1 MB/s di TMO
  di Meta [P1005]) un Read Intensive uscirebbe dalla garanzia. Il controllo delle scritture deve stare nel prodotto.
- Tutti i software per hosting si pagano a prezzo fisso per nodo, socket o account (da 95 $ a 2.200 € l'anno per host); nessuno
  a percentuale. Precedenti utili: Microsoft SPLA (il provider dichiara l'uso ogni mese e paga quello) [Q3063], Redress
  "25% of what we save you" [Q3042].
- Proposta (deduzione, da far decidere a Mirco perché è un prezzo): pilot fisso = misura più attivazione su 10 host per
  3 mesi, 431-5.825 €; poi 25% del valore verificato, dove il valore = GB liberati misurati sull'host × prezzo per GB del
  listino pubblico del provider − costo dei dischi. Dà 172-2.330 € per host l'anno con quota fredda 25% (dal provider
  più economico al più caro del calcolo M1); per 1 M€ l'anno servono circa 430-5.800 host. Una quota fissa per host
  (30 € al mese) prenderebbe il 52% del valore ai provider economici e il 4% a quelli cari: non segue la regola.

## 3. Candidato 2: backport del kernel per il Cyber Resilience Act

**Cosa vendiamo e a chi:** ai produttori europei di dispositivi con Linux embedded, le correzioni di sicurezza del loro
kernel (backport e rebase delle patch del fornitore del chip) fatte da agenti, compilate e provate nella loro CI, con
la motivazione per il fascicolo CRA, firmate dal loro ingegnere; pilot fisso, poi una quota del risparmio rispetto al
preventivo che hanno già. Schede: `temi/F-oltre-infra.md` (F1), `temi/I5-cra-vex.md`, `temi/K5-cra-mercato.md`.

**(1) Chi lo vende già.** Il triage con VEX lo vendono già (Finite State chiude da sola le vulnerabilità non rilevanti
con un record VEX [K5030]; Exein filtra con LLM e vende l'Analyzer a 50.000 $/anno [K5002, I5068]): per questo il primo
candidato "solo triage" è debole. La correzione la vendono a mano: CIP (kernel mantenuto in comune, con quote di adesione da 100.000-220.000 $
l'anno per i membri Gold e Platinum (il prezzo più basso per chi è già socio della Linux Foundation) e 20.000 $ l'anno per
ogni scheda di riferimento accettata dei membri Silver, pagina del
2022 [K5058]), Lynx/Timesys
"meno di metà di un ingegnere junior" (numero del venditore) [K5051], Wind River e ICS con 1-4 aggiornamenti l'anno
[K5054, K5060]. Nelle loro pagine lette l'AI per il backport non compare [K5].

**Perché gli scanner non lo fanno (ancora):** vendono l'analisi senza sorgente ("No source code access" [I5068],
"the compiled firmware itself" [K5030]); il backport richiede sorgente, build e prova su hardware del cliente. Exein
però scrive "AI-driven remediation runs directly inside Yocto and CI/CD pipelines" [K5002 r.50]; le sue altre pagine
la descrivono come "automated remediation guidance" [K5001 r.60] e passi che "help developers ... implement fixes"
[I5069 r.66-70], e nessuna pagina letta dice che produca il backport nel kernel del fornitore del chip. Quindi oggi la
differenza è la patch del kernel BSP pronta e provata, non la "correzione" in generale; Exein è il primo concorrente
che potrebbe arrivarci (oltre 170 M€ raccolti nel 2025 [I5013 r.28]). Giro 8 (`temi/M4-cra-correzioni.md`): su
57 pagine lette, nessuna di Exein dice che generi patch; nessuno degli altri venditori trovati (ONEKEY, Finite State,
NetRise, Wind River, Lynx, Canonical, CIP, Toradex, Tria, Ezurio) scrive patch del kernel con l'AI [M4]. Il metodo ha
però già un mercato fuori dal kernel: Root, che fa backport con agenti sui pacchetti delle immagini container, è stata
comprata da Aikido (prezzo stimato 70-100 M$, stima di stampa) [M4009, M4010, M4012]. Il CIP usa già gli LLM per
rivedere i backport, non per scriverli [M4062, M4063].

**(2) In casa?** I grandi sì: Microsoft usa agenti per il backport (dal 50% all'80% di successo con il ciclo compila e
prova) [I5007], Red Hat ne ha parlato a LPC 2026 [K5062]. Le PMI con 1-3 BSP no: serve un esperto dei driver ("highly
specialized skill-set" [K5047]) e il 61% delle imprese UE fatica ad assumere esperti cyber [K5014]. Studi pubblici
(giro 8): PortGPT 62% sui casi difficili, ma 2 patch su 18 che si applicavano davano regressioni [M4005, letto in
parte]; MigGPT 74% in circa il 2% del tempo degli esperti [M4006, letto in parte]; Kroah-Hartman: delle 60 patch
scritte da un LLM due terzi erano giuste [M4037]. L'80% è raggiungibile; "zero patch sbagliate" deve venire dal ciclo
di prova e dalla revisione, non dal modello.

**(3) Chi paga e quanto.** Firma un responsabile tecnico di sicurezza; la dichiarazione CE la firma la qualità [K5019].
Stime K5 (ipotesi dichiarate, due modi): 18.000-40.000 € per BSP all'anno; 1.600-9.700 BSP nell'UE, 200-1.200 in
Italia; tetto 30-390 M€/anno nell'UE. Linux Foundation 2026: solo il 41% dei produttori pensa di essere conforme entro
dicembre 2027 e il 51% aspetta la correzione a monte [K5011]. Prezzi trovati al giro 8 (numeri del venditore, webinar
NXP/Timesys del 2020): farlo in casa 90.000 $/anno per una scheda, il loro servizio 75.000 $/anno per 3 schede, cioè
25.000 $ a scheda [M4].

**(4) Difendibile?** Debole-medio. Non si copia in fretta: la libreria condivisa dei conflitti risolti per ogni BSP di
fornitore (le circa 6.659 patch NXP del kernel 4.14.98 sono le stesse per tutti i clienti i.MX [K5047]) e i numeri di
qualità misurati in pubblico. Rischio principale: Lynx, Wind River, il CIP, Root/Aikido o Canonical portano gli
agenti sui kernel dei fornitori di chip.

**Il metodo diverso:** stessi soldi che oggi vanno ai servizi di manutenzione; agenti con ciclo compila-e-prova invece
di ingegneri a giornata; correzione a ogni CVE invece che 1-4 volte l'anno; niente board farm nostra (prova nella CI
del cliente).

**Verdetto: regge con condizioni** (il passaggio dal triage al backport è un cambio di direzione: decisione di Mirko).
Condizioni: circa 80% di backport corretti e zero patch sbagliate che passano come buone, misurati su casi pubblici;
clienti con CI e banco prova automatici (restringe il mercato iniziale: primo cliente probabile un produttore medio
su NXP i.MX o ST STM32MP con CI e schede vere, deduzione del giro 8 [M4]); partire dalle schede più diffuse con una
libreria condivisa; prezzo confrontato con il preventivo che hanno già.

**Giro 10: cambia la forma del prodotto** (`temi/O3-cra-primi-clienti.md`). I BSP dei fornitori non sono vecchi come
versione, ma ogni ramo si ferma dopo circa un anno: NXP 6.12 è fermo a 6.12.49 con 72 rilasci stable di arretrato, il
6.6 ne ha 112, il 6.1.55 (base del kit i.MX9 di DAVE) 139 [calcolo O3]. In 12 mesi 11.097 CVE del kernel; un BSP fermo
a 6.12.49 ne ha 8.097 che lo toccano, 810-2.430 dopo il filtro della configurazione, e solo 22-65 senza correzione
stable [calcolo O3, due modi]. Quindi il lavoro è prima unire di continuo le stable sul ramo del fornitore, poi fare i
backport quando il ramo finisce: 6.1 e 6.6 finiscono a dicembre 2027, quando parte il CRA [O3005]. Le FAQ della
Commissione dicono che se il componente non è più supportato il produttore deve rimediare con altri mezzi, per esempio sostituendo il componente o "developing a patch
autonomously" [O3013 r.387].
Concorrenti e possibili canali: DAVE (Italia) e PHYTEC vendono già la manutenzione del BSP per il CRA, senza agenti
[O3015, O3016, O3033]. Strumenti aperti riusabili: PortGPT, FixMorph, BackportBench con licenza MIT; MigGPT senza licenza [O3].

**Giro 13: cosa vendere e a che prezzo** (`temi/R1-cosa-vendere-cra.md`, calcoli `R1_cra_stable` e `R1_cra_prezzi` in
due modi). Sul testo del CRA [I5001]: si applica dall'11/12/2027, le segnalazioni (art. 14) dall'11/9/2026 anche per i
prodotti già venduti (art. 69(3)); supporto per almeno 5 anni e ogni aggiornamento disponibile per 10 (art. 13(8)-(9));
multe fino a 15 M€ o 2,5% del fatturato (art. 64). Nessun rinvio trovato [R1061]. Prezzi pubblici delle alternative:
Timesys (NXP) 75.000 $ per 3 schede l'anno nel 2020 [M4044]; CIP 9.242 € l'anno per un'azienda sotto 100 dipendenti, ma
senza le patch NXP [R1065]; freelance kernel in area tedesca, mediana 90 €/h [R1032]; Digi vende già pacchetti annuali
con 8 o 32 ore di "integrazione patch" [R1017-R1019, R1022]. PHYTEC, embeddedTS e Toradex uniscono già le stable ai loro BSP
[R1068, R1028, R1056]: per chi usa i loro moduli il lavoro è già incluso. La stable 6.12 ha avuto 61 release in un anno
(una ogni 6 giorni) e solo l'1,3% dei commit tocca aree NXP; le ore per un merge non sono pubbliche (ipotesi 136-2.816 h
l'anno per ramo, scarto di 20 volte). Proposta (deduzione, il prezzo lo decide Mirko): pilot fisso 3.600-10.800 € (ramo
portato all'ultima stable, avviato sulla scheda del cliente, elenco delle CVE chiuse), poi 30% del valore verificato con
tetto pari al canone dell'alternativa: 3,6-13,5 k€ per ramo l'anno. Il ricavo diventa interessante solo vendendo lo stesso
ramo NXP a più clienti (33 k€ con 5, 132 k€ con 20). Condizione nuova: misurare le ore vere di un merge sul ramo NXP
(prova 6 della sezione 6, serve il sì).

## 4. Fenvix contro ScaleOps (la domanda di Mirko delle 20:07)

**Cosa vendiamo e a chi:** `fenvixd`, che libera la RAM delle sandbox degli agenti mentre aspettano, guidato dai
segnali dell'agente, a chi fa girare o ospita quelle sandbox. Schede: `temi/G1`-`G4`, `I1`, `J5`, `K4`.

**Cosa fa ScaleOps e perché ha i suoi limiti.** Lo swap degli agenti parte solo su EKS con Karpenter, e il motivo
probabile (deduzione della scheda G1) è tecnico, dai limiti documentati qui sotto, e commerciale (i clienti
sono su AWS): nello swap di Kubernetes lo spazio di swap cresce con la richiesta di memoria, e un pod con swap non può
cambiare memoria senza riavvio; su GKE il ridimensionamento chiede il riavvio e su AKS i pod non possono usare swap (deduzione: il parametro di swap non c'è tra quelli di AKS)
[G1037, G1039, G1043, G1044]. Prezzo su AWS Marketplace: 4.167 $/mese per unità con contratto, più 9 $ per ogni unità oltre il contratto [G1023]. Nessun cliente
nominato per la funzione agenti [G1].

**Dove non arriva, e perché.** Le piattaforme fuori da Kubernetes (Modal, E2B, Daytona) hanno i soldi ma se lo fanno in
casa e comprano aziende intere, non componenti (Baseten ha comprato Blaxel) [J5]. Sulle Nitro Sandboxes di AWS la
memoria è fissata all'avvio: non la recupera nessuno, nemmeno noi [J5001, J5002]. GKE e AKS: limite temporaneo, che
vale anche per noi [J5]. Nei rollout RL dei laboratori la RAM delle sandbox vale il 3,3-3,7% del costo GPU (dati
Amazon) e i laboratori lo fanno in casa: **il segmento RL cade** come mercato principale [K4024, K4].

**Cosa abbiamo di diverso.** L'unico dato pubblico (Ambar): un recupero guidato dai segnali aggiunge poca densità
(+3/+14%) rispetto a uno "dal comportamento", ma rallenta molto meno (+5,5% invece di +16%) [G4001]. Togliere la
memoria uguale tra sandbox in parte è già gratis, e tra clienti diversi è vietato per sicurezza [I1].

**Verdetto: regge con condizioni (debole).** Lo spazio che resta sono le attese corte del modello dentro il turno
(15-26% del tempo acceso nelle nostre tracce, `lab/exp8-tracce/RISULTATI.md`), che le pause gratuite non coprono
(Substrate sospende a fine turno e riprende in circa 500 ms [J5021]). Va misurato contro una versione "tipo ScaleOps"
sullo stesso banco (sezione 6).

**Giro 11: la nicchia si stringe** (`temi/P3-fenvix-novita.md`). Google Agent Compute Engine fa la stessa cosa
dentro Google (anteprima annunciata "in the coming months" [G3018 r.240]): quando l'agente aspetta il modello la sandbox lo segnala e viene messa in pausa con "zero
active resources" [G3018 r.176]. Blaxel (ora di Baseten) mette in pausa le sandbox dopo circa 5 secondi senza attività
e le riprende in circa 25 ms [P3031 r.361]. AWS AgentCore libera la memoria "entro minuti" e fa pagare quella usata
[P3037, P3039]. Le altre piattaforme sono più lente: E2B circa 17 secondi tra pausa e ripresa per 4 GiB (4 s per GiB
per la pausa più circa 1 s di ripresa [P3017 r.407-408], calcolo P3); Fly Sprites mette in pausa dopo circa 30 secondi senza
attività e riprende in 100-500 ms [P3018 r.87-89]. In Kubernetes dalla 1.37 il kubelet riporta `memory.high` a "max" quando riconcilia, per esempio a un riavvio
o a un ridimensionamento [P3015 r.1032-1035]: un demone
che scrive nei cgroup rischia di essere sovrascritto. ScaleOps: nessuna novità dopo il 26/11/2026 [P3025]. Nessuno
compra componenti "libera RAM": si comprano aziende intere. Verdetto aggiornato: più debole; resta solo per chi ha
server propri e attese del modello tra circa 5 e 30 secondi, con ripresa misurata sotto circa 100 ms.

## 5. Gli altri candidati

| Candidato | Esito | Perché (scheda) |
|---|---|---|
| Provare le patch su copia del server con traffico vero, per banche | regge con condizioni | traffic replay esiste già (Speedscale, Keploy); il buco sono le patch di sistemi senza codice, su VM, con dati mascherati come chiede DORA; chi fa questa tecnica ha raccolto poco (1,3-9 M$) (K3, L1) |
| Modelli piccoli addestrati per il cliente | regge con condizioni, "perché noi" non trovato | mercato vero (Palo Alto compra Applied Compute per 4,5 mld $), ma i metodi diversi proposti sono già sulle pagine dei concorrenti (I2, K1) |
| Bolletta Datadog prima del rinnovo, a percentuale | debole | Datadog e Grafana regalano le leve; Tero, stessa idea, comprata da Cribl (I4) |
| Freddo industriale in Italia (prodotto completo) | debole | 30-95 mila €/sito ma mercato italiano piccolo; lo spostamento puro vale il 2% della bolletta (J2) |
| Aiuti energia per PMI 50-1.000 MWh | debole | la norma non è ancora legge e può diventare uno sconto automatico (J4) |
| **Nuovo, giro 8:** CBAM per importatori italiani di acciaio e cemento (scegliere i fornitori e raccogliere i loro dati verificati invece dei valori predefiniti; pilot fisso, poi percentuale del risparmio) | regge con condizioni | Italia primo importatore UE di merci CBAM (23,02 Mt nel 2025, dato di un sito editoriale che prende commissioni dai fornitori); prima restituzione dei certificati il 30/9/2027, 100 € di multa per certificato mancante; barre turche 2027: 121,52 €/t con il valore predefinito, 88-105 €/t risparmiati con dati veri (calcolo in due modi); 39 software CBAM, di cui 9 pubblicano il prezzo: da 0 a 2.990 €/anno per gli importatori UE (i prezzi in sterline, fino a 999 GBP al mese, sono di strumenti pensati anche o solo per il CBAM del Regno Unito), gli altri su preventivo [M5056 r.198, M5058 r.53, 132], nessun prezzo a percentuale visto; condizione: una parte del risparmio arriva comunque se il fornitore fa verificare i suoi dati (M5); **giro 9** (`temi/N1-cbam-acciaio.md`): i numeri sono confermati sul testo legale (Reg. 2025/2620 e 2025/2621), ma la scelta dei fornitori per costo CBAM la vendono già CarbonChain, kolum, Greenly e Deloitte, e gran parte del risparmio arriva senza di noi (i produttori grandi verificano da soli): con l'80% che arriva comunque, a noi 16-21 k€ l'anno per un cliente da 5.000 t invece di 79-105 k€ (ipotesi). Verdetto aggiornato: **debole**, regge solo puntando sui fornitori piccoli che da soli non verificano |
| **Nuovo, giro 9:** batterie di accumulo in Italia, software per ottimizzarne i ricavi | debole, regge con condizioni | le batterie delle aste MACSE le muove Terna; le batterie grandi in funzione sono per oltre l'85% di Enel; quelle delle aziende tra 100 kWh e 1 MWh sono 628 per 102 MWh; molti ottimizzatori sono già attivi o elencati per l'Italia, con commissioni tipiche del 3-10% del ricavo secondo uno di loro (Sympower); a noi 650-3.240 €/MW/anno (ipotesi). Idea più furba: le offerte pubblicate dal GME dopo 7 giorni per ogni impianto permettono di misurare il ricavo perso senza chiedere accesso (N2) |
| **Nuovo, giro 9:** perdite di refrigerante (F-gas) in supermercati e magazzini frigoriferi, a percentuale dei kg non ricaricati | regge con condizioni | il risparmio si conta sulla Banca dati F-gas nazionale; Matelex: 28% di ricariche in meno su 109 supermercati Auchan; Axiom (solo software) ha raccolto oltre 12 M$; sul solo gas a noi 56-680 € a negozio l'anno, il valore vero sta in gas più visite del tecnico più energia (N3) ; **giro 12** (`temi/Q2-perdite-fgas.md`): il taglio delle quote HFC del 2027 è verificato sul testo del Reg. 2024/573 (-49,5%, Allegato VII) [Q2001]; sopra 500 t CO2e il sistema di rilevamento è già obbligatorio, quindi le visite risparmiate contano soprattutto tra 50 e 500 t (sotto 50 t si passa da 12 a 24 mesi, ma per un supermercato pesa poco); dal 2022 niente centrali HFC nuove, si lavora sulla base installata prima; Matelex è già in Italia con Climalife [Q2022], Carel e Danfoss con il loro hardware; negli USA l'EPA accetta per iscritto il rilevamento "indiretto" da software, in Italia nessuna fonte 2024-26 lo conferma o lo esclude; 17.440 supermercati più 946 ipermercati (ISTAT, fine 2023) [Q2008]. A noi 52-737 € a negozio l'anno dal basso, 589-2.227 € dall'alto (i due modi non coincidono: B è da circa 3 a 11 volte A, si chiarisce solo con i dati di un cliente); caso medio 81 k€ l'anno per una catena di 300 negozi. Verdetto: **regge con condizioni**, da vendere tramite un manutentore grande o una catena con impianti di marche diverse |
| **Nuovo, giro 9:** rimborso del contributo CONAI sugli imballaggi esportati, dalle fatture elettroniche | regge con condizioni (piccolo) | procedure per l'export facoltative e, per i piccoli, il tempo pesa rispetto al beneficio (quanti non le usano non è verificato); BDO vende già il servizio; a noi 0,8-8 k€ per PMI; regole facili da copiare (N3) |
| **Nuovo, giro 11:** recupero delle somme pagate in più ai fornitori, per aziende medie italiane, dalle fatture XML dello SdI, al 20-30% di quanto recuperato | regge con condizioni (giro 12: debole come servizio a percentuale) | giro 11, con tre numeri superati al giro 12 (segnati con "superato"): modello a percentuale già in uso nel mercato; le fatture passive dal 2019 si scaricano in blocco con delega (superato: restano nell'area AdE solo circa 2 anni); contro: Xelix (160 M$ raccolti) fa l'audit storico gratis ai suoi clienti, con controlli buoni si recupera solo lo 0,05% della spesa (superato: è il tasso di errore, il recuperato è lo 0,00038%), sconti presi per email non stanno nell'XML; a noi 11-79 k€ per il primo audit su un cliente da 50 M€ di spesa (ipotesi) (P2) (superato: rifatto al giro 12 qui sotto) ; **giro 12** (`temi/Q1-recupero-fatture.md`): due numeri di P2 erano sbagliati. Lo 0,05% del Texas è il tasso di errore stimato, non il recuperato, che è lo 0,00038% della spesa (205.475 $ su 54 mld $) [Q1003]; l'appaltatore non ha rinnovato perché "not profitable" [Q1003] e al bando del 2017 non si è presentato nessuno [Q1012]. Le fatture restano nell'area AdE solo fino al 31/12 del secondo anno dopo la ricezione [Q1014, punto 8.1], quindi l'audit copre circa 2 anni; la delega è solo per commercialisti, CAF e simili [Q1014]. Nell'XML c'è il prezzo unitario su ogni riga, ma non i doppi pagamenti né le note di credito mai emesse; il doppione identico lo scarta già lo SdI. A noi 0,005-6 k€ per un cliente mediano in 2 anni (calcolo in due modi). Verdetto aggiornato: **regge con condizioni, debole come servizio a percentuale**; regge come strumento per commercialisti o gestionali, o con estratto conto e pilot fisso, se trova almeno lo 0,1% della spesa |
| **Nuovo, giro 11:** dazi UE, preferenze non usate e rimborso dei dazi pagati in più | debole, regge con condizioni (piccolo per cliente) | l'UE usa già il 90% delle preferenze all'import; KPMG lo fa già; a noi circa 31 k€ una volta e 10 k€ l'anno per un cliente tipo (ipotesi) (P2) |
| **Nuovo, giro 13:** più GPU negli stessi kW per flotte Hopper, A100 e AMD (limite di potenza regolato ogni pochi secondi via BMC, `nvidia-smi`, `amd-smi`; a percentuale dei kW non affittati o delle GPU in più) | regge con condizioni | la potenza è il limite: Meta scrive che ha "overtaken the supply of AI accelerators" [R3045]; colocation USA libera all'1,2% [R3017]; il software Nvidia DPS copre solo Blackwell e successivi ed è in "Developer Preview" [R3007, R3008], mentre Hopper è la base installata (460.904 GPU contro 100.128 GB200/GB300 [R3024]); concorrente diretto con lo stesso prezzo a quota del valore: Hammerhead (10 M$, nessun cliente nominato) [R3028, R3013]; i grandi lo fanno in casa. A noi 26-306 k$ l'anno per MW contando i kW non affittati (modo 1 del calcolo `R3_kw_gpu`, rifatto in awk; ipotesi). Stesso motore del candidato 1 (agente, regolatore, misura): possibile secondo prodotto. Va misurato su H100 (noleggio, serve il sì) (R3) |
| **Nuovo, giro 13:** kW "interrompibili" venduti dai colocation sulla potenza affittata e non usata | regge con condizioni, più incerto | gli inquilini usano di solito meno del 60% dei kW affittati, ma i colocation sono pagati sui kW affittati e nessun inquilino vuole cederli [R3037] (R3) |
| **Guardati al giro 13, più deboli:** CPU, SSD/NAND, dischi, acqua, tecnici, IPv4 | deboli | dettagli e fonti in R3; per la NAND le fonti si contraddicono (calo dal 2027 per TrendForce [Q3033], scarsità fino al 2030 per Phison [R3050]) |
| **Nuovo, giro 8:** congestione di rete in Olanda | debole | 14.000 aziende in attesa, ma mercato affollato (Tibo, Eddy Grid, una piattaforma pubblica) e circa 35.000 €/anno di risparmio per sito da 1 MW (M5) |
| **Cadute con prove** (decisione a Mirko) | | agenti vocali a percentuale: Vapi e Retell lo includono (I3); rimborsi dazi USA: riservato ai broker con licenza, 19 CFR 111.1 (J3); Fenvix nei rollout RL (K4); aiuti energia alle micro imprese: circa 327 €/anno (J4) |

## 6. Cosa va testato, in ordine (il prodotto non è finito con la ricerca)

| # | Prova | Per quale candidato | Costo | Serve il sì di Mirko? |
|---|---|---|---|---|
| 1 | Nostro controllo contro memtierd e kernel tarato (zswap, DAMON, la configurazione che Red Hat giudica competitiva [O1019]) su VM tipo hosting: VM in più a parità di p99, con CPU condivisa, steal time e scritture sul disco misurati | 1 | serve una macchina con KVM (questa non ce l'ha): circa 40-185 $ a settimana di noleggio a listino [P1025] | Sì (spesa) |
| 2 | Backport fatti da agenti su casi pubblici già risolti a mano (CIP, rami NXP), confronto patch per patch | 2 | chiamate API | Sì (spesa) |
| 3 | Calcolo sulle tracce: quanta RAM-tempo sta nelle attese corte dentro il turno | 3 | gratis | No (calcolo su dati che abbiamo) |
| 4 | Versione "tipo ScaleOps" contro i segnali sullo stesso banco, p50/p99 | 3 | gratis, ma lavoro nuovo | Sì (lavoro nuovo) |
| 5 | Domande a 3-5 provider, produttori o piattaforme | tutti | gratis | Sì (scrivere a terzi) |
| 6 | Unire la stable 6.12.121 sul ramo NXP lf-6.12.49 e contare i conflitti (giro 10) | 2 | gratis | Sì (lavoro nuovo) |

## 7. Pagine e revisione

- Pagine salvate intere: 2.933 file in `docs/ricerca-idee/fonti/` (601 con risposta diversa da HTTP 200: 596 vuoti o bloccati, segnati nelle schede, e 5 registri di comandi git del giro 10, O3001-O3004 e O3039); erano 1.604 e 297 prima del giro 8, 2.009 e 400 prima del giro 9, 2.206 e 444 prima del giro 10, 2.387 e 491 prima del giro 11, 2.527 e 517 prima del giro 12, 2.723 e 555 prima del giro 13.
- Pagine lette per intero dichiarate dai ricercatori: circa 2.010 (1.150 prima del giro 8, 1.394 prima del giro 9, 1.519 prima del giro 10, 1.623 prima del giro 11, 1.720 prima del giro 12, 1.870 prima del giro 13).
- Revisione di questo memo: vedi la sezione "Revisione" in fondo (aggiunta dopo i giri).

## GSTACK REVIEW REPORT (plan-ceo-review, modalità HOLD SCOPE)

Skill: gstack `plan-ceo-review`, modalità HOLD SCOPE (deciso da Claude, da rivedere: il memo è un risultato di
ricerca, non va allargato ma reso solido). Revisore esterno: istanza nuova di Claude (Codex non installato), solo file e
domanda; esiti nella sezione "Revisione" qui sotto.

**Controllo del sistema.** Branch `claude/agenti`; nessun design doc gstack; nessuna decisione vincolante registrata.
Tutti gli ID di fonte citati nelle sezioni 2-4 esistono in `docs/ricerca-idee/fonti/` (controllato con un ciclo `ls`).

**0A Premessa.** Domanda di Mirco: un prodotto "stile OLX" (mercato provato, metodo diverso) con le 4 prove e le
domande da investitore. Il memo risponde con 3 candidati e nessuno "finito", coerente con la richiesta "dire cosa va
testato". Premessa tenuta.

**Tabella delle premesse (controllo a campione sulle fonti, riga per riga):**

| Affermazione del memo | Fonte, riga | Esito |
|---|---|---|
| MEXT 3,99 $/GB/anno prima di AMD | K2035 r.100 | confermata |
| MEXT solo EPYC, un core per VM ospite, venduto con HPE | K2030 r.199, 211, 255 | confermata |
| MEXT: NVMe dedicato, swap spento | K2031 r.397 | confermata |
| Hetzner limita i server nuovi dal 26/6/2026 | K2005 r.226 | confermata |
| Hostinger: 64 GB a oltre 3.000 € | K2062 | confermata |
| Agenti per il backport dal 50% all'80% (Azure Linux di Microsoft) | I5007 r.250-252 | confermata |
| CIP 20.000 $ l'anno per scheda | K5058 r.66 | corretta dal revisore: è la quota per scheda di riferimento dei membri Silver |
| ScaleOps 4.167 $/mese per unità, 9 $ per unità in eccedenza | G1023 r.125-140 | corretta al giro 3 |
| RL: memoria 3,3-3,7% del costo GPU | K4024, K4 r.120 | confermata |
| Ambar: P50 +5,5% contro +16% | G4001, G4 r.85 | confermata |
| Attese del modello 15-26% | `lab/exp8-tracce/RISULTATI.md` r.22 | confermata |
| J1: 15.702 $ per host, negativo nel caso peggiore | `calcoli/J1_valore_gb.out` | confermata |
| K5: 1.600-9.700 BSP, 30-390 M€ | K5 r.94, 130 | confermata |
| Quota fredda 32% (Google), 35% (Meta) | J1034 r.232, A029 r.69 | confermata |

unverified=0 nelle righe controllate.

**Rilievi della revisione CEO (corretti nel memo):**
1. ALTO: il calcolo dei soldi del candidato 1 contava la DRAM non comprata (preventivo), mentre il "metodo diverso"
   del memo è vendere VM in più sulla RAM già installata. Aggiunto il calcolo giusto in due modi
   (`calcoli/R1_vm_in_piu.py` e `.awk`, risultati in `.out`): 3.067-4.954 € l'anno per host (Python) e 3.019-4.888 €
   (awk, VM intere).
2. MEDIO: il memo indicava il prefetch come difesa, ma è proprio il metodo di MEXT [K2030 r.195-196]. Corretto: il
   prefetch ci distingue dal kernel, non da MEXT.

**Sezioni 1-10 (in breve, per un memo di strategia senza codice):** architettura e flussi: non si applicano (nessun
codice). Errori e casi limite: il memo dichiara i rischi principali (NVMe caro, risparmio negativo, CPU non
verificata, pagine Sangfor bloccate). Sicurezza: la condivisione di memoria tra clienti diversi è segnalata come
vietata (sezione 4). Test: la sezione 6 elenca le prove e chi deve dare il sì. Osservabilità e rilascio: non si
applicano. Futuro a 6 mesi: il rischio più grande è il prezzo della memoria che scende (domanda posta ad AMD [K2030]);
il candidato 1 vale finché dura la scarsità. Sezione 11 (interfaccia): saltata, nessuna interfaccia.

**0I Tempi.** Ora 1: prova 3 (gratis, calcolo sulle tracce). Ore 2-6: servono i sì di Mirco per le prove 1, 2, 4, 5.

## Revisione

- **Giro 1** (revisore esterno nuovo, 42 controlli, calcoli rilanciati): 0 critici, 1 alto, 1 medio, 2 bassi.
  - ALTO: "gli scanner non fanno la correzione" contraddetto da Exein ("AI-driven remediation" [K5002 r.50]).
    Corretto in sezioni 1 e 3: la differenza è la patch del kernel BSP provata, Exein è il rischio.
  - MEDIO: MEXT "solo server nuovi" non provato (si installa su infrastruttura esistente [K2031 r.365]). Corretto.
  - BASSO: 18-22% di MEXT: solo il 18% è il caso AMD IT. Corretto.
  - BASSO: CIP 20.000 $ è la quota per scheda di riferimento, non un servizio di correzione. Corretto.
- **Giro 2** (revisore esterno nuovo, 38 controlli): 0 critici, 0 alti, 1 medio, 5 bassi; verdetto PULITO.
  - MEDIO: citazione "automated remediation guidance" con ID sbagliato (era K5001, non I5068). Corretto.
  - BASSI: Exein ha raccolto oltre 170 M€, non 100; quote CIP 100.000-220.000 $; AKS è una deduzione; il ricavo R1 è
    un tetto; il conteggio degli ID citati era sbagliato (al giro 4 tolto il numero: conta che esistano tutti). Tutti corretti.
- **Giro 3** (revisore esterno nuovo, 36 controlli, rilettura delle correzioni del giro 2): 0 critici, 0 alti,
  0 medi, 6 bassi; verdetto PULITO. Bassi corretti: prezzo ScaleOps (4.167 $ per unità, 9 $ in eccedenza); file non
  validi 297 e non circa 250; "motivi tecnici" di ScaleOps segnati come deduzione; riga K4 r.120; CIP 20.000 $ per
  scheda accettata dei Silver (senza "in più"), 100.000 $ solo per i soci Linux Foundation; ID Sangfor esatti.
- **Giro 4** (revisore esterno nuovo, 27 controlli, rilettura delle correzioni del giro 3): 0 critici, 0 alti,
  0 medi, 3 bassi; verdetto PULITO. Bassi corretti: tolto il numero degli ID (conta che esistano tutti); aggiunto il
  motivo commerciale di ScaleOps (scheda G1); tolto K2060 (profilo LinkedIn, non Sangfor) dalle pagine Sangfor.
- **Giro 5** (revisore esterno nuovo, 38 controlli, rilettura delle correzioni del giro 4): 0 critici, 0 alti, 0 medi,
  0 bassi sul memo; verdetto PULITO. Un basso sulla scheda `temi/K2-memoria-livelli-mercato.md` r.188 (intervallo
  K2053-K2061 che comprende pagine Nutanix e LinkedIn): lasciato com'è, perché il memo cita gli ID esatti e la stessa
  scheda li elenca giusti alla r.46; si corregge al prossimo passaggio sulla scheda.

**Esito:** 5 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/1/1/2; 2) 0/0/1/5; 3) 0/0/0/6; 4) 0/0/0/3;
5) 0/0/0/0. Ultimo giro pulito.

## GSTACK REVIEW REPORT, aggiornamento del giro 8 (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` rilanciata sull'aggiornamento (HOLD SCOPE, deciso da Claude, da rivedere). Telemetria
gstack lasciata spenta (deciso da Claude: è un invio di dati all'esterno, non serve al lavoro).

**0A Premessa.** Il coordinatore ha chiesto, per conto di Mirco, di continuare la sola ricerca fino alle 12:00:
approfondire i tre candidati, soprattutto la memoria a livelli, e cercare candidati sfuggiti. Il giro 8 risponde a
questo; nessuna prova pratica né spesa.

**Controllo a campione delle affermazioni nuove (fonte, riga):** netcup "allocated dynamically" (M1045 r.28) e
"assigned to you exclusively" (r.37); ZAP ballooning (M1025); OVH "virtuellement dédiée" (M1050 r.59) e "obligation
de moyens" (r.250); Azure Coach 26% (M1042 r.188), opzione scontata (r.360), CPU 69% (r.600); MEXT nella VM ospite e
64 GB (M2006 r.129, 214); RFE Red Hat "In Progress", aggiornata il 27/11/2026 (M2072); memtierd v0.1.1 del 15/3/2024
(M2021); Red Hat lavori futuri "Dynamic tiering ratio per VM" (M3043 r.273); IDC "persist beyond 2027 in key segments"
(M5036 r.148); Kroah-Hartman "two-thirds of the patches were right" (M4037 r.523); CIP gateway LLM e Codex (M4063
r.271, 307). Tutte confermate.

**Rilievi della revisione CEO (corretti nel memo):**
1. MEDIO: "arriverebbe gratis a chi usa KVM" era troppo largo: la richiesta Red Hat è per OpenShift Virtualization;
   a tutti gli utenti KVM arriverebbe solo se le patch entrano in QEMU. Corretto, e aggiunta la richiesta stessa come
   prova di domanda (rapporto freddo/caldo circa 4 a 1).

**Sezioni 1-10:** come nel primo report (memo di strategia, niente codice). Futuro a 6 mesi: il rischio nuovo è il
tempo (Red Hat, CIP, Root/Aikido possono arrivare prima); la scarsità di memoria regge oltre il 2027 in alcuni
segmenti secondo IDC [M5036]. Sezione 11 saltata (nessuna interfaccia).

### Revisione dell'aggiornamento del giro 8

- **Giro 1** (revisore esterno nuovo, 48 controlli, calcoli M1-M5 rilanciati): 0 critici, 1 alto, 2 medi, 6 bassi.
  - ALTO: nella scheda M5 e nel registro le batterie in Italia (MACSE) erano "cadute" senza prova. Corretto: "non
    approfondito".
  - MEDI: CBAM, solo 9 software su 39 pubblicano il prezzo; Azure Coach: il 26% è una simulazione. Corretti.
  - BASSI: data KVM Forum 12/11; 50 MB/s è una configurazione d'esempio, non il default; MEXT anche su Threadripper;
    memtierd "senza versioni nuove" invece di "fermo"; zram citato dal forum Proxmox, non dal wiki; IDC "in alcuni
    segmenti". Corretti.
- **Giro 2** (revisore esterno nuovo, 66 controlli, calcoli rilanciati): 0 critici, 0 alti, 1 medio, 4 bassi; verdetto
  PULITO. MEDIO: i prezzi CBAM pubblicati arrivano a circa 12.000 GBP l'anno, non 3.000 €. Corretto nel memo e in M5.
  BASSI: "fermo" e "default" di memtierd rimasti in M2, M3, nel registro e nel commento di `M3_in_casa.py`; "in alcuni
  segmenti" mancante in M5; la richiesta Red Hat è di un cliente e il 50-70% vale con i moduli più densi. Corretti.
- **Giro 3** (revisore esterno nuovo, 44 controlli, rilettura delle correzioni del giro 2): 0 critici, 0 alti, 1 medio,
  5 bassi; verdetto PULITO. MEDIO: i 12.000 GBP erano di uno strumento per il CBAM del Regno Unito; per gli importatori
  UE i prezzi pubblicati vanno da 0 a 2.990 €/anno. Corretto (memo e M5, anche il "9-11" del giro 2 torna "9").
  BASSI: RFE Red Hat "senza data" non provabile dalla pagina scaricata; Coach "fino a circa" il 26% (anche nel
  registro); memtierd importato da 2 moduli. Corretti.
- **Giro 4** (revisore esterno nuovo, 35 controlli, rilettura delle correzioni del giro 3): 0 critici, 0 alti, 0 medi,
  3 bassi; verdetto PULITO. Bassi corretti in M2 (r.122 e r.137, rimasti dal giro 3), nel memo e in M5 (CBAMable serve
  importatori UE e UK tramite spedizionieri; Oportax è solo UK per importatori). Le ultime correzioni sono testuali,
  rilette al giro 5.
- **Giro 5** (revisore esterno nuovo, 27 controlli mirati sulle correzioni del giro 4): 0 critici, 0 alti, 0 medi,
  1 basso informativo (la richiesta RFE-8136 oggi ha la chiave CNV-75356, già citata sopra); verdetto PULITO.

**Esito dell'aggiornamento:** 5 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/1/2/6; 2) 0/0/1/4; 3) 0/0/1/5;
4) 0/0/0/3; 5) 0/0/0/1. Ultimi quattro giri puliti.

## GSTACK REVIEW REPORT, aggiornamento del giro 9 (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sull'aggiornamento (HOLD SCOPE, deciso da Claude, da rivedere; suggerimenti proattivi
di gstack lasciati sui quattro di base, la raccomandazione). **0A Premessa:** continuare la sola ricerca fino alle 12:00
(coordinatore per conto di Mirco); il giro 9 approfondisce il candidato nuovo (CBAM) e le batterie lasciate "non
approfondite", e cerca scadenze del 2027. **Controllo a campione:** seconda asta MACSE 11.382 €/MWh-anno (N2032 r.18);
Enel oltre l'85% delle batterie in funzione (N2027 r.97); Matelex 28% di ricariche in meno su 109 supermercati (N3072
r.448-451); registrazione F-gas entro 30 giorni (N3053 r.80); ottimizzatori con ricavo minimo garantito (N2006 r.81,
124); pagine CarbonChain, kolum e Deloitte sulla scelta dei fornitori (N1031, N1032, N1035). Confermati.
**Rilievo della revisione CEO:** BASSO, la scheda N2 r.149 diceva "sopra 100 kWh sono 628" mentre r.85 dice 628 tra
100 kWh e 1 MWh (693 sopra 100 kWh). Corretto nella scheda; il memo usava già il dato giusto.
**Sezioni 1-10:** come nei report precedenti. Esito strategico: il giro 9 non cambia l'ordine dei candidati; il CBAM
scende da "regge con condizioni" a "debole". Sezione 11 saltata (nessuna interfaccia).

### Revisione dell'aggiornamento del giro 9

- **Giro 1** (revisore esterno nuovo, 52 controlli, calcoli N1-N3 rilanciati): 0 critici, 0 alti, 4 medi, 3 bassi;
  verdetto PULITO. MEDI: codici EORI della prima delibera 154, non 147 (N1); "da 1,6 a 5 volte meno" non veniva dal
  calcolo (N2: da 1 a circa 17); "almeno 11 ottimizzatori al 3-10%" troppo forte (memo e N2); "poco usate" per le
  procedure CONAI non verificato (memo). BASSI: differenza anche sulla Cina nel calcolo N1; titolo del memo; riletture
  del giro 9. Tutti corretti; le correzioni vanno al giro 2.
- **Giro 2** (revisore esterno nuovo, 29 controlli, rilettura delle correzioni): 0 critici, 0 alti, 1 medio, 0 bassi;
  verdetto PULITO. MEDIO: in N2 r.150 (verdetto) era rimasto "1,6-5 volte meno". Corretto in "da 1 a circa 17 volte".
- **Giro 3** (revisore esterno nuovo, 22 controlli, rilettura della correzione del giro 2): 0 rilievi; verdetto PULITO.
  Osservazione non votata, lasciata com'è: "senza chiedere accesso" alle offerte GME vuol dire senza chiederle al
  proprietario; le condizioni d'uso del GME sono già segnate come non verificate nella scheda N2.

**Esito dell'aggiornamento del giro 9:** 3 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/4/3; 2) 0/0/1/0;
3) 0/0/0/0. Tutti i giri puliti.

## GSTACK REVIEW REPORT, aggiornamento del giro 10 (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sull'aggiornamento (HOLD SCOPE, deciso da Claude, da rivedere). **0A Premessa:** chiudere
i dubbi che decidono i candidati 1 e 2 (rischio Red Hat, dolore dei provider, forma del prodotto CRA). **Controllo a
campione:** "competitive memory tiering performance" (O1019 r.5); netcup "dreistellig" e "overbooking ratios" (O2053
r.50, 160); Hetzner Helsinki -15% e "lower purchase prices" (O2070 r.5, 183); "autonomously" (O3013 r.387); 6.1 e 6.6
fino a dicembre 2027, 6.12 e 6.18 fino a dicembre 2028 (O3005 r.56-71). Confermati.
**Rilievo della revisione CEO:** BASSO, l'overcommit di default 110%/150% era citato solo con O1024; la fonte diretta è
la richiesta CNV-70550 (O1022). Corretto.
**Esito strategico:** il giro 10 rafforza il candidato 1 sul tempo (finestra di circa un anno su Proxmox e OpenStack) e
lo obbliga a battere il kernel tarato; il candidato 2 cambia forma (merge delle stable prima dei backport). Sezioni 1-10
come nei report precedenti; sezione 11 saltata.

### Revisione dell'aggiornamento del giro 10

- **Giro 1** (revisore esterno nuovo, 42 controlli, calcoli O1-O3 rilanciati): 0 critici, 0 alti, 1 medio, 5 bassi;
  verdetto PULITO. MEDIO: "swap GA in CNV 5.0" non provato (in 5.0 è anteprima, la GA non ha versione). Corretto nel
  memo e in O1. BASSI: fonte PHYTEC (O3033, non O3021); 5 dei 491 file non-200 sono registri git letti; conteggi delle
  pagine bloccate in O1 e O2; FAQ CRA "patch autonomously" è uno di due esempi; Sangfor "non ai provider" è una
  deduzione. Corretti. Nota: il calcolo O3 legge il repository delle CVE del kernel da `/tmp/o3data/vulns` (commit
  scritto in `calcoli/O3_cve_date.meta`): si rifà clonando quel commit.
- **Giro 2** (revisore esterno nuovo, 31 controlli, rilettura delle correzioni): 0 critici, 0 alti, 1 medio, 2 bassi;
  verdetto PULITO. MEDIO: in cima era rimasto "; cioè vuoti o bloccati" dopo i 5 registri git. Tolto. BASSI: per DAVE
  aggiunta la fonte O3015 (pagina CRA); Sangfor letto da stampa italiana, non da un rivenditore. Corretti.
- **Giro 3** (revisore esterno nuovo, 16 controlli, rilettura delle correzioni del giro 2): 0 rilievi; verdetto PULITO.

**Esito dell'aggiornamento del giro 10:** 3 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/1/5; 2) 0/0/1/2;
3) 0/0/0/0. Tutti i giri puliti.

## GSTACK REVIEW REPORT, aggiornamento del giro 11 (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sull'aggiornamento (HOLD SCOPE, deciso da Claude, da rivedere). **0A Premessa:**
misurare quanto è grande il buco contro il kernel tarato, cercare altri candidati, aggiornare Fenvix. **Controllo a
campione:** "zero active resources" (G3018 r.176); Blaxel "about 5 seconds of inactivity" e "roughly 25ms" (P3031
r.361); E2B 4 s per GiB e 1 s di ripresa (P3017 r.407-408); kubelet e `memory.high` (P3015 r.1032-1035); "We lack
benchmark results" (O1019 r.5); phoenixNAP 0,24 $/ora (P1025 r.339); fonti P1005, P1012, P1013, P1014, M2038, P1032
presenti e leggibili. Confermati.
**Rilievo della revisione CEO:** BASSO, i 17 secondi di E2B sono un calcolo (4 s per GiB × 4 + 1 s), non un dato della
fonte. Scritto nel memo.
**Esito strategico:** il candidato 1 si rafforza (nessuno ha misurato il buco tra 1,25-1,59 volte del gratuito e le 2
volte di VMware, e la prova costa circa 40-185 $); Fenvix si indebolisce (Google e Blaxel coprono la stessa nicchia
nelle loro piattaforme); nuovo candidato piccolo: recupero delle somme pagate in più ai fornitori. Sezioni 1-10 come
nei report precedenti; sezione 11 saltata.

### Revisione dell'aggiornamento del giro 11

- **Giro 1** (revisore esterno nuovo, 42 controlli, calcoli P1-P3 rilanciati): 0 critici, 0 alti, 1 medio, 4 bassi;
  verdetto PULITO. MEDIO: Google ACE non è ancora in anteprima, è annunciata "in the coming months" [G3018 r.240].
  Corretto nel memo, nel registro e in P3. BASSI: fonte phoenixNAP per le ore intere (P1026); conteggi delle pagine
  lette in parte di P2; intervallo dei dazi in P2; righe di P3015 nel report gstack. Corretti.
- **Giro 2** (revisore esterno nuovo, 28 controlli, rilettura delle correzioni): 0 critici, 0 alti, 1 medio, 3 bassi;
  verdetto PULITO. MEDIO: i 30 secondi di Fly sono l'attesa prima della pausa, la ripresa è 100-500 ms. Corretto.
  BASSI: "anteprima pubblica" senza base (tolto "pubblica"); verdetto dei dazi allineato tra P2, registro e memo; stato
  in cima alla scheda P2 aggiornato (P1 e P3 non avevano la riga). Corretti.
- **Giro 3** (revisore esterno nuovo, 19 controlli, rilettura delle correzioni del giro 2): 0 critici, 0 alti, 0 medi,
  4 bassi; verdetto PULITO. Bassi corretti: "Fly Sprites" invece di "Fly"; il kubelet riporta `memory.high` a "max"
  quando riconcilia (riavvio o ridimensionamento), non "a ogni cambio"; titolo del verdetto dei dazi in P2 allineato,
  e con esso la frase della revisione del giro 2 che lo dava già per allineato (quarto basso).
- **Giro 4** (revisore esterno nuovo, 11 controlli, rilettura delle correzioni del giro 3): 0 critici, 0 alti, 0 medi,
  2 bassi; verdetto PULITO. Bassi: il conteggio del giro 3 (spiegato qui sopra); la frase su `memory.high` vale nel
  caso con la funzione di riserva della memoria spenta [P3015 r.1020-1035], lasciata così con il motivo: con la
  funzione accesa il kubelet scrive il suo valore, quindi il rischio per un demone che scrive nei cgroup resta.

**Esito dell'aggiornamento del giro 11:** 4 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/1/4; 2) 0/0/1/3;
3) 0/0/0/4; 4) 0/0/0/2. Tutti i giri puliti.

## GSTACK REVIEW REPORT, aggiornamento del giro 12 (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sull'aggiornamento (HOLD SCOPE, deciso da Claude, da rivedere). **0A Premessa:** dire
cosa vendere e a che prezzo per il candidato 1, e verificare due candidati piccoli (recupero fatture, perdite F-gas).
**Controllo a campione:** "not profitable" e 205.475 $ (Q1003 r.36, 53); "secondo anno successivo" (Q1014 r.391, 434);
"Vendor expenses potentially exceeding compensation" (Q1012 r.64); "comes with MEXT" (Q3015 r.43); "25% of what we save
you" (Q3042 r.318); "obsolete" (Q3053 r.79); 17.440 supermercati e 946 ipermercati (Q2008 r.93); Climalife con
PolarBox/PolarVisor (Q2022 r.236). Confermati. Calcoli Q1, Q2 e Q3 rilanciati: uscite identiche ai file `.out`.
**Rilievi della revisione CEO:** BASSO, "not profitable" era attribuito a Q1012 invece che a Q1003; BASSO, la pagina
VirMach è Q3057, non Q3053 (che dice "obsolete"). Corretti.
**Esito strategico:** il candidato 1 ha ora una forma vendibile (pilot di misura a prezzo fisso, poi 25% del valore
contato sui GB liberati e sul listino pubblico del provider); il prezzo resta una decisione di Mirko. Il recupero fatture
scende a "debole come servizio a percentuale"; le perdite F-gas restano "con condizioni". L'ordine dei candidati non
cambia. Sezioni 1-10 come nei report precedenti; sezione 11 saltata (nessuna interfaccia).

### Revisione dell'aggiornamento del giro 12

- **Giro 1** (revisore esterno nuovo, circa 62 controlli, calcoli Q1-Q3 rilanciati in Python e awk, 48 citazioni
  confrontate con le fonti): 0 critici, 0 alti, 2 medi, 5 bassi; verdetto PULITO. MEDI: "MTAT gratis" e "RVTools e Live
  Optics gratuiti" non sono scritti nelle fonti Q3011 e Q3013 (tolto "gratis"); "piani elastici solo di CPU" contraddetto
  da K2010 e K2015 (AWS e GCP fanno overcommit anche della memoria: scritto). BASSI: rapporto B/A delle perdite F-gas da
  3 a 11, non 2-5; sotto 50 t il controllo passa da 12 a 24 mesi, quindi non "solo" tra 50 e 500 t; minimo del recupero
  fatture 0,005 k€, non 0,02; "95-2.200" mescolava dollari ed euro; i numeri di P2 nella riga del recupero fatture ora
  sono segnati come superati. Tutti corretti nel memo, nel registro e nelle schede Q1-Q3; le correzioni vanno al giro 2.
- **Giro 2** (revisore esterno nuovo, circa 25 controlli, rilettura delle correzioni): 0 critici, 0 alti, 1 medio, 2
  bassi; verdetto PULITO. MEDIO: nella scheda Q3 restava "(VMware lo regala)". Tolto, e il titolo ora dice "esiste già,
  ma solo per vSphere". BASSI: in Q1 il minimo restituito al cliente è 0,02 k€, non 0,1; in Q3 la frase "piani elastici
  di CPU, memoria fissa" ora precisa che dietro AWS e GCP fanno overcommit anche della memoria. Corretti; vanno al giro 3.
- **Giro 3** (revisore esterno nuovo, circa 20 controlli, rilettura delle correzioni del giro 2): 0 critici, 0 alti, 0
  medi, 1 basso; verdetto PULITO. BASSO: in Q1 "al cliente restano 0,02-26 k€" erano importi lordi, prima della
  commissione del 22,5%. Scritto "vengono restituiti ... lordi" (righe 178 e 182). Va al giro 4.
- **Giro 4** (revisore esterno nuovo, 8 controlli, calcolo Q1 rilanciato in Python e awk): 0 critici, 0 alti, 1 medio,
  1 basso; verdetto PULITO. MEDIO: in Q1 r.182 l'intervallo "5-26 k€" non si ricostruiva dal calcolo; BASSO: "azienda
  media" ambiguo. Riscritto con le righe del calcolo: 7-26 k€ lordi al cliente mediano e 20-74 k€ al cliente medio
  (casi privati, x=0,5, Missouri 68%). Va al giro 5.
- **Giro 5** (revisore esterno nuovo, 8 controlli, calcolo rilanciato e rifatto a parte con awk): 0 critici, 0 alti, 0
  medi, 2 bassi; verdetto PULITO. BASSI lasciati com'è, con il motivo: il rimando "righe 12-20 e 28-36" contiene anche
  righe con x=0,3 e Texas, ma i valori citati ci sono e si trovano; il massimo 26-74 k€ poggia sul tasso del venditore
  (Xelix 0,375%), cosa che la scheda dice già due righe prima ("i numeri dello 0,1-0,5% vengono dai venditori").

**Esito dell'aggiornamento del giro 12:** 5 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/2/5; 2) 0/0/1/2;
3) 0/0/0/1; 4) 0/0/1/1; 5) 0/0/0/2. Tutti i giri puliti; l'ultimo senza correzioni da rileggere.

## GSTACK REVIEW REPORT, aggiornamento del giro 13 (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sull'aggiornamento (HOLD SCOPE, deciso da Claude, da rivedere). **0A Premessa:** dire
cosa vendere per il candidato 2, chi sono i primi clienti del candidato 1, cercare scarsità nuove sfuggite. **Controllo
a campione:** art. 69(3) e art. 71(2) del CRA (I5001 r.1313-1325); colocation USA libera all'1,2% (R3017 r.130); "less
than 60% of their leased capacity" (R3037 r.157); "overtaken the supply of AI accelerators" (R3045 r.98); DPS
"currently in Developer Preview" (R3008 r.86); 460.904 e 100.128 GPU (R3024 r.56, 63); Hammerhead 10 M$ (R3013 r.5);
Infomaniak "61%" (R2015 r.42); netcup "over 100 employees ... 300,000 customers" (R2075 r.320); CloudFest "Nobody had a
clean answer" (R2062, citata nella scheda R2 r.122). Confermati. Calcoli R1, R2 e R3 rilanciati: uscite Python
identiche ai file `.out`.
**Rilievi della revisione CEO:** BASSO, la citazione CloudFest era attribuita a "[R2]" invece che a R2062; BASSO, per
Digi la fonte R1020 è bloccata, le fonti lette sono R1017-R1019 e R1022. Corretti.
**Esito strategico:** il candidato 1 ha ora una lista di primi clienti con segnali pubblici e un canale (elenco NOC di
Virtualizor, WHMCS, vetrina Proxmox); il candidato 2 ha un prezzo, ma piccolo per ramo (3,6-13,5 k€ l'anno) e grande
solo con più clienti sullo stesso ramo; nuovo candidato "più GPU negli stessi kW", con lo stesso motore del candidato 1.
L'ordine dei candidati non cambia. Sezioni 1-10 come nei report precedenti; sezione 11 saltata (nessuna interfaccia).

### Revisione dell'aggiornamento del giro 13

- **Giro 1** (revisore esterno nuovo, circa 70 controlli, calcoli R1-R3 rilanciati in Python e awk, 45 citazioni
  confrontate con le fonti): 0 critici, 0 alti, 2 medi, 1 basso; verdetto PULITO. MEDI: nella sezione 7 il totale delle
  pagine lette era rimasto 1.870 (ora circa 2.010); "423 provider con almeno 10 licenze" non è nella fonte R2081, che
  dice "roughly 10+" e ha una fascia fino a 10 (corretto nel memo e in R2). BASSO: il calo del 25% di UpCloud vale per i
  piani Starter, non per tutto il listino (corretto). In più, senza voto: "26-306 k$" ora dice che è il modo 1 del
  calcolo. Le correzioni vanno al giro 2.
- **Giro 2** (revisore esterno nuovo, 12 controlli, rilettura delle correzioni): 0 critici, 0 alti, 0 medi, 1 basso;
  verdetto PULITO. BASSO: le 142 pagine del giro 13 non comprendono le riletture, a differenza dei giri prima. Scritto in
  cima al memo: "più 11 riletture non contate" (5 di R1, 3 di R2, 3 di R3). Va al giro 3.
- **Giro 3** (revisore esterno nuovo, 9 controlli, rilettura della correzione del giro 2): 0 rilievi; verdetto PULITO.

**Esito dell'aggiornamento del giro 13:** 3 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/2/1; 2) 0/0/0/1;
3) 0/0/0/0. Tutti i giri puliti.

## GSTACK REVIEW REPORT, sezione 1 consolidata (plan-ceo-review, HOLD SCOPE)

Skill: gstack `plan-ceo-review` sulla sezione 1 riscritta dopo i giri 1-13 (HOLD SCOPE, deciso da Claude, da rivedere).
**0A Premessa:** Mirco deve poter leggere solo la sezione 1 e sapere ordine, perché, rischio, cosa vendere, prova che
decide e cosa deve decidere lui. **Controllo:** ogni numero della sezione 1 confrontato con le sezioni 2-5 (61% e
Infomaniak, 1,25-1,59 contro 2 volte, 431-5.825 €, 172-2.330 €, 87 provider, 35.700-134.000 host, 40-185 $, date CRA,
3.600-10.800 €, 3,6-13,5 k€, 132 k€ con 20 clienti, 5-30 secondi). Nessun numero nuovo: la sezione 1 riassume.
**Esito strategico:** ordine invariato (memoria a livelli, CRA, Fenvix); nuovo da seguire "più GPU negli stessi kW";
tre decisioni per Mirco scritte in fondo alla sezione. Sezioni 1-10 come nei report precedenti; sezione 11 saltata.

### Revisione della sezione 1 consolidata

- **Giro 1** (revisore esterno nuovo, circa 32 controlli contro le sezioni 2-6 e alcune fonti): 0 critici, 0 alti, 2
  medi, 2 bassi; verdetto PULITO. MEDI: "nessuno ha misurato quanto rende su KVM" contraddiceva la misura Amazon su VM
  KVM [P1014]: ora dice "le VM in più su KVM con swap NVMe"; "Gli altri" lasciava fuori tre candidati che reggono con
  condizioni (patch per le banche, modelli piccoli, kW interrompibili) e tre deboli: ora la lista è completa. BASSI: il
  recupero fatture era detto solo "debole" (ora come nel corpo); per il CRA mancava la prova 2 (aggiunta anche alle
  decisioni). In più, senza voto: per Fenvix aggiunta la ripresa sotto circa 100 ms. Le correzioni vanno al giro 2.
- **Giro 2** (revisore esterno nuovo, circa 35 controlli): 0 critici, 0 alti, 1 medio, 0 bassi; verdetto PULITO. MEDIO:
  la lista dei deboli non riportava la riga "guardati al giro 13" (CPU, SSD/NAND, dischi, acqua, tecnici, IPv4), quindi
  "la lista è completa" del giro 1 non era vero. Aggiunta. Senza voto: nella sezione 1 il nome è ora scritto sempre
  "Mirco". Va al giro 3.
- **Giro 3** (revisore esterno nuovo, circa 45 controlli): 0 critici, 0 alti, 0 medi, 1 basso; verdetto PULITO. BASSO:
  per la prova 6 mancava il costo ("gratis"). Aggiunto nei due punti. Va al giro 4.
- **Giro 4** (revisore esterno nuovo, 8 controlli): 0 rilievi; verdetto PULITO.

**Esito della sezione 1 consolidata:** 4 giri. Rilievi per giro (critici/alti/medi/bassi): 1) 0/0/2/2; 2) 0/0/1/0;
3) 0/0/0/1; 4) 0/0/0/0. Tutti i giri puliti.
