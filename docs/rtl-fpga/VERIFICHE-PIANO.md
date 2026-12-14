# Verifiche per completare il piano FPGA (dal 14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** prezzi on-demand dal listino ufficiale AWS (Price List Bulk API); risposte AWS sul
  collegamento tra FPGA di F2; cosa possono fare le azioni dei budget AWS.
- **NON verificato (ancora):** latenza e banda di uno scambio FPGA -> memoria della CPU -> FPGA su F2;
  ritardo con cui AWS Budgets vede la spesa. Ancora non rivisto da gstack né dal revisore esterno.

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
