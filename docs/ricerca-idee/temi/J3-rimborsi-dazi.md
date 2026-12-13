# J3 - Rimborsi dei dazi USA (candidato H2): avvocato del diavolo, poi difensore (13/12/2026 sera)

Ricercatore J3. Regole: `istruzioni-giro4.md` + `istruzioni-ricercatori.md`. Scheda di partenza: `temi/H2-carenze-persone.md`
(scheda 1 e riga 10 della tabella), riletta tutta, con le sue fonti H2044, H2036, H2037, H2043 rilette per intero e
H2011 riletta nella parte sui rimborsi (righe 975-1060; non per intero).

Etichette: [fonte: ID] = letto sulla pagina scaricata intera; VENDITORE = numero detto da chi vende, non verificabile;
[deduzione] = mio ragionamento; IPOTESI = numero scelto da me per un calcolo.

**Revisione gstack + revisore esterno: NON fatta** da questo ricercatore. Va fatta dalla sessione principale prima di
usare il file (regola CLAUDE.md).

## Pagine lette per intero (43: 39 nuove + 4 rilette)

J3001, J3002, J3003, J3004, J3005, J3006, J3009, J3011, J3013, J3015, J3016, J3018, J3020, J3021, J3022, J3024,
J3025, J3026, J3027, J3028, J3029, J3035, J3036, J3037, J3038, J3039, J3040, J3041, J3042, J3044, J3045, J3047,
J3048, J3049, J3050, J3051, J3052, J3053, J3055 (39 nuove) + H2044, H2036, H2037, H2043 rilette (4) = **43**.

Note oneste: pagine lette "intere" dopo aver tolto righe ripetute identiche (menu) e righe di 1-2 caratteri. J3016
(Livingston) è la sola home page: nessun fatto sul drawback, non la uso. J3052 è il blog di "Zollback" (vedi sotto).

**Bloccate o vuote (17):** J3007 (Leyton, 404), J3008 (Product Hunt TariffClear, 403), J3010 (Bloomberg Law, letto
solo l'inizio: oltre 200 cause dal 20/07), J3012 (ABA, 403), J3014 (Alliance, 404), J3017 (UPS, vuota), J3019 (dev.to,
404), J3023 (Business Wire Caspian, 403: sostituita da J3024, J3025), J3030 (Tarifflo, vuota), J3031 (PYMNTS, letto
solo l'estratto: sostituita da J3049), J3032 (American Banker su Tipalti, paywall), J3033 (Axios su Pax, 403), J3034
(caso Caspian, 429), J3043 (MLex/Law360 sul boom del drawback, solo il sommario), J3046 (Bloomberg, solo l'attacco del
2025), J3054 (Steptoe, 403: sostituita da J3055), J3056 (GingerControl, 410).

Ricerche WebSearch usate: 17 su 40.

---

## Cosa vendiamo e a chi (una riga, come da candidato H2)

Un controllo indipendente, costruito con Claude, che legge i dati doganali di un importatore USA (report ACE, entry
summary), trova i dazi pagati e rimborsabili (residui IEEPA, drawback, errori di classificazione, accordi
preferenziali) e **prepara le richieste che poi deposita il broker con licenza**; pagato a percentuale del recuperato.

## Risposta breve alle due domande chiave

1. **Dopo il sistema automatico di CBP resta lavoro pagato sui rimborsi IEEPA?** **No, per noi.** CAPE chiede solo un
   file CSV con i numeri delle dichiarazioni, caricato dall'importatore stesso o dal suo broker [fonte: J3003]. A metà
   settembre 2026 erano stati accettati 134,7 mld $ su 166, e 122 mld $ già mandati al Tesoro [fonte: J3001]; a
   ottobre il tribunale parla di circa 126 mld $ già rimborsati [fonte: J3055]. Il pezzo che resta (dichiarazioni
   "liquidate in via definitiva", circa il 7%, circa 11 mld $ [fonte: J3006]) si recupera solo con una causa al
   tribunale del commercio o con la class action certificata l'8/10/2026, pensata per gli importatori piccoli che non
   hanno fatto causa [fonte: J3002, J3055]. È lavoro da avvocati, non da software.
2. **Quanto dura il mercato?** IEEPA: praticamente finito per un nuovo arrivato (la coda va alla class action). Section
   122: rimborsi solo se la sentenza regge in appello, ed è sospesa dal 12/05/2026 [fonte: J3011]. **Drawback: è
   permanente** (programma dal 1789, si chiede fino a 5 anni dopo l'importazione [fonte: H2036, J3013]) e i dazi restano
   alti: 289,5 mld $ l'anno al ritmo di aprile-ottobre 2026, 3,46 volte il FY2024 [calcolo: `calcoli/J3_rimborsi.py`,
   dati Treasury J3044].

## Il punto che fa cadere il candidato così com'è: la legge USA vieta proprio questo modello

Ho cercato apposta se un non-broker può preparare le richieste e farsi pagare a percentuale. Le fonti sono il testo
della legge e le decisioni di CBP stessa:

- **Preparare i documenti è già "customs business", anche se li firma e li deposita un altro.** La definizione include
  "the preparation of documents ... intended to be filed with CBP ... **whether or not signed or filed by the
  preparer**", compreso il "refund, rebate, or drawback" [fonte: J3035, 19 CFR 111.1]. Per farlo per altri serve la
  licenza [fonte: J3041, 19 CFR 111.2]; l'eccezione vale solo per chi lavora sul proprio conto.
- **CBP lo ha detto proprio per il drawback**: un consulente senza licenza "cannot prepare, or assist a client in
  preparing, documents and forms intended to be filed", e "may not offer advice ... on issues relating to a particular
  transaction"; multa "up to $10,000 per transaction" [fonte: J3037, HQ 114199 del 1998].
- **E lo ha ripetuto a gennaio 2026 per una piattaforma con AI**: uno strumento che estrae i dati da mettere in una
  dichiarazione (OCR) o propone codici oltre la 6ª cifra per merce importata "is impermissibly conducting customs
  business"; un disclaimer non basta; "a tool does not constitute a 'person' ... the actual decision ... must be made by
  a duly licensed customs broker" [fonte: J3036, HQ H350722 del 16/01/2026].
- **Il broker partner non può darci una percentuale legata alle pratiche**: "a broker must not enter into any agreement
  with an unlicensed person ... in such manner that the fees ... inure to the benefit of the unlicensed person" [fonte:
  J3040, 19 CFR 111.36(b)]; CBP distingue un importo fisso (ammesso) da compensi per pratica o in percentuale (vietati)
  [fonte: J3036, citando HQ H290002 e H276784].
- **Il lavoro doganale si fa dentro il territorio USA** ("must be conducted within the customs territory of the United
  States") [fonte: J3042, 19 CFR 111.3(a)]; CBP lo ha contestato a un'azienda estera [fonte: J3036]. Un fondatore in
  Italia è fuori anche con un broker partner.
- La licenza richiede cittadinanza USA ed esame (75%) [fonte: J3038, 19 CFR 111.11]; una società deve avere almeno un
  dirigente con licenza [fonte: J3038]. È fuori dai nostri vincoli (niente licenze, niente squadra).

[deduzione] Quindi "noi prepariamo, il broker deposita, noi prendiamo una percentuale" viola tre regole insieme
(preparazione = lavoro con licenza; divisione dei compensi; luogo). Non è un rischio "da valutare": sono decisioni
scritte di CBP. Non sono un avvocato: i testi letti sono quelli ufficiali; un parere legale non l'ho (niente esperti
pagati). Cosa ho cercato: definizione di customs business (J3035), decisioni CBP su consulenti e AI (J3036, J3037),
regole su broker e non licenziati (J3040), luogo (J3042), licenza (J3038, J3041), protest (J3039).

**L'unico spiraglio legale trovato:** il *protest* (ricorso dopo la liquidazione). Un non-broker può prepararlo,
firmarlo e depositarlo se ha una procura dell'importatore [fonte: J3037, "This is an exception"; J3039, 19 CFR 174.3].
Limiti: vale solo per un canale (entro 180 giorni dalla liquidazione [fonte: J3002]), non per drawback né correzioni;
non ho verificato se il vincolo del territorio USA (111.3) vale anche qui, né se un soggetto estero ottiene l'accesso
ACE per i protest. Da chiarire con CBP prima di qualsiasi lavoro (vedi "Cosa testare").

---

## (1) Chi lo vende già (pagine lette)

| Chi | Cosa fa davvero | Soldi / clienti | Prezzo |
|---|---|---|---|
| **Caspian** (fondata 2024 da ex Flexport) | AI per drawback; da giugno 2026 **"Trade Audit"**: collegato all'account ACE, rilegge 5+ anni di dichiarazioni, trova errori di classificazione, di valore, preferenze non usate, esclusioni, drawback; **broker con licenza validano e Caspian deposita** PSC, protest, petizioni [fonte: J3029, J3028]. Partner di Cass (pagamenti merci 37 mld $) per audit dei dazi e "full support for PSC, protests, and duty drawback" [fonte: J3027] | Seed 5,4 M$ (Primary) [fonte: J3024, J3025]; "own U.S. customs broker license", oltre 40 M$ di rimborsi depositati in 15 mesi, oltre 200 clienti (VENDITORE) [fonte: J3029]; ha comprato Trade-IQ [fonte: J3029] | non pubblico |
| **Flexport** | Drawback con algoritmi; "Audit Your Customs Broker": agente AI che rilegge tutte le dichiarazioni passate, **gratis per chiunque** [fonte: J3049]; calcolatore rimborsi gratis [fonte: J3049]; tutti e quattro i canali (drawback, PSC, protest, IEEPA) [fonte: H2044] | 13.000 aziende clienti (VENDITORE) [fonte: J3049]; "$1B+" restituiti (VENDITORE) [fonte: H2044] | percentuale del recuperato, studio gratis [fonte: H2044] |
| **Pax** (YC S24) | "AI-native broker" per il drawback; software certificato ABI; usa modelli di Anthropic e OpenAI senza fine-tuning [fonte: J3020, J3022] | 4,5 M$ (apr 2025) [fonte: J3020]; "We rarely work directly with importers" (vende a broker e specialisti) [fonte: J3022] | broker tradizionali "take 10-20% of the refund" [fonte: J3021] |
| **Trava** (YC W25) | Agenti AI che rivedono il 100% delle dichiarazioni e trovano dazi pagati in più; partnership con broker e avvocati [fonte: J3026]. È **lo stesso prodotto del candidato** | non trovato | non pubblico |
| **GingerControl** | AI per classificazione; drawback con un "filing partner" con licenza [fonte: J3013] | non trovato | "quoted for your scope" [fonte: J3013] |
| **Charter Brokerage** | il più grande specialista; piattaforma "Hamilton" con AI [fonte: J3015] | circa 1 mld $ di rimborsi l'anno, 30% del mercato, comprata da Berkshire Hathaway nel 2014 per 500 M$ (detto dalla CEO di Pax) [fonte: J3022]; 4,1 mld $ dal 2018 [fonte: J3015] | percentuale [fonte: J3015] |
| Comstock & Holt, J.M. Rodgers | specialisti storici, persone + AI in costruzione [fonte: H2037, J3015] | 14-15 broker [fonte: H2037, J3015] | non pubblico |
| C.H. Robinson, Descartes, Thomson Reuters ONESOURCE, Oracle, MIC, CrimsonLogic | drawback per broker e grandi aziende; C.H. Robinson usa "Lean AI" [fonte: J3018, J3051, J3053, J3052] | | licenze software 25.000-150.000+ $/anno [fonte: J3053] |
| Studi legali | cause IEEPA: oltre 4.000 [fonte: J3006, J3055] | | contingency (un caso letto) [fonte: J3006] |

Concorrenti nuovi rispetto al giro H2: Caspian, Pax, Trava, GingerControl, Charter, J.M. Rodgers.
"Zollback" (classifiche J3015, J3052: "YC S24", "4,5 M$ di seed"): **non l'ho trovato** fuori dal suo blog e da una
classifica pubblicitaria; i dati coincidono con quelli di Pax. Non lo conto.

**Percentuali pagate (risposta alla domanda):** 10-20% (Pax sui broker tradizionali) [fonte: J3021]; 15-30% (due guide
di settore) [fonte: J3013, J3053]. Sono percentuali di mercato del drawback; per IEEPA non c'è un prezzo per il software
perché CAPE è gratis.

**Perché i grandi non servivano i piccoli (domanda di Mirko):** non per mancanza di soldi ma per costo: "if your
refund amount is under $100K, most traditional providers won't prioritize or accept your claim" [fonte: J3022]. È
proprio lo spazio in cui sono entrati Pax, Caspian, Flexport (servizio anche a chi ha rimborsi piccoli [fonte: H2036])
con l'AI. Quindi "i piccoli importatori" non sono un segmento vuoto: è il segmento conteso.

## (2) I clienti se lo fanno in casa?

- Sì, i grandi: software in casa sopra circa 500.000 $/anno di dazi recuperabili, licenze 25-150 mila $/anno [fonte:
  J3053]; i grandi broker (Livingston, Expeditors, C.H. Robinson) hanno sistemi propri [fonte: J3053].
- CAPE l'importatore lo fa da solo (CSV di numeri di dichiarazione) [fonte: J3003].
- Pax dice che i modelli bastano "prompt engineering" e sono intercambiabili [fonte: J3022] [deduzione: la parte AI
  non è difficile da rifare; il calcolo resta un problema di ottimizzazione deterministica].

## (3) Chi paga, quanto spende, quanto vale (calcolo)

Programma: `calcoli/J3_rimborsi.py` (uscita `J3_rimborsi.out`), rifatto in awk `calcoli/J3_rimborsi.awk` (uscita
`J3_rimborsi_awk.out`): stessi risultati. Dati Treasury in `calcoli/J3-dati/` [fonte: J3044].

- Firma: CFO o responsabile trade compliance [fonte: H2044, H2036].
- Dazi lordi FY2026: 317,8 mld $; rimborsi 144,6 mld $ (45,5%) [fonte: J3044, J3048]. Ritmo apr-ott 2026: 289,5 mld
  $/anno, 3,46 volte il FY2024 [calcolo].
- Drawback all'anno oggi: circa 8,6-8,7 mld $ di rimborsi (due stime: quota 4% dei dazi; Charter = 30% del mercato;
  entrambe partono da numeri della CEO di Pax, quindi **non sono indipendenti**; tolgo il 25% per i dazi Section 232
  non rimborsabili, IPOTESI). Controllo indipendente: prima del 2025 tutti i rimborsi doganali erano in media 4,1 mld $
  l'anno [calcolo, Treasury], coerente con "circa 4 mld $ di drawback" [fonte: J3022].
- Commissioni pagate ai fornitori: 0,9-2,6 mld $/anno (10-30%) [calcolo]. **Il mercato con i soldi c'è.**
- Cliente tipo (IPOTESI: 2 M$ di dazi, 20% esportato): rimborso circa 396 k$/anno, commissione al 20% circa 79 k$/anno.
  Controllo con il dato di Pax "3-5% delle vendite" (VENDITORE): 120-200 k$ di commissione su 20 M$ di vendite.
- IEEPA: circa 31 mld $ non ancora entrati in CAPE a settembre; circa 11-12 mld $ solo via causa o class action
  [calcolo da J3001, J3006].

## (4) Difendibile contro "lo rifaccio con Claude e open source"?

- Cosa non si copia, nel settore: licenza di broker, collegamento ABI, privilegi di pagamento accelerato presso CBP,
  storia di richieste accettate (Caspian: licenza propria [fonte: J3029]; Pax: software certificato ABI [fonte: J3022]).
  **Sono proprio le cose che noi non possiamo avere.**
- La parte che noi sapremmo fare (leggere documenti con un modello, abbinare import ed export) è quella che Pax descrive
  come facile ("relatively straightforward") [fonte: J3022] e che Flexport regala come audit gratuito [fonte: J3049].

## (5) Domande da investitore

- *Perché un'azienda compra noi e non Flexport/Caspian/Pax?* Con i dati letti non trovo una risposta: loro hanno la
  licenza e depositano; noi non possiamo né depositare né preparare per conto di altri [fonte: J3036, J3037]. Il
  controllo "neutrale" (argomento H2) lo fa già Trava [fonte: J3026] e Flexport lo dà gratis [fonte: J3049].
- *Metodo diverso stile Olix?* Le tre varianti che ho provato:
  1. controllo neutrale a percentuale → vietato (preparazione, divisione compensi, luogo) [fonte: J3035-J3042];
  2. software venduto ai broker (come Pax, Descartes) → legale con canone fisso, ma la percentuale legata alle pratiche
     è vietata [fonte: J3040, J3036] e il mercato ha già Descartes, CrimsonLogic, ONESOURCE, Pax [fonte: J3053, J3022];
     **va contro il nostro modello di prezzo**;
  3. protest a percentuale con procura (19 CFR 174.3) → l'unico spiraglio legale trovato, ma copre un solo canale e non
     ho verificato luogo e accesso ACE.

## (6) Cosa va testato (se Mirko decide di non chiudere)

1. **Legalità della variante 3** (protest con procura da un soggetto estero, pagato a percentuale): CBP dà pareri
   gratuiti (ruling). È gratis ma è **scrivere a terzi**: serve il sì di Mirko.
2. **Quanto trova davvero un controllo**: serve un estratto ACE vero (anche anonimo) di un importatore. Senza un
   importatore non si prova; dati pubblici a livello di dichiarazione non esistono [deduzione: i report ACE sono
   privati dell'importatore, J3005].
3. **Se un broker paga un canone fisso** per il nostro motore (variante 2): solo parlando con broker (scrivere a terzi).

## (7) Verdetto: **cade** nella forma del candidato H2 (decisione a Mirko)

Prove, non opinioni:
- **Il lavoro IEEPA sparisce**: CAPE è un CSV che fa l'importatore [fonte: J3003]; 122-126 mld $ già pagati [fonte:
  J3001, J3055]; il resto passa da cause e class action [fonte: J3002, J3055].
- **Il modello "prepariamo noi, deposita il broker, a percentuale" è vietato** dalla legge e da decisioni CBP del 1998 e
  del gennaio 2026 su strumenti AI [fonte: J3035, J3036, J3037, J3040, J3042], con multe fino a 10.000 $ a pratica
  [fonte: J3037].
- **Il prodotto identico esiste già** con licenza propria (Caspian Trade Audit [fonte: J3029]), come agente gratuito
  (Flexport [fonte: J3049]) e come startup YC (Trava [fonte: J3026]).

Il **mercato** invece regge ed è grande (drawback permanente, dazi 3,5 volte il 2024, 0,9-2,6 mld $/anno di
commissioni) [calcolo]. Chi vince lì ha una licenza di broker con sede negli USA: è un vincolo che noi non possiamo
superare senza cambiare le regole del progetto (licenza o socio con licenza, prezzo fisso invece di percentuale). Se
Mirko vuole tenerlo aperto, l'unica strada da verificare è il protest con procura (punto 6.1).

## Cosa non ho potuto verificare

- Round 2026 di Caspian, Pax, Trava (cercati: trovati solo i seed 2025 e l'acquisizione di Trade-IQ).
- Se un programma venduto all'importatore per uso proprio (eccezione 111.2(a)(2)(i)) e pagato a percentuale sia ammesso:
  nessuna decisione CBP trovata che lo dica in un senso o nell'altro; H350722 dice che le decisioni di uno strumento
  devono essere di un broker quando lo strumento fa lavoro per altri [fonte: J3036].
- Se il vincolo del territorio USA vale per il protest con procura.
- Il numero di importatori medi senza drawback: solo numeri di venditori (Pax "80%", Caspian "95%", Flexport "70%"
  non richiesto) [fonte: J3020, J3029, H2044].
- La quota esatta di drawback sui dazi dopo il 2025 (la Tabella 4 del Tesoro non separa i tipi di rimborso [fonte:
  J3044]); l'articolo MLex sul "boom" del drawback è a pagamento (J3043).
- "Zollback": non trovato fuori dalle sue pagine pubblicitarie.
