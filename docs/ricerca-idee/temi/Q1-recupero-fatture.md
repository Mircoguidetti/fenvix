# Q1 - Recupero delle somme pagate in più ai fornitori (giro 12)

Ricercatore: prefisso Q1. Data: 13/12/2026 (notte). Tema: candidato A di `temi/P2-candidati-sfuggiti-3.md`.
Cosa vendiamo e a chi (una riga, regola di CLAUDE.md): **un controllo delle fatture passive (XML dello SdI) che trova
soldi pagati in più ai fornitori, venduto ad aziende medie italiane (50-249 addetti) con una commissione del 20-30%
sul recuperato.** Ogni numero fuori da questa riga non si conta.

Stato: **revisione gstack e revisore esterno NON fatti da me**: li fa la sessione principale, come per P2.

## Cosa ha verificato / cosa NON ha verificato

- **Pagine nuove lette per intero (34 ID, 31 con contenuto utile):** Q1003, Q1004, Q1006, Q1008, Q1009, Q1011, Q1012, Q1014, Q1017, Q1018,
  Q1019, Q1020, Q1022, Q1023, Q1025, Q1027, Q1028, Q1030, Q1031, Q1033, Q1034, Q1035, Q1038, Q1039, Q1043, Q1045,
  Q1046, Q1047, Q1048, Q1049, Q1050, Q1051, Q1052, Q1055.
  (34 ID; Q1008, Q1022 e Q1033 sono quasi vuote o solo menu: contandole a parte restano 31 pagine utili.)
  Per le pagine HTML con menu lunghi ho letto tutto il testo togliendo le righe brevi (voci di menu), come P2 e N3.
- **Riletture per intero di fonti di P2 (11):** P2004, P2005, P2006, P2007, P2008, P2009, P2027, P2040, P2042,
  P2045, P2055.
- **Lette in parte (9):** Q1001 (specifica FatturaPA 1.9: lette le sezioni DatiGenerali, DettaglioLinee,
  DatiRiepilogo, DatiPagamento, TipoDocumento e la tabella dei controlli SdI), Q1002 (specifica 1.10: letto l'elenco
  delle modifiche), Q1010 (rapporto Texas 2012: lette le tabelle di sintesi), Q1016 (Brocardi art. 2033: lette le
  massime su prescrizione e interessi), Q1037 (ISTAT conti economici 2022: letta la tabella per classe di addetti),
  Q1044 (brochure TeamSystem 2026: lette le parti su "Insight" e fatture), Q1053 (rapporto UNGDCEC sull'IA dei
  commercialisti, maggio 2025: lette le prime ~320 righe, sintesi e campione), P2039 (servizi massivi AdE: parti
  descrittive e limiti, saltate le tabelle dei tracciati).
- **Bloccate o vuote (11):** Q1007 (403), Q1015 (pagina scaduta), Q1021 (annuncio di lavoro PRGX Italia, vuota),
  Q1024 (403), Q1029 (ERA Italia, 403), Q1032 (APQC, 403), Q1036 (vuota), Q1040 (sfida del browser), Q1041 (403),
  Q1042 (URL malformato, rifatta come Q1053), Q1054 (404).
- **Scaricate e non lette:** Q1005 (audit unico del Texas, non pertinente), Q1013 (FAQ AdE 2019: cercata solo la
  parola "delega").
- **Ricerche WebSearch usate:** 23 su 40.
- **Calcoli:** `calcoli/Q1_recupero_fatture.py` e `calcoli/Q1_recupero_fatture.awk` (uscite `.py.out` e `.awk.out`:
  stessi numeri).
- **Verificato:** cosa contiene la specifica FatturaPA (obbligatorio/facoltativo, campo per campo); chi può scaricare
  le fatture con delega e per quanto tempo restano nell'area AdE; tre serie di dati pubblici indipendenti dai
  venditori su quanto si recupera davvero (Texas 2010, 2014, 2021, 2023; Missouri 1997-2002); prescrizione
  dell'indebito; trattamento dell'IVA in eccesso; posizione del Garante privacy sui dati nelle fatture.
- **NON verificato (cercato e non trovato, dettagli in fondo):** un tasso di recupero misurato su aziende **italiane**
  private; un venditore italiano di recovery audit a percentuale; chi firma in una media impresa italiana; se i clienti
  pagherebbero (nessun contatto, come da istruzioni).

## Correzioni ai numeri di P2 (da portare nel memo)

1. **Lo "0,05%" del Texas non è un tasso di recupero.** È il "rate of failure" (errori stimati) che AudiTec dichiarava
   nel 2023, contro lo 0,1% che si aspettava [fonte: Q1003]. Il recuperato vero è molto più basso: 205.475 $ su 54
   miliardi di spesa ammessa = **0,00038%**; le richieste valide erano 840.613 $ = **0,00155%** [fonte: Q1003;
   calcolo: `calcoli/Q1_recupero_fatture.py.out`, sezione "Controlli"].
2. **Gli XML non sono "disponibili dal 2019".** Nell'area riservata AdE i file restano "sino al 31 dicembre del
   secondo anno successivo a quello di ricezione" [fonte: Q1014, punto 8.1]. I file più vecchi li ha solo il cliente
   (o il suo conservatore). L'AdE li tiene fino all'ottavo anno, ma solo per i propri controlli [fonte: Q1014, punto
   12.6].
3. **La finestra pratica dell'audit è circa 2 anni, non 5-7**: il calcolo usa 2 anni.

## 1. Concorrenti (avvocato del diavolo, poi difensore)

**Fatti.**
- **PRGX** (Stati Uniti, leader storico): caso di un distributore sanitario, 4,8 M$ recuperati in un anno con sei
  cicli di audit [fonte: Q1025]. Ha pubblicato un annuncio di lavoro per l'Italia, ma la pagina è vuota [Q1021]:
  presenza italiana **non confermata**.
- **apexanalytix**: "lavora con le maggiori aziende europee" e copre il 98% delle lingue del commercio [fonte:
  Q1047]. Caso europeo: 28,6 mld € di spesa, 2 milioni di fatture, circa 2.000 pagamenti in eccesso; "More than half
  of all recoveries were identified through the Statement Review" [fonte: Q1048], cioè dagli **estratti conto dei
  fornitori**, che non stanno nell'XML.
- **Xelix** (Regno Unito, software): le società di recovery audit recuperano "tipicamente" lo 0,1-0,15% della spesa e
  prendono circa il 20%; Xelix offre un audit storico gratuito a chi passa al loro software, "0.25%–0.5%", "no
  commission" [fonte: P2007, numeri del venditore].
- **Qvalia** (Svezia): recovery audit sul libro mastro, pagato solo a provvigione [fonte: Q1049].
- **Liberata** (Regno Unito): "circa lo 0,5% delle fatture è pagato due volte", nessun compenso senza recupero, un
  cliente oltre 400.000 £ [fonte: Q1050, numeri del venditore].
- **Twice2much** (Regno Unito, settore pubblico): pagato sul recuperato [fonte: Q1051].
- **Fintua**: risparmio medio dello 0,5% della spesa fornitori, "68% of businesses have errors" [fonte: Q1052, numeri
  del venditore].
- **Pagero (Thomson Reuters), pagina italiana**: "Invoice Audit", controllo delle fatture **prima** dell'accettazione
  rispetto a "listini, prezzi storici, fornitori specifici, soglie… sconti generali e duplicati" [fonte: Q1023].
  Prezzo non pubblicato.
- **TeamSystem**: scarico programmato delle fatture dal portale AdE e conti suggeriti dall'AI [fonte: Q1038];
  riconciliazione fatture-pagamenti con l'AI [fonte: Q1039]; "Insight" rileva scostamenti e anomalie nei dati
  contabili [fonte: Q1044]. **Nessun recupero dai fornitori** nelle pagine lette.
- **Banche**: Intesa Digifattura PRO gestisce ciclo attivo e passivo, 1.500 fatture nel canone, poi 0,25 € a fattura
  [fonte: Q1045]; Qonto riceve le fatture e le paga con un clic, riconcilia con TS Pay, Sibill e PINV [fonte: Q1046].
  Hanno fatture **e** pagamenti insieme, ma nessuna delle due pubblicizza il recupero.
- **Strumento aperto**: `mcp-fattura-elettronica-it` su PyPI, licenza Apache-2.0, versione alpha, 43 strumenti per
  generare, validare e analizzare FatturaPA con Claude [fonte: Q1055].

**Avvocato del diavolo.** Il mestiere esiste da decenni, con giganti (PRGX, apexanalytix) che lavorano già con le
grandi europee. Pagero/Thomson Reuters vende in Italia il controllo prezzi e duplicati **a monte**: se l'errore si
blocca prima del pagamento, a valle resta meno da recuperare.

**Difensore.** Un concorrente non è un motivo di scarto (regola di CLAUDE.md). Perché nessuno lo fa per le **medie**
italiane a percentuale: [deduzione, con prove] i dati pubblici sotto (domanda 3) mostrano che su clienti piccoli il
recuperato non copre il costo del lavoro manuale: in Texas, dopo 6.530 telefonate e 19.816 email a 4.331 fornitori,
AudiTec non ha rinnovato perché "not profitable" [fonte: Q1003], e nel 2017 al bando non si è presentato nessuno, per
la seconda volta, per "Vendor expenses potentially exceeding compensation" [fonte: Q1012]. Il buco esiste quindi
proprio perché il lavoro manuale costa troppo: un controllo automatico sull'XML costa molto meno. Ma vedi la
domanda 3: anche a costo quasi zero, il valore per cliente resta piccolo.

**Chi lo fa già in Italia e a che prezzo:** nessun venditore italiano di recovery audit a percentuale trovato (ERA
Italia bloccata [Q1029]; P2 aveva trovato solo consulenti di riduzione costi a success fee). Prezzi pubblici trovati:
solo quelli all'estero (20% Xelix [P2007], 22,5% AudiTec [Q1004], 13,5% Horn e 14% Experis [Q1011, Q1009], 20-40%
secondo il LBB del Texas, 32-50% nelle università [Q1011]).

## 2. Cosa si può controllare con il solo XML (specifica FatturaPA)

Versione in vigore: 1.9 (31/01/2025); la 1.10 (20/11/2026) cambia solo i riferimenti al D.Lgs 10/2026 e aggiunge il
regime RF21; lo schema XSD resta 1.2.3 [fonte: Q1001, Q1002, Q1055].

| Errore cercato | Si vede nell'XML? | Prova |
|---|---|---|
| Fattura doppia identica (stesso fornitore, anno, numero) | No: **la blocca già lo SdI** con lo scarto 00404 "Fattura duplicata" (00409 dentro un lotto) | [fonte: Q1001, tabella controlli] |
| Fattura doppia con numero diverso o codice fornitore diverso | Sì, per somiglianza (importo, data, descrizione) | [deduzione]; in Texas 760.580 $ di doppioni erano pagati a codici fornitore diversi della stessa azienda [fonte: Q1004] |
| **Doppio pagamento** di una fattura giusta | **No**: l'XML non dice cosa è stato pagato; serve il dato della banca o del gestionale | [fonte: Q1001, DatiPagamento è facoltativo e descrive solo le condizioni] |
| Prezzo diverso dal contratto | **Solo in parte**: PrezzoUnitario è obbligatorio su ogni riga, ma il contratto non c'è; DatiContratto è solo un riferimento facoltativo (IdDocumento, Data, CIG, CUP) | [fonte: Q1001] |
| Prezzo che sale nel tempo per lo stesso articolo | Sì, se la Descrizione o il CodiceArticolo (facoltativo) sono stabili | [fonte: Q1001]; [deduzione] sulla stabilità |
| Errori di calcolo nella riga | No: PrezzoTotale deve valere (PrezzoUnitario ± sconto) × Quantità, tolleranza 1 centesimo, altrimenti scarto 00423 | [fonte: Q1001] |
| Nota di credito promessa e mai emessa | **No**: non c'è un documento da leggere; le richieste di nota di variazione dal cliente al fornitore non passano dallo SdI | [fonte: Q1014, punto 6.2] |
| Nota di credito emessa e non scalata dal pagamento | Sì l'esistenza (TD04, con DatiFattureCollegate facoltativo), no il pagamento | [fonte: Q1001] |
| IVA con aliquota sbagliata | Sì: AliquotaIVA e Natura sono su ogni riga | [fonte: Q1001] |
| Sconto per pagamento anticipato non preso | Sì in parte: ScontoPagamentoAnticipato è un campo facoltativo di DatiPagamento | [fonte: Q1001] |

**Avvocato del diavolo.** I due errori più grossi dei venditori (doppio pagamento e crediti negli estratti conto)
non sono nell'XML: oltre metà dei recuperi di apexanalytix viene dagli estratti conto [fonte: Q1048]; in Texas 2010
gli estratti conto valgono il 13% del recuperato e i doppioni il 34% [fonte: Q1011]. Il doppione identico lo ferma già
lo SdI.

**Difensore.** Il prezzo unitario c'è **sempre, su ogni riga, per tutti i fornitori italiani**, senza integrazione
con il gestionale del cliente [fonte: Q1001]. Nessun paese con i dati di Texas o Missouri aveva questo. Il controllo
dei prezzi nel tempo e dell'IVA è fattibile da subito; per i doppi pagamenti basta aggiungere l'estratto conto della
banca (che il cliente ha). In Texas 2010 la prima voce era l'imposta alberghiera pagata per errore (39%) [fonte:
Q1011]: un errore **fiscale**, l'equivalente dell'IVA sbagliata, che nell'XML si vede.

## 3. Chi paga, chi firma, quanto vale

**Chi firma.** All'estero il compratore è il CFO o il responsabile della contabilità fornitori [fonte: P2005,
P2008]. Nella media impresa italiana: [deduzione] direttore amministrativo o titolare; **non trovata una fonte
italiana**.

**Quanto si recupera: dati indipendenti dai venditori.**
- **APQC**: lo 0,8% (migliori), 1,5% (mediana), 2% (peggiori) dei pagamenti sono doppi o sbagliati [fonte: P2008,
  Q1030]. Attenzione: è il **numero** di pagamenti, non l'importo, e comprende quelli già corretti; il 98%, 95% e 88%
  dei pagamenti sono corretti al primo colpo; il 69% delle aziende usa già l'abbinamento elettronico [fonte: Q1031].
- **Texas 2006-2010** (Horn, 13,5%): 57,6 mld $ di pagamenti, 1,08 M$ recuperati; la previsione del LBB, 23,06 M$,
  si è realizzata al **4,7%** [fonte: Q1011]. Il LBB dice: nel privato si recupera circa lo 0,1% della spesa, nel
  pubblico lo 0,03-0,05% [fonte: Q1011]. Il Comptroller raccomanda di abrogare la legge e fare il lavoro in casa
  [fonte: Q1011].
- **Texas 2012-2014** (Experis, 14%): 14,25 mld $ analizzati, 121.784 $ recuperati; in 10 enti su 12 nessun recupero
  [fonte: Q1009].
- **Texas 2016-2019** (AudiTec, 22,5%): trovati 4,095 M$, contestati dalle agenzie 2,917 M$ (71%), accettati
  0,895 M$ [fonte: Q1004]; recuperati 205.475 $ su 54 mld $ [fonte: Q1003]. Contattati 4.331 fornitori, estratti conto
  ricevuti da 2.095 (48%) [fonte: Q1003].
- **Missouri 1997-2002**: 1,75 mld $ di transazioni, 1,67 M$ trovati, 1,13 M$ incassati [fonte: Q1011] = **0,065%**.
- **Casi italiani pubblici** (solo esempi, non tassi): ASL Napoli 1 ha pagato due volte i fornitori per anni, danno di
  almeno 32 M€ secondo Corte dei conti e Guardia di Finanza [fonte: Q1027]; un'ASP condannata per 4,02 M€ di doppi
  pagamenti (factoring più transazione) [fonte: Q1028]. In entrambi i casi il doppio pagamento passa da decreti
  ingiuntivi o cessioni del credito: **fuori dall'XML**.

**Cliente tipo.** Aziende medie (50-249 addetti) in Italia: 24.796, fatturato 901.778 M€, valore aggiunto 178.986 M€
[fonte: Q1037, ISTAT 2022]. Costi esterni ≈ fatturato − valore aggiunto = 80,2% del fatturato [deduzione: comprende
anche voci senza fattura italiana, come le importazioni]. Spesa esterna media 29,1 M€; fatturato mediano dell'impresa
media circa 13 M€ [fonte: Q1035] → spesa mediana stimata 10,4 M€.

**Calcolo in due modi** (`calcoli/Q1_recupero_fatture.py` e `.awk`, uscite uguali). Finestra 2 anni (domanda 2,
correzione 2), commissione 22,5%. x = quota dei recuperi che si vede nell'XML: 0,3 o 0,5 [ipotesi, basata su Q1048
"più di metà dagli estratti conto"].

| Modo | Ipotesi | Restituito (parti per milione della spesa) | A noi, cliente mediano (2 anni) | A noi, cliente medio (2 anni) |
|---|---|---|---|---|
| A, alto | Xelix storico 0,375% × x=0,5 × incassato/trovato 68% (Missouri) | 1.269 | 5,95 k€ | 16,64 k€ |
| A, centrale | LBB privato 0,10% × 0,5 × 68% | 338 | 1,59 k€ | 4,44 k€ |
| A, basso | LBB pubblico 0,04% × 0,3 × 24% (Texas) | 29 | 0,14 k€ | 0,38 k€ |
| B, Missouri | incassato osservato 0,065%, x=1 | 646 | 3,03 k€ | 8,47 k€ |
| B, Texas 2006-10 | incassato osservato, x=1 | 19 | 0,09 k€ | 0,25 k€ |
| B, Texas 2016-19 | incassato osservato, x=1 | 3,8 | 0,02 k€ | 0,05 k€ |

**Per arrivare a 1 M€ di ricavi** nel caso **migliore** servono 168 clienti mediani o 60 clienti medi, e il ricavo
è una tantum (2 anni di arretrati), poi scende al flusso di un anno [calcolo: stesso file].

**Avvocato del diavolo.** Tutti i dati indipendenti dai venditori stanno tra lo 0,0004% e lo 0,065% della spesa
incassata; i numeri dello 0,1-0,5% vengono dai venditori. Al cliente mediano vengono restituiti da 0,02 a 26 k€ in 2 anni (lordi, prima della nostra commissione); a noi
da 0,005 a 6 k€ (0,02 k€ con l'ipotesi più generosa x=1). È poco per un prodotto a percentuale.

**Difensore.** Texas e Missouri sono enti **pubblici** con controlli interni pesanti (il LBB stesso dice che il
privato perde circa il doppio [Q1011]); i giganti come PRGX vivono da decenni del privato. Nei casi privati con x=0,5 e il tasso del Missouri (68%) vengono restituiti, lordi, 7-26 k€ al cliente mediano e 20-74 k€ al cliente medio (righe 12-20 e 28-36 di `calcoli/Q1_recupero_fatture.py.out`): questi
in 2 anni sono soldi veri, ottenuti senza lavoro. Il risultato migliore (Missouri, x=1) è vicino a quello che dicono i
venditori: con il controllo prezzi e IVA, oltre ai doppioni, il tasso privato italiano potrebbe stare tra lo 0,065% e
lo 0,375%. **Questo non è stato misurato su nessuna azienda italiana**: è il primo test da fare (domanda 6).

## 4. Difendibile contro "lo rifaccio con Claude e open source"?

**Avvocato del diavolo: poco.**
- Il commercialista ha già la delega: la consultazione e lo scarico delle fatture sono permessi "anche agli
  intermediari individuati dall'articolo 3, comma 3, del d.P.R. n. 322 del 1998, appositamente delegati" [fonte:
  Q1014, punto 5.3]. Noi, se non siamo un intermediario di quell'elenco, **non** possiamo farci delegare
  [deduzione dalla stessa norma].
- TeamSystem scarica già gli XML in automatico [fonte: Q1038].
- Esiste già un server MCP aperto (Apache-2.0) che fa leggere FatturaPA a Claude [fonte: Q1055].
- Il 38,42% dei commercialisti usa già gestionali con funzioni di IA; circa il 35% ha adottato o sta valutando
  strumenti di IA; l'area di maggiore interesse è "la contabilizzazione automatica di fatture e documenti
  elettronici" [fonte: Q1053, campione di oltre 1.200 professionisti].
- Lo scarico massivo diretto dall'AdE richiede un provider accreditato SdICoop e la firma qualificata del titolare o
  di un intermediario delegato; al massimo 30 partite IVA per richiesta, 10 richieste al giorno [fonte: P2039].

**Difensore.** Lo strumento aperto è "alpha" e fa generazione e validazione, non confronto prezzi nel tempo né
abbinamento con la banca [fonte: Q1055]. Lo stesso rapporto UNGDCEC dice che il primo ostacolo è "la mancanza di
competenze specifiche" (52,41%) [fonte: Q1053]: il commercialista medio non si costruisce il controllo da solo. Quindi
il prodotto è difendibile come **strumento venduto ai commercialisti** (che hanno delega e clienti), non come
servizio diretto contro di loro. [deduzione]

## 5. Domande da investitore e "stile Olix"

- "Perché le società di recovery audit non servono già le medie?" → Perché il lavoro manuale costa più del recuperato
  (Texas: nessun concorrente al bando 2017 [Q1012]; AudiTec "not profitable" [Q1003]). Risposta nostra: l'XML
  italiano rende il lavoro quasi gratis. Ma allora il valore per cliente è piccolo (domanda 3).
- "Quanto vale un cliente?" → 0,005-6 k€ a noi in 2 anni (calcolo sopra). Servono centinaia di clienti: è un prodotto
  da canale (commercialisti, banche, gestionali), non da vendita diretta.
- "Il fornitore restituisce davvero?" → In Texas solo il 24% dell'accettato è stato incassato alla data della lettera
  [Q1003, Q1004]; in Missouri il 68% del trovato [Q1011].
- "Rischi legali?" → Prescrizione dell'indebito: 10 anni dal pagamento (art. 2033 e 2946 c.c.), interessi dalla
  domanda se il fornitore era in buona fede [fonte: Q1016]. IVA in eccesso: il cliente detrae solo l'imposta dovuta,
  l'eccesso si recupera solo con la rettifica del fornitore; sanzione da 250 a 10.000 €, e se c'è stata dichiarazione
  infedele 70% con minimo 150 € [fonte: Q1018, Q1019]: **trovare IVA sbagliata può esporre il cliente stesso**.
  Privacy: il Garante segnala dati personali, anche sensibili, nelle descrizioni delle fatture, anche B2B [fonte:
  Q1020]; che noi saremmo responsabili del trattamento (art. 28 GDPR) è una [deduzione].
- "Stile Olix" (prodotto piccolo, automatico, venduto in un canale che esiste già): la forma che regge è un modulo per
  i gestionali o le banche (Intesa, Qonto, TeamSystem) che hanno già fatture e pagamenti [fonte: Q1045, Q1046, Q1038].
  Nessuno di loro pubblicizza il recupero.

## 6. Cosa va testato (in ordine, senza spese)

1. **Il tasso vero su aziende italiane**: con il permesso di 2-3 aziende (o di un commercialista), 2 anni di XML
   passivi più estratto conto bancario; misurare quanto si trova (in € e in % della spesa) separando doppioni,
   prezzi, IVA, note di credito. Soglia minima per andare avanti: 0,1% della spesa trovato [proposta].
2. **Quanto ne restituisce il fornitore** su quel campione (Texas 24%, Missouri 68%).
3. **Chi firma**: 5 domande a commercialisti e direttori amministrativi (dopo il sì di Mirko, regola "scrivere a
   terzi").
4. **Il canale**: un commercialista lo comprerebbe come strumento, a prezzo fisso?

## 7. Verdetto: **regge con condizioni** (debole come servizio a percentuale)

- **Non cade**: nessun dato italiano misura il tasso; i dati che lo abbassano vengono da enti pubblici americani, e il
  prezzo unitario obbligatorio in ogni riga XML è un vantaggio che Texas e Missouri non avevano.
- **Come servizio diretto a percentuale per le medie è debole**: nel caso migliore 168 clienti mediani per 1 M€,
  ricavo che si esaurisce dopo gli arretrati; i due errori più grossi (doppio pagamento, crediti negli estratti conto)
  non sono nell'XML; l'accesso con delega è riservato ai commercialisti.
- **Condizioni per reggere:**
  1. forma diversa: strumento per commercialisti, banche o gestionali (prezzo fisso o per fattura), oppure audit
     prezzi + IVA + banca con pilot a prezzo fisso;
  2. il test 1 deve trovare almeno lo 0,1% della spesa con XML più estratto conto;
  3. gestire il rischio di sanzioni per il cliente sull'IVA trovata (parere legale fatto da noi, leggendo le norme).

## Cosa non ho potuto verificare

- **Tasso di recupero su aziende private italiane**: cercato su web (recovery audit Italia, doppi pagamenti fornitori,
  percentuali); trovati solo casi pubblici (ASL, ASP) e numeri di venditori esteri.
- **Venditori italiani a percentuale**: ERA Italia bloccata (403, Q1029); annuncio PRGX Italia vuoto (Q1021).
- **Prezzo di Pagero Invoice Audit**: non pubblicato nella pagina (Q1023).
- **Chi firma in una media impresa italiana**: nessuna fonte trovata; solo fonti estere (P2005, P2008).
- **Obbligo di conservazione degli XML per 10 anni da parte del cliente**: non cercato in questo giro (finestra usata
  nel calcolo: 2 anni, quella dell'area AdE, quindi il calcolo è prudente).
- **Termini dell'art. 26 DPR 633/72 per le note di variazione**: non cercati.
- **Se i clienti pagherebbero**: nessun contatto, come da istruzioni.
- **Rapporto UNGDCEC (Q1053)**: letto solo in parte (prime ~320 righe di 1.628).
