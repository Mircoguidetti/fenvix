# Revisione esterna dei temi S1, S2, S3 (pool di memoria tra server) - giro 2

Data: 14/12/2026. Revisore esterno nuovo. Non ho scritto le schede. Non ho modificato le schede, non ho fatto commit.
Ho letto: le tre schede (versione 2), `revisione-S-giro1.md`, `risposta-revisione-S-giro1.md`, i calcoli S1_*, S2_*,
S3_* e le fonti citate (S1*, S2*, S3*, S4*, R1*, più A012 dal ramo `origin/claude/agenti`).

## 0. Cosa ho fatto

- **Controlli sulle fonti: 56** (elenco in sezione 5, con file e riga). 50 confermati, 6 con problemi (rilievi sotto).
- **Calcoli rilanciati, tutti con uscita identica ai file salvati (diff vuoto):**
  `python3 -I` su S1_blocchi_rete_vs_nvme.py, S2_costo_gb_mese.py, S3_latenza_tcp.py, S3_pool_vs_tiering.py;
  `awk -f ... < /dev/null` su S1_blocchi_rete_vs_nvme.awk, S2_costo_gb_mese.awk, S2_costo_gb_mese_hetzner.awk,
  S3_latenza_tcp.awk, S3_pool_vs_tiering.awk. Confronto mio py/awk di S3_latenza_tcp: 65 righe x 6 colonne,
  scarto massimo **3 GB** (come dice la scheda). I numeri delle schede coincidono con le uscite (controllati: 265,
  762, 1.237, 1.308, 1.650 GB; 1.191-7.411 €/anno a noi; 0,057-0,080 €/GB-mese; 351-491 GB; 28x e 37x; 41-52
  Gbit/s; 1,68 / 0,67 ms; 2,2 Gbit/s).
- **Calcolo nuovo mio (due modi):** sensibilità del modello S3 alla latenza dell'NVMe:
  `calcoli/R3_sensibilita_D.py` (usa le funzioni di S3_latenza_tcp.py) e `calcoli/R3_sensibilita_D.awk` (copia della
  simulazione awk con D cambiato); uscite `R3_sensibilita_D.out` e `_awk.out`; scarto massimo 3 GB.
- **Brevetto Kove US 10,372,335:** ho scaricato il PDF USPTO, convertito le pagine 41-42 in immagine e letto le
  rivendicazioni 1, 13, 17-23: **la trascrizione in S4004 è corretta**.
- **Fonti nuove** (con `prendi.py`, prefisso R3): R3007 (scheda Micron 7450, letta e usata); R3004, R3005, R3006
  (Solidigm/StorageReview: i valori di latenza sono caricati via JavaScript o mancano); R3001-R3003 (Justia 403,
  FreePatentsOnline 000, Google Patents 503: bloccate).

Legenda: **critico** = ribalta un verdetto; **alto** = un pilastro del ragionamento è sbagliato o non provato;
**medio** = errore o omissione che cambia il peso di un argomento; **basso** = imprecisione che non cambia nulla.

---

## 1. Le correzioni del giro 1: fatte?

Sì, quasi tutte e bene. Le ho controllate sulle schede e sulle fonti:

| Rilievo giro 1 | Stato | Controllo |
|---|---|---|
| S3-1 Pond a metà | Fatto | S3 r.67-72 cita S3001 r.128-132, r.167-168 e S1003 r.194-199 (verificato) |
| S3-2 "+0 su TCP" scritto a mano | Fatto in parte | Nuovo calcolo; ma lo 0 sopra 25 µs ora deriva da una definizione (vedi R-M2) e da una soglia D non rappresentativa (R-A1) |
| S3-3 OpenStack 16:1 | Fatto | R1001 r.404-407, r.508-511 (verificato) |
| S3-4 Coach simulazione | Fatto | colonna "Tipo"; S3010 r.207-212, r.281, r.295-311 (verificato) |
| S3-5 Pond v4 | Fatto | S1003 r.317-318, r.1292-1296 (verificato) |
| S3-6 forum S3018 | Fatto | S3018 r.49, r.72, r.95-98 (verificato) |
| S3-7 RAM bloccata dopo i livelli | Fatto | scenari "dopo" nel calcolo; Coach 49%→23% (S3010 r.308-311, verificato) |
| S3-8 Kove hardware | Fatto | S4005 r.118, r.122; S4002 r.58, r.70; S4010 r.95 (verificati) |
| S3-9 u=1 e b=0 | Fatto | S3 r.211-212 |
| S2-1, S2-2 costo | Fatti | tabella S2 r.214-215; uscita py "0,0000" e riga "RDMA già presente" |
| S2-3 riga comune latenza | Fatto nella forma | stessa riga in S2 r.40-55 e S3 r.117-127; nel merito vedi R-A1 |
| S2-4 Memtrade | Fatto; respinto in parte | la didascalia S2008 r.831 è della Figura 11 (cache), non della frase sullo swap (r.955-961); l'autore lo dichiara (S2 r.180-181). Accetto |
| S2-5 secondo modo | Fatto | metodo Hetzner con altra fonte di prezzo; difetti minori (R-B4) |
| S2-6 imprecisioni | Fatte | controllati S2007 r.58-59, S2006 r.50-56, S2014 r.583-585, S2002 r.155-157, S2013 r.460-464 |
| S1-1 "quattro aziende" | Fatto; respinto in parte con prova | HPE-TidalScale dic. 2022: S4014 r.53-54, S4015 r.137 (verificati). **La prova regge** |
| S1-2 Kove Swift/XPD | Fatto; respinto in parte con prova | XPD in S4005 r.40 (verificato). **La prova regge** |
| S1-3, S1-4, S1-5 | Fatti | S1 r.93, r.101, r.129-132, r.143 |
| S1-6 Infiniswap 0,94x **respinto** | **La prova regge** | S2001 r.82-84: "4× (0.94×) to 15.4× (7.8×) over disk (Mellanox nbdX)": le parentesi vanno con nbdX. Il revisore del giro 1 aveva letto male |

---

## 2. Rilievi nuovi

### R-A1 (ALTO) La soglia "lettura NVMe 20-25 µs" non è rappresentativa: con un NVMe da datacenter comune il TCP del kernel non "perde" per forza, con un SSD molto veloce anche il TCP in user space perde
- **Schede:** riga comune S2 r.53-54 e S3 r.125-126 "il pool batte l'NVMe solo se X è sotto la lettura NVMe, 20-25 µs
  (range 10-40) ... TCP del kernel (≥ 51 µs): perde. TCP in user space (~11 µs): vince"; S2 r.63 tabella "20-25 µs
  (range 10-40)"; S3 r.230 "solo se X < 25 µs"; S3 r.236-242 colonna "X ≥ 25 µs (TCP del kernel, 51-500): **0**";
  S3 r.248 "il pool su TCP del kernel ... non aggiunge GB"; S1 r.113 e r.150; S2 r.278 condizione 1 "sotto circa 20 µs".
- **Fonti:**
  - R3007 (scheda Micron 7450, NVMe da datacenter PCIe 4) r.169 e r.222: "Latency (TYP, µs) 80 (read)", "measured
    with random workloads using FIO, 4KB transfers, queue depth = 1; TYP = median". Un NVMe comune legge 4 KiB in
    **80 µs**, non 20-25. La ricerca web dà 75 µs per il Solidigm D7-P5520 (pagina ufficiale, valore caricato via
    JavaScript: non sono riuscito a salvarlo, **non verificato** su file).
  - S2015 r.602-603 e r.699: i 25 µs sono di un "state-of-art NVMe SSD" con driver SPDK in user space, nel loro
    laboratorio; S2004 r.145 "10-40 µs" è una tabella riassuntiva.
  - **S4017 (AIFM, la stessa fonte del 10,9 µs) r.219-222:** "The device's hardware latency is about **6µs**, but Linux
    takes over 15µs". Nello stesso articolo l'SSD (6 µs) è **più veloce** del TCP DPDK (10,9 µs, r.887). La scheda usa
    AIFM per dire "TCP in user space vince" e tace il confronto interno ad AIFM che dice il contrario.
  - Il "+51 µs" del TCP del kernel (S1020 r.500-511) contiene "an additional full Memcached hop ... request parsing,
    hash lookup, slab management": non è un minimo misurato del TCP del kernel per 4 KiB. Nessuna fonte del repo
    misura il TCP del kernel da solo, per 4 KiB, su una rete da 25 GbE di oggi. Scrivere "≥ 51 µs" come limite basso
    non è provato.
- **Calcolo mio (due modi, `calcoli/R3_sensibilita_D.*`):** stesso modello S3, a = 1, cambio solo D (e L_nvme = D +
  18,2 µs di software, come in S2015):
  - D = 80 µs (Micron 7450): con **X = 51 µs (TCP del kernel)** il pool aggiunge +240 GB (VPS, ipotesi), +1.116 GB
    (Azure CPU condivisa), +1.443 GB (core dedicati); **non 0**. Con X = 10,9 µs: da +574 a +5.426 GB, cioè circa il
    doppio o il triplo della tabella S3.
  - D = 6 µs (SSD di AIFM): con X = 10,9 µs il pool aggiunge **0** in tutti gli scenari; solo RDMA (4,3 µs) aggiunge
    (57-276 GB).
  - py e awk coincidono (scarto massimo 3 GB).
- **Problema:** la divisione "TCP del kernel perde / TCP in user space vince" dipende dall'NVMe scelto, non solo dalla
  rete. La soglia vera va da ~6 µs (SSD a bassa latenza) a ~80 µs (NVMe NAND comune). Lo "0 su TCP del kernel"
  della tabella S3 è quindi ancora un risultato condizionato, non dimostrato; e va nella direzione **favorevole**
  all'idea per i provider con NVMe comuni.
- **Correzione:** nella riga comune scrivere "soglia D = latenza di lettura 4 KiB dell'NVMe **del cliente**: da ~6 µs
  (SSD a bassa latenza, AIFM) a ~80 µs (NVMe da datacenter comune, Micron 7450, mediana a QD1)". Nella tabella S3
  rinominare la colonna "X ≥ 25 µs" in "X ≥ D" e aggiungere le righe con D = 80 e D = 6. Togliere "≥ 51 µs" come
  limite basso del TCP del kernel. Nella misura M1 (S3 r.290) e nel test di S1 misurare **anche D sull'NVMe del
  provider**, non solo la rete. Nessun verdetto si ribalta: tutti e tre dicono già "dipende da una misura".

### R-M1 (MEDIO) "TCP in user space ~11 µs" sommato al software dello swap del kernel: combinazione che non esiste, e l'unica misura completa su KVM la contraddice
- **Schede:** S3 r.223-224 "pool = stesso software + tempo di rete X (ipotesi: stesso percorso software)"; S3 r.236
  colonna "X = 10,9 µs (TCP user space)"; S2 r.31-33 "Con TCP in user space probabilmente sì".
- **Fonti:**
  - Lo swap del kernel non può usare uno stack TCP DPDK in user space: serve userfaultfd o un percorso in QEMU
    [deduzione mia, ma coerente con S2 r.162-163 "va scritto"]. Il 10,9 µs di AIFM è il trasferimento di un oggetto
    dentro una libreria, **senza page fault** (S4017 r.877-887 "AIFM total (4KB object)").
  - La sola misura completa di RAM remota per **VM KVM** con rete kernel-bypass e userfaultfd (FluidMem) dà
    34,9-48,3 µs nel caso migliore e fino a 86 µs (S3015 r.528-538; S2 r.70 la riporta). È circa uguale allo swap su
    NVMe della stessa tabella (43,2-63,2 µs, S2015 r.642-643), non 29 µs come nel modello (43,2 − 25 + 10,9).
  - userfaultfd da solo: 6 µs con 1 thread, 607 µs con 128 (S2 r.113-114, da S2015).
- **Correzione:** dichiarare in S2 e S3 che il percorso "TCP in user space" per VM richiede userfaultfd e che l'unica
  misura completa su KVM (FluidMem) sta al livello dello swap su NVMe: fonti in contraddizione con l'ipotesi
  "stesso percorso software". Il risultato "+1,3% / +26%" va scritto come limite alto.

### R-M2 (MEDIO) Il "punto di pareggio 25 µs" è una definizione, non un risultato dei due calcoli
- **Schede:** S3 r.230 "Punto di pareggio: il pool aggiunge qualcosa solo se X < 25 µs"; S3 r.283-284 "[calcolo S3,
  due modi]"; risposta r.52.
- **Calcolo:** in tutti e due i programmi L_pool = L_nvme − D + X, e se L_pool ≥ L_nvme si restituisce subito 0
  (`S3_latenza_tcp.py` r.76, `S3_latenza_tcp.awk` r.19). Quindi X* = D per costruzione; la tabella stampata
  "D = 10 → X* = 10" (py r.105-107) è una tautologia. Il secondo modo controlla l'integrale (bene: 3 GB di scarto),
  non il pareggio.
- **Correzione:** scrivere "pareggio X = D per ipotesi del modello (stesso software)", non "calcolato in due modi".

### R-B1 (BASSO) S3 r.264 "con RDMA fino a 11.271 €/anno"
- Il calcolo nuovo dà di più: core dedicati, X = 4,3 µs, +2.907 GB × 17,97 × 25% = **13.060 €/anno** (uscita
  `S3_latenza_tcp.out` r.93). Correggere il tetto o dire che 11.271 è della parte 1.

### R-B2 (BASSO) S3 r.231-232 "l'esponente a cambia i risultati di pochi punti percentuali"; "di circa un terzo"
- Uscita r.63: 2.447 (a = 0,8) contro 2.180 (a = 1,2): 12% di differenza. Con L_nvme 63,2 il calo va dal 32% al 43%
  (2.907 → 1.657). Scrivere "fino al 12%" e "da un terzo a quasi la metà".

### R-B3 (BASSO) S3 r.295 "in tutti gli scenari (A) è da 2 a 75 volte più grande"
- Vale per le colonne 4,3 e 10,9 µs con L_nvme 43,2. Con X = 20 µs il VPS dà 19.749/94 = 210 volte; con X ≥ D il
  rapporto non ha limite. Scrivere "negli scenari della tabella con X = 4,3 o 10,9 µs".

### R-B4 (BASSO) Metodo Hetzner: due descrizioni non vere
- `S2_costo_gb_mese_hetzner.awk` r.10-11 "moduli e dischi interi": i dischi sono contati in proporzione (r.28-31,
  "si usa una parte di un disco"); i moduli interi non cambiano nulla perché G è sempre multiplo di 64. Il conto "per
  host" è quindi uguale a un conto per GB. Non cambia i numeri.
- S2 r.229 e awk r.18 citano lo switch a "r.146-190": in S4018 lo "8-Port 25 Gbit Switch 68" è a r.209-211.

### R-B5 (BASSO) Brevetti: la definizione di "client-side memory access" è più larga di RDMA
- S1 r.122 e r.124: "un pool TCP con copia fatta dal software sembra fuori". La descrizione (S4012 r.757-775) dice
  "may bypass the processor", RDMA è "for example", e "alternatively ... any other protocol and/or interconnect that may
  be used for accessing memory"; r.796-812: l'accesso è "independent of the processor" se il trasferimento lo esegue
  la scheda o un controller DMA. Un server TCP con invio zero-copy (la scheda legge le pagine via DMA) potrebbe
  rientrarci. È già scritto "lettura mia, non parere legale"; aggiungere questo limite.
- La trascrizione delle rivendicazioni 1, 13, 18, 19, 20, 22, 23 di US 10,372,335 l'ho controllata sull'immagine del
  PDF USPTO (pagine 41-42): **corretta**. Anche la lettura "18-19 non chiedono RDMA" è corretta.

### R-B6 (BASSO) REMON chiamato "TCP in user space"
- S3 r.129-131. S3016 r.505, r.513, r.960: REMON è un allocatore in user space su TCP/IP normale (scheda di rete
  comune, RTT 155 µs, "without kernel modifications"), cioè **TCP del kernel**, non DPDK. Messo accanto all'"user
  space ~11 µs" confonde. Ed è una prova (con SSD SATA e pagine da 256 KB) che il TCP del kernel ha battuto il disco
  in quel caso: va nella riga comune come tale.

---

## 3. Verdetti per scheda

- **S1 "debole, non scartato": SOSTENUTO.** Fonti su Kove (InfiniBand, SWIFT, Argonne), TidalScale/HPE, brevetti,
  Swap Tiers/swap_ops verificate. Da correggere: R-A1 (la frase "serve meno di 20-25 µs, il TCP del kernel non lo
  mostra" dipende dall'NVMe; con NVMe comuni l'asticella è più alta, quindi l'idea è un po' **meno** debole di come è
  scritta), R-B5. Nessuna prova che la faccia cadere.
- **S2 "fattibile con condizioni": SOSTENUTO.** Costo: numeri e due metodi verificati. Velocità: "dipende da una
  misura" è giusto, ma la condizione 1 va riscritta come "rete per pagina più veloce della lettura dell'NVMe del
  cliente (6-80 µs)" (R-A1) e il TCP in user space va scritto con il limite userfaultfd/FluidMem (R-M1).
- **S3 "dipende da due misure": SOSTENUTO, ma le misure sono tre.** Oltre a latenza di rete (M1) e RAM bloccata
  (M2) serve la latenza di lettura dell'NVMe del provider: con 80 µs anche il TCP del kernel aggiunge GB, con 6 µs
  neanche il TCP in user space (R-A1). La colonna "0 su TCP del kernel" e il "+1,3%...+26% con TCP user space" non
  sono dimostrati (R-A1, R-M1, R-M2). La regola è rispettata: nessuna idea chiusa senza prove, e la correzione
  proposta non chiude nulla.

## 4. Verdetto finale

**NON PULITO.** 0 critici; **1 alto** (R-A1); **2 medi** (R-M1, R-M2); 6 bassi (R-B1...R-B6).
Nessun rilievo ribalta un verdetto. Il rilievo alto, se corretto, rende S3 e S1 un po' **più favorevoli** all'idea
per i provider con NVMe comuni, e meno per quelli con SSD a bassa latenza.

---

## 5. Elenco dei controlli (56)

OK = la scheda dice quello che dice la fonte. ✗ = problema (rilievo indicato).

| # | Scheda | Fonte, riga | Esito |
|---|---|---|---|
| 1 | AIFM 25 GbE ConnectX-4 Lx, CloudLab | S4017 r.579-584 | OK |
| 2 | AIFM stack TCP DPDK | S4017 r.610 | OK |
| 3 | 10,9 µs p90 = 26.055 cicli a 2,4 GHz | S4017 r.877-887 (26.055/2,4 = 10,86) | OK |
| 4 | RDMA 6,9 µs nello stesso test | S4017 r.877-878 (16.521/2,4 = 6,88) | OK |
| 5 | "TCP in user space vince" | S4017 r.219-222: SSD 6 µs | ✗ R-A1 |
| 6 | S2009 "+10 µs" di seconda mano, rif. [26,30] | S2009 r.364-368 | OK |
| 7 | MemExchange 22/31/62/73 µs, p99 115 | S1020 r.500-504 | OK |
| 8 | salto memcached in più | S1020 r.508-511 | OK |
| 9 | SET TCP 21 contro RXE 26 µs | S1020 r.513-514 | OK |
| 10 | "TCP del kernel ≥ 51 µs" come limite basso | S1020 r.508-511 | ✗ R-A1 |
| 11 | RTT 155 µs, E5-2650 v2, 10 GbE | S3016 r.505-508 | OK |
| 12 | "hundreds of microseconds ... often exceeding SSD" | S3016 r.33-34 | OK |
| 13 | ~500 µs in tabella; SSD SATA ~100 µs | S3016 r.76-77 | OK |
| 14 | REMON batte lo spill su disco | S3016 r.890-892 | OK |
| 15 | REMON "TCP in user space" | S3016 r.505, r.513, r.960 | ✗ R-B6 |
| 16 | Hydra "hundreds-of-µs latency of the TCP/IP stack" | S1005 r.248 | OK |
| 17 | Kove "millisecond-scale" (venditore, su cache) | S4005 r.95 | OK |
| 18 | NVMe 25 µs, RDMA 5 µs | S2015 r.699 | OK (ma vedi R-A1) |
| 19 | swap Linux 43,2-63,2 µs | S2015 r.642-643 | OK |
| 20 | SSD 20 µs, RDMA 4,3 µs | S2003 r.86-87 | OK |
| 21 | SSD 10-40 µs | S2004 r.145 | OK nel testo; non rappresentativo (R-A1) |
| 22 | NVMe da datacenter comune | R3007 r.169, r.222: 80 µs | ✗ R-A1 |
| 23 | FluidMem 35-86 µs su KVM | S3015 r.528-538 | OK; contraddice il modello (R-M1) |
| 24 | DDR5 64 GB 119 €/mese | S4018 r.110-112 | OK |
| 25 | DDR4 64 GB 64 €/mese | S4018 r.89-91 | OK |
| 26 | NVMe 3,84/7,68/15,36 TB 153/254/438 € | S4018 r.61-69 | OK |
| 27 | Dual 25 Gbit NIC 12, LAN 25 Gbit 7,50 | S4018 r.162-164, r.178-180 | OK |
| 28 | Switch 8 porte 25 Gbit 68 € | S4018 r.209-211 (citato r.146-190) | ✗ R-B4 |
| 29 | Kove XPD | S4005 r.40 | OK |
| 30 | VM 512 GiB su host 64 GiB | S4005 r.36 | OK |
| 31 | dati su InfiniBand, comando su Ethernet | S4005 r.118 | OK |
| 32 | "you do not need to purchase new or specialized servers"; COTS | S4005 r.122, r.34 | OK |
| 33 | "RDMA compatible technology", "plane over InfiniBand" | S4002 r.58, r.70 | OK |
| 34 | prezzo non pubblico | S4002 r.112-114 | OK |
| 35 | Argonne "more than a decade" | S4001 r.60-64 | OK |
| 36 | SWIFT caso di studio | S4001 r.81-113 ("Development Partners") | OK |
| 37 | modulo "Does your company use InfiniBand?" | S4001 r.143 | OK |
| 38 | consegne dal 2020; partnership SWIFT 2021 | S4008 r.86-89 | OK |
| 39 | 525 M$ contro AWS | S4008 r.91 | OK |
| 40 | fondata nel 2003 | S4008 r.66-67 | OK |
| 41 | Memory Tower 39 TiB InfiniBand | S4006 r.35 | OK |
| 42 | "Oracle RoCE test environment" | S4010 r.95 | OK |
| 43 | Swift cliente, 60x | A012 (ramo agenti) | OK |
| 44 | TidalScale comprata da HPE dic. 2022 | S4014 r.53-54 | OK |
| 45 | idem | S4015 r.137 | OK |
| 46 | "other three ... all gone"; ScaleMP-SAP 2021; 43 M$ | S1004 r.47, r.56, r.63 | OK |
| 47 | rivendicazioni 1, 13, 18, 19, 20, 22, 23 di US 10,372,335 | PDF USPTO, pag. 41-42 (immagine letta) | OK |
| 48 | descrizione: RDMA "for example" | S4012 r.757-775, r.796-812 | OK; definizione larga (R-B5) |
| 49 | rivendicazioni domanda = 19-20 | S4012 r.2290-2318 | OK |
| 50 | Infiniswap 4x (0,94x) contro disco (nbdX) | S2001 r.82-84 | OK (rifiuto dell'autore corretto) |
| 51 | Swap Tiers "(e.g. NVMe, HDD, Network)", NBD, caso VM, spostamento non definito | R1005 r.80-81, r.109-113, r.150-158, r.176-188 | OK |
| 52 | swap su filesystem di rete; swap_ops; 7.3 | R1006 r.59-61, r.109-115, r.156-161 | OK |
| 53 | Nova 2023.1 RAM 1,0 CPU 4,0 | R1001 r.404-407, r.508-511 | OK |
| 54 | Coach 18%→8%→24%; RAM collo 29→49→23% | S3010 r.300-311 | OK |
| 55 | Pond v4 3-27%, 36%; 7% e 3,5%; oversubscription | S1003 r.317-318, r.1292-1296, r.194-199 | OK |
| 56 | Memtrade Xen/SATA; 0,95-2,1x; didascalia r.831 | S2008 r.636-641, r.955-961, r.829-831 | OK |

Altri controlli fatti ma non contati sopra: S3018 r.49, r.72, r.95-98 (cache); S1026 r.660-663 (2 MB = 11x, 512x i
dati); S2014 r.583-585 (60/57 µs da SSD); S3001 r.266-268 (v2 3-16%, 30%); S3013 r.433-437 (ESX 32,9/18,7/7,2%);
S3012 r.54 (Octopus 3-5,4%). Tutti OK.

## 6. File creati da questa revisione

- `docs/ricerca-idee/revisione-S-giro2.md` (questo file).
- `docs/ricerca-idee/calcoli/R3_sensibilita_D.py`, `.awk`, `.out`, `_awk.out`.
- `docs/ricerca-idee/fonti/R3007-micron-7450-brief.txt` (usata); R3004-solidigm-p5520, R3005-storagereview-p5520,
  R3006-solidigm-p5520-brief (senza il dato cercato); R3001-R3003 (bloccate, contengono solo l'errore).
