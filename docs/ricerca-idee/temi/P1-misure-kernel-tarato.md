# P1 — Misure pubbliche del "kernel tarato" contro VMware Memory Tiering, e la prova 1 al costo più basso

Ricerca del 13/12/2026 sera (giro 11). Prefisso ID: P1. Tema: candidato 1 del memo (memoria a livelli DRAM+NVMe per
host KVM). Schede di partenza: `temi/O1-rischio-red-hat.md`, `temi/M3-perche-non-in-casa.md` (fonti O1019, M3043,
K2044 rilette). Ruolo: avvocato del diavolo, poi difensore (istruzioni giro 4). Ricerche WebSearch usate: 17 su 40.
Revisione gstack e revisore esterno: **non ancora fatte** (le fa la sessione principale).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (pagine lette):** il testo di Red Hat che dice di non avere misure di KVM con swap NVMe [O1019]; i
  numeri del whitepaper VMware VCF 9 [M2038] e del blog VMware [K2045]; le misure pubbliche su swap/zswap/zram/
  MGLRU/DAMON gratuiti: TMO di Meta [P1005, P1006], DAOS di Amazon su VM KVM [P1014, P1015], MGLRU [P1013],
  ScaleSwap FAST'26 [P1012], IMDT di Intel [P1004]; i prezzi di listino per noleggiare bare metal: Hetzner [P1018,
  P1019, P1021], phoenixNAP [P1025], Scaleway, OVH, Vultr [P1026, P1027], AWS i4i.metal [P1020], virtualizzazione
  annidata su AWS [P1023]; la licenza di HammerDB [P1032].
- **NON verificato:** i due articoli Red Hat sull'overcommit in OpenShift (developers.redhat.com, 403: P1001,
  P1002); MEXT con dati indipendenti (nessuna misura indipendente trovata; la presentazione FMS 2025 non si è
  scaricata, P1031); la RAM e il disco esatti dell'Hetzner AX41 (la pagina letta dà solo il prezzo); il prezzo di
  Scaleway (403, P1016) e di Latitude (pagina in JavaScript, P1024), li ho solo da terzi [P1026]; la licenza di DVD
  Store (GitHub 403/404, P1033, P1034). Il prezzo dell'istanza AWS I7i per la virtualizzazione annidata non l'ho
  cercato. Nessuna prova è stata fatta: questa macchina non ha KVM (memo, sezione 6).

## Pagine

**Lette per intero, nuove (18):** P1004-arxiv-imdt, P1005-tmo-asplos22, P1006-meta-tmo-blog,
P1010-vhowto-proxmox-swap-tweaks, P1012-fast26-ahn (ScaleSwap), P1013-nsf-10549440 (MGLRU), P1014-daos-amazon-cdn,
P1015-daos-poster, P1018-hetzner-setup-fees, P1019-hackcel-dedicated-2026, P1020-vantage-i4i-metal,
P1021-hetzner-addons, P1023-aws-nested-virt-doc, P1025-phoenixnap-bmc-pricing, P1026-cherry-hourly-list,
P1027-ovh-metal-instances, P1030-systor25-cmmh (il testo estratto dal PDF salta alcune pagine: letto tutto quello
che c'è), P1032-wiki-hammerdb.

**Rilette per intero (8):** O1019 (Jira VIRTSTRAT-440), M3043 (slide Peter Xu), K2044 (memtierd NRI), M2038
(whitepaper VMware VCF 9), A019, K2045 (blog VMware "not just swapping"), M3040 (swap su Optane in Proxmox), J1020
(documentazione DAMON_RECLAIM).

**Totale lette per intero: 26.**

**Bloccate o vuote (12):** P1001, P1002 (developers.redhat.com, 403), P1011 (404), P1016 (Scaleway, 403), P1017
(Hetzner, 404), P1022, P1028 (AWS What's New, solo menu), P1024 (Latitude, prezzi in JavaScript), P1029 (HammerDB
about, quasi vuota), P1031 (FMS 2025, tempo scaduto), P1033 (DVD Store, 404), P1034 (GitHub, 403). P1003 era un
doppione di M3022 ed è stata cancellata.

**Calcoli:** `calcoli/P1_prova1.py` → `P1_prova1.out`; secondo modo `calcoli/P1_prova1.awk` → `P1_prova1_awk.out`
(stessi numeri).

## Cosa vendiamo e a chi (una riga)

Come nel memo: un componente software per host KVM (Proxmox, OpenStack, VPS) che tiene in RAM le pagine calde delle VM
e manda le fredde su NVMe, venduto a hosting provider e MSP, pagato con una quota delle VM in più. Domanda di questa
scheda: esistono misure pubbliche che dicono che il kernel tarato gratuito arriva già dove arriva VMware?

---

## Risposta breve

1. **Misure pubbliche di VM su KVM con swap NVMe tarato sugli stessi benchmark di VMware non esistono.** Lo scrive
   Red Hat stessa: "We lack benchmark results for KVM using NVMe swap (without memtierd) as a baseline. VMware has
   published a performance study which we could compare against [...] (HammerDB, DVD Store, VMmark, and Login
   Enterprise)?" [fonte: O1019]. La conclusione "competitive" di Red Hat non ha numeri pubblici (già in O1).
2. **Quello che esiste misura un'altra cosa:** quanta memoria si libera *senza* perdere prestazioni, non quante VM in
   più si mettono. Le migliori misure gratuite in VM liberano il 25% con l'1-2% di perdita o il 37% con il 13,7%
   [P1014]; nei container di Meta il 20-32% "without any noticeable application performance degradation" [P1005].
   VMware dichiara il 50% (rapporto 1:1, densità 2x) con meno del 10% di perdita [M2038], ma solo se la memoria
   attiva sta sotto il 50% della DRAM.
3. **Tradotto in densità** (calcolo P1_prova1, sezione B): VMware 2,00x; miglior misura gratuita in VM 1,59x (con
   13,7% di perdita) o 1,34x (con ≤2%); TMO 1,25-1,47x. Il buco misurabile è tra 1,34x e 2x a perdita sotto il 10%.
   Nessuno l'ha misurato.
4. **La prova 1 costa poco:** un bare metal con 128 GB e 2 NVMe da 1 TB costa 17-40 dollari per 3-7 giorni a listino
   (phoenixNAP $0,24/h [P1025]); con 512 GB 79-185 dollari [P1025]. Benchmark: HammerDB è GPLv3 [P1032]. Resta una
   spesa: serve il sì di Mirko.

---

## 1. Chi lo vende già (e con quali misure)

**VMware VCF 9 Memory Tiering** [fonte: M2038, letto per intero]:
- Rapporto di default DRAM:NVMe 1:1, densità dichiarata 2x; perdite: VDI (Login Enterprise) 3,5% su un nodo, 8% su
  vSAN; VMmark sotto il 5%; DVD Store sotto il 5%; SQL Server (HammerDB) sotto il 10%; MySQL sotto il 5%.
- Condizioni scritte: memoria attiva fino al 50% della DRAM consigliata, 50-75% da provare, oltre il 75% perdita
  significativa; NVMe con latenza sotto 200 µs, classe D, 3 DWPD; large pages disattivate.
- Costi che VMware stessa mostra: CPU in VDI da 63,5% a 74% (+10,5 punti, +16,5% relativo); vMotion da 23,5 s a
  82 s (3,49x) [calcolo P1_prova1, sezione D].
- Il confronto di VMware è con il vecchio swap di ESXi, non con il kernel Linux tarato [fonte: K2045].

**MEXT**: nessuna misura indipendente trovata in questo giro (una ricerca, nessun risultato utile; la presentazione
FMS 2025 non si è scaricata) [deduzione: restano solo i numeri del venditore già in M2].

**Intel IMDT (ScaleMP, su Optane, dismesso)** [fonte: P1004]: misurato solo contro DRAM, non contro lo swap Linux;
con i dati in DRAM resa intorno al 100%; oltre la DRAM efficienza intorno al 50% (LAMMPS, AstroPhi, GAMESS), FFT
intorno al 40%, LU di MKL intorno al 30% (90% nella versione a blocchi). Serve come precedente: un prodotto a
pagamento per "memoria su flash" è esistito, e le perdite dipendevano molto dal carico.

**Hardware al posto del software** [fonte: P1030]: il modulo Samsung CMM-H (DRAM+NAND dietro CXL) va bene quando i
dati stanno nella sua cache DRAM, ma con i mancati colpi la latenza sale "up to 200x" e la banda scende sotto 700
MB/s; gli autori concludono che il tiering hardware "is generally less efficient than software-managed tiering".
[deduzione] Il software sull'host resta la strada, non un modulo hardware che arriva a breve.

## 2. I clienti se lo fanno in casa? Cosa dicono le misure gratuite

**Avvocato del diavolo: sì, il gratuito arriva già vicino.**
- TMO di Meta (PSI + Senpai + zswap o SSD, kernel standard): "saves 20-32% of the total memory across millions of
  servers"; "savings of 7-19% of the total memory, without any noticeable application performance degradation"
  [fonte: P1005]. Funziona con SSD comuni regolando le scritture "down to 1MB/s" [fonte: P1005].
- DAOS di Amazon (DAMON + reclaim, poi DAMON_RECLAIM nel kernel), **in VM QEMU/KVM su bare metal AWS**: auto-tuned
  "average memory savings [...] (24.97%, 24.73%, and 25.10%)" con perdita "0.91%, 2.04%, and 0.59%"; a mano
  "37.10% memory saving and 13.66% performance drop on average"; in produzione serverless -80/-90% di RSS
  [fonte: P1014, P1015]. Sono le misure più vicine al nostro caso (VM su KVM) e sono gratis.
- Configurazioni Proxmox (swappiness 70-90, page-cluster 0) circolano già nei blog [fonte: P1010], ma senza misure.
- In densità (calcolo P1_prova1, sezione B): DAOS 1,33-1,59x, TMO 1,25-1,47x contro VMware 2,00x. Il gratuito fa
  già un terzo-due terzi della strada di VMware.

**Difensore: il buco misurabile c'è, ed è dove VMware si vende.**
- Nessuna di queste misure è a densità 2x con VM tipo hosting e CPU condivisa; DAOS usa zram (memoria compressa)
  nel guest, non NVMe sull'host [fonte: P1014]; TMO è su container, non VM [fonte: P1005].
- MGLRU (default in molte distribuzioni) a metà memoria migliora la media ma con variazioni enormi: TPC-H da 700 a
  2000 secondi tra esecuzioni (circa 3x), code p99,99 delle letture YCSB +20-40%, con zram p99,99 da 2 a 5 volte
  peggio del vecchio LRU; nessuna configurazione è la migliore per tutti i carichi [fonte: P1013]. Per un provider
  che vende VM la varianza è il problema, non la media.
- Lo swap Linux sotto carico forte si ferma intorno a 4 GB/s qualunque sia il numero di SSD (1-8), con p99,9 di
  2,3-3,3 ms contro 88-801 µs di una versione corretta; il lock della LRU prende il 53% del tempo [fonte: P1012,
  ScaleSwap, FAST'26]. [deduzione] Il "kernel tarato" ha un tetto strutturale proprio quando molte VM vanno su
  NVMe insieme, che è il caso della densità 2x.
- La migrazione con pagine in swap peggiora (Peter Xu: p99 a 30 ms) e le patch non sono pubblicate [fonte: M3043,
  O1 per lo stato]; VMware stessa paga 3,49x sul vMotion [M2038].

## 3. Chi paga e quanto (effetto sul valore)

Non cambia il calcolo del memo; aggiunge due rapporti di prezzo che sostengono il valore della RAM liberata
(calcolo P1_prova1, sezione C, rifatto in awk):
- DRAM contro NVMe, prezzi d'acquisto: 4,22 $/GB contro 0,16 $/GB = 26,4x [fonte: P1012].
- Noleggio mensile Hetzner (listino del 1/12/2026): RAM DDR5 Reg ECC 1,86 €/GB/mese (step da 64 GB a 119 €), NVMe
  DC 3,84 TB 0,040 €/GB/mese = 46,7x; con DDR4 Reg ECC (1,00 €/GB/mese) 25,1x [fonte: P1021].
- [deduzione] Ogni GB spostato da DRAM a NVMe costa al provider 25-47 volte meno al mese: il margine per una quota
  esiste anche se densità reale fosse solo 1,5x. Quanto paga un provider resta non verificato (O2, M1).

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

[deduzione dalle fonti sopra] Le parti gratuite esistono tutte (zswap, MGLRU, DAMON_RECLAIM, memcg, PSI/Senpai).
Quello che non è pubblico, e che Red Hat stessa non ha [O1019], è: (a) il banco di prova che dice a quale densità
il kernel tarato rompe il p99 di VM tipo hosting; (b) la regolazione per VM che evita la varianza di MGLRU
[P1013] e il tetto di throughput dello swap [P1012]; (c) il budget di scritture (3 DWPD su 3,84 TB = 11,5 TB/giorno,
mentre TMO si tiene a 86 GB/giorno [calcolo P1_prova1, sezione E]). Il primo è copiabile da chi spende una
settimana di banco; il vantaggio è arrivare per primi con numeri pubblicati sugli stessi benchmark di VMware.

## 5. Domande da investitore

- "Perché il cliente non usa il kernel tarato?" → Oggi nessuno ha una misura pubblica sugli stessi benchmark di VMware
  [O1019]. La risposta la dà solo la prova 1.
- "Quanto siete vicini a VMware?" → Non misurato. Il gratuito misurato arriva a 1,34x senza perdite e 1,59x con 13,7%
  [P1014]; VMware dichiara 2x sotto il 10% [M2038].
- "Il vantaggio dura?" → ScaleSwap [P1012] mostra che la comunità lavora sul tetto dello swap; se entra nel kernel il
  buco si stringe [deduzione]. Stato di ScaleSwap nel kernel: non verificato.

## 6. Cosa va testato: la prova 1 al costo più basso

**Cosa misurare** (dal memo e dalle condizioni VMware): stesso host, stesse VM; tre configurazioni (swap di default;
kernel tarato: zswap + MGLRU + DAMON_RECLAIM + memory.high per VM; nostro controllo); salire con le VM fino al punto
in cui il p99 peggiora oltre il 10%; misurare p99, steal time, CPU dell'host, scritture su NVMe, tempo di migrazione.
Rapporto DRAM:NVMe 1:1 come VMware, memoria attiva al 50% e al 75% della DRAM.

**Benchmark aperti:** HammerDB (TPROC-C e TPROC-H, GPLv3, v6.0 del 26/6/2026) [fonte: P1032]; YCSB, sysbench,
Parsec (usato da DAOS [P1014]) [deduzione: open source, licenze non lette in questo giro]. DVD Store: licenza non
verificata (GitHub bloccato). VMmark richiede VMware; Login Enterprise è commerciale [deduzione, non verificato].

**Hardware minimo** [deduzione dalle condizioni VMware, M2038]: 128 GB di RAM, 2 NVMe (uno per il sistema, uno per lo
swap), CPU con margine (VMware mostra +10,5 punti di CPU). Meglio NVMe "datacenter" con 3 DWPD come chiede VMware.

**Prezzi di listino per 3, 5, 7 giorni** (calcolo P1_prova1, sezione A, rifatto in awk; IVA esclusa):

| Offerta | RAM / NVMe | 72 h | 120 h | 168 h | Fonte |
|---|---|---|---|---|---|
| phoenixNAP s1.c1.medium | 128 GB, 2x1 TB NVMe | $17,28 | $28,80 | $40,32 | P1025 |
| phoenixNAP s4.c3.medium (EPYC) | 128 GB, 2x2 TB NVMe | $41,04 | $68,40 | $95,76 | P1025 |
| phoenixNAP d2.m1.xlarge | 512 GB, 2x4 TB NVMe | $79,20 | $132,00 | $184,80 | P1025 |
| phoenixNAP d3.m4.xxlarge | 1 TB | $161,28 | $268,80 | $376,32 | P1025 |
| Hetzner AX41 (orario, tetto €59/mese, no setup) | non verificata | €6,80 | €11,34 | €15,88 | P1019 |
| Hetzner Server Auction (mese intero) | variabile | €86,70 | €86,70 | €86,70 | P1018 |
| Scaleway Elastic Metal (da) | non verificata | €5,54 | €9,24 | €12,94 | P1026 |
| Vultr bare metal (da) | non verificata | $19,80 | $33,00 | $46,20 | P1026 |
| OVH Metal Small / Large (da, listino AUD) | non indicata | A$56 / A$163 | A$94 / A$271 | A$131 / A$380 | P1027 |
| AWS i4i.metal on-demand / spot | 1 TB, 3,75 TB NVMe | $791 / $204 | $1.318 / $340 | $1.845 / $476 | P1020 |

[deduzione] La scelta più economica con RAM e NVMe verificati è phoenixNAP s1.c1.medium: circa 40 dollari per una
settimana; per una prova più vicina a un host di provider, d2.m1.xlarge (512 GB) a circa 185 dollari per una
settimana. phoenixNAP fattura a ore intere con minimo un'ora [P1026 r.486]. Alternativa più lenta: virtualizzazione
annidata su AWS (KVM dentro istanze I7i, "no additional cost") [fonte: P1023], ma AWS stessa consiglia il bare
metal per i carichi sensibili alle prestazioni: i numeri non sarebbero confrontabili con VMware.
**È una spesa: serve il sì esplicito di Mirko (CLAUDE.md, Autorizzazione punto 1).**

## 7. Verdetto: **regge con condizioni** (rafforzato sul punto "nessuno l'ha misurato")

- Avvocato del diavolo, con prove: il gratuito libera già il 20-37% della memoria con perdite da nulle a 13,7%
  [P1005, P1014]; in densità 1,25-1,59x. Non è vero che "senza di noi non si fa nulla".
- Difensore, con prove: nessuna misura pubblica a densità 2x su VM KVM con p99 controllato; Red Hat non ce l'ha
  [O1019]; MGLRU ha varianza fino a 3x [P1013]; lo swap Linux ha un tetto a ~4 GB/s e p99,9 di millisecondi sotto
  carico [P1012]. Il buco tra 1,34x (senza perdite) e 2x (VMware) è misurabile, e la prova 1 costa circa 40-185
  dollari a listino.
- Condizione nuova: la prova 1 deve usare gli stessi benchmark di VMware dove si può (HammerDB sì; DVD Store da
  verificare) e confrontarsi con DAOS/DAMON_RECLAIM tarato, non solo con lo swap di default.

## Cosa non ho potuto verificare

- Gli articoli Red Hat sull'overcommit di OpenShift (403) e le misure interne di Red Hat (non pubbliche).
- Misure indipendenti di MEXT.
- RAM/NVMe esatti delle offerte "da" (Hetzner AX41, Scaleway, Vultr, OVH); i prezzi di Scaleway e Latitude dal loro
  sito.
- Licenza di DVD Store, YCSB, Parsec in questo giro; stato di ScaleSwap nel kernel principale.
- Disponibilità reale dei server phoenixNAP indicati (il listino non dice se sono in magazzino).
