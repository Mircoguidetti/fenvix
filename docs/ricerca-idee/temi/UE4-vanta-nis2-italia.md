# UE4 — Vanta/Drata → NIS2 per le aziende private italiane (misure ACN)

Ricercatore UE4, giro 16. Data: 14/12/2026. Scheda di partenza: `UE2-conformita-regole-ue.md` (coppie 1 e 2).

**Cosa vendiamo e a chi (una riga):** un software che raccoglie da solo le prove che le misure di sicurezza ACN sono
attive (collegandosi a Microsoft 365, Google Workspace, cloud, antivirus, backup, HR) e prepara i dati per le finestre
del portale ACN, venduto alle aziende private italiane che sono soggetti NIS. Ogni numero di mercato fuori da questa
riga non conta.

## Fonti

- **Lette per intero (36):** UE4001, UE4002, UE4003, UE4004, UE4005, UE4006, UE4007, UE4008, UE4009, UE4010, UE4011, UE4012,
  UE4013, UE4014, UE4015, UE4016, UE4017, UE4020, UE4021, UE4025, UE4026, UE4027, UE4028, UE4030, UE4032, UE4034, UE4035, UE4037,
  UE4038, UE4039, UE4041, UE4042, UE4043, UE4044, UE4045, UE4047.
- **Letta in parte (1):** UE4029 (pagina Microsoft "What's new", lunga: letta circa metà; cercato "Compliance Manager"
  e "NIS" nel resto).
- **Bloccate (10):** UE4018 (Forbes, 403), UE4019 (Forbes, 403), UE4022 (Tom's Hardware, 403), UE4023 (quasa, 403),
  UE4024 (StartupItalia, 403), UE4031 (Milano Finanza, 403), UE4033 (pmi.it, 403), UE4036 (Comune, nessuna risposta),
  UE4040 (dirittobancario, nessuna risposta), UE4046 (Agenda Digitale, testo a pagamento), UE4048 (formalize.com/en/integrations, 404).
- **Totale: 48 ID.** Ricerche web usate: 26 su 30.
- Rilette dalla scheda UE2 (non rifatte): UE2017, UE2021, UE2022, UE2025, UE2030, UE2069, UE2071 (solo le parti su ATENA).
- **Calcoli:** dati in `calcoli/UE4_dati.tsv`; `calcoli/UE4_calcoli.py` → `UE4_calcoli.py.out`; rifatto con
  `calcoli/UE4_calcoli.awk` → `UE4_calcoli.awk.out` (date contate con il giorno giuliano, non con la libreria Python).
  I due modi danno gli stessi numeri.

## Cosa cambia rispetto a UE2

UE2 aveva scartato questa coppia col vecchio filtro ("le determinazioni ACN sono pubbliche, si copiano in settimane").
Col filtro nuovo conta anche quanto costa **tenerlo vivo**. I fatti nuovi qui sotto (frequenza delle regole ACN,
concorrenti contati uno per uno, quante integrazioni e persone servono, prezzi pagati) cambiano l'esito: da
"scartata" a **"passa debole"**. Non ritiro UE2 sul punto "il codice base si copia": resta vero. Cambia il peso che ha.

---

## Punto 1 — Il mercato paga?

**Sì, provato.**

Prodotti americani (ricavi):

| Prodotto | ARR | Clienti | Tipo di numero | Fonte |
|---|---|---|---|---|
| Vanta | 400 M$ (nov. 2026) | >20.000 | dichiarato, riportato da Sacra | [fonte: UE4037] "reached $400M in annual recurring revenue (ARR) in November 2026" |
| Drata | 160 M$ (gen. 2026) | >8.000 | stima Sacra + dichiarato clienti | [fonte: UE4020] "reached $160M in annual recurring revenue (ARR) in January 2026" |
| Sprinto | 23 M$ (lug. 2026) | >5.000 | stima Sacra | [fonte: UE4015] "reached $23M in ARR in July 2026, up from $16.5M at the end of 2025" |

Ricavo medio per cliente [calcolo, `UE4_calcoli.py.out` punto 1]: Vanta ~20.000 $/anno, Drata ~20.000 $/anno, Sprinto ~4.600 $/anno.
Contratto mediano Vanta ~20.000 $/anno su 320 acquisti [fonte: UE4043, dati Vendr riportati da un concorrente].

Chi vende già qualcosa di simile in Italia/UE (soldi veri):

- **Formalize** (Danimarca, ufficio a Milano): >8.000 clienti, 50 M€ raccolti, >160 dipendenti [fonte: UE2025]; ha una
  country manager Italia e un caso cliente NIS2 italiano "framework NIS 2 (ACN)", acquisto fine 2025 [fonte: UE4013].
- **Complaion** (Milano, 2024): 13,5 M€ raccolti, "più di 900 clienti", 40 professionisti; ISO più "supporto per
  obblighi normativi come NIS2" [fonte: UE4025].
- **Kertos** (Monaco): 14 M€ Series A, settembre 2025 [fonte: UE4009, UE4010].
- **Secfix** (Germania): 12 M$ Series A, febbraio 2026 [fonte: UE4041].
- **Una PA italiana che paga:** l'OGS ha affidato un servizio di conformità documentale NIS2 per 45.750 € + IVA,
  aprile 2026 - dicembre 2030 [fonte: UE4034], cioè circa **9.632 €/anno** [calcolo, punto 6]. È una PA e un servizio,
  non un software di raccolta automatica: prova che si paga, non che si paga il nostro prodotto.

Prezzi che le aziende italiane pagano o vedono oggi (domanda c):

| Cosa | Prezzo | Chi lo dice | Fonte |
|---|---|---|---|
| Software NIS2 per PMI in Italia | 5.000-40.000 €/anno | Legiscope (venditore) | [fonte: UE4047, UE2070] |
| Suite GRC enterprise | 50.000-200.000+ €/anno | Legiscope (venditore) | [fonte: UE4047] |
| Cyberday (Finlandia, NIS2) | 3.200 €/anno (<20 dip.), 4.500 (20-49) | listino pubblico | [fonte: UE4044] |
| Hicomply (UK) | da 5.300 £/anno | listino pubblico | [fonte: UE4044] |
| Sprinto su AWS Marketplace | 7.500 $ + 2.000 $ primo framework | listino | [fonte: UE4015] |
| Vanta | 10.000-80.000 $/anno, NIS2 come framework extra 5.000-15.000 $ | stime terzi | [fonte: UE4043] |
| Controlli cyber TeamSystem | 100/250/799 €/anno | listino | [fonte: UE2069] |
| Adeguamento NIS2 di una PMI (consulenza+lavori) | 25.000-120.000 €+ | relatore a un evento FBK (consulente) | [fonte: UE4035] |
| Servizio documentale NIS2 per una PA | ~9.632 €/anno | determina pubblica | [fonte: UE4034] |

Costo del lavoro di conformità (stima del governo tedesco, l'unica ufficiale trovata): soggetto importante ~1.100 ore
+ 24.300 € di costi materiali l'anno; essenziale ~2.752 ore + 60.700 € [fonte: UE4014]. Alla tariffa del progetto di legge
(56,08 €/h) fanno ~86.000 €/anno e ~215.000 €/anno [calcolo, punto 5]. È Germania, non Italia: lo uso solo come ordine
di grandezza.

## Punto 2 — Il prodotto vero richiede mesi o anni?

**Sì, provato per il prodotto completo; per il nostro angolo stretto è una deduzione.**

- Vanta, fondata nel 2018 [fonte: UE4037, UE4045], "took six years to earn its first $100M in ARR" [fonte: UE4037].
- Integrazioni Vanta nel tempo: ~60 a fine 2022 (110 meno le 50 aggiunte nel primo trimestre 2023) [fonte: UE4006],
  110 ad aprile 2023 [fonte: UE4006], 300 a dicembre 2023 [fonte: UE4005], "400+" nel 2026 [fonte: UE4005, UE4044].
  Nel 2023 ne aggiungeva ~24 al mese [calcolo, punto 3].
- Persone: Vanta ~1.695 dipendenti a giugno 2026, il 43,9% in ingegneria, cioè ~744 ingegneri [fonte: UE4045, stima
  Revelio; calcolo punto 2]. Raccolti 504 M$ [fonte: UE4037].
- Drata: fondata 2020, 170+ integrazioni, 328 M$ raccolti, 100 M$ di ARR "four years after launching" [fonte: UE4020].
- Sprinto: 160 integrazioni ad aprile 2024 [fonte: UE4016], >300 a fine 2026 [fonte: UE4015]; ~200 persone nel 2024 [fonte: UE4016].
- Il costo vero sta nel tenerle vive: "Building it, keeping it current when the provider changes its API and
  interpreting exceptions still take engineering work" [fonte: UE4015]; "A broken connection can leave a customer with a
  gap in the evidence for an audit period" [fonte: UE4015].

**Contro (lo scrivo perché va detto):** Sacra su Drata: "The rapid pace at which competitors are matching features
(often within months) suggests diminishing technological barriers to entry" [fonte: UE4020]. Quindi un concorrente con
soldi (Formalize, Secfix) può copiare una funzione in mesi.

Per noi [deduzione, non misurata]: la versione base (un connettore Microsoft 365 + una lista di controlli) si scrive
in settimane. Il prodotto che serve a un cliente vero è: le 87/116 misure ACN [fonte: UE2071] tradotte in controlli
automatici dove possibile (ogni misura si apre in 3-5 punti operativi, oltre 100 punti per gli importanti e oltre 120
per gli essenziali [fonte: UE4021]), 10-20 integrazioni tenute vive, lo storico datato delle prove, e l'aggiornamento a
ogni determina ACN. Questo è lavoro di mesi; quanti mesi **non l'ho verificato**.

## Punto 3 — Il cliente non se lo fa in casa (la manutenzione è una difesa)?

**Sì, provato con le date.** Le regole ACN cambiano spesso:

| Data | Atto ACN | Cosa cambia | Fonte |
|---|---|---|---|
| 14/04/2025 | Determinazione specifiche di base (allegati 1-4) | prime misure di base | [fonte: UE4039] (il numero è in contraddizione: 136118 per UE4003, 164179 per UE4032) |
| 04/09/2025 | Linee guida ACN | da 43 codici a "oltre 100" punti operativi | [fonte: UE4021] |
| 22/11/2025 | Nuova sezione portale: referente CSIRT | nuovo ruolo da designare | [fonte: UE2022] |
| 19/12/2025 | Det. 379907/2025 e 379887/2025 | sostituiscono le precedenti; dichiarazione bloccata dopo 10 giorni; precompilazione | [fonte: UE4003, UE4008] |
| 13/04/2026 | Det. 127434/2026 e 127437/2026 | nuovi termini; **elenco fornitori rilevanti con codici CPV**; nuova **categorizzazione** 1/5-30/6 | [fonte: UE4001, UE4008] |
| 14/07/2026 | FAQ ACN aggiornate | approvazioni non delegabili dal CdA | [fonte: UE4038] |
| 18/09/2026 | Avvio consultazione **misure rafforzate** | "integrare e sostituire le misure di sicurezza di base" | [fonte: UE2017, UE4038] |
| 20/10/2026 | Det. 314287/2026 (applicabile dal 25/10/2026) | sostituisce la 127437 dopo 6 mesi; registrazione annuale solo "su eccezione"; ACN può usare "strumenti automatizzati" e chiedere integrazioni con 10 giorni di tempo | [fonte: UE4002] |

- 7 interventi datati in 18 mesi, uno ogni **~92 giorni** in media; gli ultimi due a 32 giorni di distanza [calcolo, punto 8].
- Le regole del portale sono state **sostituite due volte in 10 mesi**: 379887 → 127437 dopo 115 giorni, 127437 → 314287
  dopo 190 giorni [calcolo, punto 9]. Esempio concreto: un articolo di settembre 2026 diceva "chi è già in elenco è
  tenuto ad aggiornare la propria registrazione ogni anno" [fonte: UE4038]; un mese dopo la 314287 l'ha cambiato [fonte: UE4002].
- Ogni anno ci sono 3 finestre sul portale (registrazione 59 giorni, aggiornamento 47, categorizzazione 61) [fonte: UE2021;
  calcolo punto 10], più l'obbligo di aggiornare entro 14 giorni ogni modifica [fonte: UE2021].
- In Italia la ISO 27001 **non vale** come NIS2 (il Belgio sì): serve una mappatura propria tra controlli ISO/NIST e
  misure ACN [fonte: UE4032].
- Le misure rafforzate in arrivo sono più tecniche: EDR, IAM/PAM, log separati con orari sincronizzati, test di
  vulnerabilità periodici [fonte: UE4039, previsione di un esperto, non testo ACN]. Più misure tecniche = più prove che
  si possono raccogliere da sole [deduzione].
- Chi deve farlo in casa: il 90% delle PMI non ha un CISO [fonte: UE4035, slide di un relatore]; per l'ENISA il 34% delle
  PMI non può avere budget aggiuntivo [fonte: UE4032, citazione di terzi].

## Punto 4 — C'è un angolo servito male, con un modo diverso che non sia il prezzo?

**Probabilmente sì, ma non l'ho potuto provare fino in fondo.** L'angolo: *prove raccolte da sole dai sistemi
dell'azienda, mappate sulle misure ACN (codici come GV.RR-04, PR.AA, ecc.), in italiano, collegate alle finestre del
portale ACN*.

Perché conta: dopo ottobre 2026 conta dimostrare che la misura è attiva e da quando. "La carta c'era, la misura no"
[fonte: UE4039]; "Log esportati, screenshot e verbali modificabili, da soli, non provano data e integrità" [fonte: UE4007].
Sui soggetti essenziali l'ACN può ispezionare anche senza indizi [fonte: UE4007]. La 314287 dice che l'ACN incrocerà i
dati con "strumenti automatizzati" [fonte: UE4002].

### Mappa dei concorrenti nell'angolo

"Automatica" = legge da sola configurazioni da M365/cloud/HR. "ACN" = ha le misure italiane ACN.

| Chi | Paese | Cosa fa davvero | Automatica? | ACN / italiano? | Soldi, clienti | Prezzo | Fonte |
|---|---|---|---|---|---|---|---|
| Vanta | USA | raccolta prove da 400+ integrazioni | **Sì** | **No** ACN (NIS2 è un set unico UE); contratto USA | 504 M$ raccolti, >20.000 clienti | 10-80 k$/anno | UE4037, UE4043, UE4044, UE2008, UE2009 |
| Drata | USA | come Vanta | **Sì** (170+) | **No** verificato (pagine 403 in UE2) | 328 M$, >8.000 | ACV ~13,5 k$ | UE4020 |
| Sprinto | India/USA | come Vanta | **Sì** (300+) | non trovato | 31,8 M$, >5.000 | 7.500 $+ | UE4015, UE4016 |
| Secfix | Germania | 250+ controlli automatici; M365, Google Workspace, AWS, Azure, GCP, Jira, MDM | **Sì** | NIS2 generico; lingue: tedesco, spagnolo, inglese, portoghese (**no italiano**) | 12 M$ Series A (feb. 2026) | su richiesta | UE4041, UE4042, UE4044 |
| Kertos | Germania | agenti AI + esperti; "integrates with your tech stack" | **Sì** (dichiarato) | NIS2 generico, C5 tedesco; niente Italia trovato | 14 M€ (set. 2025) | su richiesta | UE4009, UE4010, UE4044 |
| secjur, Hicomply, heyData | DE/UK | 60+, 75+, 50+ integrazioni | Sì, meno | niente Italia trovato | non cercato | Hicomply 5.300 £ | UE4044 |
| **Formalize** | DK, ufficio Milano | GRC: controlli, policy, incidenti, fornitori, flussi; "native integrations or API" | **Non provato**: il caso NIS2 italiano parla di "centralizzazione di tutta la documentazione" e -20% di carico | **Sì**: "framework NIS 2 (ACN)", team italiano | 50 M€, >8.000 clienti | non pubblico | UE4011, UE4013, UE2025 |
| Complaion | Italia | piattaforma + Lead Auditor; "automatizza fino all'80% delle attività" | Non provato (non dice da quali sistemi) | ISO soprattutto; NIS2 "supporto" | 13,5 M€, >900 clienti | non trovato | UE4025 |
| TeamSystem Cybersecurity | Italia | audit guidati con domande, 250+ framework | **No**: questionario | NIS2 generico | gruppo grande | 100-799 €/anno (controlli) | UE4027, UE2069 |
| Protiviti NIS2 Suite | Italia | app su Power Platform + consulenza; "acquisizione automatica dei dati dalla visura camerale" | Parziale, su misura | Sì, obblighi ACN | non dichiarato | non pubblico | UE2030 |
| Axsym ATENA | Italia | GRC con registri e inventari "richiesti da ACN" + consulenza | Non trovato | Sì | non dichiarato | non pubblico | UE2071 |
| Engineering | Italia | consulenza (gap analysis, ISMS, formazione) | No | Sì | grande | non pubblico | UE4028 |
| ~12 GRC qualificati ACN (Cora, GO GRC, Zeus...) | Italia | GRC per PA | non verificato | Sì | non verificato | non pubblico | UE2 (catalogo) |
| Microsoft Purview Compliance Manager | USA | test automatici di azioni su M365, Azure, AWS, GCP (via Secure Score e Defender), connettori Salesforce, Zoom | **Sì** | modello ACN **non verificato** | — | incluso in alcune licenze (non verificato) | UE4030 |
| TrueScreen | Italia (Bologna) | certifica con marca temporale prove catturate a mano | No (cattura manuale) | Sì, contenuti ACN | non cercato | non cercato | UE4007 |
| CyberKord | Italia (Milano, 2026) | AI che risolve ticket IT e sicurezza, non conformità | — | — | 2,7 M€ pre-seed | — | UE4026 |

**Lettura della mappa:**
- Chi raccoglie da solo le prove (Vanta, Drata, Sprinto, Secfix, Kertos) **non ha le misure ACN né l'italiano**
  [fonte: UE2009, UE4042, UE4044].
- Chi ha le misure ACN e l'italiano (Formalize, Protiviti, ATENA, TeamSystem, consulenti) **è soprattutto documenti,
  questionari e consulenza**; per Formalize la raccolta automatica dai sistemi **non è provata né esclusa**.
- Il pericolo più forte è **Formalize**: ha clienti italiani, soldi, un team a Milano e già le API. Se aggiunge
  connettori M365 per le misure ACN, l'angolo si chiude. Secondo pericolo: **Microsoft Compliance Manager** per le
  aziende tutte-Microsoft.

### Il modo diverso (non il prezzo)

1. **Prova che la misura è attiva, non il documento.** Ogni giorno il prodotto legge da M365/Entra/Intune, Google
   Workspace, cloud, antivirus/EDR, backup: MFA attiva, dispositivi cifrati, utenti usciti disattivati, ultimo test di
   ripristino. Salva la prova con data e impronta. Risponde alla domanda dell'ispezione "da quando era attiva?"
   [fonti del bisogno: UE4007, UE4039].
2. **Parla ACN, non NIST generico.** Ogni prova attaccata al codice ACN (87 o 116 requisiti) e allo stato
   importante/essenziale; aggiornato quando esce una determina (una ogni ~3 mesi, punto 3).
3. **Prepara le finestre del portale.** Elenco fornitori rilevanti con codici CPV [fonte: UE4001], dati da aggiornare
   entro 14 giorni, categorizzazione: estratti dai sistemi (es. fornitori dalla contabilità) invece che compilati a mano
   [deduzione].
4. **Pronto per le misure rafforzate**, che saranno più tecniche (EDR, IAM, log) [fonte: UE4039, previsione].

Perché funzionerebbe [deduzione, non verificata con clienti]: chi ha "comprato un pacchetto documentale" [fonte: UE4039]
oggi non sa dimostrare la misura; chi usa Vanta non ha l'ACN; il consulente costa 25.000-120.000 € [fonte: UE4035] e la
prova si rifà ogni anno.

## Disponibilità a pagare

- Provata in generale: Formalize >8.000 clienti con caso NIS2 ACN [fonti: UE2025, UE4013]; Complaion >900 [fonte: UE4025];
  OGS ~9.632 €/anno [fonte: UE4034]; fascia software PMI 5-40 k€ [fonte: UE4047].
- Mercato teorico [calcolo, punto 4]: al massimo 21.300 soggetti NIS non PA (21.800 meno almeno 500 PA). Se tutti
  pagassero 5.000 €/anno: 106,5 M€/anno; a 3.200 €: 68 M€. Con l'1% come clienti (213, ipotesi mia): 1,1-8,5 M€/anno.
  Non so quanti dei 21.300 usano soprattutto Microsoft o Google: **non l'ho verificato**.
- **Non provato:** che un'azienda italiana paghi in più per la raccolta **automatica** rispetto a un GRC documentale.

## Modello di prezzo (pilot fisso, poi percentuale del valore verificato)

- **Pilot a prezzo fisso**: es. 60-90 giorni su un'azienda NIS, con N misure ACN coperte da prove automatiche. Prezzo
  non deciso (riferimento: il servizio OGS vale ~9.600 €/anno [calcolo, punto 6]).
- **Cosa si misura per la percentuale**: ore di lavoro di conformità sostituite. Base: ore spese prima (consulente o
  interno) per raccogliere e rinnovare le prove; dopo: ore residue. Esempio: Formalize dichiara -20% di carico
  [fonte: UE4013]; il 20% delle 1.100 ore stimate in Germania per un importante sono 220 ore, ~12.338 €/anno [calcolo,
  punto 7]. La percentuale si applica a quel risparmio, misurato sul registro ore o sulla fattura del consulente.
- **Debolezza:** la conformità non fa risparmiare soldi diretti; il risparmio va misurato su ore e fatture di
  consulenza, che il cliente deve mostrare. Multe evitate non misurabili prima di un'ispezione. Lo regge, ma **debole**.

## Esito: **passa debole** (vicino a forte su 1-3, debole su 4 e sul prezzo)

- Punto 1 (mercato paga): **passa** — ricavi USA provati, concorrenti UE/IT con soldi e clienti, una PA che paga.
- Punto 2 (mesi o anni): **passa** per il prodotto completo (Vanta: 6 anni per 100 M$, 400+ integrazioni, ~744
  ingegneri); per il nostro angolo stretto sono mesi, non anni [deduzione], e un concorrente ricco copia una funzione
  in mesi [fonte: UE4020].
- Punto 3 (non in casa, manutenzione): **passa forte** — 7 interventi ACN in 18 mesi, regole del portale sostituite due
  volte in 10 mesi, misure rafforzate in consultazione, 3 finestre l'anno, nessuna equivalenza ISO.
- Punto 4 (angolo servito male): **passa debole** — chi automatizza non parla ACN, chi parla ACN non automatizza (per
  quanto letto). Ma Formalize è vicino e non ho potuto vedere le sue integrazioni.

**Come arrivare a "passa forte"** (passi piccoli, ognuno da autorizzare):
1. Leggere la documentazione pubblica delle integrazioni di Formalize e di 3-4 GRC italiani del catalogo ACN, per
   provare se raccolgono o no prove da M365/Google per le misure ACN.
2. Contare quante misure ACN (su 87 e 116) si possono provare in automatico da M365/Google Workspace (lavoro da
   tavolino sul testo della Det. 379907/2025).
3. Verificare se Microsoft Compliance Manager ha un modello ACN/Italia.

## Cosa non ho potuto verificare

- Se Formalize raccoglie prove in automatico da M365/Google per le misure ACN. Cosa ho cercato: una ricerca web
  dedicata (nessun risultato Formalize), la pagina `formalize.com/en/integrations` (404, UE4048), e i link nel codice HTML
  delle pagine UE4011 e UE4012 (nessun link a un catalogo di integrazioni). La pagina prezzi dice solo "native
  integrations or API". Un catalogo pubblico di integrazioni, come quello di Vanta, non l'ho trovato.
- Il numero esatto della determinazione di aprile 2025 (136118 secondo UE4003, 164179 secondo UE4032).
- Data e contenuto della Det. 333017/2025 e della 155238/2026 (citate in UE2, non rilette).
- Il testo delle misure rafforzate in consultazione (non pubblico; UE4039 è una previsione di un esperto).
- Se Microsoft Compliance Manager ha un modello NIS2 italiano/ACN e in quali licenze è incluso.
- Quante aziende NIS italiane usano Microsoft 365 o Google Workspace.
- Ricavi in Italia di Formalize, Complaion, Vanta: non pubblicati.
- Prezzi di Formalize, Complaion, Kertos, Secfix, Protiviti, ATENA: non pubblici.
- Quanti mesi-persona servono a noi per il prodotto vero: stimato solo a parole.
- Numeri di Vanta su dipendenti (Revelio) e di Sprinto/Drata su ARR (Sacra): stime di terzi.
- Articoli bloccati su Complaion (Forbes, StartupItalia), CyberKord (Forbes), costi PMI (Milano Finanza), canale MSP
  (pmi.it), evidence pack PMI (Agenda Digitale a pagamento).
- Se una azienda privata italiana paga di più per la raccolta automatica rispetto a un GRC documentale: nessuna prova.
