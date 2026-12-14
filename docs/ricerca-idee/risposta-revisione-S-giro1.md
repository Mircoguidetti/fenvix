# Risposta alla revisione esterna S1, S2, S3 - giro 1

Data: 14/12/2026. Autore delle schede S1, S2, S3. Revisione a cui rispondo: `revisione-S-giro1.md`.
Nessun commit fatto da me.

Metodo: per ogni rilievo ho prima cercato prove che fosse sbagliato (fonti riaperte, contesto riletto, nuove fonti
scaricate con `strumenti/prendi.py`, ID S4001-S4018). Ho dato ragione al revisore solo con la prova in mano.

## 0. Riepilogo

| | Accettati | Accettati in parte | Respinti |
|---|---|---|---|
| Rilievi principali (21: S3-1...S3-9, S2-1...S2-6, S1-1...S1-6) | 17 | 4 (S3-8, S2-4, S1-1, S1-2) | 0 |
| Punti singoli dentro i gruppi bassi S2-6 (6) e S1-6 (5) | 9 | 1 (S2-6 skysilk) | **1 (S1-6 Infiniswap 0,94×)** |

Come cambiano i verdetti:
- **S1** "debole, non scartato": **invariato**. Motivi aggiornati: Kove vuole InfiniBand ma ha un cliente grande
  (SWIFT); TidalScale comprata da HPE; i brevetti Kove ora letti (rischio aperto, anche per il candidato 1); il
  kernel aggiunge un livello di swap "rete" (difendibilità più bassa); il test va fatto a 4 KiB, 64 KiB e 2 MiB.
- **S2** "fattibile con condizioni": **invariato**. "Non più economico" diventa "costa tra 0 e il costo dell'NVMe, la
  differenza è trascurabile". "Su TCP nessuna prova" diventa "**dipende da una misura**: fonti da ~11 a ~500 µs".
- **S3** "il pool aggiunge POCO": **cambiato in "dipende da due misure"** (latenza per pagina su KVM; RAM bloccata
  reale in un provider medio). Con TCP del kernel il pool aggiunge 0; con TCP fuori dal kernel da +1,3% a +26% dei
  GB dei livelli (calcolo nuovo, due modi). Nessuna idea chiusa.

File nuovi o cambiati: le tre schede; `calcoli/S3_latenza_tcp.py` e `.awk` (+ `.out`, `_awk.out`);
`calcoli/S2_costo_gb_mese_hetzner.awk` (+ `.out`); `calcoli/S2_costo_gb_mese.py` (riga "RDMA già presente");
`calcoli/S1_blocchi_rete_vs_nvme.py` e `.awk` (+ uscite); `calcoli/S3_pool_vs_tiering.py`/`.awk` (solo etichetta
"TCP lenta (ipotesi)"); fonti S4001-S4018 (S4013 non usato).

---

## 1. Rilievi su S3

### S3-1 (alto) Pond citato a metà - **ACCETTATO**
- Difesa cercata: Pond dice davvero "oversubscribing cores enables more memory to be rented" (S3001 r.128-129); e
  la ragione che dà ("only applies to a subset of VMs") nei VPS a CPU condivisa pesa meno, perché lì tutte le VM
  condividono i core. Ma è una mia deduzione senza misura, e la frase dopo dice il contrario della mia conclusione.
- Prova: S3001 r.129-132 "cannot address memory stranding"; r.167-168 "clusters that enable oversubscription and
  still show significant memory stranding"; S1003 (v4) r.194-199 stesso senso.
- Correzione: S3 sez. 1 e 2 ora dicono "fonti in contraddizione: Pond (misure) no, Coach (simulazione) in parte";
  tolto "toglie davvero"; la mia deduzione sui VPS è scritta come deduzione.

### S3-2 (alto) "+0 GB su TCP" era un'ipotesi; fonti sulla latenza in contraddizione - **ACCETTATO**
- Difesa cercata: S3016 stessa scrive che il TCP "adds hundreds of microseconds of round-trip time (RTT), often
  exceeding SSD access latency" (r.33-34); il risultato REMON (r.890-892) è su DuckDB con pagine da 256 KB, 10 GbE
  contro un SSD SATA da 0,53 GB/s (r.76, r.505-510): un caso di banda, non di latenza per pagina. Questo limita la
  portata di REMON, ma non salva lo "0": era scritto a mano nei due programmi (`pool_tcp = 0.0`, `d = 0`).
- Prova nuova che rafforza il rilievo: la fonte primaria del "+10 µs" di S2009 è AIFM [26] (S4017): TCP **in user
  space** (DPDK) legge 4 KiB remoti in 10,9 µs al p90 contro 6,9 µs di RDMA (S4017 r.877-887), sotto la lettura NVMe.
- Correzione: nuovo calcolo `S3_latenza_tcp.py` (formula) e `S3_latenza_tcp.awk` (simulazione a blocchi, server per
  server), latenza X da 4,3 a 500 µs. Punto di pareggio: il pool aggiunge solo se X < 25 µs (lettura NVMe; 10-40 con
  altri NVMe). Risultato (a=1, NVMe 43,2 µs): X ≥ 25 µs → 0; X = 10,9 µs → da +265 GB (VPS, ipotesi) a +1.650 GB
  (core dedicati). I due modi coincidono (scarto massimo 3 GB). Aggiunto REMON con le sue condizioni. Nei vecchi
  programmi la colonna ora si chiama "TCP lenta (ipotesi)". Verdetto S3 riscritto (sez. 8).

### S3-3 (medio) Default OpenStack 16:1 superato - **ACCETTATO**
- Difesa cercata: S3006 dice davvero 16:1 e 1,5:1 (r.65-88), ma è la pagina di architettura del 2022.
- Prova: R1001 r.404-407 e r.508-511: dal 2023.1 i default iniziali sono RAM 1,0 e CPU 4,0.
- Correzione: S3 cita 4:1 / 1:1 dal 2023.1 e "rapporto vero dei provider medi non noto". Il conto semplice non cambia
  (con 4:1 e 2 GB/vCPU la RAM bloccata resta 0%), ma ora è scritto.

### S3-4 (medio) Coach: simulazione presentata come misura; p da un'altra grandezza - **ACCETTATO**
- Difesa cercata: anche la "misura" di base di Coach (18%) è calcolata così; non c'è una versione misurata.
- Prova: S3010 r.207-212 ("hypothetical VMs ... 4GB/core"), r.295-297 ("hypothetical impact"); r.227 e r.281
  ("percentage of time each resource is the bottleneck").
- Correzione: in tabella una colonna "Tipo" (misura / simulazione); p dichiarato "quota di tempo usata come quota di
  server: ipotesi" in sez. 6.1 e nei commenti di `S3_latenza_tcp.py`.

### S3-5 (medio) Pond versione vecchia - **ACCETTATO**
- Prova: S1003 (v4, 21/10/2022) r.317-318 "3-27% ... at the 95th percentile, with some outliers at 36%";
  r.1292-1296 "7% ... 3.5%". S3001 è la v2 (5/3/2022).
- Correzione: S3 usa la v4 ovunque (tabella sez. 1, punto 3 del diavolo), con la v2 solo come nota.

### S3-6 (medio) Caso forum letto al contrario - **ACCETTATO**
- Difesa cercata: l'autore scrive davvero "CPU load is very low" (S3018 r.49).
- Prova: una risposta spiega che la RAM è cache dentro le VM e nello ZFS ARC (r.72); l'autore stesso con htop:
  "about half for actual 'something' and the rest is cache" e "filling it with cache appears to be correct" (r.95-98).
- Correzione: caso tolto, con la spiegazione.

### S3-7 (medio) RAM bloccata fissa dopo i livelli - **ACCETTATO**
- Difesa cercata: nella stessa riga di Coach (S3010 r.308-311) la quota di tempo in cui la RAM è il collo di
  bottiglia **scende** da 49% a 23%: l'offerta del pool triplica, ma la domanda si dimezza. Il revisore non lo dice.
  Questo non respinge il rilievo, ne misura l'effetto.
- Correzione: `S3_latenza_tcp` ha due scenari "dopo i livelli": Azure da Coach CPU+Mem (p 0,23, s0 24%) e VPS con s0 ×3
  e p /2 (ipotesi). Effetto misurato dal calcolo: Azure, X = 10,9 µs, da +1.237 a +1.308 GB (offerta ×3, GB +6%);
  VPS ipotesi da +265 a +762 GB. La parte 1 (vecchi programmi) è dichiarata "limite basso".

### S3-8 (medio) Kove "senza hardware speciale" - **ACCETTATO IN PARTE**
- Difesa (con prova nuova, sito Kove ora aperto): la frase è del venditore e vale per i server: "you do not need to
  purchase new or specialized servers or appliances" (S4005 r.121-122), "any unmodified ... COTS hardware" (r.34).
- Ma il revisore ha ragione sulla rete: "data plane over InfiniBand", "you just need an RDMA compatible technology"
  (S4002 r.58, r.70; S4005 r.118); il modulo di contatto chiede "Does your company use InfiniBand?" (S4001 r.143).
- Correzione: S3 dice "server normali ma dati su InfiniBand (RDMA), RoCE in prova [S4010 r.95]", allineato a S1.

### S3-9 (basso) "(A) e (B) uguali con u = 1" - **ACCETTATO**
- Prova: `S3_pool_vs_tiering.out`, core dedicati, k=35%, u=1, b=0,5: livelli 7.995, pool da solo 4.608 GB.
- Correzione: "solo con u = 1 e b = 0", con l'esempio.

---

## 2. Rilievi su S2

### S2-1 (alto) "Non può costare meno dell'NVMe" contraddetto dalla tabella - **ACCETTATO**
- Difesa cercata: nessuna. La riga (c1) EC 1,25x vale 0,0000 nell'uscita del .py.
- Correzione: S2 sez. 1 e 6: "costa tra 0 e il costo dell'NVMe; differenza al massimo 0,035-0,08 €/GB-mese,
  trascurabile rispetto alla DRAM; il pool non si giustifica col risparmio sul disco".

### S2-2 (alto) Costo RDMA contro la condizione 1 - **ACCETTATO**
- Correzione: nuova riga nel .py e nella tabella: "RDMA già presente (già pagato): 0 €/GB-mese"; frase "il confronto
  di costo dipende da chi paga la rete".

### S2-3 (alto) Latenza TCP: fonti in contraddizione; contraddizione con S3 - **ACCETTATO**
- Prova in più: S2009 r.367-368 cita [26, 30]; [26] è AIFM (S2009 r.710 e bibliografia). Ho scaricato AIFM (S4017):
  il TCP è uno stack DPDK in user space (r.604-610), 4 KiB in 10,9 µs al p90 (r.887). Quindi il "+10 µs" è di seconda
  mano e vale per TCP fuori dal kernel, non per il TCP del kernel.
- Correzione (regola 6): **la stessa riga** in S2 (sez. 1) e in S3 (sez. 3, punto 2), con gli stessi numeri e le
  stesse fonti: RDMA 4-5 µs; TCP user space 10,9 µs; TCP del kernel +51 µs (con salto memcached); 155 µs RTT (banco
  2013); "hundreds of µs"; ~500 µs; "millisecond-scale" (venditore). Intervallo dichiarato: da ~11 a ~500 µs,
  soglia 20-25 µs, serve il test. S1 sez. 3 rimanda alla stessa riga.

### S2-4 (medio) Memtrade: condizioni non dette - **ACCETTATO IN PARTE**
- Respinto un pezzo: "contro una base non chiarita (SSD o HDD)". Nella stessa sezione dei risultati la didascalia
  della figura dei benefici dice "Without Memtrade, remote requests are served from SSD" (S2008 r.831). La frase
  sullo swap non lo ripete, ma la base della sezione è l'SSD.
- Accettato il resto: Xen 4.9.2, SSD SATA Intel DC S3520 (r.636-641), "fully-secure", "built on top of Infiniswap"
  (r.955-961), costi di cifratura e integrità (r.842-850), 0,95× in un caso.
- Correzione: nuova sez. 3.6 in S2 "La misura Memtrade, con le sue condizioni"; S1 e S3 aggiornati.

### S2-5 (medio) Il secondo modo non era indipendente - **ACCETTATO**
- Correzione: `S2_costo_gb_mese.awk` è ora dichiarato "controllo aritmetico". Nuovo secondo modo
  `S2_costo_gb_mese_hetzner.awk`: altra fonte di prezzo (affitto mensile Hetzner dei componenti in più, aggiornato
  1/12/2026, S4018), niente ammortamento né cambio, conto per host con moduli interi, rete 25 GbE 2026 al posto di
  RDMA Hydra 2022. Risultati: NVMe 0,057-0,080 €/GB-mese, DRAM DDR5 1,86, rapporto 28× (metodo 1: 37×), pareggio
  rete nuova = NVMe a 351-491 GB per host (metodo 1: 644-1.073). Le conclusioni coincidono; le cifre no, come atteso
  da due fonti diverse.

### S2-6 (basso) Imprecisioni
- Canvas "solo con driver Mellanox" - **accettato**: S2007 r.58-59 dice "Linux 5.5, the latest kernel version
  compatible with Mellanox's latest driver ... for our InfiniBand card". Corretto.
- "Riavvii programmati più frequenti" - **accettato**: S2006 r.50-56 dice "many ... planned ... However, many ...
  unpredictable". Corretto.
- "NVMe, page fault major 57-60 µs" - **accettato**: S2014 r.583-585 dice "SSD". Riga ora "SSD (tipo non indicato)".
- "Hydra 90% con la copia su SSD" - **accettato**: S2002 r.155-157 "disk-based fault-tolerance". Ora "copia su disco".
- "Hetzner senza RDMA" - **accettato**: S2019 r.107-121 non ne parla. Ora "di RDMA il thread non parla".
- "Un hosting (skysilk)" - **accettato in parte**: la firma del messaggio è "www.skysilk.com" (S2013 r.460), quindi
  il legame con quell'azienda è nella fonte; che sia un hosting resta una mia deduzione. Scritto così.

---

## 3. Rilievi su S1

### S1-1 (medio) "Quattro aziende sparite" - **ACCETTATO IN PARTE**
- Accettato: S1004 r.47 dice "those other three ... are all gone"; citare S1004 per "quattro" era sbagliato, e
  "quattro tentativi finanziati sono finiti male" non è provato.
- Respinto un pezzo, con prova nuova: che TidalScale sia stata comprata da HPE ora è verificato con due fonti
  (S4014 r.53-54, pagina MIT CSAIL: "TidalScale was a startup aquired by HPE in December 2022", "sold to HPE Dec.
  2022"; S4015 r.137, ITPro: "HPE acquired TidalScale in December 2022"). Data: **dicembre 2022**, non 2023. Comunicato
  HPE e condizioni non trovati.
- Correzione: "tre 'all gone' [S1004]; TidalScale comprata da HPE (dic. 2022) [S4014, S4015], uscita per acquisizione
  a condizioni non note"; tolto "finiti male".

### S1-2 (medio) Kove: cliente omesso, componente senza fonte - **ACCETTATO IN PARTE**
- Accettato: Swift è un cliente dichiarato (A012 r.174-176) e il sito lo conferma con un caso di studio (S4001
  r.81-113) e una "partnership" dal 2021 (S4008 r.89). Aggiunto anche Argonne (S4001 r.60-64). Numeri del venditore.
- Respinto un pezzo, con prova nuova: "XPD" esiste: "our XPD® Software that converts servers into memory targets"
  (S4005 r.40, FAQ Kove). Al momento del giro 1 la fonte non era tra i miei file, quindi il rilievo era giusto allora;
  ora la citazione c'è.

### S1-3 (medio) "RAM ferma 25-60%" mescola bloccata e inattiva - **ACCETTATO**
- Correzione: S1 separa RAM bloccata (prestabile, 3-27% al p95, S1003 r.317-318) da RAM inattiva (32-60%, la
  prendono i livelli) e riserva HA; corretta anche la sintesi.

### S1-4 (medio) TCP "3,79 µs" senza contesto - **ACCETTATO**
- Prova: S1006 r.759-790 "TCP/IP in hardware", letture da 64 B, "only include data path latency".
- Correzione: scritto in S1 sez. 3, più il dato AIFM (TCP software in user space, 4 KiB, 10,9 µs).

### S1-5 (medio) I blocchi da 2 MB favoriscono l'NVMe - **ACCETTATO**
- Verificato con un programma mio, in due modi (`calcoli/S1_blocchi_rete_vs_nvme.py`: tempo per blocco;
  `.awk`: banda di pareggio): 2 MiB in 1,68 ms a 10 GbE, 0,67 ms a 25 GbE; NVMe 0,37-0,42 ms; pareggio da 41-52
  Gbit/s. A 4 KiB conta la latenza fissa (pareggio se sotto ~25 µs). Coincide con il conto del revisore.
- Difesa parziale: S1026 r.662-663 dice anche che il fault da 2 MB porta 512 volte i dati; per pagina di dati è più
  economico. Ma non cambia il confronto con l'NVMe.
- Correzione: "modo diverso" ora con blocchi 4-64 KiB su 10-25 GbE; test a 4 KiB, 64 KiB e 2 MiB.

### S1-6 (basso) Imprecisioni
- Pond "adds microseconds" riferito allo swap - **accettato**: S1003 r.29-31 parla della compressione a livello di
  processo. Corretto.
- "Lo staff Proxmox dice che non c'è niente" - **accettato**: S1013 r.60-73, la domanda era unire CPU e RAM in una VM.
  Corretto in tabella e nel difensore.
- **"Infiniswap batte il disco di 4x-15,4x: in un caso è peggio del disco (0,94x)" - RESPINTO.** La frase completa è
  "improve between 4× (0.94×) to 15.4× (7.8×) over disk (Mellanox nbdX)" (S2001 r.82-84; uguale a r.287 e r.748):
  i numeri tra parentesi sono contro nbdX (swap remoto Mellanox su RDMA), quelli fuori contro il disco. Contro il disco
  Infiniswap è sempre meglio (4-15,4×). Ho aggiunto in S1 anche il confronto con nbdX (0,94-7,8×) per chiarezza.
- MemExchange 73 µs - **accettato**: S1020 r.508-511 "additional full Memcached hop"; SET TCP 21 contro RXE 26 µs
  (r.513-514). Scritto.
- Swap su NBD/NFS "non verificato" - **accettato**: R1006 r.59-61 e r.109-115. Ora in tabella con Swap Tiers e
  swap_ops.

---

## 4. Cose mancanti indicate dal revisore

1. **Swap Tiers (R1005)** - aggiunto in S1 (tabella, diavolo punto 6, difensore punto 5) e in S2 (nuova sez. 3.3).
   Cosa significa: per la fattibilità un livello "Network" per cgroup (cioè per VM) arriva gratis e si prova già con
   NBD; ma NBD usa il TCP del kernel, che le misure danno sopra la soglia di 20-25 µs; lo spostamento tra livelli non è
   ancora definito (R1005 r.176-188); la fusione non è verificata. Per la difendibilità: più bassa.
2. **swap_ops (R1006)** - aggiunto negli stessi punti: interfaccia comune per i backend, forse in 7.3 (r.156-161).
3. **REMOP/REMON (S3016 r.890-892)** - aggiunto in S3 con le sue condizioni (DuckDB, 256 KB, SATA, banda).
4. **TidalScale-HPE** - verificato (dic. 2022), vedi S1-1.
5. **Prodotti TCP per KVM** - neanche io ne trovo. Resta "non trovato".
6. **Brevetti Kove, kove.com, memverge** - fatti nel giro 2:
   - kove.com: 8 pagine lette (S4001, S4002, S4005-S4010). Kove: server normali, dati su InfiniBand, RoCE in prova;
     clienti SWIFT e Argonne (venditore); fa "VM più grande dell'hypervisor"; prezzo non pubblico.
   - memverge.ai (S4003): oggi memoria per agenti AI; Memory Machine X per CXL ancora nel menu.
   - patents.google.com: ancora 503. Presi i PDF USPTO (S4004 US 10,372,335 B2; S4011 US 11,379,131 B2): sono
     immagini, rivendicazioni lette a vista e trascritte in fondo ai due file; testo della domanda in S4012.
     Cosa coprono (lettura mia, non parere legale): le indipendenti 1, 13, 23 del '335 e 1, 7, 17 del '131 richiedono
     un accesso fatto dalla **scheda di rete** del server che presta (tipo RDMA, registrazione della memoria sulla
     scheda): un pool TCP con copia fatta dal software sembra fuori, uno su RoCE no. Le rivendicazioni 18-19 del '335
     **non** chiedono RDMA: descrivono il paging di memoria "backed by a file" con dirty tracking e svuotamento TLB, la
     18 per una "virtualization instance": rischio da guardare anche per il candidato 1. Kove ha vinto 525 M$ contro
     AWS nel 2024 (altri brevetti) [S4008 r.91, S4016]. Stato legale e arte anteriore: non verificati.

## 5. Contraddizioni tra le schede (tabella del revisore)

| Punto | Ora |
|---|---|
| Latenza TCP per pagina | Una sola riga comune in S2 e S3 (S1 rimanda): da ~11 a ~500 µs, soglia 20-25 µs, serve il test |
| Kove vuole hardware? | Tutte e tre: server normali, dati su InfiniBand (RDMA), RoCE in prova |
| Pond risparmio | v4 in S1 e S3: 7% DRAM, 3,5% costo; stranding 3-27% al p95 |
| RAM prestabile | Distinzione bloccata / inattiva in S1, S2 (3.7) e S3 |
| Oversubscription | S3: fonti in contraddizione (Pond no, Coach in parte) |

## 6. Cosa resta aperto (non verificato)

- Nessuna misura diretta di latenza per pagina di un pool TCP su KVM con NVMe moderno (serve il test di S1, solo con
  il "sì" di Mirko).
- RAM bloccata reale in un provider medio.
- Distribuzione degli accessi alle pagine delle VM (esponente a del modello S3): il calcolo la fa variare, cambia i
  risultati di pochi punti percentuali.
- Stato legale e arte anteriore dei brevetti Kove; trascrizione delle rivendicazioni fatta a vista.
- Fusione nel kernel di Swap Tiers e swap_ops.
