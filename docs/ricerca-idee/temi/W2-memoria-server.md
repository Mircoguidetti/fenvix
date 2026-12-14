# W2 — Memoria dei server: prodotti che fanno milioni e angoli che servono male (giro W, 14/12/2026)

Prefisso ID: W2. Metodo: `istruzioni-giroW.md` (alternativa A: dai prodotti con ricavi provati all'angolo) e
`istruzioni-ricercatori.md`. Lette prima, per intero: le due istruzioni, `registro.md`, le schede J1, K2, M2, O1,
O2, Q3, R2 e il memo `docs/memos/ram-ddr4-cxl-14-12.md`. Non rifaccio il loro lavoro: lo cito per ID.
Non ho rifatto il giudizio sulle tre idee dell'altro gruppo (chip difettosi, più VM per hosting Proxmox/Virtualizor
contro MEXT, DDR4 con CXL). Revisione gstack e revisore esterno: **non fatte** (le fa la sessione principale).

## Pagine

**Lette per intero, nuove (31):** W2006-peng-q2fy26-remarks (PDF 17 pagine), W2009-sdx-broadcom-q4,
W2012-peng-yahoo-transcript, W2013-nutanix-q1fy27-blocks, W2014-nutanix-q1fy27-panabee, W2015-ibm-q3-futurum,
W2016-ibm-q3-crnasia, W2017-proxmox-finanzen-cloudnews, W2018-proxmox-evi (registro imprese austriaco),
W2020-liqid-bf-execs, W2021-virtuozzo-channelinsider, W2022-virtuozzo-wiki, W2024-memverge-cbi (quasi vuota),
W2026-liqid-cbi, W2027-vmw-vvf-feature-comparison (PDF 22 pagine; W2034 è lo stesso documento),
W2028-vmw-vsphere91-faq (PDF), W2029-vladan-vsphere9-editions, W2030-reg-vcsp-bulldozer, W2033-rimini-q3-2026
(comunicato; tabelle di bilancio non lette), W2035-hyperv-overview, W2036-hyperv-optimizing-hosts,
W2037-ove-datasheet, W2038-ove-cdw-standard, W2040-sangfor-revenue, W2042-reg-vvf-emea,
W2045-vsphere-std-spd-may26 (PDF, termini di licenza), W2046-redress-vmw-costs-2026, W2047-nutanix-forum-antivirus-ahv,
W2049-atonement-vmw-sub-2026, W2050-vhowto-broadcom-back, W2051-hakky-vsphere-express, W2053-vladan-vsphere-express,
W2056-nutanix-element-smb.
Metodo: nelle pagine con menù ho tolto le righe molto corte (voci di menù) prima di leggere; il corpo l'ho letto tutto.

**Rilette per intero (4), perché usate per fatti chiave:** J1009 (Nutanix AHV overcommit), J1016 (prezzo RAM),
J1048 (prezzi VCF/VVF, minimo 72 core), M2006 (guida d'installazione AMD MEXT).

**Totale lette per intero: 35** (31 nuove + 4 rilette).

**Lette in parte (non contate):** W2039 (guida taglie OpenShift, 1.517 righe: non letta), W2052 e W2054 (cercato solo
"memory/tier"), W2055 (comunicato Nutanix .NEXT: cercato solo "memory/tier"), W2057 (rapporto Linux Foundation sulle
VM: prime ~260 righe di 806).

**Bloccate o vuote (18):** W2001 (Broadcom, solo titolo senza script), W2002 (Nasdaq 403), W2003 (202 vuota),
W2004 (Nutanix IR 403), W2005 (Zacks vuota), W2007 e W2008 (403), W2010 (vuota), W2011 (403), W2019 (SEC 403),
W2023 (429), W2025 (403), W2031 (KB Broadcom vuota), W2032 (heise 403), W2041 (403), W2043 (403), W2044 (429),
W2048 (404).

**Ricerche web usate: 29 su 40.** Calcoli: `calcoli/W2_angoli.py` → `W2_angoli.out`; rifatto per GB in
`calcoli/W2_angoli.awk` → `W2_angoli_awk.out`. Stessi risultati.

## Cosa vendiamo e a chi (una riga)

Software che fa stare più VM nella RAM che il cliente ha già (pagine fredde su NVMe, misura e garanzia per VM),
venduto a chi paga server e licenze di virtualizzazione e **non può avere** la memoria a livelli del suo venditore.
Ogni numero fuori da questa riga è buttato (esempio: i ricavi AI/GPU di Broadcom, Penguin, IBM).

---

## Risposta breve

Passano la premessa 1 (ricavi dimostrati) solo i **grandi**: Broadcom/VMware, Nutanix, Red Hat/IBM (OpenShift),
Penguin (ma è hardware), Sangfor. **Non passano**: AMD MEXT (prezzo d'acquisto non reso noto), MemVerge, Liqid,
Virtuozzo (nessun ricavo pubblico), Proxmox (bilancio abbreviato senza ricavi).

L'angolo più forte trovato non è dove pensavamo (hosting su Proxmox, già coperto da J1-R2): è **dentro il mondo
VMware stesso**. Broadcom mette la memoria a livelli solo in vSphere 9 dentro VVF/VCF; **vSphere Standard ed
Enterprise Plus restano alla versione 8** e la nuova vSphere Express (128 core, 9.600 $/anno) **esclude la memoria a
livelli** [W2028, W2051, W2053]. vSphere Standard è "circa il 60%" delle licenze VMware (dato riferito a The
Register, non verificato altrove) [W2042]. Nell'UE Standard 8 resta in vendita fino al 31/10/2027 con supporto fino
al 31/10/2028 [W2053]. Su ESX non si può mettere un modulo nell'hypervisor: l'unico modo è **dentro la VM**, che è
proprio il modo di MEXT, che però chiede CPU EPYC, VM da 64 GB in su e un NVMe dato direttamente alla VM [M2006].

---

## 1. Broadcom / VMware — Memory Tiering in vSphere 9 (VVF, VCF)

1. **Ricavi dimostrati:** segmento "infrastructure software" (contiene VMware) **8,9 mld $ nel Q4 FY2026, +28%;
   32 mld $ nell'anno fiscale 2026, +17%**; margine operativo 83% [fonte: W2009, dichiarazioni di Broadcom riportate
   da SDxCentral, 11/12/2026]. Distanza dal prodotto: il numero è di tutto il software (VMware + altro), la memoria
   a livelli è una funzione inclusa in VVF/VCF, senza prezzo proprio [W2027; J1008 via J1]. Non c'è un numero più
   vicino.
2. **Cosa fa e a chi:** NVMe locale come secondo livello di memoria; "con il 19% di core in meno e il 20-25% degli
   accessi spostati, fino al 40% di TCO in meno" (numero del venditore); in 9.1 niente riavvio, mirror RAID 1,
   avvisi di usura [W2028]. Inclusa in VVF, VCF Edge e VCF [W2027, tabella "Compute"]. VCF 350 $/core/anno di
   listino, VVF 135-190, minimo 16 core per CPU e 72 core per ordine [J1048, W2049].
3. **Angoli serviti male (prove dalle pagine VMware/Broadcom):**
   - **A1. Clienti vSphere Standard / Enterprise Plus 8.** "vSphere Standard and vSphere Enterprise Plus are
     limited to version 8 Update 3 and earlier. vSphere 9.0 and 9.1 features are only available as part of VMware
     vSphere Foundation ... and VMware Cloud Foundation" [W2028]; la memoria a livelli è "not available in Standard
     or Enterprise Plus" [W2029]. Chi ha licenze perpetue può salire solo fino alla 8.x [W2045]. Nell'UE Standard 8
     e Enterprise Plus 8 si vendono fino al 31/10/2027, supporto fino al 31/10/2028 [W2053, frase dell'annuncio
     Broadcom riportata]. Quanti: Standard "makes up about 60 percent of the company's licenses" [W2042, "we're
     told": non è un numero ufficiale].
   - **A2. Clienti vSphere Express** (nuova, 4/11/2026): 128 core fissi per cliente, 9.600 $/anno (listino TD
     SYNNEX), niente DRS, vSAN, GPU e **niente memory tiering** (materiali dei distributori, non lista ufficiale
     Broadcom) [W2051, W2053, W2050]. Broadcom decide chi può comprarla [W2050, W2051].
   - **A3. Paesi EMEA dove VVF non si vende più:** "VVF is no longer available in some EMEA countries" (portavoce
     Broadcom); lì la via al tiering è solo VCF a 350 $/core; un cliente: spesa VMware da ~130.000 $ a 1,3 M$ l'anno
     [W2042].
   - **A4. Fornitori di hosting tolti dal programma VCSP:** contratti non rinnovati dopo il 26/1/2026, "hundreds of
     CSPs across Europe"; negli USA "only 19 providers reportedly remain out of thousands" (fonte: un CTO
     concorrente, non Broadcom) [W2030]. E vSphere Standard **vieta l'hosting** per terzi e l'uso in "Cloud
     Services" [W2045]: questi fornitori non possono ripiegare sulla licenza economica. Escono verso CloudStack,
     Xen/Vates, Proxmox [W2030] (qui l'angolo coincide con il candidato 1 delle schede J1-R2; non lo rifaccio).
4. **Disponibilità a pagare (A1-A3):** pagano già la licenza (Express 9.600 $/anno per 128 core [W2051]; VVF/VCF
   per core [J1048]) e comprano RAM a 40,89 $/GB (mediana RDIMM DDR5 al dettaglio, 11/12/2026) [J1016]. Spesa
   fatta per lo stesso problema: chi vuole uscire dai rincari paga consulenti a percentuale (Redress: 25% del
   risparmio, "no saving, no fee") [W2046]; Rimini Street, supporto di terzi anche per VMware, fa 112,1 M$ di ricavi
   nel trimestre, 3.214 clienti (non separa VMware) [W2033]. Calcolo (`W2_angoli`, cliente tipo IPOTETICO: 3 host,
   96 core, serve +768 GB, 3 anni):
   - comprare DRAM: **31.404 $**;
   - avere il tiering VMware passando a VVF 135/190 $/core: **25.782-41.622 $** (licenza in più + NVMe);
     passando a VCF (dove VVF non c'è): **87.702 $**;
   - nostro modo (stesso NVMe, 25% del risparmio a noi): **19.627 $** per il cliente, 3.925 $ a noi.
   Lettura onesta: dove VVF si vende a 135 $/core, la strada VMware costa quasi come la nostra (25.782 contro
   19.627 $): l'angolo è forte **solo** dove VVF non c'è (A3), per chi non è ammesso o non vuole passare alla 9
   (A1, A2), e per chi resta su 8 fino al 2028.
5. **Il motivo per essere scelti (non il prezzo):** lavorare **dentro la VM** invece che nell'hypervisor, quindi
   **senza cambiare edizione né versione di vSphere**. VMware non può farlo perché il suo tiering vive in ESX 9 e
   Broadcom lo usa per spingere VVF/VCF (lo dice la sua stessa tabella delle edizioni [W2027, W2028]). AMD MEXT fa
   la stessa cosa dentro la VM, ma la guida ufficiale chiede **CPU EPYC, 8+ vCPU, 64+ GB, un NVMe "presented to the
   operating system as a native NVMe device", niente swap, Secure Boot spento** [M2006]: in una VM su vSphere
   questo vuol dire un disco dato in passthrough alla singola VM [deduzione: il passthrough di solito blocca
   vMotion; non verificato su vSphere 8]. Il nostro modo diverso: qualsiasi CPU, VM di ogni taglia, livello lento su
   un disco virtuale normale (che si sposta con vMotion), misura per VM della perdita, e la RAM tolta dalla VM
   restituita all'host (ridimensionamento della VM).
6. **Cosa lo chiude:** (a) Broadcom mette la memoria a livelli in Express o in Standard [oggi esclusa: W2051,
   W2053]; (b) l'UE perde Standard 8 dopo il 31/10/2028 [W2053]: finestra di circa 2 anni; (c) **gran parte delle
   VM VMware sono Windows** [deduzione, nessun dato trovato: cercato]: un prodotto solo Linux copre solo una parte;
   (d) se Broadcom proibisce o non supporta agenti di questo tipo nelle VM [non trovato nulla in W2045].

## 2. Nutanix — AHV (memory overcommit, nessuna memoria a livelli)

1. **Ricavi dimostrati:** Q1 FY2027 (chiuso a ottobre 2026): ricavi 772,4 M$ (+15%), **ARR 2,63 mld $**, 32.770
   clienti (+410 nel trimestre) [fonte: W2013, W2014, dati della trimestrale]. ARR medio per cliente **80.256 $**
   [calcolo W2_angoli, punto B]. Distanza: è tutta la piattaforma; AHV è incluso, non ha ricavo proprio.
2. **Cosa fa e a chi:** AHV fa overcommit con ballooning e poi swap dell'host con un LRU semplice; ogni VM tiene
   almeno il 25% in RAM; fino a 4x senza HA, **1,33x con HA**; "we don't recommend memory overcommit to be used in
   production scenarios"; la migrazione live riporta in RAM le pagine in swap [J1009]. Nessuna memoria a livelli
   annunciata a .NEXT 2026 [M2065, K2057]; il comunicato .NEXT letto in parte non ne parla [W2055, in parte]. Nuova
   offerta per le PMI **Nutanix Element** (inizio 2027): fino a 4 nodi, 1-200 core, "memory overcommit" tra le
   funzioni, vendita e primo supporto tramite partner [W2056].
3. **Angolo servito male:** **clienti AHV in produzione con HA** (cioè quasi tutti quelli che pagano), che oggi
   possono fare al massimo 1,33x e che Nutanix stessa sconsiglia di usare l'overcommit [J1009]; in più le **PMI di
   Element** dal 2027 [W2056]. Prova che non si può fare sull'host: "running antivirus (or any third-party software)
   on the CVMs and AHV hosts, this is not something that we support or can allow" [W2047, risposta nel forum
   ufficiale Nutanix].
4. **Disponibilità a pagare:** 80.256 $ di ARR medio per cliente [calcolo]; Nutanix vende tramite partner, i due più
   grandi fanno il 36% dei ricavi [W2014]; la RAM è nell'hardware che il cliente compra a parte (prezzo RAM come
   sopra [J1016]). Element si vende per core ("pay only for the exact capacity") [W2056]: prezzi non pubblici.
5. **Il motivo per essere scelti:** **Nutanix stessa scrive che lo swap fatto dentro la VM è migliore di quello
   dell'host**: "The guest operating system is likely to be able to operate its swap disk more efficiently than the
   host can ... consider allocating 10GB and creating a 10GB swap disk within the guest" [J1009]. Il nostro prodotto
   è esattamente quel consiglio trasformato in prodotto misurato (quanto ridurre ogni VM, con quale perdita), e
   resta dentro le regole di supporto (nulla sull'host) [W2047]. Nutanix non lo fa perché la sua leva è il balloon e
   lo swap dell'host [J1009].
6. **Cosa lo chiude:** Nutanix annuncia la memoria a livelli in AHV (oggi no: M2065, K2057); stessa limitazione
   Windows di sopra.

## 3. Red Hat / IBM — OpenShift Virtualization (OVE)

1. **Ricavi dimostrati:** "OpenShift is now a **$2.4 billion ARR** business growing more than 30%"; Red Hat +11%
   [fonte: W2015, W2016, trimestrale IBM Q3 2026]. Distanza: OpenShift intero; la parte "Virtualization" non è
   separata (cercato).
2. **Cosa fa e a chi:** OpenShift Virtualization Engine, solo VM, licenza **per nodo bare metal**: 4.702,99 $/anno
   per 1-2 socket fino a 128 core (listino CDW) [W2038, W2037]. Swap delle VM GA in arrivo, overcommit di default
   110% in 5.1 (febbraio 2027), tiering NVMe prima del CXL, CXL in anteprima a giugno 2027 [O1].
3. **Angolo servito male:** clienti OVE che vogliono densità **prima** del tiering Red Hat (CNV 5.3-5.4, stima
   ottobre 2027-febbraio 2028 [O1, deduzione dalla cadenza]); Red Hat accetta "minimal performance degradation" e
   non dà garanzia per VM [O1, O1006].
4. **Disponibilità a pagare:** 4.703 $/nodo/anno = 36,74 $/core contro VVF 135-190 e VCF 350 [calcolo]; un anno di
   OVE vale 115 GB di DRAM [calcolo]: il cliente OVE ha scelto la piattaforma economica e la RAM pesa più della
   licenza [deduzione].
5. **Motivo per essere scelti:** misura e garanzia per VM sopra lo swap gratuito (stesso argomento di O1).
6. **Cosa lo chiude:** Red Hat lo sta costruendo (O1). **Angolo debole.**

## 4. Sangfor — memory tiering dentro la sua HCI

1. **Ricavi dimostrati:** 8,04 mld CNY nel 2025, 9,70 mld CNY negli ultimi 12 mesi (+21%); **estero solo 7,5%**
   (599 M CNY) [fonte: W2040, dati S&P via StockAnalysis]. Distanza: tutta l'azienda (anche sicurezza); il segmento
   HCI non è separato in questa pagina.
2. **Cosa fa:** modulo kernel proprietario, promozione sincrona, al massimo 1:1, solo dentro la HCI Sangfor, 100%
   canale; sconsigliato per database [O2026, O2030 via O2].
3. **Angolo servito male:** chi non è su Sangfor, cioè fuori dalla Cina (92,5% dei ricavi in Cina [W2040]).
   È solo "tutti gli altri": non è un angolo preciso. **Debole.**

## 5. Penguin Solutions — segmento Integrated Memory (hardware)

1. **Ricavi dimostrati:** Integrated Memory **172 M$ nel Q2 FY2026, +63%**, metà dei ricavi; previsione annua
   +65-75%, "majority pricing" [fonte: W2006, conferenza del 1/4/2026]; Q1 137 M$ [W2012].
2. **Cosa fa:** moduli di memoria; schede CXL "shipping early production units through our OEM partners" [W2012];
   CXL e server "MemoryAI KV Cache" venduti a "enterprise AI infrastructure buyers", es. una banca tier-one [W2006].
   La scheda CXL per DDR4 è nel memo `ram-ddr4-cxl-14-12.md` (giudizio dell'altro gruppo: non lo rifaccio).
3. **Angolo:** la loro CXL va a clienti AI e "qualified customer opportunities" (memo); chi ha CXL in un host di
   virtualizzazione generale ha bisogno di software che metta le pagine giuste sulla memoria lenta [deduzione].
   Il ricavo è di moduli, non di software: lontano dalla nostra riga. **Debole, e si sovrappone all'idea DDR4+CXL.**

## 6. Senza ricavi dimostrati (non passano la premessa 1, scritti per completezza)

| Prodotto | Cosa c'è di pubblico | Fonte |
|---|---|---|
| AMD MEXT | Acquisto del 15/6/2026, condizioni non rese note; prima di AMD listino 3,99 $/GB/anno; nessun ricavo o numero di clienti dichiarato | M2 (M2088, M2093, M2092), J1024 |
| MemVerge | Nessun ricavo; ora fa memoria per agenti AI; Form D 11/2026 non leggibile (429) | M2036, W2023 bloccata, W2024 vuota |
| Liqid | Raccolti 150 M$ (ultimo round dic. 2021, Blocks & Files) o 224 M$ con una serie D (CB Insights): le due fonti non coincidono; nessun ricavo | W2020, W2026 |
| Virtuozzo | Nessun ricavo pubblico; "100,000+ businesses ... 1,000+ partners"; punta a "100% channel" | O2064, W2021, W2022 |
| Proxmox | Bilancio abbreviato: attivo 44,1 M€ (2025), patrimonio netto 24,9 M€, risconti passivi 15,2 M€, 41 dipendenti; **nessuna cifra di ricavi**; 60.000+ aziende con abbonamento (dato del venditore) | W2017, W2018, K2025 |
| Microsoft Hyper-V | Incluso in Windows Server, nessun ricavo separato. Nessuna memoria a livelli: solo Dynamic Memory e smart paging [W2035, W2036] | — |

Nota: Hyper-V conta come **destinazione** dell'uscita da VMware (43% di chi sposta carichi, K2020) e come posto dove
il cliente perde il tiering: rafforza l'angolo "dentro la VM, qualsiasi hypervisor" [deduzione].

---

## Cosa non ho potuto verificare

- Il 60% di licenze vSphere Standard è riferito da The Register ("we're told"), non da Broadcom per iscritto [W2042].
- L'esclusione della memoria a livelli da vSphere Express viene da materiali dei distributori e da un blogger, non
  da una lista ufficiale Broadcom [W2051, W2053].
- Il prezzo di listino di vSphere Standard 8: non trovato (cercato). C'è anche una contraddizione: Atonement scrive
  che Standard è stato "discontinued ... with no renewal path" [W2049], mentre Broadcom (dic. 2025) dice che resta
  in vendita [W2042] e l'annuncio di novembre 2026 lo tiene in vendita nell'UE fino al 31/10/2027 [W2053]; i termini
  di licenza di maggio 2026 esistono [W2045]. Vale la frase dell'annuncio Broadcom, ma va riletta sulla fonte
  ufficiale (non scaricata).
- Quota di VM Linux contro Windows negli ambienti VMware e Nutanix: nessun dato trovato. È il limite più grande del
  "modo dentro la VM".
- Se un agente dentro la VM che riduce la RAM della VM è accettato dal supporto VMware: non trovato.
- Se il passthrough di un NVMe (requisito di MEXT dentro la VM [M2006]) blocca vMotion su vSphere 8: deduzione, non
  verificata.
- Prezzo dell'NVMe nel calcolo: equivalenza Lenovo (1,6 TB ≈ 128 GB di DRAM) presa da J1, IPOTESI; cliente tipo da
  96 core e +768 GB: IPOTESI.
- Ricavi di Proxmox, Virtuozzo, MemVerge, Liqid, MEXT: non pubblici. Ricavi VMware di Rimini Street: non separati.
- Prezzi di Nutanix (per core) e di Element: non pubblici.
- Nessun cliente contattato (regola del giro).

## Classifica delle coppie prodotto + angolo (dalla più forte)

1. **VMware Memory Tiering + clienti vSphere Standard/Enterprise Plus 8 nell'UE (fino a ottobre 2028) e paesi EMEA
   senza VVF.** La pagina VMware esclude il tiering da queste edizioni [W2028, W2029]; la via ufficiale costa più
   della RAM dove resta solo VCF (87.702 contro 31.404 $ nel caso tipo) [calcolo W2_angoli]; il modo dentro la VM
   evita il cambio di edizione.
2. **Nutanix AHV + clienti in produzione con HA (e PMI di Element dal 2027).** Overcommit fermo a 1,33x e
   sconsigliato in produzione, niente software sull'host, e Nutanix stessa consiglia lo swap dentro la VM [J1009,
   W2047, W2056]; 32.770 clienti, 80.256 $ di ARR medio [W2013, calcolo].
3. **VMware vSphere Express + piccoli clienti (≤128 core).** Express nasce senza tiering [W2051, W2053] e costa
   9.600 $/anno; ma è nuova, Broadcom sceglie chi la compra e potrebbe aggiungere il tiering: più incerta della 1.
4. OpenShift Virtualization Engine + clienti che vogliono densità prima del 2028: debole, Red Hat lo costruisce [O1].
5. Sangfor + chi è fuori dalla Cina: non è un angolo preciso [W2040].
6. Penguin (CXL) + virtualizzazione generale: ricavi di hardware, si sovrappone all'idea DDR4+CXL [W2006, memo].
