# Verifiche per completare il piano FPGA (dal 14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** prezzi on-demand dal listino ufficiale AWS (Price List Bulk API); risposte AWS sul
  collegamento tra FPGA di F2; cosa possono fare le azioni dei budget AWS.
- **Cercato, senza numero pubblico su F2, e come si misura:** latenza di uno scambio FPGA -> memoria della CPU -> FPGA
  su F2 (sezione 4): si misura nel passo 3a del piano.

## 1. Prezzi ufficiali AWS

Fonte: AWS Price List Bulk API, AmazonEC2, versione 20261211174825 (pubblicata l'11/12/2026), letta il 14/12/2026
con `lab/rtl-fpga/script/prezzi_aws_ufficiali.py`; risultato in `lab/rtl-fpga/dati/prezzi_aws_ufficiali_14-12.txt`.
On-demand, Linux, tenancy Shared, senza software preinstallato.

| Istanza | US East (N. Virginia) $/h | EU (Francoforte) $/h | vCPU | Memoria |
|---|---|---|---|---|
| f2.6xlarge (1 FPGA) | 1,98 | 2,475 | 24 | 256 GiB |
| f2.12xlarge (2 FPGA) | 3,96 | 4,95 | 48 | 512 GiB |
| f2.48xlarge (8 FPGA) | 15,84 | 19,80 | 192 | 2048 GiB |
| m7i.4xlarge | 0,8064 | 0,966 | 16 | 64 GiB |
| r7i.8xlarge | 2,1168 | 2,5536 | 32 | 256 GiB |

Tutti uguali ai prezzi usati nel piano (US East).

## 2. Le 8 FPGA di f2.48xlarge si parlano direttamente?

**No, non in modo supportato.** Fonti:
- re:Post, risposta accettata indicata come di AWS: "F2 does not support peer to peer PCIe traffic directly between
  FPGAs, which is why we recommend DPDK."
  https://repost.aws/questions/QUxDMcF1IKRTq5haqCzEUlsA/f2-pcie-peer-to-peer-fpga-fpga-connectivity
- GitHub aws/aws-fpga, issue 819 (aperta il 28/10/2026): risposta di TrahStevAmz (etichetta "Contributor"):
  "There isn't a direct FPGA-to-FPGA (card-to-card) data path exposed to custom logic on F2"; i collegamenti a
  catena visti dall'autore su f2.48xlarge "are not supported by AWS on F2"; consiglio: passare dalla memoria della CPU.
  https://github.com/aws/aws-fpga/issues/819

Conseguenza per il piano: in fase 4 ogni scambio tra FPGA passa dalla memoria della CPU. È il caso "rischio 1" del
piano. Quanto costa in tempo per ciclo RTL va misurato o ricavato da fonti (prossimo passo).

## 3. Tetto di spesa con AWS Budgets

Fonte: https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-controls.html
Un'azione del budget può applicare una policy IAM o SCP, oppure agire su istanze EC2 o RDS indicate, in automatico o
dopo approvazione. La pagina non dice ogni quanto il budget viene ricalcolato: da verificare.

AWS Budgets: "AWS billing data, which Budgets uses to monitor resources, is updated at least once per day"
(https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-best-practices.html). Per questo il piano usa
anche lo spegnimento automatico dall'interno della macchina, con "InstanceInitiatedShutdownBehavior = terminate"
(https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Using_ChangingInstanceInitiatedShutdownBehavior.html).

## 4. Latenza di uno scambio passando dalla memoria della CPU

Cercato: documentazione F2, GitHub aws-fpga, re:Post, articoli. Nessuna misura pubblica su F2. Numero più vicino:
lettura DMA da 64 byte dalla memoria della CPU, mediana 547 ns (Xeon E5) e 1.213 ns (Xeon E3), Neugebauer et al.,
"Understanding PCIe performance for end host networking", SIGCOMM 2018
(https://www.cl.cam.ac.uk/teaching/1011/R02/papers/p327-neugebauer.pdf). Il tempo disponibile per lo scambio
dipende da efficienza del compilatore, clock e memoria: `lab/rtl-fpga/script/soglia_fase3.py` e `memoria_core.py`.
(`budget_comunicazione.py` e i suoi 14,68 µs sono superati: non contavano il limite di memoria, revisore esterno giro 2.)

## 5. Altre verifiche

- Licenza Vivado: AWS su re:Post dice che l'AMI per sviluppatori FPGA ha "a free license specifically for use on EC2
  instances" per lo sviluppo F1/F2 (https://repost.aws/questions/QUmRryRnaFTr2t7j-BTmsbpQ/vivado-license-issue-on-fpga-developer-ami).
  L'AMI su Marketplace: "This product is available free of charge" (Vivado/Vitis 2024.1).
- Creazione delle AFI: nel listino EC2 ufficiale di us-east-1 nessuna riga contiene "FpgaImage", "fpga image" o "AFI"
  (ricerca nel CSV del 14/12/2026): nessun prezzo a parte. Durata: "can take hours depending on the size of the design"
  (guida AFI di AWS F2).
- Durata delle sintesi: "The examples in the development kit take between 30 to 90 minutes to build" (README HDK F2).
- Disco e S3 (listino ufficiale): EBS gp3 0,08 $/GB-mese; S3 Standard 0,023 $/GB-mese
  (`lab/rtl-fpga/dati/prezzi_aws_storage_14-12.txt`).
- GPU per il piano B (listino ufficiale, us-east-1): g6.xlarge 0,8048 $/h, g5.xlarge 1,006 $/h, g6e.xlarge 1,861 $/h.

## 6. Verifiche aggiunte dopo la revisione gstack v2 (14/12/2026 sera)

- Licenza Vivado per la VU47P: ingegnere AWS F2 su re:Post: l'AMI per sviluppatori FPGA include "fully-featured
  XCVU47P AMD Vivado licenses"; consiglia di sintetizzare su macchine normali e usare f2.6xlarge solo per provare l'AFI
  (https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ/). Stessa pagina: quota F2 concessa a 8 vCPU in us-east-1,
  altra regione in attesa da 2 giorni.
- IVA: tabella AWS EMEA, riga "ITALY | 22% | 22%" (https://aws.amazon.com/tax-help/emea-vat-tables/).
- Cambio: 1,0820 dollari per euro, Banca d'Italia, cambi di riferimento dell'11/12/2026
  (https://www.bancaditalia.it/compiti/operazioni-cambi/cambio/cambi_rif_20261211).
- IPv4 pubblico: 0,005 $ per indirizzo per ora dal 1/2/2024
  (https://aws.amazon.com/blogs/aws/new-aws-public-ipv4-address-charge-public-ip-insights).
- Dominio .com su Route 53: 16 $ l'anno (listino Route 53 in PDF di AWS).
- cl_mem_perf (esempio AWS): misura la latenza solo verso la HBM; verso la CPU (PCIM) misura la banda. AFI pubblica
  agfi-064211c86af3e2d62, solo us-east-1. Per il passo 3a serve quindi un piccolo circuito di misura nostro.
- XCVU47P: 2.852 K celle logiche, 16 GB di HBM (pagina prodotto AMD Virtex UltraScale+ HBM).
- GPU per il piano B: g6.xlarge 0,8048 $/h (listino ufficiale, `prezzi_aws_ufficiali_14-12_us.txt`).
