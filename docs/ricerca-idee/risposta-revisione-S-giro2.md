# Risposta alla revisione esterna S1, S2, S3 - giro 2

Data: 14/12/2026. Autore delle schede S1, S2, S3. Revisione a cui rispondo: `revisione-S-giro2.md`.
Nessun commit fatto da me.

Metodo: per ogni rilievo ho prima cercato prove che fosse sbagliato (fonti riaperte, nuove fonti scaricate con
`strumenti/prendi.py`, ID S5001-S5007; S5001 bloccata, 403) e ho rifatto i calcoli. Ho dato ragione al revisore
solo con la prova in mano, scritta sotto con file e riga.

## 0. Riepilogo

| Rilievo | Esito | In breve |
|---|---|---|
| R-A1 (alto) soglia NVMe 20-25 µs non rappresentativa | **Accettato** (difesa parziale sul lato 6 µs) | D del cliente va da ~5 a ~120 µs; "TCP del kernel ≥ 51 µs" tolto: una fonte nuova misura 12,9 µs senza contesa |
| R-M1 (medio) 10,9 µs AIFM + software dello swap | **Accettato** | scritto come limite alto; aggiunto il percorso intero misurato (FluidMem) nel calcolo. Novità: con NVMe comuni anche FluidMem batte l'NVMe |
| R-M2 (medio) pareggio 25 µs per costruzione | **Accettato** | tolta la scorciatoia dai programmi; pareggio cercato (bisezione / scansione); scritto che con "stesso software" segue dall'ipotesi |
| R-B1 11.271 €/anno | Accettato | 13.060 (parte 2) |
| R-B2 "pochi punti", "un terzo" | Accettato | "fino al 12%", "dal 31% al 44%" (verificato su tutta l'uscita) |
| R-B3 "da 2 a 75 volte" | Accettato | condizione scritta; e con D = 80 il rapporto per i core dedicati scende a ~1,2 |
| R-B4 metodo Hetzner | Accettato | descrizione e righe corrette; uscita identica |
| R-B5 brevetti, definizione larga | Accettato | limite "zero-copy" aggiunto in S1 |
| R-B6 REMON non è TCP in user space | Accettato | REMON = allocatore in user space su TCP del kernel (deduzione con prova); è un caso in cui il TCP del kernel ha battuto un disco SATA |

Verdetti:
- **S1 "debole, non scartato": invariato.** Ma con NVMe comuni l'asticella è più alta (60-120 µs), come dice il
  revisore: l'idea è un po' meno debole di come era scritta; con SSD a bassa latenza resta solo RDMA. Il test
  proposto ora misura anche la lettura dell'NVMe del provider.
- **S2 "fattibile con condizioni": invariato.** La velocità senza RDMA passa da "dipende da una misura" a
  "dipende da tre misure" (D del disco, X della rete, page fault completo). Condizione 1 riscritta.
- **S3: da "dipende da due misure" a "dipende da tre misure"** (aggiunta M3: lettura 4 KiB dell'NVMe del provider).
  Non è un verdetto ritirato: è lo stesso verdetto con una misura in più, come chiede la revisione (sez. 3). I numeri
  nuovi vanno nella direzione **favorevole** all'idea per i provider con NVMe comuni e contraria per quelli con SSD a
  bassa latenza.

File nuovi o cambiati:
- Calcoli nuovi: `calcoli/S3_pareggio_D.py` (metodo 1: integrale + bisezione), `calcoli/S3_pareggio_D.awk` (metodo 2:
  blocchi discreti, server per server, scansione), `calcoli/S3_pareggio_D_confronto.py`; uscite `S3_pareggio_D.out`,
  `S3_pareggio_D_awk.out`, `S3_pareggio_D_confronto.out`.
- Calcoli cambiati: `calcoli/S3_latenza_tcp.py` e `.awk` (tolta la scorciatoia "se L_pool ≥ L_nvme allora 0" e la
  tabella "X* = D" scritta a mano; uscita awk identica byte per byte, uscita py identica nei GB, cambiate solo le righe
  della tabella tolta); `calcoli/S2_costo_gb_mese_hetzner.awk` (solo commenti; uscita identica).
- Fonti nuove: S5002 (Zuo e altri, "Understanding Host Network Stack Latency", SIGCOMM 2026), S5003 (Tom's Hardware,
  Optane P5810X), S5004 (Kioxia CM6/CD6 performance brief), S5005 (StorageReview, Kioxia CD9P-R e altri NVMe Gen5,
  18/6/2026), S5006 (Kioxia XD8, scaricata, senza dato di latenza: non usata), S5007 (documentazione del kernel su
  ublk). S5001 (Intel ARK P5800X): HTTP 403.
- Schede: S1, S2, S3 portate alla versione 3. La "riga comune" sulla latenza è stata riscritta ed è identica in S2 e
  S3 (controllato con `diff`).

---

## 1. R-A1 (alto) - La soglia "lettura NVMe 20-25 µs" non è rappresentativa - **ACCETTATO**

**Difesa cercata.**
- I 25 µs non erano inventati: S2015 dice "state-of-art NVMe SSD with our SPDK-based user-space NVMe driver"
  [S2015 r.602-603] e "local SSD ... cost ... 25µs on average in our environment" [S2015 r.699]; S2003 dà 20 µs
  [S2003 r.85-86]. Ma è un disco scelto da un laboratorio, non quello di un provider medio.
- Il lato basso del revisore (6 µs, SSD di AIFM [S4017 r.219-221]) è un SSD di classe Optane, cioè raro presso i
  provider: AIFM non dice il modello (cercato "Optane", "P4800" nel file: niente); Intel dava "five µs" per il P5810X
  [S5003 r.576] e l'articolo parla di "the deceased Optane division", "could be its last storage device based on the
  3D XPoint memory" [S5003 r.571-574]. Questo pesa contro la rappresentatività del 6 µs. Però esistono ancora NAND
  a bassa latenza: Kioxia CD9P-R legge 4 KiB a coda 1 in circa 30 µs [S5005 r.228], e Kioxia annuncia XL-Flash a
  3 µs (solo titolo letto, [S5003 r.589]: non verificato nel testo). Quindi la difesa limita il caso 6 µs a pochi
  clienti, ma non lo cancella.
- Sul lato alto ho cercato se gli 80 µs del Micron 7450 [R3007 r.169, r.222] fossero un caso isolato. Non lo sono:
  - Kioxia CM6 e CD6: "Read Latency (@QD=1) 90 µs"; generazione precedente 110-120 µs [S5004 r.49, r.70, r.137];
  - prova StorageReview di NVMe Gen5 (2026): "most competing drives, clustered in the 60-90 µs range" a coda 1
    [S5005 r.228].
  Quindi l'asticella vera per un NVMe NAND da datacenter comune è 60-120 µs, non 20-25.
- Sul "≥ 51 µs" del TCP del kernel: S1020 dice "an additional full Memcached hop ... including request parsing, hash
  lookup, slab management" [S1020 r.508-511]. Ho cercato una misura del TCP del kernel da solo. Trovata, e va
  **oltre** il rilievo: Linux, kernel 5.10, scheda ConnectX-7 a 400 Gbit/s, ping-pong di 64 B, 1 thread isolato:
  media 12,9 µs, p99,9 19 µs (11 e 14 µs con busy polling) [S5002 r.125-131, r.205-207, r.324-326]; con 48 thread su
  un core il p99,9 sale a 1.139 µs [S5002 r.326, r.343]. Limiti: 64 B e non 4 KiB, 400 Gbit/s e non 10-25, nessuna
  VM. Ma basta a dire che "≥ 51 µs" come limite basso è sbagliato.

**Prova che il revisore ha ragione:** R3007 r.169 e r.222 (80 µs, mediana, 4 KB, coda 1); S5004 r.49, r.70; S5005
r.228; S5002 r.324-326. E i numeri del suo calcolo `R3_sensibilita_D` li ritrovo con i miei due programmi nuovi
(D = 80: +630 / +574 / +240 GB nel VPS, +6.096 / +5.426 / +1.443 nei core dedicati, uguali nel metodo 1 e entro 4 GB
nel metodo 2).

**Correzione:**
- Riga comune riscritta (S2 sez. 1, S3 fine sez. 3, identica): lato NVMe con D da ~5 a ~120 µs e fonti; lato rete
  con il TCP del kernel a 12,9-19 µs senza contesa e 1.139 µs con contesa; tolto "≥ 51 µs" e "TCP del kernel perde,
  TCP in user space vince".
- Calcolo nuovo con D parametro (regola 3 del compito), tabella dei casi in S3 sez. 6.2: righe D = 25, 80, 6;
  colonne X = 4,3 / 10,9 / 12,9 / 19 / 51 / X ≥ D e FluidMem. Uscita completa (D = 6, 25, 30, 80, 90, 120; S_n =
  18,2 e 9 µs; 5 scenari) in `S3_pareggio_D.out`.
- Misura M3 aggiunta in S3 sez. 8 e nel test di S1: lettura 4 KiB dell'NVMe del provider, a coda 1 e sotto carico.
- S2 condizione 1 riscritta: "rete per pagina più veloce della lettura dell'NVMe del cliente (D, ~5-120 µs)".
- S1 sez. 3, diavolo punto 2, difensore punto 3, esito e sintesi aggiornati.

**Cosa cambia nei risultati (S3, a = 1, S_n = 18,2, GB in più oltre i livelli, 100 server):**

| | VPS medio (ipotesi) | Azure core dedicati |
|---|---|---|
| D = 25, X = 10,9 (giro 2) | +265 | +1.650 |
| D = 80, X = 10,9 (limite alto) | +574 | +5.426 |
| D = 80, X = 51 (limite alto) | +240 | +1.443 |
| D = 80, FluidMem 48,3 µs (indicativo) | +414 | +3.204 |
| D = 6, X = 4,3 (solo RDMA aggiunge) | +57 | +276 |

## 2. R-M1 (medio) - "10,9 µs AIFM + software dello swap": combinazione che non esiste - **ACCETTATO**

**Difesa cercata.**
- Ho cercato un modo per far usare allo swap del kernel un TCP in user space senza userfaultfd: un disco a blocchi in
  user space. ublk esiste nel kernel ("a generic framework for implementing block device logic from userspace", gli
  I/O sono "forwarded to ublk userspace program") [S5007 r.63, r.81]. Ma che lo swap funzioni su ublk **non l'ho
  verificato** (la ricerca non ha dato nulla), e ublk aggiunge il suo software. Quindi non salva l'ipotesi "stesso
  software".
- AIFM conferma il rilievo: il 10,9 µs è "TCP transfer (4KB)" dentro "AIFM total (4KB object)", con "Cold path
  (remote object)" di una libreria [S4017 r.877-887]: nessun page fault.
- Ho però trovato che il confronto con FluidMem, che il revisore usa contro l'ipotesi, dipende anch'esso da D:
  FluidMem 34,9-48,3 µs (caso migliore), 86,2 µs (peggiore) [S3015 r.528-538]; swap su NVMe = S_n + D = 98,2 µs con
  D = 80 (o 89 µs con S_n = 9 [S4017 r.219-222]). Quindi con un NVMe comune **anche il percorso intero misurato su
  KVM batte l'NVMe**; con D = 25 (43,2 µs) lo pareggia o perde, come dice il revisore.

**Prova che il revisore ha ragione:** S4017 r.877-887 (nessun page fault); S3015 r.528-538 (FluidMem); S2015 (userfaultfd
6 → 607 µs da 1 a 128 thread, già in S2). La somma "software dello swap + 10,9" mette insieme due sistemi diversi.

**Correzione:**
- S2 e S3 dicono che il percorso "TCP in user space" per una VM passa da userfaultfd (o da ublk, non verificato) e che
  i risultati "stesso software + X" sono **limiti alti, non stime** (regola 4 del compito): riga comune, S2 sez. 3.4
  e 6, S3 sez. 6.2, 7 e 8.
- Il calcolo nuovo ha due percorsi: P1 "stesso software + X" (limite alto) e P2 "percorso intero misurato" con
  L_pool = 34,9 / 48,3 / 86,2 µs di FluidMem (indicativo, sistemi diversi). Pareggio P2 (due modi): il pool aggiunge
  solo se D > 16,7 / 30,1 / 68,0 µs (S_n 18,2) o D > 25,9 / 39,3 / 77,2 µs (S_n 9).
- "+1,3% / +26%" ora è scritto come limite alto, con accanto i valori FluidMem.

## 3. R-M2 (medio) - Il pareggio 25 µs era una definizione - **ACCETTATO**

**Difesa cercata:** nessuna. In `S3_latenza_tcp.py` (r.76 della versione 2) e `.awk` (r.19) c'era "se L_pool ≥ L_nvme
restituisci 0", e la tabella "D = 10 → X* = 10" era stampata a mano (py r.105-107 della versione 2).

**Correzione (regola 3 del compito):**
- Tolta la scorciatoia dai due vecchi programmi: lo 0 ora esce dalla bisezione e dalla simulazione. Rilanciati: uscita
  awk identica byte per byte al giro 2, uscita py identica in tutti i GB. Tolta la tabella scritta a mano.
- Nuovi programmi `S3_pareggio_D.py` / `.awk` con D (5-120 µs) e X (4,3-500 µs) come parametri:
  - metodo 1: integrale continuo, pareggio con **bisezione** sulla latenza;
  - metodo 2: blocchi discreti simulati uno per uno, server per server, pareggio con **scansione** a passi di 1 µs e
    poi 0,05 µs; nessuna formula del metodo 1.
  - Confronto automatico (`S3_pareggio_D_confronto.out`): 28 pareggi, scarto massimo 0,05 µs (il passo della
    scansione); 660 celle di GB, scarto massimo 4 GB; nessuna cella dove un metodo dà 0 e l'altro no.
- Scritto in S3 sez. 6.2 e nella riga comune: con P1 "stesso software" il pareggio X* = D **segue dall'ipotesi**; i
  programmi lo ritrovano ma non lo dimostrano. Il pareggio di P2 (D* = L_pool − S_n) invece dipende da una misura
  (FluidMem) e non dall'ipotesi "stesso software".

**Tabella dei pareggi (S_n = 18,2 µs; metodo 1 / metodo 2):**

| D (µs) | 5 | 6 | 10 | 20 | 25 | 30 | 40 | 60 | 80 | 90 | 120 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| X* con P1 | 5,00 / 4,95 | 6,00 / 5,95 | 10,00 / 9,95 | 20,00 / 19,95 | 25,00 / 24,95 | 30,00 / 29,95 | 40,00 / 39,95 | 60,00 / 59,95 | 80,00 / 79,95 | 90,00 / 89,95 | 120,00 / 119,95 |

| Percorso P2 (FluidMem) | 34,9 µs | 48,3 µs | 86,2 µs |
|---|---|---|---|
| D* con S_n = 18,2 (metodo 1 / 2) | 16,70 / 16,75 | 30,10 / 30,15 | 68,00 / 68,05 |
| D* con S_n = 9 (metodo 1 / 2) | 25,90 / 25,95 | 39,30 / 39,35 | 77,20 / 77,25 |

## 4. Rilievi bassi

### R-B1 "con RDMA fino a 11.271 €/anno" - **ACCETTATO**
- Prova: `S3_latenza_tcp.out`, core dedicati, a = 1, L_nvme 43,2, X = 4,3: +2.907 GB; 2.907 × 17,97 × 25% = 13.060.
  L'11.271 era della parte 1 (con w).
- Correzione: S3 sez. 7 (3): "con RDMA fino a 13.060 (D = 25)"; con D = 80 fino a circa 27.400 (`S3_pareggio_D.out`).

### R-B2 "a cambia di pochi punti"; "di circa un terzo" - **ACCETTATO**
- Prova (programma su tutta l'uscita `S3_latenza_tcp.out`, celle sopra 50 GB): a cambia i GB fino al **12,3%**; con
  L_nvme 63,2 il calo va dal **31% al 44%**.
- Correzione: S3 sez. 6.2 "fino al 12%" e "dal 31% al 44% (da un terzo a quasi la metà)".

### R-B3 "in tutti gli scenari (A) è da 2 a 75 volte più grande" - **ACCETTATO**
- Prova: VPS, X = 20 µs: 19.749 / 94 = 210; con X ≥ D il pool dà 0. In più, dal calcolo nuovo: con D = 80 e core
  dedicati il pool (5.426 GB, limite alto) è vicino ad (A) (6.363 GB).
- Correzione: S3 sez. 8 con le condizioni e il caso D = 80 scritto.

### R-B4 Metodo Hetzner: "moduli e dischi interi"; righe dello switch - **ACCETTATO**
- Prova: `S2_costo_gb_mese_hetzner.awk` conta i dischi "in proporzione" (righe "si usa una parte di un disco"); G è
  sempre multiplo di 64. Switch: S4018 r.209-210 ("8-Port 25 Gbit Switch", 68.00); scheda r.162-163; porta r.178-179.
- Correzione: commenti dell'awk e S2 sez. 4 ("in pratica è un conto per GB"); righe corrette in S2 sez. 3.4 e 4.
  Uscita dell'awk identica (diff vuoto).

### R-B5 Brevetti Kove: "client-side memory access" più largo di RDMA - **ACCETTATO**
- Difesa cercata: le rivendicazioni chiedono che "a communication interface of the memory appliance is configured to
  access the external primary memory" (trascrizione verificata anche dal revisore). Con un TCP normale la CPU del
  server che presta copia le pagine nel buffer del socket, e la scheda legge quel buffer, non la memoria prestata:
  mi sembra ancora fuori.
- Ma la descrizione dice "Although the processor ... may initiate a memory access operation ... if the communication
  interface ... and/or the DMA controller executes the memory access operation" l'accesso è "independent of the
  processor" [S4012 r.796-812], e ammette "any other protocol and/or interconnect" [S4012 r.757-775]. Un invio
  zero-copy, dove la scheda legge via DMA proprio le pagine prestate, potrebbe rientrarci.
- Correzione: S1 punto 7 con questo limite. Resta "lettura mia, non parere legale".

### R-B6 REMON chiamato "TCP in user space" - **ACCETTATO**
- Difesa cercata: S3016 stessa lo chiama "TCP-based user-space remote memory" [S3016 r.887] e dice "User space"
  [S3016 r.505]. Ma "user space" lì è l'allocatore, non lo stack: "Commodity NIC", "without kernel modifications",
  RTT 0,155 ms [S3016 r.505-508, r.960]; nel file non compaiono "DPDK" né "socket" (cercati). Che lo stack sia quello
  del kernel è quindi una deduzione forte, non una citazione.
- Correzione: S3 diavolo punto 2: REMON = allocatore in user space su TCP (quasi certamente) del kernel; è un caso in
  cui il TCP del kernel ha battuto un disco (SATA, pagine da 256 KB, conta la banda).

## 5. Cosa resta aperto (non verificato)

- Quale NVMe usano davvero i provider medi e con che latenza sotto carico (M3).
- Latenza del TCP del kernel per 4 KiB su 10-25 GbE, dentro KVM e con molti vCPU (S5002 ha 64 B, 400 Gbit/s, host).
- Se lo swap del kernel funziona su ublk.
- Un page fault completo misurato sulla stessa macchina per NVMe locale e RAM remota (M1): nessuna fonte; serve il
  test di S1, solo con il "sì" di Mirko.
- RAM bloccata reale in un provider medio (M2).
- Modello di AIFM per l'SSD da 6 µs (non indicato) e il titolo Kioxia "XL-Flash 3 µs" (letto solo il titolo).
