# Revisione esterna della scheda U2 (giro "OLIX da zero", 14/12/2026)

Revisore: istanza di Claude esterna alla scheda. Ruolo: trovare errori, non confermare.
Niente modifiche alla scheda, niente commit. Non sono un avvocato: i testi di legge e le decisioni CBP citati sotto
li ho letti scaricati per intero; un parere legale non c'è (niente esperti pagati).

## In breve

- **Controlli fatti: 48** frasi/numeri della scheda contro la riga della fonte + 6 calcoli rilanciati + 9 controlli
  sulla scheda J3 contro i testi ufficiali di oggi.
- Rilievi: **4 critici, 3 alti, 6 medi, 5 bassi**.
- **U2 contro J3: ha ragione J3** sul punto che decide. Il modello di U2 ("noi calcoliamo e prepariamo, un broker
  partner firma, prendiamo una percentuale") è contrario al testo della legge e a decisioni CBP **specifiche sul
  drawback** (1998 e 2010), non solo alla H350722. Il partner che firma **non** supera l'ostacolo.
- Una precisazione su J3: la H350722 non parla di drawback (parla di dichiarazioni d'importazione, OCR,
  classificazione, modulo 5106). Le prove sul drawback sono HQ 114199 (che J3 cita) e HQ H097816 del 2010 (che J3
  non cita e che rafforza J3).
- Verdetti: **A da "candidato forte" a "scartato nella forma scritta"** (restano due varianti non chiuse da prove,
  vedi sotto); B debole (più debole di come scritto); C scartato (confermato, motivo da sistemare); D debole
  (confermato).
- **Verdetto finale: NON PULITO.**

## Cosa ho fatto

1. Letto per intero la scheda U2 (218 righe), le istruzioni del giro, i 3 calcoli `.py/.awk/.out`.
2. Controllato ogni numero che regge un verdetto con `grep -n` sulla fonte e lettura del contesto.
3. Rilanciato i calcoli: `python3 -I calcoli/U2_*.py` e `awk -f calcoli/U2_*.awk`: uscite **identiche** ai `.out`
   salvati (diff vuoto, 6 su 6).
4. Letto per intero J3 (`origin/claude/agenti:docs/ricerca-idee/temi/J3-rimborsi-dazi.md`), la riga J3 del registro
   (riga 83) e le fonti legali di J3: J3036 (H350722, intera), J3037 (HQ 114199, intera), J3038 (19 CFR 111.2,
   edizione 2014). Controllato a campione J3022, J3026, J3029, J3049.
5. Scaricato con `prendi.py` le fonti primarie di oggi:
   - R4001 eCFR 19 CFR 111.1 (definizioni, testo attuale) - letta per intero.
   - R4002 eCFR 111.2 - letta (a)(1)-(a)(2)(i).
   - R4003 eCFR 111.3 - letta per intero.
   - R4004 eCFR 111.36 - letta per intero.
   - R4005 STR (Sandler Travis), sintesi di H350722 - letta per intero.
   - R4006 ABA "customs business confusion" - **bloccata (403)**.
   - R4007 Mondaq/Diaz Trade Law su H350722 - letta la parte sull'articolo (il resto è indice del sito).
   - R4008 **CBP HQ H097816 (3/8/2010), drawback e società non licenziata** - letta per intero. Il file è un .doc:
     va letto con `strings -n 3 docs/ricerca-idee/fonti/R4008-cbp-H097816.txt` (i numeri di riga non servono).
   - R4009 GingerControl, articolo su H350722 - letta per intero.
   - R4010 CBP HQ H326926 (19/12/2023) su customsmobile - letta per intero.
   - R4011 eCFR 111.11 - letta per intero.
   - R4012 GAO-20-182 - **bloccata (403)**, come U2023.

---

## Controlli (scheda U2 riga -> fonte riga -> esito)

| # | U2 riga | Cosa dice | Fonte, riga | Esito |
|---|---|---|---|---|
| 1 | 25 | broker rifiutano < 100k$, 10-20% | U2019:5 | OK (venditore, 2024) |
| 2 | 26 | trascurati < 500k$/anno | U2033:63, 150 | OK (venditore) |
| 3 | 27 | soglia mediana < 25$, cosmetica 100-250$ | U2011:335-337 | OK |
| 4 | 28 | Bissell fino a 500$ | U2014:41 | OK (venditore) |
| 5 | 29 | "non conviene contestare sotto 50$" | U2017:179 | IMPRECISO: è un esempio di soglia ("investigate any variance exceeding $50 or 5%") |
| 6 | 30 | kilo-carattere da tariffe telefoniche | U2007:130-132 | OK |
| 7 | 34 | modello "% del recuperato" validato anche per il drawback | U2033:60; R4004:17; R4008 | **ERRATO per noi** (R2) |
| 8 | 46 | specialisti 3-4 mld$/anno non chiesti | U2024:156 | OK (stima di specialisti) |
| 9 | 46 | Caspian > 10 mld$ | U2018:44 | OK (venditore) |
| 10 | 47 | Pax 10 mld$ = 80% | U2019:5 | OK (venditore) |
| 11 | 47 | "dato ufficiale ~1 mld$ FY2018" | U2024:156 "It's estimated" | **ERRATO**: è una stima senza fonte, ed è "restituito", non "chiesto" (R7) |
| 12 | 49 | 130,94 mld$ IEEPA al 24/11/2026 | U2028:104 | OK |
| 13 | 50 | Section 122 solo 24/2-23/7/2026 | U2033:60, 205 | OK |
| 14 | 51 | firma l'azienda o un broker con procura | U2025:35 (19 CFR 190.6) | OK per la firma; **manca che la preparazione è riservata** (R4001:26) (R1) |
| 15 | 53 | CBP controlla di più le pratiche automatiche | U2022:88 | OK |
| 16 | 53-54 | GAO: 35.000 pratiche, 2 mld$ non controllate | U2024:165 | OK |
| 17 | 55 | piccoli senza volume | U2022:88 | OK |
| 18 | 59 | Caspian ">90% non chiede" | U2022:43, 48 | OK (venditore) |
| 19 | 63-64 | CAPE: 6,99 milioni di righe respinte per errori di dati = prova del collo di bottiglia | U2028:140-143 | **FORZATO**: sono dichiarazioni IEEPA, non drawback; gli importatori danno la colpa anche al software CAPE (R10) |
| 20 | 65-66 | GingerControl = software house senza licenza + partner che firma | U2033:57, 60, 63, 133-135, 415; R4009:236 | **ERRATO** (R4) |
| 21 | 72 | sostituzione a 8 cifre HTS | U2033:141 | OK |
| 22 | 76 | dazi FY2025 195 mld$ | U2032:81 | OK |
| 23 | 76 | Caspian seed 5,4 M$ | U2018:22 | OK |
| 24 | 76 | "Pax ~200k$ di contratti nel 2024" | nessuna fonte U2 (grep su tutte le U20*) | **SENZA FONTE** (R9) |
| 25 | 88 | Caspian "broker licenziato" | U2022:81 dice "authorized to file claims directly" | vero (J3029:26 "own U.S. customs broker license"), fonte U2 imprecisa |
| 26 | 88 | clienti Pakt, UltiMaker, Sunday Golf, rimborsi a 6 cifre | U2018:65-72 | OK (investitore) |
| 27 | 89 | Pax "3-5% delle vendite" | U2019:5 | OK (venditore) |
| 28 | 92 | contingency 15-30% | U2033:77 | OK (ma GingerControl l'ha tolta per sé, U2033:60) |
| 29 | 94 | fai-da-te raro | U2033 (FAQ) | OK (venditore) |
| 30 | 99 | dazi FY2018 41,3 mld$ | U2034:87 | OK |
| 31 | 100 | base 105 = 195 - 90 IEEPA | U2032:97 | OK, ma dentro ci sono >= 29,5 mld$ di Section 232 (U2032:120) (R8) |
| 32 | 126 | CRF: 2%, 3-5%, 70% | U2011:435, 459, 483 | OK |
| 33 | 130 | Glimpse 52 M$, 200+ brand | U2010:83, 91 | OK |
| 34 | 131 | SPS: revenue recovery sotto le attese (take rate, Amazon) | U2009:330 | OK |
| 35 | 134-135 | "il dato vero (sotto soglia) è ignoto" | U2011:354-365 | **OMISSIONE**: la stessa indagine misura la quota cancellata in automatico (R11) |
| 36 | 135 | 65% non cancella, 17-19% sì/dipende | U2011:312-320 | OK |
| 37 | 137 | 15% oltre 30% ingiuste | U2011:462 | OK |
| 38 | 138 | SPS: mercato 750 M$ | U2009:306 | OK (venditore) |
| 39 | 143 | SPS 54.600 clienti, 751,5 M$ | U2009:238, 242 | OK |
| 40 | 164 | 0,05-0,50 $/KC; 0,30-3 $; 2-5 k$/partner | U2002:143, 153, 165 | OK (venditore) |
| 41 | 166 | ~130 $/mese | U2007:137 | OK |
| 42 | 167 | Orderful 317 k$ -> 24-60 k$ | U2002:294 | OK (venditore) |
| 43 | 168 | Orderful 35 M$ Serie C; **85 M$ totali** | U2004:135 | 35 OK; **85 M$ senza fonte** (R13) |
| 44 | 169 | Stedi 142 M$ | U2006:31 | OK |
| 45 | 171 | AS2 = software una-tantum | U2001:330 | OK |
| 46 | 184 | 3-10% fatture, 40-50%, < 50$ | U2017:83, 155, 179 | OK (vedi #5) |
| 47 | 185 | Loop 95 M$; Olipop, Dot Foods, Kendra Scott | U2015:133, 158 | OK |
| 48 | 190 | audit forse già nel TMS | U2017:189 | OK |

Calcoli rilanciati (6/6 identici ai `.out`): `U2_drawback.py/.awk`, `U2_deduzioni.py/.awk`, `U2_edi_freight.py/.awk`.

Controlli su J3 contro i testi di oggi:

| # | J3 riga | Cosa dice | Fonte, riga | Esito |
|---|---|---|---|---|
| J1 | 59-62 | preparare = customs business anche se firma un altro, compreso il drawback | R4001:26 (eCFR attuale) | OK |
| J2 | 63-65 | HQ 114199: consulente drawback non può preparare né assistere; multa 10.000$ a pratica | J3037:53-75 | OK, ed è **specifica sul drawback** |
| J3 | 66-69 | H350722: OCR e codici oltre 6 cifre = customs business; "a tool does not constitute a person" | J3036:273-277, 426-428, 514 | OK |
| J4 | 70-73 | 111.36(b): niente compensi legati alle pratiche per il non licenziato | R4004:17; J3036:484-500 | OK |
| J5 | 74-76 | 111.3(a): customs business solo nel territorio USA | R4003:10; R4010:71; J3036:505 | OK |
| J6 | 77-78 | licenza: cittadinanza USA, almeno un dirigente broker | R4011:14, 50 | OK (J3 usava l'edizione 2014, J3038; il testo di oggi conferma) |
| J7 | 86-88 | eccezione: protest con procura | J3037:75 | OK |
| J8 | 98 | Caspian con licenza propria; broker validano | J3029:26, 31 | OK |
| J9 | registro:83 | "riservato ai broker (111.1, H350722 su uno strumento AI)" | J3036 | **IMPRECISO**: H350722 riguarda le dichiarazioni d'importazione, non il drawback; il principio vale, ma la prova sul drawback è HQ 114199 e H097816 |

---

## U2 contro J3

### Cosa dice esattamente la decisione H350722 (J3036, 16/01/2026)

- È un "internal advice" chiesto il 23/07/2025 dal Centro CBP di Detroit su una **società estera senza licenza** con
  una piattaforma online per importatori (J3036:24-40).
- Quattro servizi, quattro risposte (J3036:510-517, "HOLDING"):
  1. mettere in contatto importatore e broker, se solo trasmette dati: **non** è customs business;
  2. uno strumento OCR che decide quali dati vanno nella dichiarazione: **è** customs business, anche se l'importatore
     lo usa senza broker e anche se lo strumento è sviluppato da un terzo non licenziato (J3036:273-285);
  3. codici HTS oltre la 6ª cifra per merce che sarà importata: **è** customs business; un disclaimer non basta
     (J3036:311-400);
  4. compilare e inviare il modulo 5106 per altri: **è** customs business.
- Principio generale (J3036:420-428): se uno strumento automatico fa customs business, "an individual broker or other
  licensed person must have a role in specifying what information ... is automatically generated by the tool's
  decision matrix"; "A tool does not constitute a 'person'".
- In più (J3036:490-506): una tariffa pagata dall'importatore legata alla pratica del broker "may violate 19 C.F.R.
  § 111.36(b)"; e lavorare da fuori USA urta 111.3(a).
- **Non parla di drawback.** Il registro (riga 83) la usa come prova principale: il principio si applica, ma la prova
  diretta sul drawback è un'altra (sotto).

### Le prove specifiche sul drawback

1. **Legge di oggi** (R4001:26, 19 CFR 111.1): customs business comprende "the refund, rebate, or drawback" e "the
   preparation ... of documents ... intended to be filed with CBP ... **whether or not signed or filed by the
   preparer**". L'unica esclusione utile, "corporate compliance activity", vale solo tra società collegate oltre il
   50% (R4001:22). Non ci riguarda.
2. **HQ 114199, 1998** (J3037:53-75): un ex funzionario vuole fare il consulente drawback. CBP: può insegnare; non può
   preparare né aiutare a preparare pratiche; "The fact that the client will sign and file them is immaterial"; non
   può consigliare "brokers or other clients on actual drawback contracts or claims"; multa fino a 10.000$ a pratica.
3. **HQ H097816, 2010** (R4008, nuova, non in J3): un broker licenziato (Koot & Associates) vuole lavorare con una
   società di "data mining" non licenziata che gli porta clienti drawback. CBP la permette **solo perché** la società
   "neither evaluates the data, nor prepares the drawback claims. It merely transmits the data", mentre il broker
   analizza, abbina e prepara con il suo software. E aggiunge: la società "may not benefit directly from the customs
   services rendered", citando HQ 113715 (1997): un non licenziato che porta clienti drawback non può avere un
   beneficio economico dal lavoro di drawback del broker.
4. **HQ H326926, 2023** (R4010:55, 69, 73): un broker vuole far preparare i dati a una società estera non licenziata e
   poi **controllarli e correggerli** lui. CBP: resta customs business illegale. Il controllo del broker non sana.

### Il modello "software + broker partner che firma" (GingerControl in U2) supera l'ostacolo?

**No.** Confronto punto per punto con la riga 40-42 di U2 ("incrocia ... calcola il rimborso e prepara la pratica ...
con un partner che firma e invia ... pagato a percentuale del rimborso"):

| Pezzo del modello U2 | Cosa dicono le fonti | Esito |
|---|---|---|
| noi abbiniamo import/export e calcoliamo | è "evaluate the data" e "prepare": H097816 lo permette solo al broker (R4008) | vietato |
| il partner firma e invia | "immaterial" (J3037), il controllo del broker non sana (R4010) | non basta |
| percentuale del rimborso | 111.36(b) (R4004:17); H097816 + HQ 113715 sul drawback (R4008); H350722 (J3036:498) | vietato |
| fondatore fuori USA | 111.3(a) (R4003:10) | vietato (vedi R3) |

E la fonte di U2 su GingerControl dice il contrario di quello che U2 ne deduce (R4):
- GingerControl ha un broker con licenza che firma i contenuti ("Reviewed by Michael Weick LCB / CCS", U2033:57) e
  sede in Texas (U2033:415);
- scrive di sé: "GingerControl builds software; it is not a customs broker, is not the importer of record, does not
  file entries" (R4009:236);
- nel 2026 **ha tolto** le frasi sulla contingency ("no-cost and contingency-pricing claims are removed ... pricing is
  quoted for scope", U2033:60);
- consiglia ai clienti un fornitore con "direct ABI filing authority (not a handoff to a third-party broker)"
  (U2033:63, 133-135).

### Chi ha ragione e su cosa

- **J3 ha ragione** sul punto che decide: la forma "prepariamo noi, firma il broker, a percentuale" è contraria alla
  legge e a decisioni CBP su casi uguali (drawback 1998 e 2010, preparazione con controllo del broker 2023).
- **J3 è impreciso** solo nella citazione del registro (H350722 non è sul drawback) e nell'uso dell'edizione 2014 del
  CFR per 111.2/111.11 (il testo di oggi conferma, R4002:27, R4011:14, 50). Correggere la riga 83 del registro
  aggiungendo HQ 114199 e HQ H097816.
- **U2 ha ragione** che il mercato c'è e che la soglia storica è esistita. Anche J3 lo dice (J3 righe 188-189). Ma il
  segmento "piccoli" è già conteso: i clienti citati da U2 stesso per Caspian hanno rimborsi "a 6 cifre"
  (U2018:65-72), cioè proprio la fascia 50-500k$ della scheda.
- **U2 non ha torto per colpa sua** nel non leggere J3 (le istruzioni lo vietavano), ma il verdetto "candidato forte"
  non regge: la riga 51-52 ("un fondatore solo non è broker") vedeva il problema e la riga 66 lo chiude con una
  "deduzione da un caso" che il caso stesso smentisce.

### Cosa resta aperto (non chiuso da prove; non lo chiamo "morto")

1. **Software venduto all'importatore che fa da sé** (19 CFR 111.2(a)(2)(i), R4002:27: chi lavora per conto proprio
   non ha bisogno di licenza). Nessuna decisione CBP trovata su un software di drawback usato così. Contro: in H350722
   lo strumento OCR dato agli importatori "irrespective of whether" usino un broker è customs business dello
   sviluppatore (J3036:273-285). Regge solo se le decisioni le prende il personale dell'importatore. La percentuale qui
   non cade sotto 111.36(b) alla lettera (nessun broker), ma è **non verificato**; e c'è sempre 111.3(a).
2. **Software venduto ai broker a canone fisso**, con il broker che fissa le regole del motore (J3036:426). È la
   strada di Descartes/CrimsonLogic/Pax (J3 righe 162-164). Va contro il modello di prezzo del progetto. Se uno
   sviluppatore estero ricada in 111.3(a): **non verificato** (H068278, citata in J3036:254-267, condanna un
   contraente estero che costruiva la "decision matrix").
3. **Protest con procura** (eccezione 19 CFR 174.3, J3037:75): già indicato da J3, non è drawback.

Tutte e tre si chiariscono solo con una richiesta di ruling a CBP (gratis, ma è scrivere a terzi: serve il "sì" di
Mirko).

---

## Rilievi

| # | Severità | File e riga | Rilievo | Correzione proposta |
|---|---|---|---|---|
| R1 | **critico** | U2:40-42, 51-52, 106-107, 114, 211-212 | La scheda tratta il broker come problema di **firma/invio** e lo chiama "rischio da chiudere". La legge riserva la **preparazione** (abbinare, calcolare, decidere i dati) al broker, anche se firma un altro: R4001:26; HQ 114199 (J3037:69-75); H097816 (R4008); H326926 (R4010:69-73). | Riscrivere: "preparare drawback per altri senza licenza è vietato (fonti); il partner che firma non basta". Togliere "rischio" da riga 114. |
| R2 | **critico** | U2:34, 42, 92, 98-102 | Prezzo "a % del recuperato": per un non licenziato è vietato quando legato alle pratiche: 111.36(b) (R4004:17), HQ 113715 citata in H097816 (R4008), H350722 (J3036:484-500). | Dire che il modello di prezzo del progetto non è applicabile al drawback nella forma di U2. |
| R3 | **alto** | U2:38-114 (manca) | Nessuna parola su 19 CFR 111.3(a): customs business solo dentro il territorio doganale USA (R4003:10; R4010:71; J3036:505). Il fondatore è fuori USA secondo J3 riga 75-76 (non l'ho verificato io). | Aggiungere il vincolo e le fonti. |
| R4 | **critico** | U2:65-66, 106 | GingerControl letto al contrario: ha un broker con licenza (U2033:57), è in Texas (U2033:415), dice di non essere broker né filer (R4009:236), ha tolto la contingency (U2033:60), consiglia il filer diretto (U2033:63). Non prova che "una software-house senza licenza può stare sul mercato" a percentuale. | Togliere la deduzione; riportare i quattro fatti. |
| R5 | **alto** | U2:69-78 | Criteri OLIX gonfiati. 3 "sì" è sbagliato: la dipendenza dal broker licenziato resta obbligatoria per legge ("A tool does not constitute a 'person'", J3036:428). 2: stesso processo, stesso approccio AI dei concorrenti (Caspian, Pax, Trava, Flexport). 5: la fascia piccola è già servita (U2018:65-72; J3 righe 116-119). Resta 1 "sì" (mercato, criterio 4) e 1 "in parte" (1). | Criteri: 1 in parte, 2 no, 3 no, 4 sì, 5 in parte. Non è "stile OLIX". |
| R6 | **alto** | U2:61-62, 98-101; `calcoli/U2_drawback.awk` | Il "secondo modo" non è indipendente: awk fa base x (1/41,3) x m con m = 3-4, cioè la stessa formula di Python (base x 3,5/41,3) riscritta; la media awk (7,627+10,169)/2 = 8,898 coincide con Python 8,898 (rifatto con awk). E il "Metodo 2 ufficiale" usa il 3-4 mld$ degli **specialisti** (U2024:156): dire che "conferma i 10 mld$ dei venditori" (riga 61-62) è circolare. | Secondo modo vero: dati Treasury sui rimborsi (come J3, J3044) o numero di pratiche/importatori-esportatori da fonte pubblica. Etichettare il Metodo 2 come "stima di specialisti scalata". |
| R7 | medio | U2:47, 70, 99 | "Dato ufficiale ~1 mld$ chiesto": la fonte dice "It's estimated ... was returned" (U2024:156), senza citare l'origine. Non è ufficiale e "restituito" non è "chiesto". | Correggere in "stima di stampa, restituito". |
| R8 | medio | U2:99-101; `U2_drawback.py:33` | La base 105 mld$ contiene almeno 29,5 mld$ di Section 232 (oltre un quarto dell'aumento di 118, U2032:120), con drawback quasi chiuso (U2033:205). Togliendoli: 75,5 x 3,5/41,3 = 6,4 mld$ (calcolato con awk). Base FY2025 vecchia: J3 ha FY2026 dal Tesoro. | Togliere la 232 dalla base, usare i dati FY2026. |
| R9 | medio | U2:76 | "Pax ~200k$ di contratti nel 2024": in nessuna fonte U2 (grep su tutte le U20*). | Togliere o trovare la fonte. |
| R10 | medio | U2:63-64 | Le 6,99 milioni di "righe" CAPE sono dichiarazioni IEEPA respinte; gli importatori danno la colpa anche al software CAPE ("formatting mismatches", "confuse the software", U2028:140-143). Non prova il collo di bottiglia del drawback. | Togliere come prova o riformulare. |
| R11 | medio | U2:134-135, 155-156 (Idea B) | La stessa indagine CRF misura quanta parte dei $ di deduzioni viene cancellata in automatico: la fetta più grande (71%) è "Less than 1%" (U2011:354-365; abbinamento etichetta-valore letto da un grafico convertito in testo: probabile, non certo). Su 2 M$ di deduzioni sono meno di 20 k$. Il "dato ignoto" in parte è noto ed è piccolo. Anche qui il secondo modo (awk) è la stessa formula q_ded x q_ing x (1-q_rec). | Aggiungere il dato; B resta debole, più vicino a scartato. |
| R12 | medio | U2:101-102 | "33 clienti = 1 M$" è una divisione; manca quanti importatori-esportatori USA stanno nella fascia 50-500k$ (nessun dato) e la fee del 20% per noi è vietata (R2). | Dichiarare "non verificato" il numero di clienti possibili. |
| R13 | basso | U2:168, 176 | "Orderful 85 M$ totali": in U2004 c'è solo la Serie C da 35 M$ (U2004:135). | Togliere o trovare la fonte. |
| R14 | basso | U2:160-192 | C e D non hanno tutte le parti chieste (istruzioni righe 41-48): manca "Prova che decide" per C e D, (2) e (4) per D, il difensore per C e D. | Completare. |
| R15 | basso | U2:188 | Per D si usa un'ipotesi (200$ di errore per fattura) quando la fonte dà un caso: 47.000$ su 340 spedizioni, circa 138$ (U2017:82). | Usare il dato della fonte (è comunque un caso venditore). |
| R16 | basso | U2:29, 184 | "Non conviene contestare sotto 50$" è un esempio di soglia consigliata (U2017:179), non una regola del mercato. | Riformulare. |
| R17 | basso | U2:88 | "Caspian broker licenziato" con fonti U2018/U2022 che dicono solo "authorized to file claims directly" (U2022:81). Vero (J3029:26), ma la fonte giusta non è tra le U2. | Citare correttamente. |
| R18 | basso | registro:83 (J3) | Il registro cita H350722 come prova sul drawback; la prova diretta è HQ 114199 e HQ H097816. | Aggiungere le due decisioni (non tocca il verdetto di J3). |

---

## Verdetto per idea

- **A - Drawback per importatori medi: da "candidato forte" a "scartato nella forma scritta".** Prove: R4001:26,
  J3037:69-75, R4008 (H097816), R4010:69-73, R4004:17, R4003:10. Il mercato regge (U2 e J3 d'accordo). Non chiuse da
  prove: le varianti 1 e 2 della sezione sopra, che richiedono un ruling CBP (serve il "sì" di Mirko) e la variante 2
  va contro il modello di prezzo. Anche se passassero, l'idea non è "stile OLIX" (R5). Decisione finale a Mirko.
- **B - Deduzioni retailer: debole, confermato e più debole** (R11): la parte cancellata in automatico, misurata dalla
  stessa indagine, sembra piccola.
- **C - Uscita dalle VAN EDI: scartato, confermato.** Il risparmio per i piccoli è minimo (U2007:137) e il campo è
  occupato (Orderful 35 M$, U2004:135; Stedi 142 M$, U2006:31; SPS, U2009:238). Togliere gli "85 M$" senza fonte
  (R13). Nota: l'awk stesso mostra che un'azienda media può spendere 48-480 k$/anno in VAN (`U2_edi_freight_awk.out`):
  il motivo "risparmio piccolo" vale solo per i piccoli.
- **D - Audit fatture di trasporto: debole, confermato** (strato sopra il TMS, U2017:189; Loop 95 M$, U2015:133).
  Mancano parti richieste (R14).

## Verdetto finale: **NON PULITO**

Quattro rilievi critici, tutti sull'idea A, che è l'unico "candidato forte" della scheda. La classifica finale (U2
righe 196-200) va rifatta: nessun candidato forte.
