# Fase 0: crediti gratuiti e quota F2 (15/12/2026)

Cosa ha verificato / cosa NON ha verificato:
- **Verificato (RIPORTATO, pagine ufficiali AWS e AMD lette oggi):** requisiti e importi dei crediti AWS; i crediti
  non coprono le tasse; quota F di default a 0 vCPU; vCPU delle istanze F2; Vivado per la VU47P incluso nell'AMI.
- **Calcolato (STIMATO):** quanto dei costi del piano coprirebbero i crediti (`lab/rtl-fpga/fase0/crediti.py`, rifatto
  in `crediti_awk.sh`, stesso risultato).
- **NON verificabile da qui:** se Mirco ha una società con sito web (requisito di Activate); se AWS concede la quota
  F2 a un account nuovo e in quanto tempo; se i crediti del nuovo account valgono anche per le istanze F2 (la pagina
  dice solo "eligible service usage").

## 1. Crediti AWS possibili

| Offerta | Importo | Requisiti | Scadenza | Fonte |
| --- | --- | --- | --- | --- |
| Free Tier, account nuovo | 100 $ all'iscrizione + fino a 100 $ con attività guidate | account nuovo; per usare tutti i servizi serve il "paid plan" (il piano gratuito vede solo una parte dei servizi) | 6 mesi sul free plan; 12 mesi dall'iscrizione se si passa al paid plan (la FAQ riporta tutte e due le frasi) | [FAQ Free Tier](https://aws.amazon.com/free/free-tier-faqs/), [blog AWS](https://aws.amazon.com/blogs/aws/aws-free-tier-update-new-customers-can-get-started-and-explore-aws-with-up-to-200-in-credits/) |
| AWS Activate Founders | 1.000 $ (fino a 5.000 $ per alcuni) | società autofinanziata, fondata da meno di 10 anni, **sito web funzionante**, mai avuto crediti Activate, account sul paid plan | di solito 1-2 anni | [Activate credits](https://aws.amazon.com/startups/credits), [guida Activate](https://aws.amazon.com/aws-startups/learn/everything-you-need-to-know-about-aws-activate-credits/) |
| AWS Activate Portfolio | fino a 200.000 $ | serve un codice di un acceleratore o investitore | - | stessa pagina; **non applicabile ora** (nessun investitore) |

Il piano gratuito ("free plan") non può ricevere crediti Activate: serve il paid plan (FAQ Free Tier, RIPORTATO).

**I crediti non coprono le tasse** ([termini AWS Promotional Credit](https://aws.amazon.com/awscredits/), sez. 7,
RIPORTATO): conferma quello che il piano già dice.

**Conto (STIMATO):** costo stimato fasi 3-6 = 1.548,48 € con IVA, cioè 1.269,25 € senza IVA = 1.377,77 $. Con
1.200 $ di crediti (200 + 1.000) restano da pagare **443,00 €**, di cui 279,23 € di IVA. Con i soli 200 $ del
nuovo account restano **1.364,23 €**. Programma: `lab/rtl-fpga/fase0/crediti.py`, rifatto in `crediti_awk.sh`.
Ipotesi dichiarata: l'IVA si calcola sul consumo prima dei crediti (la pagina IVA di AWS non lo dice); se si calcolasse
dopo i crediti, resterebbe molto meno.

Nota non verificata: con una partita IVA italiana valida AWS Europe di solito applica l'inversione contabile e l'IVA
si recupera; da controllare solo se Mirco usa una società.

## 2. Offerte gratuite di FPGA

| Offerta | Cosa dà | Per chi | Utile a noi? |
| --- | --- | --- | --- |
| AMD Cloud Evaluation Programs | solo GPU Instinct e Radeon, **nessuna FPGA** | sviluppatori, accademici | No ([pagina AMD](https://www.amd.com/en/developer/resources/cloud-access.html)) |
| Testbed FPGA EPCC (Edimburgo) | accesso gratuito, domanda via email con affiliazione e uso previsto | "carichi scientifici e di ingegneria" | Forse, per prove su 1 FPGA; non ha F2 né 8 FPGA collegate a un host ([pagina](https://fpga.epcc.ed.ac.uk/docs/applying_for_access.html)) |
| Open Cloud Testbed (USA) | Alveo V80 in rete a 400G, integrazione in corso | non dichiarato, orientato alla ricerca | È già la voce E della fase 3a; contatto via email ([octestbed.org](https://octestbed.org)) |

Scrivere a EPCC o OCT è un contatto con terzi: chiede il sì di Mirco. Nessuna delle due sostituisce la misura su F2
della fase 3a.

## 3. Quota F2

- La quota "Running On-Demand F instances" (codice `L-74FC7D96`) parte da **0 vCPU** su un account nuovo
  ([quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html), RIPORTATO).
- Servono: f2.6xlarge 24 vCPU, f2.48xlarge **192 vCPU** ([pagina F2](https://aws.amazon.com/ec2/instance-types/f2/),
  RIPORTATO). La quota conta le vCPU di tutte le istanze F accese insieme: per la fase 4 servono 192.
- Rischio (RIPORTATO, [re:Post](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ)): un utente ha ottenuto
  solo 8 vCPU in us-east-1 e aspettava risposta da giorni. Quindi la domanda va fatta presto e con un motivo chiaro.

**Si chiede subito 192 vCPU**, perché il primo passo a pagamento (3a) usa una f2.48xlarge (192 vCPU).
**Piano B se AWS concede meno:** con almeno 48 vCPU si fa la 3a con l'alternativa F del piano (f2.12xlarge, 2 FPGA)
e si richiedono 192 con lo storico d'uso prima della fase 4; con 24 vCPU si anticipano le prove su 1 FPGA della fase 3
e si ripete la richiesta. Le sintesi Vivado non usano la quota F (girano su m7i/r7a). Piano C: altra regione con F2
(costa di più, piano v3). La domanda va inviata presto: l'attesa corre in parallelo alle fasi 1-2.

### Testo della domanda (da inviare solo con il sì di Mirco, dopo aver creato l'account)

> Service: EC2, Region: us-east-1, Quota: Running On-Demand F instances (L-74FC7D96), requested value: 192 vCPU.
> Use case: we are developing an RTL simulation accelerator for chip designers. We need one f2.6xlarge for single-FPGA
> bring-up and, for short scheduled sessions (4-15 hours), one f2.48xlarge to measure FPGA-to-host-memory-to-FPGA
> transfer latency across all 8 FPGAs. AFIs are built with the FPGA Developer AMI on non-F instances. Instances are
> shut down automatically after each session and spending is capped with AWS Budgets actions.

## 4. Licenza Vivado per la VU47P (lettura anticipata dalla fase 1)

La pagina F2 dice che l'AMI FPGA Developer include Vivado "at no additional software charge", senza nominare la
VU47P ([pagina F2](https://aws.amazon.com/ec2/instance-types/f2/)). La VU47P è nominata da un ingegnere del team F2
su [re:Post](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ): "Our FPGA Developer AMIs come with
fully-featured XCVU47P AMD Vivado licenses", e l'AMI gira anche su istanze non F (RIPORTATO, risposta in un forum,
non documentazione). La prova vera è la prima sintesi in fase 3, che non si può fare gratis.

## Cosa serve da Mirco

1. Sapere se c'è una società con sito web (requisito di Activate Founders: vale 1.000 $).
2. Il sì per creare l'account AWS (paid plan) e inviare la domanda di quota: nessuna spesa finché non si accende
   una macchina.
