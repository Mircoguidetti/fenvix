# Quanto far pagare Fenvix su AWS Marketplace (17/12/2026)

Domanda di Mirco (17/12, 15:40): quanto far pagare Fenvix, all'ora o al minuto, venduto su AWS Marketplace sopra le
f2.48xlarge (8 FPGA). Quattro punti: prezzi veri; valore di un'ora risparmiata; tre prezzi con l'incasso annuo per
1, 3 e 5 macchine (startup come Olix o Fractile); il numero che cambia tutto. Solo ricerca e conti: 0 €, niente AWS,
niente contatti.

**Cosa vendiamo e a chi:** un servizio a ore che fa girare la simulazione RTL di un chip grande molto più veloce di
Verilator, sulle f2.48xlarge nel conto AWS del cliente, con offerta privata sul Marketplace; per startup di chip che
oggi usano Verilator o cocotb (`docs/rtl-fpga/HANDOFF.md`, `docs/rtl-fpga/vendita/COME-VENDERE.md`). Ogni numero
fuori da questa riga non entra nei conti.

Etichette: **MISURATO** = l'ho letto o contato io oggi da un file o dal listino; **RIPORTATO** = scritto in una
fonte pubblica o in un file del repo (link); **DICHIARATO** = un'azienda lo dice di sé stessa; **STIMATO** = mio
ragionamento, e anche ogni risultato di programma che usa un ingresso STIMATO (per esempio tutto quello che dipende da
`w`, dalle ore o da S): il programma garantisce il conto, non l'ingresso. Le pagine web lette con lo strumento che riassume vanno ricontrollate sull'originale prima di un
contratto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** prezzi di f2.48xlarge nelle 8 regioni e dei Savings Plan, dal listino ufficiale AWS di oggi, letti
  in due modi; conti del valore e dei prezzi fatti con un programma (`calcoli/valore.py`, formule chiuse) e rifatti in un
  secondo modo (`calcoli/per_test.awk`: conto per test, prezzi e S minimi per bisezione, incassi e spese sommati ora
  per ora): tutti i numeri della sez. 3, 4 e 5 escono uguali dai due. Non è indipendente il costo dell'ingegnere
  (stessa somma, divisa per giorni invece che per ore; controllata anche a mano: 123.000 + 17.700 + 3.690 = 144.390 £).
  Tutti gli ingressi, compresi S, w e ore, sono in `dati/ingressi.csv`, letti da tutti e due i programmi.
- **NON verificato, e non verificabile oggi:** quanta parte del tempo di attesa è lavoro perso dell'ingegnere (`w`,
  sez. 3.2): nessuna fonte pubblica lo dà, si misura solo con un cliente; la velocità vera di Fenvix (`S`, sez. 5):
  arriva dalla fase 2 e dalla fase 4; se un cliente paga e quanto.
- **Cercato e non trovato:** un listino pubblico di VCS e Xcelium e un prezzo orario pubblico di Palladium e ZeBu
  (sez. 2.2 e 2.3, con cosa ho cercato); un simulatore RTL con prezzo pubblico sul Marketplace (sez. 2.4).

## 1. Risposta breve

1. **Prezzo consigliato: 23 $ per ora di f2.48xlarge, cioè 0,38 $ al minuto, contato al minuto**, sopra i 15,84 $/h
   che il cliente paga ad AWS (Virginia). È il **prezzo medio**: metà del valore netto che il cliente ottiene nel caso
   di riferimento (S = 3, il traguardo del piano; w = 0,25). Basso 11 $/h, alto 35 $/h (sez. 4). **Proposta di Claude;
   decide Mirko:** scegliere il prezzo è una decisione grande (`CLAUDE.md`, Autorizzazione punto 3).
2. **Incasso per cliente all'anno, con il prezzo medio e 2.000 ore per macchina, dopo il 3% ad AWS:** 44.620 $ con
   1 macchina, 133.860 $ con 3, 223.100 $ con 5 (STIMATO, sez. 4.2).
3. **Al minuto, non all'ora:** il prodotto AMI a ore del Marketplace arrotonda all'ora intera; il modello a consumo
   con unità nostre no (RIPORTATO, `COME-VENDERE.md` sez. 3.3). La CI fa tanti lavori corti: l'ora intera li
   penalizza.
4. **Il numero che cambia tutto è S, la nostra velocità contro il miglior Verilator multithread.** Oggi la stima di
   fase 2 dice 1,9-3,5 volte, e il limite basso riscalato con il 64 core di oggi circa 2,7 (STIMATO, non approvata,
   sez. 5). Con S = 10 lo stesso conto darebbe un prezzo medio
   di circa 128 $/h invece di 23.
5. **Non sono d'accordo con un'idea che gira nel progetto:** a 3 volte Verilator, Fenvix **non** si vende come
   risparmio di calcolo. Se nessuno aspetta il test (regressione di notte), il cliente perde anche se il nostro prezzo
   è 0: la f2.48xlarge costa come 5,55 ore della CPU che fa girare Verilator (sez. 3.3). Il valore a 3 volte viene
   tutto dal tempo dell'ingegnere che aspetta. Quindi si vende per i test lunghi che qualcuno aspetta (debug, avvio
   del sistema operativo, carichi lunghi), non per le regressioni notturne: per venderle al prezzo medio servono
   S ≥ 13,6 contro Verilator multithread e S ≥ 21,1 contro Verilator a 1 thread su tutti i core (sez. 3.3).

## 2. I prezzi veri

### 2.1 f2.48xlarge nelle 8 regioni (RIPORTATO, listino AWS)

Le 8 regioni sono quelle dell'annuncio AWS del 12/11/2025 ([annuncio](https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-ec2-f2-instances-four-additional-aws-regions)).
Prezzi dal listino ufficiale ([Price List bulk API](https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonEC2/current/region_index.json),
versione `20261217002633`), on-demand, Linux, senza software: `calcoli/prezzi_f2.py` → `calcoli/uscita_prezzi_f2.txt`;
secondo modo `calcoli/prezzi_f2.awk` (lettore CSV scritto in awk) → `calcoli/uscita_prezzi_f2_awk.txt`: uguali.

| Regione | $/h | $ per FPGA-ora |
|---|---|---|
| Virginia (us-east-1) | 15,84 | 1,98 |
| Oregon (us-west-2) | 15,84 | 1,98 |
| Canada (ca-central-1) | 17,424 | 2,178 |
| Sydney (ap-southeast-2) | 19,008 | 2,376 |
| Seul (ap-northeast-2) | 19,008 | 2,376 |
| Francoforte (eu-central-1) | 19,80 | 2,475 |
| Londra (eu-west-2) | 20,592 | 2,574 |
| Tokyo (ap-northeast-1) | 21,3888 | 2,6736 |

Controllo sulla fonte: Virginia 15,84 e Francoforte 19,80 coincidono con `lab/rtl-fpga/dati/prezzi.csv` (altro file
AWS, letto il 14/12); Virginia 15,84 coincide con [instances.vantage.sh](https://instances.vantage.sh/aws/ec2/f2.48xlarge)
(RIPORTATO).

- **Istanze riservate: non esistono per f2.48xlarge** (0 righe "Reserved" in tutte e 8 le regioni, MISURATO dal
  listino; Vantage scrive "N/A", RIPORTATO). Il conteggio vede le riservate quando ci sono: con lo stesso metodo la
  c7i in Virginia ne ha 880 righe (`dati/conteggio-reserved.txt`; il file `aws-c7i-us-east-1.csv` tiene solo le righe
  on-demand per stare piccolo, lì lo 0 è il taglio).
- **Savings Plan (Virginia):** da 12,474 $/h (Compute, 1 anno, senza anticipo) a 5,956 $/h (EC2 Instance, 3 anni,
  tutto anticipato) (RIPORTATO, listino Savings Plan del 17/12, estratto in `dati/aws-savings-plan-f2-48xlarge-us-east-1.csv`).
  Si paga 24 ore su 24: con 2.000 ore all'anno conviene l'on-demand (2.000 × 15,84 = 31.680 $ contro 8.760 × 9,979
  = 87.418 $ del più economico a 1 anno senza anticipo, conto a mano).
- **Spot:** 5,909 $/h (RIPORTATO da Vantage, regione non indicata); la macchina può essere tolta in ogni momento,
  quindi non va bene per un test lungo che qualcuno aspetta (STIMATO).
- La Virginia costa meno di tutte: nei conti uso 15,84 $/h. In Tokyo il prezzo massimo del caso di riferimento scende
  da 46,84 a 41,29 $/h (`uscita_valore.txt`): il prezzo medio di 23 $/h regge in tutte le regioni.

### 2.2 Licenze VCS e Xcelium: nessun listino pubblico

Cercato: pagine Synopsys Cloud e Cadence (negozio online e OnCloud), Marketplace, blog AWS, Vendr, G2, deepchip,
bandi pubblici cinesi. Nessuno pubblica il prezzo di un posto di VCS o di Xcelium. Quello che c'è:

| Cosa | Numero | Etichetta e fonte |
|---|---|---|
| Licenze EDA rispetto al calcolo | "typically cost 3–5× or more than the underlying compute" | RIPORTATO, [AWS Builder Center, 19/05/2026](https://builder.aws.com/content/3Doi7coovAgolsB3F56I7BiOOpl/eda-licensing-on-aws-vendor-models-and-license-aware-scheduling) |
| Synopsys sul Marketplace | solo licenza propria (BYOL), nessuna offerta sul Marketplace | RIPORTATO, stessa fonte |
| Contratto mediano con Synopsys (tutti i prodotti) | 28.000 $/anno, da 10.793 a 137.900 $, 47 acquisti | RIPORTATO, [Vendr](https://www.vendr.com/marketplace/synopsys) |
| Simulatore Metrics (oggi DSim di Altair) in cloud | 0,04 $ al minuto per lavoro (2,40 $/h), nel 2018 | DICHIARATO, [deepchip ESNUG 580](https://www.deepchip.com/items/0580-02.html) |
| Bando dell'Istituto di calcolo dell'Accademia cinese (6 licenze Synopsys, fra cui simulazione e debug) | 4,5 M CNY in tutto, prezzi singoli non dati | RIPORTATO, [Sina, 24/12/2021](http://finance.sina.com.cn/jjxw/2021-12-24/doc-ikyamrmz0913309.shtml) |

Per i conti: **le licenze non entrano**, perché il cliente del piano usa Verilator (gratis). Per un cliente che usa un
simulatore commerciale (Olix scrive SystemVerilog/UVM, sez. 4.4) il valore di Fenvix sale del costo della licenza
risparmiata; quanto, non si può dire senza un listino.

### 2.3 Emulatori Palladium e ZeBu: nessun prezzo orario pubblico

Cercato: pagine Cadence e Synopsys (Palladium Cloud, ZeBu Cloud), deepchip, EE Journal, SemiWiki, articoli
scientifici. Si comprano o si affittano con contratti privati: Palladium Cloud vende capacità in anticipo a blocchi
di 32 M porte (DICHIARATO, citato in `COME-VENDERE.md` sez. 4). Quello che c'è:

| Cosa | Numero | Etichetta e fonte |
|---|---|---|
| Costo per porta | ZeBu 0,0025-0,01 $; Veloce 0,005-0,02 $; Palladium 0,02-0,05 $ | RIPORTATO, fonte debole (blog di una società di servizi, [ACL Digital](https://www.acldigital.com/blogs/emulation-platform-comparison), 2025) |
| Mercato degli emulatori | circa 2 miliardi $; costosi, solo per le aziende grandi | RIPORTATO, Lotus (MIT, ISCA 2026), introduzione, rif. [33] ([PDF](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)) |
| Velocità di un emulatore | stimata 800 kHz | RIPORTATO, Lotus tab. IV (`docs/rtl-fpga/CONCORRENTI-16-12.md`) |

Ordine di grandezza (STIMATO, conto a mano): lr10 ha circa 20 milioni di porte (`docs/memos/rtl-fpga-verifica-14-12.md`
sez. 5bis); con i costi per porta sopra vuol dire 50.000-200.000 $ di ZeBu o 400.000-1.000.000 $ di Palladium per la
sola capacità. Non lo uso nei conti: la fonte è debole e un emulatore è circa 24-44 volte più veloce della nostra
stima di fase 2 (800 kHz contro 18-33 kHz) e 28,8 volte il traguardo di 27,8 kHz, quindi è un altro prodotto. Serve solo a dire che **il nostro cliente è chi non
può comprare un emulatore**, come già scritto nel piano.

### 2.4 Simulatori e prodotti simili già sul Marketplace

Il Marketplace non si può cercare con lo strumento (la pagina di ricerca blocca i robot); ho cercato con il motore di
ricerca e aperto le schede trovate.

| Prodotto | Venditore | Prezzo | Etichetta e fonte |
|---|---|---|---|
| Innexis ANA (piattaforma virtuale, non simulatore RTL) | Siemens | solo offerta privata, per utente (prezzo pubblico 1 $ segnaposto) | DICHIARATO, [scheda](https://aws.amazon.com/marketplace/pp/prodview-2r6gvezsncxv4) |
| Cadence Managed Cloud Service | Cadence | solo offerta privata (servizi professionali) | DICHIARATO, [scheda](https://aws.amazon.com/marketplace/pp/prodview-dhdwp4ol6fupg) |
| **DRAGEN (genomica su FPGA F2)** | Illumina | **30 $/h su f2.6xlarge, 45 $/h su f2.12xlarge** (solo software) | DICHIARATO, [scheda](https://aws.amazon.com/marketplace/pp/prodview-ypz2tpzy6f5xq) |
| LLM Chatbot su F2 | HyperAccel | 0,20 $/h su f2.6xlarge | DICHIARATO, [scheda](https://aws.amazon.com/marketplace/pp/prodview-by6q2abfv2taa) |

- **Nessun simulatore RTL con prezzo pubblico trovato.** I tre grandi vendono con offerte private o con licenza propria.
- **Il confronto più utile è DRAGEN:** un software su FPGA F2 venduto a ore. Il suo prezzo è 15,15 volte l'hardware
  su f2.6xlarge (30 / 1,98) e 11,36 volte su f2.12xlarge (45 / 3,96) (`uscita_valore.txt`). Il nostro prezzo medio è
  1,45 volte l'hardware. Dice che il Marketplace accetta software su FPGA molto più caro della macchina; non dice che
  un cliente di chip lo accetti per noi (STIMATO).
- **Commissioni:** 20% con offerta pubblica, 3% con offerta privata sotto 1 M$ (RIPORTATO, `COME-VENDERE.md` sez. 3.3).
  Nei conti uso il 3%.

## 3. Quanto vale per il cliente un'ora risparmiata

### 3.1 Costo di un ingegnere di verifica (Olix e Fractile)

| Cosa | Numero | Etichetta e fonte |
|---|---|---|
| Stipendio di un DV engineer di Olix a Bristol, posto senior/staff (5+ anni) | da 123.000 £ (più azioni) | DICHIARATO, [annuncio Olix](https://olix.com/careersatolix/digital-design-verification-engineer) |
| Stesso annuncio, Austin | da 217.000 $ | DICHIARATO, stesso annuncio (non usato: Fractile e Olix-Bristol sono nel Regno Unito) |
| Fractile | stipendio non pubblicato; uso lo stesso di Olix | annuncio [Fractile](https://job-boards.eu.greenhouse.io/fractile/jobs/4874020101) (DICHIARATO "competitive"); STIMATO |
| Contributi del datore | 15% sopra 5.000 £ | RIPORTATO, [gov.uk 2026-27](https://www.gov.uk/guidance/rates-and-thresholds-for-employers-2026-to-2027) |
| Pensione | 3% dello stipendio | STIMATO (minimo legale, applicato per semplicità a tutto lo stipendio) |
| Ore lavorate all'anno | 1.702,5 | STIMATO: 7,5 h × (260 − 25 ferie dell'annuncio Fractile − 8 festivi) |
| Cambio | 1 £ = 1,2760 $ | RIPORTATO, [BCE 16/12/2026](https://www.ecb.europa.eu/stats/shared/pdf/eurofxref.pdf): 1,0704 $ e 0,83885 £ per euro |

**Costo orario dell'ingegnere: 108,22 $/h** (144.390 £ all'anno con contributi e pensione; STIMATO, perché pensione e
ore sono stime; conto nel programma,
`calcoli/uscita_valore.txt`; rifatto per giorno lavorativo in awk: 811,66 $ al giorno, stesso valore).
Sensibilità: con lo stipendio medio di Payscale per il Regno Unito (48.508 £, 39 profili, gennaio 2024, RIPORTATO,
[Payscale](https://www.payscale.com/research/UK/Job=Design_Verification_Engineer/Salary)) il costo scende a 42,34 $/h
e i tre prezzi scendono a 3, 6 e 10 $/h. Uso l'annuncio di Olix perché la domanda è su startup come Olix, che lo
pubblicano, e perché i posti aperti di tutte e due sono senior (Fractile chiede 6+ anni, DICHIARATO, annuncio);
Payscale mescola aziende e livelli diversi. Quindi il prezzo medio vale per i test aspettati da ingegneri senior; per
un ingegnere medio vale la riga Payscale.

### 3.2 Tempo perso ad aspettare i test

- Un'ora di Fenvix fa i cicli di **S ore** di Verilator multithread: il test finisce **S − 1 ore prima**.
- Solo una parte di quel tempo è lavoro perso: l'ingegnere nel frattempo fa altro. Chiamo **w** questa parte.
  **Nessuna fonte pubblica dà w** (cercato negli studi Wilson Research Group di Siemens). Il dato più vicino: gli
  ingegneri di verifica passano il 44% del tempo nel debug (RIPORTATO, studio Wilson 2018 citato da
  [SemiEngineering](https://semiengineering.com/debug-tops-verification-tasks)), e nel debug si rilancia lo stesso test
  e si aspetta. Uso tre scenari: w = 0,1; 0,25 (riferimento); 0,5 (STIMATO).
- **Come si misura w (soluzione):** nel pilot si leggono i registri della CI del cliente (quando parte il test, quando
  finisce, quando l'ingegnere rilancia). È anche la base della "percentuale del risparmio verificato" di `CLAUDE.md`.

### 3.3 Il conto (`calcoli/valore.py`, rifatto in `calcoli/per_test.awk`)

Valore lordo di un'ora di Fenvix: **V = S × CPU + (S − 1) × w × 108,22**, dove CPU = 2,856 $/h, il prezzo di una
c7i.16xlarge (32 core, RIPORTATO dal listino), la macchina che serve per il miglior Verilator di Parendi su lr10
(9,27 kHz a 28 thread su un Xeon 6348, RIPORTATO, Parendi tab. 3 e tab. 2, [PDF](https://arxiv.org/pdf/2403.04714)).
Il cliente paga anche la f2.48xlarge: **prezzo massimo di Fenvix = V − 15,84**.

Prezzo massimo in $ per ora di f2.48xlarge (STIMATO: conto dei programmi su ingressi stimati; negativo = il cliente
perde anche a prezzo 0):

| S \ w | 0 (nessuno aspetta) | 0,1 | 0,25 | 0,5 |
|---|---|---|---|---|
| 1,5 | −11,56 | −6,14 | 1,97 | 15,50 |
| 1,9 | −10,41 | −0,67 | 13,94 | 38,29 |
| **3 (traguardo)** | −7,27 | 14,37 | **46,84** | 100,95 |
| 3,5 | −5,84 | 21,21 | 61,79 | 129,43 |
| 5 | −1,56 | 41,73 | 106,66 | 214,88 |
| 10 | 12,72 | 110,12 | 256,22 | 499,71 |
| 30 | 69,84 | 383,68 | 854,44 | 1.639,05 |

Il secondo modo (conto per test di 10⁹ cicli, prezzo trovato per bisezione) dà la stessa tabella cifra per cifra
(`calcoli/uscita_per_test.txt`).

Cosa dice la tabella:
- **Colonna w = 0 (nessuno aspetta):** sotto S = 5,55 il cliente perde anche a prezzo 0 (15,84 / 2,856). Con i
  Savings Plan a 3 anni su tutte e due le macchine il pareggio è 5,44: quasi uguale (prezzi RIPORTATI dal listino).
  **Con un prezzo nostro il pareggio sale:** al prezzo medio di 23 $/h serve S ≥ 13,60 (tab. 4.1).
- **In regressione** (tanti test in parallelo) Verilator si fa girare a 1 thread su tutti i 32 core: 14,4 kHz in tutto
  contro 9,27 del multithread. Il pareggio a prezzo 0 sale a **S = 8,62**, e al prezzo medio a **S = 21,13**
  (STIMATO: 1 thread misurato da Parendi su un altro processore; uguale nei due programmi).

## 4. Tre prezzi e quanto incassiamo

### 4.1 I tre prezzi (STIMATO; regola: quota del valore netto nel caso S = 3, w = 0,25, cioè 46,84 $/h)

| Prezzo | Quota nostra del netto | $ per ora di f2.48xlarge | $ al minuto | Cliente paga in tutto (Virginia) | S minimo perché il cliente non perda, con w = 0 / 0,1 / 0,25 / 0,5 | S minimo in regressione (w = 0, 1 thread per core) |
|---|---|---|---|---|---|---|
| Basso | 25% | 11 | 0,183 | 26,84 $/h | 9,40 / 2,75 / 1,80 / 1,42 | 14,60 |
| **Medio** | 50% | **23** | **0,383** | 38,84 $/h | 13,60 / 3,63 / 2,20 / 1,63 | 21,13 |
| Alto | 75% | 35 | 0,583 | 50,84 $/h | 17,80 / 4,51 / 2,60 / 1,84 | 27,65 |

La "percentuale del risparmio verificato" di `CLAUDE.md` diventa così un prezzo orario: il Marketplace fattura ore o
unità, non percentuali (RIPORTATO, `COME-VENDERE.md` sez. 6 punto 2). Dopo il pilot si rifà il conto con S e w misurati
sui test del cliente e si tiene la stessa quota.

### 4.2 Incasso nostro all'anno per cliente (dopo il 3% ad AWS; STIMATO, uguale nei due programmi)

Con **2.000 ore per macchina** (STIMATO: 8 h × 250 giorni, cioè quando qualcuno aspetta il test):

| Prezzo | 1 macchina | 3 macchine | 5 macchine |
|---|---|---|---|
| Basso (11 $/h) | 21.340 $ | 64.020 $ | 106.700 $ |
| **Medio (23 $/h)** | **44.620 $** | **133.860 $** | **223.100 $** |
| Alto (35 $/h) | 67.900 $ | 203.700 $ | 339.500 $ |

Tetto fisico con 8.760 ore (24 h su 24): medio 195.436 / 586.307 / 977.178 $. Non è un caso realistico a S = 3: di
notte nessuno aspetta, quindi w = 0 e il cliente perde (sez. 3.3). Al prezzo medio diventa realistico solo con
S ≥ 13,60 (test lunghi di notte) o S ≥ 21,13 (regressioni), tab. 4.1.

Lato cliente, prezzo medio, 1 macchina, 2.000 ore: spende 77.680 $ (AWS + noi) e guadagna 47.677 $ netti (STIMATO,
`uscita_valore.txt`). Per una startup con 312 M$ (Olix, DICHIARATO) o 720 M$ (Fractile, RIPORTATO) raccolti
(`docs/rtl-fpga/aziende-ai/ANALISI.md` §4.3 e §4.6) è una spesa piccola: il freno non è il budget, è dimostrare S.

### 4.3 Ora o minuto, e come si vende

- **Al minuto, con il modello a consumo del Marketplace** (unità nostra, per esempio "minuti di f2.48xlarge con
  Fenvix", inviata dal nostro programma al servizio di misura di AWS) e **offerta privata** (3%). Il prodotto a ore
  arrotonda all'ora intera (RIPORTATO, `COME-VENDERE.md` sez. 3.3).
- **Pilot a prezzo fisso** (regola di `CLAUDE.md`): un'offerta privata a contratto, pagata in anticipo, per esempio un
  mese con un tetto di ore. Serve a misurare S e w sui test del cliente. La cifra del pilot non la propongo qui: è parte
  della decisione sul prezzo di Mirko.
- Conflitto già scritto in `COME-VENDERE.md` sez. 6-bis: la prova gratis del Marketplace esiste solo per il prodotto a
  ore, non per quello a consumo. Soluzione già proposta lì: prova nel nostro conto su un design pubblico.

### 4.4 Olix e Fractile non sono uguali

- **Fractile** usa cocotb per tutti i banchi, più Verilator e Icarus (DICHIARATO, annuncio): è il caso di questo
  documento (alternativa = Verilator gratis). Serve cocotb sul motore (lavoro I7 di `ANALISI.md`).
- **Olix** usa SystemVerilog/UVM e cocotb, più prototipi su FPGA (DICHIARATO, annuncio): i banchi UVM oggi non girano
  sul motore, e i suoi domini di clock a GHz sono quello che il motore non fa ancora (un solo clock, `ANALISI.md`
  §4.6). Se la sua alternativa è un simulatore commerciale, il valore per ora sale del costo della licenza (sez. 2.2),
  ma prima va risolto il limite dei clock.

## 5. Il numero che cambia tutto: S (velocità contro il miglior Verilator multithread)

- **Oggi:** la stima di fase 2 per lr10 dà 18,0-32,8 kHz, cioè **S = 1,94-3,54** (STIMATO e non approvata,
  `docs/rtl-fpga/fase2/NUMERI.md` §2: VCPL 13.402 e 7.129 a 250 MHz con 2 µs di scambio; conto nei due programmi).
  Attenzione, scritto in `NUMERI.md` righe 7-12: questa stima usa il VCPL vecchio del 64 core (4.193); oggi è 2.927
  (MISURATO dalla fase 2, 17/12) e la stima di lr10 si rifarà quando Mirko deciderà il sesto giro. Riscalando in
  proporzione il limite basso (13.402 × 2.927 / 4.193 = 9.356) si ha 25,4 kHz, **S circa 2,74** (STIMATO, proporzione
  mia, non passata dal processo di `NUMERI.md`). Inoltre, al carico di lr10 il compilatore di oggi non produce ancora un
  programma (registri oltre 2.048, `NUMERI.md` §2): il salvataggio dei registri è il primo lavoro in lista.
  Il risultato è **vicino al traguardo di 3** del piano: in alto già sopra, in basso fra due terzi e nove decimi.
- **Cosa cambia con S** (caso w = 0,25, sez. 3.3): S = 1,9 → prezzo massimo 13,94 $/h (il medio di 23 non regge, il
  basso sì); S = 3 → 46,84; S = 5 → 106,66; S = 10 → 256,22. Il prezzo medio (metà del netto) a S = 10 sarebbe circa
  128 $/h, oltre 5 volte quello di oggi.
- **Soglie da guardare, al prezzo medio:** S ≥ 2,20 perché convenga a w = 0,25; S ≥ 13,60 perché convenga anche a
  chi non aspetta; S ≥ 21,13 per le regressioni contro Verilator a 1 thread su tutti i core (tab. 4.1). A prezzo 0 le
  ultime due sarebbero 5,55 e 8,62.
- **Come arrivarci (piano già scritto, tutto gratis):** in `NUMERI.md` §3 l'ordine è salvataggio dei registri, corse
  del 64 core al carico di lr10, FPGA lenta del 64 core; poi il clock a 375 MHz in fase 3 (a 375 MHz, con la FPGA lenta
  corretta, la stessa stima dà 40,2-47,6 kHz, cioè **S = 4,34-5,13**, STIMATO, `valore.py`; il clock a 375 MHz costa
  5 sintesi, 54,38 €, e chiede il sì di Mirko). Quando arriva un S misurato si cambia una riga di
  `dati/ingressi.csv` e si rilancia `valore.py`.
- **Secondo numero per importanza: w** (sez. 3.2). Fra w = 0,1 e w = 0,5 il prezzo massimo a S = 3 va da 14 a 101 $/h.
  Si misura solo nel pilot.

## 6. Rischi, ognuno con la soluzione

| Rischio | Quanto pesa (STIMATO) | Soluzione |
|---|---|---|
| S misurato sotto 2,2 | alto: il medio non regge | vendere al basso (11 $/h, regge fino a S 1,8) solo per i test lunghi in debug; nel frattempo le voci della catena di fase 2 e 3 (`NUMERI.md` §3) |
| w più basso di 0,25 | medio | il prezzo è una quota del netto misurato nel pilot: scende da solo, il cliente non perde |
| Stipendi più bassi (Payscale) | medio: prezzi 3-10 $/h | puntare alle startup con stipendi alti (Olix, Fractile) e ai chip dove il test lungo blocca più persone |
| Concorrenti gratis (Verilator, GEM su GPU) | alto, fissano il tetto | il prezzo resta una quota del risparmio contro il miglior strumento gratuito, mai sopra |
| Il Marketplace rifiuta la misura a consumo | non verificato (regole complete da leggere prima della fase 6, `COME-VENDERE.md` sez. 7) | piano B: prodotto a ore con offerta privata e prezzo per ora intera, cioè 23 $/h arrotondato all'ora |

## 7. Come rifare i conti

```
cd studi/prezzi/calcoli
python3 -I prezzi_f2.py ../dati          # prezzi di f2.48xlarge nelle 8 regioni
awk -f prezzi_f2.awk ../dati/aws-f2-48xlarge-*.csv   # secondo modo
python3 -I valore.py ../dati/ingressi.csv           # valore, tre prezzi, incasso
awk -F, -f per_test.awk ../dati/ingressi.csv        # secondo modo, conto per test
```

Ogni numero d'ingresso è in `dati/ingressi.csv` con etichetta e fonte. I file `aws-*.csv` sono righe del listino
ufficiale AWS filtrate (versione in `dati/aws-listino-versione.txt`).

## 8. gstack e revisore esterno

- **gstack `plan-ceo-review`** (1.112.1.0, commit `d1f628eba`, HOLD SCOPE, avvio 15:56:47 UTC):
  `gstack/01-plan-ceo-review.md`. 0 CRITICO, 1 ALTO, 3 MEDIO, 4 BASSO. Corretti: R1 (soglie 5,55 e 8,62 valide solo a
  prezzo 0: aggiunte le soglie al prezzo medio, 13,60 e 21,13), R2 (etichette: i risultati che dipendono da ingressi
  stimati sono STIMATO), R3 (secondo modo esteso a tutti i numeri delle sez. 3-5), R4 (S di oggi su VCPL superati:
  scritto e riscalato), R6 ("proposta di Claude, decide Mirko"), R7 (posto senior/staff scritto). **Difeso** R5
  ("0 riservate" resta MISURATO: lo stesso conteggio trova 880 righe riservate per la c7i, `dati/conteggio-reserved.txt`;
  lo 0 nel file c7i del repo è il taglio fatto per tenerlo piccolo). R8 (repo pubblico): il push sul ramo
  `claude/agenti` è autorizzato da `CLAUDE.md` (15/12) e chiesto da Mirko; lo segnalo a Mirko nel messaggio.
- **gstack `review`** (full, `--all-specialists`, avvio 15:56:45 UTC): `gstack/02-review-conti.md`. 2 CRITICAL, 2
  INFORMATIONAL, 1 consiglio. Corretti: soglia 8,6 usata come soglia di vendita (come R1); S, w e ore scritti nel
  codice (ora tutti in `dati/ingressi.csv`; provato: con le ore a 1.000 i due programmi danno lo stesso 51.410 $ per il
  medio con S = 5); secondo modo che copriva meno di quanto scritto (esteso); "traguardo" scambiato con la stima;
  codice morto in `prezzi_f2.py` tolto. Gli specialisti della skill sono stati applicati da una sola istanza (lo
  strumento per lanciarli separati non c'era in quella istanza): scritto nel rapporto.
- **Revisore esterno:** (giri sotto)
