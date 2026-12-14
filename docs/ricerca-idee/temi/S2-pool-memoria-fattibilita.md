# S2 - Pool di memoria tra server (solo software): è fattibile e costa meno dell'NVMe locale?

Versione 5 (14/12/2026), dopo le revisioni esterne `revisione-S-giro1.md` ... `revisione-S-giro4.md`. Le risposte
ai rilievi, una per una, sono in `risposta-revisione-S-giro1.md` ... `risposta-revisione-S-giro4.md`.

Pagine lette per intero (19): S2001-infiniswap, S2002-hydra, S2003-leap, S2004-disagg-survey, S2005-fluidmem,
S2006-carbink, S2007-canvas, S2008-memtrade, S2009-sysdisagg-survey, S2010-lwn-uffdio-move, S2012-pve-rocev2,
S2013-pve-ceph-rdma, S2014-np-rdma, S2015-uffd-userspace, S2016-qemu-postcopy, S2017-rdma-first-objstore,
S2019-pve-hetzner, S2020-roce-wiki, S2021-pve-cx3-roce. Per le bibliografie ho letto solo l'inizio.
**Aggiunte nel giro 2 (lette):** S4017 (AIFM, OSDI 2020, la fonte primaria del "+10 µs su TCP"), S4018 (listino
Hetzner dei componenti in più, 1/12/2026), R1005 (Swap Tiers, patch v5), R1006 (LWN, swap_ops), S1020 (MemExchange).
**Aggiunte nel giro 3 (lette):** R3007 (Micron 7450, dal revisore), S5002 (latenza dello stack TCP di Linux, SIGCOMM
2026), S5003 (Optane P5810X), S5004 (Kioxia CM6/CD6), S5005 (prova StorageReview di NVMe Gen5, 2026), S5007 (ublk).
Calcolo nuovo: `calcoli/S3_pareggio_D.py` e `.awk` (pareggio con la D dell'NVMe del cliente come parametro).
**Aggiunte nel giro 4 (lette):** R8001 (FluidMem, versione ICDCS 2020, dal revisore: trasporto e misure dentro la VM),
S6001 (StarWind, NVMe-oF su TCP e RDMA, 4 KiB a coda 1; prova di un venditore). Calcolo nuovo:
`calcoli/S3_fluidmem_vm.py` e `.awk` (dalle medie in VM di R8001 al page fault remoto e a X, due modi).
**Giro 5:** corretti X in VM (55-59 µs, ritardo visibile e non tempo di rete), Graph500 e la frase sui SSD da
20-30 µs (rilievi G4-M1, G4-M2, G4-B6); `S3_fluidmem_vm.awk` con generatore esatto (G4-B1).
Bloccate (2): S2011-aesgcm-lore (lore.kernel.org mostra solo il controllo anti-bot "Anubis"), S2018-fastswap
(dl.acm.org, HTTP 403).
Calcoli: `calcoli/S2_costo_gb_mese.py` (metodo 1, prezzi di acquisto); `calcoli/S2_costo_gb_mese_hetzner.awk`
(metodo 2 **indipendente**: altra fonte di prezzo, affitto mensile Hetzner 2026, conto per host);
`calcoli/S2_costo_gb_mese.awk` è solo un **controllo aritmetico** del metodo 1 (stesse costanti). Uscite nei file `.out`.
Si lanciano con `python3 -I ...py` e `awk -f ...awk < /dev/null`.
Legenda: [fonte: ID] = dato letto; "venditore" = numero dato da chi vende; [deduzione] = ragionamento mio;
gli ID senza "S2" (K2062, J1035, M1042...) vengono dal memo `memo-14-12-riferimento.md` e da giri precedenti:
in questo giro non li ho riletti.

## 1. Risposta breve

- **Più economico dell'NVMe? Costa tra 0 e il costo dell'NVMe: la differenza non conta.** L'NVMe locale in mirror
  costa 0,02-0,035 € per GB al mese (prezzi di acquisto) o 0,057-0,080 (affitto Hetzner 2026) [calcolo S2, due modi].
  La RAM ferma di un altro server, già pagata, costa **0** se la rete c'è già (TCP, o RDMA già installato) e la
  ridondanza usa altra RAM ferma; costa come l'NVMe se tengo una copia su NVMe. Quindi può costare meno dell'NVMe, ma
  il risparmio è al massimo 0,035-0,08 €/GB-mese, poco rispetto alla DRAM nuova (0,78-1,86 €/GB-mese). **Il pool non
  si giustifica col risparmio sul disco.** Se la rete veloce va comprata apposta, costa più dell'NVMe finché ogni
  macchina presta meno di circa 350-1.073 GB [calcolo S2, due modi].
- **Più veloce dell'NVMe? Solo se la rete per una pagina da 4 KiB sta sotto la lettura dell'NVMe del cliente (D),
  che va da ~5 µs (SSD tipo Optane, fuori produzione) a 60-120 µs (NVMe NAND da datacenter comuni)** [riga comune].
  Con RDMA (4-5 µs) sì in tutti i casi. Con TCP in user space (10,9 µs [S4017], senza page fault, non su VM): sì con
  NVMe comuni, no con SSD sotto ~11 µs. Con TCP del kernel: senza contesa 12,9-19 µs per 64 B [S5002] e 34 µs in
  tutto per 4 KiB su NVMe-oF/TCP [S6001], quindi sì con NVMe comuni; con SSD da 20-30 µs sì solo per i 64 B senza
  contesa (limite alto), mentre a 4 KiB sta al limite o sopra (giro 5, rilievo G4-B6); sotto carico fino a
  centinaia di µs. **Una sola misura del TCP del kernel dentro una VM KVM** (FluidMem con Memcached su
  IP-su-InfiniBand, 2020): X ≈ 55-59 µs (ritardo visibile, non tempo di rete; G4-M1), e nello stesso banco ha
  battuto lo swap su SSD locale (84-88 contro
  139-142 µs per page fault remoto) e perso contro RDMA [R8001; calcolo `S3_fluidmem_vm`]. FluidMem con RAMCloud
  (35-86 µs) gira invece su InfiniBand nativo e fuori dalla VM: non è una prova "senza RDMA" (giro 4, rilievo G3-A1).
  Fonti poche e vecchie: **dipende da tre misure** (D, X, page fault completo).
  L'unica misura di swap trasparente su TCP (Memtrade) è su Xen, cifrata, contro un SSD SATA: 0,95-2,1 volte la
  latenza media [S2008].
- **Verdetto: fattibile con condizioni**, come livello "veloce" sopra l'NVMe e non come sostituto più economico.
  La convenienza sul costo è trascurabile in tutti e due i sensi; la velocità su TCP **dipende da tre misure**
  (D, X, page fault completo; nel giro 3 qui era rimasto "una misura", rilievo G3-B1).

### Riga comune S2/S3 sulla latenza (uguale nelle due schede; versione 5, dopo `revisione-S-giro4.md`)

Il confronto ha **due lati**, e vanno misurati tutti e due presso il cliente.

**Lato NVMe: D = lettura del dispositivo del cliente** (coda 1; 4 KiB salvo dove detto; mediana o media):
- 5-6 µs: SSD a bassa latenza tipo Optane: "about 6µs" nel banco di AIFM [S4017 r.219-221]; Intel P5810X "five µs"
  [S5003 r.576]. Optane è fuori produzione ("the deceased Optane division", "could be its last" [S5003 r.571-574]).
- 20-30 µs: "state-of-art NVMe" con driver SPDK, 25 µs [S2015 r.602-603, r.699]; 20 µs [S2003 r.86-87]; Kioxia
  CD9P-R (Gen5, 2026) circa 30 µs [S5005 r.228]. Tabella riassuntiva 10-40 µs [S2004 r.145].
- 60-90 µs: NVMe NAND da datacenter comuni: "most competing drives ... in the 60-90 µs range" a coda 1, 4K [S5005
  r.228]; Micron 7450 80 µs, mediana, 4 KB, coda 1 [R3007 r.169, r.222]; Kioxia CM6/CD6 90 µs a coda 1, **blocco e
  tipo di media non indicati** [S5004 r.49, r.70].
- 110-120 µs: generazione PCIe 3 (Kioxia CM5/CD5), blocco non indicato [S5004 r.49, r.70].
- Sopra D c'è il software dello swap del kernel: 18,2 µs (43,2 − 25) [S2015 r.642-643, r.699] oppure circa 9 µs
  ("Linux takes over 15µs" con un dispositivo da 6 µs) [S4017 r.219-222].
  Avvertenza (giro 4, rilievo G3-B5): i 25 µs di S2015 sono letti con driver SPDK in user space, mentre le D di R3007
  e S5005 sono misurate con FIO, di solito attraverso il driver del kernel (motore di FIO non verificato): una parte
  del software di I/O può stare già in D ed essere contata due volte. Direzione: a favore del pool, pochi µs. La
  variante S_n = 9 µs copre in parte questo caso.
- Quale NVMe usano i provider medi: **non verificato**.

**Lato rete: X = tempo per portare 4 KiB dalla RAM di un altro server** (in più del software; per la misura in VM
qui sotto X è invece il ritardo che resta visibile, vedi lì):
- RDMA: 4-5 µs [S2002, S2003 4,3 µs, S2015 5 µs].
- TCP **in user space** (DPDK, 25 GbE): 10,9 µs al p90 per 4 KiB, contro 6,9 µs di RDMA nello stesso test [S4017
  r.579, r.610, r.877-887]. Attenzione: è un oggetto letto da una libreria, **senza page fault**. È la fonte
  primaria del "+10 µs" di S2009 r.367-368.
- TCP **del kernel**, ping-pong di 64 B, 1 thread da solo, 400 Gbit/s, kernel 5.10: media 12,9 µs, p99,9 19 µs
  (11 e 14 µs con busy polling) [S5002 r.125-131, r.205-207, r.324-326]. Con 48 thread su un core il p99,9 sale a
  1.139 µs [S5002 r.326, r.343]. Messaggi da 64 B, non 4 KiB; non su KVM.
- TCP del kernel, **blocco da 4 KiB** (nuovo, giro 4): NVMe-oF su TCP, initiator del kernel Linux 5.4, target SPDK,
  100 GbE ConnectX-5, lettura casuale 4K a coda 1 da un Optane P5800X remoto: **34 µs in tutto** (disco remoto
  compreso), contro 18 µs con NVMe-oF su RDMA nello stesso test, cioè 16 µs in più [S6001 r.277-325, r.533, r.599].
  Host, non VM; prova pubblicata da un venditore (StarWind). Il "locale 15 µs" della stessa pagina è a 6 job × coda 4
  [S6001 r.336-346], non a coda 1: non lo uso.
- TCP del kernel **dentro una VM KVM** (giro 4, corretto nel giro 5, rilievo G4-M1; unica misura in VM che ho):
  FluidMem con Memcached su IP-su-InfiniBand a 40 Gb/s [R8001 r.321-327]. Confrontato con FluidMem su DRAM locale
  nello stesso banco, e tolta la quota di accessi serviti dalla DRAM locale, che la fonte dà "slightly over 25%"
  [R8001 r.402, r.452-454]: **X ≈ 55-59 µs** (quota locale 25-30%) [calcolo `S3_fluidmem_vm.py` e `.awk`, due modi,
  scarto 0,2 µs]. Nel giro 4 scrivevo "41-55": il 41 vale solo con quota locale 0, che la fonte esclude.
  **Questo X non è il tempo di rete:** è il ritardo che resta visibile nel percorso FluidMem, che sovrappone
  letture e scritture asincrone ("asynchronous optimizations effectively hide network latency" [R8001 r.445-448]).
  Prova: la stessa sottrazione dà 0,0 µs per RAMCloud su InfiniBand, mentre la lettura sincrona da RAMCloud,
  misurata a parte, è 15,6 µs di media [R8001 Tabella I, r.438-449]. Con lo swap del kernel, senza quelle
  sovrapposizioni, il ritardo può essere più alto (non verificato). Limiti: schede InfiniBand e non Ethernet, CPU
  del 2013-2016, kernel 4.10/4.20, X comprende anche il server memcached.
- Misura **diretta** del solo TCP del kernel per 4 KiB (senza disco e senza FluidMem): **non trovata** (giro 5, due
  ricerche). La più vicina resta la differenza NVMe-oF/TCP meno NVMe-oF/RDMA nello stesso test, +16 µs [S6001].
- TCP del kernel, GET memcached remoto: 73 contro 22 µs, ma con "an additional full Memcached hop" [S1020
  r.500-511]: è un punto, **non un minimo** del TCP del kernel.
- TCP su 10 GbE con Xeon del 2013: RTT 155 µs [S3016 r.505-508]; "hundreds of microseconds" [S3016 r.33-34; S1005
  r.248]; ~500 µs come ordine di grandezza [S3016 r.77]; "millisecond-scale" (Kove, venditore) [S4005 r.95].

**Percorsi completi misurati (page fault servito dalla RAM remota)** (riscritto nel giro 4, rilievo G3-A1):
- **FluidMem con RAMCloud: 34,9-48,3 µs nel caso migliore, fino a 86,2 µs** [S3015 r.528-538]. **Non è una prova
  "senza RDMA" e non è dentro una VM.** RAMCloud usa "network transports with kernel bypass, e.g. Infiniband and DPDK"
  [S3015 r.416-418]; nella versione pubblicata (stessi autori, stesso sistema) "For tests involving RAMCloud ... we
  used the native Infiniband transport" su FDR InfiniBand 56 Gb/s [R8001 r.321-327]. S3015 da sola non dice il
  trasporto della sua tabella: che sia InfiniBand è una deduzione forte (stessi nodi da 64 GB [S3015 r.747;
  R8001 r.319-322]). E la tabella è misurata da un programma di prova sull'host, "without the involvement of the
  virtualization layer" [S3015 r.555-560] (nel giro 3 scrivevo "su KVM": sbagliato).
- **Dentro una VM KVM, stesso banco** [R8001 r.353-371, r.402, r.434]: medie 24,9 µs (FluidMem RAMCloud, InfiniBand
  nativo), 41,7 µs (swap su NVMe-oF, RDMA verso DRAM remota), **65,8 µs (FluidMem Memcached, TCP del kernel)**,
  106,6 µs (swap su SSD locale, modello non indicato). Per page fault remoto (tolto il quarto locale): **84-88 µs
  con TCP del kernel, contro 139-142 µs dello swap su SSD e 52-56 µs dello swap su NVMe-oF RDMA** [calcolo
  `S3_fluidmem_vm`]. In questo banco il TCP del kernel in VM ha **battuto lo swap su SSD locale anche in latenza**
  e ha perso contro RDMA. Avvertenza (giro 5, rilievo G4-B5): con lo swap il GB di DRAM della VM contiene anche
  il sistema operativo (circa 300 MB [R8001 r.496-499]), con FluidMem no [R8001 r.511-514]; con quota locale 17,5%
  per lo swap, lo swap su SSD fa 127-129 µs per fault remoto invece di 139-142, e il TCP in VM (84-94 µs con quota
  25-30%) resta sotto [calcolo `S3_fluidmem_vm`]. In Graph500 (WSS al 120% della DRAM) FluidMem con Memcached batte
  lo swap su NVMe-oF e su SSD [R8001 r.515-517], **ma la fonte lo attribuisce alle pagine del kernel tolte dalla
  DRAM, non alla rete** ("primarily because FluidMem allows more unused kernel pages to be removed from DRAM";
  "due to full memory disaggregation" [R8001 r.511-519]); infatti batte anche lo swap su NVMe-oF RDMA, più veloce
  per fault (giro 5, rilievo G4-M2). È un argomento per il **modo** (gestione fine delle pagine, tipo FluidMem),
  non per il trasporto. Limiti: un solo banco, vecchio, IP-su-InfiniBand, SSD di modello ignoto, software diverso
  (FluidMem contro swap).
- userfaultfd da solo: 6 µs con 1 thread, 607 µs con 128 [S2015].
[Deduzione] Lo swap del kernel non può usare uno stack TCP DPDK: servono userfaultfd (come FluidMem) o un disco a
blocchi in user space (ublk esiste [S5007 r.63, r.81]; swap su ublk: non verificato). Quindi "software dello swap
+ 10,9 µs" somma misure di sistemi diversi: è un **limite alto**, non una stima.

**Pareggio** (calcolo `calcoli/S3_pareggio_D.py` e `.awk`: bisezione contro simulazione a blocchi con scansione;
scarto massimo 0,05 µs sui pareggi e 4 GB sui GB, confronto in `S3_pareggio_D_confronto.out`):
- Ipotesi "stesso software dello swap + X" (limite alto): il pool aggiunge GB solo se **X < D**. Questo segue
  dall'ipotesi stessa (i due modi lo ritrovano, X* = D − 0,05 µs nella simulazione, ma non lo dimostrano).
- Con X = 55-59 µs (TCP del kernel in VM, ritardo visibile, sopra) vuol dire: il pool aggiunge solo se
  **D > 55-59 µs** (con D = 60 è al limite).
- Percorso FluidMem con RAMCloud al posto dell'ipotesi (InfiniBand, sistemi diversi: indicativo): il pool aggiunge
  GB solo se **D > 16,7-30,1 µs** (FluidMem 34,9-48,3 µs, software swap 18,2) o **D > 25,9-39,3 µs** (software 9);
  con il caso peggiore (86,2 µs) serve D > 68-77 µs. Anche questo è aritmetica, **D* = F − S_n** (rilievo G3-B4):
  i programmi lo ritrovano, non lo dimostrano.

**Cosa vuol dire:** la soglia non è "20-25 µs": è **la D dell'NVMe del cliente**, da ~5 a ~120 µs (correzione
giro 4, rilievo G3-M1: nel giro 3 scrivevo "con SSD da 5-30 µs solo RDMA", in contraddizione con le tabelle).
- Con **NVMe comuni (60-120 µs)** stanno sotto, come limiti alti: RDMA, TCP in user space (10,9 µs), TCP del kernel
  senza contesa (13-19 µs per 64 B; 4 KiB su NVMe-oF/TCP 34 µs in tutto) e anche l'unica misura del TCP del kernel
  in VM (55-59 µs; con D = 60 al limite).
- Con **SSD da 20-30 µs** passano, come limiti alti, RDMA, il TCP in user space e il TCP del kernel senza contesa
  (12,9-19 µs, ma per 64 B); le misure del TCP del kernel **a 4 KiB** stanno al limite o sopra (34 µs in tutto su
  NVMe-oF/TCP, disco remoto compreso; 55-59 µs in VM).
- Con **SSD tipo Optane (5-6 µs)** solo RDMA.
**Fonti poche e vecchie; una sola misura del TCP del kernel dentro una VM (2020, IP-su-InfiniBand, 55-59 µs).
Servono tre numeri dal cliente: D del suo NVMe, X della sua rete, e il page fault completo.**

## 2. Tabella delle latenze (pagina da 4 KiB)

| Dove sta la pagina | Latenza (media o mediana) | Coda / note | Fonte |
|---|---|---|---|
| DRAM locale | 80-140 ns | - | [S2004] |
| CXL (per confronto, è hardware) | 170-400 ns | - | [S2004] |
| SSD NVMe, solo lettura del dispositivo (D, coda 1) | **da ~5 a ~120 µs secondo il disco**: 5-6 (tipo Optane, fuori produzione); 20-30 ("state-of-art", Gen5 a bassa latenza); 60-90 (NAND da datacenter comuni); 110-120 (PCIe 3) | dipende dal disco del cliente: da misurare; per Kioxia [S5004] blocco e tipo di media non indicati | [S4017 r.219-221], [S5003 r.576], [S2015 r.699], [S2003], [S5005 r.228], [R3007 r.169, r.222], [S5004 r.49, r.70]; vedi riga comune |
| NVMe tramite swap Linux (page fault completo) | 43,2-63,2 µs (da 1 a 128 thread) | 42% del tempo è nello stack del kernel | [S2015] |
| SSD (tipo non indicato), page fault "major" con swap | circa 57-60 µs | - | [S2014 r.583-585] |
| NVMe con driver in user-space (SPDK) | simile a Infiniswap, -30% rispetto allo swap Linux | serve un kernel modificato | [S2015] |
| RAM remota, sola lettura RDMA | 4-5 µs (rete per memoria 2-4 µs) | - | [S2002] 4 µs, [S2003] 4,3 µs, [S2015] 5 µs, [S2004] |
| RAM remota RDMA passando dal blocco del kernel (Infiniswap) | circa 25 µs senza carico, oltre 40 µs con carico | l'80% è software | [S2015], [S2003] 38,3 µs |
| RAM remota RDMA, percorso rifatto (Leap / Hydra / Lightswap) | una cifra di µs; Lightswap 10-13,5 µs | Hydra: mediane e p99 circa 4-12 µs; Leap: coda 22 volte migliore | [S2002], [S2003], [S2015] |
| RAM remota via userfaultfd (FluidMem con RAMCloud, **InfiniBand nativo** [R8001 r.321-327], programma sull'host **senza VM** [S3015 r.555-560]) | 34,9-75,5 µs (sequenziale), 48,3-86,2 µs (casuale) | userfaultfd da solo: 6 µs con 1 thread, 39 µs con 64, 607 µs con 128 | [S2005], [S2015], [R8001] |
| Dentro una VM KVM, stesso banco (FluidMem e swap, 2020) | media in VM: 24,9 (RAMCloud, IB nativo), 41,7 (swap NVMe-oF RDMA), **65,8 (Memcached, TCP del kernel su IPoIB)**, 106,6 (swap su SSD locale); per page fault remoto 84-88 µs con TCP del kernel contro 139-142 µs dello swap su SSD | circa un quarto degli accessi è locale; SSD di modello ignoto | [R8001 r.402, r.434, r.452-454], [calcolo `S3_fluidmem_vm`] |
| RAM remota su TCP | da ~11 µs (user space, DPDK, senza page fault) e 13-19 µs (TCP del kernel, 64 B, senza contesa), 55-59 µs (TCP del kernel in VM, IPoIB, 2020, ritardo visibile) a ~500 µs e oltre sotto carico: **fonti in contraddizione**, vedi riga comune sopra | Memtrade (swap cifrato su TCP 10 Gb, Xen, SSD SATA): 0,95-2,1 volte la latenza media, 1,1-3,9 in p99 | [S4017], [S5002], [S1020], [S3016], [S2008] |
| Solo il tempo "sul filo" per 4 KiB | 32,8 µs a 1 Gbit, 3,28 µs a 10 Gbit, 1,31 µs a 25 Gbit | senza protocollo | [calcolo S2] |
| NVMe-oF (TCP o RDMA), 4 KiB, coda 1, Optane remoto, 100 GbE | TCP (initiator del kernel) 34 µs; RDMA 18 µs (giro 4) | prova di un venditore (StarWind); host, non VM; a 4 KiB RDMA dà molte più IOPS di TCP [S2017] | [S6001 r.533, r.599], [S2017] |
| Più VM sullo stesso swap remoto | 99% delle richieste entro 40 µs | 36,9% dei prefetch oltre 512 µs (fino a 52 ms); fino a 6 volte più lento | [S2007] |

Banda per confronto:
- Un SSD NVMe legge circa 5-5,6 GiB/s a blocchi da 1 MiB. A 4 KiB fa da circa 80 mila IOPS (1 job) a 600 mila
  (16 job) [S2017].
- Una rete a 10 Gbit porta al massimo 1,25 GB/s, cioè 305 mila pagine al secondo; a 25 Gbit 3,125 GB/s
  [calcolo S2]. A blocchi da 2 MiB la rete batte un NVMe solo da circa 41-52 Gbit/s in su
  [`calcoli/S1_blocchi_rete_vs_nvme.py` e `.awk`].
- Lo swap Linux arriva a circa 4 GB/s [P1012, memo].
- Il traffico medio misurato è basso: circa 380 Mbit/s per macchina con Infiniswap [S2001], 291 Mbit/s con Hydra
  [S2002].

Cosa dice la tabella [deduzione]:
- Gran parte del guadagno viene dal **percorso software**, non dal mezzo. Con lo stesso percorso rifatto, l'NVMe
  locale arriva vicino a Infiniswap [S2015].
- La rete aiuta solo se il tempo per pagina sta sotto la lettura dell'NVMe **del cliente** (D, 5-120 µs). Con NVMe
  comuni (60-120 µs) l'asticella è alta e la passa anche il TCP del kernel (13-19 µs per 64 B senza contesa
  [S5002]; 55-59 µs nell'unica misura in VM [R8001]); con SSD da 20-30 µs, come limite alto, RDMA, TCP in user
  space e TCP del kernel senza contesa; con SSD tipo Optane (5-6 µs) solo RDMA. Vedi riga comune e
  `calcoli/S3_pareggio_D.out`.

## 3. Rischi tecnici (prima da avvocato del diavolo)

**3.1 Il server che presta si spegne o si riavvia.**
- **Senza ridondanza la pagina è persa.** QEMU lo dice per la migrazione postcopy, che è lo stesso caso (pagine
  della VM su due macchine): "a failure of either side causes the guest to be lost" [S2016]. Con lo swap, un errore in
  rilettura di solito termina il processo [S2015]. Per la VM questo vuol dire che QEMU muore [deduzione].
- **Con una copia su disco** (Infiniswap) la VM sopravvive ma rallenta molto: VoltDB perde in media il 34,5% del
  throughput e il 58,3% se cade la macchina più usata [S2001]. Hydra misura quasi il 90% di calo con la copia su disco
  ("disk-based fault-tolerance") [S2002 r.155-157].
- **Con la codifica a cancellazione** (erasure coding) di Hydra (k=8, r=2) serve il 25% di RAM in più. Durante il
  guasto la latenza resta da 4,8 a 13,6 volte migliore che con la copia su SSD. Rigenerare 1 GB richiede 274 ms
  [S2002].
- **Con la replica** serve il doppio della RAM (2x). Carbink (Google) usa RS4.2, cioè 1,5x, e fino a 1,83x con la
  compattazione [S2006].
- **Quanti guasti insieme.** Un'interruzione di corrente spegne lo 0,5-1% delle macchine insieme. In un caso Google
  circa il 23% delle macchine è rimasto fermo per ore [S2002].
- **Riavvii programmati.** Molti guasti sono programmati (aggiornamenti del kernel che richiedono il riavvio), ma
  molti altri sono imprevedibili [S2006 r.50-56]; la fonte non dice quali sono più frequenti. Per il provider ogni
  aggiornamento del kernel dell'host che presta vuol dire prima svuotarlo [deduzione].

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
  perso sui lock. La soluzione (swap separato per cgroup) ha richiesto 17 mesi di lavoro; è stata provata su Linux
  5.5, "the latest kernel version compatible with Mellanox's latest driver" per la loro scheda InfiniBand
  [S2007 r.58-59].
- **RDMA vuole memoria bloccata.** RDMA richiede pagine bloccate in RAM, che non si possono swappare. Toglierlo senza
  schede speciali richiede una patch di 2.800 righe ai driver Mellanox [S2014]. Il paging "on demand" delle schede
  Mellanox aspetta timeout di 2-16 ms [S2014]. Registrare 1 slab di Infiniswap costa 54 ms [S2001].

**3.3 Pezzi che il kernel sta aggiungendo da solo (nuovo, giro 2).**
- **Swap su filesystem di rete: c'è già.** "later still, the kernel gained the ability to swap to networked
  filesystems" [R1006 r.59-61]; nelle patch swap_ops c'è un insieme di operazioni apposta, "needed ... for swapping to
  files on network filesystems" [R1006 r.109-115]. Da quale versione: non verificato.
- **Swap Tiers (patch v5, LG, 26/3/2026):** raggruppa i dispositivi di swap in classi "(e.g. NVMe, HDD, Network)" e
  fa scegliere a ogni cgroup quali usare [R1005 r.80-81]. LG l'ha provata "using NBD as a separate swap tier" (numeri
  di chi propone) [R1005 r.109-113]; un caso d'uso è proprio lo swap per VM ("VMM guest memory") [R1005 r.150-158].
  Limiti: è una patch, non so se è stata fusa (non verificato); lo spostamento delle pagine **tra** livelli "not yet
  define[d]" [R1005 r.176-188].
- **swap_ops (LSFMM+BPF 2026):** un'interfaccia comune per i backend di swap; la serie di Hellwig è alla quinta
  revisione e "may not come together in time for the 7.3 merge window" [R1006 r.156-161].
- **Cosa significa per l'idea [deduzione]:** per la **fattibilità** è una buona notizia: un livello "rete" scelto per
  VM (ogni VM QEMU sta in un cgroup) arriverà dal kernel gratis, e con NBD su TCP si può già provare senza scrivere un
  modulo. NBD passa dal TCP del kernel: se batte l'NVMe dipende dalla D del disco del cliente e dal TCP del kernel
  sotto carico (riga comune); è il modo più semplice, non quello più veloce. Per la **difendibilità** (S1) è una cattiva notizia: il pezzo base diventa una funzione
  standard del kernel.

**3.4 I provider medi hanno RDMA?**
- **Pagine ufficiali di Hetzner, OVH e netcup sulle schede di rete: non verificato.** Il listino Hetzner 2026 dei
  componenti in più ha schede e switch da 25 e 100 Gbit [S4018 r.162-163, r.209-210], ma non dice se fanno RoCE.
- **Proxmox:** l'unico caso trovato è un utente su Hetzner con uplink da 1 Gbit e schede interne da 10 Gbit (2024);
  di RDMA il thread non parla [S2019 r.107-121]. Assenza di menzione, non prova.
- **Ceph su RDMA:** OSD in crash su Proxmox 7.3, funzionante su 8.0. Un utente (firma "www.skysilk.com"; che sia un
  hosting è una mia deduzione) aveva trovato anni prima un miglioramento "negligible"; l'autore non lo mette in
  produzione [S2013 r.460-464, r.522].
- **ConnectX-3:** RoCE non c'è più nei driver nuovi. opensm di Debian non supporta le funzioni virtuali. NFS su RDMA
  non è partito [S2021].
- **Una domanda su RoCEv2 in Proxmox è senza risposta** [S2012].
- **RoCE vuole una rete Ethernet "senza perdite"** (PFC), più complessa da configurare di InfiniBand, e PFC può
  bloccare tutta la rete (deadlock) [S2020].

[Deduzione] Nei provider medi RDMA non si può dare per scontato. Va chiesto cliente per cliente. Il TCP in user space
(DPDK) non ha bisogno di RDMA, ma va scritto (è un "percorso fuori dal kernel", condizione 4), e per una VM passa da
userfaultfd (come FluidMem) o da un disco a blocchi in user space (ublk [S5007]; swap su ublk non verificato):
software diverso dallo swap del kernel, con i limiti di userfaultfd sopra (6 → 607 µs da 1 a 128 thread [S2015]).

**3.5 Sicurezza (memoria di clienti diversi su un altro server).**
- **Cifratura e integrità costano.** Memtrade usa AES-128-CBC e SHA-256. L'integrità aggiunge +24,3% di latenza
  mediana e +22,9% in p99. La cifratura aggiunge un altro +19,8% / +14,7%. Il padding costa il 25,2% di memoria
  [S2008].
- **Con RDMA chi ha la chiave (rkey) legge e scrive la memoria remota senza controlli del software.** Le chiavi
  vanno quindi tenute per cliente [S2017]. La sicurezza è uno dei problemi aperti principali [S2004].
- **Il rischio qui è più stretto [deduzione].** Il server che presta è dello stesso provider, quindi il rischio è
  un host compromesso o un errore, non un estraneo. Senza cifratura il risultato di Memtrade potrebbe cambiare (non
  verificato).
- **Costo in CPU di AES per core: non verificato** (pagina bloccata, S2011).

**3.6 La misura Memtrade su TCP, con le sue condizioni.**
- Swap "fully-secure remote paging", "built on top of Infiniswap", su **Xen 4.9.2**, NIC 10 Gb, SSD Intel DC S3520
  (SATA) e HDD a 7200 giri [S2008 r.636-641, r.955-961]. Cifratura e integrità da sole costano +19,8% e +24,3% in
  mediana [S2008 r.842-850].
- Il confronto è con le richieste servite dall'SSD ("Without Memtrade, remote requests are served from SSD",
  didascalia della figura dei benefici, S2008 r.831); la frase sullo swap non lo ripete in modo esplicito.
- Risultato: latenza media 0,95-2,1 volte, p99 1,1-3,9 volte [S2008 r.958-961]: in un caso è un po' meglio.
- Quindi: **una misura su Xen, cifrata, contro un SSD SATA**, non una prova che il TCP perda sempre contro l'NVMe.

**3.7 La RAM "libera" è davvero libera?**
- **Dati a favore.** Nei cluster studiati l'uso della memoria è del 40-60% [S2004], e Infiniswap lo porta dal 40,8%
  al 60% [S2001]. Attenzione: questa è RAM *usata poco*, non RAM *bloccata*; si presta solo quella non affittata
  (vedi S3, sezione 1).
- **Dati contro.** Nel 2026 la RAM è scarsa: Hetzner limita i server nuovi [K2005] e la regola dei provider è "mai
  overcommit" [M3]. Se quella RAM si può vendere come VM, il suo costo vero è il prezzo di vendita: 1,87 € per
  GB-mese con EC, più della DRAM nuova [calcolo S2].

## 4. Calcolo (cosa si conta)

**Cosa vendiamo e a chi:** un software che sposta le pagine fredde delle VM KVM fuori dalla DRAM locale, per
provider di hosting medi e MSP (Proxmox, OpenStack, VPS) che comprano i server. Il calcolo **non** stima un mercato:
confronta solo il costo per GB al mese di 1 GB di pagine fredde in tre posti.

**Metodo 1 - prezzi di acquisto, per GB** (`S2_costo_gb_mese.py`):
- DRAM a 47 €/GB [K2062].
- NVMe a 22.600 $ per 30 TB, prezzo 2026 già 6,5 volte quello dell'anno prima [J1035], in mirror (x2).
- Cambio 1 € = 7,09/5,99 $ [K2005].
- Hetzner CX23 a 5,99 € al mese per 4 GB [K2005]. È un tetto: nel prezzo ci sono anche CPU e disco.
- RDMA come in Hydra: 970 $ per macchina in 3 anni (scheda 600 $, switch 318 $, gestione 52 $) [S2002]. Sono
  prezzi del 2022: quelli del 2026 non li ho verificati.
- **Ipotesi:** ammortamento 36 o 60 mesi; mirror x2; prezzo NVMe da 30 TB.

**Non conta:** CPU per cifrare, lavoro, energia, licenza nostra.

| € per GB al mese | ammortamento 36 mesi | ammortamento 60 mesi |
|---|---|---|
| (a) DRAM in più | 1,31 | 0,78 |
| (b) NVMe locale (mirror) | 0,035 | 0,021 |
| (c1) RAM ferma, TCP sulla rete che c'è, EC 1,25x | **0** (solo altra RAM ferma) | **0** |
| (c1) RAM ferma, RDMA **già presente** (schede e switch già pagati), EC | **0** | **0** |
| (c1) RAM ferma, TCP, copia di sicurezza su NVMe | 0,035 | 0,021 |
| (c1) RAM ferma, RDMA **da comprare**, EC, 64 / 128 / 256 GB per macchina | 0,36 / 0,18 / 0,089 | uguale (RDMA su 3 anni) |
| (c2) RAM vendibile, EC 1,25x / replica 2x | 1,87 / 3,00 | 1,87 / 3,00 |

Il confronto di costo dipende da **chi paga la rete**: se c'è già, il pool costa 0 (meno dell'NVMe); se va comprata,
costa di più finché ogni macchina presta meno di 644 GB (NVMe in 3 anni) o 1.073 GB (in 5 anni).

**Metodo 2 - indipendente: affitto mensile Hetzner 2026, per host** (`S2_costo_gb_mese_hetzner.awk`). Altra fonte
di prezzo (listino dei componenti in più dei server dedicati, aggiornato l'1/12/2026, senza IVA [S4018]), niente
ammortamento né cambio. Conto per host, ma i dischi sono contati in proporzione ("si usa una parte di un disco") e i
moduli interi non cambiano nulla perché i GB scelti sono multipli di 64: in pratica è un conto per GB (correzione
giro 3, rilievo R-B4):
- DRAM DDR5 Reg. ECC: 119 €/mese per 64 GB = **1,86 €/GB-mese** (DDR4: 1,00) [S4018 r.89-91, r.110-112].
- NVMe Datacenter in mirror: **0,057-0,080 €/GB-mese** (dischi da 15,36 / 7,68 / 3,84 TB) [S4018 r.61-69].
- Rete 25 GbE (scheda doppia 12 € + porta 7,50 € + 1/8 di switch a 8 porte 68 €) = 28 €/mese per host
  [S4018 r.162-163, r.178-179, r.209-210]; se fa RDMA la pagina non lo dice.
- Pool con rete già presente: 0. Pool con rete 25 GbE nuova: 0,44 / 0,22 / 0,11 / 0,055 €/GB-mese con 64 / 128 /
  256 / 512 GB prestati; pareggia l'NVMe a **351-491 GB per host**.
- DRAM / NVMe: **28 volte** (metodo 1: 37 volte).
- Limite: è il prezzo di Hetzner al suo cliente, con il suo margine.

**Confronto dei due metodi (conclusioni, non cifre uguali):** tutti e due dicono che (1) l'NVMe costa da 0,02 a 0,08
€/GB-mese, (2) la DRAM da 28 a 37 volte di più, (3) il pool costa 0 con la rete già pagata e supera l'NVMe se la rete
va comprata e si prestano meno di qualche centinaio di GB per host (metodo 1: 644-1.073 GB; metodo 2: 351-491 GB).
Il controllo aritmetico `S2_costo_gb_mese.awk` ridà le cifre del metodo 1 (stesse costanti): controlla i conti, non
le ipotesi.

Altri controlli del metodo 1:
- A 256 GB per macchina RDMA comprato apposta pareggia l'NVMe solo se il prezzo dell'NVMe sale ancora di 2,5-4,2 volte.
- A 256 GB per macchina RDMA costa da 8,8 a 14,7 volte meno della DRAM nuova.

## 5. Il difensore

- **Velocità con RDMA.** Con RDMA e un percorso rifatto la RAM remota è 3-5 volte più veloce dello swap su NVMe
  (10-13,5 contro 43-63 µs) [S2015]. Hydra mantiene mediane e p99 di poche µs anche durante i guasti, con solo il
  25% di RAM in più [S2002]. Per VM sensibili alla latenza questo è un livello che l'NVMe non dà.
- **Velocità senza RDMA.** Un TCP fuori dal kernel (DPDK) legge 4 KiB remoti in 10,9 µs al p90 su schede
  25 GbE normali, quasi come RDMA (6,9 µs) [S4017 r.877-887]; il TCP del kernel senza contesa fa 12,9 µs di media per
  64 B [S5002 r.324-326] e 34 µs in tutto per 4 KiB su NVMe-oF [S6001 r.599]. Gli NVMe da datacenter comuni leggono
  4 KiB in 60-90 µs [S5005 r.228; R3007; S5004]. E l'unica misura del TCP del kernel **dentro una VM KVM** (FluidMem
  con Memcached su IP-su-InfiniBand, 2020) ha battuto lo swap su SSD locale nello stesso banco in latenza (84-88
  contro 139-142 µs per page fault remoto; 127-129 se lo swap ha meno DRAM per i dati, rilievo G4-B5) [R8001 r.402,
  r.434; calcolo `S3_fluidmem_vm`]. Graph500 **non** è una prova della rete: FluidMem vince lì perché toglie dalla
  DRAM le pagine del kernel non usate [R8001 r.511-519] (giro 5, rilievo G4-M2); è un argomento per il modo di
  gestire le pagine, non per il trasporto. (Giro 4, rilievo G3-A1: qui prima usavo FluidMem con RAMCloud, che gira
  su InfiniBand nativo: tolto da questo paragrafo.) Sono poche misure, vecchie e non sulla stessa macchina, ma dicono che "senza RDMA" non
  vuol dire per forza "più lento del disco locale".
- **RAM ferma con rete già presente.** Dove la RAM è ferma perché la CPU è finita (in Azure la CPU è il collo di
  bottiglia per il 69% del **tempo**, in una simulazione su tracce [S3010 r.281, r.207-212; M1042]) e la rete c'è già,
  la RAM remota costa 0 €/GB-mese [calcolo S2].
- **Basso impatto su chi presta.** Infiniswap non usa CPU sul server che presta e non cambia la sua p99 (319 contro
  318 µs) [S2001]. Chi presta resta a meno del 2,1% di impatto [S2008].
- **I pezzi del kernel stanno arrivando.** UFFDIO_MOVE è nel kernel 6.8 [S2010]. QEMU ha postcopy con recupero
  dopo un guasto di rete [S2016]. Swap su filesystem di rete già nel kernel, Swap Tiers con livello "Network" e
  swap_ops in arrivo [R1005, R1006]. Non si parte da zero.
- **I numeri non bocciano l'idea di fondo.** Non chiudono la memoria a livelli: dicono che il posto economico è
  l'NVMe e quello veloce è la RAM remota con una rete veloce per pagina. Le due cose stanno insieme.

## 6. Verdetto

**Fattibile con condizioni**, come livello veloce sopra l'NVMe, non come sostituto più economico.

Perché:
- **Il costo.** La RAM remota costa tra 0 (rete già presente) e il costo dell'NVMe (copia su NVMe); con rete da
  comprare costa di più sotto qualche centinaio di GB per host. La differenza rispetto all'NVMe è al massimo
  0,035-0,08 €/GB-mese: trascurabile rispetto alla DRAM. Il pool non si vende come risparmio sul disco [calcolo S2,
  due modi].
- **La velocità senza RDMA: dipende da tre misure** (giro 3: prima scrivevo "una"). Le prove sono poche e in
  contraddizione (rete da ~11 a ~500 µs; NVMe del cliente da ~5 a ~120 µs; riga comune sopra); una sola misura del
  TCP del kernel dentro una VM, vecchia e su IP-su-InfiniBand (X ≈ 55-59 µs [R8001]). Con NVMe comuni (60-120 µs)
  stanno sotto anche il TCP del kernel senza contesa e quella misura in VM; con SSD da 20-30 µs, come limite alto,
  RDMA, TCP in user space e TCP del kernel senza contesa; con SSD tipo Optane (5-6 µs) solo RDMA. I risultati
  "stesso software + X" sono **limiti alti**.

Condizioni, tutte da verificare cliente per cliente:
1. Una rete **per pagina più veloce della lettura dell'NVMe del cliente** (D, da ~5 a ~120 µs secondo il disco):
   schede RDMA già installate (ConnectX-4 o più nuove, rete senza perdite), oppure TCP fuori dal kernel (DPDK)
   scritto da noi, oppure, con NVMe lenti, forse il TCP del kernel. Da misurare con il test: D sul disco del
   provider, X sulla sua rete, page fault completo.
2. La RAM che presta è davvero invendibile (host pieni di CPU).
3. Ridondanza con codifica a cancellazione (circa +25% di RAM) e svuotamento prima dei riavvii.
4. Accettiamo di scrivere un modulo kernel o un percorso fuori dal kernel. Sono mesi di lavoro: Canvas ha richiesto
   17 mesi [S2007]. Swap Tiers e swap_ops, se fusi, riducono il lavoro per la parte "livello per VM" [R1005, R1006].
5. Il cliente vuole latenza bassa, non solo GB in più.

Per noi (Claude da solo, niente hardware, niente esperti pagati) la condizione 4 è pesante e le condizioni 1-2 non si
possono verificare senza un cliente.

Questo **non** è un "kill" dell'idea della memoria a livelli. Riguarda solo la versione "pool in rete più economico
dell'NVMe".

## 7. Cosa non ho potuto verificare

- Pagine ufficiali di OVH e netcup sulle schede di rete e su RDMA; il listino Hetzner ha schede 25/100 Gbit ma non
  dice se fanno RoCE [S4018]. Quindi **non verificato** se i provider medi hanno RDMA.
- Fastswap (EuroSys 2020): pagina bloccata (403). I suoi numeri li conosco solo citati da altri e dalla tabella di
  AIFM [S4017].
- Costo in CPU di AES-GCM per core: pagina bloccata (S2011), non verificato.
- Latenza di NVMe-oF su TCP per 4 KiB: trovata nel giro 4 (34 µs a coda 1, [S6001]), ma è una prova di un
  venditore, su host e con un Optane remoto; su 10-25 GbE e dentro una VM: non trovata.
- Prezzo 2026 di schede RDMA e switch: uso i prezzi Hydra del 2022 (metodo 1) e l'affitto Hetzner 25 GbE senza
  garanzia di RoCE (metodo 2).
- Prezzo NVMe e DRAM del metodo 1: presi dal memo (J1035, K2062), non riletti in questo giro.
- Se due gestori userfaultfd (migrazione postcopy più il nostro) possono stare sulla stessa memoria di una VM: non
  verificato.
- Se Swap Tiers è stata fusa nel kernel e da quale versione esiste lo swap su filesystem di rete: non verificato.
- p99 dello swap Linux su NVMe nello stesso test della RAM remota: non trovata. Le p99 che ho sono di sistemi
  diversi, quindi i confronti di coda sono indicativi.
- Quanta RAM è davvero ferma negli host dei provider medi: nessuna misura pubblica trovata.
- Nessuna misura fatta da me: tutti i numeri di latenza sono da articoli, su hardware e kernel diversi.
- Quali NVMe (e con quale D) usano i provider medi: non verificato. I valori 60-90 µs sono di schede tecniche e di
  una prova di laboratorio [R3007, S5004, S5005], a coda 1; sotto carico la latenza sale [S5005 r.228].
- Latenza del TCP del kernel per 4 KiB su 10-25 GbE **Ethernet** dentro KVM: non trovata. Ho 64 B a 400 Gbit/s
  [S5002], 4 KiB su NVMe-oF a 100 GbE sull'host [S6001] e una sola misura in VM su IP-su-InfiniBand del 2020 [R8001].
- Se lo swap del kernel funziona su un disco ublk (per usare un TCP in user space): non verificato.
