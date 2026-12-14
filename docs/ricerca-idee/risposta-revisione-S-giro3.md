# Risposta alla revisione esterna S1, S2, S3 - giro 3

Data: 14/12/2026. Autore delle schede S1, S2, S3. Revisione a cui rispondo: `revisione-S-giro3.md`.
Nessun commit fatto da me.

Metodo: per ogni rilievo ho prima cercato prove contro (fonti riaperte, una fonte nuova scaricata con
`strumenti/prendi.py`, S6001), poi ho dato ragione solo con la prova scritta sotto, con file e riga.
Ogni numero nuovo esce da un programma salvato, rifatto in un secondo modo.

## 0. Riepilogo

| Rilievo | Esito | In breve |
|---|---|---|
| G3-A1 (alto) FluidMem su InfiniBand | **Accettato**, e allargato | RAMCloud = InfiniBand nativo [R8001 r.321-327]. In più (trovato da me): la tabella di S3015 non è nemmeno in VM [S3015 r.555-560]. Aggiunta la misura TCP del kernel in VM: X ≈ 41-55 µs; in quel banco **batte anche in latenza** lo swap su SSD |
| G3-M1 (medio) "5-30 µs: solo RDMA" | **Accettato** con una precisazione | il 12,9 µs del TCP del kernel è per 64 B; a 4 KiB le misure del TCP del kernel (34 µs su NVMe-oF, 41-55 in VM) stanno al limite o sopra 20-30 µs |
| G3-M2 (medio) budget di rallentamento | **Accettato in parte** | K = 30% fisso ha una fonte (memoria "idle" definita dal tempo [S1021 r.61-63]) ma non era scritto che il rallentamento cresce con D. Caso 2 rifatto in due modi: stessi numeri del revisore. M3 decide anche il valore del candidato 1 |
| G3-B1 ... G3-B7 | Accettati | corretti uno per uno (sez. 4) |

Verdetti: **invariati**. S1 "debole, non scartato"; S2 "fattibile con condizioni"; S3 "dipende da tre misure".
Nessuna idea chiusa. G3-A1 toglie una prova (FluidMem "senza RDMA") e ne mette un'altra, più debole ma diretta (TCP
del kernel in VM). G3-M2 rende la misura M3 (latenza NVMe del provider) importante anche per il candidato 1.

File nuovi o cambiati:
- Fonte nuova: `fonti/S6001-starwind-nvmeof-tcp.txt` (StarWind, NVMe-oF su TCP e su RDMA, 4 KiB a coda 1).
- Calcolo nuovo: `calcoli/S3_fluidmem_vm.py` (formula chiusa) e `calcoli/S3_fluidmem_vm.awk` (simulazione di
  200.000 accessi + scansione); uscite `S3_fluidmem_vm.out`, `S3_fluidmem_vm_awk.out`.
- Calcoli cambiati: `S3_pareggio_D.py` e `.awk` (colonne X = 41 e 54,6; tabella 3 = caso 2 del budget; etichette
  di P2), `S3_pareggio_D_confronto.py`; uscite rilanciate e salvate. Le 660 celle vecchie sono **identiche** a quelle
  del giro 3 (controllato riga per riga contro la versione in git).
- Rilanciati senza cambiarli, uscita identica (`cmp`): S1_blocchi_rete_vs_nvme, S2_costo_gb_mese (+ hetzner),
  S3_latenza_tcp, S3_pool_vs_tiering, R3_sensibilita_D, R8_budget_fisso (py e awk).
- Schede: S1, S2, S3 portate alla versione 4. Riga comune S2/S3 riscritta, identica nelle due (`diff` vuoto).

---

## 1. G3-A1 (alto) - FluidMem su InfiniBand nativo - **ACCETTATO**

**Difesa cercata.**
- S3015 (2017) da sola non dice il trasporto della sua tabella: ho cercato "Infiniband", "DPDK", "Ethernet",
  "testbed", "cluster", "Gb/s" nel file. Dice solo che RAMCloud "uses high speed network transports with kernel
  bypass, e.g. Infiniband and DPDK over Ethernet" [S3015 r.416-418] e che memcached "uses the kernel's TCP/IP network
  stack" [S3015 r.418-421]. Quindi la scheda non diceva il falso ("quale trasporto: non indicato").
- Ma tutte e due le possibilità scritte da S3015 per RAMCloud sono kernel-bypass, e R8001 (stessi autori, stesso
  sistema, nodi da 64 GB in tutti e due [S3015 r.747; R8001 r.319-322]) dice "For tests involving RAMCloud ... we
  used the native Infiniband transport" [R8001 r.321-327]. Che RAMCloud abbia anche un trasporto TCP: **non l'ho
  verificato**, e comunque nessuna delle due fonti lo usa. La difesa non regge: usare FluidMem-RAMCloud come prova
  "senza RDMA" era sbagliato.
- Cercando, ho trovato un **secondo errore mio** che il revisore non segnala: la tabella di S3015 (34,9-86,2 µs) è
  misurata da un programma di prova sull'host, "without the involvement of the virtualization layer" [S3015
  r.555-560] (lo stesso per la tabella II di R8001 [R8001 r.470-475]). Io la chiamavo "percorso intero misurato su
  KVM": sbagliato due volte.
- Difesa riuscita su un punto: il revisore scrive che la misura Memcached in VM è "peggio dello swap NVMeoF in
  latenza" e "meglio dello swap su SSD in Graph500". È vero, ma nello **stesso grafico in VM** Memcached (65,79 µs)
  batte lo swap su SSD (106,56 µs) **anche in latenza** [R8001 r.402, r.434]. Quindi il dato va più a favore di come
  lo legge la revisione.

**Calcolo nuovo (due modi): dalle medie in VM al page fault remoto e a X** (`S3_fluidmem_vm.*`).
Cosa si conta: solo latenze. Ipotesi: circa un quarto degli accessi è locale ("slightly over 25%" [R8001 r.452-454];
1 GB di DRAM su 4 GB letti [R8001 r.353-371]); accesso locale 0-10 µs. Differenze nello stesso banco (stessa VM,
stesso software), dove il tempo locale si cancella:

| | f = 0 (limite basso) | f = 0,25 | f = 0,30 | metodo 2 (f = 0,25 / 0,30) |
|---|---|---|---|---|
| X TCP del kernel (Memcached − FluidMem DRAM) | 41,0 | 54,6 | 58,5 | 55,2 / 59,0 |
| X NVMe-oF RDMA (swap NVMe-oF − swap DRAM) | 15,4 | 20,5 | 22,0 | 20,7 / 22,2 |
| D dello SSD (swap SSD − swap DRAM) | 80,2 | 107,0 | 114,6 | 108,1 / 115,6 |

Per page fault remoto (f = 0,25): TCP del kernel 84,4-87,7 µs; swap su SSD 138,7-142,1; swap su NVMe-oF 52,3-55,6.
Scarto tra i due modi: al massimo 1,5 µs (il metodo 2 simula una quota locale di 0,258 invece di 0,25).

**Correzione (tutte le schede):**
- Riga comune S2/S3: FluidMem-RAMCloud = "non è una prova senza RDMA e non è dentro una VM" con le righe; aggiunte
  due righe nuove sul lato rete: TCP del kernel in VM (X ≈ 41-55 µs, limiti: InfiniBand, CPU 2013-2016, kernel
  4.10/4.20, X comprende il server memcached) e NVMe-oF su TCP a 4 KiB (sotto, fonte nuova).
- "Nessuna misura diretta su KVM" → "una sola misura, vecchia e su IP-su-InfiniBand" (S2 sez. 1, 6, 7; S3 sez. 3,
  4, fine; S1 sez. 3, esito, sez. 6).
- S2 sez. 5 "Velocità senza RDMA": FluidMem-RAMCloud tolto, messa la misura in VM.
- S1 esito: FluidMem-RAMCloud tolto dai percorsi che "passano"; nel test proposto il riferimento da battere è
  65,79 µs medi in VM (circa 84-88 µs per page fault remoto), misurato con pmbench come in R8001.
- Calcolo: P2 rietichettato "FluidMem con RAMCloud, InfiniBand, sull'host"; aggiunte le colonne X = 41 e 54,6.
  Con D = 80 la misura in VM dà +210 GB (VPS) ... +1.216 GB (core dedicati), cioè +1,1% ... +19% di (A); a noi
  943-5.463 €/anno (tetto). Con D = 25: 0.

**Fonte nuova (giro 4):** `S6001` StarWind (venditore), NVMe-oF verso un Optane P5800X remoto, 100 GbE, initiator del
kernel Linux 5.4: lettura casuale 4K a coda 1 **34 µs su TCP** e 18 µs su RDMA [S6001 r.277-325, r.533, r.599].
Attenzione: il "locale 0,015 ms" della stessa pagina è a 6 job × coda 4 [S6001 r.336-346], non a coda 1: non l'ho
usato. Scaricata con `python3 -I strumenti/prendi.py S6001-starwind-nvmeof-tcp "<URL>"` dopo una WebSearch.

## 2. G3-M1 (medio) - "Con SSD 5-30 µs solo RDMA" - **ACCETTATO** (con una precisazione)

**Difesa cercata.** S2 r.37 lo diceva giusto ("no con SSD sotto ~11 µs") e le tabelle di S3 lo mostrano (D = 25,
X = 12,9: +227 ... +1.347 GB). La frase "5-30 µs solo RDMA" era quindi in contraddizione con le mie stesse tabelle:
il revisore ha ragione. Una precisazione però regge: il 12,9 µs del TCP del kernel è per messaggi da **64 B**
[S5002 r.204-207]; le misure del TCP del kernel **a 4 KiB** che ho sono 34 µs in tutto su NVMe-oF/TCP, disco remoto
compreso [S6001 r.599], e 41-55 µs in VM [R8001]: al limite o sopra un SSD da 20-30 µs.

**Correzione:** riga comune, S2 sez. 2 e 6, S3 sez. 6.2, 7 e 8, S1 diavolo punto 2 ed esito: "SSD tipo Optane (5-6 µs):
solo RDMA. SSD da 20-30 µs: passano, come limiti alti, RDMA, il TCP in user space e il TCP del kernel senza contesa
(ma per 64 B; a 4 KiB il TCP del kernel sta al limite o sopra). NVMe comuni (60-120 µs): passano anche il TCP del
kernel e la misura in VM."

## 3. G3-M2 (medio) - Budget di rallentamento non dichiarato - **ACCETTATO IN PARTE**

**Difesa cercata.** K = 30% fisso non era una scelta senza base: la quota fredda viene dalla memoria "idle", che è
definita dal tempo senza accessi, non dal disco: "about 32% of memory can be deemed to be idle at any given time",
con due minuti di inattività [S1021 r.61-63]; memo: 25-35% [memo-14-12-riferimento r.431]. Quindi il caso 1 è una
lettura legittima. Ma il revisore ha ragione su due punti: (a) non avevo scritto che con K fisso il rallentamento
ammesso cresce con L_nvme (2,27 volte da D = 25 a D = 80, 3,20 volte a D = 120); (b) anche il caso 2 ha una fonte:
un controllo che "applies just enough memory pressure" guardando la PSI [S1024 r.20-21] fissa il rallentamento, non
la quota.

**Calcolo (due modi, miei, senza scorciatoie):** tabella 3 di `S3_pareggio_D.py` (bisezione su K' e sulla quota) e di
`S3_pareggio_D.awk` (blocchi, uno alla volta). Confronto automatico: K' uguali, (A) entro 3 GB, pool entro 3 GB su
80 celle, nessuna cella "0 contro non 0". Ridanno i numeri del revisore (`R8_budget_fisso.out`): K' = 47,1 / 30 /
14,5 / 10,6% per D = 6 / 25 / 80 / 120; D = 80, X = 10,9: VPS (A) 7.828, pool +575; Azure 8% 4.262 / +2.796; core
dedicati 2.522 / +3.948. Nota: `R8_budget_fisso.py` del revisore contiene "if SN+X<ln else 0.0" (la scorciatoia
tolta nel giro 3, R-M2); i miei due programmi non l'hanno e danno gli stessi numeri, quindi qui non cambia nulla.

**Le due letture, a = 1, S_n = 18,2, X = 10,9 (limite alto):**

| | D = 25 | D = 80 | D = 120 |
|---|---|---|---|
| Caso 1 (K fisso): rallentamento rispetto a D = 25 | 1,00 | 2,27 | 3,20 |
| Caso 1: VPS (A) / pool | 19.749 / +265 | 19.749 / +574 | 19.749 / +645 |
| Caso 2 (rallentamento fisso): K' | 30% | 14,5% | 10,6% |
| Caso 2: VPS (A) / pool | 19.749 / +265 | 7.828 / +575 | 5.435 / +645 |
| Caso 2: core dedicati (A) / pool | 6.363 / +1.650 | 2.522 / +3.948 (157%) | 1.751 / +4.537 (259%) |

**M3 decide anche il valore del candidato 1.** Nel caso 2, (A) nel VPS va da 41.023 GB (D = 6) a 19.749 (D = 25),
7.828 (D = 80) e 5.435 (D = 120): a noi da circa 184.300 a 24.400 €/anno per 100 server (tetto, `S3_pareggio_D.out`
tabella 3). Il risultato resta grande in tutti i casi: con un NVMe da 80 µs il candidato 1 vale ancora circa
35.200 €/anno a noi per 100 server, ed è ancora 14 volte il pool nel VPS. **Non è un motivo per chiudere il candidato
1 né il pool: è una misura da fare** (un `fio` a coda 1 e un page fault di swap sul disco del provider), la stessa
per tutti e due. Se la D del provider è alta, per arrivare all'obiettivo si può: tenere K al 30% accettando più
rallentamento solo sulle VM che lo tollerano (caso 1), oppure mettere sopra l'NVMe un livello più veloce (il pool,
che con core dedicati supera (A)).

**Correzione:** S3 sez. 6.2 (budget dichiarato, due casi con fonte, tabella del caso 2), sez. 8 (M3 decide anche il
candidato 1, con i numeri; "con core dedicati il pool arriva vicino ad (A) nel caso 1 e lo supera nel caso 2";
rapporto VPS "da 12 a 75" nel caso 1, "da 14 a 75" e circa 8 a D = 120 nel caso 2).

## 4. Rilievi bassi - tutti **ACCETTATI**

| Rilievo | Prova | Correzione |
|---|---|---|
| G3-B1 "dipende da una misura" | S2 r.44 vecchia | S2 sez. 1: "dipende da tre misure (D, X, page fault completo)" |
| G3-B2 tetto 24.000 € | `S3_pareggio_D.out` ultime righe: 27.387 (D = 80), 30.633 (D = 120) | S3 sez. 7 e 8: "fino a circa 30.600 (RDMA, D = 120, core dedicati)"; aggiunto anche 27.387 a D = 80 (promessa del giro 2) |
| G3-B3 arrotondamenti | `S3_latenza_tcp.out` 7.411; `S3_pareggio_D.out` 13.062, 1.242 | S3 sez. 6.2 e 7: numeri del programma |
| G3-B4 pareggio P2 = sottrazione | 16,7 = 34,9 − 18,2 ecc. | riga comune e S3 sez. 6.2: "D* = F − S_n, aritmetica; i programmi lo ritrovano"; scritto anche nel programma |
| G3-B5 doppio conto del software di I/O | S2015 r.602-603 (SPDK); R3007 r.222 e S5005 r.228 (FIO) | avvertenza nella riga comune e in "non verificato" (motore di FIO non verificato; direzione a favore del pool; S_n = 9 copre in parte) |
| G3-B6 Kioxia: blocco e media non indicati | S5004 r.47-50 (solo "Read Latency (@QD=1) 90 µs") | riga comune e tabella S2: "blocco e tipo di media non indicati" |
| G3-B7 riga di REMON | la frase è a S3016 r.894-895 | S3 sez. 3 punto 2 corretto |

## 5. Cosa resta aperto (non verificato)

- Latenza del TCP del kernel per 4 KiB su Ethernet 10-25 GbE dentro KVM, con un NVMe moderno sulla stessa macchina:
  nessuna fonte. L'unica in VM è del 2020 su IP-su-InfiniBand, contro un SSD di modello ignoto [R8001].
- Il trasporto della tabella di S3015: InfiniBand è una deduzione da R8001. Se RAMCloud abbia un trasporto TCP: non
  verificato.
- Motore di FIO nelle prove di R3007 e S5005 (G3-B5).
- Quale budget usa un provider vero (quota fissa o rallentamento fisso): non verificato; per questo le schede
  mostrano tutti e due i casi.
- Le tre misure M1, M2, M3: servono un test su 2 macchine e un cliente. Solo con il "sì" di Mirko.
