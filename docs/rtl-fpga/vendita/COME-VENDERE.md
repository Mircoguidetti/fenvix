# Come vendere il simulatore senza vedere il Verilog del cliente e senza farci copiare (16/12/2026)

Domanda di Mirco (16/12, 14:33): in che forma vendere il prodotto, così che il cliente non ci consegni il suo
Verilog e noi non ci facciamo copiare compilatore e motore; quale soluzione è la più pulita e vende di più.
Punto di partenza: le risposte del coordinatore in chat del 16/12 (Marketplace con AMI e AFI, dashboard locale,
compilatore offuscato, Nitro Enclaves, nostro cloud), che erano **ipotesi non verificate**. Qui sono verificate
una per una. Solo ricerca: niente spese, niente codice, niente contatti.

**Cosa vendiamo e a chi:** un servizio a ore che fa girare la simulazione RTL di un chip molto più veloce di Verilator,
su FPGA AWS F2, dentro la CI; per startup di chip che oggi usano Verilator (da `HANDOFF.md`).

Etichette: RIPORTATO = scritto in una fonte pubblica (link); DICHIARATO = affermato da un venditore su sé stesso;
STIMATO = mio ragionamento; NON VERIFICATO = non controllato, con il motivo. Le citazioni delle pagine sono state lette
tramite uno strumento che riassume la pagina e riporta le frasi: vanno trattate come citazioni da ricontrollare
sull'originale prima di metterle in un contratto o in un piano con soldi.

## 1. Risposta breve

**Sì, il Marketplace di AWS nel conto del cliente è la forma giusta per la prima vendita, con due correzioni** a quello
che è stato detto in chat:

1. **La commissione non è piccola sull'offerta pubblica:** 20% per i prodotti AMI. Con un'offerta privata (prezzo
   trattato con un cliente preciso, sempre dentro il Marketplace) è 3% sotto 1 M$ (RIPORTATO, sez. 3.3). Quindi si
   vende con offerte private.
2. **"Sul nostro cloud è quasi impossibile per i chip" non è vero:** Cadence e Synopsys ospitano già i design dei
   clienti nei loro data center (Palladium Cloud, ZeBu Cloud) (RIPORTATO, sez. 4). È più difficile per una startup
   sconosciuta, non impossibile. Resta la seconda strada, non la prima.

Sulla protezione: la parte che conta davvero (l'immagine della FPGA, AFI) è protetta da AWS senza lavoro nostro. Il
compilatore no: sulla macchina del cliente lui ha `sudo` per regola del Marketplace. **Nitro Enclaves funziona sulla
carta su F2 ed è una buona difesa in più, ma non lo farei per la prima vendita** (sez. 5 e 6): costa lavoro, ha punti
non verificati, e le idee del nostro compilatore sono già pubbliche negli articoli (Manticore, Parendi, Lotus aperto).

## 2. Le parti del prodotto e dove girano

```
 CONTO AWS DEL CLIENTE (istanza F2 lanciata da lui)
 +-----------------------------------------------------------+
 |  Verilog del cliente  ->  [compilatore]  ->  programma    |
 |                                               dei core    |
 |  [runtime host: carica il programma, scambi fra FPGA,     |
 |   forme d'onda, risultati]  <->  FPGA con la NOSTRA AFI   |
 |  [dashboard locale]  legge i risultati sul disco          |
 +-----------------------------------------------------------+
        | (solo se il cliente accetta) telemetria anonima
        v
 NOI: nessun accesso alla macchina (regola del Marketplace)
```

| Parte | Cosa contiene di nostro | Chi la può leggere nel modello Marketplace |
|---|---|---|
| AFI (motore nella FPGA) | il disegno dei core | nessuno: AWS la tiene e la carica (sez. 3.1) |
| Compilatore | divisione, calendario, LUT (fasi 1-2) | il cliente, se lo smonta (ha `sudo`) |
| Runtime host | come si guida la FPGA, scambi fra FPGA | il cliente (deve parlare con la FPGA, non può stare in un enclave) |
| Programma dei core (uscita del compilatore) | il formato delle istruzioni | il cliente |
| Verilog e risultati | niente: sono del cliente | solo il cliente |

## 3. Verifica delle ipotesi della chat

### 3.1 L'AFI non si può scaricare né leggere: **confermato** (RIPORTATO)

FAQ di AWS FPGA ([copia della FAQ](https://github.com/patlachance/aws-fpga/blob/master/FAQs.md), scritta per F1):
"Marketplace customers actually have permission to use the AFI but no permission to see its code"; "The AFI image
can't be read or modified by the instance"; "The AFI image is not stored in the F1 instance nor AMI". L'AFI si vende
solo insieme a un'AMI: "AFIs are always sold bundled with an AMI under a single product code"
([guida F2](https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/hdk/docs/List-AFI-on-Marketplace.html)).
Per F2 la guida ufficiale dice che le AFI sono "the compiled and encrypted FPGA designs"
([guida AFI F2](https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/hdk/docs/Amazon-FPGA-Images-Afis-Guide.html))
e conferma la vendita insieme all'AMI, ma **non ripete** la frase "no permission to see its code": cercata nella guida
F2 (pagine AFI, Marketplace) senza trovarla. Lo stesso meccanismo per F2 è quindi STIMATO (stesso servizio, AFI
cifrate), non scritto.

### 3.2 Il Marketplace accetta prodotti FPGA su F2: **confermato** (RIPORTATO)

Annuncio AWS del 27/01/2026: le AMI con immagini FPGA si pubblicano in self-service, fino a 15 AFI per prodotto, su
istanze F2 ([annuncio](https://aws.amazon.com/about-aws/whats-new/2026/01/aws-marketplace-expands-ami-self-service-listing-experience-to-fpga-products)).

### 3.3 "AWS conta le ore e ci gira i soldi con una commissione": **confermato, con numeri diversi** (RIPORTATO)

Modelli di prezzo per le AMI ([pagina prezzi AMI](https://docs.aws.amazon.com/marketplace/latest/userguide/pricing-ami-products.html)):
a ore ("usage is rounded up to the nearest whole hour"), a ore con prova gratis 5-31 giorni, annuale, contratto
anticipato, e **a consumo** con unità scelte da noi (per esempio "Host hours", fino a 200 dimensioni) tramite AWS
Marketplace Metering Service. Contratti fino a 12 anni solo con offerte private.

Commissioni ([pagina commissioni](https://docs.aws.amazon.com/marketplace/latest/userguide/listing-fees.html)):
offerta pubblica AMI **20%**; SaaS 3%; offerte private 3% sotto 1 M$, 2% fra 1 e 10 M$, 1,5% sopra e sui rinnovi.

Conseguenze (STIMATO):
- l'arrotondamento all'ora intera penalizza una CI fatta di tanti lavori corti: meglio il modello a consumo, dove
  l'unità la contiamo noi nel programma e la mandiamo ad AWS (il cliente la vede in bolletta);
- con il modello a consumo il nostro programma deve parlare con il servizio di misura di AWS: è un collegamento a un
  servizio AWS, non a noi; **NON VERIFICATO** come lo vede un reparto sicurezza molto chiuso;
- la commissione del 20% dice di vendere con offerte private, che per una startup con pochi clienti sono comunque la
  forma naturale (prezzo trattato).

### 3.4 Regole del Marketplace che cambiano il disegno (RIPORTATO, [regole AMI](https://docs.aws.amazon.com/marketplace/latest/userguide/product-and-ami-policies.html))

- "A seller must not have access to instances run by a customer": **il cliente è protetto per regola**, non solo per
  scelta nostra. È un argomento di vendita.
- "AMIs must allow users to get fully privileged access (for example, to allow `sudo` access)": **il cliente è root**,
  quindi tutto quello che sta sul disco in chiaro lo può leggere. Il compilatore in chiaro non è protetto dalla tecnica.
- "Software must not collect or export customer data without the customer's knowledge and express consent": la
  telemetria anonima solo con consenso, come detto in chat.
- Un collegamento continuo a servizi del venditore è permesso se dichiarato nella scheda del prodotto.
- "AMIs must not use encrypted EBS snapshots" e "must not use encrypted file systems": un singolo file cifrato non è un
  file system cifrato (STIMATO), ma **NON VERIFICATO** che la revisione del Marketplace accetti un compilatore cifrato.

### 3.5 Nitro Enclaves su F2: **possibile sulla carta** (RIPORTATO), **mai provato** (NON VERIFICATO)

- F2 è nella tabella delle istanze che possono ospitare un enclave: "F2 | All instance types"
  ([Nitro Enclaves](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/nitro-enclave.html)).
- Un enclave: "no persistent storage, interactive access, or external networking"; parla solo con la sua macchina
  (vsock); "the data and applications inside the enclave cannot be accessed by the processes, applications, or users
  (root or admin) of the parent instance" (stessa pagina).
- La chiave si dà solo all'enclave giusto: la politica della chiave KMS può chiedere i valori `ImageSha384`/`PCR0`
  dell'immagine ([chiavi di condizione](https://docs.aws.amazon.com/kms/latest/developerguide/conditions-nitro-enclave.html));
  la risposta arriva come `CiphertextForRecipient`, cifrata con la chiave pubblica dell'enclave, con il testo in chiaro
  vuoto ([chiamate attestate](https://docs.aws.amazon.com/kms/latest/developerguide/attested-calls.html)): la macchina
  del cliente la vede passare ma non la legge (deduzione dal campo vuoto, STIMATO).

Cosa resta aperto:
- **Chiave nel nostro conto, enclave nel conto del cliente:** KMS permette le operazioni crittografiche (`Decrypt`,
  `GenerateDataKey`) da un altro conto, con politica della chiave nel nostro conto + politica IAM nel suo
  ([chiavi fra conti](https://docs.aws.amazon.com/kms/latest/developerguide/key-policy-modifying-external-accounts.html),
  RIPORTATO). Le condizioni di attestazione stanno nella politica della chiave (RIPORTATO, sopra). Che le due cose
  funzionino insieme è STIMATO: nessuna pagina mostra l'esempio completo; si prova gratis con due conti e un'istanza
  normale, ma servono due conti AWS (chiede il sì di Mirko).
- **Il compilatore deve stare nella memoria dell'enclave**, tolta alla macchina: la catena della fase 1 sul Rocket a
  64 core ha avuto un picco di 10,23 GB (MISURATO, `fase1/RISULTATI-fase1.md` riga 34); una f2.6xlarge ha 256 GiB
  ([pagina F2](https://aws.amazon.com/ec2/instance-types/f2/), RIPORTATO). Il SoC grande di fase 4 è più grande e non
  è ancora stato misurato: che stia nell'enclave lasciando abbastanza memoria all'host è STIMATO.
- **L'enclave non protegge il runtime host**, che deve parlare con la FPGA (l'enclave ha solo vsock). Il runtime resta
  in chiaro sul disco del cliente.
- **Canale nascosto (rischio per il cliente):** l'enclave parla con il nostro KMS attraverso la macchina del cliente.
  Una nota di Trail of Bits elenca i rischi dell'integrazione KMS, fra cui tempi e dimensioni del traffico che possono
  far trapelare informazioni ([Trail of Bits, 08/2026](https://blog.trailofbits.com/2026/08/05/a-few-notes-on-aws-nitro-enclaves-kms-integration/)).
  Rimedio semplice (STIMATO): l'enclave chiede la chiave **all'avvio, prima di ricevere il Verilog**; poi il cliente
  chiude il proxy verso KMS, che è suo. Così il cliente può controllare da solo che niente esca dopo.
- **Il cliente non vede dentro il nostro compilatore, quindi deve fidarsi** che non faccia altro: con la rete chiusa
  dopo l'avvio, il rischio è basso (STIMATO).

### 3.6 Compilatore "offuscato": **è la pratica normale del settore** (RIPORTATO per i grandi)

Synopsys Cloud BYOC: gli strumenti girano "in their own EDA environment on AWS" del cliente; Synopsys ospita solo il
server delle licenze e della misura, a minuto o a ora
([blog AWS su BYOC/FlexEDA](https://aws.amazon.com/blogs/industries/flexible-eda-licensing-in-aws-with-synopsys-cloud-byoc-with-flexeda)).
Cioè: il più grande venditore di strumenti per chip mette i suoi programmi sulle macchine del cliente e si protegge
con licenze e contratto, non con scatole chiuse. Siemens vende Innexis ANA sul Marketplace "alongside the AWS compute
resources" ([blog Siemens](https://blogs.sw.siemens.com/hardware-assisted-verification/2026/07/20/innexis-ana-now-available-in-aws-marketplace-accelerating-cloud-native-software-development-for-complex-socs/);
forma della consegna non detta nella pagina, NON VERIFICATO).

## 4. Come vendono gli altri

| Chi | Dove gira il design del cliente | Come si protegge il venditore | Fonte |
|---|---|---|---|
| Synopsys ZeBu Cloud | **nel data center di Synopsys** | hardware suo; "ISO 27001 and SOC2 Type 2 certified" (DICHIARATO) | [ZeBu Cloud](https://www.synopsys.com/verification/solutions/zebu-cloud-solution.html) |
| Cadence Palladium/Protium Cloud | **in un data center "Cadence-contracted"**, camere isolate | hardware suo; capacità comprata in anticipo a blocchi di 32 M porte (DICHIARATO) | [Palladium Cloud](https://www.cadence.com/en_US/home/solutions/cadence-cloud/palladium-cloud.html) |
| Synopsys Cloud BYOC | nel conto cloud del cliente | licenze con server di misura ospitato da Synopsys | sez. 3.6 |
| Siemens Innexis ANA | su AWS, comprato dal Marketplace | non detto | sez. 3.6 |
| VeriFire (SilverLining EDA) | su F1 di AWS (la pagina letta, 06/11/2024, nomina solo F1) | non detto nella pagina letta | [blog AWS](https://aws.amazon.com/blogs/industries/awsec2fiandverifire) |

Cosa dice la tabella (STIMATO):
- **L'emulazione "a casa del venditore" esiste ed è normale** per i grandi: i clienti mandano il design, con
  certificazioni (SOC 2, ISO 27001) e contratti. Mirko ha ragione che per una startup è più difficile: il cliente si
  fida di Cadence, non di uno sconosciuto. Il prezzo per entrare è una certificazione SOC 2 (tempo e soldi, **non
  stimati qui**).
- **Il software a casa del cliente con protezione legale e server di licenze del venditore** è lo standard per i
  programmi (BYOC). Nessuno dei grandi, nelle pagine lette, usa enclave per proteggere il suo compilatore.

## 5. Le alternative

| | A. Marketplace, offerta privata, nel conto del cliente | B. A + compilatore in Nitro Enclave | C. Nostro cloud (servizio) | D. Licenza BYOL con nostro server di licenze |
|---|---|---|---|---|
| Verilog del cliente | resta da lui | resta da lui | **viene da noi** | resta da lui |
| AFI (motore) | protetta da AWS | protetta da AWS | protetta (è nostra macchina) | protetta da AWS |
| Compilatore | leggibile da un esperto; contratto + binario | chiuso | chiuso | leggibile; contratto |
| Runtime host | leggibile | leggibile | chiuso | leggibile |
| Fatturazione | AWS, in bolletta, 3% | AWS, 3% | nostra (o SaaS sul Marketplace, 3%) | nostra |
| Lavoro in più per noi | scheda, AMI, misura a consumo | A + enclave, KMS fra conti, prove | sicurezza, SOC 2, gestione FPGA per tutti | server licenze sempre acceso |
| Ostacolo per il cliente | quota F2 da chiedere nel suo conto (parte da 0 vCPU, RIPORTATO in `FASE0-crediti-quota.md`) | come A + capire l'enclave | fidarsi di una startup con il design | come A + un collegamento continuo verso di noi |
| Chi lo fa già | venditori di AFI sul Marketplace; nessun venditore EDA trovato (Siemens ANA: forma non detta, gira su Graviton senza FPGA) | nessuno trovato nell'EDA | Synopsys, Cadence | Synopsys BYOC |

Il problema comune ad A, B e D: **la quota F2 del cliente**. Su un conto nuovo parte da 0 e va chiesta ad AWS (la
nostra domanda di quota è ancora senza risposta, `FASE0-crediti-quota.md`). Per una startup di chip con un conto AWS
già usato potrebbe essere veloce, **NON VERIFICATO**. Piano B: C come prova gratuita su un design pubblico o finto,
così il cliente vede la velocità prima di chiedere la quota.

## 6. Raccomandazione (STIMATO, da CEO)

1. **Prima vendita: A con offerta privata.** Motivi: il Verilog non esce mai dal cliente e il Marketplace ci vieta di
   entrare nelle sue macchine (argomento forte per i chip); il motore è protetto da AWS gratis; commissione 3%; il
   cliente paga dal budget AWS che ha già. Attenzione: per il software EDA in casa del cliente **senza** server di
   licenze del venditore non ho trovato un precedente (Synopsys BYOC usa un server di misura suo, quindi è D, sez. 3.6).
   A è più semplice di D e più gradito ai reparti sicurezza (nessun collegamento verso di noi), ma è nuovo nell'EDA.
2. **Prezzo: la regola di `CLAUDE.md` ("niente licenze: pilot a prezzo fisso, poi percentuale del risparmio
   verificato") si rispetta solo in parte, e lo dico apertamente.** Il pilot a prezzo fisso si fa con un'offerta
   privata a contratto (pagamento anticipato, sez. 3.3). La "percentuale del risparmio verificato" invece **non è un
   modello del Marketplace**: il Marketplace fattura ore o unità misurate. Si può avvicinare scegliendo come unità le
   ore di Verilator risparmiate (misurate dal nostro runtime contro una corsa di riferimento), ma è un'idea STIMATA, da
   decidere con Mirko insieme al prezzo (decisione grande). L'opzione D (licenza BYOL) è esclusa da questa regola.
   Sul conflitto fra prova gratis e consumo vedi sez. 6-bis.
3. **Il compilatore si protegge come fanno tutti:** binario compilato, niente sorgenti, condizioni d'uso (EULA) nel
   contratto del Marketplace (non è una licenza venduta: è il contratto che vieta di smontarlo), versioni nuove
   frequenti. Rischio accettato: un esperto può smontarlo. Lo accetto perché il valore non
   è nel segreto (le idee sono negli articoli e Lotus è aperto, `CONCORRENTI-16-12.md`), è nel numero di fase 4 e
   nell'integrazione con la CI.
4. **Nitro Enclave (B) come difesa pronta, non subito.** È la strada se un concorrente o un cliente ci copia, o se un
   investitore lo chiede. Prima di metterlo in un piano servono due prove: chiave nel nostro conto usata da un enclave
   nel conto di un altro, e compilatore dentro l'enclave su F2. La seconda costa ore di F2: chiede il sì di Mirko e va
   messa insieme a una sessione F2 già pagata in fase 3.
5. **Nostro cloud (C) per la prova gratuita su design pubblici**, e come prodotto vero solo dopo SOC 2, se i clienti
   lo chiedono.
6. **Non sono d'accordo con una parte della chat:** "nessuno perde niente" con l'enclave è vero per il compilatore, non
   per il runtime host, che resta leggibile. E la commissione non è "una commissione" generica: 20% in pubblico, 3% in
   privato.

## 6-bis. Cosa cambia per le fasi di oggi (STIMATO, dalla revisione gstack)

La scelta di vendita serve davvero solo in fase 6, ma due cose vanno tenute vere da subito, perché costano poco ora e
molto dopo:
1. **Compilatore e runtime girano senza chiamare noi.** Nessuna chiamata a servizi nostri durante la compilazione o
   la simulazione; la sola uscita permessa è verso servizi AWS (misura del Marketplace), dichiarata nella scheda.
2. **Il compilatore si installa come un pacchetto chiuso**, con gli strumenti esterni (circt-verilog, firtool,
   KaHyPar) così come sono, mai modificati (regola del progetto), e senza sorgenti nostre. Così A e B restano
   possibili senza riscrivere niente.

Prova gratuita: la prova gratis del Marketplace (5-31 giorni) esiste **solo per i prodotti a ore**, non per quelli a
consumo, e copre una sola istanza (RIPORTATO, [pagina prezzi AMI](https://docs.aws.amazon.com/marketplace/latest/userguide/pricing-ami-products.html),
letta dal revisore esterno). Quindi le due cose non stanno nello stesso prodotto. Strade (STIMATO): (a) prova gratis su
una sola F2 come prodotto a ore separato, poi contratto privato; (b) nessuna prova gratis nel Marketplace e prova nel
nostro conto su un design pubblico (C), che serve comunque a chi non ha quota F2. Una prova a più FPGA (fase 4) con la
prova gratis del Marketplace non si fa. La scelta è di Mirko insieme al prezzo.

## 7. Rischi

| Rischio | Quanto pesa (STIMATO) | Cosa fare |
|---|---|---|
| Il cliente non ha quota F2 | alto per la prima prova | prova gratuita nel nostro conto su design pubblici (C) |
| Un grande rifà l'idea | alto, non dipende dalla forma di vendita | velocità di sviluppo, numero di fase 4 |
| Il compilatore viene smontato | basso (clienti che vivono di IP, contratto) | B pronto come piano |
| La revisione del Marketplace rifiuta qualcosa (compilatore cifrato, misura a consumo) | NON VERIFICATO | leggere le regole complete prima della fase 6 |
| Le citazioni lette con lo strumento sono imprecise | medio | rileggere sull'originale prima di un contratto |

## 8. Cosa non ho verificato

- Che la frase "no permission to see its code" valga per F2 (la fonte è la FAQ di F1, copia di terzi).
- Chiave KMS fra conti diversi con attestazione dell'enclave; enclave e FPGA sulla stessa F2 (nessuna prova: costa).
- Come VeriFire e Siemens consegnano davvero il prodotto (pagine lette senza dettagli).
- Tempo e costo di una certificazione SOC 2: non cercati, perché servono solo per C come prodotto.
- Se i clienti accettano la telemetria: non chiesto a nessuno (regola: niente contatti).
