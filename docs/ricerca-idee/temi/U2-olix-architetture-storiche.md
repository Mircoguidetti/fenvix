# U2 - Architetture rimaste per motivi storici (giro "OLIX da zero", 14/12/2026)

Ricercatore: Claude (sotto-agente). Partito da zero: non ho letto memo, registro né altre schede.
Metodo: WebSearch per trovare, `prendi.py` per scaricare, lettura completa a blocchi.
Nota onesta sulla lettura: nelle pagine piene di menu (U2015, U2022, U2024, U2027, U2028, U2031, U2033) ho letto
tutte le righe di testo; le righe di menu brevi le ho scorse a parte (per U2028 e U2031 le ho stampate e lette).

**ID letti per intero (25):** U2001, U2002, U2004, U2005, U2006, U2007, U2009, U2010, U2011, U2013, U2014, U2015,
U2017, U2018, U2019, U2020, U2022, U2024, U2025, U2027 (i numeri dentro la pagina sono spariti nel testo scaricato),
U2028, U2031, U2032, U2033, U2034.

**Pagine bloccate (9):** U2003 (cdata, 403), U2008 (SEC 8-K SPS, 403), U2012 (Confido su nosh.com, 403), U2016 (mmh.com,
403), U2021 (Cato, pagina vuota), U2023 (GAO-20-182 PDF, 403), U2026 (supplychain247, 403), U2029 (manufacturing.net, 403),
U2030 (inddist.com, 403). Per ognuna ho cercato lo stesso fatto altrove (indicato nel testo).

**Calcoli:** `docs/ricerca-idee/calcoli/U2_drawback.py/.awk/.out`, `U2_deduzioni.py/.awk/.out`,
`U2_edi_freight.py/.awk/.out`.

---

## Il filo comune trovato (in breve)

Tre processi enormi sono costruiti attorno a un limite di decenni fa: **il tempo di un esperto umano costava più
della pratica piccola**. Quindi esistono **soglie**: sotto una certa cifra la pratica non si fa.
- Rimborso dazi (drawback): i broker "rifiutano pratiche sotto 100.000 $" e prendono il 10-20% [fonte: U2019,
  dichiarazione di una startup]; i fornitori tradizionali "trascurano" i clienti sotto 500.000 $/anno [fonte: U2033, venditore].
- Deduzioni dei retailer: mediana di "cancellazione automatica senza indagine" sotto 25 $, fino a 100-250 $ in
  cosmetica [fonte: U2011, indagine CRF 2012 su 493 aziende]; Bissell cancellava deduzioni fino a 500 $ [fonte: U2014, venditore].
- Audit fatture di trasporto: "non conviene contestare differenze sotto 50 $" [fonte: U2017].
- EDI: si paga ancora "a kilo-carattere", un prezzo nato dalle bollette telefoniche pre-Internet [fonte: U2007, U2001].

Con agenti AI il costo marginale di una pratica crolla, la soglia scende, e una fetta di soldi oggi abbandonata
diventa recuperabile: questa è la "nuova economia" [deduzione]. Il modello "% del recuperato" esiste già in
tutti e tre i casi (quindi il modo di farsi pagare è validato) [fonte: U2013, U2017, U2033].

---

## Idea A - Recupero dazi doganali USA (duty drawback) per importatori-esportatori medi

**Cosa vendiamo e a chi:** un software (con un partner doganale che firma e invia) che incrocia anni di importazioni
ed esportazioni di un'azienda USA, calcola il rimborso dei dazi e prepara la pratica; lo vendiamo a importatori che
riesportano, con recupero annuo 50.000-500.000 $, oggi trascurati dai broker; pagato a percentuale del rimborso.

### Avvocato del diavolo (prima)
- I numeri "soldi non chiesti" sono quasi tutti di venditori: 3-4 mld $/anno (specialisti 2020) [fonte: U2024],
  ">10 mld $" (Caspian) [fonte: U2018], "10 mld $ = 80% del rimborsabile" (Pax) [fonte: U2019]. Il dato ufficiale
  che ho trovato è solo "~1 mld $ restituito nel FY2018" [fonte: U2024]. Il rapporto GAO non l'ho potuto leggere (U2023 bloccata).
- Le regole cambiano ogni pochi mesi: i dazi IEEPA sono stati annullati e rimborsati (130,94 mld $ restituiti al
  24/11/2026) [fonte: U2028]; i dazi Section 232 hanno drawback limitato [fonte: U2031, U2033]; la sovrattassa
  Section 122 vale solo per merci entrate dal 24/2 al 23/7/2026 [fonte: U2033]. La base rimborsabile può sparire.
- Serve un soggetto abilitato: firma solo l'azienda stessa o un broker con procura [fonte: U2025]; l'invio passa da
  ABI/ACE con codice filer [fonte: U2033]. Un fondatore solo non è broker [deduzione].
- CBP controlla di più le pratiche automatiche [fonte: U2022]; GAO 2019: 35.000 pratiche per 2 mld $ non controllate
  [fonte: U2024]. Una pratica sbagliata fa danni al cliente [deduzione; le sanzioni non le ho verificate].
- "Le aziende piccole possono non avere abbastanza volume" [fonte: U2022]. Il mercato è solo chi importa E esporta.

### Difensore (poi)
- La soglia è documentata da più fonti indipendenti tra loro: Pax (broker sotto 100k$ no) [U2019], GingerControl
  (sotto 500k$ trascurati) [U2033], AIM/Caspian (">90% degli aventi diritto non chiede") [U2022]. Sono venditori,
  ma tre aziende diverse dicono la stessa cosa.
- Il mio calcolo con il rapporto ufficiale 2018 rifatto sulla base dazi di oggi senza IEEPA dà **7,6-10,2 mld $/anno
  non chiesti**, cioè lo stesso ordine dei 10 mld $ dei venditori (vedi (3)).
- Il problema è "dati sparsi + abbinamento": Caspian lo dice [U2022]; il sistema CAPE di CBP ha respinto 6,99 milioni
  di righe IEEPA per errori di formato e dati [fonte: U2028]: prova che il lavoro sui dati è il collo di bottiglia vero.
- Il partner che firma esiste come modello: GingerControl lavora con "un partner di filing che invia ogni pratica in ACE"
  [fonte: U2033]. Quindi un software-house senza licenza può stare sul mercato [deduzione da un caso].

### Le 5 caratteristiche OLIX
1. **Grande collo di bottiglia: sì (con numeri di venditori).** Ore di specialisti doganali; broker che rifiutano
   pratiche piccole e prendono 10-30% [U2019, U2033]; solo ~1 mld $ chiesto contro 3-4 mld $ non chiesti già nel 2018-2020 [U2024].
2. **Architettura alternativa: in parte.** Abbinamento algoritmico di tutte le combinazioni legali import/export
   (la sostituzione a 8 cifre HTS crea molte combinazioni [U2033]) + lettura AI dei documenti, al posto delle ore del
   consulente. Resta però un broker/partner per l'invio.
3. **Vantaggio strutturale: sì.** Toglie la dipendenza dallo specialista scarso, che è il motivo della soglia.
4. **Mercato grande: sì.** Dazi USA FY2025 195 mld $ [fonte: U2032]; concorrenti con soldi: Caspian 5,4 M$ seed [U2018,
   U2022], Pax (YC, ~200k$ di contratti nel 2024) [U2019], GingerControl [U2033], più broker storici (Charter, Comstock,
   Livingston, Alliance) e grandi (C.H. Robinson, Flexport) [U2020, U2022, U2024].
5. **Nuova economia: sì.** Pratiche da 50-500k$/anno, oggi non fatte, diventano convenienti [deduzione dalle soglie].

### Regola severa (non è una configurazione)
Non c'è nessuna impostazione di Linux/Kubernetes o dell'ERP che produca una pratica di drawback: servono dati di anni
da sistemi diversi (dichiarazioni doganali, esportazioni AES, polizze, SKU) collegati tra loro [fonte: U2020, U2022].
ACE riceve la pratica ma non la calcola [deduzione da U2033: "il fornitore estrae, abbina, calcola"]. Esistono moduli
doganali in suite grandi (Oracle, MIC-CUST) [fonte: U2022] ma vengono citati come concorrenti, non come configurazione
già pagata dal cliente medio. Rischio: che i grandi broker aggiungano lo stesso software (Flexport lo fa già) [U2022].

### (1) Chi lo vende già
Caspian (ex Flexport, 5,4 M$, broker licenziato, clienti Pakt, UltiMaker, Sunday Golf con "rimborsi a 6 cifre")
[U2018, U2022]; Pax (YC S24, "3-5% delle vendite indietro per brand e-commerce sotto 50 M$", numero del venditore)
[U2019]; GingerControl (partner di filing, prezzo a preventivo) [U2033]; Trava (solo nominato) [U2033]; C.H. Robinson,
UPS, Flexport, Charter, Comstock & Theakston, Livingston, Alliance Drawback [U2020, U2022, U2024]. Prezzi: contingency
15-30% [U2033], 10-20% [U2019].
### (2) I clienti se lo fanno in casa?
Raramente: si può, ma "è raro che il fai-da-te recuperi uguale" (venditore) [U2033]; la gestione privilegi di pagamento
anticipato e il dialogo con CBP sono pesanti [U2033]. Le grandi aziende usano broker storici [U2022].
### (3) Chi paga e quanto
Firma il CFO/direttore finanza o supply chain dell'importatore [deduzione]. Calcolo (`U2_drawback.py` + `.awk`):
contato = dazi rimborsabili non chiesti all'anno, e commissioni possibili. Metodo 1 (stime venditori x fee 15-30%):
pool 0,45-3,0 mld $/anno. Metodo 2 (rapporto ufficiale 2018: 1 mld $ chiesto su 41,3 mld $ di dazi; 3-4 mld $ non
chiesti) applicato a 105 mld $ (FY2025 senza IEEPA): ~8,9 mld $ non chiesti, pool 1,3-2,7 mld $. Secondo modo (awk,
moltiplicatore 3-4x sul chiesto atteso): 7,6-10,2 mld $ non chiesti. Per un fondatore: con recupero medio 150k$ e
fee 20%, 33 clienti = 1 M$ di ricavi. **Attenzione:** assume che la quota rimborsabile resti come nel 2018 (non
verificato) e la parte 232 è limitata.
### (4) Difendibile contro "lo rifaccio con Claude e open source"?
In parte. Il motore di abbinamento si copia. Non si copiano: l'accordo con un broker che firma e risponde a CBP, lo
storico di pratiche accettate/respinte, la fiducia del CFO su soldi pubblici, i privilegi di pagamento anticipato
[deduzione da U2033]. Un'azienda media non ha il tempo di diventare filer ABI per un rimborso da 100k$ [deduzione].

**Prova che decide:** su dati di 2 anni di un importatore vero (dichiarazioni ACE + esportazioni), misurare
(a) rimborso trovato dal nostro abbinamento vs abbinamento "primo che capita" (Excel); (b) tempo/costo per pratica;
(c) quota accettata da CBP. Il motore si scrive e si prova **gratis su Linux 4 CPU/16 GB** con dati sintetici costruiti
dalle regole 19 CFR 190; la prova vera richiede un cliente pilota e un broker partner (non contattati: serve un "sì").
**Esito: candidato forte** (soglia storica documentata, pagamento a % già normale, concorrenti piccoli e recenti),
con due rischi da chiudere: stabilità dei dazi rimborsabili e partner di filing.

---

## Idea B - Recupero deduzioni ingiuste dei retailer per fornitori di beni di consumo

**Cosa vendiamo e a chi:** agenti che leggono i portali dei retailer/distributori, classificano ogni deduzione, la
confrontano con prove interne (bolle, POD, promozioni) e la contestano, anche sotto le soglie oggi cancellate; a
fornitori di beni di consumo; pagato a % del recuperato.

### Avvocato del diavolo
- L'unica indagine indipendente (CRF 2012, 493 aziende) dà numeri piccoli: deduzioni 2% delle vendite, 3-5% di esse
  ingiuste, 70% delle ingiuste già recuperate [fonte: U2011]. Su 100 M$ di vendite restano **24 k$/anno** non recuperati;
  a fee 25% sono **6 k$/anno per cliente** (calcolo `U2_deduzioni.*`). Troppo poco.
- I numeri dei venditori non tornano tra loro: SPS dice 20-30% contestate e 40% vinte [U2014]; 8VC dice ~10% ingiuste
  [U2013]; insieme vorrebbe dire che si recupera già tutto (calcolo, scenario "Venditori").
- Mercato affollato e finanziato: Glimpse 52 M$ raccolti, 200+ brand [fonte: U2010]; SPS Commerce ha comprato
  SupplyPike e Carbon6 e vede il "revenue recovery" sotto le attese per il modello a percentuale e i cambi di Amazon
  [fonte: U2009]; Confido, Revya [U2010].
### Difensore
- CRF misura le deduzioni ingiuste **trovate**; quelle sotto la soglia di cancellazione automatica non vengono guardate
  (65% non cancella, ma 17-19% sì o dipende) [fonte: U2011]. Il dato vero è ignoto, e l'agente lo può misurare.
- Settori con deduzioni alte: cosmetica e elettronica 10% delle vendite [fonte: U2011]: lì il perso sale a ~120 k$/100M$.
- 15% dei rispondenti CRF ha oltre 30% di deduzioni ingiuste [U2011]: scenario 180 k$/100M$, fee 45 k$.
- SPS stima il mercato "revenue recovery" in 750 M$ (numero del venditore) e la domanda è "forte" [fonte: U2009].
### Le 5 caratteristiche OLIX
1. Collo di bottiglia: **sì** (ore di analisti, un portale per retailer, finestre di contestazione brevi [U2013, U2014]).
2. Architettura alternativa: **in parte** (agenti al posto di analisti/BPO; ma è lo stesso processo).
3. Vantaggio strutturale: **in parte** (toglie la soglia; non toglie la dipendenza dai portali dei retailer).
4. Mercato grande: **sì** (SPS 54.600 clienti, ricavi 751,5 M$ 2025 [U2009]; Glimpse, Confido, Revya [U2010]).
5. Nuova economia: **in parte** (le deduzioni piccole diventano contestabili, ma l'indagine indipendente dice che valgono poco).
### Regola severa
L'ERP registra la deduzione ma non va a prendere le prove nei portali né contesta: oggi lo fanno analisti interni o
BPO [fonte: U2013, U2014]. Non è una configurazione. Però è "un altro strato" sopra lo stesso processo [deduzione].
### (1)-(4)
(1) Glimpse (a16z, 8VC, YC; canone basso + commissione) [U2010, U2013]; SPS Revenue Recovery (take rate) [U2009];
Confido (20 M$, pagina bloccata U2012, non verificato), Revya [U2010]; HighRadius (citata in U2011).
(2) Sì, con analisti interni e BPO "deduction busters" [U2013]. (3) Firma il controller/AR; valore 6-45 k$ di fee per
cliente da 100 M$ secondo lo scenario (calcolo). (4) Debole: Glimpse ha già integrazioni con KeHe, UNFI, retailer e
dati di esito [U2013]; un nuovo arrivato riparte da zero.
**Prova che decide:** su 12 mesi di deduzioni di un fornitore, quanta parte sotto soglia è ingiusta e recuperabile.
Gratis su Linux solo con dati sintetici; serve un cliente. **Esito: candidato debole** (mercato vero ma affollato e
l'unico dato indipendente dice che il perso è piccolo; resta aperto se la parte sotto soglia è grande).

---

## Idea C - Uscire dalle reti VAN EDI pagate a kilo-carattere

**Cosa vendiamo e a chi:** migrazione automatica (mappe EDI generate con AI) da VAN a connessione diretta/AS2, a aziende
che scambiano ordini e fatture EDI; pagato a % del risparmio sulla bolletta VAN.
- **Prove del costo storico:** il kilo-carattere nasce dalle tariffe telefoniche pre-Internet [U2007]; 0,05-0,50 $/KC,
  0,30-3 $ a transazione, 2-5 k$/anno per partner (numeri del venditore Orderful) [U2002].
- **Avvocato del diavolo:** per un'azienda piccola la bolletta è ~130 $/mese [U2007]: risparmio 1.560 $/anno, fee 390 $
  (calcolo). Per le grandi il caso Orderful (317 k$ -> 24-60 k$) è un numero del venditore [U2002]. Il mercato è già
  attaccato da chi ha raccolto molto: Orderful 35 M$ Serie C, 85 M$ totali, AI che genera le mappe dalle specifiche
  [U2004]; Stedi 142 M$ (sanità) [U2006]; SPS 751,5 M$ di ricavi, 54.600 clienti [U2009].
- **Regola severa: non passa.** Passare a AS2/FTP è "cambiare l'implementazione di comunicazione", con software
  una-tantum [fonte: U2001]: è una configurazione del software EDI che il cliente ha già. Il valore vero (mappe AI)
  è già il prodotto di Orderful (Mosaic) [U2004].
- OLIX: 1 sì (costo vecchio) [U2002]; 2 no; 3 in parte; 4 sì [U2009]; 5 no (il risparmio per i piccoli è minimo).
- (2) in casa: sì, con AS2 diretto (esempio Piggly Wiggly 70% in meno, citato solo nei risultati di ricerca, non letto).
- **Esito: scartato** per noi: per i piccoli il risparmio è troppo piccolo per una percentuale, per i grandi è una
  partita di rete già occupata da aziende con 85-142 M$ raccolti [U2004, U2006].

---

## Idea D - Audit delle fatture di trasporto con agenti, anche sotto soglia

**Cosa vendiamo e a chi:** controllo di ogni fattura di trasporto contro tariffe e prove di spedizione, con contestazione
automatica anche delle piccole differenze; a shipper e spedizionieri; a % del recuperato.
- **Prove:** "3-10% delle fatture ha errori" [U2017]; auditor storici prendono 40-50% del recuperato [U2017]; soglia
  "sotto 50 $ non contestare" [U2017]. Loop: 95 M$ Serie C, agenti che aprono le contestazioni, clienti Olipop, Dot
  Foods, Kendra Scott [fonte: U2015].
- **Avvocato del diavolo:** GoFreight usa "3-10% delle fatture con errori" come se fosse "3-10% della spesa" [U2017]:
  il mio secondo calcolo (3.333 fatture, errore medio 200 $, ipotesi mie non verificate) dà 20-67 k$ su 5 M$ di spesa,
  non 150-500 k$ (calcolo `U2_edi_freight.*`). Il mercato è vecchio (pagamento+audit è un servizio standard) e "l'audit
  software può essere già incluso nel TMS" [fonte: U2017]: la regola severa passa solo in parte.
- OLIX: 1 in parte; 2 in parte; 3 no; 4 sì (Loop [U2015]); 5 in parte (contestare sotto 50 $).
- **Esito: candidato debole** (soldi veri e % già normale, ma è uno strato sopra il TMS e Loop è molto avanti).

---

## Classifica finale
1. **A - Drawback per importatori medi: candidato forte.**
2. B - Deduzioni retailer: candidato debole (da riaprire solo se un dato mostra che la parte sotto soglia è grande).
3. D - Audit trasporti con agenti: candidato debole.
4. C - Uscita dalle VAN EDI: scartato (configurazione esistente + risparmio piccolo per i piccoli).

Visto e non approfondito: clearinghouse sanitari (Stedi, 142 M$, nato dopo il blocco di Change Healthcare che
processava ~40% delle pratiche USA [fonte: U2005]): servono connessioni con migliaia di assicuratori e HIPAA, non adatto
a un fondatore solo [deduzione].

## Cosa non ho potuto verificare
- Il valore ufficiale dei drawback pagati dopo il 2018 e la quota non chiesta: solo stime di specialisti e venditori
  (U2023 GAO bloccata). Il calcolo assume la quota 2018 (non verificato).
- Quanto dei dazi 2026 sia davvero rimborsabile (232 limitato, 122 a finestra, 301 sì): letto solo da consulenti
  [U2031, U2033], non dai testi CBP (U2029/U2030 bloccate).
- Se un'azienda che non è broker può inviare pratiche in ACE senza partner (codice filer ABI): non verificato; firma
  ammessa per l'azienda stessa o broker con procura [U2025].
- Sanzioni per pratiche di drawback sbagliate: non verificato.
- Commissioni reali di Caspian, Pax, Glimpse: non pubbliche.
- Quota vera di deduzioni ingiuste sotto la soglia di cancellazione: nessun dato indipendente recente (CRF è del 2012).
- Confido (20 M$): pagina bloccata (U2012), solo da risultati di ricerca.
- Errore medio in $ per fattura di trasporto e fattura media: ipotesi mie nel secondo calcolo di D.
- Se un cliente paga davvero a percentuale per A: non verificabile senza contatti (non fatti).
