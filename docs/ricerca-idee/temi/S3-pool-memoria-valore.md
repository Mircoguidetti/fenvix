# S3 - Pool di memoria tra server (solo software): valore per il cliente e alternative gratuite

Data: 14/12/2026. Ricercatore tema S3. Ruolo: prima avvocato del diavolo, poi difensore.
**Versione 2**, dopo la revisione esterna `revisione-S-giro1.md`. Le risposte ai rilievi, una per una, sono in
`risposta-revisione-S-giro1.md`.

**Pagine lette per intero (17):** S3001 (Pond v2, Azure), S3002 (Memtrade), S3003 (sfide della memoria disaggregata),
S3004 (Proxmox VE HA/CRS, manuale 9.3), S3005 (forum Proxmox, Dynamic Load/auto-rebalance), S3006 (OpenStack,
overcommit), S3007 (Watcher, elenco strategie), S3008 (Watcher, VM Workload Consolidation), S3010 (Coach, Azure),
S3012 (Octopus, pod CXL), S3013 (VMware ESX, Waldspurger 2002), S3014 (KSM, documentazione kernel), S3015 (FluidMem),
S3016 (REMOP, memoria remota su TCP), S3017 (forum Proxmox, costo DRAM e HA), S3018 (forum Proxmox, capacità nodo),
S3019 (traccia Alibaba, cluster co-locato).
**Aggiunte nel giro 2 (lette):** S1003 (Pond v4, versione finale, 21/10/2022), R1001 (note di rilascio Nova 2023.1),
S4001-S4010 (sito Kove e MemVerge, ora raggiungibili), S4017 (AIFM), R1005/R1006 (Swap Tiers, swap_ops).
**Bloccate:** S3009 (Watcher workload-balance, HTTP 404). S3011 (Kove) bloccata nel giro 1; nel giro 2 il sito Kove si
apre (S4001-S4010).
**Calcoli:** `calcoli/S3_pool_vs_tiering.py` (formula sul totale, uscita `.out`) e `calcoli/S3_pool_vs_tiering.awk`
(server per server, uscita `_awk.out`): casi (A), (B), (D) con w. **Nuovi (giro 2):** `calcoli/S3_latenza_tcp.py`
(formula continua + bisezione) e `calcoli/S3_latenza_tcp.awk` (simulazione a blocchi discreti, passo per passo,
server per server): caso (C) e (D) in funzione della latenza di rete da 4 a 500 µs, con la RAM bloccata **dopo** i
livelli. Confronto automatico dei due: 65 righe x 6 colonne, scarto massimo 3 GB.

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
2. **Su rete TCP del kernel la RAM remota è più lenta del disco locale; su TCP fuori dal kernel no.** Riga comune con
   S2:

   > Tempo di rete X per leggere 4 KiB dalla RAM di un altro server (in più del software dello swap):
   > RDMA 4-5 µs [S2002, S2003, S2015]; TCP **in user space** (DPDK, 25 GbE) 10,9 µs al p90 contro 6,9 µs di RDMA
   > nello stesso test [S4017 r.579, r.610, r.877-887] (è la fonte primaria del "fino a +10 µs rispetto a RDMA" di
   > S2009 r.367-368, dato di seconda mano); TCP **del kernel**, GET memcached: +51 µs (73 contro 22 µs, con un
   > salto memcached in più) [S1020 r.500-511]; TCP su 10 GbE con Xeon del 2013: RTT 155 µs [S3016 r.505-508];
   > "hundreds of microseconds", "often exceeding SSD access latency" [S3016 r.33-34; S1005 r.248]; ~500 µs come
   > ordine di grandezza [S3016 r.77]; "millisecond-scale" per le cache su TCP (Kove, venditore) [S4005 r.95].
   > **Fonti in contraddizione** (da ~11 a ~500 µs); **nessuna misura diretta su KVM con NVMe moderno.**
   > Soglia: con lo stesso percorso software il pool batte l'NVMe solo se X è sotto la lettura NVMe, 20-25 µs (range
   > 10-40) [S2003, S2015, S2004]. TCP del kernel (≥ 51 µs): perde. TCP in user space (~11 µs): vince.
   > **Serve il test.**

   Nota sul vecchio confronto: l'SSD a "~100 µs" di S3016 è un SATA (Seagate Nytro 1370, rif. [21] r.1073-1076), non un
   NVMe. E S3016 stessa trova che REMON (memoria remota TCP in user space) "outperforms disk-based spilling across all
   workloads" [S3016 r.890-892]; condizioni: DuckDB (non VM), pagine da 256 KB, 10 GbE contro SSD SATA da 0,53 GB/s
   [S3016 r.76, r.505-510]: un caso dove conta la banda, non la latenza per pagina. Pond scarta le soluzioni a page
   fault per "significant overhead, jitter" [S3001 r.910-913]. Infiniswap (RDMA, kernel) può fare peggio del disco
   locale in quel banco [S3016 r.944-947].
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

## 4. Difensore: dove il pool vale qualcosa

1. **I livelli locali fanno crescere la RAM bloccata.** Nella simulazione Coach, aggiungendo l'oversubscription della
   RAM la RAM bloccata passa da 8% a 24% e la quota di tempo in cui la RAM è il limite scende da 49% a 23% [S3010
   r.308-311]. Il calcolo del giro 2 lo include (scenario "dopo = Coach CPU+Mem"): l'offerta del pool triplica.
2. **Con una rete veloce per pagina il pool è un livello "tiepido"** tra DRAM e NVMe: RDMA (4-5 µs) o TCP fuori dal
   kernel (~11 µs [S4017]). Con lo stesso rallentamento ammesso permette di spostare fuori dalla DRAM più pagine del
   solo NVMe. Il calcolo del giro 2 lo stima (sezione 6), con un modello di accessi che è un'ipotesi.
3. **Linee a core dedicati.** Lì la RAM bloccata è alta (Coach 18%, simulazione [S3010]; conto semplice: fino al 50%
   con 2 GB per vCPU a 1:1). Un provider medio con molte VM "dedicated vCPU" avrebbe RAM da prestare. Quanti ne
   esistano: non verificato.
4. **VM più grandi di un server.** FluidMem dimostra che si può fare su KVM con userfaultfd e hotplug, integrato in
   OpenStack, senza hardware nuovo; fault remoto 35-86 µs con backend RAMCloud [S3015 r.530-536]. Kove lo vende già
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
Nei due programmi di questa parte (C) è fissato a 0 **a mano**: è un'**ipotesi** ("TCP lento", X ≥ 25 µs), non un
risultato. Il caso generale è nella parte 2.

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

### 6.2 Parte 2 (giro 2, nuova): (C) e (D) in funzione della latenza di rete, RAM bloccata prima e dopo i livelli

**Modello "stesso rallentamento ammesso"** (`S3_latenza_tcp.py`, `S3_latenza_tcp.awk`):
- Le pagine hanno frequenze di accesso diverse, secondo una legge di Zipf con esponente a (**ipotesi**: 0,8 / 1,0 / 1,2;
  nessuna fonte lo misura per VM KVM). Il candidato 1 sposta su NVMe il 30% più freddo: questo fissa il rallentamento
  ammesso.
- Con il pool, le pagine spostate più calde vanno nella RAM remota (fino alla RAM bloccata disponibile), il resto su
  NVMe; si sposta di più finché il rallentamento resta lo stesso.
- Latenze: page fault su NVMe 43,2-63,2 µs, di cui lettura del dispositivo 25 µs [S2015]; pool = stesso software +
  tempo di rete X (**ipotesi**: stesso percorso software). X fatto variare da 4,3 a 500 µs.
- RAM bloccata **dopo** i livelli (rilievo S3-7): Azure CPU condivisa da Coach CPU+Mem (p 0,49 → 0,23, s0 8% → 24%,
  simulazione); VPS medio uguale oppure s0 × 3 e p / 2 come in Azure (**ipotesi**).
- I due programmi usano metodi diversi (integrale continuo con bisezione; blocchi discreti simulati uno per uno,
  server per server) e danno gli stessi numeri (scarto massimo 3 GB su 390 righe e colonne).

**Punto di pareggio:** il pool aggiunge qualcosa **solo se X < 25 µs** (lettura NVMe; 10-40 µs con altri NVMe). Sopra,
(C) = 0. L'esponente a cambia i risultati di pochi punti percentuali; la latenza del page fault NVMe (43 o 63 µs) di
circa un terzo.

**Risultati (a = 1, page fault NVMe 43,2 µs; GB in più oltre i livelli):**

| Scenario | (A) livelli | RAM bloccata dopo | X = 4,3 µs (RDMA) | X = 10,9 µs (TCP user space) | X = 20 µs | X ≥ 25 µs (TCP del kernel, 51-500) |
|---|---|---|---|---|---|---|
| VPS medio, dopo = prima (ipotesi) | 19.749 | 819 GB | +390 (2,0% di A) | +265 (1,3%) = 4.764 €/anno, a noi 1.191 | +94 | **0** |
| VPS medio, s0 ×3, p /2 (ipotesi) | 19.749 | 2.458 GB | +1.131 (5,7%) | +762 (3,9%) = 13.700 €/anno, a noi 3.425 | +267 | **0** |
| Azure CPU condivisa, s0 fisso 8% | 10.752 | 4.096 GB | +1.845 (17%) | +1.237 (11,5%) = 22.238 €/anno, a noi 5.559 | +430 | **0** |
| Azure CPU condivisa, dopo = Coach CPU+Mem | 10.752 | 12.288 GB | +2.306 (21%) | +1.308 (12,2%) = 23.510 €/anno, a noi 5.878 | +376 | **0** |
| Azure core dedicati, s0 fisso 18% | 6.363 | 9.216 GB | +2.907 (46%) | +1.650 (26%) = 29.643 €/anno, a noi 7.411 | +474 | **0** |

Con page fault NVMe a 63,2 µs i valori scendono di circa un terzo (uscite complete in `S3_latenza_tcp.out` e
`S3_latenza_tcp_awk.out`). Controllo: con capacità illimitata il modello dà w = 11-20% a 4,3 µs e 7-11% a 10,9 µs,
vicino al 5-10% supposto nella parte 1.

Cosa dice [deduzione]: (1) Il pool su TCP **del kernel** (per esempio NBD, o Swap Tiers con livello di rete) non
aggiunge GB: perde contro l'NVMe. (2) Il pool su TCP **fuori dal kernel** aggiunge dal +1,3% (VPS, ipotesi) al +26%
(core dedicati) dei GB dei livelli. (3) Il numero che decide, più della latenza, è **la RAM bloccata del provider
medio**, che nessuno ha misurato.

---

## 7. Scheda

- **(1) Chi lo vende già:** Kove:SDM (server normali ma dati su InfiniBand, RoCE in prova; cliente dichiarato SWIFT;
  numeri del venditore) [S4001, S4002, S4005, S4010]; MemVerge (ora memoria per agenti AI, più Memory Machine X per
  CXL) [S4003]; prototipi aperti (FluidMem [S3015], Infiniswap, Memtrade [S3002], REMOP/REMON [S3016]).
  Iperscalatori: Pond/Octopus su CXL, hardware [S1003, S3012].
- **(2) Clienti che lo fanno in casa:** Azure (Pond, Coach) e Alibaba/Google con scheduler propri [S1003, S3010,
  S3019]; provider medi: nessuna prova.
- **(3) Chi paga e quanto:** stesso prezzo per GB del candidato 1. GB in più oltre i livelli: 0 su TCP del kernel;
  con TCP fuori dal kernel 1.191-7.411 €/anno a noi per 100 server (a = 1, NVMe 43 µs); con RDMA fino a 11.271
  (tetto; RAM bloccata del provider medio non misurata).
- **(4) Difendibile:** debole. Il codice di base esiste in ricerca aperta (FluidMem, Infiniswap, REMON); il kernel
  aggiunge Swap Tiers con livello "Network" [R1005]; il valore dipende da una rete veloce per pagina (RDMA o TCP fuori
  dal kernel). Brevetti Kove: vedi S1.
- **Modo diverso che vale di più:** usare il pool solo come **modulo** del candidato 1 per due casi: linee a core
  dedicati (molta RAM bloccata) e cluster con RDMA già installato o con un TCP fuori dal kernel che misuri sotto i
  20 µs; oppure "VM più grande di un server" se si trova domanda.

---

## 8. Verdetto: **dipende da due misure** (nel giro 1 era "POCO")

La conclusione "il pool aggiunge poco" **può essere vera, ma non è dimostrata**. Cambio il verdetto perché le due
basi del giro 1 non reggono come le avevo scritte: lo "0 su TCP" era un'ipotesi scritta nei programmi su una fonte
contestata, e "poca RAM bloccata nei VPS" si appoggiava su Pond letto a metà, su un default OpenStack vecchio, su una
simulazione presentata come misura e su un caso forum letto male (risposte ai rilievi S3-1...S3-7).

Cosa dicono i numeri del giro 2:
1. **Latenza.** Sopra 25 µs per pagina (TCP del kernel, misure da 51 a 500 µs) il pool non aggiunge nulla oltre
   l'NVMe. Sotto (RDMA, o TCP in user space ~11 µs [S4017]) aggiunge [calcolo S3, due modi].
2. **RAM bloccata.** Con TCP fuori dal kernel: +1,3% dei GB dei livelli se il provider medio ha 1,6% di RAM bloccata
   (ipotesi), +3,9% se dopo i livelli sale al 4,8% (ipotesi), fino a +26% con core dedicati come in Azure. A noi da
   circa 1.200 a 7.400 €/anno per 100 server (tetto).

Le due misure che decidono:
- **(M1)** latenza per pagina da 4 KiB su 2 macchine KVM: NVMe locale contro RAM remota via TCP del kernel (NBD)
  e via TCP fuori dal kernel (è il test proposto in S1, da fare solo con il "sì" di Mirko);
- **(M2)** RAM bloccata reale in un provider medio (serve un cliente o dati di un provider).

Non è un motivo per chiudere l'idea, e non lo è neanche il contrario. Il candidato 1 resta il prodotto principale:
in tutti gli scenari (A) è da 2 a 75 volte più grande di quello che aggiunge il pool.

---

## Cosa non ho potuto verificare

- RAM bloccata misurata in un provider medio KVM (Proxmox, OpenStack, VPS): nessuna fonte pubblica trovata. Il caso
  "VPS medio" (p = 0,90, s0 = 1,6%, e la sua crescita dopo i livelli) è un'ipotesi mia.
- Il rapporto di oversubscription della CPU usato davvero dai provider medi.
- Quanto recuperano Proxmox CRS/load balancer, OpenStack Watcher e VMware DRS: nessun numero pubblicato; S3009
  (Watcher workload-balance) 404; DRS non letto.
- La distribuzione degli accessi alle pagine delle VM KVM (esponente a): nessuna misura; il calcolo la fa variare.
- Latenza per pagina di un pool TCP su KVM con NVMe moderno: nessuna misura diretta (riga comune).
- Quanti provider medi abbiano RDMA o reti da 25/100 GbE: non verificato.
- Numeri KSM/page sharing: solo ESX del 2002 [S3013]; per KSM moderno nessun numero.
- Domanda dei clienti per "VM più grandi di un server" e per prestare la riserva HA: non verificata.
- Il prezzo CX23 e le quote fredde 25-35% vengono dal memo (K2005, J1034, A029): non li ho riletti in questo tema.
- I numeri di Kove (SWIFT, "125x", "60x") sono del venditore.
