# S2 - Pool di memoria tra server (solo software): è fattibile e costa meno dell'NVMe locale?

Pagine lette per intero (19): S2001-infiniswap, S2002-hydra, S2003-leap, S2004-disagg-survey, S2005-fluidmem,
S2006-carbink, S2007-canvas, S2008-memtrade, S2009-sysdisagg-survey, S2010-lwn-uffdio-move, S2012-pve-rocev2,
S2013-pve-ceph-rdma, S2014-np-rdma, S2015-uffd-userspace, S2016-qemu-postcopy, S2017-rdma-first-objstore,
S2019-pve-hetzner, S2020-roce-wiki, S2021-pve-cx3-roce. Per le bibliografie ho letto solo l'inizio.
Pagine scaricate in tutto: 21. Bloccate (2): S2011-aesgcm-lore (lore.kernel.org mostra solo il controllo anti-bot
"Anubis"), S2018-fastswap (dl.acm.org, HTTP 403).
File delle fonti: `docs/ricerca-idee/fonti/S2*.txt`. Calcolo: `calcoli/S2_costo_gb_mese.py`, rifatto in modo indipendente
in `calcoli/S2_costo_gb_mese.awk` (si lancia con `awk -f S2_costo_gb_mese.awk < /dev/null`).
Legenda: [fonte: ID] = dato letto; "venditore" = numero dato da chi vende; [deduzione] = ragionamento mio;
gli ID senza "S2" (K2062, J1035, M1042...) vengono dal memo `memo-14-12-riferimento.md` e da giri precedenti:
in questo giro non li ho riletti.

## 1. Risposta breve

- **Più economico dell'NVMe? No.** L'NVMe locale in mirror costa circa 0,02-0,035 € per GB al mese. La RAM di un
  altro server, anche se è già pagata, nel caso migliore costa uguale: rete TCP gratis e copia di sicurezza su NVMe.
  Con RDMA costa da 2,5 a 17 volte l'NVMe [calcolo S2]. Costa invece da 9 a 15 volte meno della DRAM nuova, ma solo se
  quella RAM è davvero ferma (non vendibile) e se ogni macchina presta circa 256 GB [calcolo S2].
- **Più veloce dell'NVMe? Solo con RDMA e un percorso software rifatto.** In quel caso servono 10-13,5 µs per pagina
  contro 43-63 µs dello swap Linux su NVMe, cioè 3-5 volte più veloce, e la coda p99 è di circa 12 µs
  [S2015, S2002]. Sulla rete TCP normale non ho trovato nessuna misura che lo dia più veloce dell'NVMe. L'unica misura
  diretta (Memtrade, swap cifrato su TCP) lo dà **peggio** dell'SSD: in media da 0,95 a 2,1 volte e in p99 da 1,1 a
  3,9 volte [S2008].
- **Verdetto: fattibile con condizioni**, come livello "veloce" sopra l'NVMe e non come sostituto più economico.
  Per la domanda così com'è posta (più economico dell'NVMe, su rete normale) la risposta è no (sezione 6).

## 2. Tabella delle latenze (pagina da 4 KiB)

| Dove sta la pagina | Latenza (media o mediana) | Coda / note | Fonte |
|---|---|---|---|
| DRAM locale | 80-140 ns | - | [S2004] |
| CXL (per confronto, è hardware) | 170-400 ns | - | [S2004] |
| SSD NVMe, solo lettura del dispositivo | 20-25 µs (range 10-40 µs) | - | [S2003] 20 µs, [S2015] 25 µs, [S2004] |
| NVMe tramite swap Linux (page fault completo) | 43,2-63,2 µs (da 1 a 128 thread) | 42% del tempo è nello stack del kernel | [S2015] |
| NVMe, page fault "major" con swap | circa 57-60 µs | - | [S2014] |
| NVMe con driver in user-space (SPDK) | simile a Infiniswap, -30% rispetto allo swap Linux | serve un kernel modificato | [S2015] |
| RAM remota, sola lettura RDMA | 4-5 µs (rete per memoria 2-4 µs) | - | [S2002] 4 µs, [S2003] 4,3 µs, [S2015] 5 µs, [S2004] |
| RAM remota RDMA passando dal blocco del kernel (Infiniswap) | circa 25 µs senza carico, oltre 40 µs con carico | l'80% è software | [S2015], [S2003] 38,3 µs |
| RAM remota RDMA, percorso rifatto (Leap / Hydra / Lightswap) | una cifra di µs; Lightswap 10-13,5 µs | Hydra: mediane e p99 circa 4-12 µs; Leap: coda 22 volte migliore | [S2002], [S2003], [S2015] |
| RAM remota per VM KVM via userfaultfd (FluidMem, rete kernel-bypass) | 34,9-75,5 µs (sequenziale), 48,3-86,2 µs (casuale) | userfaultfd da solo: 6 µs con 1 thread, 39 µs con 64, 607 µs con 128 | [S2005], [S2015] |
| RAM remota su TCP | fino a +10 µs rispetto a RDMA | Memtrade (swap sicuro su TCP 10 Gb): da 0,95 a 2,1 volte peggio dell'SSD in media, da 1,1 a 3,9 in p99 | [S2009], [S2008] |
| Solo il tempo "sul filo" per 4 KiB | 32,8 µs a 1 Gbit, 3,28 µs a 10 Gbit, 1,31 µs a 25 Gbit | senza protocollo | [calcolo S2] |
| NVMe-oF (TCP o RDMA) | latenza in µs **non trovata** | a 4 KiB RDMA dà molte più IOPS di TCP; DFS su TCP 0,4-0,6 M IOPS | [S2017] |
| Più VM sullo stesso swap remoto | 99% delle richieste entro 40 µs | 36,9% dei prefetch oltre 512 µs (fino a 52 ms); fino a 6 volte più lento | [S2007] |

Banda per confronto:
- Un SSD NVMe legge circa 5-5,6 GiB/s a blocchi da 1 MiB. A 4 KiB fa da circa 80 mila IOPS (1 job) a 600 mila
  (16 job) [S2017].
- Una rete a 10 Gbit porta al massimo 1,25 GB/s, cioè 305 mila pagine al secondo; a 25 Gbit 3,125 GB/s
  [calcolo S2].
- Lo swap Linux arriva a circa 4 GB/s [P1012, memo].
- Il traffico medio misurato è basso: circa 380 Mbit/s per macchina con Infiniswap [S2001], 291 Mbit/s con Hydra
  [S2002].

Cosa dice la tabella [deduzione]:
- Gran parte del guadagno viene dal **percorso software**, non dal mezzo. Con lo stesso percorso rifatto, l'NVMe
  locale arriva vicino a Infiniswap [S2015].
- La rete aiuta davvero solo con RDMA e senza il blocco del kernel.

## 3. Rischi tecnici (prima da avvocato del diavolo)

**3.1 Il server che presta si spegne o si riavvia.**
- **Senza ridondanza la pagina è persa.** QEMU lo dice per la migrazione postcopy, che è lo stesso caso (pagine
  della VM su due macchine): "a failure of either side causes the guest to be lost" [S2016]. Con lo swap, un errore in
  rilettura di solito termina il processo [S2015]. Per la VM questo vuol dire che QEMU muore [deduzione].
- **Con una copia su disco** (Infiniswap) la VM sopravvive ma rallenta molto: VoltDB perde in media il 34,5% del
  throughput e il 58,3% se cade la macchina più usata [S2001]. Hydra misura quasi il 90% di calo con la copia su SSD
  [S2002].
- **Con la codifica a cancellazione** (erasure coding) di Hydra (k=8, r=2) serve il 25% di RAM in più. Durante il
  guasto la latenza resta da 4,8 a 13,6 volte migliore che con la copia su SSD. Rigenerare 1 GB richiede 274 ms
  [S2002].
- **Con la replica** serve il doppio della RAM (2x). Carbink (Google) usa RS4.2, cioè 1,5x, e fino a 1,83x con la
  compattazione [S2006].
- **Quanti guasti insieme.** Un'interruzione di corrente spegne lo 0,5-1% delle macchine insieme. In un caso Google
  circa il 23% delle macchine è rimasto fermo per ore [S2002].
- **Riavvii programmati.** Sono più frequenti dei guasti [S2006]. Per il provider ogni aggiornamento del kernel
  dell'host che presta vuol dire prima svuotarlo [deduzione].

**3.2 Live migration, swap per cgroup, userfaultfd.**
- **userfaultfd non regge molti vCPU.** Con un solo thread che gestisce i fault la latenza sale da 6 µs (1 thread) a
  607 µs (128 thread) [S2015].
- **La strada per le VM esiste ma è stata fatta a mano.** FluidMem (KVM, userfaultfd e memoria hotplug) ha dovuto
  modificare OpenStack nova/libvirt e patchare il kernel per poter togliere le pagine [S2005]. Questo pezzo oggi è
  nel kernel come UFFDIO_MOVE (Linux 6.8), che però fallisce (EBUSY) su pagine bloccate o condivise da KSM [S2010].
- **Migrazione con pagine remote: nessuna patch trovata.** Non ho trovato una patch QEMU per migrare una VM che ha
  pagine su un terzo server. La migrazione postcopy usa già userfaultfd [S2016]. Due gestori userfaultfd sulla stessa
  memoria: non l'ho verificato. Red Hat sta sistemando la migrazione con pagine su disco [M3043, memo]. Una RFC di
  Meta del 2026 propone userfaultfd per togliere pagine verso memoria remota [M3017, M3018], e secondo Peter Xu la
  sua proposta simile era stata respinta [M3].
- **Lo swap condiviso tra più VM rallenta.** Canvas misura fino a 6 volte di rallentamento e fino al 70% del tempo
  perso sui lock. La soluzione (swap separato per cgroup) ha richiesto 17 mesi di lavoro sul kernel 5.5 e funziona
  solo con driver Mellanox [S2007].
- **RDMA vuole memoria bloccata.** RDMA richiede pagine bloccate in RAM, che non si possono swappare. Toglierlo senza
  schede speciali richiede una patch di 2.800 righe ai driver Mellanox [S2014]. Il paging "on demand" delle schede
  Mellanox aspetta timeout di 2-16 ms [S2014]. Registrare 1 slab di Infiniswap costa 54 ms [S2001].

**3.3 I provider medi hanno RDMA?**
- **Pagine ufficiali di Hetzner, OVH e netcup sulle schede di rete: non verificato** (non sono su host permessi).
- **Proxmox:** l'unico caso trovato è un utente su Hetzner con uplink pubblico da 1 Gbit e schede interne da
  10 Gbit, senza RDMA (2024) [S2019].
- **Ceph su RDMA:** OSD in crash su Proxmox 7.3, funzionante su 8.0. Un hosting (skysilk) dice "negligible"
  miglioramento, e l'autore non lo mette in produzione [S2013].
- **ConnectX-3:** RoCE non c'è più nei driver nuovi. opensm di Debian non supporta le funzioni virtuali. NFS su RDMA
  non è partito [S2021].
- **Una domanda su RoCEv2 in Proxmox è senza risposta** [S2012].
- **RoCE vuole una rete Ethernet "senza perdite"** (PFC), più complessa da configurare di InfiniBand, e PFC può
  bloccare tutta la rete (deadlock) [S2020].

[Deduzione] Nei provider medi RDMA non si può dare per scontato. Va chiesto cliente per cliente.

**3.4 Sicurezza (memoria di clienti diversi su un altro server).**
- **Cifratura e integrità costano.** Memtrade usa AES-128-CBC e SHA-256. L'integrità aggiunge +24,3% di latenza
  mediana e +22,9% in p99. La cifratura aggiunge un altro +19,8% / +14,7%. Il padding costa il 25,2% di memoria
  [S2008].
- **Con RDMA chi ha la chiave (rkey) legge e scrive la memoria remota senza controlli del software.** Le chiavi
  vanno quindi tenute per cliente [S2017]. La sicurezza è uno dei problemi aperti principali [S2004].
- **Il rischio qui è più stretto [deduzione].** Il server che presta è dello stesso provider, quindi il rischio è
  un host compromesso o un errore, non un estraneo.
- **Costo in CPU di AES per core: non verificato** (pagina bloccata, S2011).

**3.5 La RAM "libera" è davvero libera?**
- **Dati a favore.** Nei cluster studiati l'uso della memoria è del 40-60% [S2004], e Infiniswap lo porta dal 40,8%
  al 60% [S2001].
- **Dati contro.** Nel 2026 la RAM è scarsa: Hetzner limita i server nuovi [K2005] e la regola dei provider è "mai
  overcommit" [M3]. Se quella RAM si può vendere come VM, il suo costo vero è il prezzo di vendita: 1,87 € per
  GB-mese con EC, più della DRAM nuova [calcolo S2].

## 4. Calcolo (cosa si conta)

**Cosa vendiamo e a chi:** un software che sposta le pagine fredde delle VM KVM fuori dalla DRAM locale, per
provider di hosting medi e MSP (Proxmox, OpenStack, VPS) che comprano i server. Il calcolo **non** stima un mercato:
confronta solo il costo per GB al mese di 1 GB di pagine fredde in tre posti.

**Dati:**
- DRAM a 47 €/GB [K2062].
- NVMe a 22.600 $ per 30 TB, prezzo 2026 già 6,5 volte quello dell'anno prima [J1035], in mirror (x2).
- Cambio 1 € = 7,09/5,99 $ [K2005].
- Hetzner CX23 a 5,99 € al mese per 4 GB [K2005]. È un tetto: nel prezzo ci sono anche CPU e disco.
- RDMA come in Hydra: 970 $ per macchina in 3 anni (scheda 600 $, switch 318 $, gestione 52 $) [S2002]. Sono
  prezzi del 2022: quelli del 2026 non li ho verificati.

**Non conta:** CPU per cifrare, lavoro, energia, licenza nostra.

| € per GB al mese | ammortamento 36 mesi | ammortamento 60 mesi |
|---|---|---|
| (a) DRAM in più | 1,31 | 0,78 |
| (b) NVMe locale (mirror) | 0,035 | 0,021 |
| (c1) RAM ferma, TCP, EC 1,25x | 0 (solo altra RAM ferma) | 0 |
| (c1) RAM ferma, TCP, copia di sicurezza su NVMe | 0,035 | 0,021 |
| (c1) RAM ferma, RDMA, EC, 64 / 128 / 256 GB per macchina | 0,36 / 0,18 / 0,089 | uguale (RDMA su 3 anni) |
| (c2) RAM vendibile, EC 1,25x / replica 2x | 1,87 / 3,00 | 1,87 / 3,00 |

Controlli fatti con i due programmi:
- I due metodi danno gli stessi numeri. Il primo parte dal costo per GB, il secondo dal costo annuo per host
  diviso per i GB.
- RDMA costa come l'NVMe solo se ogni macchina presta circa 644 GB (NVMe ammortizzato in 3 anni) o 1.073 GB
  (in 5 anni).
- A 256 GB per macchina RDMA pareggia l'NVMe solo se il prezzo dell'NVMe sale ancora di 2,5-4,2 volte.
- A 256 GB per macchina RDMA costa da 8,8 a 14,7 volte meno della DRAM nuova.

## 5. Il difensore

- **Velocità con RDMA.** Con RDMA e un percorso rifatto la RAM remota è 3-5 volte più veloce dello swap su NVMe
  (10-13,5 contro 43-63 µs) [S2015]. Hydra mantiene mediane e p99 di poche µs anche durante i guasti, con solo il
  25% di RAM in più [S2002]. Per VM sensibili alla latenza questo è un livello che l'NVMe non dà.
- **RAM ferma con RDMA già presente.** Dove la RAM è ferma perché la CPU è finita (in Azure la CPU è il limite nel
  69% dei casi [M1042]) e RDMA c'è già, la RAM remota costa circa 9-15 volte meno della DRAM nuova [calcolo S2].
- **Basso impatto su chi presta.** Infiniswap non usa CPU sul server che presta e non cambia la sua p99 (319 contro
  318 µs) [S2001]. Chi presta resta a meno del 2,1% di impatto [S2008].
- **I pezzi del kernel stanno arrivando.** UFFDIO_MOVE è nel kernel 6.8 [S2010]. QEMU ha postcopy con recupero
  dopo un guasto di rete [S2016]. Non si parte da zero.
- **I numeri non bocciano l'idea di fondo.** Non chiudono la memoria a livelli: dicono che il posto economico è
  l'NVMe e quello veloce è la RAM remota con RDMA. Le due cose stanno insieme.

## 6. Verdetto

**Fattibile con condizioni**, come livello veloce sopra l'NVMe, non come sostituto più economico.

Perché:
- **Il costo.** La RAM remota non può costare meno dell'NVMe (0,02-0,035 €/GB-mese); nel caso migliore costa
  uguale [calcolo S2].
- **La velocità senza RDMA.** Sulla rete normale (TCP) non ci sono prove che sia più veloce dell'NVMe, e c'è una
  misura che la dà più lenta [S2008].

Condizioni, tutte da verificare cliente per cliente:
1. Il cliente ha già schede RDMA (ConnectX-4 o più nuove) e una rete configurata senza perdite.
2. La RAM che presta è davvero invendibile (host pieni di CPU).
3. Ridondanza con codifica a cancellazione (circa +25% di RAM) e svuotamento prima dei riavvii.
4. Accettiamo di scrivere un modulo kernel o un percorso fuori dal kernel. Sono mesi di lavoro: Canvas ha richiesto
   17 mesi [S2007].
5. Il cliente vuole latenza bassa, non solo GB in più.

Per noi (Claude da solo, niente hardware, niente esperti pagati) la condizione 4 è pesante e le condizioni 1-2 non si
possono verificare senza un cliente.

Questo **non** è un "kill" dell'idea della memoria a livelli. Riguarda solo la versione "pool in rete più economico
dell'NVMe".

## 7. Cosa non ho potuto verificare

- Pagine ufficiali di Hetzner, OVH e netcup sulle schede di rete e su RDMA: non sono su host permessi, quindi
  **non verificato** se i provider medi hanno RDMA. Ho solo un caso di un utente su Hetzner con 10 Gbit interni
  senza RDMA [S2019].
- Fastswap (EuroSys 2020): pagina bloccata (403). I suoi numeri li conosco solo citati da altri.
- Costo in CPU di AES-GCM per core: pagina bloccata (S2011), non verificato.
- Latenza in µs di NVMe-oF su TCP per 4 KiB: non trovata, ho solo le IOPS [S2017].
- Prezzo 2026 di schede RDMA e switch: uso i prezzi Hydra del 2022.
- Prezzo NVMe e DRAM: presi dal memo (J1035, K2062), non riletti in questo giro.
- Se due gestori userfaultfd (migrazione postcopy più il nostro) possono stare sulla stessa memoria di una VM: non
  verificato.
- p99 dello swap Linux su NVMe nello stesso test della RAM remota: non trovata. Le p99 che ho sono di sistemi
  diversi, quindi i confronti di coda sono indicativi.
- Quanta RAM è davvero ferma negli host dei provider medi: nessuna misura pubblica trovata.
- Nessuna misura fatta da me: tutti i numeri di latenza sono da articoli, su hardware e kernel diversi.
