# Risposta dell'autore alla revisione esterna di U2 (giro "OLIX da zero", 14/12/2026)

Autore: Claude (sotto-agente, autore della scheda U2). Revisione: `revisione-U2-giro1.md`.
Scheda corretta: `temi/U2-olix-architetture-storiche.md` (versione 2). Niente commit.
Regola seguita: per ogni rilievo **prima ho difeso**, cercando prove che fosse sbagliato o superabile (eCFR, decisioni
CBP, guide e pagine di fornitori, studi legali); ho dato ragione solo con la prova in mano (file e riga). Non sono un
avvocato e un parere legale non c'è (niente esperti pagati).

## In breve

- **Accettati 17 rilievi su 18 (R1-R17)**, tutti con la prova; **R18 è fuori dalla mia scheda** (riga 83 del registro,
  ramo `claude/agenti`): confermo il fatto con la prova, la correzione la deve fare la sessione principale.
- **Nessun rilievo respinto.** Ma la difesa ha trovato fatti nuovi che **cambiano la conclusione su A**: la forma
  scritta cade, però **restano aperte tre varianti** (V1, V2, V3) che nessuna fonte chiude, e per una (V2) c'è una
  prassi pubblica a favore (CargoWise, 9,95 $ per pratica di drawback pagati dai broker).
- Numeri: drawback rifatto con un secondo modo **davvero indipendente** (riesportazioni Census + drawback chiesto
  ufficiale OIG/CBP) e sempre in due casi (con e senza Section 232): **2,3-7,3 mld $/anno non chiesti senza 232; 3,2-10,2
  con 232**. Il "~1 mld $ ufficiale" della versione 1 è sostituito dal dato ufficiale vero: **1,25 mld $ chiesti nel
  2018** (U4022:139).
- C e D completati con le parti mancanti. Classifica: nessun candidato forte. Decisione finale a Mirko.

## Le tre domande della consegna (difesa cercata prima di dare ragione)

**(a) Un importatore può presentare da sé il drawback con un software che usa per conto proprio? Chi decide i dati?**
- **Sì, l'importatore può.** "An importer or exporter transacting customs business solely on his own account ... is not
  required to be licensed" (R4002:27). Gli importatori sono ammessi ad ABI (U4013:21, 19 CFR 143.1(a)(2)). Un broker
  concorrente lo scrive: "Can I file duty drawback myself? Yes, through ACE if you are an ABI-certified filer"
  (U4004:252-253) e, nel percorso fai-da-te, "You license drawback software ... and run the matching yourself"
  (U4004:219). CBP stessa (citata in H068278): la preparazione è "the province of importers or licensed brokers"
  (U4017:77).
- **Chi decide i dati:** nel fai-da-te, il personale dell'importatore ("You interpret the statute and proclamations
  and choose the provision yourself", U4004). Questo è il punto che regge la variante V1.
- **Il contro, trovato cercando:** se il **software** decide i dati, il customs business è dello sviluppatore, anche se
  l'importatore lo usa da solo: H068278 (U4017:88, il fornitore del software "prepares the entry from the data supplied
  by the importer") e H350722 (J3036:271-273, strumento OCR "irrespective of whether" si usi un broker; J3036:425-430,
  "A tool does not constitute a 'person'"). A favore: nel 1999 CBP ha ammesso che un service bureau "may provide ABI
  software to clients" (U4017:82, HQ 114654). **Nessuna decisione trovata sul caso esatto** (software di drawback
  venduto a un importatore che decide da sé). Resta aperto.

**(b) Esistono fornitori di software di drawback senza licenza di broker, pagati a percentuale o a canone? Cosa dicono
di sé?**
- **A canone o a pratica: sì, diversi.** CargoWise (WiseTech, Australia): fa "the necessary calculations" e invia in ACE
  (U4008:190); listino "Import, Inwards Duty Deferral/FTZ, Drawback Procedures ... Per Formal Procedure $9.95"
  (U4016:217-224), girato per difetto all'importatore come "CargoWise Automation Fee" (U4009:185, 208). MIC
  Datenverarbeitung GmbH (Austria): software di drawback USA con "automated reconciliation" (U4027:111, 176). Descartes
  vende il drawback ai broker (U4010:698-703). DutyCalc, usato dal "90%" dei fornitori di drawback (J3022:111, detto dalla
  CEO di Pax). Licenze enterprise 25.000-150.000+ $/anno "depending on transaction volume" (U4026:107).
- **A percentuale senza licenza: nessuno trovato.** Chi prende la % ha la licenza in casa: Caspian (J3029:26), Alliance
  (U4004), "Zollback" (U4012, pagina pubblicitaria). GingerControl dice "builds software; it is not a customs broker"
  (R4009:236) e ha tolto la contingency (U2033:61).

**(c) Un broker può pagare un fornitore di software in base al volume senza violare 111.36?**
- **Prassi pubblica: sì, lo fanno.** CargoWise fa pagare i broker a pratica, drawback compreso (U4016:217-224), e lo
  dichiara come modello: "Charging per transaction directly links cost to value" (U4009:183).
- **Decisioni CBP:** le commissioni legate a pratiche pagate a non licenziati sono vietate, gli importi fissi "not tied
  to any particular transaction" ammessi (U4003:66-74, HQ H276784; U4001:74-80, HQ H290002; U4002:87-93, HQ H302355).
  **Ma tutte riguardano agenti commerciali che portano clienti**, non licenze di software. H350722 avverte solo su una
  tariffa dell'importatore "tied to the entry filed by the broker" in una piattaforma che collega importatori e broker
  (J3036:497). **Nessuna decisione trovata su una tariffa a pratica per un software.** Conclusione: la tariffa a pratica
  è praticata e non contestata pubblicamente (non verificato davanti a CBP); la **percentuale del rimborso** è più vicina
  alle commissioni vietate.

## Rilievo per rilievo

| # | Esito | Difesa cercata | Prova (file:riga) | Correzione nella scheda |
|---|---|---|---|---|
| R1 critico | **Accettato** | Cercato se "preparare" con firma altrui sia ammesso (eCFR, H097816, H068278, H326926, studi legali STR e Sourcemap): nessuna fonte a favore | R4001:26 ("whether or not signed or filed by the preparer"); J3037:69-75; R4008 ("neither evaluates the data, nor prepares"); R4010:69-73; U4017:88 | Nuova sezione "Il vincolo di legge"; tolto "rischio da chiudere" |
| R2 critico | **Accettato per la forma scritta** | Cercato un fornitore senza licenza a %: nessuno (U4012, U4026, U2033, J3). Trovato che a canone/pratica esiste (CargoWise U4016:217-224) | R4004:17; U4003:66-74; U4001:74-80; R4008 (HQ 113715) | La % è vietata nella forma scritta; varianti a canone/pratica fissa aperte (V1, V2) |
| R3 alto | **Accettato** | Cercato se 111.3(a) valga anche per chi vende solo software: fornitori esteri vendono software di drawback negli USA (WiseTech, MIC U4027:176), quindi **non vale se il software non fa customs business**; vale se decide i dati (J3036:505; U4017) | R4003:10; R4010:71; J3036:501-508 | Aggiunto il vincolo; la residenza del fondatore è segnata "non verificata da me" |
| R4 critico | **Accettato** | Riletto U2033 e R4009: la fonte dice il contrario della mia deduzione | U2033:57 (broker che rivede), U2033:61 (contingency tolta), U2033:63 (filer diretto), U2033:415 (Texas); R4009:236 | Tolta la deduzione, riportati i fatti |
| R5 alto | **Accettato** (1 in parte, 2 no, 3 no, 4 sì, 5 in parte) | Cercato se l'abbinamento algoritmico fosse un'architettura nuova: lo fanno già Pax, Alliance ("global optimization"), Caspian | J3036:425-430; J3022:118-125; U4004 (riga "We use global optimization"); U2018:65-72 | Criteri riscritti; "non è stile OLIX" nella forma scritta |
| R6 alto | **Accettato** | Rilanciato l'awk: era la stessa formula. Cercati dati ufficiali nuovi: trovati OIG (drawback chiesto 2011-2018) e Census (riesportazioni 2025) | U4022:126-142; U4023:2315, 376 | Metodo 1 rinominato "stima di specialisti scalata"; Metodo 2 nuovo e indipendente (riesportazioni x aliquota - chiesto); awk rifà il Metodo 2 |
| R7 medio | **Accettato** | Cercato il dato ufficiale 2018: trovato (OIG, dati CBP) e diverso dalla stampa | U2024:156 ("It's estimated ... returned"); U4022:139 (1.250.507.327 $ nel 2018) | Sostituito con il dato ufficiale |
| R8 medio | **Accettato** | Verificato che il drawback 232 è quasi chiuso | U2032:120; U2033:205 | Due casi sempre, con e senza 232 (base 105 e 75,5) |
| R9 medio | **Accettato** | grep su tutte le fonti U2 e J3: "200k$ di contratti" non c'è | (nessuna riga) | Tolto; messo "Pax 4,5 M$ raccolti" [J3020:70] |
| R10 medio | **Accettato** | Riletto U2028: le righe sono IEEPA, e gli importatori incolpano anche CAPE | U2028:140-143 | Tenuto solo come indizio, non come prova |
| R11 medio | **Accettato** | Riletto il grafico CRF | U2011:354-365 (71% "Less than 1%"; lettura probabile) | Aggiunto il tetto 20-60 k$ su 100 M$ (fee 5-15 k$), in `U2_deduzioni.*`; B "vicino a scartato" |
| R12 medio | **Accettato** | Cercato il numero di importatori nella fascia 50-500 k$: non trovato | (nessuna fonte) | "Non verificato"; tolto "33 clienti = 1 M$" come tesi |
| R13 basso | **Accettato** | grep su U2004: solo 35 M$ | U2004:135 | Tolto "85 M$" |
| R14 basso | **Accettato** | Riletta istruzioni righe 36-48 | istruzioni-giro-olix-da-zero.md:41-48 | C e D completi: difensore, 5 criteri, (1)-(4), prova che decide, esito |
| R15 basso | **Accettato** | Riletta U2017 | U2017:82 (47.000 $ su 340 = 138 $) | Calcolo awk con 138 $: 14-46 k$/anno su 5 M$ |
| R16 basso | **Accettato** | Riletta U2017 | U2017:179 ("e.g., investigate any variance exceeding $50 or 5%") | Riformulato come esempio di soglia consigliata |
| R17 basso | **Accettato** | Trovata la fonte giusta | J3029:26 ("own U.S. customs broker license") | Citazione corretta |
| R18 basso | **Fatto confermato, fuori scheda** | Riletta H350722: parla di dichiarazioni d'importazione, OCR, classificazione, modulo 5106 | J3036:511-517; prova diretta sul drawback: J3037:69-75 (HQ 114199), R4008 (HQ H097816) | Da correggere dalla sessione principale nel registro (riga 83) |

## Calcolo del drawback rifatto (R6, R7, R8)

Riga obbligatoria: vendiamo software che abbina importazioni ed esportazioni e calcola il drawback, a
importatori-esportatori USA o ai loro broker. Si conta solo il drawback non chiesto all'anno; niente IEEPA.

| Metodo | Dati | Con 232 | Senza 232 |
|---|---|---|---|
| 1 - stima di specialisti scalata | 3-4 mld $ su 41,3 (U2024:156, U2034:87); base FY2025 (U2032:81, 97, 120) | 7,6-10,2 mld $ | 5,5-7,3 mld $ |
| 2 - indipendente (Census + OIG) | riesportazioni 420,8 mld $ (U4023:2315), importazioni 3.414,5 (U4023:376), chiesto 3,03% (U4022:139), k = 0,5-1 (IPOTESI) | 3,2-9,6 mld $ | 2,3-6,9 mld $ |

Programma: `calcoli/U2_drawback.py` (.out); il Metodo 2 rifatto in awk `calcoli/U2_drawback.awk` (_awk.out), stessi
risultati (es. senza 232, k=1: 6,93 mld $ in Python, 6.926 M$ in awk). Controllo: tutti i rimborsi doganali FY2025 = 7,49
mld $ (J3044), tetto del drawback pagato. Limiti scritti nel programma: il Metodo 2 copre solo la merce riesportata; FY
e anno solare sfasati di 3 mesi; k non verificato.

## Cosa resta aperto e quale prova lo decide (decisione a Mirko)

- **V1** software all'importatore che decide da sé (canone o prezzo fisso; % non verificata): prova = ruling CBP.
- **V2** software ai broker a canone o a prezzo fisso per pratica (prassi CargoWise): prova = ruling CBP + colloqui con
  broker.
- **V3** analisi del potenziale a prezzo fisso, senza preparare (H097816 la ammette per il "data mining"): prova = ruling
  CBP + un estratto ACE vero.
- **V4** protest con procura (da J3): prova = ruling CBP.

Una richiesta di ruling è gratis e la fanno anche società di software senza licenza (H068278 nasce da un "service
bureau", U4017:58), ma è scrivere a terzi: **serve il "sì" esplicito di Mirko**. Non l'ho fatta.

## Fonti nuove (U4001-U4027)

Lette per intero: U4001, U4002, U4003, U4004, U4008, U4013, U4015, U4017, U4019, U4027. Lette nelle parti pertinenti:
U4007, U4009, U4010, U4012, U4014, U4016, U4022, U4023, U4026. Bloccate: U4005, U4006, U4011, U4018, U4020, U4021,
U4024, U4025.
