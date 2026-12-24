# Fase 0: crediti gratuiti, quote e account (15/12/2026, rivisto con il piano v4)

Rivisto il 15/12 con i quattro punti del piano v4 (sezione 6, fase 0): quota Standard 64 vCPU, crediti non sicuri,
account creato da Mirco con guida, domanda F2 da 192 vCPU subito.

**RISPOSTA DI AWS, CHIUSA (24/12): 32 vCPU F dal 19/12, non 192. Per averne di più prima si usano le 32 (Mirco). Non si
chiede più a Mirco. Strada: `tabella-di-marcia/QUOTA-AWS.md`. Le righe qui sotto sono la storia.**

**Stato (15/12, DICHIARATO da Mirco nel progetto):** Mirco ha già un account AWS e ha inviato lui, dalla console, le
due domande di quota in us-east-1 (F 192 vCPU e Standard 64 vCPU). Risposta di AWS non ancora arrivata. Importo e
scadenza dei crediti dell'account: chiesti a Mirco, non ancora arrivati. La fase 0 per la parte nostra è finita;
resta l'attesa della risposta di AWS (piano B se la quota F2 non arriva: sezione 3.2).

**Stato (16/12 11:27 UTC, RIPORTATO da una schermata della console AWS mandata da Mirco):** caso 179734471400390
(aperto 15/12 14:25) "Work in progress"; caso 179734468800442 (aperto 15/12 14:24) "Pending amazon action". Nessuno
dei due è risolto. Quale dei due è la domanda F e quale la Standard non si legge dalla schermata (oggetto tagliato).

Cosa ha verificato / cosa NON ha verificato:
- **Verificato (RIPORTATO, pagine ufficiali AWS e AMD lette oggi):** requisiti e importi dei crediti AWS; i crediti
  non coprono le tasse; quota F di default a 0 vCPU; vCPU delle istanze F2; Vivado per la VU47P incluso nell'AMI.
- **Calcolato (STIMATO):** quanto resta da pagare sulle fasi 3a-6 con 100, 200 o 1.200 $ di crediti
  (`lab/rtl-fpga/piano-v4/costi_v4.py`, rifatto in `costi_v4_awk.sh`, stesso risultato; rilanciato il 15/12:
  1.660,27 €, 1.568,15 €, 646,92 €). Il vecchio conto (`lab/rtl-fpga/fase0/crediti.py`, piano v3) è superato.
- **Verificato (RIPORTATO, 15/12):** i passi di iscrizione AWS ([Create an AWS account](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-creating.html)).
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

**Quali crediti sono sicuri.** Sicuri solo i **100 $ all'iscrizione** (FAQ Free Tier, RIPORTATO). Altri 100 $ con
le attività guidate (da fare). I 1.000 $ di Activate Founders solo se c'è una società con un sito web funzionante.
I termini dei crediti dicono che un credito "may not be used in conjunction with any other promotional or incentive
offer" ([termini AWS](https://aws.amazon.com/awscredits/), sez. 6, RIPORTATO): che 200 $ e 1.000 $ si sommino **non
è garantito**. La sez. 1 non esclude le istanze F2 né EC2 (RIPORTATO), ma lascia ad AWS il diritto di escludere
altri servizi: la conferma vera è il primo addebito coperto.

**Conto (STIMATO, piano v4, IVA su tutto il consumo):** da pagare sulle fasi 3a-6 **1.660,27 €** con 100 $ di
crediti, **1.568,15 €** con 200 $, **646,92 €** con 1.200 $. Programma: `lab/rtl-fpga/piano-v4/costi_v4.py`, rifatto
in `costi_v4_awk.sh`. Ipotesi dichiarata: l'IVA si calcola sul consumo prima dei crediti (la pagina IVA di AWS non lo
dice); se si calcolasse dopo i crediti, resterebbe meno. Il numero da usare per decidere è quello con 100 $.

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

## 3. Quote: F2 (192 vCPU) e macchine normali (64 vCPU)

Le due domande partono **subito**, il giorno in cui c'è l'account (piano v4): l'attesa corre in parallelo alle fasi
1-2, che sono gratis.

### 3.1 Quota Standard (macchine normali)

- La quota "Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances" (codice `L-1216C47A`) ha valore
  predefinito **5 vCPU** ([quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html),
  RIPORTATO, riletta il 15/12; la pagina dà il valore predefinito senza dire che vale per ogni account nuovo).
- Una m7i.4xlarge per Vivado ne usa 16: senza aumento non parte nemmeno la prima simulazione della 3a.
- **Si chiedono 64 vCPU:** il massimo del calendario è 4 m7i.4xlarge in parallelo nella fase 4 (64); la r7i.8xlarge
  (32) è messa dopo le sintesi della fase 3 apposta, così non si superano mai le 64 (piano v4, sezione 3).
- Se arriva meno: catena B, B2, C del piano v4 (fase 0), stesse ore di macchina, cambia solo il tempo (+0,8 g con
  48-63 vCPU, +4,6 g con 32-47, +16,0 g con 16-31, STIMATO, `quota_standard.py`).

Testo della domanda (da inviare solo dopo che Mirco ha creato l'account e ha detto sì):

> Service: EC2, Region: us-east-1, Quota: Running On-Demand Standard (A, C, D, H, I, M, R, T, Z) instances
> (L-1216C47A), requested value: 64 vCPU. Use case: FPGA design builds with the AWS FPGA Developer AMI (Vivado synthesis and
> place-and-route) on m7i.4xlarge instances, up to 4 in parallel, plus one r7i.8xlarge for a large simulation model.
> Instances run only during scheduled build jobs, are shut down automatically, and spending is capped with AWS Budgets
> actions.

### 3.2 Quota F2

- La quota "Running On-Demand F instances" (codice `L-74FC7D96`) parte da **0 vCPU** su un account nuovo
  ([quote EC2](https://docs.aws.amazon.com/ec2/latest/instancetypes/ec2-instance-quotas.html), RIPORTATO).
- Servono: f2.6xlarge 24 vCPU, f2.48xlarge **192 vCPU** ([pagina F2](https://aws.amazon.com/ec2/instance-types/f2/),
  RIPORTATO). La quota conta le vCPU di tutte le istanze F accese insieme: per la fase 4 servono 192.
- Rischio (RIPORTATO, [re:Post](https://www.repost.aws/questions/QU8gFl099BSQ65D1_eUlj1qQ)): un utente ha ottenuto
  solo 8 vCPU in us-east-1 e aspettava risposta da giorni. Quindi la domanda va fatta presto e con un motivo chiaro.

**Si chiede subito 192 vCPU**, il giorno 1: la misura della 3a usa una f2.48xlarge (192 vCPU), e l'unico caso
pubblico trovato dice che la risposta può essere lenta e più bassa del chiesto.
**Catena se arriva meno o tardi (piano v4, dalla meno cara alla più cara):** B: domanda in parallelo in us-west-2
(Oregon ha le F2), con il sì di Mirco, 0 €; C: con 24 vCPU la 3a misura FPGA → memoria host → stessa FPGA su una
f2.6xlarge (4 h, 8,90 €, nella riserva); D: con 48 vCPU misura su f2.12xlarge (2 FPGA, 4 h, 17,80 €); E: Business
Support+ per un mese (29 $/mese, 32,59 € con IVA, +7 g, sì di Mirco); F: si continua con le fasi gratis e si ripete la
richiesta ogni 7 giorni, ogni volta con il sì di Mirco. Le sintesi Vivado non usano la quota F.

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

## 5. Guida per creare l'account (la fa Mirco)

AWS non fa finire l'iscrizione senza un metodo di pagamento valido e un telefono che riceve SMS o chiamate
([Create an AWS account](https://docs.aws.amazon.com/accounts/latest/reference/manage-acct-creating.html),
RIPORTATO, letta il 15/12). Per questo l'account lo crea Mirco; io non creo account né chiavi.

Passi (dalla pagina AWS, RIPORTATO):
1. Aprire la pagina **Sign up for AWS**.
2. Scrivere l'email dell'utente principale ("root") e un nome per l'account (per esempio "fenvix"), poi **Verify
   email address**, e scrivere il codice arrivato per email.
3. Scegliere una password forte: da 8 a 128 caratteri, con almeno tre tipi tra maiuscole, minuscole, numeri e
   simboli, diversa dall'email e dal nome dell'account.
4. Scegliere il piano dell'account: **paid plan** (il piano gratuito non vede tutti i servizi e non riceve i crediti
   Activate, FAQ Free Tier, RIPORTATO). Scegliere il paid plan non fa spendere niente finché non si accende una
   macchina.
5. Scrivere i dati di contatto e accettare l'AWS Customer Agreement.
6. Scrivere i dati di pagamento (carta valida: senza, l'iscrizione non va avanti).
7. Se lo chiede, confermare il telefono: prefisso, numero raggiungibile subito, **Send SMS**, scrivere il codice.
8. Piano di supporto: **Basic (gratis)**. Il piano a pagamento serve solo nella voce E della catena F2.
9. **Complete sign up**, poi aspettare l'email di attivazione (di solito pochi minuti, fino a 24 ore).

Dopo l'attivazione (consigli miei, non passi della pagina):
- attivare la verifica in due passaggi (MFA) sull'utente root;
- creare un budget in **AWS Budgets** con avviso a 10 € e azione di blocco (lo preparo io come testo quando serve:
  è nella fase 3a);
- **non** creare chiavi di accesso per l'utente root. Le chiavi per i programmi si creano più avanti, quando servono
  (fase 3a), con un utente separato e permessi minimi: le crea Mirco, io gli passo i passi.

## Cosa serve da Mirco (in quest'ordine)

1. Sapere se c'è una società con sito web (requisito di Activate Founders: vale fino a 1.000 $, non sommabile con
   certezza agli altri crediti).
2. Creare l'account (sezione 5). Nessuna spesa finché non si accende una macchina.
3. Il sì per inviare le due domande di quota (sezione 3: F 192 vCPU e Standard 64 vCPU, testi pronti). Le invia
   Mirco dalla console (Service Quotas), oppure mi dà accesso e le invio io: in tutti e due i casi serve il suo sì.
