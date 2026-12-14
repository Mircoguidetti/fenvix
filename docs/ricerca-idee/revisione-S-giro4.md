# Revisione esterna dei temi S1, S2, S3 (pool di memoria tra server) - giro 4

Data: 14/12/2026. Revisore esterno nuovo. Non ho scritto le schede. Non ho modificato le schede, non ho fatto commit.
Ho letto: le tre schede (versione 4), `revisione-S-giro3.md`, `risposta-revisione-S-giro3.md`, i calcoli S1_*, S2_*,
S3_*, R3_*, R8_*, le fonti nuove (R8001, S6001) e le righe citate di S1021, S1024, S2015, S3015, S3016, S4017, S5002-S5005,
R3007.

Legenda (come giro 3): **critico** = ribalta un verdetto; **alto** = un pilastro del ragionamento è sbagliato o non
provato; **medio** = errore o omissione che cambia il peso di un argomento; **basso** = imprecisione che non cambia nulla.

## 0. Cosa ho fatto

- **Calcoli rilanciati, uscita identica ai file salvati (`cmp`, nessuna differenza):** `python3 -I` su
  S1_blocchi_rete_vs_nvme, S2_costo_gb_mese, S3_latenza_tcp, S3_pool_vs_tiering, S3_pareggio_D, R3_sensibilita_D,
  R8_budget_fisso, S3_fluidmem_vm; `awk -f ... < /dev/null` su S1_blocchi_rete_vs_nvme, S2_costo_gb_mese,
  S2_costo_gb_mese_hetzner, S3_latenza_tcp, S3_pool_vs_tiering, S3_pareggio_D, R3_sensibilita_D, R8_budget_fisso,
  S3_fluidmem_vm; `S3_pareggio_D_confronto.py` identico (28 pareggi 0,05 µs; 780 celle 4 GB; tabella 3: K' 0,0 punti,
  (A) 3 GB, pool 3 GB; 0 celle "0 contro non 0").
- **Le 660 celle del giro 3 sono identiche** (confronto mio, cella per cella, con `git show 991348c:.../S3_pareggio_D.out`):
  60 righe, 660 celle, 0 diverse. La risposta lo diceva: confermato.
- **Prove mie:** (a) tolta la riga 36 di `S3_pareggio_D.awk` (uscita anticipata), l'uscita è identica (G4-B4);
  (b) il generatore casuale di `S3_fluidmem_vm.awk`, rifatto con interi esatti in Python, dà quota locale 0,2506 / 0,2997
  invece di 0,2581 / 0,3060 (G4-B1).
- **Calcolo nuovo mio, due modi** (rilievo G4-M4): `calcoli/RF_ancora_budget.py` (formula chiusa) e
  `calcoli/RF_ancora_budget.awk` (blocchi discreti, uno alla volta); uscite `RF_ancora_budget.out` e `_awk.out`; scarto
  massimo 39 GB su 180.954 (D = 6, ancora 90), 0-5 GB nelle altre celle. Con ancora D0 = 25 ridà esattamente S3
  (41.023 / 19.749 / 7.828 / 5.435 GB).
- **Controlli con file e riga: 50** (sezione 5). 42 confermati, 8 con problemi.

---

## 1. Le correzioni del giro 3: fatte?

| Rilievo giro 3 | Stato | Controllo |
|---|---|---|
| G3-A1 FluidMem-RAMCloud non è "senza RDMA" | **Fatto** | S3 r.198-205 = S2 r.98-105; S1 r.105, r.160; S2 r.342-350 (tolto da "Velocità senza RDMA"); P2 rietichettato in `S3_pareggio_D.py` r.29-34. Fonti: R8001 r.323-327, S3015 r.555-561. In più la scheda trova da sola che la tabella di S3015 è sull'host: giusto |
| G3-A1 nuova misura TCP del kernel in VM | **Fatto, ma** | R8001 r.402, r.434, r.452-454 letti; `S3_fluidmem_vm.py` ridà 41,0 / 54,6 / 58,5 e 84,4-87,7 / 138,7-142,1 / 52,3-55,6 (rifatto a mano: 65,79 − 24,84 = 40,95; /0,75 = 54,6). Problemi: G4-M1 (limite basso 41 e significato di X), G4-M2 (Graph500), G4-B1 (metodo 2), G4-B5 |
| G3-M1 frase "5-30 µs solo RDMA" | **Fatto** | S2 r.129-137 = S3 r.229-237; S1 r.122; S3 r.409-412, r.451-455. Resta una frase storta in S2 r.41-42 (G4-B6) |
| G3-M2 budget dichiarato, due casi | **Fatto, ma** | S3 r.319-328 con fonti (S1021 r.61-63 "about 32% ... idle"; S1024 r.20-21 "applies just enough memory pressure", verificate). Tabella caso 2 S3 r.388-392: 27 celle uguali a `S3_pareggio_D.out` r.110-127 e a `R8_budget_fisso.out`. Problemi: G4-M3 (rapporti), G4-M4 (ancora D = 25), G4-B3 |
| S3 sez. 8 "M3 decide anche il candidato 1" | **Fatto** | S3 r.467-474: 41.023 / 19.749 / 7.828 / 5.435 GB e 184.000 → 24.400 € = `S3_pareggio_D.out` r.129-132 (184.295; 24.417). Ma il numero dipende dall'ancora (G4-M4) |
| G3-B1 "una misura" | Fatto | S2 r.47, r.51-52, r.371 |
| G3-B2 tetto 30.600 | Fatto | S3 r.404, r.430-431, r.459-460 = `S3_pareggio_D.out` r.138-139 (27.387; 30.633) |
| G3-B3 arrotondamenti | Fatto | S3 r.401 (7.411), r.428 (13.062), r.431 (1.242) |
| G3-B4 D* = F − S_n | Fatto | S3 r.226-227, r.353-355; `S3_pareggio_D.py` r.34 |
| G3-B5 doppio conto software I/O | Fatto | S3 r.169-172 = S2 r.69-72 |
| G3-B6 Kioxia blocco non indicato | Fatto | S3 r.164-166; S5004 r.49, r.70 (solo "Read Latency (@QD=1) 90 µs") |
| G3-B7 riga REMON | Fatto | S3 r.134 → S3016 r.894-895: la frase c'è |
| Fonte nuova S6001 (venditore) | **Fatto** | S6001 r.293 (P5800X), r.295 (ConnectX-5 100GbE), r.299-300 (SPDK), r.319 (client 5.4), r.519-533 (RDMA 0,018 ms), r.585-599 (TCP 0,034 ms), r.336-346 (locale 0,015 a 6 job × coda 4): tutto come scritto. Etichetta "venditore" giusta (StarWind vende un initiator NVMe-oF, r.54-57). Ma un programma usa ancora il numero "da non usare" (G4-B2) |
| Riga comune S2/S3 identica | Fatto | `diff` S2 r.54-139 / S3 r.154-239: vuoto |

---

## 2. Rilievi nuovi

### G4-M1 (MEDIO) "X ≈ 41-55 µs" per il TCP del kernel in VM: il limite basso contraddice la fonte, e la sottrazione non misura il tempo di rete

- **Schede:** riga comune S2 r.88-92 = S3 r.188-192 ("X ≈ 41-59 µs, 55 µs con quota locale 25%"), ma poi "41-55" in
  S2 r.123, r.133, r.136, r.138, r.156, r.176, r.373; S3 r.223, r.233, r.236, r.238, r.249, r.356, r.410, r.454;
  S1 r.122, r.160. La riga dice "**X = tempo per portare 4 KiB dalla RAM di un altro server**" (S3 r.175).
- **Prova 1 (limite basso):** la fonte dice che gli accessi locali sono "slightly over 25%" [R8001 r.452-454]. Con
  f ≥ 0,25 il programma dà X ≥ 54,6 (f = 0,30: 58,5) [`S3_fluidmem_vm.out` r.12-13]. X = 41,0 vale solo con f = 0, cioè
  nessun accesso locale: lo esclude la fonte stessa. Il range che la fonte permette è **55-59 µs**, non 41-55. In più
  la riga comune dice 41-59 in un punto e 41-55 in tutti gli altri (incoerenza interna).
- **Prova 2 (cosa misura la differenza):** lo stesso programma stampa **X_ib = 0,0 µs** per RAMCloud su InfiniBand
  [`S3_fluidmem_vm.out` r.11-13; `_awk.out` r.11-12]: nessuna rete reale costa 0 µs. La fonte spiega perché: "The
  similarity between DRAM and RAMCloud performance with FluidMem indicates that asynchronous optimizations effectively
  hide network latency" [R8001 r.445-448]; le scritture in blocco sono "most beneficial when slower network transports
  are used ... such as with TCP with Memcached" [R8001 r.255-259]. Quindi "Memcached − DRAM" è il ritardo **che resta
  visibile** nel percorso FluidMem con le sue sovrapposizioni asincrone, non il tempo per portare 4 KiB. Le schede non
  citano X_ib = 0 né r.445-448. Direzione: incerta (con lo swap del kernel, senza quelle ottimizzazioni, X può essere
  più alto).
- **Cosa cambia:** "il pool aggiunge solo se D > 41-55 µs" diventa "D > 55-59 µs" (con D = 60 è al limite). Le colonne
  X = 41 di `S3_pareggio_D.out` non hanno base nella fonte. Il confronto diretto nello stesso banco (84-88 contro
  139-142 µs) resta valido. Nessun verdetto cambia.
- **Correzione:** scrivere "X ≈ 55-59 µs (quota locale 25-30%, R8001 r.452-454); f = 0 escluso dalla fonte"; togliere
  41 come limite basso (o etichettarlo "impossibile secondo la fonte"); aggiungere: "la stessa sottrazione dà 0 µs per
  InfiniBand: misura il ritardo visibile nel percorso FluidMem con ottimizzazioni asincrone [R8001 r.445-448], non il
  tempo di rete"; uniformare il range in S1, S2, S3.

### G4-M2 (MEDIO) Graph500: la fonte dice che FluidMem vince per la gestione delle pagine, non per la rete

- **Schede:** S1 r.145 ("meglio anche in Graph500, 'for cloud datacenters with standard Ethernet networks'"), S2 r.346-347
  (sotto "**Velocità senza RDMA**": "ha battuto lo swap su SSD ... sia in latenza ... sia in Graph500"), S3 r.211-212.
- **Fonte:** subito dopo la frase citata: "**This is due to the increased amount of application pages in local memory
  due to full memory disaggregation**" [R8001 r.518-519]; e prima: "The large performance difference is primarily
  because FluidMem allows more unused kernel pages to be removed from DRAM and replaced with useful application pages"
  [R8001 r.511-514]. Nello stesso grafico Memcached batte anche lo swap su **NVMe-oF RDMA**, che in latenza è molto più
  veloce (52-56 contro 84-88 µs per fault): prova che il vantaggio non viene dalla rete.
- **Problema:** Graph500 è usato come prova di velocità del TCP del kernel ("senza RDMA non vuol dire più lento"). La
  fonte lo attribuisce ad altro. Toglie peso a metà dell'argomento del difensore (resta il confronto di latenza).
- **Correzione:** in S1 r.145, S2 r.346-347, S3 r.211-212 togliere Graph500 come prova della rete, oppure scrivere
  "in Graph500 FluidMem-Memcached vince, ma la fonte lo attribuisce alle pagine del kernel tolte dalla DRAM (R8001
  r.511-519), non alla rete". Notare che questo è un argomento per il **modo** (gestione fine delle pagine, tipo
  FluidMem), non per il trasporto.

### G4-M3 (MEDIO) Rapporto candidato 1 / pool nel caso 2: "da 14 a 75" e "circa 8" usano un insieme di scenari diverso dal caso 1

- **Scheda:** S3 r.477-479: caso 1 "da 12 a 75 volte" (VPS, D 25-80, X = 10,9); "nel caso 2 da 14 a 75 volte (D da 25 a
  80) e circa 8 volte con D = 120 (5.435 / 645)". Anche risposta sez. 3 ("ancora 14 volte il pool nel VPS").
- **Prova:** il "12" del caso 1 viene dallo scenario "VPS medio, s0 ×3, p /2": 19.749 / 1.689 = 11,7
  (`S3_pareggio_D.out` riga D = 80 di quello scenario). Lo stesso scenario nel caso 2 dà 7.828 / 1.696 = **4,6** a D = 80
  e 5.435 / 1.915 = **2,8** a D = 120 (`S3_pareggio_D.out` r.118, r.124). Lo scenario c'è nell'uscita ma non nella
  tabella della scheda (r.388-392), che mostra solo 3 dei 5 scenari.
- **Problema:** con lo stesso insieme di scenari il caso 2 dà "da 4,6 a 75" (D 25-80) e "da 2,8 a 8,4" a D = 120. La
  scheda sovrastima il distacco del candidato 1 sul pool nel VPS proprio nel caso nuovo.
- **Correzione:** "nel caso 2 da 5 a 75 volte (D 25-80) e da 3 a 8 con D = 120"; aggiungere la riga "VPS s0 ×3" alla
  tabella del caso 2. La frase "il candidato 1 resta il prodotto principale" regge (resta 3-8 volte più grande), ma va
  scritta con i numeri giusti.

### G4-M4 (MEDIO) Caso 2: il rallentamento è "ancorato" a D = 25 µs senza fonte, e l'ancora decide quanto vale il candidato 1

- **Schede:** S3 r.325 ("rallentamento fisso ... (quello di D = 25)"); S3 r.394-396; S3 r.467-472 ("M3 decide anche
  quanto vale il candidato 1 ... 41.023 GB con D = 6 ... 5.435 con D = 120, cioè a noi da circa 184.000 a 24.400
  €/anno"); risposta sez. 3 ("con un NVMe da 80 µs il candidato 1 vale ancora circa 35.200 €/anno").
- **Prova (calcolo mio, due modi, `RF_ancora_budget.*`):** (A) nel VPS medio, caso 2, con l'ancora su dischi diversi:

  | ancora D0 \ disco D | 6 | 25 | 60 | 80 | 120 |
  |---|---|---|---|---|---|
  | 25 (scelta di S3) | 41.023 | 19.749 | 10.036 | 7.828 | 5.435 |
  | 80 (Micron 7450) | 149.841 | 57.584 | 26.036 | 19.749 | 13.292 |
  | 90 (Kioxia CD6) | 180.954 | 66.506 | 29.401 | 22.184 | 14.844 |

  (metodo 2: 41.020 / 19.749 / 10.033 / 7.827 / 5.435; 149.838 / 57.575 / 26.033 / 19.744 / 13.290; scarto ≤ 39 GB.)
- **Problema:** "con un NVMe da 80 µs (A) scende del 60%" vale solo se il rallentamento accettato è quello di un disco
  da 25 µs con il 30% fuori. Se il 25-35% di memoria fredda del memo è stato misurato su dischi comuni (o su memoria
  compressa o swap: "persistent memory, in-memory compression, or a real swap device" [S1021 r.55-57]), l'ancora giusta può essere un'altra, e allora a D = 80 (A) **non scende
  affatto**. Lo stesso calcolo mostra che il modello porta K' fino al 47% a D = 6 e al 77-80% con ancore 80-90 µs: più
  della memoria "idle" (32% [S1021 r.61]) — il modello sposta pagine usate. Il massimo di 184.000 €/anno è per un SSD
  tipo Optane, fuori produzione (S3 r.160).
- **Cosa resta vero:** la direzione (a rallentamento fisso, disco più lento → meno GB per il candidato 1) e quindi
  "M3 serve anche al candidato 1". Non regge la grandezza presentata come effetto del solo disco.
- **Correzione:** in S3 r.325 e r.467-472 scrivere "ancora D = 25 µs: scelta mia, senza fonte; con l'ancora sul disco
  comune (80 µs) (A) a D = 80 resta 19.749 GB" e citare `RF_ancora_budget.out`; dire che il valore di D = 6 richiede
  K' = 47% (sopra la memoria idle) e un disco fuori produzione. Aggiungere a M3 la misura che manca: **quale
  rallentamento accetta davvero il provider** (o su quale disco è stato misurato il 25-35%).

### G4-B1 (BASSO) `S3_fluidmem_vm.awk`: il generatore casuale perde precisione; il "metodo 2" non rifà il caso f = 0
- `S3_fluidmem_vm.awk` r.7: `(SEED * 1103515245 + 12345) % 2147483648` supera 2^53 in virgola mobile (mawk): i bit bassi
  vanno persi (sequenza diversa da quella esatta già al 2° numero). Quota locale simulata 0,2581 e 0,3060
  (`_awk.out` r.9): 8 e 6 deviazioni standard da 0,25 / 0,30 (σ = 0,00097 con 200.000 accessi); con interi esatti
  viene 0,2506 / 0,2997. Lo "scarto 1,5 µs tra i due modi" (S3 r.33, risposta sez. 1) è questo errore, non rumore.
  In più il metodo 2 calcola solo f = 0,25 e 0,30: il 41,0 (f = 0) ha un solo metodo.
- **Correzione:** generatore con interi piccoli (es. modulo 2^31 − 1 con moltiplicatore 16807 e metodo di Schrage) o
  quota fissa contata; aggiungere f = 0 (o toglierlo, vedi G4-M1).

### G4-B2 (BASSO) `S3_pareggio_D.py` usa ancora il "locale 15 µs" che le schede dicono di non usare
- `S3_pareggio_D.py` r.36-37: "19 anche NVMe-oF su TCP del kernel, 4 KiB, coda 1: 34 - 15 us del disco locale [S6001
  r.346, r.599]". Ma i 15 µs sono a 6 job × coda 4 [S6001 r.342-346] e la riga comune dice "non lo uso" (S3 r.186-187).
- **Correzione:** togliere la frase dal commento (la colonna X = 19 ha già la fonte S5002).

### G4-B3 (BASSO) "Il caso 2 cambia poco il pool": non per i core dedicati e per Coach
- S3 r.395: "stessi GB a D = 25; simili a D = 80". `S3_pareggio_D.out` D = 80: core dedicati 5.426 → 3.948 (−27%) con
  X = 10,9 e 1.216 → 676 (−44%) con X = 54,6; Coach 4.709 → 3.131 (−34%) e 965 → 536 (−44%). Simili solo VPS e Azure 8%.
- **Correzione:** "simili nel VPS e in Azure 8%; fino a −44% nei core dedicati e in Coach".

### G4-B4 (BASSO) `S3_pareggio_D.awk` r.36 è proprio la scorciatoia che l'intestazione dice di non avere
- r.36 `if (cost > bud) return 0  # il pool peggiora`: cost − bud = (lp − ln) × somma delle frequenze nel pool, quindi è
  "se L_pool > L_nvme allora 0". L'intestazione r.10-11 dice "senza nessun 'se L_pool >= L_nvme allora 0'"; S3
  r.345-346 lo ripete. **Ho tolto la riga: uscita identica** (la riga è inutile, lo 0 esce comunque dal ciclo).
- **Correzione:** togliere la riga 36; le uscite non cambiano.

### G4-B5 (BASSO) Nel confronto in VM la quota locale non è la stessa per FluidMem e per lo swap
- `S3_fluidmem_vm.py` r.20 assume "stesso f" per tutti i sistemi. Ma con lo swap il GB di DRAM della VM contiene anche
  il sistema operativo (circa 300 MB [R8001 r.496-499]), mentre FluidMem toglie dalla DRAM le pagine del kernel non
  usate [R8001 r.512-514]: per lo swap f è probabilmente più basso. Con f = 0,18 lo swap su SSD fa 130 µs per fault
  invece di 139-142 (106,56 / 0,82). Il TCP in VM (84-88) resta sotto. Direzione: a favore del pool, pochi µs.
- **Correzione:** una riga di avvertenza accanto a "84-88 contro 139-142".

### G4-B6 (BASSO) S2 r.41-42 contro la riga comune
- S2 r.41-42: "34 µs in tutto per 4 KiB su NVMe-oF/TCP [S6001], quindi sì con NVMe comuni e, come limite alto, con SSD
  da 20-30 µs". La riga comune (S2 r.134-136) dice che a 4 KiB il TCP del kernel "sta al limite o sopra" 20-30 µs; il
  "sì come limite alto" vale per i 12,9-19 µs a 64 B. **Correzione:** "sì con SSD da 20-30 µs solo per i 64 B senza
  contesa; a 4 KiB al limite o sopra".

---

## 3. Verdetti per scheda

- **S1 "debole, non scartato": SOSTENUTO.** Kove, brevetti, TidalScale/HPE, Swap Tiers invariati e già controllati nei
  giri 2-3. Le correzioni G3-A1 e G3-M1 sono fatte. Da correggere: Graph500 come prova della rete (G4-M2, r.145),
  il range 41-55 (G4-M1, r.122, r.160). Il test proposto (r.160) con riferimento 84-88 µs per fault e pmbench è giusto
  e confrontabile. Nessun rilievo fa cadere l'idea.
- **S2 "fattibile con condizioni": SOSTENUTO.** Costo: due metodi rilanciati e uguali. Velocità "dipende da tre misure":
  giusto. Da correggere: "Velocità senza RDMA" (r.342-350) usa Graph500 in modo sbagliato (G4-M2); X 41-55 (G4-M1);
  r.41-42 (G4-B6). Il paragrafo regge comunque sul confronto di latenza 84-88 contro 139-142 µs nello stesso banco.
- **S3 "dipende da tre misure": SOSTENUTO**, con una precisazione. I numeri delle tabelle sono riprodotti esattamente.
  Ma la frase nuova "M3 decide anche il valore del candidato 1 (41.023 → 5.435 GB; 184.000 → 24.400 €)" dipende da
  un'ancora scelta senza fonte (G4-M4): la direzione è giusta, la grandezza no; in realtà serve una quarta incognita
  (il rallentamento accettato dal provider), che va scritta almeno dentro M3. I rapporti del caso 2 sono sovrastimati
  (G4-M3).
- **Coerenza tra le tre schede:** riga comune identica (diff vuoto); verdetti coerenti. Incoerenze: "41-59" contro
  "41-55" (G4-M1); S2 r.41-42 contro r.134-136 (G4-B6). Regola rispettata: nessuna idea chiusa senza prove; nessuna
  correzione proposta qui chiude qualcosa.

## 4. Verdetto finale

**NON PULITO.** 0 critici; 0 alti; **4 medi** (G4-M1, G4-M2, G4-M3, G4-M4); 6 bassi (G4-B1 ... G4-B6).
Le correzioni del giro 3 sono state fatte tutte, e bene nei numeri (ogni cella controllata torna). I problemi nuovi
sono nell'**interpretazione** dei dati nuovi: il range di X in VM (G4-M1), il motivo del risultato Graph500 (G4-M2),
i rapporti del caso 2 (G4-M3), l'ancora del caso 2 (G4-M4). Nessuno ribalta un verdetto.

---

## 5. Elenco dei controlli (50)

OK = la scheda dice quello che dice la fonte o l'uscita. ✗ = problema (rilievo indicato).

| # | Affermazione nella scheda | Fonte / uscita, riga | Esito |
|---|---|---|---|
| 1 | FluidMem-RAMCloud su InfiniBand nativo, FDR 56 Gb/s | R8001 r.323-327 | OK |
| 2 | Memcached su IP-su-InfiniBand 40 Gb/s | R8001 r.325-327 | OK |
| 3 | Tabella S3015 sull'host "without the involvement of the virtualization layer" | S3015 r.555-561 | OK |
| 4 | RAMCloud "kernel bypass, e.g. Infiniband and DPDK"; memcached "kernel's TCP/IP" | S3015 r.416-421 | OK |
| 5 | Nodi da 64 GB in tutti e due gli articoli | S3015 r.747; R8001 r.320-322 | OK |
| 6 | CPU 2013-2016, kernel 4.10 / 4.20 | R8001 r.318-321, r.329-331 | OK |
| 7 | Medie in VM 24,84 / 24,87 / 65,79 | R8001 r.402 | OK |
| 8 | Medie in VM swap 26,34 / 41,73 / 106,56 | R8001 r.434 | OK |
| 9 | pmbench in VM, 4 GB, 1 GB in DRAM | R8001 r.353-371 | OK |
| 10 | Quota locale "slightly over 25%" | R8001 r.452-454 | OK; ma f = 0 escluso (G4-M1 ✗) |
| 11 | X = "tempo per portare 4 KiB" | R8001 r.445-448, r.255-259; `S3_fluidmem_vm.out` r.11-13 (X_ib = 0,0) | ✗ G4-M1 |
| 12 | Range "41-59" (r.190) e "41-55" (altrove) | S3 r.190 contro r.223, r.233, r.238 | ✗ G4-M1 |
| 13 | Graph500: "Memcached backend ... performs better than swap backed by NVMeoF and SSD" | R8001 r.515-517 | OK come citazione |
| 14 | Graph500 come prova della velocità della rete | R8001 r.511-514, r.518-519 | ✗ G4-M2 |
| 15 | Per fault: 84,4-87,7 / 138,7-142,1 / 52,3-55,6 | `S3_fluidmem_vm.out` r.16-17; conto a mano 65,79/0,75 = 87,7 | OK |
| 16 | Metodo 2 di S3_fluidmem_vm, scarto 1,5 µs | `S3_fluidmem_vm.awk` r.7; `_awk.out` r.9 | ✗ G4-B1 |
| 17 | Stesso f per swap e FluidMem | R8001 r.496-499, r.512-514 | ✗ G4-B5 |
| 18 | NVMe-oF/TCP 4K coda 1: 0,034 ms | S6001 r.585-599 | OK |
| 19 | NVMe-oF/RDMA 4K coda 1: 0,018 ms | S6001 r.518-533 | OK |
| 20 | Optane P5800X, ConnectX-5 100 GbE, SPDK, client Linux 5.4 | S6001 r.293, r.295, r.299-300, r.319 | OK |
| 21 | "Locale 15 µs" a 6 job × coda 4, non usato | S6001 r.336-346; ma `S3_pareggio_D.py` r.36-37 lo usa | ✗ G4-B2 |
| 22 | S6001 = venditore | S6001 r.54-57 | OK |
| 23 | "about 32% of memory ... idle" (caso 1) | S1021 r.61-63 | OK |
| 24 | "applies just enough memory pressure" (caso 2) | S1024 r.20-21 | OK |
| 25 | memo: quota fredda 32% / 35% | memo-14-12-riferimento r.431 | OK |
| 26 | Rallentamento 2,27 / 3,20 volte | `S3_pareggio_D.out` r.116, r.122; (98,2 / 43,2; 138,2 / 43,2) | OK |
| 27 | K' 47,1 / 30 / 14,5 / 10,6% | `S3_pareggio_D.out` r.104-122; a mano 1 − exp(−15,41/(18,2+D)) | OK |
| 28 | Tabella caso 2 (27 celle) | S3 r.390-392 contro `S3_pareggio_D.out` r.112-127 | OK |
| 29 | (A) 41.023 / 19.749 / 7.828 / 5.435; 184.000 → 24.400 € | S3 r.470-471; `S3_pareggio_D.out` r.129-132 | OK nei numeri; ✗ G4-M4 sul significato |
| 30 | Ancora D = 25 | S3 r.325; nessuna fonte; `RF_ancora_budget.out` | ✗ G4-M4 |
| 31 | "caso 2 da 14 a 75; circa 8 a D = 120" | `S3_pareggio_D.out` r.118, r.124 (4,6; 2,8) | ✗ G4-M3 |
| 32 | "caso 2 cambia poco il pool" | `S3_pareggio_D.out` r.120-121 (Coach e core dedicati, D = 80) | ✗ G4-B3 |
| 33 | 3.948 contro 2.522 (157%); 1.216 e 676 (27%) | S3 r.481-483; `S3_pareggio_D.out` r.121 e tabella 2 | OK |
| 34 | Colonne X = 41 / 54,6 a D = 80 (10 celle) | S3 r.377-381; `S3_pareggio_D.out` tabella 2 | OK |
| 35 | € 943-5.463 (X = 54,6, D = 80) | 210 × 4,4925 = 943; 1.216 × 4,4925 = 5.463 | OK |
| 36 | +1,1% ... +19% di (A) | 210 / 19.749; 1.216 / 6.363 | OK |
| 37 | "da un quinto a poco più di un terzo" | 965 / 4.709 = 0,20; 210 / 574 = 0,37 | OK |
| 38 | 27.387 (D = 80) e 30.633 (D = 120) | `S3_pareggio_D.out` r.138-139 | OK |
| 39 | 660 celle vecchie identiche | `git show 991348c` contro uscita attuale: 0 diverse | OK |
| 40 | Confronto 780 celle / 28 pareggi / tabella 3 | `S3_pareggio_D_confronto.out` r.1-5 | OK |
| 41 | "nessuno dei due programmi contiene 'se più lento allora 0'" | `S3_pareggio_D.awk` r.36 | ✗ G4-B4 (innocuo) |
| 42 | `R8_budget_fisso.py` ha la scorciatoia (risposta sez. 3) | `R8_budget_fisso.py` r.22 | OK |
| 43 | TCP del kernel 12,9 / 19 / ~11 µs; 1.139 µs a 48 thread | S5002 r.324-326, r.343 | OK |
| 44 | AIFM "about 6µs", "over 15µs"; 26.055 cicli TCP 4 KB | S4017 r.219-222, r.877-887 | OK |
| 45 | Micron 7450 80 µs, mediana, FIO, QD1 | R3007 r.169, r.222 | OK |
| 46 | CD9P-R ~30 µs; "60-90 µs range" | S5005 r.228 | OK |
| 47 | SPDK "state-of-art NVMe"; 43,2-63,2 µs; 5 / 25 µs | S2015 r.602-603, r.642-643, r.699 | OK |
| 48 | Optane P5810X "five µs"; "could be its last" | S5003 r.571-576 | OK |
| 49 | REMON "outperforms disk-based spilling across all workloads" | S3016 r.894-895 | OK |
| 50 | S2 "quindi sì ... come limite alto, con SSD 20-30" | S2 r.41-42 contro r.134-136 | ✗ G4-B6 |

## 6. File creati da questa revisione

- `docs/ricerca-idee/revisione-S-giro4.md` (questo file).
- `docs/ricerca-idee/calcoli/RF_ancora_budget.py`, `.awk`, `.out`, `_awk.out` (rilievo G4-M4).
