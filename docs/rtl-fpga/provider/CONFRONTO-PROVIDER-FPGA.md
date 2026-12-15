# Confronto dei provider di FPGA in affitto per il simulatore di chip (15/12/2026)

Scritto da Claude su richiesta di Mirco (thread "Scegliere il provider di FPGA"). Solo lettura di fonti pubbliche:
nessun provider contattato, nessun account creato, nessuna spesa, piano e codice della fase 1 non toccati.

## Stima di questo lavoro (scritta prima di iniziare, 14:30 UTC, MISURATO da `date -u`)

Stima da senior, lavoro per lavoro (STIMATO):

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Lettura di HANDOFF, CLAUDE.md, piani v3/v4, fase 0 | 0,25 h | già fatta in parte, 2.000 righe |
| Dati AWS F2 (FPGA, collegamenti, prezzi, quote, licenze) | 0,5 h | buona parte è già nel repo con fonte; da rileggere le fonti per oggi |
| Ricerca sugli altri provider (circa 10: OCT, EPCC, InoNet, AMD HACC, CloudLab, Chameleon, FABRIC, Alibaba, Huawei, Azure, altri) | 2 h | 10-15 min a provider per 5 campi con fonte; alcuni hanno pagine povere |
| Scrittura del documento con tabella e raccomandazione | 1 h | tabella + motivo della scelta + piano B |
| gstack plan-ceo-review e plan-eng-review | 0,75 h | due rapporti scritti |
| Revisore esterno fino a giro pulito (2-3 giri) e correzioni | 1 h | 15-20 min a giro |
| Registro, commit e push | 0,25 h | |
| **Totale** | **5,75 h** | fascia ±30%: 4,0-7,5 h (la regola del piano v4 parla di fasi e di codice; qui la uso solo come misura della stima, vedi sezione 6) |

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (RIPORTATO, pagine pubbliche lette il 15/12/2026, link in ogni riga):** quante FPGA e quali per
  macchina, se sono collegate tra loro senza passare dalla CPU, chi può chiedere l'accesso e con quali regole, prezzi
  pubblici dove esistono, licenza Vivado gratuita per alcune schede Alveo.
- **Calcolato (MISURATO dal programma, su dati RIPORTATI o DICHIARATI):** memoria interna per FPGA, FPGA minime per
  tenere dentro le istruzioni di lr10, banda HBM, dollari per FPGA-ora, giorni del passaggio a un'altra piattaforma
  (`lab/rtl-fpga/provider/fpga_confronto.py`, rifatto in `fpga_confronto_awk.sh`: stesso risultato).
- **NON verificabile senza contattare il provider (vietato in questo lavoro):** prezzi di VMAccel, S2C, InoNet;
  se ETH Zurigo, Paderborn ed EPCC accettano una startup; tempi di risposta; se le Alibaba f3 e le Huawei FP1 si
  affittano ancora fuori dalla Cina; quante U55C di ETH si prenotano insieme.
- **Non riletto oggi:** l'issue 819 di AWS (GitHub non raggiungibile da questa macchina): vale la lettura del 14/12
  riportata nel piano v3. L'articolo OCT del 2026 su arXiv (2610.07377): il servizio di lettura ha dato "limite
  raggiunto" due volte; quello che serve su OCT viene dall'articolo NSF e da octestbed.org.
- **Cercati:** AWS, Azure, Alibaba, Huawei, Tencent (la pagina trovata parla solo di GPU), VMAccel, S2C, InoNet,
  E.D.1.T.H, Nimbix (nessuno stato attuale trovato), AMD HACC (ETH, UIUC, Paderborn), Paderborn Noctua 2, EPCC, OCT,
  FABRIC, Chameleon. **Non cercati:** Baidu, OVH e altri cloud senza FPGA dichiarate.

## 1. La risposta, prima di tutto

**Restare su AWS F2 per il piano e per il prodotto. Tenere come alternativa per la fase 4 un cluster di ricerca con
FPGA collegate in rete, nell'ordine AMD HACC (ETH Zurigo, Alveo U55C a 100 Gb/s), poi Paderborn Noctua 2, poi EPCC,
e solo per una misura che si può pubblicare, mai per il prodotto.** Nella catena della fase 3a l'Open Cloud Testbed
(voce E del piano v4) va spostato dopo gli altri testbed: passa da CloudLab, le cui regole sono le più strette
(vietano l'uso commerciale e ammettono la ricerca da pubblicare).
(Deciso da Claude, da rivedere; il piano non è stato modificato.)

Perché:
1. **Nessun provider commerciale trovato** (elenco sopra) affitta a ore, con prezzo pubblico e account fai-da-te,
   più FPGA moderne nella stessa macchina e collegate tra loro. Chi le collega o ha chip vecchi senza HBM e forse
   solo in Cina (Alibaba f3, Huawei FP1) o vende prototipazione con prezzo su richiesta (S2C). Azure NP non le collega
   e chiude il 31/05/2027.
2. **Le FPGA collegate con prezzo pubblico e senza contratto esistono solo nei centri di ricerca** (ETH, Paderborn,
   EPCC, OCT). Lì Paderborn ha misurato un messaggio da 64 byte tra due FPGA **sotto 3 µs** su collegamento ottico
   diretto e **2,5-5 µs** passando da uno switch Ethernet (RIPORTATO, [ACCL su 48 FPGA](https://arxiv.org/pdf/2403.18374)).
   Il budget per lo scambio su lr10 è **14,68 µs per ciclo** (STIMATO, piano v3). Attenzione: è un messaggio tra
   due FPGA, non lo scambio completo tra 8 FPGA a ogni ciclo, che nessuno ha misurato.
3. **Il prodotto si vende come "ore su AWS":** il cliente non compra niente e le FPGA sono quelle di F2. I testbed di
   ricerca non si possono usare per un servizio a pagamento (regole sotto).

**Dove non sono d'accordo con l'idea di cambiare provider:** il freno di F2 (scambi tramite la memoria dell'host)
**non è ancora misurato**. Cambiare adesso per evitare un freno che forse non c'è sarebbe una decisione a opinione,
e costerebbe circa 42 giorni (STIMATO, sezione 4). Il piano lo misura nella fase 3a: 4 h di f2.48xlarge, 71,21 €
(MISURATO dal programma su prezzi del listino), dentro la fase 3a da 78,46 € stimati (piano v4). Solo se quella
misura va male serve l'alternativa, ed è per questo che la prepariamo ora.

**Un consiglio per la misura 3a (nato da questa ricerca):** lo stesso articolo di Paderborn dice che ogni chiamata
di un kernel lanciata dal programma sull'host costa circa 30 µs (due per messaggio), mentre gli scambi lanciati
dalla logica della FPGA stanno sotto 3 µs (RIPORTATO). Su F2 conviene quindi misurare anche lo scambio avviato dalla
FPGA o con attesa attiva sull'host, non solo con una chiamata al driver per ciclo: altrimenti si misura il driver,
non il percorso. Da passare al thread della fase 3a.

## 2. Tabella di confronto

Legenda: "Collegamento diretto" = le FPGA si scambiano dati senza passare dalla memoria della CPU.

| Provider | FPGA per macchina (modello) | Collegamento diretto | Prezzo a ore | Accesso per un account piccolo | Strumenti e licenze |
| --- | --- | --- | --- | --- | --- |
| **AWS F2** | 1, 2 o 8 VU47P, 16 GiB HBM ciascuna ([pagina F2](https://aws.amazon.com/ec2/instance-types/f2/), RIPORTATO) | **No:** "There isn't a direct FPGA-to-FPGA (card-to-card) data path exposed to custom logic on F2" ([issue 819](https://github.com/aws/aws-fpga/issues/819), RIPORTATO dal piano v3, letto il 14/12); niente PCIe tra FPGA ([re:Post](https://repost.aws/questions/QUxDMcF1IKRTq5haqCzEUlsA/f2-pcie-peer-to-peer-fpga-fpga-connectivity), RIPORTATO) | 1,98 $/h (1 FPGA), 15,84 $/h (8 FPGA): **1,98 $ per FPGA-ora** (prezzi RIPORTATI dal listino, Price List API; divisione per FPGA del programma) | Sì, account fai-da-te; quota F parte da 0 vCPU, da chiedere (RIPORTATO, fase 0) | Vivado con licenza VU47P nell'AMI, senza costo in più, ma solo su macchine AWS a pagamento (RIPORTATO, team F2 su re:Post) |
| **Azure NP** | 1-4 Alveo U250 (DDR, niente HBM) ([Microsoft](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/fpga-accelerated/np-family), RIPORTATO) | **No:** le porte QSFP "are not connected directly to the network" (RIPORTATO da una risposta su [Microsoft Q&A, 2024](https://learn.microsoft.com/en-us/answers/questions/1842885/network-stack-for-azure-fpga-services) scritta da un volontario, non da Microsoft) | 1,65 $/h per 1 FPGA, East US ([cloudprice.net, dati 11/12/2026](https://cloudprice.net/vm/Standard_NP10s), RIPORTATO) | Chiusura il **31/05/2027**; Microsoft: "Avoid deploying new NP-series VMs" (RIPORTATO) | non letto: escluso prima, chiude |
| **Alibaba Cloud f3** | fino a 16 VU9P (senza HBM) ([blog Alibaba, 2018](https://www.alibabacloud.com/blog/deep-dive-into-alibaba-cloud-f3-fpga-as-a-service-instances_594057), RIPORTATO) | Sì: 600 Gb/s tra le 2 FPGA di una scheda, 400 Gb/s ottico tra schede (DICHIARATO, 2018) | non trovato: pagina prezzi FPGA "404"; sparecores segna l'istanza "inactive" ([sparecores](https://sparecores.com/server/alicloud/ecs.f3-c12f1.3xlarge), RIPORTATO) | Non trovata nella lista attuale delle famiglie ECS internazionali (cercato il 15/12) | non trovato |
| **Huawei Cloud FP1** | 1-8 VU9P ([Huawei, sito Cina](https://www.huaweicloud.com/product/facs/facs-dev.html), RIPORTATO) | Solo la versione "interconnessione veloce" (mesh 300G), segnata "即将上线" (in arrivo) senza data (RIPORTATO) | nessun prezzo pubblicato | Solo regione cn-east-2 sulla pagina | non trovato |
| **E.D.1.T.H** | 1 scheda per istanza: KU15P, VU9P o VU13P ([ed1th.dev](https://ed1th.dev/), DICHIARATO, letto dal rapporto gstack 01) | non dichiarato | da 0,24 $/h (KU15P), circa 0,84-1,44 $/h le altre, al minuto (DICHIARATO) | iscrizione con email (DICHIARATO) | licenza Vivado da portare: il livello gratuito BASIC non copre nessuno dei tre chip ([AMD UG973](https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier), RIPORTATO) |
| **VMAccel** | U50, U55C, U55N, U250, U280, VCK5000, "numero e tipo di schede configurabile" ([VMAccel](https://www.vmaccel.com/posts/fpgas-and-the-environment), DICHIARATO) | non dichiarato | non pubblicato (pagina prezzi senza numeri) | serve contatto (vietato ora) | non dichiarato |
| **S2C (prototipazione in cloud)** | 1, 2, 4, 8 FPGA (VU19P, VP1902 e altre), fino a 32 ([S2C](https://s2cinc.com/application/cloud-computing.html), DICHIARATO) | Sì, cavi diretti tra le FPGA (DICHIARATO) | solo su richiesta | serve contatto | software S2C, licenze a parte (non letto) |
| **InoNet** | server da vendere, fino a 12 slot PCIe, V80 nelle foto ([InoNet](https://www.inonet.com/fpga-server/?lang=en), RIPORTATO) | dipende dalle schede (V80: 4 × 200 Gb/s) | **solo vendita**, "Preis auf Anfrage" | non è un affitto | licenza Alveo gratuita per V80 e U55C (riga sotto la tabella) |
| **AMD HACC, ETH Zurigo** | 10 server con Alveo U55C, 3 server con 2 U55C e 4 GPU, server misti U250/U280/VCK5000 ([amd-haccs.io/ethz](https://www.amd-haccs.io/ethz.html), RIPORTATO; le U55C dei 10 server per server non sono scritte; la pagina dice 18 server ma i gruppi elencati sono 21) | **Sì:** ogni Alveo ha due porte da 100 Gb/s "connected to a switch" (RIPORTATO) | nessun prezzo sulla pagina (RIPORTATO) | "Researchers from academic and industry are invited to apply" ([amd-haccs.io](https://www.amd-haccs.io/get-started.html), RIPORTATO); domanda ad AMD, poi account ETH; nessuna regola scritta sull'uso commerciale | strumenti AMD sul cluster |
| **AMD HACC, altri siti** (CMU, UIUC, Paderborn, NUS, IISc, UCLA) | UIUC: 1-3 schede per server (U250, U280) ([UIUC](https://xilinx-center.csl.illinois.edu/xacc-cluster/), RIPORTATO); il cluster UIUC è "down at the moment" | UIUC: switch a 100 Gb/s tra i server | come sopra | stessa domanda AMD | come sopra |
| **Paderborn Noctua 2** | 16 server con 3 Alveo U280 ciascuno, 48 U280 in tutto ([PC2](https://ris.uni-paderborn.de/download/53663/53664/Noctua2_Supercomputer.pdf), RIPORTATO) | **Sì:** switch ottico Calient S320, collegamenti a 100 Gb/s tra le FPGA (RIPORTATO); misure sopra (sezione 1) | gratis per la ricerca nelle università tedesche | Chi viene da fuori entra con una **collaborazione di ricerca con PC2**; industria ammessa "if the results are public"; ricerca su contratto con risultati riservati "typically not eligible" ([regole PC2](https://pc2.uni-paderborn.de/system-access/formal-regulations-and-rules), RIPORTATO dal rapporto gstack 01) | strumenti sul cluster |
| **EPCC (Edimburgo)** | Alveo U280, U250, Versal ([EPCC](https://fpga.epcc.ed.ac.uk/overview/hardware.html), RIPORTATO; numero per nodo non scritto) | **Sì:** "each FPGA is interconnected via 100Gbps QSFP28 networking ports" (RIPORTATO) | "free for scientific and engineering workloads" ([EPCC, accesso](https://fpga.epcc.ed.ac.uk/docs/applying_for_access.html), RIPORTATO) | email con affiliazione e uso previsto (RIPORTATO) | strumenti sul testbed |
| **Open Cloud Testbed (USA)** | 8 U280 (16 annunciate nel 2022) ([OCT](https://par.nsf.gov/servlets/purl/10341388), RIPORTATO); V80 su switch da 400G, "(integration ongoing)" ([octestbed.org](https://octestbed.org), RIPORTATO) | **Sì:** 2 × 100 Gb/s per FPGA verso lo switch (RIPORTATO) | gratis | Le FPGA si prendono tramite CloudLab, che dice: "CloudLab should not be used for any illegal or commercial activities"; la ricerca è ammessa se si pubblicano i risultati ([CloudLab AUP](https://cloudlab.us/aup), RIPORTATO) | strumenti sul testbed |
| **FABRIC (USA)** | 23 U280, "always deployed one per site" ([FABRIC](https://learn.fabric-testbed.net/knowledge-base/using-xilinx-u280-fpgas-on-fabric/), RIPORTATO) | Sì, ma tra città diverse: inutile per uno scambio a ogni ciclo | gratis | ricerca | - |
| **Chameleon (USA)** | 2 nodi con 1 U280 ([Chameleon](https://chameleoncloud.readthedocs.io/en/v1.0/technical/fpga.html), RIPORTATO) | porte QSFP "not configured currently but will be available in a future update" (RIPORTATO) | gratis | ricerca | - |

**Un solo criterio per i testbed di ricerca:** una misura che pubblichiamo, forse sì (CloudLab e Paderborn lo
ammettono in modo esplicito; HACC ed EPCC non scrivono nessuna regola sull'uso commerciale); il prodotto a pagamento, mai.
Pubblicare la misura è un passo che esce dal progetto: chiede il sì di Mirco.

**Licenza Vivado gratuita per le Alveo:** "Free Alveo license: You will receive a dedicated annual license at no cost
when targeting Alveo accelerators"; schede elencate come supportate: V80, U55C, U45N, X3522PV, U50, VCK5000; **la U280
e la U250 non ci sono**; la richiesta chiede email aziendale e dati della società
([AMD](https://www.amd.com/en/products/accelerators/alveo/vivado-for-alveo.html), RIPORTATO). Quindi serve la
società, come per Activate (domanda 1 della fase 0). La VU47P di F2 ha invece la licenza gratis solo dentro le
macchine AWS a pagamento.

## 3. Le FPGA a confronto

Programma `lab/rtl-fpga/provider/fpga_confronto.py`, rifatto in `fpga_confronto_awk.sh`, stesso risultato
(MISURATO dal programma su dati RIPORTATI o DICHIARATI da AMD). Istruzioni di lr10: 32,2 milioni × 8 byte =
257,6 MB (memo di verifica, sezione 7). **Memoria utile:** le BRAM e le URAM hanno parole da 72 bit, le istruzioni
ne usano 64 ("4096×64 URAM", memo): si contano i bit grezzi (le "Mb" di AMD sono binarie) × 64/72, in MB decimali.
Per questo qui la VU47P ha 39,7 MB e non i 42,6 del memo (che sono i bit grezzi in MiB): il numero di FPGA non cambia.

| FPGA | Dove | Memoria utile | FPGA minime per lr10 | LUT | Banda HBM | Porte di rete |
| --- | --- | --- | --- | --- | --- | --- |
| VU47P | AWS F2 | 39,7 MB (70,9 + 270,0 Mb, memo) | 7 (6 fanno 238,3 MB) | - | 460 GB/s (memo) | nessuna usabile su F2 |
| U280 | Paderborn, EPCC, OCT | 39,7 MB (2.016 BRAM + 960 URAM, [DS963](https://docs.amd.com/r/en-US/ds963-u280/Alveo-Product-Details)) | 7 | 1.304K | 460 GB/s | 2 × 100 Gb/s |
| U55C | ETH HACC, VMAccel | 39,7 MB (70,9 Mb BRAM + 960 URAM da 270 Mb, [AMD DS978](https://docs.amd.com/r/en-US/ds978-u55c/Product-Details); i "43 MB" della scheda AMD sono gli stessi bit in MiB arrotondati) | 7 | 1.304K | 460 GB/s | 2 × 100 Gb/s |
| V80 | OCT, InoNet | **78,4 MB, 1,97 volte** (132 + 541 Mb, [DS1013](https://docs.amd.com/r/en-US/ds1013-v80/Adaptive-SoC-Resources)) | **4** (3 fanno 235,2 MB, non bastano) | 2.600K | 819 GB/s ([DS1013](https://docs.amd.com/r/en-US/ds1013-v80/Summary)), 1,78 volte | 4 × 200 Gb/s |

Lettura: U280 e U55C sono, per il motore, la stessa FPGA di F2 (stessa memoria interna, stessa banda HBM): un
numero misurato lì vale come riferimento per F2 con collegamento diretto. La V80 ha quasi il doppio di memoria (1,97 volte) e
LUT (1,99 volte) e 1,78 volte la banda, ma è Versal: un altro flusso di sintesi. Oggi nessuno la affitta a ore per uso commerciale.

## 4. L'alternativa per la fase 4: ordine, tempi e costi (proposta, nessun passo fatto)

**Ordine della catena se la misura 3a è lenta** (dalla meno cara alla più cara; a parità di costo, dalla più breve;
B, C, D e F sono quelle del piano v4, non cambiate):

```
 misura 3a lenta (> 14,68 µs per ciclo, STIMATO)
   │
   ├─ B  regressione: 8 test in parallelo, uno per FPGA, senza scambi       0 €, +0 g   (piano v4)
   ├─ C  solo le 4 FPGA dello stesso socket                                0 €, +2 g   (piano v4)
   ├─ D  scambi compressi, un DMA per FPGA per ciclo                       0 €, +14 g  (piano v4)
   ├─ E1 AMD HACC ETH (U55C, 100 Gb/s, ACCL)                0 €, +42 g (21 attesa + 21 lavoro, STIMATO)
   ├─ E2 Paderborn Noctua 2 (collaborazione con PC2)        0 €, +42 g (stesso conto: stessa U280/XRT)
   ├─ E3 EPCC (email con uso previsto)                      0 €, +42 g (stesso conto)
   ├─ E4 OCT via CloudLab (solo misura da pubblicare)       0 €, +42 g (stesso conto)
   ├─ F  f2.12xlarge, 4 h                                                  17,80 € (piano v4), +7 g
   ├─ V  server con 4 V80 da comprare (decisione grande di Mirco)          prezzo su richiesta (InoNet)
   └─ G  si continua con la catena fino ai 4 mesi (regola del piano)
```

E1-E4 hanno lo stesso costo (0 €) e lo stesso tempo stimato (+42 g: l'attesa di 21 g è la stessa ipotesi per tutti,
nessuno pubblica i tempi; il lavoro di passaggio è lo stesso perché U280 e U55C usano lo stesso Vitis/XRT). Il piano
v4 dava a OCT +21-28 g senza il lavoro di passaggio: qui il conto è rifatto uguale per tutti. **Criterio in più,
dichiarato, per l'ordine tra i quattro:** prima chi ammette l'industria in modo più chiaro: HACC ("academic and
industry are invited"), poi Paderborn (ricerca congiunta con partner industriali, risultati pubblici), poi EPCC
(nessuna regola scritta), poi OCT (CloudLab vieta l'uso commerciale).

La domanda ad AMD (E1) si può mandare **in parallelo** a B-D appena la misura 3a è lenta, perché l'attesa (21 g,
STIMATO) non è lavoro: chiede il sì di Mirco (contatto esterno; serve anche la società per la licenza).

**Giorni del passaggio a HACC** (`lab/rtl-fpga/provider/passaggio.csv`, sommati dai due programmi, STIMATO):

| Lavoro | Giorni | Motivo |
| --- | --- | --- |
| Domanda ad AMD e attesa | 21 | nessun tempo pubblicato; come la voce E del piano v4 |
| Vitis/XRT e piattaforma U55C sul cluster | 1 | shell e driver li dà AMD |
| Runtime host rifatto su XRT | 5 | il runtime della fase 4 parla con la shell AWS; su XRT cambiano DMA e caricamento |
| Core del motore dentro un kernel Vitis | 3 | il core RTL non cambia; cambia l'involucro |
| Rete tra FPGA con ACCL, riusato | 5 | ACCL è "a Vitis kernel and associated XRT drivers" (Xilinx); si configura, non si scrive |
| Sintesi sul cluster e correzioni | 5 | 1-2 giri, come in fase 3 |
| Misura dello scambio e del SoC grande | 2 | come su F2 |
| **Totale** | **42** (21 attesa + 21 lavoro) | |

Il codice della fase 1 non dipende da AWS (nessun riferimento ad AWS, XDMA o XRT, controllato con grep dal rapporto
gstack 02). Regola per le fasi 3 e 4, da passare a quei thread: tenere il core separato dalla shell AWS, così il
passaggio resta di 21 giorni di lavoro e non di più.

**A quale decisione serve il numero di HACC:** se con il collegamento diretto lr10 arriva a 3× (27,8 kHz), il freno è
F2 e non il motore: si apre la decisione grande V (server con 4 V80, o aspettare un'offerta commerciale). Se non ci
arriva nemmeno lì, il problema non è il provider e cambiare non serve.

**Perché la fase 3 resta su F2, anche se la U55C ha la licenza gratuita** (regola "prima il gratis"): (1) l'immagine
finale gira sulla VU47P con la shell AWS, e le 30 sintesi della fase 3 comprendono la shell, che esiste solo nel kit
AWS; (2) la licenza gratuita per la U55C chiede una società e la sintesi chiede memoria: nel piano le sintesi girano
su m7i.4xlarge da 64 GiB, questa macchina ne ha 15 (la tabella della memoria di AMD non è sulla pagina UG973 letta:
rimanda a una pagina di vendita); (3) HACC è incerto (domanda da fare). **Proposta per il thread della fase 3** (non
fatta, decide lui): se la società c'è, una sintesi di prova del solo core per la U55C con la licenza gratuita, su una
macchina con abbastanza memoria, per sapere dimensione e frequenza del core prima di pagare le sintesi su AWS.

## 5. Rischi

1. **Le università possono dire no a una startup.** AMD HACC invita l'industria in modo esplicito; Paderborn ammette
   ricerca congiunta "between academic and industrial partners" con risultati pubblici, e può chiedere l'autorizzazione
   all'export (BAFA) ai cittadini di paesi sotto controllo dell'export ([regole PC2](https://pc2.uni-paderborn.de/system-access/formal-regulations-and-rules),
   RIPORTATO); EPCC chiede l'affiliazione e non scrive regole sull'industria.
2. **Un prodotto non può girare su un testbed di ricerca.** Se la misura dice che serve il collegamento diretto, il
   prodotto avrà bisogno di FPGA collegate in affitto commerciale, che oggi non esistono con prezzo pubblico. È un
   rischio del prodotto, non solo del provider: va scritto nel piano se la 3a va male.
3. **AWS potrebbe aprire i collegamenti tra le FPGA di F2** (esistono, ma "are not supported", issue 819). Nessun
   annuncio: non contarci.

## 6. Durata vera di questo lavoro e revisioni

**Durata (MISURATO da `date -u` e dagli orari dei revisori):** inizio 14:30, ultima correzione 14:56: circa 0,4 h
contro 5,75 h stimate. **Fuori dal ±30%: la stima era sbagliata.** Motivo: la stima contava ore di lavoro
umano per la ricerca (10-15 minuti a provider) e per ogni giro di revisione; le ricerche sono state fatte molte in
parallelo e i revisori hanno impiegato 1-7 minuti a giro. **Non c'è stata una revisione in
più** oltre a quelle già previste nella stima (due skill gstack complete e i giri di revisore esterno, sotto). Quelle
revisioni hanno trovato quello che mancava (regole di accesso di Paderborn, E.D.1.T.H, costo del passaggio di
piattaforma, unità della memoria) e il documento è stato corretto, non buttato. La regola del ±30% nel piano v4 parla
di fasi e di codice, quindi qui formalmente non si applica; **non faccio una revisione da capo in più (deciso da
Claude, da rivedere)**: il revisore del giro 1 ha già riletto da zero il documento intero, con fonti e conti. Se
Mirco vuole la regola anche per i documenti, la revisione in più è una skill gstack nuova sul documento intero. Per le prossime stime di ricerca: circa 1-2 minuti a fonte, non 10-15.

| Giro | Chi | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| gstack plan-ceo-review (HOLD SCOPE) | istanza di Claude separata, `gstack/01-plan-ceo-review.md` | 0 | 3 | 3 | 4 | corretti tutti |
| gstack plan-eng-review | istanza di Claude separata, `gstack/02-plan-eng-review.md` | 0 | 2 | 4 | 6 | corretti tutti |
| Revisore esterno, giro 1 | istanza nuova, solo file e domanda | 0 | 0 | 1 | 4 | **PULITO**; corretti tutti |
| Revisore esterno, giro 2 | istanza nuova | 0 | 0 | 1 | 2 | **PULITO**; corretti tutti |
| Revisore esterno, giro 3 | istanza nuova | 0 | 0 | 0 | 2 | **PULITO**; i 2 bassi (link DS978, frase sulla banda della V80) corretti |
| Revisore esterno, giro 4 | istanza nuova, sulle correzioni e su questa sezione | 0 | 0 | 1 | 0 | **PULITO**; il medio (questa sezione presentava le revisioni previste come la revisione chiesta dalla regola) corretto |
| Revisore esterno, giro 5 | istanza nuova | 0 | 0 | 1 | 1 | **PULITO**; il medio (regola "scatta" e "vale solo se Mirco vuole" insieme) e il basso (ora di fine) corretti |
| Revisore esterno, giro 6 | istanza nuova | 0 | 0 | 0 | 0 | **PULITO** |
