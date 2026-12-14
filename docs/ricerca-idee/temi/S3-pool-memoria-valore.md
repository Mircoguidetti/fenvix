# S3 - Pool di memoria tra server (solo software): valore per il cliente e alternative gratuite

Data: 14/12/2026. Ricercatore tema S3. Ruolo: prima avvocato del diavolo, poi difensore.

**Pagine lette per intero (17):** S3001 (Pond, Azure), S3002 (Memtrade), S3003 (sfide della memoria disaggregata),
S3004 (Proxmox VE HA/CRS, manuale 9.3), S3005 (forum Proxmox, Dynamic Load/auto-rebalance), S3006 (OpenStack,
overcommit), S3007 (Watcher, elenco strategie), S3008 (Watcher, VM Workload Consolidation), S3010 (Coach, Azure),
S3012 (Octopus, pod CXL), S3013 (VMware ESX, Waldspurger 2002), S3014 (KSM, documentazione kernel), S3015 (FluidMem),
S3016 (REMOP, memoria remota su TCP), S3017 (forum Proxmox, costo DRAM e HA), S3018 (forum Proxmox, capacità nodo),
S3019 (traccia Alibaba, cluster co-locato).
**Totale tentate: 19. Bloccate: 2** - S3009 (Watcher workload-balance, HTTP 404); S3011 (Kove, redirect a kove.com:
bloccata (rete)). Testi in `docs/ricerca-idee/fonti/S30NN-*.txt`.
**Calcolo:** `calcoli/S3_pool_vs_tiering.py` (formula sul totale, uscita `S3_pool_vs_tiering.out`), rifatto in
`calcoli/S3_pool_vs_tiering.awk` (server per server, uscita `S3_pool_vs_tiering_awk.out`): 48 righe su 48 uguali.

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

### Iperscalatori (misure)

| Dato | Valore | Fonte |
|---|---|---|
| Azure, 100 cluster, 75 giorni: RAM bloccata in produzione | 3-16%, alcuni cluster 30%; fino al 25% "in ogni momento" nei cluster molto pieni | [S3001 r.14-20, r.267] |
| Azure: con il 75% dei core affittati | circa 6% bloccata; oltre 10% a circa 85% | [S3001] |
| Azure, >1 milione di VM, 10 cluster (Coach, 2024): senza oversubscription | RAM bloccata 18%; la CPU blocca le VM nuove nel 69% dei casi, la RAM nel 29% | [S3010 r.218, r.307] |
| Azure Coach, CPU oversubscribed | RAM bloccata scende all'8%; il collo di bottiglia passa alla RAM (29% → 49%) | [S3010 r.300-307] |
| Azure Coach, CPU + RAM oversubscribed | RAM bloccata sale al 24% | [S3010 r.308-311] |
| Azure: VM che non toccano metà della RAM affittata | circa 50% delle VM ("frigid") | [S3001 r.44, r.88-89] |
| Google, Alibaba, Meta: RAM usata sul cluster | 40-60%; Google fino al 61% della RAM allocata inattiva; Alibaba almeno 30% sempre libera | [S3002 r.38, r.201]; [S3003] |
| Alibaba, 1.313 macchine, 12 ore | RAM più usata della CPU: memoria sopra 50% per oltre il 55% del tempo; CPU 10-30% per oltre l'80% del tempo; circa 60% dei container con CPU sotto l'1% | [S3019] |

Attenzione: RAM "inutilizzata" (Google, Alibaba, Memtrade) **non** è RAM bloccata. È RAM affittata ma non toccata:
la recupera la memoria a livelli (candidato 1), non un pool. RAM bloccata è solo quella **non affittata** per
mancanza di core.

### Provider medi KVM (nessuna misura pubblica trovata)

- Non ho trovato nessuna misura di RAM bloccata in un provider medio. **Non verificato.**
- Indizi: OpenStack di default divide la CPU 16:1 e la RAM 1,5:1 [S3006 r.65-88] → la CPU si condivide molto più
  della RAM, quindi di solito finisce prima la RAM [deduzione]. Pond stesso dice che l'oversubscription dei core
  lascia affittare più RAM [S3001 r.127-130] e Coach misura il calo da 18% a 8% [S3010].
- Caso forum (uno solo, aneddoto): cluster Proxmox da 3 nodi da 128 GB, RAM al 96%, "CPU load is very low" [S3018].
- Conto semplice (programma, sezione finale dell'uscita): host 512 GB, 128 thread, listino 2 GB per vCPU (Hetzner
  CX23, 2 vCPU/4 GB, dal memo): con CPU 1:1 (core dedicati) resta bloccato il 50% della RAM; con CPU 2:1 o più, 0%.
  Con 4 GB per vCPU, 0% anche a 1:1. [deduzione; non è una misura: ignora il mix delle VM, che in Azure lascia 8%
  bloccato anche con CPU condivisa]
- Conclusione: **la RAM bloccata è un problema di chi vende core dedicati** (Azure, linee "dedicated vCPU"). Nel VPS
  a CPU condivisa, che è il cuore del cliente, è probabilmente bassa (ipotesi del calcolo: 1,6%, non verificata).

---

## 2. Alternative gratuite o già pronte, e quanto recuperano

| Alternativa | Cosa fa | Quanto recupera (misure pubbliche) | Risolve la RAM bloccata? |
|---|---|---|---|
| Proxmox VE 9.3 CRS + load balancer | Migra VM per bilanciare carico nodo = media di CPU e RAM; soglia sbilanciamento 30% | **Nessun numero pubblicato.** Solo VM in HA (serve storage condiviso, ≥3 nodi) [S3004 r.1494-1503]; le VM non-HA contano nello sbilanciamento ma non si spostano [S3005 r.126] | No in modo mirato: bilancia carico, non accoppia "nodo senza core" con "nodo senza RAM" [deduzione]. 80/20 vale come 20/80 [S3004] |
| OpenStack Watcher | Strategie: VM Workload Consolidation, Workload Balance, Stabilization, Node Resource Consolidation [S3007] | **Nessun numero pubblicato**; indicatore = nodi liberati [S3008] | Consolidamento sulla CPU misurata, first-fit [S3008]: libera nodi, non la RAM bloccata [deduzione] |
| VMware DRS | Bilanciamento a pagamento | Non letto (nessuna pagina su host permessi). **Non verificato** | - |
| Oversubscription CPU | Vende più vCPU dei core | Azure: RAM bloccata 18% → 8% [S3010] | **Sì, in gran parte**, ed è già la norma nel VPS [S3006] |
| Coach (oversubscription CPU+RAM a tempo) | VM con parte garantita + parte condivisa | "fino a ~26% VM in più" [S3010 r.41]; numero di Azure su sé stessa | Sposta il problema: RAM bloccata sale al 24% [S3010] |
| Ballooning | Toglie RAM non usata alla VM | Costo 1,4-4,4% di prestazioni (2002) [S3013] | No: recupera RAM affittata non usata, non RAM bloccata |
| KSM / page sharing | Fonde pagine uguali | ESX 2002: 32,9% (10 Windows NT), 18,7% (9 Linux), 7,2% (5 Linux) [S3013 r.435-436]; KSM: nessun numero nella doc, può costare memoria e CPU [S3014] | No: stesso discorso |
| Memoria a livelli locale (candidato 1) | Pagine fredde su NVMe | Quota fredda 25-35% (dal memo, J1034/A029) | No (non dà core); ma recupera la RAM affittata e fredda, che è molto più grande |

Risposta alla domanda "il ribilanciamento gratuito risolve lo stranding?": **in parte, non dimostrato.**
- Prova a favore del "sì": nessuna misura. Solo il meccanismo (migrare VM). Proxmox lo fa solo per VM HA.
- Prova a favore del "no": Pond, dopo il miglior scheduler di Azure, misura ancora 3-16% [S3001]; Alibaba vede
  sbilanciamento reale anche se lo scheduler bilancia le prenotazioni [S3019]. Quindi lo scheduler non basta negli
  iperscalatori. Ma quello che **toglie** davvero la RAM bloccata è l'oversubscription della CPU, che è gratis e già
  usata dai VPS.

---

## 3. Avvocato del diavolo: perché il pool non serve

1. **Poca RAM bloccata dove vendiamo.** I grandi numeri (Pond 3-16%, Coach 18%) sono di Azure con core dedicati.
   Con CPU condivisa Azure scende all'8% [S3010]; un VPS medio a 16:1 probabilmente meno (non verificato).
2. **Su rete normale la RAM remota è più lenta del disco locale.** DRAM ~100 ns; SSD 10-40 µs [S3003 r.145] o ~100 µs
   [S3016]; RAM remota su TCP: RTT misurato 155 µs su 10 GbE, ~500 µs come ordine di grandezza [S3016 r.77, r.508];
   RDMA 1-4 µs [S3003 r.143, S3016]. Quindi **con la rete normale una pagina fredda sta meglio sull'NVMe locale
   (candidato 1) che nella RAM di un altro server** [deduzione]. Pond scarta le soluzioni RDMA/page-fault per "troppo
   overhead" [S3001 r.27-29]. Infiniswap può fare peggio del disco locale [S3016].
3. **Anche con hardware dedicato il guadagno è piccolo.** Pool CXL: −9-10% di DRAM = −4-5% del costo server [S3001
   r.48, r.914]; Octopus a 96 server −16% di memoria, netto −3-5,4% del costo server, e i guadagni partono da circa 64
   server [S3012 r.54, r.755]. Questi sono con 200-300 ns, non con 155 µs.
4. **Il costo che il pool evita è piccolissimo.** Il livello NVMe costa circa 0,02-0,035 €/GB-mese contro circa
   1,50 €/GB-mese di prezzo della RAM venduta (calcolo `calcoli/S2_costo_gb_mese.py` di un altro tema; l'ho solo
   eseguito, non l'ho rifatto). Sostituire l'NVMe con RAM altrui fa risparmiare circa il 2% [deduzione].
5. **Le alternative gratuite coprono il resto:** oversubscription CPU (default OpenStack 16:1), migrazioni (Proxmox
   CRS, Watcher), KSM/ballooning. Il rischio sicurezza (RAM di un cliente su un altro server) è aperto [S3003].
6. **Chi lo vende già:** Kove (pagina bloccata; da risultati di ricerca: "nessun hardware speciale", numeri del
   venditore non verificati); MemVerge si è spostata su CXL e AI (solo da risultati di ricerca, non letto).
   FluidMem è un prototipo di ricerca aperto su KVM/OpenStack [S3015].

## 4. Difensore: dove il pool vale qualcosa

1. **I livelli locali fanno crescere la RAM bloccata.** Con CPU+RAM oversubscribed Azure passa da 8% a 24% [S3010
   r.308-311]: dopo il candidato 1 ci sarà più RAM ferma su server senza CPU. Un pool la renderebbe utile.
   Limite: su TCP quella RAM può ospitare solo pagine fredde, che l'NVMe già ospita meglio (punto 2 sopra).
2. **Con RDMA il pool è un livello "tiepido"** tra DRAM e NVMe (1-4 µs contro 10-100 µs): potrebbe spostare fuori
   dalla DRAM più pagine del solo NVMe. Quanto (w nel calcolo) **non è misurato da nessuna fonte che ho letto.**
   Ma RDMA non è "rete normale": servono schede e switch (non verificato quanti provider medi li abbiano).
3. **Linee a core dedicati.** Lì la RAM bloccata è alta (Azure 18% [S3010]; conto semplice: fino al 50% con 2 GB per
   vCPU a 1:1). Un provider medio con molte VM "dedicated vCPU" avrebbe RAM da prestare. Quanti ne esistano: non
   verificato.
4. **VM più grandi di un server.** FluidMem dimostra che si può fare su KVM con userfaultfd e hotplug, integrato in
   OpenStack, senza hardware nuovo; fault remoto 35-86 µs con backend RAMCloud [S3015 r.530-536]. Domanda dei clienti
   VPS per questo: non verificata.
5. **Memtrade**: prestare RAM costa poco a chi la presta (0-2,1%) e accelera chi la usa come cache (1,3-2,8×) [S3002].
   Ma come swap trasparente fa peggio (0,95-2,1×) [S3002]: vale per applicazioni che la usano come cache, non per VM
   qualunque.
6. **Riserva HA.** Un cluster Proxmox da 3 nodi deve poter girare su 2 [S3017, S3018]: RAM tenuta libera per il
   failover. In caso di guasto le VM ripartono dal disco [S3017]. Prestarla in tempi normali è un'idea, ma va
   restituita in fretta e su TCP non batte l'NVMe locale [deduzione]. Manutenzione: Proxmox la gestisce già migrando
   le VM [S3004]; il pool non aggiunge niente di dimostrato.

---

## 5. Chi pagherebbe e quanto

- Il prezzo per GB è lo stesso del candidato 1 (tetto Hetzner CX23 5,99 €/mese per 4 GB = 17,97 €/GB/anno, dal memo
  [K2005]). La RAM in più vendibile vale quanto quella del candidato 1: il problema non è il prezzo, sono **i GB**.
- Pagherebbe chi ha RAM bloccata: provider con core dedicati o CPU 1:1. Chi vende VPS a CPU condivisa ha poca RAM
  bloccata e paga già il candidato 1 per la RAM fredda.
- Valori oltre la RAM bloccata: VM più grandi di un server (domanda non verificata), cache remota per applicazioni
  (Memtrade), meno usura NVMe (non misurata). Nessuno di questi ha un listino o una misura per provider medi.

---

## 6. Il calcolo

**Cosa si conta:** GB di RAM vendibili in più in un anno su un provider da 100 server × 512 GB (51.200 GB), e il loro
valore a listino (tetto), in quattro casi: (A) solo livelli locali; (B) solo pool; (C) livelli + pool su TCP;
(D) livelli + pool su RDMA. Non si conta: DRAM non comprata, NVMe, energia, nostro costo.

**Modello:** quota p di server limitati dalla RAM (CPU libera), il resto limitati dalla CPU con RAM bloccata; media
bloccata s0. (A) = p × 51.200 × k/(1−k) × u (formula del calcolo R1 del memo, solo sui server con CPU libera).
(B) = min(RAM bloccata × (1−b), domanda fredda). (C) = 0 perché la RAM remota TCP è più lenta dell'NVMe [deduzione].
(D) = min(RAM bloccata × (1−b), p × 51.200 × w × u).

**Ipotesi:** k = 25-35% (memo); Azure CPU condivisa p = 0,49, s0 = 8% [S3010]; Azure core dedicati p = 0,29, s0 = 18%
[S3010]; VPS medio p = 0,90, s0 = 1,6% (**ipotesi**: 10% di server limitati dalla CPU con lo stesso 15,7% bloccato di
Azure); u = 1 o 0,5 (quota delle VM in più che la CPU regge); b = 0 o 0,5 (quota recuperata da migrazioni gratuite,
**nessuna misura**); w = 5% o 10% (pagine tiepide, **nessuna misura**).

**Risultati (caso k = 30%, u = 1, b = 0, w = 10%; i due programmi danno gli stessi numeri):**

| Scenario | (A) solo livelli | RAM bloccata | (B) solo pool | (C) livelli + pool TCP | (D) livelli + pool RDMA |
|---|---|---|---|---|---|
| VPS medio, CPU condivisa (ipotesi) | +19.749 GB = 354.882 €/anno | 819 GB | +819 GB | **+0 GB** | +819 GB = 14.721 €/anno (a noi 25%: 3.680) |
| Azure, CPU condivisa | +10.752 GB = 193.213 €/anno | 4.096 GB | +4.096 GB | **+0 GB** | +2.509 GB = 45.083 €/anno (a noi 11.271) |

Su tutte le 48 combinazioni (uscita completa nei file `.out`): (C) è sempre 0; (D) aggiunge dal +1,7% al +30% di (A),
cioè da circa 6.700 a 45.000 €/anno di tetto per 100 server (a noi 1.668-11.271 €/anno). Per i core dedicati (A) e (B), con u = 1,
sono uguali (4.949-7.995 GB): lì il pool da solo vale quanto i livelli, ma la CPU è il limite e (A) si vende solo
sul 29% dei server.

Verifica in un secondo modo: `S3_pool_vs_tiering.awk` conta server per server (assegna la RAM bloccata a ciascun
server e la presta a uno a uno); confronto automatico: 48 righe su 48 uguali (scarto ≤ 1 GB).

---

## 7. Scheda

- **(1) Chi lo vende già:** Kove (SDM, "senza hardware speciale", numeri del venditore, pagina bloccata); MemVerge
  (ora CXL/AI, da risultati di ricerca); prototipi aperti (FluidMem [S3015], Infiniswap, Memtrade [S3002], REMOP
  [S3016]). Iperscalatori: Pond/Octopus su CXL, hardware [S3001, S3012].
- **(2) Clienti che lo fanno in casa:** Azure (Pond, Coach) e Alibaba/Google con scheduler propri [S3001, S3010,
  S3019]; provider medi: nessuna prova.
- **(3) Chi paga e quanto:** stesso prezzo per GB del candidato 1; GB in più su TCP oltre i livelli = 0; con RDMA
  1.668-11.271 €/anno a noi per 100 server (tetto, ipotesi w non misurata).
- **(4) Difendibile:** debole. Il codice di base esiste in ricerca aperta (FluidMem, Infiniswap); il valore dipende
  da RDMA, che non è "solo software".
- **Modo diverso che vale di più:** usare il pool solo come **modulo** del candidato 1 per due casi: linee a core
  dedicati (molta RAM bloccata) e cluster con RDMA già installato; oppure "VM più grande di un server" se si trova
  domanda.

---

## 8. Verdetto: il pool aggiunge **POCO** oltre la memoria a livelli locale

Motivo, con i numeri:
1. Su rete normale (TCP) la RAM remota (155-500 µs [S3016]) è più lenta dell'NVMe locale (10-100 µs [S3003, S3016]):
   le pagine fredde stanno meglio sull'NVMe. GB in più oltre i livelli: **0** [calcolo, deduzione].
2. La RAM bloccata è alta dove i core sono dedicati (Azure 18% [S3010]) e bassa con CPU condivisa (8% [S3010]); i VPS
   medi condividono la CPU (default 16:1 [S3006]). Nel caso VPS medio ipotizzato: 819 GB bloccati contro 19.749 GB
   recuperati dai livelli.
3. Con RDMA il pool aggiunge dal +1,7% al +30% dei livelli, ma serve hardware di rete e la quota "tiepida" non è
   misurata.

Non è un "no": il pool vale in tre nicchie (core dedicati, RDMA già presente, VM più grandi di un server) e la RAM
bloccata cresce dopo i livelli (Azure 8% → 24% [S3010]). Non chiude il candidato 1, che resta il prodotto principale.

---

## Cosa non ho potuto verificare

- RAM bloccata misurata in un provider medio KVM (Proxmox, OpenStack, VPS): nessuna fonte pubblica trovata. Il caso
  "VPS medio" (p = 0,90, s0 = 1,6%) è un'ipotesi mia.
- Quanto recuperano Proxmox CRS/load balancer, OpenStack Watcher e VMware DRS: nessun numero pubblicato; S3009
  (Watcher workload-balance) 404; DRS non letto.
- Kove: pagina bloccata (rete); solo affermazioni del venditore dai risultati di ricerca.
- MemVerge "spostata su CXL/AI": solo da risultati di ricerca, nessuna pagina letta.
- La quota w di pagine "tiepide" che RDMA potrebbe ospitare e l'NVMe no: nessuna misura.
- Quanti provider medi abbiano RDMA o reti da 25/100 GbE: non verificato.
- La latenza TCP misurata (155 µs) è di un banco di prova di ricerca su 10 GbE [S3016], non di un provider.
- Numeri KSM/page sharing: solo ESX del 2002 [S3013]; per KSM moderno nessun numero.
- Domanda dei clienti per "VM più grandi di un server" e per prestare la riserva HA: non verificata.
- Il prezzo CX23 e le quote fredde 25-35% vengono dal memo (K2005, J1034, A029): non li ho riletti in questo tema.
- Il calcolo S2 (costo NVMe per GB-mese) è di un altro tema: l'ho eseguito, non rifatto.
