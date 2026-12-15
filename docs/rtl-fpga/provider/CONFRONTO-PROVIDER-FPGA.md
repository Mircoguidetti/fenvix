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
| **Totale** | **5,75 h** | regola del piano v4: fuori da ±30% (4,0-7,5 h) si rivede da capo |

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (RIPORTATO, pagine pubbliche lette il 15/12/2026, link sotto ogni riga):** quante FPGA e quali per
  macchina, se sono collegate tra loro senza passare dalla CPU, chi può chiedere l'accesso, prezzi pubblici dove
  esistono, licenza Vivado gratuita per le schede Alveo.
- **Calcolato (MISURATO dal programma, su dati RIPORTATI):** memoria interna per FPGA e dollari per FPGA-ora
  (`lab/rtl-fpga/provider/fpga_confronto.py`, rifatto in `fpga_confronto_awk.sh`: stesso risultato).
- **NON verificabile senza contattare il provider (vietato in questo lavoro):** prezzi di VMAccel, S2C, InoNet;
  se ETH Zurigo, Paderborn ed EPCC accettano una startup senza università; tempi di risposta; se le Alibaba f3 e le
  Huawei FP1 si affittano ancora fuori dalla Cina.
- **Non letto:** l'articolo OCT del 2026 su arXiv (2610.07377): il servizio di lettura ha dato "limite raggiunto" due
  volte. Quello che serve su OCT viene dagli altri articoli e dalla pagina octestbed.org.

## 1. La risposta, prima di tutto

**Restare su AWS F2 per il piano e per il prodotto. Tenere un'alternativa gratuita per la fase 4: il cluster AMD
HACC di ETH Zurigo (Alveo U55C collegate in rete a 100 Gb/s), con Paderborn (Noctua 2) come seconda scelta.
L'Open Cloud Testbed, che il piano v4 tiene come voce E della fase 3a, va tolto: le sue regole vietano l'uso
commerciale.** (Decisione da Claude, da rivedere; il piano non è stato modificato.)

Perché, in tre righe:
1. **Nessun altro provider commerciale** affitta a ore, con prezzo pubblico e account fai-da-te, più FPGA moderne
   nella stessa macchina. Le alternative commerciali o hanno chip più vecchi senza HBM (Alibaba f3, Huawei FP1, VU9P),
   o non collegano le FPGA tra loro e chiudono il 31/05/2027 (Azure NP), o danno il prezzo solo su richiesta (VMAccel,
   S2C, InoNet).
2. **Le FPGA collegate direttamente esistono solo nei centri di ricerca** (ETH, Paderborn, EPCC, OCT). Lì uno scambio
   tra due FPGA misurato da Paderborn sta **sotto 3 µs** (RIPORTATO) contro un budget di **14,68 µs per ciclo**
   (STIMATO, piano v3). Ma sono per la ricerca, si chiedono per email (sì di Mirco) e non si possono rivendere come
   servizio: utili per misurare, non per il prodotto.
3. **Il prodotto si vende come "ore su AWS"**: il cliente non compra niente e le FPGA sono quelle di F2. Cambiare
   provider per il prodotto oggi vorrebbe dire comprare server (InoNet) o dipendere da un'università.

**Dove non sono d'accordo con l'idea di partenza:** il freno di F2 (scambi tramite la memoria dell'host) **non è
ancora misurato**. Cambiare provider adesso per evitare un freno che forse non c'è sarebbe una decisione presa a
opinione. Il piano lo misura nella fase 3a (4 h di f2.48xlarge, 78,46 € stimati). Solo se quella misura va male
serve l'alternativa, ed è per quello che la prepariamo ora.

## 2. Tabella di confronto

Legenda: "Collegamento diretto" = le FPGA si scambiano dati senza passare dalla memoria della CPU.

| Provider | FPGA per macchina (modello) | Collegamento diretto | Prezzo a ore | Accesso per un account piccolo | Strumenti e licenze |
| --- | --- | --- | --- | --- | --- |
| **AWS F2** | 1, 2 o 8 VU47P, 16 GiB HBM ciascuna ([pagina F2](https://aws.amazon.com/ec2/instance-types/f2/), RIPORTATO) | **No:** "There isn't a direct FPGA-to-FPGA (card-to-card) data path exposed to custom logic on F2" ([issue 819](https://github.com/aws/aws-fpga/issues/819), RIPORTATO dal piano v3); niente PCIe tra FPGA ([re:Post](https://repost.aws/questions/QUxDMcF1IKRTq5haqCzEUlsA/f2-pcie-peer-to-peer-fpga-fpga-connectivity), RIPORTATO) | 1,98 $/h (1 FPGA), 15,84 $/h (8 FPGA): **1,98 $ per FPGA-ora** (MISURATO dal listino, Price List API) | Sì, account fai-da-te; quota F parte da 0 vCPU, da chiedere (RIPORTATO, fase 0) | Vivado con licenza VU47P nell'AMI, senza costo in più (RIPORTATO, team F2 su re:Post) |
| **Azure NP** | 1-4 Alveo U250 (DDR, niente HBM) ([Microsoft](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/fpga-accelerated/np-family), RIPORTATO) | **No:** le porte QSFP "are not connected directly to the network" ([Microsoft Q&A, 2024](https://learn.microsoft.com/en-us/answers/questions/1842885/network-stack-for-azure-fpga-services), RIPORTATO) | 1,65 $/h per 1 FPGA, East US ([cloudprice.net, dati 11/12/2026](https://cloudprice.net/vm/Standard_NP10s), RIPORTATO) | Chiusura il **31/05/2027**; Microsoft dice "Avoid deploying new NP-series VMs" (RIPORTATO) | non letto: escluso prima, chiude |
| **Alibaba Cloud f3** | fino a 16 VU9P (senza HBM) ([blog Alibaba, 2018](https://www.alibabacloud.com/blog/deep-dive-into-alibaba-cloud-f3-fpga-as-a-service-instances_594057), RIPORTATO) | Sì: 600 Gb/s tra le 2 FPGA di una scheda, 400 Gb/s ottico tra schede (DICHIARATO, 2018) | non trovato: pagina prezzi FPGA "404"; sparecores segna l'istanza "inactive" ([sparecores](https://sparecores.com/server/alicloud/ecs.f3-c12f1.3xlarge), RIPORTATO) | Non trovata nella lista attuale delle famiglie ECS internazionali (cercato il 15/12) | non trovato |
| **Huawei Cloud FP1** | 1-8 VU9P ([Huawei, sito Cina](https://www.huaweicloud.com/product/facs/facs-dev.html), RIPORTATO) | Solo la versione "interconnessione veloce" (mesh 300G), segnata "即将上线" (in arrivo) senza data (RIPORTATO) | nessun prezzo pubblicato | Solo regione cn-east-2 sulla pagina | non trovato |
| **VMAccel** | U50, U55C, U55N, U250, U280, VCK5000, "numero e tipo di schede configurabile" ([VMAccel](https://www.vmaccel.com/posts/fpgas-and-the-environment), DICHIARATO) | non dichiarato | non pubblicato (pagina prezzi senza numeri) | serve contatto (vietato ora) | non dichiarato |
| **S2C (prototipazione in cloud)** | 1, 2, 4, 8 FPGA (VU19P, VP1902 e altre), fino a 32 ([S2C](https://s2cinc.com/application/cloud-computing.html), DICHIARATO) | Sì, cavi diretti tra le FPGA (DICHIARATO) | solo su richiesta | serve contatto; è un venditore di prototipazione, ecosistema di un concorrente indiretto | software S2C, licenze a parte (non letto) |
| **InoNet** | server da vendere, fino a 12 slot PCIe, V80 nelle foto ([InoNet](https://www.inonet.com/fpga-server/?lang=en), RIPORTATO) | dipende dalle schede (V80: 4 × 200 Gb/s) | **solo vendita**, "Preis auf Anfrage" | non è un affitto | Vivado gratis per Alveo (riga sotto) |
| **AMD HACC, ETH Zurigo** | 10 server con Alveo U55C, più server misti U250/U280/VCK5000 ([amd-haccs.io/ethz](https://www.amd-haccs.io/ethz.html), RIPORTATO; numero di schede per server non scritto) | **Sì:** ogni Alveo ha due porte da 100 Gb/s "connected to a switch" (RIPORTATO) | gratis per i progetti approvati (nessun prezzo sulla pagina, RIPORTATO) | "Researchers from academic and industry are invited to apply" ([amd-haccs.io](https://www.amd-haccs.io/get-started.html), RIPORTATO); domanda ad AMD, poi account ETH per 1 anno | strumenti AMD sul cluster |
| **AMD HACC, altri siti** (CMU, UIUC, Paderborn, NUS, IISc, UCLA) | UIUC: 1-3 schede per server (U250, U280) ([UIUC](https://xilinx-center.csl.illinois.edu/xacc-cluster/), RIPORTATO); il cluster UIUC è "down at the moment" | UIUC: switch a 100 Gb/s tra i server | gratis (come sopra) | stessa domanda AMD | come sopra |
| **Paderborn Noctua 2** | 16 server con 3 Alveo U280 ciascuno (48 FPGA) ([PC2](https://ris.uni-paderborn.de/download/53663/53664/Noctua2_Supercomputer.pdf), RIPORTATO) | **Sì:** switch ottico Calient S320, collegamenti a 100 Gb/s tra le FPGA (RIPORTATO); misurato: **< 3 µs** tra due FPGA con messaggi lanciati dalla logica, 2,5-5 µs passando da uno switch Ethernet, **> 120 µs** passando dagli host con MPI ([ACCL su 48 FPGA](https://arxiv.org/pdf/2403.18374), RIPORTATO) | gratis per la ricerca nelle università tedesche; per gli altri non scritto | "researchers from all over the world can also apply" per le FPGA (RIPORTATO); domanda con revisione del progetto | strumenti sul cluster |
| **EPCC (Edimburgo)** | Alveo U280, U250, Versal ([EPCC](https://fpga.epcc.ed.ac.uk/overview/hardware.html), RIPORTATO; numero per nodo non scritto) | **Sì:** "each FPGA is interconnected via 100Gbps QSFP28 networking ports" (RIPORTATO) | "free for scientific and engineering workloads" (RIPORTATO) | email con affiliazione e uso previsto (RIPORTATO) | strumenti sul testbed |
| **Open Cloud Testbed (USA)** | 8 U280 (16 in arrivo nel 2022) ([OCT](https://par.nsf.gov/servlets/purl/10341388), RIPORTATO); V80 su switch da 400G, "integration still ongoing" ([octestbed.org](https://octestbed.org), RIPORTATO) | **Sì:** 2 × 100 Gb/s per FPGA verso lo switch (RIPORTATO) | gratis | Si accede tramite CloudLab, le cui regole dicono: "CloudLab should not be used for any illegal or **commercial** activities" ([CloudLab AUP](https://cloudlab.us/aup), RIPORTATO). **Per noi: no** | strumenti sul testbed |
| **FABRIC (USA)** | 23 U280, "always deployed one per site" ([FABRIC](https://learn.fabric-testbed.net/knowledge-base/using-xilinx-u280-fpgas-on-fabric/), RIPORTATO) | Sì, ma tra città diverse: inutile per uno scambio ogni ciclo | gratis | ricerca | - |
| **Chameleon (USA)** | 2 nodi con 1 U280 ([Chameleon](https://chameleoncloud.readthedocs.io/en/v1.0/technical/fpga.html), RIPORTATO) | porte QSFP "not configured yet" (RIPORTATO) | gratis | ricerca | - |

**Licenza Vivado per le Alveo (vale per HACC e InoNet):** "Free Alveo license: You will receive a dedicated annual
license at no cost when targeting Alveo accelerators", schede elencate: V80, U55C, U45N, X3522PV, U50, VCK5000
([AMD](https://www.amd.com/en/products/accelerators/alveo/vivado-for-alveo.html), RIPORTATO). Quindi una sintesi
per U55C o V80 si può fare con una licenza gratuita, a differenza della VU47P di F2.

## 3. Le FPGA a confronto (memoria interna, dove stanno le istruzioni del motore)

Calcolo: BRAM da 36 Kb e URAM da 288 Kb (U280), oppure Mb dichiarati (V80). Programma
`lab/rtl-fpga/provider/fpga_confronto.py`, rifatto in `fpga_confronto_awk.sh`, stesso risultato (MISURATO dal
programma su dati RIPORTATI da AMD).

| FPGA | Dove | Memoria interna | HBM | Porte di rete sulla scheda |
| --- | --- | --- | --- | --- |
| VU47P | AWS F2 | 42,6 MB (dal memo di verifica, già nel repo) | 16 GB | nessuna usabile su F2 |
| U280 | Paderborn, EPCC, OCT | 42,6 MB (2.016 BRAM + 960 URAM, [DS963](https://docs.amd.com/r/en-US/ds963-u280/Alveo-Product-Details)) | 8 GB | 2 × 100 Gb/s |
| U55C | ETH HACC, VMAccel | non letta (stessa famiglia della VU47P, 16 GB HBM, [DS978](https://docs.amd.com/r/en-US/ds978-u55c/Summary)) | 16 GB | 2 × 100 Gb/s |
| V80 | OCT, InoNet | **84,1 MB, 1,97 volte la U280** (132 + 541 Mb, [DS1013](https://docs.amd.com/r/en-US/ds1013-v80/Adaptive-SoC-Resources)) | 32 GB | 4 × 200 Gb/s |

La V80 ha circa il doppio della memoria interna e il doppio dei LUT (2,6 milioni contro 1,3, RIPORTATO): a parità di
motore ci starebbe circa il doppio dei core per FPGA (STIMATO, proporzione semplice, non un conto del motore). Oggi
però nessuno la affitta a ore: OCT ce l'ha ma vieta l'uso commerciale, InoNet la vende.

## 4. Cosa fare con l'alternativa (proposta per la fase 4, nessun passo fatto)

1. **Adesso: niente.** Si resta sul piano v4. La misura della fase 3a dice se il freno di F2 c'è davvero.
2. **Correzione da proporre al piano (non fatta, decide il thread del piano con il sì di Mirco):** nella catena della
   fase 3a la voce E "Open Cloud Testbed" va sostituita con "AMD HACC ETH Zurigo (industria ammessa); poi Paderborn
   Noctua 2". Motivo: regole d'uso di CloudLab (sopra).
3. **Se la misura 3a è lenta (sopra 14,68 µs per ciclo, STIMATO):** domanda ad AMD HACC (sì di Mirco, è un contatto
   esterno). Lì il motore usa le porte a 100 Gb/s tra le FPGA. Il numero che si ottiene serve per decidere; il
   prodotto a pagamento resterebbe un problema aperto (vedi rischio 2 sotto).
4. **Piano B se HACC dice no o non risponde in 3 settimane (STIMATO):** Paderborn Noctua 2 (domanda di progetto),
   poi EPCC (email). **Piano C:** la catena già scritta nel piano v4 (regressione in parallelo, 4 FPGA dello stesso
   socket, scambi compressi). **Piano D (spesa, decisione grande di Mirco):** comprare un server con 2-4 V80 (prezzo
   da chiedere a InoNet, contatto esterno). Fermarsi è l'ultima voce.

## 5. Rischi

1. **Le università possono dire no a una startup.** Solo ETH/AMD scrive "industry" in chiaro. Per Paderborn ed EPCC
   non è scritto: si saprà solo chiedendo.
2. **Un prodotto non può girare su un testbed di ricerca.** Se la misura dice che serve il collegamento diretto, il
   prodotto avrà bisogno di FPGA collegate in affitto commerciale, che oggi non esistono con prezzo pubblico. È un
   rischio del prodotto, non solo del provider: va scritto nel piano se la 3a va male.
3. **AWS potrebbe aprire i collegamenti tra le FPGA di F2** (esistono, ma "are not supported", issue 819). Non c'è
   nessun annuncio: non contarci.

## 6. Durata vera di questo lavoro

(compilata alla fine)
