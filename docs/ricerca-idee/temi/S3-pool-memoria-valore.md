# S3 - Pool di memoria tra server (solo software): valore per il cliente e alternative gratuite

Data: 14/12/2026. Ricercatore tema S3. Ruolo: prima avvocato del diavolo, poi difensore.
**Versione 5**, dopo le revisioni esterne `revisione-S-giro1.md` ... `revisione-S-giro4.md`.
Le risposte ai rilievi, una per una, sono in `risposta-revisione-S-giro1.md` ... `risposta-revisione-S-giro4.md`.

**Pagine lette per intero (17):** S3001 (Pond v2, Azure), S3002 (Memtrade), S3003 (sfide della memoria disaggregata),
S3004 (Proxmox VE HA/CRS, manuale 9.3), S3005 (forum Proxmox, Dynamic Load/auto-rebalance), S3006 (OpenStack,
overcommit), S3007 (Watcher, elenco strategie), S3008 (Watcher, VM Workload Consolidation), S3010 (Coach, Azure),
S3012 (Octopus, pod CXL), S3013 (VMware ESX, Waldspurger 2002), S3014 (KSM, documentazione kernel), S3015 (FluidMem),
S3016 (REMOP, memoria remota su TCP), S3017 (forum Proxmox, costo DRAM e HA), S3018 (forum Proxmox, capacità nodo),
S3019 (traccia Alibaba, cluster co-locato).
**Aggiunte nel giro 2 (lette):** S1003 (Pond v4, versione finale, 21/10/2022), R1001 (note di rilascio Nova 2023.1),
S4001-S4010 (sito Kove e MemVerge, ora raggiungibili), S4017 (AIFM), R1005/R1006 (Swap Tiers, swap_ops).
**Aggiunte nel giro 3 (lette):** R3007 (Micron 7450, dal revisore), S5002 (latenza dello stack TCP di Linux, SIGCOMM
2026), S5003 (Optane P5810X), S5004 (Kioxia CM6/CD6), S5005 (prova StorageReview di NVMe Gen5, 2026), S5007 (ublk).
**Aggiunte nel giro 4 (lette):** R8001 (FluidMem, ICDCS 2020, dal revisore), S6001 (StarWind, NVMe-oF su TCP/RDMA,
4 KiB a coda 1; venditore); riletti S1021 r.61-63 (memoria "idle" di Google) e S1024 r.20-21 (Senpai, PSI).
**Aggiunte nel giro 5 (lette):** RL001 (Meta TMO, ASPLOS 2022: rallentamento fisso con PSI, risparmio con SSD e
con memoria compressa), RL002 (Google far memory, ASPLOS 2019: promotion rate, 32% di memoria fredda).
**Bloccate:** S3009 (Watcher workload-balance, HTTP 404). S3011 (Kove) bloccata nel giro 1; nel giro 2 il sito Kove si
apre (S4001-S4010).
**Calcoli:** `calcoli/S3_pool_vs_tiering.py` (formula sul totale, uscita `.out`) e `calcoli/S3_pool_vs_tiering.awk`
(server per server, uscita `_awk.out`): casi (A), (B), (D) con w. **Nuovi (giro 2):** `calcoli/S3_latenza_tcp.py`
(formula continua + bisezione) e `calcoli/S3_latenza_tcp.awk` (simulazione a blocchi discreti, passo per passo,
server per server): caso (C) e (D) in funzione della latenza di rete da 4 a 500 µs, con la RAM bloccata **dopo** i
livelli. Confronto automatico dei due: 65 righe x 6 colonne, scarto massimo 3 GB. **Nuovi (giro 3):**
`calcoli/S3_pareggio_D.py` (formula + bisezione) e `calcoli/S3_pareggio_D.awk` (simulazione a blocchi + scansione):
la lettura dell'NVMe del cliente D (5-120 µs) è un parametro insieme alla rete X; il pareggio è cercato dal programma.
Confronto automatico `S3_pareggio_D_confronto.py`: 28 pareggi (scarto massimo 0,05 µs), 660 celle (scarto massimo 4 GB).
**Giro 5:** `S3_fluidmem_vm.awk` con un generatore esatto (rilievo G4-B1): scarto con il metodo 1 sceso da 1,5 a 0,2 µs.
Nuovo `calcoli/S3_caso2_ancore.py` / `.awk` (rilievi G4-M3, G4-M4): rapporti del caso 2 per tutti gli scenari VPS,
(A) con due ancore del rallentamento e con le quote misurate da Meta; uscite `.out` e `_awk.out`, uguali entro 9 GB.
Tolta da `S3_pareggio_D.awk` la riga "se il pool peggiora allora 0" (rilievo G4-B4): uscita identica (`cmp`).
**Giro 4:** `S3_pareggio_D` con due colonne in più (X = 41 e 54,6 µs, TCP del kernel in VM) e la tabella 3 (caso
"rallentamento ammesso fisso", rilievo G3-M2): confronto 28 pareggi (0,05 µs), 780 celle (4 GB), tabella 3 con
4 K' (0,0 punti), 20 righe di (A) e 80 celle del pool (3 GB). Nuovo `calcoli/S3_fluidmem_vm.py` / `.awk` (formula
contro simulazione + scansione): dalle medie in VM di R8001 al page fault remoto e a X; scarto massimo 1,5 µs (nel
giro 5 si è visto che era un errore del generatore casuale, non rumore: corretto, ora 0,2 µs).

Legenda: [fonte: ID r.N] = letto da me nel file, riga N; "numero del venditore" = dato di chi vende o di un
iperscalatore che parla di sé; [deduzione] = ragionamento mio; "non verificato" = non ho trovato la prova.

---

## Cosa vendiamo e a chi

Un software (niente hardware) per provider di hosting e MSP medi con server KVM (Proxmox, OpenStack, VPS) che
presta la RAM libera di un server alle VM di un altro, sulla rete che c'è già, per vendere più RAM sui server che
il provider ha già. Si conta solo la RAM in più vendibile da quei provider, al loro prezzo di listino. Non si contano
gli iperscalatori come clienti (i loro numeri servono solo come misura del fenomeno).

---

## 1. Quanta RAM resta "bloccata" (stranded)

Definizione [fonte: S3001 r.121-127]: RAM bloccata = RAM libera sul server che non si può affittare perché un'altra
risorsa (di solito i core) è finita.

### Iperscalatori (misure e simulazioni)

| Dato | Valore | Tipo | Fonte |
|---|---|---|---|
| Azure, 100 cluster, 75 giorni: RAM bloccata in produzione | **3-27% al 95° percentile, alcuni casi fino al 36%**; "up to 25% ... as more cores become allocated" | misura | [S1003 (v4) r.22-25, r.317-318]. La v2 (S3001 r.267-268) diceva 3-16% e 30%: uso la v4 |
| Azure: cluster con oversubscription dei core | "still show significant memory stranding" | misura | [S1003 r.196-199; S3001 r.129-132, r.167-168] |
| Azure, >1 milione di VM, 10 cluster (Coach, 2024): senza oversubscription | RAM bloccata 18%; la CPU è il collo di bottiglia per il 69% del **tempo**, la RAM per il 29% | **simulazione**: VM ipotetiche da 4 GB/core messe sulle tracce [S3010 r.207-212] | [S3010 r.218, r.281, r.307] |
| Coach, CPU oversubscribed | RAM bloccata scende all'8%; il collo di bottiglia passa alla RAM (29% → 49% del tempo) | simulazione ("hypothetical impact", r.295-297) | [S3010 r.300-307] |
| Coach, CPU + RAM oversubscribed | RAM bloccata sale al 24%; RAM collo di bottiglia 49% → 23% del tempo | simulazione | [S3010 r.308-311] |
| Azure: VM che non toccano metà della RAM affittata | circa 50% delle VM ("frigid") | misura | [S1003 r.91; S3001 r.44] |
| Google, Alibaba, Meta: RAM usata sul cluster | 40-60%; Google fino al 61% della RAM allocata inattiva; Alibaba almeno 30% sempre libera | misura | [S3002 r.38, r.201]; [S3003] |
| Alibaba, 1.313 macchine, 12 ore | RAM più usata della CPU: memoria sopra 50% per oltre il 55% del tempo; CPU 10-30% per oltre l'80% del tempo; circa 60% dei container con CPU sotto l'1% | misura | [S3019] |

Attenzione: RAM "inutilizzata" (Google, Alibaba, Memtrade) **non** è RAM bloccata. È RAM affittata ma non toccata:
la recupera la memoria a livelli (candidato 1), non un pool. RAM bloccata è solo quella **non affittata** per
mancanza di core.

### Provider medi KVM (nessuna misura pubblica trovata)

- Non ho trovato nessuna misura di RAM bloccata in un provider medio. **Non verificato.**
- Indizi:
  - OpenStack: fino al 2022 il default era CPU 16:1 e RAM 1,5:1 [S3006 r.65-88]; **dal 2023.1 è CPU 4:1 e RAM 1:1**
    ("more reasonable overcommit for non idle workloads") [R1001 r.404-407, r.508-511]. In tutti e due i casi la CPU
    si condivide più della RAM, quindi di solito finisce prima la RAM [deduzione]. Il rapporto vero usato dai
    provider medi: **non noto**.
  - **Fonti in contraddizione sull'oversubscription della CPU.** Pond (misure Azure): fa affittare più RAM, "however,
    oversubscription only applies to a subset of VMs"; "requires a few unrented cores and, thus, cannot address
    memory stranding"; i cluster con oversubscription "still show significant memory stranding" [S3001 r.128-132,
    r.167-168; S1003 r.194-199]. Coach (simulazione su tracce Azure): la RAM bloccata scende da 18% a 8% [S3010
    r.300-307]. Nota [deduzione]: la ragione di Pond ("solo un sottoinsieme di VM") pesa meno nei VPS a CPU condivisa,
    dove tutte le VM condividono i core; ma non ho una misura che lo provi.
  - (Il caso forum S3018 del giro 1 è tolto: il 96% di RAM era in gran parte cache: lo spiega una risposta
    (RAM usata come cache dentro le VM e nello ZFS ARC) [S3018 r.72] e lo conferma l'autore ("about half ... and the
    rest is cache") [S3018 r.49, r.95-98].)
- Conto semplice (programma, sezione finale dell'uscita): host 512 GB, 128 thread, listino 2 GB per vCPU (Hetzner
  CX23, 2 vCPU/4 GB, dal memo): con CPU 1:1 (core dedicati) resta bloccato il 50% della RAM; con CPU 2:1 o più (anche
  il 4:1 del nuovo default), 0%. Con 4 GB per vCPU, 0% anche a 1:1. [deduzione; non è una misura: ignora il mix delle
  VM, che in Azure lascia RAM bloccata anche con CPU condivisa]
- Conclusione: **la RAM bloccata è alta dove si vendono core dedicati** (Azure, linee "dedicated vCPU"). Nel VPS a
  CPU condivisa, che è il cuore del cliente, **non è misurata**: il calcolo usa 1,6% come ipotesi e la fa salire a 4,8%
  dopo i livelli (sezione 6). Pond suggerisce che possa essere più alta di quanto penso.

---

## 2. Alternative gratuite o già pronte, e quanto recuperano

| Alternativa | Cosa fa | Quanto recupera (misure pubbliche) | Risolve la RAM bloccata? |
|---|---|---|---|
| Proxmox VE 9.3 CRS + load balancer | Migra VM per bilanciare carico nodo = media di CPU e RAM; soglia sbilanciamento 30% | **Nessun numero pubblicato.** Solo VM in HA (serve storage condiviso, ≥3 nodi) [S3004 r.1494-1503]; le VM non-HA contano nello sbilanciamento ma non si spostano [S3005 r.126] | No in modo mirato: bilancia carico, non accoppia "nodo senza core" con "nodo senza RAM" [deduzione]. 80/20 vale come 20/80 [S3004] |
| OpenStack Watcher | Strategie: VM Workload Consolidation, Workload Balance, Stabilization, Node Resource Consolidation [S3007] | **Nessun numero pubblicato**; indicatore = nodi liberati [S3008] | Consolidamento sulla CPU misurata, first-fit [S3008]: libera nodi, non la RAM bloccata [deduzione] |
| VMware DRS | Bilanciamento a pagamento | Non letto (nessuna pagina su host permessi). **Non verificato** | - |
| Oversubscription CPU | Vende più vCPU dei core | Coach (simulazione): 18% → 8% [S3010]. Pond (misure): cluster con oversubscription ancora con RAM bloccata significativa [S3001 r.129-132, r.167-168] | **Fonti in contraddizione.** In parte secondo Coach; no secondo Pond |
| Coach (oversubscription CPU+RAM a tempo) | VM con parte garantita + parte condivisa | "fino a ~26% VM in più" [S3010 r.41]; numero di Azure su sé stessa | Sposta il problema: RAM bloccata sale al 24% (simulazione) [S3010] |
| Ballooning | Toglie RAM non usata alla VM | Costo 1,4-4,4% di prestazioni (2002) [S3013] | No: recupera RAM affittata non usata, non RAM bloccata |
| KSM / page sharing | Fonde pagine uguali | ESX 2002: 32,9% (10 Windows NT), 18,7% (9 Linux), 7,2% (5 Linux) [S3013 r.435-436]; KSM: nessun numero nella doc, può costare memoria e CPU [S3014] | No: stesso discorso |
| Memoria a livelli locale (candidato 1) | Pagine fredde su NVMe | Quota fredda 25-35% (dal memo, J1034/A029) | No (non dà core); ma recupera la RAM affittata e fredda, che è molto più grande |

Risposta alla domanda "il ribilanciamento gratuito risolve lo stranding?": **in parte, non dimostrato.**
- Prova a favore del "sì": nessuna misura. Solo il meccanismo (migrare VM). Proxmox lo fa solo per VM HA.
- Prova a favore del "no": Pond, dopo il miglior scheduler di Azure, misura ancora 3-27% al p95 [S1003]; Alibaba vede
  sbilanciamento reale anche se lo scheduler bilancia le prenotazioni [S3019]. Quindi lo scheduler non basta negli
  iperscalatori. Sull'oversubscription della CPU le fonti sono in contraddizione (Pond: no; Coach, simulazione: in
  parte). Nei VPS a CPU condivisa non ho misure.

---

## 3. Avvocato del diavolo: perché il pool non serve

1. **Forse poca RAM bloccata dove vendiamo.** I grandi numeri (Pond 3-27%, Coach 18%) sono di Azure. Con CPU
   condivisa Coach scende all'8% (simulazione) [S3010]; un VPS medio con CPU 4:1 forse meno (non verificato). Ma
   Pond misura RAM bloccata significativa anche con oversubscription [S1003 r.196-199]: questo punto è **non
   dimostrato**.
2. **Se la RAM remota batte il disco locale dipende dal disco del cliente (D) e dalla rete (X), non solo dalla rete.**
   Giro 2 scrivevo "TCP del kernel perde, TCP in user space vince" con una soglia fissa di 20-25 µs: era sbagliato
   come regola generale (rilievo R-A1). La riga comune con S2 è sotto, alla fine di questa sezione.

   Nota sul vecchio confronto: l'SSD a "~100 µs" di S3016 è un SATA (Seagate Nytro 1370, rif. [21] r.1073-1076), non un
   NVMe. REMON è un allocatore **in user space** che usa connessioni TCP normali su una scheda comune, "without kernel
   modifications", con RTT 155 µs [S3016 r.505-508, r.513-518, r.960]: lo stack TCP è quasi certamente **quello del
   kernel** (nessun DPDK citato; deduzione mia), non un TCP in user space (nel giro 2 l'avevo scritto male, rilievo
   R-B6). S3016 trova che REMON "outperforms disk-based spilling across all workloads" [S3016 r.894-895]: è quindi un
   caso in cui **il TCP del kernel ha battuto il disco**, con condizioni precise: DuckDB (non VM), pagine da 256 KB,
   10 GbE contro un SSD SATA da 0,53 GB/s [S3016 r.76, r.505-510], dove conta la banda più della latenza per pagina.
   Pond scarta le soluzioni a page fault per "significant overhead, jitter" [S3001 r.910-913]. Infiniswap (RDMA,
   kernel) può fare peggio del disco locale in quel banco [S3016 r.944-947].
3. **Anche con hardware dedicato il guadagno è piccolo.** Pool CXL: −7% di DRAM = −3,5% del costo server (Pond v4)
   [S1003 r.1292-1296] (la v2 diceva 9-10% e 4-5% [S3001 r.48, r.914]); Octopus a 96 server −16% di memoria, netto
   −3-5,4% del costo server, e i guadagni partono da circa 64 server [S3012 r.54, r.755]. Questi sono con 200-300 ns.
4. **Il costo che il pool evita è piccolissimo.** Il livello NVMe costa circa 0,02-0,08 €/GB-mese contro circa
   1,50 €/GB-mese di prezzo della RAM venduta (calcolo S2, due modi). Sostituire l'NVMe con RAM altrui fa risparmiare
   al massimo il 2-5% [deduzione]. Il valore del pool non è il risparmio sul disco: sono i GB **in più** (sezione 6).
5. **Le alternative gratuite coprono una parte:** oversubscription CPU (default OpenStack 4:1 dal 2023), migrazioni
   (Proxmox CRS, Watcher), KSM/ballooning. Il rischio sicurezza (RAM di un cliente su un altro server) è aperto [S3003].
6. **Chi lo vende già:** Kove:SDM. Server normali ("COTS", "you do not need to purchase new or specialized servers")
   ma **dati su InfiniBand** (RDMA), comando su Ethernet [S4005 r.118, r.122; S4002 r.58, r.70]; RoCE in prova
   ("Oracle RoCE test environment") [S4010 r.95]; in vendita anche torri da 39 TiB su InfiniBand [S4006 r.35]. Cliente
   dichiarato: SWIFT (venditore) [S4001 r.81-113]. Fa già "VM più grande dell'hypervisor" (64 GiB fisici, VM da 512
   GiB) [S4005 r.36]. MemVerge: oggi prodotti di memoria per agenti AI (MemoryBox, MemMachine); nel menu resta Memory
   Machine X per CXL [S4003]. FluidMem è un prototipo di ricerca aperto su KVM/OpenStack [S3015].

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

## 4. Difensore: dove il pool vale qualcosa

1. **I livelli locali fanno crescere la RAM bloccata.** Nella simulazione Coach, aggiungendo l'oversubscription della
   RAM la RAM bloccata passa da 8% a 24% e la quota di tempo in cui la RAM è il limite scende da 49% a 23% [S3010
   r.308-311]. Il calcolo del giro 2 lo include (scenario "dopo = Coach CPU+Mem"): l'offerta del pool triplica.
2. **Con una rete per pagina più veloce del disco del cliente il pool è un livello "tiepido"** tra DRAM e NVMe.
   Gli NVMe da datacenter comuni leggono 4 KiB in 60-90 µs a coda 1 [S5005 r.228; R3007 r.169; S5004 r.49]: sotto
   ci stanno RDMA (4-5 µs), TCP fuori dal kernel (~11 µs [S4017]), il TCP del kernel senza contesa (12,9 µs per 64 B
   [S5002]) e anche l'unica misura del TCP del kernel dentro una VM KVM (X ≈ 55-59 µs, ritardo visibile, IP-su-InfiniBand, 2020
   [R8001]; in quel banco ha battuto lo swap su SSD locale). (FluidMem con RAMCloud, 35-86 µs [S3015], gira su
   InfiniBand nativo: non conta come "senza RDMA", rilievo G3-A1.) Con lo stesso rallentamento ammesso
   il pool sposta fuori dalla DRAM più pagine del solo NVMe. Il calcolo lo stima (sezione 6.2), con un modello di
   accessi che è un'ipotesi e con risultati "stesso software" che sono limiti alti.
3. **Linee a core dedicati.** Lì la RAM bloccata è alta (Coach 18%, simulazione [S3010]; conto semplice: fino al 50%
   con 2 GB per vCPU a 1:1). Un provider medio con molte VM "dedicated vCPU" avrebbe RAM da prestare. Quanti ne
   esistano: non verificato.
4. **VM più grandi di un server.** FluidMem dimostra che si può fare su KVM con userfaultfd e hotplug, integrato in
   OpenStack, senza hardware nuovo; fault remoto 35-86 µs con backend RAMCloud su InfiniBand nativo, misurato
   sull'host [S3015 r.530-536, r.555-560; R8001 r.321-327]; dentro la VM, con Memcached su TCP del kernel, circa
   84-88 µs per page fault remoto [R8001 r.402; calcolo `S3_fluidmem_vm`]. Kove lo vende già
   (su InfiniBand) [S4005 r.36]. Domanda dei clienti VPS per questo: non verificata.
5. **Memtrade**: prestare RAM costa poco a chi la presta (0-2,1%) e accelera chi la usa come cache (1,3-2,8×) [S3002].
   Come swap trasparente fa 0,95-2,1× la latenza media, ma su Xen, cifrato, contro SSD SATA [S3002; S2008 r.636-641]:
   non vale come prova generale.
6. **Riserva HA.** Un cluster Proxmox da 3 nodi deve poter girare su 2 [S3017, S3018]: RAM tenuta libera per il
   failover. In caso di guasto le VM ripartono dal disco [S3017]. Prestarla in tempi normali è un'idea, ma va
   restituita in fretta; se batte l'NVMe dipende dalla latenza di rete (riga comune) [deduzione]. Manutenzione:
   Proxmox la gestisce già migrando le VM [S3004].

---

## 5. Chi pagherebbe e quanto

- Il prezzo per GB è lo stesso del candidato 1 (tetto Hetzner CX23 5,99 €/mese per 4 GB = 17,97 €/GB/anno, dal memo
  [K2005]). La RAM in più vendibile vale quanto quella del candidato 1: il problema non è il prezzo, sono **i GB**.
- Pagherebbe chi ha RAM bloccata: provider con core dedicati o CPU 1:1, e (forse) tutti dopo i livelli, se la RAM
  bloccata cresce come nella simulazione Coach.
- Valori oltre la RAM bloccata: VM più grandi di un server (domanda non verificata; Kove la vende), cache remota per
  applicazioni (Memtrade), meno usura NVMe (non misurata). Nessuno di questi ha un listino o una misura per provider
  medi.

---

## 6. Il calcolo

**Cosa si conta:** GB di RAM vendibili in più in un anno su un provider da 100 server × 512 GB (51.200 GB), e il loro
valore a listino (tetto), in quattro casi: (A) solo livelli locali; (B) solo pool; (C) livelli + pool su TCP;
(D) livelli + pool su RDMA. Non si conta: DRAM non comprata, NVMe, energia, nostro costo.

### 6.1 Parte 1 (giro 1, invariata nei numeri): (A), (B), (D) con w

**Modello:** quota p di server limitati dalla RAM (CPU libera), il resto limitati dalla CPU con RAM bloccata; media
bloccata s0. (A) = p × 51.200 × k/(1−k) × u (formula del calcolo R1 del memo, solo sui server con CPU libera).
(B) = min(RAM bloccata × (1−b), domanda fredda). (D) = min(RAM bloccata × (1−b), p × 51.200 × w × u).
Nei due programmi di questa parte (C) è fissato a 0 **a mano**: è un'**ipotesi** ("TCP lento", cioè rete per pagina
X ≥ D, la lettura dell'NVMe del cliente), non un risultato. Il caso generale è nella parte 2.

**Ipotesi:** k = 25-35% (memo); Azure CPU condivisa p = 0,49, s0 = 8%; Azure core dedicati p = 0,29, s0 = 18%
[S3010, **simulazione**; p è la quota di **tempo** in cui la RAM è il collo di bottiglia, usata come quota di server:
**ipotesi**]; VPS medio p = 0,90, s0 = 1,6% (**ipotesi**: 10% di server limitati dalla CPU con lo stesso 15,7%
bloccato di Azure); u = 1 o 0,5; b = 0 o 0,5 (**nessuna misura**); w = 5% o 10% (**nessuna misura**).

| Scenario (k = 30%, u = 1, b = 0, w = 10%) | (A) solo livelli | RAM bloccata | (B) solo pool | (D) livelli + pool RDMA con w |
|---|---|---|---|---|
| VPS medio, CPU condivisa (ipotesi) | +19.749 GB = 354.882 €/anno | 819 GB | +819 GB | +819 GB = 14.721 €/anno (a noi 25%: 3.680) |
| Azure, CPU condivisa | +10.752 GB = 193.213 €/anno | 4.096 GB | +4.096 GB | +2.509 GB = 45.083 €/anno (a noi 11.271) |

Su tutte le 48 combinazioni: (D) aggiunge dal +1,7% al +30% di (A) (a noi 1.668-11.271 €/anno per 100 server). Per i
core dedicati (A) e (B) sono uguali (4.949-7.995 GB) **solo con u = 1 e b = 0**; con b = 0,5 il pool da solo scende
(es. k = 35%: 4.608 contro 7.995 GB). Questa parte tiene fissa la RAM bloccata dopo i livelli: è un **limite basso**
per l'offerta del pool (vedi 6.2).

### 6.2 Parte 2 (giri 2 e 3): (C) e (D) in funzione della rete X **e del disco del cliente D**

**Modello "stesso rallentamento ammesso"** (giro 2: `S3_latenza_tcp.py`/`.awk`; giro 3: `S3_pareggio_D.py`/`.awk`):
- Le pagine hanno frequenze di accesso diverse, secondo una legge di Zipf con esponente a (**ipotesi**: 0,8 / 1,0 / 1,2;
  nessuna fonte lo misura per VM KVM). Il candidato 1 sposta su NVMe il 30% più freddo: questo fissa il rallentamento
  ammesso.
- **Budget di rallentamento (dichiarato nel giro 4, rilievo G3-M2).** Il rallentamento ammesso è
  B = L_nvme × (somma delle frequenze del 30% più freddo). Due letture, tutte e due con una fonte:
  - **caso 1 (tabelle sotto): K = 30% fisso per ogni D.** Il 30% è la quota di memoria "idle", definita dal tempo
    senza accessi e non dal disco ("about 32% of memory can be deemed to be idle" [S1021 r.61-63]; memo: 25-35%).
    Conseguenza, che nel giro 3 non avevo scritto: **il rallentamento ammesso cresce con L_nvme**: con D = 80 è 2,27
    volte quello di D = 25, con D = 120 3,20 volte (`S3_pareggio_D.out`, tabella 3, riga "caso 1 / caso 2").
  - **caso 2: rallentamento fisso in valore assoluto** (quello di D = 25), come fa un controllo che "applies just
    enough memory pressure" guardando la PSI [S1024 r.20-21]. Allora la quota del solo NVMe K' cambia con D:
    47,1% (D = 6), 30% (D = 25), 14,5% (D = 80), 10,6% (D = 120). Calcolo: `R8_budget_fisso.*` del revisore e la
    tabella 3 di `S3_pareggio_D.py` / `.awk` (due modi, senza scorciatoie; stessi numeri del revisore entro 3 GB).
- Con il pool, le pagine spostate più calde vanno nella RAM remota (fino alla RAM bloccata disponibile), il resto su
  NVMe; si sposta di più finché il rallentamento resta lo stesso.
- Latenze (giro 3, rilievo R-A1): page fault su NVMe = software dello swap S_n + lettura del disco **D**, con
  S_n = 18,2 µs [S2015] o 9 µs [S4017] e **D fatto variare da 5 a 120 µs** (valori con fonte nella riga comune).
- Due percorsi per il pool (giro 3, rilievo R-M1):
  - **P1 "stesso software + X"**: L_pool = S_n + X, X da 4,3 a 500 µs. È un'**ipotesi ottimista**: somma misure di
    sistemi diversi (per esempio i 10,9 µs di AIFM, senza page fault, più il software dello swap del kernel, che
    non può usare un TCP DPDK). **I suoi risultati sono limiti alti, non stime.**
  - **P2 "FluidMem con RAMCloud"**: L_pool = 34,9 / 48,3 / 86,2 µs [S3015 r.528-538]. **Kernel-bypass su
    InfiniBand nativo** e programma sull'host, non in VM [R8001 r.321-327; S3015 r.555-560] (rilievo G3-A1).
    Confronto tra sistemi diversi: **indicativo**.
  - **TCP del kernel in VM** (giro 4): dentro P1 con X = 54,6 µs (limite basso di 55-59), dalla misura in VM di
    R8001; la colonna X = 41 resta in `S3_pareggio_D.out` ma la fonte la esclude (quota locale 0, rilievo G4-M1) (riga comune;
    `S3_fluidmem_vm`).
- RAM bloccata **dopo** i livelli (rilievo S3-7): Azure CPU condivisa da Coach CPU+Mem (p 0,49 → 0,23, s0 8% → 24%,
  simulazione); VPS medio uguale oppure s0 × 3 e p / 2 come in Azure (**ipotesi**).
- Due modi indipendenti: (1) integrale continuo + bisezione; (2) blocchi discreti simulati uno per uno, server per
  server, con il pareggio trovato da una **scansione** passo per passo. Nessuno dei due programmi contiene "se il pool
  è più lento allora 0" (giro 3 tolto anche da `S3_latenza_tcp`, le uscite dei GB non cambiano). Scarti: 3 GB su 390
  celle (giro 2); 0,05 µs su 28 pareggi e 4 GB su 660 celle (giro 3, `S3_pareggio_D_confronto.out`).

**Punto di pareggio** (`S3_pareggio_D.out`, tabella 1, due modi):
- P1: il pool aggiunge GB solo se **X < D**, per ogni D da 5 a 120 µs (simulazione: X* = D − 0,05). Attenzione
  (rilievo R-M2): con l'ipotesi "stesso software" questo pareggio **segue dall'ipotesi**; i programmi lo ritrovano
  senza averlo scritto, ma non lo dimostrano. Quello che i programmi aggiungono sono i GB, non il pareggio.
- P2 (FluidMem con RAMCloud, InfiniBand): il pool aggiunge GB solo se **D > 16,7 / 30,1 / 68,0 µs** (FluidMem 34,9 /
  48,3 / 86,2, S_n 18,2), oppure D > 25,9 / 39,3 / 77,2 µs (S_n 9). Anche questo è aritmetica: **D* = F − S_n**
  (rilievo G3-B4); i due modi lo ritrovano, non lo dimostrano.
- TCP del kernel in VM (X = 55-59 µs, ritardo visibile): il pool aggiunge solo se D > 55-59 µs: con NVMe comuni da
  80-120 µs sì, a D = 60 al limite, con SSD da 5-30 µs no.
- L'esponente a cambia i GB **fino al 12%** (es. 2.447 con a = 0,8 contro 2.180 con a = 1,2); il page fault NVMe
  a 63,2 invece di 43,2 µs li fa scendere **dal 31% al 44%** (da un terzo a quasi la metà) [`S3_latenza_tcp.out`].

**Risultati (a = 1, S_n = 18,2 µs; GB in più oltre i livelli, 100 server).** Colonne X = percorso P1 (**limite
alto**); colonne FluidMem = percorso P2 (indicativo). Con X ≥ D il percorso P1 dà 0.

D = 25 µs (NVMe "state-of-art" di S2015; è la tabella del giro 2, con colonne in più):

| Scenario | (A) livelli | RAM bloccata dopo | X = 4,3 (RDMA) | X = 10,9 (TCP user space; % di A) | X = 12,9 (TCP kernel, senza contesa) | X = 19 | X ≥ 25 (anche TCP kernel in VM, 55-59) | FluidMem RAMCloud (IB) 34,9 / 48,3 / 86,2 |
|---|---|---|---|---|---|---|---|---|
| VPS medio, dopo = prima (ipotesi) | 19.749 | 819 | +390 | +265 (1,3%) | +227 | +113 | 0 | +156 / 0 / 0 |
| VPS medio, s0 ×3, p /2 (ipotesi) | 19.749 | 2.458 | +1.131 | +762 (3,9%) | +652 | +320 | 0 | +445 / 0 / 0 |
| Azure CPU condivisa, s0 fisso 8% | 10.752 | 4.096 | +1.845 | +1.237 (11,5%) | +1.057 | +518 | 0 | +719 / 0 / 0 |
| Azure CPU condivisa, dopo = Coach CPU+Mem | 10.752 | 12.288 | +2.306 | +1.308 (12,2%) | +1.068 | +461 | 0 | +670 / 0 / 0 |
| Azure core dedicati, s0 fisso 18% | 6.363 | 9.216 | +2.907 | +1.650 (26%) | +1.347 | +581 | 0 | +845 / 0 / 0 |

D = 80 µs (Micron 7450, NVMe da datacenter comune [R3007]; con D = 90, Kioxia CD6, i numeri sono un po' più alti):

| Scenario | X = 4,3 | X = 10,9 (% di A) | X = 12,9 | X = 19 | X = 41 (escluso dalla fonte) / 54,6 (TCP kernel in VM) | X ≥ 80 | FluidMem RAMCloud (IB) 34,9 / 48,3 / 86,2 |
|---|---|---|---|---|---|---|---|
| VPS medio, dopo = prima (ipotesi) | +630 | +574 (2,9%) | +557 | +506 | +323 / +210 | 0 | +526 / +414 / +99 |
| VPS medio, s0 ×3, p /2 (ipotesi) | +1.860 | +1.689 (8,6%) | +1.637 | +1.482 | +932 / +601 | 0 | +1.540 / +1.202 / +282 |
| Azure CPU condivisa, s0 fisso 8% | +3.066 | +2.776 (26%) | +2.689 | +2.428 | +1.516 / +974 | 0 | +2.526 / +1.962 / +455 |
| Azure CPU condivisa, dopo = Coach CPU+Mem | +5.760 | +4.709 (44%) | +4.425 | +3.650 | +1.726 / +965 | 0 | +3.927 / +2.541 / +399 |
| Azure core dedicati, s0 fisso 18% | +6.096 | +5.426 (85%) | +5.232 | +4.603 | +2.176 / +1.216 | 0 | +4.875 / +3.204 / +503 |

(La colonna X = 51 del giro 3, memcached di S1020, è ancora in `S3_pareggio_D.out`: +240 ... +1.443.)

**Caso 2, rallentamento fisso** (tabella 3 di `S3_pareggio_D.out`, ancora D0 = 25 µs, a = 1, S_n = 18,2; GB in più
del pool e, tra parentesi, % di (A)):

| Scenario | D = 25: (A) | X = 10,9 | D = 80: (A) | X = 10,9 | X = 54,6 | D = 120: (A) | X = 10,9 | X = 54,6 |
|---|---|---|---|---|---|---|---|---|
| VPS medio, dopo = prima (ipotesi) | 19.749 | +265 (1,3%) | 7.828 | +575 (7,3%) | +210 (2,7%) | 5.435 | +645 (11,9%) | +386 (7,1%) |
| VPS medio, s0 ×3, p /2 (ipotesi) | 19.749 | +762 (3,9%) | 7.828 | +1.696 (21,7%) | +607 (7,8%) | 5.435 | +1.915 (35,2%) | +1.127 (20,7%) |
| Azure CPU condivisa, s0 fisso 8% | 10.752 | +1.237 (11,5%) | 4.262 | +2.796 (66%) | +989 (23%) | 2.959 | +3.167 (107%) | +1.846 (62%) |
| Azure core dedicati, s0 fisso 18% | 6.363 | +1.650 (26%) | 2.522 | +3.948 (157%) | +676 (27%) | 1.751 | +4.537 (259%) | +1.266 (72%) |

(Riga "VPS s0 ×3" aggiunta nel giro 5, rilievo G4-M3: c'era nell'uscita ma non qui.)
Con D = 6 (caso 2) (A) sale a 41.023 GB nel VPS (K' = 47,1%) e il pool aggiunge solo con RDMA (+57). Ma K' = 47%
è sopra la memoria fredda misurata (32% [S1021 r.61-63; RL002 r.232]; memo 25-35%): con un tetto K' ≤ 35% (A)
resta 24.812 GB (`S3_caso2_ancore.out`, parte 2). Il caso 2 cambia poco il pool **nel VPS e in Azure CPU condivisa
con s0 fisso** (stessi GB a D = 25; simili a D = 80), ma **fino a −44% nei core dedicati e in Coach** (D = 80:
core dedicati 5.426 → 3.948 con X = 10,9 e 1.216 → 676 con X = 54,6; Coach 4.709 → 3.131 e 965 → 536; rilievo
G4-B3). Cambia molto **(A)**, e quanto dipende da un'ancora (sotto).

**Ancora del caso 2 (giro 5, rilievo G4-M4).** Il caso 2 fissa il rallentamento a quello di un disco "ancora" D0
con K = 30%. Nel giro 4 ho messo D0 = 25 µs **senza fonte**. L'ancora decide (A) quanto la D del provider
(`S3_caso2_ancore.out`, parte 2, due modi, scarto ≤ 9 GB; stessa tabella di `RF_ancora_budget.out` del revisore):

| (A) VPS medio, GB [a noi €/anno] | D = 6 | D = 25 | D = 60 | D = 80 | D = 120 |
|---|---|---|---|---|---|
| caso 1 (K = 30% per ogni D) | 19.749 [88.720] | 19.749 [88.720] | 19.749 [88.720] | 19.749 [88.720] | 19.749 [88.720] |
| caso 2, ancora D0 = 25 (S3 v4) | 41.023 [184.295] | 19.749 [88.720] | 10.036 [45.086] | 7.828 [35.169] | 5.435 [24.417] |
| caso 2, ancora D0 = 80 (NVMe comune) | 149.841 [673.162] | 57.584 [258.696] | 26.036 [116.966] | 19.749 [88.720] | 13.292 [59.713] |
| caso 2, D0 = 25, tetto K' ≤ 35% | 24.812 [111.469] | 19.749 [88.720] | 10.036 [45.086] | 7.828 [35.169] | 5.435 [24.417] |
| caso 2, D0 = 80, tetto K' ≤ 35% | 24.812 [111.469] | 24.812 [111.469] | 24.812 [111.469] | 19.749 [88.720] | 13.292 [59.713] |

Cosa dicono le fonti sull'ancora (cercate nel giro 5):
- **Meta, TMO** [RL001]: il rallentamento è **fisso** (PSI some 0,1%, uguale per tutte le applicazioni [RL001
  r.501-503]): è il caso 2. "A slower backend ... leads to lower memory savings" [RL001 r.724-726]; SSD veloce
  contro lento: 10-15% della memoria residente di differenza [RL001 r.736-738]. Quote **misurate** a rallentamento
  fisso: memoria compressa (p90 4 KB circa 40 µs [RL001 r.306-307]) 7-12%, SSD 10-19% [RL001 r.656-662], Web su
  SSD circa 4% [RL001 r.733-735]. Con quelle quote (A) nel VPS sarebbe 1.920 GB (4%), 5.120-10.809 GB (10-19%)
  (`S3_caso2_ancore.out`, parte 4). La latenza degli SSD di Meta a coda 1 non è data (solo p99 da 470 µs a 9,3 ms
  tra generazioni [RL001 r.298-304]): **non posso metterli sull'asse D** (non verificato). Container, non VM.
- **Google, far memory** [RL002]: il 32% di memoria fredda è definito dal tempo (T = 120 s) [RL002 r.232], non dal
  disco: è il caso 1. Ma il limite di accessi P "depends on the performance difference between near memory and far
  memory" [RL002 r.380-381], fissato a 0,2%/min per zswap (6,4 µs a metà distribuzione [RL002 r.744-745]): anche
  Google tara il budget sul suo dispositivo, quindi con un disco più lento metterebbe meno pagine fuori.
- **Contro il modello:** con l'ancora a 25 µs il modello dà K' ≥ 10% solo se D ≤ 128 µs (con ancora 80: D ≤ 314),
  mentre Meta risparmia 10-19% con SSD che hanno p99 da 470 µs in su (`S3_caso2_ancore.out`, parte 3). Il modello
  Zipf non ha pagine "mai toccate" e a dischi lenti probabilmente **sottostima** (A) (deduzione; p99 e mediana
  non sono la stessa cosa).
- Nessuna fonte dà il rallentamento che accetta un **provider VPS**: è la quarta cosa da misurare (M3, sezione 8).

D = 6 µs (SSD tipo Optane, [S4017 r.219-221]): solo RDMA aggiunge (+57 / +161 / +260 / +219 / +276 GB); con
X ≥ 10,9 µs e con FluidMem: **0** in tutti gli scenari.

Valore (tetto, 17,97 €/GB/anno, a noi 25%): con D = 25, X = 10,9: a noi 1.191-7.411 €/anno; RDMA fino a 13.062.
Con D = 80, X = 10,9 (limite alto): a noi 2.579-24.376 €/anno; con FluidMem 48,3 µs (indicativo): 1.860-14.394;
con il TCP del kernel in VM (X = 54,6, limite alto): 943-5.463 €/anno. Massimo della tabella: RDMA, D = 120, core
dedicati, 30.633 €/anno a noi (`S3_pareggio_D.out`, ultime righe).
Con S_n = 9 µs (software dello swap più snello) il percorso P1 dà un po' di più e FluidMem un po' di meno: con D = 25
il caso migliore di FluidMem (34,9 µs) non aggiunge più nulla (tabella completa in `S3_pareggio_D.out`). Controllo del giro 2: con
capacità illimitata il modello dà w = 11-20% a 4,3 µs e 7-11% a 10,9 µs (D = 25), vicino al 5-10% della parte 1.

Cosa dice [deduzione]: (1) Il pool **non** ha una soglia fissa: con l'NVMe del cliente da 60-120 µs anche il TCP del
kernel aggiunge GB (13-19 µs senza contesa [S5002]; 55-59 µs nell'unica misura in VM [R8001], che con X = 54,6 e D = 80 dà da un
quinto a poco più di un terzo dei GB del TCP in user space); con SSD da 20-30 µs, come limite alto, RDMA, TCP in user space e TCP del kernel senza
contesa; con un SSD da 5-6 µs solo RDMA. (2) Tutti i numeri "stesso software + X" sono limiti alti. (3) Il numero
che decide resta **la RAM bloccata del provider medio**, che nessuno ha misurato; subito dopo, **la D del suo
NVMe**, che decide anche il valore del candidato 1 se il provider fissa il rallentamento (caso 2), insieme a
**quale rallentamento accetta** (l'ancora: giro 5, rilievo G4-M4).

---

## 7. Scheda

- **(1) Chi lo vende già:** Kove:SDM (server normali ma dati su InfiniBand, RoCE in prova; cliente dichiarato SWIFT;
  numeri del venditore) [S4001, S4002, S4005, S4010]; MemVerge (ora memoria per agenti AI, più Memory Machine X per
  CXL) [S4003]; prototipi aperti (FluidMem [S3015], Infiniswap, Memtrade [S3002], REMOP/REMON [S3016]).
  Iperscalatori: Pond/Octopus su CXL, hardware [S1003, S3012].
- **(2) Clienti che lo fanno in casa:** Azure (Pond, Coach) e Alibaba/Google con scheduler propri [S1003, S3010,
  S3019]; provider medi: nessuna prova.
- **(3) Chi paga e quanto:** stesso prezzo per GB del candidato 1. GB in più oltre i livelli (a = 1, 100 server, a
  noi 25%, tetto): dipende dal disco del cliente. Con D = 25 µs: 0 se la rete per pagina supera 25 µs; con TCP in user
  space 1.191-7.411 €/anno (limite alto); con RDMA fino a 13.062 (nel giro 2 avevo scritto 11.271: era la parte 1,
  rilievo R-B1). Con D = 80 µs (NVMe comune): con TCP in user space 2.579-24.376 €/anno (limite alto); con RDMA
  fino a 27.387; con FluidMem su InfiniBand (48,3 µs) 1.860-14.394 (indicativo); con il TCP del kernel in VM
  (X = 54,6) 943-5.463. Con D = 120 e RDMA fino a 30.633. Con D = 6 µs: solo RDMA, fino a 1.242.
  RAM bloccata del provider medio non misurata.
- **(4) Difendibile:** debole. Il codice di base esiste in ricerca aperta (FluidMem, Infiniswap, REMON); il kernel
  aggiunge Swap Tiers con livello "Network" [R1005]; il valore dipende da una rete per pagina più veloce del disco del
  cliente. Brevetti Kove: vedi S1.
- **Modo diverso che vale di più:** usare il pool solo come **modulo** del candidato 1 per due casi: linee a core
  dedicati (molta RAM bloccata) e cluster dove la rete per pagina misura meno della lettura del loro NVMe (con NVMe
  comuni da 60-120 µs anche il TCP del kernel; con SSD da 20-30 µs RDMA e, come limite alto, TCP senza contesa; con
  SSD tipo Optane solo RDMA); oppure "VM più grande di un server" se si trova domanda.

---

## 8. Verdetto: **dipende da tre misure** (nel giro 1 era "POCO"; nel giro 2 "due misure")

La conclusione "il pool aggiunge poco" **può essere vera, ma non è dimostrata**. Cambio il verdetto perché le due
basi del giro 1 non reggono come le avevo scritte: lo "0 su TCP" era un'ipotesi scritta nei programmi su una fonte
contestata, e "poca RAM bloccata nei VPS" si appoggiava su Pond letto a metà, su un default OpenStack vecchio, su una
simulazione presentata come misura e su un caso forum letto male (risposte ai rilievi S3-1...S3-7).

Cosa dicono i numeri (giro 3, `S3_pareggio_D`, due modi):
1. **Latenza: non c'è una soglia fissa.** Il pool aggiunge GB solo se il page fault servito dalla rete è più veloce
   di quello servito dall'NVMe **del cliente**. Con l'ipotesi "stesso software" vuol dire X < D, e D va da ~5 µs
   (SSD tipo Optane) a 60-120 µs (NVMe NAND comuni). Con NVMe comuni passano anche il TCP del kernel senza contesa e
   l'unica misura del TCP del kernel in VM (55-59 µs); con SSD da 20-30 µs, come limite alto, RDMA, TCP in user space
   e TCP del kernel senza contesa; con SSD tipo Optane solo RDMA (giro 4, rilievo G3-M1). Nel giro 2 scrivevo "sopra
   25 µs nulla, TCP del kernel perde": era vero solo per D = 25 (rilievo R-A1).
2. **RAM bloccata.** Con D = 25 e TCP in user space: +1,3% dei GB dei livelli (VPS, ipotesi) fino a +26% (core
   dedicati). Con D = 80: +2,9% fino a +85% (limite alto); con FluidMem a 48,3 µs +2,1% fino a +50% (indicativo);
   con il TCP del kernel in VM (X = 54,6) +1,1% fino a +19%. A noi da 0 (SSD tipo Optane e TCP) a circa 30.600
   €/anno per 100 server (tetto; RDMA, D = 120, core dedicati), secondo disco, rete e scenario (rilievo G3-B2).

Le tre misure che decidono (la terza aggiunta nel giro 3, rilievo R-A1):
- **(M1)** latenza per pagina da 4 KiB su 2 macchine KVM: page fault servito da RAM remota via TCP del kernel (NBD),
  via TCP fuori dal kernel o userfaultfd, e se possibile RDMA/RXE (è il test proposto in S1, da fare solo con il
  "sì" di Mirko);
- **(M2)** RAM bloccata reale in un provider medio (serve un cliente o dati di un provider);
- **(M3)** lettura di 4 KiB (coda 1 e sotto carico) **dell'NVMe che il provider usa davvero**, e il page fault
  completo dello swap su quel disco: decide dove sta l'asticella (5 o 90 µs cambia tutto). **Dentro M3, quarta
  incognita (giro 5, rilievo G4-M4): quale rallentamento accetta davvero il provider** (in tempo di CPU perso,
  tipo PSI, o in pagine richiamate al minuto, tipo Google), e su quale disco è stata misurata la quota fredda
  25-35% che uso. **M3 decide anche quanto vale il candidato 1**, ma solo insieme a questa incognita
  (`S3_caso2_ancore.out`, parte 2; tabella in sezione 6.2). Nel VPS, a noi, per 100 server (tetto):
  - caso 1 (conta la quota fredda, come Google): 19.749 GB, **88.720 €/anno**, per ogni D;
  - caso 2 con ancora 25 µs (scelta mia del giro 4, senza fonte diretta): D = 80 → 7.828 GB, **35.169 €/anno**;
    D = 120 → 5.435 GB, 24.417 €/anno;
  - caso 2 con ancora 80 µs (il provider ha tarato il rallentamento sul suo NVMe comune): D = 80 → 19.749 GB,
    **88.720 €/anno**; D = 120 → 13.292 GB, 59.713 €/anno;
  - con le quote misurate da Meta a rallentamento fisso su SSD (10-19%, container, indicativo): 5.120-10.809 GB,
    23.002-48.559 €/anno (Web: 4%, 1.920 GB, 8.626 €/anno) [RL001; `S3_caso2_ancore.out`, parte 4].
  Il "184.000 €/anno con D = 6" del giro 4 non regge: chiede K' = 47%, sopra la memoria fredda misurata (32%
  [S1021 r.61-63]); con un tetto del 35% è 24.812 GB, 111.469 €/anno, e serve un SSD tipo Optane, fuori produzione.
  **Non è un motivo per chiudere il candidato 1 né il pool: è una misura da fare**, la stessa per tutti e due: un
  `fio` a coda 1 e un page fault di swap sul disco del provider, più la quota che quel provider sposta con un
  rallentamento che accetta (per esempio con Senpai/PSI [S1024; RL001]).

Non è un motivo per chiudere l'idea, e non lo è neanche il contrario. Il candidato 1 resta il prodotto principale per
il cliente che conta (VPS a CPU condivisa): lì (A) è da 12 a 75 volte quello che aggiunge il pool con TCP in user
space (D da 25 a 80 µs, X = 10,9; caso 1); nel caso 2 (ancora 25 µs), con gli stessi due scenari VPS, **da 4,6 a
75 volte** (D da 25 a 80) e **da 2,8 a 8,4 volte** con D = 120 (`S3_caso2_ancore.out`, parte 1; nel giro 4
scrivevo "da 14 a 75" e "circa 8" perché guardavo uno scenario solo, rilievo G4-M3). Con l'ancora a 80 µs (A)
a D = 80 resta 19.749 GB e il rapporto torna come nel caso 1. Negli scenari della tabella con D = 25 e X = 4,3 o 10,9 µs (A) è da 2 a 75 volte più grande (R-B3:
con X = 20 µs il VPS arriva a 210 volte, con X ≥ D il rapporto non ha limite). **Con NVMe da 80 µs e core dedicati,
invece, il pool arriva vicino ad (A) nel caso 1** (5.426 contro 6.363 GB con TCP in user space, limite alto) **e lo
supera nel caso 2** (3.948 contro 2.522 GB, 157%); con il TCP del kernel in VM (X = 54,6) 1.216 GB (caso 1) e 676
(caso 2, 27% di (A)). Lì il pool non è un dettaglio.

---

## Cosa non ho potuto verificare

- RAM bloccata misurata in un provider medio KVM (Proxmox, OpenStack, VPS): nessuna fonte pubblica trovata. Il caso
  "VPS medio" (p = 0,90, s0 = 1,6%, e la sua crescita dopo i livelli) è un'ipotesi mia.
- Il rapporto di oversubscription della CPU usato davvero dai provider medi.
- Quanto recuperano Proxmox CRS/load balancer, OpenStack Watcher e VMware DRS: nessun numero pubblicato; S3009
  (Watcher workload-balance) 404; DRS non letto.
- La distribuzione degli accessi alle pagine delle VM KVM (esponente a): nessuna misura; il calcolo la fa variare.
- Latenza per pagina di un pool TCP su KVM con NVMe moderno: una sola misura, vecchia (2020) e su IP-su-InfiniBand
  [R8001], con un SSD di modello ignoto; nessuna su Ethernet 10-25 GbE (riga comune).
- Quale NVMe (e quale D) usano i provider medi: non verificato. I 60-90 µs sono di schede tecniche e di una prova di
  laboratorio a coda 1 [R3007, S5004, S5005]; sotto carico la latenza sale.
- Latenza del TCP del kernel per 4 KiB su 10-25 GbE Ethernet dentro KVM: non trovata; ho 64 B a 400 Gbit/s
  [S5002], 4 KiB su NVMe-oF a 100 GbE sull'host [S6001] e 55-59 µs in VM su IP-su-InfiniBand [R8001] (ritardo
  visibile nel percorso FluidMem, non tempo di rete). Una misura diretta del solo TCP del kernel a 4 KiB: non trovata.
- Il trasporto della tabella di S3015 (2017): non scritto nel testo; InfiniBand è una deduzione da R8001.
- Il motore di FIO usato per le D di R3007 e S5005 (doppio conto del software di I/O, rilievo G3-B5): non verificato.
- Se lo swap del kernel funziona su un disco ublk (per usare un TCP in user space senza userfaultfd): non verificato.
- Quanti provider medi abbiano RDMA o reti da 25/100 GbE: non verificato.
- Numeri KSM/page sharing: solo ESX del 2002 [S3013]; per KSM moderno nessun numero.
- Domanda dei clienti per "VM più grandi di un server" e per prestare la riserva HA: non verificata.
- Il prezzo CX23 e le quote fredde 25-35% vengono dal memo (K2005, J1034, A029): non li ho riletti in questo tema.
- I numeri di Kove (SWIFT, "125x", "60x") sono del venditore.
- (Giro 5) Quale rallentamento accetta un provider VPS (SLA o pratica): nessuna fonte trovata; ho solo Meta (PSI 0,1%,
  container) [RL001] e Google (0,2%/min di pagine richiamate, zswap) [RL002]. La latenza a coda 1 degli SSD di Meta:
  non data. Su quale disco è stata misurata la quota fredda 25-35% del memo (J1034, A029 non riletti).
- (Giro 5) Una misura diretta del solo TCP del kernel per 4 KiB, senza disco e senza FluidMem: non trovata.
