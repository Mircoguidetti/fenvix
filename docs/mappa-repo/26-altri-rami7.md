## Gruppo 26-altri-rami7

Sintesi. Questo gruppo raccoglie file che stanno solo su tre rami remoti (festive-planck-nqs3n9, project-thread-q3seng, project-thread-mg53jk), scritti tra l'11 e il 14 dicembre 2026. Raccontano tre filoni:
- **Filone Java/NameNode (11-12/12, ramo festive-planck):** esperimenti di laboratorio sull'idea attiva "JVM con oggetti caldi/freddi separati". (a) CacheService (G1, limite cgroup): con metà memoria il p999 peggiora 25-50 volte se caldi e freddi sono mescolati; separandoli (ordinati o fuori heap) torna a pochi ms, ma il p99 resta ~10-20 volte la base. (b) Esperimento 1 pageout (11/12): Linux comprime l'heap di ZGC in zram, ma senza separazione non si risparmia (+16/+28%) e un GC completo annulla tutto (0%): "la modifica al GC serve"; con dati testuali separati −37%. (c) Esperimento 2b (11-12/12): NameNode Hadoop 3.5.0 vera, 4 M file; dal 15,3% dell'esperimento 2 si arriva al 23,0% (zstd) e 27,2% (disco) con JVM regolata (SoftMaxHeapSize + MALLOC_ARENA_MAX=2); nel caso Yahoo (8 M file, 30% caldi, fonte GreenHDFS) disco 21,3%, compressione "per oggetti" 20,1% (MISURATO + calcolo). Il "44%" contro la JVM non regolata "non è il numero da vendere". Prossimo passo dichiarato: prototipo (traguardo 2).
- **Filone agenti/app builder (10-12/12):** esperimento 0 (zram nelle attese: −66% di memoria; "ricalcolo" −78,5%), esperimento 1 dev server (spegnere Vite non rompe l'anteprima finché l'utente non apre parti nuove o ricarica; riaccensione 0,5-0,7 s; RAM ~155 MiB PSS), esperimento 2 radiografia (nelle sandbox SWE quasi nessun programma resta acceso: language server 0,07%, dev server 0,22% su 10.000 traiettorie → primo cliente = app builder; app vera Lovable ~382 MiB PSS di dev server). Autorizzati da Mirco il 12/12 ("Si" al blocco 1).
- **Filone ricerca idee "OLIX da zero" (14/12):** schede W1 (shock della RAM: idea A JVM a due heap tipo TeraHeap "candidato forte da provare", prova non autorizzata; RAM non più cara dell'SSD in rapporto, ritirato l'1,87), W2 (esperti scarsi: pratiche edilizie/RTI "debole, il più promettente", MDR, condoni, rete elettrica, farmacovigilanza; fuori dal filone Java), Y1-Y3 (tiering memoria VM per provider VPS contro AMD MEXT: "candidato debole-medio, NON scartato"; modello di prezzo unico 25% del risparmio = 1,20-1,32 $/GB liberato/anno; MEXT 3,0-33 volte più caro per GB liberato; valore del Δ rispetto a zswap/DAMON/Senpai non ancora misurato).
- **Filone FPGA (14/12, ramo mg53jk):** piano di simulazione RTL su FPGA AWS F2: 21-28 settimane, 1.184,98 $; verificato che le 8 FPGA di f2.48xlarge non si parlano direttamente (rischio fase 4).
Nessuna idea viene chiusa in questi file; più volte è scritto "non chiude niente" o "NON scartato". Due file (`prezzo_mext.py`, `exp0-agenti/README.md`) esistono anche su claude/agenti con differenze di una frase.

### `docs/ricerca-idee/temi/W1-shock-ram.md` (415 righe) — LETTO TUTTO
Ramo: origin/claude/festive-planck-nqs3n9. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: scheda tema "W1 – shock della RAM" del giro "OLIX da zero" (14/12/2026), versione 2 corretta dopo `revisione-W1-giro1.md`. Prezzi DRAM 2026-2028 (TrendForce, Samsung, OVH, Hetzner, AWS), rapporto prezzo RAM/SSD, valore di 1 GB di RAM non comprato con tre metodi, mappa del software legato alla DRAM, 5 idee (A JVM a due heap tipo TeraHeap, B tiering VM KVM, C cache Redis su SSD, D rightsizing Kubernetes, E SAP HANA).
- Decisioni con data (14/12/2026, Claude come ricercatore, dopo rilievi del revisore):
  - Ritirata l'affermazione del giro 1 "RAM 1,87 volte più cara dell'SSD, confermato": le fonti danno 0,86-1,87, quelle concordi ~0,9-1,1.
  - Sostituito il "2-8×" di TeraHeap (preprint arXiv) con 1,3-4,6× (versione pubblicata ASPLOS 2023).
  - Accettato rilievo S6 (valore basso A sale a 24,1-26,3 $/GB). Tolta la "finestra 1-3 anni" per l'upstream QEMU (deduzione senza dati).
  - Idea A (JVM a due heap, Spark): "candidato forte da provare"; prova descritta ma NON fatta ("non autorizzata da Mirko").
  - Idea B: candidato debole. Idea C (Redis su SSD): scartata per difendibilità (Kvrocks gratis, AWS data tiering). Idea D (K8s): scartata, regola severa violata. Idea E (HANA): scartata, esiste Native Storage Extension.
- Numeri:
  - TrendForce: 2Q26 +58-63% DRAM convenzionale; 3Q26 +13-18% DRAM server; 4Q26 +10-15% convenzionale (server senza numero); 1Q27 +3-8% (terza mano); 2H27 piatto; calo dal 1Q28 (RIPORTATO).
  - HBM/wafer DRAM: ~18% fine 2025, ~22% fine 2026, ~30% fine 2027 (RIPORTATO, TrendForce/Samsung).
  - Samsung 64 GB RDIMM 1.240 $ = 19,4 $/GB contratto (RIPORTATO, Reuters lug 2026); Counterpoint 12 $/GB (nov 2025); WWT 40 $/GB RDIMM, NVMe 1 $/GB (DICHIARATO, venditore); Amazon 38,9-43,8 $/GB, mediana 40,9 $/GB (dic 2026, RIPORTATO); NVMe U.2 504 $/TB; VDURA SSD 30 TB 22.600 $ (DICHIARATO).
  - OVH: DDR5 x6 rispetto a un anno prima (DICHIARATO, blog Klaba 17/8/2026); indice giugno 2026 RAM 604, SSD 323; "x9 a settembre, x12 inizio 2027" (seconda mano); rincari server +51%/+28%/+87%.
  - Hetzner AX102: 104 → 259 €/mese (+149%; +113% primo anno, +136% su 36 mesi) (STIMATO, calcolo su dati RIPORTATI); RAM 140 $/mese ogni 64 GB.
  - Valore GB non comprato: A acquisto 19,8-43,2 $/GB netto; B Hetzner 24,5-36,3 $/GB-anno; C AWS 2,74-2,87 $/GiB-mese on-demand, 1,23-1,32 riservata; EMR Serverless 4,22 $/GB-mese (STIMATO, calcoli `W1_valore_gb_v2.py` + awk).
  - AWS r6i→m6id: risparmio solo 5,8% (9,6% riservata); r6id→m6id 21,4-21,5% (STIMATO). RAM = 47-48% del prezzo r6i.xlarge, 45% in EMR Serverless (STIMATO).
  - TeraHeap: 1,3-4,6× meno DRAM in Spark, 1,2× Giraph; a pari DRAM fino a +73% Spark, +28% Giraph; +21-48% su G1 (RIPORTATO, ASPLOS 2023).
  - Risparmio per 1 TB RAM executor: on-prem 3,4-22,1 k$; hosting 4,2-18,6 k$/anno; cloud con NVMe 2,5-17,7 k$/anno; EMR Serverless 8,6-25,9 k$/anno; quota nostra 30% (STIMATO, ipotesi riduzione 17-50%).
  - NameNode: 4,8 PB su 200 host → 12-36 GB heap; due NameNode = 0,5-3,2 k$ di RAM: "valore piccolo" (STIMATO).
  - Databricks 7 miliardi $ ricavi annualizzati (RIPORTATO); Azul sondaggio 41% (DICHIARATO); VMware 2× VM, <5% perdita, -40% TCO (DICHIARATO); K8s uso memoria 20% (DICHIARATO, CAST AI); Meesho 300 GB con 45 GB RAM (DICHIARATO); HANA ~940-1.000 $/GB licenza 2021 (RIPORTATO).
  - Repo TeraHeap: righe TeraHeap in gc/parallel 225, in g1 0, in z 0; ultimo commit 17/7/2025 (MISURATO, lettura repo).
- Domande aperte: prezzo contrattuale DDR5 server a dic 2026; post originale Klaba; previsioni 2028-30; quanta parte dei job Spark usa oggetti Java nell'heap; TeraHeap su Spark SQL, contro G1 a DRAM ridotta, su JDK 21; se la prova si fa sulla macchina 4 CPU/16 GB; licenza di `allocator/` e `tera_malloc/`; se un cliente paga a percentuale.
- Collegamenti: `revisione-W1-giro1.md`, `risposta-revisione-W1-giro1.md`, `calcoli/W1_valore_gb_v2.py/.awk/.out`, `calcoli/W1_rapporto_ram_nvme.out`, `calcoli/W1_risparmio_A_v2.py/.awk`, `W1_risparmio_idee.*`, `prendi.py`; fonti W1xxx, W4xxx, RBxxx, U10xx, T10xx, S1014.

### `docs/ricerca-idee/temi/W2-esperti-scarsi.md` (514 righe) — LETTO TUTTO
Ramo: origin/claude/festive-planck-nqs3n9. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: scheda tema "W2 – esperti scarsi che bloccano un settore" (giro OLIX da zero, versione 3 del 14/12/2026, dopo due revisioni). Quattro settori: fascicolo tecnico dispositivi medici MDR (idea A), pratiche edilizie Italia (B-progettisti: ricostruzione stato legittimo/RTI; B-comuni: triage condoni), studi di connessione alla rete elettrica (C), farmacovigilanza (D). Tesi comune: l'esperto legge documenti e li confronta con regole; il ritardo viene da pratiche incomplete; il modello è "l'agente prepara, l'esperto firma". Tutte le idee restano deboli sulle caratteristiche OLIX 2 e 3. Fuori dal filone Java/RAM.
- Decisioni con data (14/12/2026, Claude ricercatore, dopo revisioni giro 1 e 2):
  - Classifica finale: 1 B-progettisti "debole, il più promettente"; 2 A MDR debole; 3 B-comuni debole condizionato alla legge di bilancio; 4 D debole; 5 C "quasi scartato". "Nessuna idea è scartata".
  - B era "candidato forte" nella versione 1: declassato (permessi ~1% dei titoli, nessun pagamento italiano per la pre-istruttoria, condono non legge).
  - Tolti: anno 2024 dal calcolo MDR (gonfiato dalle scadenze Reg. 2023/607); "metodo 2" del giro 1 (0,8-1,3 miliardi); tetto 345-690 M€ RTI; "2,0 milioni di accessi agli atti"; totale farmacovigilanza 300-1.200 M€; frase "meno ruolo NB per IIa/IIb" (errore).
  - Corretto 12.785 → 15.919 accessi agli atti Bologna 2018.
  - Prova Regulor "gratis, subito, se Mirko dice sì" (non fatta).
- Numeri:
  - MDR: 31.101 domande da sempre, 6.060 certificati QMS, 3.199 di prodotto; 4.897 FTE NB; 92% NB vede rinvii dei fabbricanti (RIPORTATO, W2005). Finestra pulita ott 2024-ott 2025: domande 3.351, accordi 3.697, certificati 4.230; spesa 24-193 M€/anno (STIMATO, `W2_giro2.py/.awk`). Pre-verifica 16-21 M€/anno al prezzo Johner, 77-97 M€ al prezzo TEF pieno, 8-10 M€ ridotto (STIMATO). Johner esperimento 4.900 € (DICHIARATO); TEF 23.000 € pieno / 2.300 € (RIPORTATO); Eurofins 255-285 €/ora (DICHIARATO); Flinn 20 M$ (RIPORTATO). Giro NB evitato 2.550-16.250 € (STIMATO, ore ipotesi).
  - Edilizia Bologna 2017-2025: 77.470 titoli, CILA 65,7%, SCIA 33,4%, permessi 0,93% (RIPORTATO). Bologna 2018: 15.919 accessi agli atti per 7.159 titoli = 2,2 (STIMATO su dati RIPORTATI); archivio 958.266 pratiche; tempi accesso 90 → 10-15 giorni. Geometri: 1,29 M pratiche/anno, 53% con difficoltà, 132.000 bloccate (DICHIARATO, parte interessata).
  - Condono: 4,26 M o ~3 M domande (RIPORTATO); accordo 13/12: 1.700-9.800 persone a tempo pieno (STIMATO, ore ipotesi 2-8); 228-366 volte la velocità storica di Bologna (STIMATO).
  - RTI: CRIF RES 650 € + IVA, Immodoc 490 € IVA incl. (DICHIARATO); Como 717,60 €; Firenze 800-2.000 € (RIPORTATO). Compravendite 2025: Italia 766.757, ER 68.348, Toscana 51.566, prov. Bologna 15.817 (RIPORTATO, OMI). Spesa RTI prov. Bologna 6,4-10,3 M€/anno; tetto ER+Toscana 48-78 M€ (STIMATO).
  - Normo.ai 1,3 M€ fatturato, ~1.500 contratti, ~870 €/contratto (RIPORTATO + deduzione); Blumatica 99 € + IVA.
  - Comuni: software SUE 3.600-4.100 €, contributo PNRR 5.898,31 €; affidamento diretto < 140.000 € (RIPORTATO).
  - Rete elettrica: 830 GW in coda in 8 paesi; Italia 341 GW, 6.097 pratiche (RIPORTATO); penali FERC 60.000-150.000 $ per 60 giorni (STIMATO).
  - Farmacovigilanza: 2,5 M casi/anno FAERS; "fino a 8 ore" (Capgemini) / "oltre 3 ore → <10 min" (Graph AI) (DICHIARATO); risparmio 85-450 € a caso (STIMATO); Graph AI 13,3 M$; GreenLite 49,5 M$ (RIPORTATO).
- Domande aperte: quota nazionale CILA/SCIA/permessi; tempi Soprintendenze; testo finale del condono; quota RTI fuori Bologna; cosa fanno Regulor e Cementum.AI; fascicolo digitale DDL edilizia; spesa MDR dopo il 2028; riforma MDR approvata?; ore reali (ipotesi); prezzi Johner AI TD review; chi firma in farmacovigilanza.
- Collegamenti: `istruzioni-giro-olix-da-zero.md`, `istruzioni-ricercatori.md`, `revisione-W2-giro1.md`, `risposta-revisione-W2-giro1.md`, `revisione-W2-giro2.md`, `risposta-revisione-W2-giro2.md`, `calcoli/W2_giro2.*`, `W2_mdr_v2.*`, `W2_edilizia_v2.*`, `W2_fv_v2.*`, `W2_mdr.*`, `W2_edilizia.*`, `W2_fv.*`, `W2_rete.*`; fonti W2xxx, W3xxx, RAxxx, RPxxx, RJxxx.

### `docs/ricerca-idee/temi/Y1-mext-e-pool.md` (298 righe) — LETTO TUTTO
Ramo: origin/claude/festive-planck-nqs3n9. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: ricerca del sottoagente Y1 (14/12/2026) sull'idea "software per provider VPS KVM/Proxmox che sposta la memoria fredda delle VM su NVMe locale e/o nella RAM di altri server". Quattro domande: AMD MEXT (CPU, host o guest, core per VM, prezzo, clienti, pool in rete); chi vende pool di RAM in rete senza CXL; cosa dà già la configurazione Linux/Proxmox (KSM, ballooning, zswap, memory.reclaim, DAMON, memtierd, Senpai, Swap Tiers); cosa resta di difendibile per noi. Contiene il "Modello di prezzo unico" valido per Y1, Y2, Y3. Corretto dopo "revisione Y giro 1".
- Decisioni con data (14/12/2026, Claude/sottoagente Y1):
  - Esito: "candidato debole-medio, NON scartato".
  - Regola di Mirko "se basta una configurazione non è un prodotto": lo spostamento delle pagine fredde su NVMe in sé NON è un prodotto; il valore deve venire dal prefetch predittivo dall'host e dalla misura garantita del risparmio.
  - Modello di prezzo unico: pilot fisso, poi 25% del risparmio verificato (GB liberati in più rispetto alla configurazione gratuita × prezzo RAM contratto / 5 anni).
  - Correzioni dopo revisione Y giro 1 (A2, A3, A5, controllo #3, C1): "solo AMD" e "solo nella VM" sono regole di supporto, non limiti tecnici provati.
  - Prossimo passo (misura gratuita proposta in `notte-14-12.md`) solo con il "sì" di Mirko.
- Numeri:
  - MEXT: 3,99 $/GB-anno prima dell'acquisto AMD (DICHIARATO); slide SDC 2025 implicano 7,50-7,62 $/GB-anno (STIMATO da dati DICHIARATI); 1-2 core per istanza; requisiti 64 GB+ DRAM, 8+ core, NVMe dedicato, niente swap (DICHIARATO).
  - Caso interno AMD: 58 TB per ~601.000 $ contro 3,3 M$ di DRAM = risparmio 82%, ~10,4 contro 56,9 $/GB (DICHIARATO + calcolo); "initial 145 systems", ~5 M$ DRAM evitata (DICHIARATO).
  - Prestazioni MEXT: 87-99,7% con metà DRAM, +40% lavoro su VM Azure (DICHIARATO). Test Azure HX 1,4 TB DRAM, 174 CPU + 2 riservate.
  - Nostro prezzo: 24,1-26,3 $/GB RAM contratto → 1,20-1,32 $ per GB liberato per anno (STIMATO); MEXT costa 3,0-3,3× (caso B) o 6,1-33× (caso A) per GB liberato (STIMATO, `Y_modello_unico.py/.awk`).
  - Liqid fino a 100 TB a 32 host; DAMON_RECLAIM soglia default 120 s (RIPORTATO).
- Domande aperte: prezzo MEXT dopo AMD; se rifiuta Intel e se gira sull'host Proxmox; base del prezzo (GB totali o su flash); brevetto; dimensione tipica VPS; Swap Tiers; prezzo/clienti Kove; prefetch dall'hypervisor su VM piccole non misurato; guadagno in più rispetto a zswap/DAMON/Senpai non misurato.
- Collegamenti: `memo-14-12-riferimento.md` (fonti K2030, K2031, K2035, M2006, M2021, M2040), `calcoli/Y1_prezzi_mext.py/.awk/.out`, `calcoli/Y_modello_unico.py/.awk`, `lab/pool-misura/README.md`, `notte-14-12.md`, schede S1, S2, S3, Y2, Y3; fonti RV001-002, Y1001-Y1038, RW004-006, RX001.

### `docs/ricerca-idee/temi/Y2-ram-ferma-dati-pubblici.md` (174 righe) — LETTO TUTTO
Ramo: origin/claude/festive-planck-nqs3n9. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: ricerca Y2 (14/12/2026) che sostituisce due incognite della scheda S3 (tiering memoria VM per provider VPS) con dati pubblici: (1) quota di RAM assegnata e non usata, misurata su tracce Google 2011 e Alibaba 2018 (contenitori, non VM: nessun dataset pubblico raggiungibile ha VM con memoria usata e assegnata); (2) latenza NVMe lettura 4 KiB a coda 1. Poi valore del "candidato 1" su 100 server con il modello di prezzo unico. Corretto dopo revisione Y giro 1 (C1, A1, M4, M5, M6, M7).
- Decisioni con data (14/12/2026, ricercatore Y2): superati i numeri vecchi 9.700-61.500 €/anno (usavano il listino CX23); il 22,9% di Alibaba è solo "scenario alto", non limite fisico (rilievo M7 accettato); il terzo VPS (38 µs) tolto dalla conferma (M5); "non è un motivo per chiudere il candidato 1": serve il Δ misurato in `lab/pool-misura`.
- Numeri:
  - Google 2011 (197.029 task, 2,83 ore): non usata per task media 64,0%, mediana 71,3%; parco pesato 49,3% (Python) / 44,0% (awk, prima request); senza page cache non mappata 55,0%; server liberi mediana 51,3%, parco 53,8% (MISURATO). Coerente con Reiss et al. "circa 50%" (RIPORTATO).
  - Alibaba 2018 (67.436 contenitori, parte del file): media 19,7%, mediana 8,1%, parco 22,9%; server liberi mediana 9,3%, media 11,9% (MISURATO). Memtrade dice "almeno 30%" libero (RIPORTATO): discrepanza non risolta.
  - 15% dei task Google cambia request; 6.168 partono con request < 1/10 della finale (MISURATO).
  - Latenza coda 1: Micron 7450 80 µs, Kioxia CM6/CD6 90 µs, Gen5 60-90 µs, CD9P-R ~30 µs (DICHIARATO); 3 VPS medie 119/89/38 µs, p99,9 268/157/561 µs (RIPORTATO, blog con conflitto d'interesse). Hetzner Volumes 5.000/7.500 IOPS (DICHIARATO).
  - Valore tiering intero, 100 server (90 limitati dalla RAM, ipotesi S3), K 4,8-22,9%, R 256-768 GB: 1.399-26.988 $/anno; con 512 GB 2.800-18.000 $/anno (STIMATO, `Y_modello_unico.py/.awk`). Prezzo unico 1,20-1,32 $/GB liberato/anno.
  - K scenari: Google 4,8-6,4%, Meta 7-19% e 20% (RIPORTATO, da RG).
  - ~0,9 GB scaricati; 3,4 GB di CSV Alibaba cancellati dopo il calcolo.
- Domande aperte: traccia di VM vere; quota "usata ma fredda"; significato di `mem_util_percent`; rappresentatività dei campioni; latenza coda 1 Micron 7500/PM9A3/CD8P; dischi di Hetzner/OVH/Scaleway; il 90% di server limitati da RAM (ipotesi); Δ rispetto alla configurazione gratuita (misura in corso, non disponibile).
- Collegamenti: schede `S3-*.md`, Y1, Y3, RG, `calcoli/Y2_ram_ferma.py/.awk`, `calcoli/Y_modello_unico.py/.awk`, `lab/pool-misura/README.md`; fonti Y2001-Y2022, R3007, S5004, S5005, S3002 (Memtrade).

### `docs/ricerca-idee/temi/Y3-clienti-vps-prezzo.md` (195 righe) — LETTO TUTTO
Ramo: origin/claude/festive-planck-nqs3n9. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: ricerca Y3 (14/12/2026): elenco di 15 provider VPS/hosting su KVM/Proxmox con prova letta (Hetzner, OVHcloud, netcup, Hostinger, Ikoula, Webglobe, Squark, HorizonIQ, EdgeUno, X2com, Seeweb, Infomaniak, VEXXHOST, RackNerd + Contabo senza prova KVM); prezzo RDIMM 64 GB a dicembre 2026; quota della RAM nel costo server; spesa RAM di un provider; confronto prezzo noi contro MEXT col modello unico; aumenti di prezzo dei provider nel 2026. Corretto dopo revisione Y giro 1 (M1, M2, M3, M8, C1, B2, B3, A4).
- Decisioni con data (14/12/2026): esito "candidato debole-medio, NON scartato", come Y1 ("deciso da Claude, da rivedere"). Superato il confronto vecchio (25% una tantum contro MEXT su 5 anni). Corretto il "512 GB da HorizonIQ" (era RAM delle VM). Prezzo dic. 2026 stimato in contratto, non dettaglio.
- Numeri:
  - RDIMM 64 GB: contratto 450 → >900 $ (4Q25→1Q26, RIPORTATO Counterpoint); 1.240 $ giugno 2026 (RIPORTATO); stima dicembre 1.541-1.683 $ = 24,1-26,3 $/GB (STIMATO); Amazon 2.488 e 2.799,99 $ (RIPORTATO); usato 890-1.200 $, +310% (RIPORTATO).
  - Quota RAM nel costo server: intervallo usabile 50-75% (RIPORTATO, fonti in disaccordo; Gartner 59% non verificato; Creative Strategies si contraddice 40-50% vs 65-70%).
  - Spesa RAM: 100 server 0,62-2,02 M$ installata, 123.000-404.000 $/anno; 1.000 server 6,2-20,2 M$, 1,23-4,04 M$/anno (STIMATO, valore di rimpiazzo).
  - Server 512 GB: noi 62-337 $/anno (10-50% risparmio); MEXT caso B 204-1.021 $; caso A 2.043 $ (STIMATO). MEXT 3,0-3,3× (B), 6,1-33× (A). Cliente tiene 75% con noi, 17-24% con MEXT caso B (STIMATO).
  - Provider: OVHcloud FY26 1.145,1 M€ (Private Cloud 690,4, Public 255,1), 250 MW / 140 MW; IONOS 1.316,9 M€, 6,63 M clienti; DigitalOcean 901 M$ (2025); Contabo 500.000 VPS, 275.000+ clienti; HorizonIQ VMware >500.000 $/anno → Proxmox ~15.000 $; Squark 2.000 core e 30 TB RAM per zona (DICHIARATO/RIPORTATO). OVH capex ~49,5 M€ componenti memoria e disco.
  - Aumenti 2026: Hetzner 15/6 +99% DE, +158% USA, ~+78% SG, CCX/CPX +107-204%; OVH +40-59%, gaming +87%; Leaseweb media +20% (USA +41%), VPS fino a +49%; Scaleway ~+2%. Forbice 14 voci +2% / +204%, mediana ~+37%, quartili +16% e +87% (STIMATO su dati RIPORTATI).
  - MEXT: 39 dipendenti, 3,99 $/GB/anno (RIPORTATO/DICHIARATO).
- Domande aperte: base del prezzo MEXT; prezzo dopo AMD; contratto esatto dicembre; KVM per Contabo/DO/Vultr/Linode/Scaleway/Leaseweb/UpCloud; fatturati dei provider medi; vita server 5 anni (ipotesi); R tipica; punti (2) "se lo fanno in casa" e (4) difendibilità non analizzati; Δ rispetto alla configurazione gratuita.
- Collegamenti: Y1 (sez. 1b, 1d), Y2 (sez. 3), `calcoli/Y_modello_unico.py/.awk`, `lab/pool-misura/README.md`; fonti Y3001-Y3065, RV002, Y1002, Y1008, Y1014, W1010, W1018, W4011, Y2020.

### `docs/rtl-fpga/MESI-E-SOLDI.md` (82 righe) — LETTO TUTTO
Ramo: origin/claude/project-thread-mg53jk. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: documento "Piano FPGA: dove vanno i mesi e i soldi" (14/12/2026, firmato @Mirco Guidetti come autore del doc). Piano di simulazione RTL su FPGA (stile Manticore) in 6 fasi: banco di prova RISC-V, compilatore (Parendi o CIRCT), core su 1 FPGA, 8 FPGA e chip grande, testbench veri, prodotto. Tempi e costi AWS (F2 con FPGA VU47P), punti deboli delle stime. Fuori dal filone Java.
- Decisioni con data (14/12/2026): soglie di stop: se la fase 2 dice che il 3× non è raggiungibile ci si ferma a 0 $; se si ferma la fase 3, spesa ~264 $. gstack non installato (installarlo chiede il sì di Mirko). Revisore esterno (altra istanza Claude): 3 giri, "VERDICT CLEAN" al giro 3.
- Numeri:
  - Durata 21-28 settimane = 4,8-6,5 mesi (STIMATO; conversione MISURATO).
  - Costo totale AWS 1.184,98 $ (conto MISURATO con `costi_piano.py` e `costi_piano_awk.sh`; ore STIMATE): f2.48xlarge 45 h = 712,80 $ (60%); sintesi Vivado m7i.4xlarge 340 h = 274,18 $ (23%); f2.6xlarge 100 h = 198,00 $ (17%); r7i.8xlarge 60 h = 127,01 $ fuori totale.
  - Per fase: 1: 0 $; 2: 0 $; 3: 263,95 $; 4: 604,22 $; 5: 158,40 $; 6: 158,40 $.
  - Prezzi orari: f2.48xlarge 15,84 $/h, f2.6xlarge 1,98, m7i.4xlarge 0,8064, r7i.8xlarge 2,1168 (MISURATO via Vantage); Francoforte F2 +25% (19,80 $/h) (RIPORTATO).
  - Core Manticore 545 LUT (DICHIARATO). Se le sintesi raddoppiano: 548 $ (MISURATO, calcolo).
- Domande aperte: ore e settimane senza misura; se le 8 FPGA si parlano direttamente (rischio fase 4); licenza Vivado per VU47P; memoria necessaria per la sintesi (macchina gratuita?); crediti AWS Activate; costi non contati (dominio, S3, dischi, rete).
- Collegamenti: `lab/rtl-fpga/script/costi_piano.py`, `costi_piano_awk.sh`, il piano FPGA, guida AMD UG973, Vantage.

### `docs/rtl-fpga/VERIFICHE-PIANO.md` (44 righe) — LETTO TUTTO
Ramo: origin/claude/project-thread-mg53jk. Non esiste su claude/agenti. Primo commit 2026-12-14.
- Cosa contiene: verifiche al piano FPGA (dal 14/12/2026): prezzi dal listino ufficiale AWS (Price List Bulk API, versione 20261211174825); se le 8 FPGA di f2.48xlarge si parlano direttamente; cosa fanno le azioni di AWS Budgets.
- Decisioni con data (14/12/2026): le 8 FPGA NON si parlano direttamente in modo supportato (re:Post AWS, GitHub aws-fpga issue 819 del 28/10/2026): in fase 4 ogni scambio passa dalla memoria della CPU = caso "rischio 1" del piano. Prossimo passo: misurare o ricavare il costo per ciclo RTL. Documento non ancora rivisto da gstack né dal revisore.
- Numeri: f2.6xlarge 1,98 / 2,475 $/h (US East / Francoforte), 24 vCPU 256 GiB; f2.12xlarge 3,96 / 4,95; f2.48xlarge 15,84 / 19,80, 192 vCPU 2048 GiB; m7i.4xlarge 0,8064 / 0,966; r7i.8xlarge 2,1168 / 2,5536 (MISURATO, lettura listino ufficiale con programma). Tutti uguali al piano.
- Domande aperte: latenza e banda FPGA → memoria CPU → FPGA su F2; ritardo con cui AWS Budgets vede la spesa.
- Collegamenti: `lab/rtl-fpga/script/prezzi_aws_ufficiali.py`, `lab/rtl-fpga/dati/prezzi_aws_ufficiali_14-12.txt`, MESI-E-SOLDI.md.

### Laboratorio "CacheService" (Java, G1, limite di memoria cgroup) — ramo origin/claude/festive-planck-nqs3n9, file `lab/…`, primo commit 2026-12-11, nessuno su claude/agenti

#### `lab/CacheService.java` (96 righe) — LETTO TUTTO
- Cosa contiene: servizio cache simulato in Java: n record (default 12 milioni, payload 100-300 byte), accessi Zipf (pochi caldi, molti freddi), chiavi calde sparse nell'heap (o ordinate con `sorted=1`), carico ad anello aperto a tasso fisso (default 20.000 richieste/s, 4 thread, 120 s + 20 s riscaldamento), latenza misurata dal tempo programmato (niente coordinated omission); 10% scritture che creano spazzatura nella old gen. Stampa p50/p90/p99/p999/max e p99 per finestre di 10 s.
- Decisioni: nessuna scritta. Numeri: solo parametri di default. Domande aperte: nessuna. Collegamenti: `run.sh` (non nell'elenco), batch*.sh.

#### `lab/CacheServiceC.java` (119 righe) — LETTO TUTTO
- Cosa contiene: "Step C": i record caldi (prima quota `hot`, default 10% per popolarità) restano oggetti nell'heap; i freddi vanno FUORI heap in buffer diretti (log append-only da chunk di 1 GiB + indice di offset), così il GC non li visita e il kernel può comprimere quelle pagine. Emula "una JVM che separa caldo/freddo E salta le regioni fredde nel GC". Classificazione caldo/freddo con oracolo (rango noto).
- Decisioni/Numeri/Domande: nessuno oltre i parametri. Collegamenti: batch4-6.

#### `lab/CacheServiceD.java` (131 righe) — LETTO TUTTO
- Cosa contiene: uguale a CacheServiceC (commento in testa identico, "Step C") più misure separate: tempo di servizio per tipo (hot_read, hot_write, cold_read, cold_write), tempo di coda (QUEUE, quota in ritardo oltre 50 µs).
- Collegamenti: batch7.

#### `lab/batch.sh` … `lab/batch7.sh` (8, 13, 9, 13, 11, 13, 8 righe) e `lab/batch.log` … `lab/batch7.log` (22, 11, 16, 17, 28, 15, 7 righe) — LETTI TUTTI
- Cosa contengono: script che lanciano `run.sh <tag> <limite MB> -Xms5g -Xmx5g -XX:+UseG1GC -- n=12000000 rate=20000 seconds=120 warm=20` e i loro log. Limite 0 = senza limite. batch: base e metà (1700 MB) e 75% (2550 MB) su CacheService. batch2: A = caldi già separati (`sorted=1`), B = senza scritture (`write=0`). batch3: ripete la parte di batch2 rimasta senza risultato (in batch2.log la terza `shalf3` ha solo "LOADED" e memoria, e nwbase/nwhalf/q75_2 mancano: log interrotto). batch4: CacheServiceC (fuori heap), base, metà della sua memoria massima (1604 MB) e limite assoluto 1700. batch5: curva 60/70/80% e 50% con statistiche kernel e con "HEADROOM=1" (controllore di margine). batch6: `vm.page-cluster=0` (readahead dello swap spento) a 70% e 50%, poi ripristinato a 3. batch7: CacheServiceD a 70% e 50%.
- Decisioni: nessuna scritta (data 2026-12-11 dal commit).
- Numeri (tutti MISURATO, 2,4 milioni di richieste per prova; p99/p999 in µs, max in ms; memoria = mem_usage max del cgroup):

| Prova | Limite MB | p99 µs | p999 µs | max ms | Note |
|---|---|---|---|---|---|
| base1-3 (CacheService) | nessuno (uso ~3.440-3.484) | 46-67 | 1.777-2.181 | 27-30 | |
| half1-3 | 1.700 (~50%) | 608-811 | 55.147-109.517 | 122-211 | |
| q75_1 / q75_2 | 2.550 | 1.686 / 1.844 | 30.376 / 19.934 | 133 / 103 | |
| sbase1 (sorted) | nessuno (3.430) | 82 | 2.399 | 25 | |
| shalf1-3 (sorted, metà) | 1.700 | 395-514 | 5.050-19.328 | 48-77 | caldi raggruppati: p999 molto migliore |
| nwbase1 (senza scritture) | nessuno (3.513) | 35 | 1.376 | 17 | |
| nwhalf1-2 | 1.700 | 567-631 | 4.257-6.289 | 73-75 | |
| cbase1 (C, fuori heap) | nessuno (3.131; max 3.209) | 32 | 1.321 | 13 | coldMB=2.075 |
| chalf1-3 (C) | 1.604 | 737-867 | 3.540-13.980 | 74-98 | |
| cabs1 (C) | 1.700 | 939 | 5.891 | 79 | |
| c60_1-2 | 1.925 | 698-755 | 2.395-2.807 | 28-31 | |
| c70_1-2 | 2.246 | 599-671 | 2.644-2.884 | 30-34 | |
| c80_1-2 | 2.567 | 380-396 | 2.511-2.553 | 26-32 | |
| c50v_1 | 1.604 | 857 | 4.321 | 75 | con statistiche kernel |
| c50h_1-2 (HEADROOM) | 1.604 (media 1.514-1.523) | 1.142 | 4.375-4.753 | 15-44 | |
| c70p0_1-2 (page-cluster 0) | 2.246 | 616-669 | 2.550-3.001 | 29-36 | |
| c50p0_1-2 (page-cluster 0) | 1.604 | 779-824 | 2.678-5.879 | 28-57 | |
| d70_1 (D) | 2.246 | 545 | 2.446 | 30 | |
| d50_1 (D) | 1.604 | 963 | 20.886 | 149 | |

  - Lettura (mia): con metà memoria la versione mista ha p999 25-50 volte peggiore della base; separare caldo/freddo (sorted o fuori heap) riporta il p999 a pochi ms, ma il p99 resta ~0,4-0,9 ms contro ~0,05 ms della base. p50 sempre 1-2 µs.
- Domande aperte: non scritte nei file; il p99 sotto limite resta 10-20 volte la base anche col fuori heap.
- Collegamenti: `run.sh` e `results/<tag>/max_usage.txt` (citati, non nell'elenco), CacheService*.java.

### `lab/confronto-pagine/prezzo_mext.py` (11 righe) — LETTO TUTTO
Ramo origin/claude/festive-planck-nqs3n9; primo commit 2026-12-12. **Esiste anche su claude/agenti con contenuto diverso**: cambia solo la docstring. Su questo ramo dice "serve solo a confrontare con la nostra stima precedente (100-300 $ per server l'anno, memo del 10 dicembre)"; su claude/agenti "serve solo a capire l'ordine di grandezza del prezzo di un concorrente".
- Cosa contiene: piccolo programma che calcola il costo annuo MEXT per server con 3,99 $/GB-anno (prezzo NON verificato, comunicato 7/4/2026 letto solo in un riassunto) in due casi: server 512 GB (256 DRAM + 256 flash) e 1.536 GB (768 + 768, brief AMD), se il prezzo vale per GB di flash o per GB totali.
- Decisioni: nessuna. Numeri: 3,99 $/GB-anno (DICHIARATO, non verificato); risultati 1.021/2.043 $/anno (512 GB) e 3.064/6.129 $/anno (1.536 GB) (STIMATO, etichetta mia; calcolati a mente dalle formule, programma non eseguito); stima precedente nostra 100-300 $ per server l'anno (STIMATO, dal memo del 10/12).
- Domande aperte: base del prezzo (flash o totale). Collegamenti: memo del 10 dicembre.

### `lab/exp0-agenti/README.md` (176 righe) — LETTO TUTTO
Ramo origin/claude/festive-planck-nqs3n9; primo commit 2026-12-12. **Esiste anche su claude/agenti**: differenza di una sola frase; questo ramo aggiunge nei limiti "Non dice niente su un programma Java che lavora di continuo, come la NameNode."
- Cosa contiene: Esperimento 0 (10-11/12/2026) sugli ambienti degli agenti di programmazione: agente simulato (Node) su progetto date-fns con language server TypeScript 7 (`tsc --lsp`, Go) e `vitest watch`, in cgroup v1; durante le attese del modello la memoria viene spinta in zram (lz4). Poi due misure del 12/12: "pulizia" (GC forzato nei processi Node prima di comprimere) e "ricalcolo" (spegnere language server e watcher durante l'attesa e riaccenderli all'annuncio del tool). Istruzioni per rifare tutto.
- Decisioni con data: 12/12/2026 corretta la tabella ("somma dei 20 turni", non "per turno"); 12/12 conclusione "La pulizia non riduce la memoria in questo ambiente"; "si confrontano solo prove dello stesso giro". Il ricalcolo è un risultato grande ma "da fare, sono mesi di lavoro" per dimostrarlo su sandbox vere.
- Numeri (MISURATO salvo dove scritto):
  - Esp. 0: memoria nelle attese 566 → 193 MB (−66%; awk 65,9%); lavoro 8.462 → 9.702 ms (+14,6%); sessione 261,3 → 262,5 s (+0,5%).
  - Pulizia: 188,0 / 190,7 (+1,4%) / 187,6 MB (−0,2%); lavoro 13.677 / 12.864 / 13.014 ms; GC toglie ~4 MB per pulizia; rumore 184-191 MB.
  - Ricalcolo v2: nessun prodotto 377,6 MB, sola compressione 181,3 MB (−52,0%), ricalcolo+compressione 81,2 MB (−78,5%); CPU 44,5 → 60,4 s (+35,7%, ~0,06 core); LSP mediana 5 / 27 / 2 ms. v1: 384,7 / 180,9 / 120,7 MB; CPU +146,8%; LSP 569 ms. v2 rispetto alla sola compressione −55,2% (v1 −33,3%).
  - Language server TS7 ~270 MB; cache file 164 MB (10-11/12) contro ~1 MB (12/12).
  - Ambar (arXiv 2611.35212): >90% core CPU fermi; processi del task 2,5-6% della memoria, ambiente 40-46%, harness 28%, piattaforma 24-27% (RIPORTATO).
  - Annuncio del tool 1,5 s prima (STIMATO, ipotesi). Macchina: kernel 6.18.44, 4 CPU, 15 GB.
- Domande aperte: agente vero; monorepo grande; confronto con concorrenti migliori (Ambar, AgentZip, aft); riaccensione di emergenza mai scattata; previsione del tool sempre giusta per costruzione; v2 cambia due cose insieme; causa della differenza di cache file non verificata; `pnpm install` ricostruito, non verificato.
- Collegamenti: `docs/memos/agenti-pulizia-runtime.md`, `docs/memos/agenti-ricalcolo.md`, script `agent.mjs`, `agent_v1.mjs`, `lsp_keeper*.mjs`, `squeeze*.py`, `run*.sh`, `analyze*.py`, `gc_hook.cjs`, `verifica_awk.sh`; cartelle `risultati/`, `risultati_pulizia/`, `risultati_ricalcolo/`.

### Esperimento 1 "dev server" — ramo origin/claude/project-thread-q3seng, cartella `lab/exp1-devserver/`, primo commit 2026-12-12, nessun file su claude/agenti

#### `lab/exp1-devserver/PIANO.md` (27 righe) — LETTO TUTTO
- Cosa contiene: piano dell'esperimento 1: negli "app builder" l'utente guarda l'anteprima mentre l'agente aspetta il modello; se si spegne il dev server per liberare RAM, cosa vede l'utente e quanto costa riaccenderlo? Ambiente copiato da Open Lovable (commit 806b8072): React + Vite 4 + Tailwind 3, `hmr: false`, riavvio già presente nel prodotto (`restartViteServer`).
- Decisioni con data: "Blocco 1, passo 1. Autorizzato da Mirco il 12/12/2026 ('Si' al blocco 1 senza chiave API)". 3 prove; secondo modo con curl.
- Numeri: nessuno misurato (porta 5173, 3 prove). Domande aperte: app minuscola, solo Vite, RAM di un'app vera non misurata. Collegamenti: `script/prova_anteprima.cjs`; codice Open Lovable (`e2b-provider.ts`, `app/generation/page.tsx` r. 954-960).

#### `lab/exp1-devserver/README.md` (60 righe) — LETTO TUTTO
- Cosa contiene: risultati dell'esperimento 1 (12/12/2026). Piano rivisto prima con plan-eng-review di gstack e revisore esterno (11 osservazioni, tutte applicate). Tre casi: A server spento senza ricaricare, B pagina extra (import dinamico) con server spento, C ricarica con server spento.
- Decisioni/conclusioni (12/12/2026): spegnere il dev server "non rompe l'anteprima finché l'utente guarda o usa parti già caricate"; si rompe se apre parti nuove o ricarica; alla riaccensione il client Vite ricarica la pagina da solo anche con `hmr: false` e perde lo stato. Idea non provata: un sostituto leggerissimo del dev server che tiene aperta la connessione e serve dalla cache i file già trasformati.
- Numeri (MISURATO): RAM dev server PSS 154-158 MiB a caldo, 186 MiB a freddo; RSS 208-212 / 241 MiB; riaccensione fino alla prima risposta 226-380 ms (Playwright), 274-508 ms (shell); fino a pagina servita 532-672 ms caldo, 726 ms freddo; avvio a freddo 301 ms, prima pagina 324 ms contro 92-147. Open Lovable aspetta 2 s + 10 s fissi (`viteStartupDelay`) (RIPORTATO dal codice).
- Domande aperte: app vere più grandi; Next.js e altri dev server; se gli utenti usano l'anteprima durante l'attesa; quante app generate hanno un ErrorBoundary; pagina 502 dietro il proxy E2B non verificata.
- Collegamenti: PIANO.md, script/*, risultati/*, Open Lovable `config/app.config.ts` r. 45, client Vite `client.mjs` r. 280-290.

#### File dell'app di prova: `lab/exp1-devserver/app/index.html` (2 righe), `app/package.json` (8), `app/postcss.config.js` (1), `app/src/App.jsx` (14), `app/src/Extra.jsx` (1), `app/src/index.css` (3), `app/src/main.jsx` (5), `app/tailwind.config.js` (2), `app/vite.config.js` (7) — LETTI TUTTI
- Cosa contengono: app React minima "App di prova": titolo, pulsante contatore (`#inc`, solo stato React), pulsante "Apri pagina extra" che carica `Extra.jsx` con `lazy()`/import dinamico; Tailwind; Vite su 0.0.0.0:5173, `strictPort`, `hmr: false`, `allowedHosts` per e2b/vercel/localhost. package.json: react ^18.2.0, vite ^4.3.9, plugin-react ^4, tailwind ^3.3, postcss, autoprefixer.
- Decisioni/Numeri/Domande: nessuno. Collegamenti: prova_anteprima.cjs.

#### `lab/exp1-devserver/app/package-lock.json` (2.194 righe) — CATALOGATO (letto con programma)
- Lockfile npm v3 dell'app: 147 pacchetti in `node_modules/`; versioni risolte react 18.3.1, vite 4.5.14. Serve a rifare l'esperimento con le stesse versioni. Nessuna decisione né numero di ricerca.

#### `lab/exp1-devserver/risultati/caldo1.json`, `caldo2.json`, `caldo3.json`, `freddo1.json` (52 righe ciascuno) — LETTI TUTTI
- Cosa contengono: uscita di `prova_anteprima.cjs` del 12/12/2026 15:09-15:10 UTC. Tutte e 4 le prove danno lo stesso esito: A titolo visibile e click funziona = true; pagina ricaricata da sola = true; contatore dopo riavvio "Cliccato 0"; pagina extra dopo riavvio = true; B pagina extra da spento = false; app in piedi dopo il fallimento = false; C ricarica da spento = false; errore "Failed to fetch dynamically imported module …/src/Extra.jsx" (3 volte).
- Numeri (MISURATO):

| File | avvio ms | prima pagina ms | RSS KiB | PSS KiB | riavvio ms | prima pagina dopo riavvio ms |
|---|---|---|---|---|---|---|
| caldo1 | 418 | 92 | 213.356 | 158.507 | 341 | 283 |
| caldo2 | 336 | 136 | 217.376 | 161.563 | 226 | 173 |
| caldo3 | 335 | 147 | 213.724 | 157.871 | 374 | 213 |
| freddo1 | 301 | 324 | 246.772 | 190.674 | 380 | 193 |

  Processo più grande: node (vite) ~117-121 MiB PSS; npm ~28-29 MiB; esbuild 12 MiB (42 MiB a freddo).
  Nota mia: il README dice PSS "154-158 MiB" a caldo; 161.563 KiB = 157,8 MiB, coerente.

#### `lab/exp1-devserver/risultati/verifica_tempi_caldo.tsv` (4 righe) e `verifica_tempi_freddo.tsv` (2 righe) — LETTI TUTTI
- Secondo modo (shell + curl). Caldo: avvio 508/274/387 ms, pronto 672/543/532 ms; freddo: avvio 372, pronto 726 ms; tutti "ok" (MISURATO).

#### `lab/exp1-devserver/script/analisi.py` (16 righe), `script/verifica_awk.sh` (9), `script/verifica_tempi.sh` (25), `script/prova_anteprima.cjs` (140) — LETTI TUTTI
- Cosa contengono: `prova_anteprima.cjs` (Playwright/Chromium): controlla porta libera, avvia `npm run dev`, misura tempo alla prima risposta 200, RAM come somma VmRSS e Pss (smaps_rollup) dell'albero dei processi, poi casi A/B/C e riavvio; scrive il JSON. `verifica_tempi.sh`: ciclo shell con curl e `date +%s%N`, con FREDDO=1 cancella `.vite`; misura anche main.jsx, App.jsx, index.css. `verifica_awk.sh`: rilegge i TSV e risomma RSS/PSS per processo dai JSON. `analisi.py`: mediane e medie dei JSON.
- Decisioni/Numeri: nessuno (timeout 60 s, attese 3-5 s). Collegamenti: risultati/*.

### Esperimento 1 "pageout" (ZGC + zram) — ramo origin/claude/festive-planck-nqs3n9, cartella `lab/exp1-pageout/`, primo commit 2026-12-11, nessun file su claude/agenti

#### `lab/exp1-pageout/RISULTATI.md` (63 righe) — LETTO TUTTO
- Cosa contiene: "Esperimento 1: Linux comprime davvero la memoria di ZGC?" (11/12/2026), "richiesto dal revisore esterno come primo traguardo, prima di modificare il garbage collector". JVM normale (OpenJDK 21.0.13, ZGC generazionale) con 12 milioni di record (~3,2 GB vivi, 10% caldi); un programma esterno espelle l'heap con `process_madvise(MADV_PAGEOUT)` verso zram lz4. Tre tipi di dati (random, text simile a metadati di file, zeros) × due disposizioni (mixed, segregated). Fasi A caricato, B dopo espulsione, C dopo 20 s di letture calde, D dopo GC completo.
- Decisioni/conclusioni (11/12/2026): Linux espelle e comprime la memoria di ZGC (il memfd non è un ostacolo); con dati comprimibili e caldi separati la DRAM netta scende del 37%; con dati incomprimibili risparmio nullo, "serve NVMe"; senza separazione si spende di più; "il garbage collector normale annulla tutto" (marcatura ZGC legge l'intestazione di ogni oggetto, `zMark.cpp:447` e `454`) = "prova misurata che la modifica al garbage collector serve"; i vecchi dati a zeri gonfiavano il risparmio di ~2 volte (prove precedenti "sbagliate").
- Numeri (MISURATO, una sola esecuzione per configurazione; DRAM netta MB, A/B/C/D): random mixed 3.459/3.307/3.998 (+16%)/3.459; random separati 3.495/3.343/3.359 (−4%)/3.495; text mixed 3.309/1.949/4.227 (+28%)/3.304; **text separati 3.306/1.943/2.082 (−37%)/3.258 (−1%)**; zeros mixed 3.525/691/3.204 (−9%)/3.524; zeros separati 3.524/682/967 (−73%)/3.524. Compressione lz4: random ~1,05, text ~1,95, zeros ~9. Espulsione 2,9-3,2 GB in 5-13 s (~230-650 MB/s). Letture calde 116-143 milioni in 20 s (separati) contro 80-87 milioni (mescolati). Leggere il 10% dei record sparsi riporta in RAM l'80% dell'heap. Macchina 4 CPU, 16 GB, kernel 6.18.
- Domande aperte: il prodotto (separazione fatta a mano con classificazione nota, GC non modificato); compressione dei dati reali (metadati NameNode); ritardi per richiesta non misurati; ripetibilità; compattazione di zram.
- Collegamenti: PageoutLab.java, pageout.c, run_exp1.py, results/.

#### `lab/exp1-pageout/PageoutLab.java` (119 righe) — LETTO TUTTO
- Cosa contiene: JVM di prova: crea N record con payload 120-319 byte di tipo random/text/zeros (text = stringhe tipo metadati HDFS: path, owner, perm, repl, size, mtime, blocks), caldi sparsi (`mixed`) o i primi N×hot (`segregated`); chiama System.gc(), stampa READY; su stdin "hot <secondi>" legge solo i caldi, "quit" esce.
- Decisioni/Numeri: nessuno (seed fissi 42, 7, 99). Collegamenti: run_exp1.py.

#### `lab/exp1-pageout/pageout.c` (66 righe) — LETTO TUTTO
- Cosa contiene: programma C che legge `/proc/<pid>/maps`, trova le mappature `memfd:java_heap` di ZGC e chiama `process_madvise(MADV_PAGEOUT)` a pezzi da 64 MB (percentuale opzionale). Stampa range, MB mappati e consigliati. Nessuna decisione/numero.

#### `lab/exp1-pageout/run_exp1.py` (130 righe) — LETTO TUTTO
- Cosa contiene: driver: per ogni tipo × disposizione svuota cache e compatta zram, avvia `java -XX:+UseZGC -XX:+ZGenerational -Xms256m -Xmx6g -XX:ZUncommitDelay=1`, aspetta 15 s, misura fasi A-D (RssAnon, RssShmem, Swap, majflt, mm_stat di zram, meminfo), chiama `pageout`, `hot 20`, `jcmd GC.run`; DRAM netta = RssAnon + RssShmem + zram usata. Scrive `results/exp1-<data>.json`. Parametri da env (RECORDS 12M, HOT 0,10, HEAP 6g, ZRAM /sys/block/zram1).

#### `lab/exp1-pageout/results/exp1-20261211-164920.json` e `exp1-20261211-165251.json` (184 righe ciascuno) — CATALOGATO (letto con programma)
- Dati grezzi dell'esperimento: il primo contiene le 3 prove "mixed", il secondo le 3 "segregated" (records 12.000.000, hot 0,10, heap 6g, zram lz4). Per ogni prova: READY (payload 2.512 MB random/zeros, 2.226 MB text), esito pageout (mappati 3.214 MB random/zeros, 2.922 MB text su 525-595 range; 4,9-12,6 s), letture calde, durata GC (2,8-4,4 s), e fasi con netDramMB, systemDeltaMB, zram orig/compr/used, heap residente, page fault maggiori (fino a ~821.000 dopo il GC). I valori netDramMB coincidono con la tabella di RISULTATI.md (controllato). Es. text separati C: zram orig 2.623 MB → compressi 1.340 MB, heap residente 296 MB, 75.801 fault; text mixed C: heap residente 2.425 MB, zram used 1.412 MB (memoria non restituita).

#### `lab/exp1-pageout/results/gc-random-mixed.log` (749 righe), `gc-random-segregated.log` (750), `gc-text-mixed.log` (1.090), `gc-text-mixed.log.1` (891), `gc-text-segregated.log` (1.185), `gc-zeros-mixed.log` (749), `gc-zeros-segregated.log` (797) — CATALOGATO (letto con programma)
- Log `-Xlog:gc*` di ZGC (OpenJDK 21.0.13.1 Ubuntu 24.04) delle 6 prove. In tutte, il GC System.gc() e quello da `jcmd` (Diagnostic Command) lavorano su ~3.214-3.344 MB → 2.918-3.210 MB vivi (47-52% dell'heap) in 1,8-4,1 s; il GC da jcmd dopo l'espulsione dura 2,5-4,1 s. `gc-text-mixed.log.1` è diverso: heap vivo solo ~276 MB (GC 0,27-0,29 s), quindi una prova più piccola (probabile prova di controllo o rotazione del log; non spiegato nei file).

#### `lab/exp1-pageout/results/gc-text-mixed.log.0` (21 righe) — LETTO TUTTO
- Log ZGC corto di una prova piccola: GC di warmup e allocation rate fino a 526 MB, System.gc() 280 → 276 MB in 0,178 s, Diagnostic Command a 15,98 s 282 → 276 MB in 0,224 s. Stessa taglia di `.log.1`: prova di controllo con pochi record (non dichiarato). Nessuna decisione.

### Esperimento 2 "radiografia" — ramo origin/claude/project-thread-q3seng, cartella `lab/exp2-radiografia/`, primo commit 2026-12-12, nessun file su claude/agenti

#### `lab/exp2-radiografia/PIANO.md` (76 righe) — LETTO TUTTO
- Cosa contiene: piano dell'esperimento 2: quanta memoria di una sandbox vera di agente, durante le attese del modello, sta in programmi ricostruibili dai file (language server, dev server, watcher, demoni di build)? Riga di mercato: componente che libera RAM delle sandbox per app builder e agenti di codice. Sandbox previste: OpenHands, SWE-agent (SWE-ReX), app builder (Open Lovable). Tracce NVIDIA Open-SWE-Traces (CC BY 4.0). Regola "ricostruibile" scritta prima dei dati (nel dubbio: non ricostruibile).
- Decisioni con data: "Blocco 1, passo 2. Autorizzato da Mirco il 12/12/2026"; soglia del memo `agenti-ricalcolo.md` almeno 25%, "sotto soglia non si chiude niente". Scelte "(DC) = deciso da Claude, da rivedere": app generata da script, stima delle attese da token/velocità, campione 2 agenti × 3 linguaggi × 3 tracce = 18 + 3 app builder. Revisione gstack (plan-eng-review + revisore esterno, 12/12/2026): 5 problemi gravi; piano corretto (DC): A fatto (conto tracce), B app builder con app vere da GitHub (pezzo principale), C prova Java con Gradle, D memoria a riposo di swerex-remote. Conclusione: nelle sandbox SWE quasi nessun programma resta acceso → "il nostro metodo non serve a quelle sandbox: conferma che il primo cliente sono gli app builder… Non chiude niente". `openhands-ai` 1.11.0 non contiene più il server della sandbox; tracce SWE-agent non arrivate.
- Numeri (MISURATO, da classifica_tracce): sfondo 0,67%, language server 0,07%, dev server 0,22% su 10.000 traiettorie; Gradle 103 traiettorie Java su 646 (16%); revisore su altre 7.500: stesso ordine.
- Domande aperte: attese stimate senza modello vero; tracce di modelli open (DeepSeek, Qwen, MiniMax), non Claude/GPT; programmi in più nelle sandbox di produzione (browser, plugin).
- Collegamenti: `docs/memos/agenti-ricalcolo.md`, `risultati/classifica_tracce.txt`, `/mnt/project-files/agenti/tracce/`, esperimento 1.

#### `lab/exp2-radiografia/risultati/classifica_tracce.txt` (15 righe) — LETTO TUTTO
- Cosa contiene: uscita di `classifica_tracce.py` (12/12/2026) su 4 file parquet (OpenHands minimax_m25/swe-rebench-v2 e qwen36_27b/scale-swe).
- Numeri (MISURATO): 10.000 traiettorie, 586.500 chiamate a tool (execute_bash 354.917, str_replace_editor 217.111, finish 10.000, think 4.471, fetch 1); lingue python 2.479, go 2.326, typescript 1.741, javascript 1.328, rust 854, java 646, php 582, c 37; sfondo 67 (0,67%), gradle 105 (1,05%; 103 java), maven 516 (5,16%), language server 7 (0,07%), dev server 22 (0,22%), watch 26 (0,26%), jupyter 2 (0,02%). Secondo conto del revisore (deepseek, 7.500 traiettorie): sfondo ≤0,6%, language server 0, gradle 81 (78 Java).

#### `lab/exp2-radiografia/risultati/app/Cripry_p-5833.log` (2 righe), `Cripry_p-5833.memstat` (42 righe), `Cripry_p-5833.proc.tsv` (6 righe) — LETTI TUTTI
- Cosa contengono: misura di un'app vera fatta con Lovable ("Cripry_p-5833") in container Node 20: pronta dopo 10 s, 3 pagine visitate (/meditation, /blog); memory.stat del cgroup dopo 30 s di attesa; processi con PSS e RSS.
- Numeri (MISURATO): memoria anonima (total_rss) 324.513.792 byte ≈ 309 MiB; cache file 174.505.984 byte ≈ 166 MiB; mapped_file 75 MiB; pgmajfault 793; swap 0. PSS per processo (KiB): npm 31.204, sh 436, node vite 133.095, esbuild (0.21.5) 226.672, bash 880 + 901. Somma dev server (npm+sh+vite+esbuild) ≈ 391.407 KiB ≈ 382 MiB PSS (calcolo mio); esbuild da solo ~221 MiB, molto più che nell'app minuscola dell'esp. 1 (12 MiB).
- Domande aperte: un solo campione; nessuna conclusione scritta nei file.

#### `lab/exp2-radiografia/script/classifica_tracce.py` (34 righe), `script/misura_app.sh` (32), `script/visita.cjs` (15) — LETTI TUTTI
- Cosa contengono: `classifica_tracce.py` legge parquet (colonne language, messages), estrae i comandi `execute_bash` e conta le traiettorie con regex per sfondo, gradle, maven, language server, dev server, watch, jupyter. `misura_app.sh` avvia l'app in container `mirror.gcr.io/library/node:20` (proxy e CA dell'host), `npm install` + `npm run dev` su porta 8080, aspetta fino a 600 s, visita con `visita.cjs`, attende 30 s, salva memory.stat del cgroup docker e PSS/RSS per processo. `visita.cjs` (Playwright) apre la home e fino a 8 link interni.
- Decisioni/Numeri: nessuno.

### Esperimento 2b "NameNode al 20%" — ramo origin/claude/festive-planck-nqs3n9, cartella `lab/exp2b-namenode-20/`, primo commit 2026-12-11 (calc_open.py 2026-12-12), nessun file su claude/agenti

#### `lab/exp2b-namenode-20/README.md` (164 righe) — LETTO TUTTO
- Cosa contiene: esperimento 2b (11-12/12/2026). Riga di mercato: "una JVM (HotSpot 21, ZGC generazionale) che separa gli oggetti caldi da quelli freddi e toglie dalla DRAM i freddi", venduta ad aziende con app Java a heap grandi, qui la NameNode HDFS. Domanda: l'esperimento 2 aveva dato 15,3% di DRAM netta liberata (soglia 20%): cosa serve per arrivare al 20%? Metodo: catalogo realistico (4 M file, 6 M blocchi, 42.021 cartelle, nomi tipo Spark/Hive/log, caldi = ultime 2 date su 20 = 10%), NameNode Hadoop 3.5.0 vera su JDK 21 ZGC, driver con 20 DataNode finte, block report ogni 20 s, 500 letture/s; RSS ogni 5 s; byte freddi in due modi (A heap dump + /proc/pid/mem, B dal catalogo XML); compressione lz4 in zram vero e zstd in Python; disco (swap su file del disco virtuale). Poi "prova dura" 8 M file con 30% caldi (caso Yahoo) e compressione "per oggetti".
- Decisioni/conclusioni (11-12/12/2026, Claude): "Risposta: sì, 23,0% con compressione e 27,2% con disco" (C6 regolata). Il 44% rispetto a C0 include la regolazione che il cliente può fare da solo: "non è il numero da vendere". Caso Yahoo: disco 21,3%, compressione per oggetti 20,1%, con remembered set ~20,7% (stima). "La scala non aiuta". La prova completa è il prototipo (traguardo 2).
- Numeri (MISURATO salvo dove detto):
  - Varianti JVM, RSS media MiB: C0 3.538; C1 SoftMax 3000 3.043; C2 2750 2.844; C3 2500 2.748; C4 ARENA 2 3.354; C6 SoftMax 2500 + ARENA 2 2.571. Block report ~494-544 ms. ~210.000 letture in 420 s. Raccolte minori da 90 a 262.
  - Byte freddi: file 687.435.320 (INodeFile 345,6 MB, nomi 241,0 MB, BlockInfo[] 100,8 MB); con cartelle 734.091.320; A = B al byte. Blocchi BlockInfoContiguous non contati (caldi per il block report, `BlockManager.java` r. 3381).
  - Compressione: zram lz4 2,80; zstd3 4 KB 4,81; con dizionario 5,62; blocchi 64 KB 6,57. Spesa zram +1,9%.
  - Disco: liberati 716.888 kB su 717.000; rilettura mediana 40 µs, p99 98 µs, max 5,2 ms (disco virtuale, non NVMe).
  - % DRAM netta (CALCOLO da misure): C6 zram lz4 17,5%, zstd dizionario 22,3%, zstd 64 KB 23,0%, disco 27,2%; C0 rispettivamente 12,7/16,2/16,7/19,8%.
  - GreenHDFS (RIPORTATO): 70% dei file non toccati in 20 giorni (Yahoo, 34 M file); con 70% freddi C6 scende a ~17,9% (zstd) e ~21,2% (disco) (STIMATO).
  - 8 M file 30% caldi: D0 RSS 6.038 MiB, D6 5.018; byte freddi 1.121.310.856; lz4 2,77, zstd 64 KB 6,26; disco liberati 1.095.032 kB, rilettura mediana 20 µs, p99 122 µs; D6: lz4 13,6%, zstd 17,8%, disco 21,3%. Fuori heap 563 → 848 MiB; NMT "GC committed" 344 MB.
  - Compressione per oggetti: K=1024 livello 3 13,37, livello 19 16,35; K=4096 15,18 / 19,04 (zstd normale 6,46/6,44); 16.407/16.407 e 4.102/4.102 blocchi ricostruiti identici. D6: 20,1% (awk 20,06%), 64 KB 19,9%; + remembered set 20,7% (STIMATO dal codice ZGC, 3,1% delle pagine). Decompressione blocco 255 KB zstd19 mediana 168 µs, p99 279 µs (Python).
- Domande aperte: non è una JVM modificata; zstd non misurato nel kernel; quota reale di file caldi; NVMe vero; scala oltre 4-8 M file; costo CPU del GC (raccolte ×2,9); togliere i dati del GC dalle pagine fredde (ipotesi); soglia di temperatura più corta; ricostruzione oggetti in C non misurata.
- Collegamenti: esperimento 2 (15,3%), script `calc20.py`, `calc_obj.py`, `calc_open.py`, `summ.py`, `run_cfg2.sh`, `snap_run.sh`, `queue*.sh`, `queue3.sh`, `pageout_disk.sh`, `gen_fsimage_xml.py`, `snapshot.py`, `analyze_hprof.py`, `cold_from_xml.py`, `compress_measure.py`, `objcomp.py`, `NNDriver.java`; `risultati/fonte_greenhdfs_kaushik2010.txt`; docs.kernel.org zram.

#### Configurazioni C0-C6, D0, D6: `risultati/<cfg>/config.txt` (2 righe ciascuno: C0_base, C1_soft3000, C2_soft2750, C3_soft2500, C4_arena2, C5_nmt, C6_soft2500_arena2, D0_8M_base, D6_8M_soft5000_arena2), `risultati/<cfg>/heap_info.txt` (4 righe ciascuno, stesse 9 cartelle), `risultati/<cfg>/nmt.txt` di C1, C2, C3, C4, C6 (2 righe) — LETTI TUTTI
- Cosa contengono: `config.txt` = flag della JVM (`-XX:+UseZGC -XX:+ZGenerational -Xms256m -Xmx4g` o `-Xmx8g`, `-XX:ZUncommitDelay=1`, eventuale `-XX:SoftMaxHeapSize=3000m/2750m/2500m/5000m`, `-XX:NativeMemoryTracking=summary` in C5) e variabile `MALLOC_ARENA_MAX=2` (C4, C6, D6), più pid. `heap_info.txt` = `jcmd GC.heap_info`: ZHeap used C0 2.522M, C1 2.684M, C2 2.254M, C3 1.940M, C4 3.776M, C5 2.682M, C6 1.912M, D0 4.842M (max 8.192M), D6 4.370M; Metaspace ~55 MB (MISURATO). `nmt.txt` di C1-C4, C6: "Native memory tracking is not enabled".
- Decisioni/Domande: nessuna.

#### `risultati/<cfg>/rss.txt` di C1_soft3000, C2_soft2750, C3_soft2500, C4_arena2, C6_soft2500_arena2, D0_8M_base, D6_8M_soft5000_arena2 (60 righe ciascuno) e C5_nmt (24 righe) — LETTI TUTTI; `risultati/C0_base/rss.txt` (80 righe) — CATALOGATO (letto con programma)
- Cosa contengono: campioni ogni 5 s: tempo epoch, RSS kB, RssAnon kB, RssShmem (heap ZGC) kB, RssFile kB. Medie ricalcolate da me con awk (MISURATO), coincidono con il README: C0 3.538 MiB (anon 563, shmem 2.951; max 4.419); C1 3.043 (547/2.471); C2 2.844 (510/2.310); C3 2.748 (527/2.196); C4 3.354 (451/2.877); C5 3.445 (562/2.858); C6 2.571 (423/2.123; max 2.839); D0 6.038 (848/5.171; max 8.533); D6 5.018 (700/4.293). RSS a dente di sega (sale ~60 MB ogni 5 s, poi scende dopo il GC).

#### `risultati/C5_nmt/driver.txt` (46 righe) — LETTO TUTTO; `risultati/<cfg>/driver.txt` di C0, C1, C2, C3, C4, C6, D0, D6 (64-74 righe) — CATALOGATO (letto con programma)
- Cosa contengono: uscita di NNDriver: tempo del block report iniziale per DataNode (C5: 698-1.142 ms), READY, ogni 10 s letture cumulative, errori, report e media del report. Finali (MISURATO): C0 259.804 letture, 25 report, 502 ms; C1-C6 ~209.820-209.845 letture, 21 report, 494-544 ms (C4 544 ms); C5 119.848 letture, 12 report, ~515 ms; D0 209.604 letture, avg 1.017 ms; D6 209.588, 994 ms. readErr = 0 ovunque.

#### `risultati/C5_nmt/nmt.txt` (95 righe) — CATALOGATO (letto per intero)
- NMT summary della NameNode C5: totale committed 3.219.598 KB; Java Heap committed 2.746.368 KB; GC committed 343.915 KB (malloc 163.691 KB, mmap 180.224 KB); Class 7.344 KB (10.230 classi); Thread 77 (7.463 KB); Code 22.227 KB; Symbol 20.760 KB; Metaspace 49.642 KB (MISURATO). È la fonte del "GC committed 344 MB" del README.

#### `risultati/<cfg>/gc.log` di C0_base (143 righe), C1_soft3000 (255), C2_soft2750 (767), C3_soft2500 (345), C4_arena2 (229), C5_nmt (168), C6_soft2500_arena2 (319), D0_8M_base (307), D6_8M_soft5000_arena2 (1.492), S0_snapshot (147), S8_snapshot (147) — CATALOGATO (letto con programma)
- Log ZGC (OpenJDK 21.0.13.1) delle prove. Conteggi (MISURATO, grep): raccolte minori/maggiori C0 45/10, C1 84/11, C2 109/11, C3 129/11, C4 45/9, C5 41/9, C6 131/12, D0 44/9, D6 118/11, S0 42/12, S8 23/9. Righe "Allocation/Relocation Stall": C0 38, C1 72, C2 534, C3 72, C4 128, C5 73, C6 38, D0 206, D6 1.241, S0 44, S8 92, **tutte entro i primi 26-46 s (caricamento)**, nessuna dopo 90 s: conferma "0 blocchi di allocazione dopo l'avvio" del README. Primi stall di C0 lunghi (1,3-1,7 s) durante il caricamento.

#### `risultati/varianti.txt` (7 righe) — LETTO TUTTO
- Riassunto per variante: n campioni, RSS, shmem, anon, raccolte maggiori/minori nel log (C0 20/90, C1 22/168, C2 22/218, C3 22/258, C4 18/90, C5 18/82, C6 24/262), letture, report, media report (MISURATO). Nota mia: i conteggi "min" qui (90-262) differiscono dai miei grep (41-131) perché contano righe diverse del log; non spiegato nel file.

#### Snapshot S0 (4 M file) e S8 (8 M file): `risultati/S0_snapshot/analysis.json` (21 righe), `cold.bin.compress.json` (19), `cold_ext.bin.compress.json` (19), `disk.txt` (4), `disk_ext.txt` (4), `driver.txt` (35); `risultati/S8_snapshot/analysis.json` (21), `cold.bin.compress.json` (19), `cold_ext.bin.compress.json` (19), `disk_ext.txt` (5), `objcomp_K1024_L19.json`, `objcomp_K1024_L3.json`, `objcomp_K4096_L19.json`, `objcomp_K4096_L3.json` (23 ciascuno) — LETTI TUTTI
- Cosa contengono: risultati grezzi di analisi heap, compressione, disco e compressione per oggetti (tutto MISURATO).
  - S0 analysis: heap vivo 1.898.089.968 byte; 4.000.000 INodeFile (96 B), 42.022 cartelle; caldi 400.000, freddi 3.600.000 (10,8 M oggetti); cold_bytes 687.435.320; 36.000 cartelle fredde (+46.656.000 byte); controlli: klass coerente 3.600.000, 0 mismatch, 0 fuori copia; 23.539.828 sottorecord hprof.
  - S0 compressione file / file+cartelle: lz4 4 KB 3,06/3,03; zstd1 4,47/4,50; zstd3 4 KB 4,79/4,81; zstd3 64 KB 6,65/6,57; dizionario 5,98/5,62 (seconda metà; senza dizionario 4,98/4,98); zram lz4 mem_used 2,82/2,80.
  - S0 disco: file 671.324 kB liberati, rilettura 2.622 pagine mediana 39,7 µs, p99 84,6, max 317 µs; file+cartelle 716.888 kB, mediana 40,0, p99 98,1, max 5.221 µs; cgroup da 558 MB a ~2 MB.
  - S0 driver: 66.058 letture, 6 report, media 472 ms (run corta per lo snapshot).
  - S8 analysis: heap vivo 4.435.265.600 byte; 8 M file, caldi 2,4 M, freddi 5,6 M (16,8 M oggetti); cold_bytes 1.069.342.856 (INodeFile 537,6 MB, nomi 374,9 MB, BlockInfo[] 156,8 MB); 28.000 cartelle fredde (+51.968.000).
  - S8 compressione file / file+cartelle: lz4 4 KB 3,15/3,04; zstd3 4 KB 4,67/4,59; zstd3 64 KB 6,46/6,26; dizionario 5,81/5,53; zram lz4 2,86/2,77.
  - S8 disco: 1.095.032 kB liberati, 4.277 pagine rilette, mediana 19,6 µs, p99 121,8, max 2.510 µs; una riga "limite rifiutato" (non spiegata).
  - S8 objcomp: K=1024 → 16.407 blocchi identici, blocco medio 63,6 KB, rapporto 13,365 (L3) / 16,35 (L19); K=4096 → 4.102 blocchi, 254,6 KB, 15,183 / 19,043; zstd grezzo 6,46/6,44; tre tipi di oggetti (F INodeFile, B nomi byte[], A BlockInfo[]) 5,6 M ciascuno.

#### `risultati/S0_snapshot/heap.mem.json` (1 riga, 23.676 byte) e `risultati/S8_snapshot/heap.mem.json` (1 riga, 50.452 byte) — CATALOGATO (letto con programma)
- Lista di intervalli [indirizzo inizio, indirizzo fine, offset nella copia] della memoria dell'heap copiata da /proc/pid/mem: 544 intervalli (S0) e 1.154 (S8). Serve a `analyze_hprof.py` per trovare i byte degli oggetti nella copia.

#### `risultati/S0_snapshot/histo.txt` (3.934 righe) e `risultati/S8_snapshot/histo.txt` (3.753 righe) — CATALOGATO (letto con programma)
- Istogramma `jcmd GC.class_histogram` dell'heap. S0: totale 23.535.792 istanze, 1.898.089.968 byte; prime voci Object[] 576,6 MB, BlockInfoContiguous 6 M = 432 MB, INodeFile 4 M = 384 MB, byte[] 260 MB, BlockInfo[] 112 MB, LightWeightGSet 110 MB, INodeDirectory 42.022. S8: totale 58.496.764 istanze, 4.435.265.600 byte; Object[] 1.128 MB, BlockInfoContiguous 12 M = 864 MB, INodeFile 768 MB, LightWeightLinkedSet$DoubleLinkedElement 12 M = 576 MB (assente in S0; probabilmente una coda di blocchi, non spiegato nei file), byte[] 499 MB, BlockInfo[] 224 MB. Serve per le dimensioni degli oggetti (metodo B).

#### `risultati/big8_xml_B.json`, `big_xml_B.json`, `big_xml_B_hot30.json` (10 righe ciascuno) — LETTI TUTTI
- Byte freddi calcolati dal catalogo XML (metodo B). 4 M file 10% caldi: 3,6 M freddi, nomi 241.035.320, BlockInfo[] 100.800.000, 36.000 cartelle (nomi 1.152.000, ArrayList 1.152.000, array 41.184.000). 4 M file 30% caldi: 2,8 M freddi, nomi 187.455.920, BlockInfo[] 78.400.000, 28.000 cartelle. 8 M file 30% caldi: 5,6 M freddi, nomi 374.942.856, BlockInfo[] 156.800.000, 28.000 cartelle (array 47.712.000) (MISURATO/calcolato dal catalogo).

#### `risultati/calc20.txt` (75 righe) — CATALOGATO (letto per intero); `risultati/calc20.json` (720 righe) — CATALOGATO (letto con programma); `risultati/calc20_8M.txt` (25 righe) e `risultati/calc_obj_8M.txt` (8 righe) — LETTI TUTTI
- Uscite di `calc20.py` e `calc_obj.py`. calc20.json contiene `rss` (medie in MB decimali: C0 3.710, C6 2.695,5), `coldA`/`coldB` (uguali al byte) e 70 `righe` (freddi × compressione × config) identiche a calc20.txt. Valori chiave (STIMATO = calcolo da misure): 4 M file, file+cartelle, stessa config: C0 lz4 12,7%, zstd 64 KB 16,7%; C6 lz4 17,5%, zstd dizionario 22,3%, zstd 64 KB 23,0%; rispetto a C0 fino a 44,1%. 8 M file: D0 lz4 11,3%, zstd 64 KB 14,8%; D6 13,6% / 17,8%; rispetto a D0 fino a 31,7%. Per oggetti (calc_obj_8M): D6 19,6-20,1%, con remembered set (stima) 20,3-20,7%; D0 16,3-16,7%. Nota: qui le RSS in MB decimali (6.332 / 5.262), nel README in MiB.

#### `risultati/fonte_greenhdfs_kaushik2010.txt` (723 righe) — CATALOGATO (letto con programma, sezione 2 letta)
- Testo del paper GreenHDFS (Kaushik, Univ. Illinois e Yahoo, HotPower 2010). Dati usati (RIPORTATO): cluster Yahoo 2.600 server, 34 milioni di file, 5 PB, 3 mesi di log; 90,26% dei dati letti entro 2 giorni dalla creazione; 89,61% con ultima lettura entro 10 giorni; 40% dormiente oltre 20 giorni (60% con i dati temporanei); in una finestra di 20 giorni ~60% dei dati non toccati = 70% dei file. Altri numeri del paper: −26% energia, 14,6 M$ TCO in 3 anni, 2,4 M$/anno su 38.000 server. Fonte del "caso Yahoo" (30% caldi).

#### `lab/exp2b-namenode-20/script/NNDriver.java` (158 righe) — LETTO TUTTO
- Cosa contiene: generatore di carico per la NameNode: 20 DataNode finte registrate via `DatanodeProtocol` (blocco i sui DN i%20, (i+7)%20, (i+13)%20), heartbeat ogni 3 s, block report completo di ogni DN all'avvio e poi uno ogni REPORT_SEC a rotazione, READS `getBlockLocations` al secondo su percorsi casuali di `hot_paths.txt` (4 thread a ritmo fisso); stampa ogni 10 s letture, errori, report e media del report. File pari 1 blocco, dispari 2; blocchi da 128 MiB.
- Decisioni/Numeri: nessuno. Collegamenti: `gen_fsimage_xml.py` (stesso schema), `hot_paths.txt`.

#### `lab/exp2b-namenode-20/script/analyze_hprof.py` (226 righe) — LETTO TUTTO
- Cosa contiene: metodo A. Legge l'heap dump hprof (id 8 byte), trova INodeFile, INodeDirectory, byte[] e BlockInfo[]; freddi = INodeFile la cui cartella genitore non è una delle ultime HOTD date (default 2, `dt=2026-11-19/20`); per ogni oggetto freddo (INodeFile con dimensione dall'istogramma, nome byte[], BlockInfo[]) copia i byte veri dalla copia della memoria (`heap.mem` + `heap.mem.json`), in ordine di indirizzo, in `cold.bin`; estensione alle cartelle dt= fredde (oggetto, nome, ArrayList, Object[]) in `cold_ext.bin`. Controlli: parola klass uguale per tutti gli INodeFile, lunghezze degli array uguali all'hprof, oggetti fuori dalla copia. Scrive `analysis.json`.
- Decisioni/Numeri: nessuno. Collegamenti: `snapshot.py` (non nell'elenco), analysis.json, cold*.bin.

#### `lab/exp2b-namenode-20/script/calc20.py` (58 righe) — LETTO TUTTO
- Cosa contiene: calcolo principale: liberati = byte freddi − byte che restano in RAM (compressi + spesa zram); % = liberati / RSS media (VmRSS). Byte freddi in due modi (A da analysis.json, B da XML + istogramma). Per zstd usa la stessa spesa misurata di zram lz4 (mem_used/compr). Converte la RSS da MiB a MB decimali (×1,048576). Variabili SNAP, BJSON, PREFIX, BASE per la prova 8 M. Scrive `calc20_<SNAP>.json`.
- Nota mia: il file salvato si chiama `calc20.json`, mentre il programma scrive `calc20_<SNAP>.json` (rinominato a mano o versione precedente; non verificato).

#### `lab/exp2b-namenode-20/script/calc_obj.py` (23 righe) — LETTO TUTTO
- Cosa contiene: caso Yahoo con compressione per oggetti: file freddi / rapporto per oggetti × spesa zram + cartelle / rapporto zstd 64 KB × spesa; remembered set "STIMA dal codice di ZGC 21, NON misurata" = 2 bit ogni 8 B = 3,125% delle pagine fredde; % su RSS media di D0 e D6.

#### `lab/exp2b-namenode-20/script/calc_open.py` (30 righe; primo commit 2026-12-12) — LETTO TUTTO
- Cosa contiene: classifica i byte freddi in "chiusi" e "aperti" per il "disegno R3" (si comprimono solo le pagine chiuse, senza riferimenti uscenti da gestire): nomi byte[] = chiusi sempre (L1); INodeFile = aperto (campi `features` = EMPTY_FEATURE e `next` della catena INodeMap, `INodeWithAdditionalFields.java` r. 121-124) (L2); BlockInfo[] e cartelle dt= aperti (L3). Stampa per 4 M (C6) e 8 M (D6) la % con disco e con zstd 64 KB per i tre livelli.
- Decisioni: nessuna scritta; l'uscita non è nell'elenco (risultati non salvati qui). Domanda implicita: quanta parte del freddo è davvero "chiusa".

#### `lab/exp2b-namenode-20/script/cold_from_xml.py` (53 righe) — LETTO TUTTO
- Cosa contiene: metodo B, indipendente dall'heap dump: legge il fsimage XML; per ogni file in cartella dt= non calda conta nome byte[] = align8(16 + byte UTF-8) e BlockInfo[] = align8(16 + 8 × blocchi) (ZGC senza oop compressi → riferimenti 8 B); per le cartelle fredde nome + ArrayList 32 B + Object[] con la capacità di crescita di ArrayList (2, 3, 4, 6, 9, 13…, `INodeDirectory.DEFAULT_FILES_PER_DIRECTORY` r. 72). Scrive i JSON `big*_xml_B*.json`.

#### `lab/exp2b-namenode-20/script/compress_measure.py` (42 righe) — LETTO TUTTO
- Cosa contiene: misura la compressione di `cold.bin`: lz4 per pagina 4 KB, zstd livelli 1 e 3 per pagina 4 KB, zstd 3 a blocchi 64 KB, zstd 3 4 KB con dizionario da 110 KB addestrato sulla prima metà e misurato sulla seconda; con un dispositivo zram chiama il programma `zcomp` per la misura vera nel kernel (mem_used, compr). Pagine incomprimibili contate intere. Scrive `<file>.compress.json`.

#### Configurazione Hadoop `lab/exp2b-namenode-20/script/conf/`: `core-site.xml` (4 righe), `hdfs-site.xml` (15) — LETTI TUTTI
- Cosa contengono: le uniche due configurazioni modificate per l'esperimento. core-site: `fs.defaultFS` hdfs://localhost:9000, `hadoop.tmp.dir` nello scratchpad della sessione (`/tmp/claude-0/s/867835953231/scratchpad/g2/tmp`). hdfs-site: name.dir nello scratchpad, replica 3, permessi spenti, safemode soglia 0, dimensione minima blocco 0, recheck heartbeat 3.600.000 ms, 20 handler, http localhost:9870, checkpoint 99.999.999 s, replication.max-streams 0, redundancy.interval 3.600 s, stale datanode 3.600.000 ms (in pratica spente le attività di replica e di DataNode "stale", per far reggere le DataNode finte).
- Decisioni: implicite nei valori (data 2026-12-11). Numeri: quelli sopra (impostazioni). Collegamenti: NNDriver.java.

#### Altri file di `conf/` (copie standard della distribuzione Hadoop 3.5.0, non modificate per quanto si vede): `capacity-scheduler.xml` (244 righe), `configuration.xsl` (40), `container-executor.cfg` (33), `hadoop-env.cmd` (90), `hadoop-env.sh` (434), `hadoop-metrics2.properties` (84), `hadoop-policy.xml` (325), `hadoop-user-functions.sh.example` (116), `hdfs-rbf-site.xml` (20), `httpfs-env.sh` (58), `httpfs-log4j.properties` (35), `httpfs-site.xml` (17), `kms-acls.xml` (135), `kms-env.sh` (54), `kms-log4j.properties` (40), `kms-site.xml` (20), `log4j.properties` (337) — LETTI TUTTI
- Cosa contengono: file di esempio/predefiniti di Apache Hadoop con licenza Apache 2.0: coda YARN `default` al 100% (capacity-scheduler), foglio XSL per mostrare le configurazioni, executor di container YARN con sezioni Docker/FPGA/GPU commentate, variabili d'ambiente tutte commentate tranne `LANG=en_US.UTF-8` e `HADOOP_OS_TYPE` (hadoop-env.sh), versione Windows (hadoop-env.cmd, `HADOOP_CLIENT_OPTS=-Xmx512m`), metriche su FileSink ogni 10 s, ACL di servizio tutte "*" (hadoop-policy, kms-acls), esempi di funzioni shell commentati, siti RBF/HttpFS/KMS vuoti, log4j con appender RFA/DRFA/console, audit HDFS su NullAppender.
- Decisioni/Numeri/Domande: nessuno di ricerca. Servono solo a far partire la NameNode con la cartella di configurazione completa.

### Elenco completo dei percorsi del gruppo (controllo che ogni file compaia)

- `origin/claude/festive-planck-nqs3n9:docs/ricerca-idee/temi/W1-shock-ram.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:docs/ricerca-idee/temi/W2-esperti-scarsi.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:docs/ricerca-idee/temi/Y1-mext-e-pool.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:docs/ricerca-idee/temi/Y2-ram-ferma-dati-pubblici.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:docs/ricerca-idee/temi/Y3-clienti-vps-prezzo.md` — LETTO TUTTO
- `origin/claude/project-thread-mg53jk:docs/rtl-fpga/MESI-E-SOLDI.md` — LETTO TUTTO
- `origin/claude/project-thread-mg53jk:docs/rtl-fpga/VERIFICHE-PIANO.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/CacheService.java` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/CacheServiceC.java` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/CacheServiceD.java` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch2.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch2.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch3.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch3.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch4.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch4.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch5.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch5.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch6.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch6.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch7.log` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/batch7.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/confronto-pagine/prezzo_mext.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp0-agenti/README.md` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/PIANO.md` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/README.md` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/index.html` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/package-lock.json` — CATALOGATO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/package.json` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/postcss.config.js` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/src/App.jsx` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/src/Extra.jsx` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/src/index.css` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/src/main.jsx` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/tailwind.config.js` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/app/vite.config.js` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/risultati/caldo1.json` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/risultati/caldo2.json` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/risultati/caldo3.json` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/risultati/freddo1.json` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/risultati/verifica_tempi_caldo.tsv` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/risultati/verifica_tempi_freddo.tsv` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/script/analisi.py` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/script/prova_anteprima.cjs` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/script/verifica_awk.sh` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp1-devserver/script/verifica_tempi.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/PageoutLab.java` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/RISULTATI.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/pageout.c` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/exp1-20261211-164920.json` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/exp1-20261211-165251.json` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-random-mixed.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-random-segregated.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-text-mixed.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-text-mixed.log.0` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-text-mixed.log.1` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-text-segregated.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-zeros-mixed.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/results/gc-zeros-segregated.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp1-pageout/run_exp1.py` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/PIANO.md` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/risultati/app/Cripry_p-5833.log` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/risultati/app/Cripry_p-5833.memstat` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/risultati/app/Cripry_p-5833.proc.tsv` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/risultati/classifica_tracce.txt` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/script/classifica_tracce.py` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/script/misura_app.sh` — LETTO TUTTO
- `origin/claude/project-thread-q3seng:lab/exp2-radiografia/script/visita.cjs` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/README.md` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C0_base/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C0_base/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C0_base/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C0_base/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C0_base/rss.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C1_soft3000/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C1_soft3000/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C1_soft3000/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C1_soft3000/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C1_soft3000/nmt.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C1_soft3000/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C2_soft2750/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C2_soft2750/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C2_soft2750/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C2_soft2750/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C2_soft2750/nmt.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C2_soft2750/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C3_soft2500/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C3_soft2500/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C3_soft2500/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C3_soft2500/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C3_soft2500/nmt.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C3_soft2500/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C4_arena2/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C4_arena2/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C4_arena2/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C4_arena2/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C4_arena2/nmt.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C4_arena2/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C5_nmt/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C5_nmt/driver.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C5_nmt/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C5_nmt/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C5_nmt/nmt.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C5_nmt/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C6_soft2500_arena2/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C6_soft2500_arena2/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C6_soft2500_arena2/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C6_soft2500_arena2/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C6_soft2500_arena2/nmt.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/C6_soft2500_arena2/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D0_8M_base/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D0_8M_base/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D0_8M_base/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D0_8M_base/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D0_8M_base/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/config.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/driver.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/heap_info.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/rss.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/analysis.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/cold.bin.compress.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/cold_ext.bin.compress.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/disk.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/disk_ext.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/driver.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/heap.mem.json` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S0_snapshot/histo.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/analysis.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/cold.bin.compress.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/cold_ext.bin.compress.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/disk_ext.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/gc.log` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/heap.mem.json` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/histo.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/objcomp_K1024_L19.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/objcomp_K1024_L3.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/objcomp_K4096_L19.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/S8_snapshot/objcomp_K4096_L3.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/big8_xml_B.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/big_xml_B.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/big_xml_B_hot30.json` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/calc20.json` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/calc20.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/calc20_8M.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/calc_obj_8M.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/fonte_greenhdfs_kaushik2010.txt` — CATALOGATO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/risultati/varianti.txt` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/NNDriver.java` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/analyze_hprof.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/calc20.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/calc_obj.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/calc_open.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/cold_from_xml.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/compress_measure.py` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/capacity-scheduler.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/configuration.xsl` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/container-executor.cfg` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/core-site.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hadoop-env.cmd` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hadoop-env.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hadoop-metrics2.properties` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hadoop-policy.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hadoop-user-functions.sh.example` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hdfs-rbf-site.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/hdfs-site.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/httpfs-env.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/httpfs-log4j.properties` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/httpfs-site.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/kms-acls.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/kms-env.sh` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/kms-log4j.properties` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/kms-site.xml` — LETTO TUTTO
- `origin/claude/festive-planck-nqs3n9:lab/exp2b-namenode-20/script/conf/log4j.properties` — LETTO TUTTO

Nota: alcuni file DATI li ho comunque letti per intero (calc20.txt, C5_nmt/nmt.txt, exp1-pageout JSON riassunti per intero con programma); restano segnati CATALOGATO come da classe.

Conteggio: 139 file LEGGI letti per intero su 139; 38 file DATI catalogati su 38; non letti: nessuno.
