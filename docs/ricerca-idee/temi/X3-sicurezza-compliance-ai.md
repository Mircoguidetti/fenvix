# X3 – Sicurezza informatica e compliance per l'AI (giro X, 14/12/2026)

Ricercatore X3. Ordine seguito: per ogni prodotto prima il filtro 1 (difesa non-codice), e mi fermo al primo passo che
fallisce. Ricerche web usate: 27 su 40. Nessun contatto, nessun commit.

**Pagine lette per intero (34):** X3001, X3002, X3003, X3004, X3005, X3006, X3008, X3009, X3010, X3011, X3012, X3014,
X3015, X3016, X3017, X3018, X3019, X3020, X3021, X3022, X3023, X3026, X3027, X3028, X3029, X3030, X3031, X3033, X3036,
X3037, X3039, X3040, X3041, X3042, X3043 (nota: ho letto saltando le righe brevi di menu e i blocchi ripetuti di
"articoli correlati"; il testo dell'articolo è letto tutto).
**Lette in parte (2):** X3025 (linee guida AgID procurement IA, bozza: righe 1-400 di 3.068, solo indice, principi e
riferimenti), X3038 (Vendr su Vanta: fino ai confronti con i concorrenti).
**Bloccate (6):** X3007 (Agenda Digitale, corpo dell'articolo assente), X3013 (Persona, HTTP 403), X3024 (SC Media,
403), X3032 (Namirial, 404), X3034 (Business Wire iProov, 403), X3035 (FF News Keyless, solo titolo).
**Riusate dal registro:** H3011 (AI Act), H3024 (Keycard), H3025 (Astrix), H3044 (Credo AI) e la riga "Sicurezza
dell'AI / Identità agenti / Governance" di `temi/H3-mercati-ai-nuovi.md`.

**Cosa vendiamo e a chi (una riga, prima di ogni numero):** un servizio software che dà a un'azienda il "permesso" di
usare o vendere AI in un ambito regolato (certificazione, autorizzazione, qualificazione), comprato da chi altrimenti non
può vendere o non può usare quell'AI. I numeri fuori da questa riga (mercato generico della cybersecurity, "AI governance
market" dei report) non li uso.

**Risultato in una frase:** in questo tema la difesa vera è sempre uno **status** (autorizzazione, accreditamento,
certificazione di laboratorio, standard accettato dai compratori), mai il software. Il software sopra lo status
(Vanta, Delve, Credo AI, sicurezza degli agenti) si copia: Delve, nata nel 2023, è arrivata a 500 clienti in circa due
anni [X3004 r.82-85]. I prodotti che passano il filtro 1 hanno tutti una difesa che **un fondatore solo con budget minimo
non può avere**. La versione italiana (qualificazione ACN dei servizi cloud per la PA) esiste ma è una barriera comune,
non una difesa.

---

## 1. Vanta (e Drata): automazione di SOC 2 / ISO 27001 / ISO 42001

**Filtro 1.** Cosa servirebbe per copiarlo: una piattaforma che legge i dati da strumenti con API pubbliche (Vanta dice
"400+ integrations" [X3001 r.316]) e una rete di revisori che accettano le prove. Delve ha fatto la stessa cosa partendo
nel 2023 e aveva "over 500" clienti a luglio 2025 [X3004 r.82-85] [stima: 12-24 mesi per arrivare a un prodotto
venduto, che la storia di Delve conferma]. La parte non copiabile non è di Vanta: il giudizio finale lo firmano revisori
abilitati. Delve stessa lo scrive: "Final reports and opinions are issued solely by independent, licensed auditors, not
Delve" [X3003 r.93]. Il caso Delve mostra anche il rischio: accusata di "fake evidence" e di revisori che timbrano i
rapporti generati dalla piattaforma [X3003 r.86-88].
**Esito: scartato al filtro 1** (software + integrazioni pubbliche; lo status è del revisore).
Per memoria, i soldi ci sono: Vanta 300 M$ di ARR ad aprile 2026 [X3001 r.304], 400 M$ a dicembre 2026, oltre 20.000
clienti, fondata nel 2016 [X3002 r.22-27]; prezzo tipico 12-25 k$/anno per un'azienda da 1-50 dipendenti e un solo
schema, più 8-25 k$ di revisione SOC 2 a parte [X3038 r.99, r.154] (dati Vendr, venditore di servizi d'acquisto).

## 2. Delve (2023, YC): "Vanta con agenti AI"

**Filtro 1.** È la prova che il punto 1 si copia: 3 M$ di seed a gennaio 2025, 32 M$ a luglio 2025, da 100 a "over 500"
clienti in sei mesi [X3004 r.82]. Nessuna difesa non-codice propria; dipendeva da due società di revisione accusate di
essere "part of the same operation" [X3003 r.88].
**Esito: scartato al filtro 1.** Ricavi non pubblicati.

## 3. Credo AI, Holistic AI, Saidot: registri e flussi di governance dell'AI

**Filtro 1.** Credo AI vende registro dei casi d'uso, dei modelli e dei fornitori, flussi di approvazione e "Policy Packs"
[X3016 r.186-234]; l'integrazione con IBM watsonx.governance è una collaborazione, non un accesso esclusivo [X3016
r.234]. Saidot fa registri, rischi e prove d'audit collegati a Foundry, Azure e Bedrock [X3017]. Tutto software su API
pubbliche [stima: 2-4 mesi per un prodotto equivalente con Claude]. Nessun accreditamento o lista di fornitori approvati.
**Esito: scartato al filtro 1.** Per memoria: Credo dichiara solo "2× year-over-year revenue growth" senza cifra [X3016
r.186]; le stime dei ricavi di Credo e Holistic sono di siti automatici, non usabili [X3017].

## 4. Sicurezza degli agenti, red teaming, identità degli agenti (Zenity, Lakera, Keycard, Astrix)

**Filtro 1.** Controlli al momento dell'azione dell'agente, test d'attacco, permessi: software che si aggancia a
piattaforme aperte (Claude Enterprise, Foundry, AgentCore) [X3017]. Nessuna difesa regolatoria; i grandi lo comprano e
lo includono (Lakera in Check Point, Promptfoo in OpenAI) [X3017; H3012; H3015]. Identità degli agenti: Okta l'ha resa
generale ad aprile 2026 [riga H3 del registro, H3050].
**Esito: scartato al filtro 1.** Per memoria: Zenity ">$10M" senza periodo, Lakera "<$5M" a luglio 2025 [X3017 r.29,
r.82].

## 5. Rilevatori di deepfake (Reality Defender, GetReal)

**Filtro 1.** La difesa dichiarata è il sapere e i dati: GetReal nasce dalle tecniche di Hany Farid ("techniques we
developed 20 years ago that still work today") [X3015]; Reality Defender vende modelli e un'API "with just two lines of
code" [X3014]. Nessuna fonte prova una difesa che duri: nessun accreditamento obbligatorio per un rilevatore generico, e
Gartner elenca più fornitori [X3014]. [Stima: un concorrente con dati e ricercatori serve mesi, non settimane, ma il
modello si può riaddestrare da altri.]
**Esito: scartato al filtro 1** (difesa non provata da fonti). Per memoria: nessun ricavo in cifre, solo "on pace to
triple our revenue this year" [X3014 r.84]; clienti nominati di GetReal John Deere e Visa [X3015 r.104].

---

## 6. Knox Systems (2025): "FedRAMP-as-a-Service" — PASSA il filtro 1

**Filtro 1 (difesa).** Knox fa entrare il software di altre aziende dentro il suo ambiente già autorizzato dal governo
USA; il cliente "eredita" i controlli e ottiene l'autorizzazione in circa 90 giorni [X3005 r.119-131]. Per copiarlo
servono autorizzazioni (ATO) rilasciate da agenzie federali: Knox ne ha 15 al momento del round [X3005 r.119; X3023
r.111] e 18 a fine 2026 (TVA) [X3006]. Ogni ATO richiede uno sponsor federale il cui CISO "is personally taking on the
cyber risk" [X3005 r.117]; FedRAMP costa 2-5 M$ all'inizio e oltre 1 M$ l'anno [X3023 r.105]; Celonis aveva fatto il
lavoro tecnico ma "just couldn't get a sponsor" [X3005 r.131]. Concorrenti nella stessa forma: solo Palantir [X3023
r.111]. **Difesa: regole (autorizzazioni) + contratti con le agenzie + monitoraggio continuo (fisica/operazioni).**
[Stima: anni e milioni per arrivare a più ATO.] **Raggiungibile da un fondatore solo con budget minimo: no** (servono
centro operativo di sicurezza, sponsor federali, milioni).

**Ricavi dimostrati.** Non c'è un numero di ricavi dichiarato. Ci sono due numeri dell'azienda: prezzo "$500,000 per
year ... plus pass-through hosting" [X3005 r.128] e "over 20 companies FedRAMPed or in the process" (marzo 2026) [X3005
r.121]. Nei comunicati fino a dicembre 2026 conto 38 clienti nominati (Harvey, Sierra, Vectra AI, BigID, 7AI, Aikido…)
[X3006]. Ricavo implicito: 10-19 M$/anno [deduzione; `calcoli/X3_calcoli.py` e `X3_calcoli.awk`, uscite uguali in
`X3_calcoli.out` e `X3_calcoli_awk.out`]. Limite: non so quanti pagano il listino.

**Angolo servito male (versione italiana/UE).** In Italia la regola equivalente esiste: le PA possono firmare contratti
cloud solo con servizi qualificati e presenti nel catalogo [X3029 r.116], oggi gestito da ACN con verifica ex-ante e
validità di 36 mesi [X3028 r.152]. Ma la barriera è molto più bassa di FedRAMP: per il livello QC1 servono ISO 27001 (con
27017/27018), un'assicurazione e un'infrastruttura IaaS/PaaS già adeguata [X3020 r.142-149]; già nel 2020 i servizi
qualificati erano 596 [X3029 r.102]; anche una software house di BIM ha ottenuto la qualifica per un SaaS di gestione
energetica [X3043]. **Conclusione: un "Knox italiano" venderebbe poco valore**, perché la qualifica la prende da solo
chiunque abbia ISO 27001. Nessuna pagina mostra fornitori AI esteri bloccati dalla qualifica ACN [non verificato].
**Disponibilità a pagare (USA):** il cliente risparmia 1,5-4,5 M$ il primo anno e circa 0,5 M$ gli anni dopo rispetto a
FedRAMP in proprio [calcolo (c) in `calcoli/X3_calcoli.out`, su X3005 e X3023]. In Italia: non trovata.
**Motivo non di prezzo:** tempo (90 giorni contro anni) e sponsor (Knox ha già le agenzie) [X3005 r.121-131];
neutralità rispetto a Palantir, che è anche concorrente dei clienti [X3005]. **Cosa lo chiude:** FedRAMP 20x rende
l'autorizzazione diretta più veloce; Knox stesso scrive che il primo termine 20x era il 7 dicembre [X3006] — l'effetto
sui suoi clienti non l'ho verificato.
**Esito: passa il filtro 1, non fattibile per noi.** Versione italiana: difesa debole (barriera comune).

## 7. AIUC (2025): standard AIUC-1 + assicurazione per agenti AI — PASSA il filtro 1, si ferma ai ricavi

**Filtro 1.** Certifica agenti con circa 5.000 combinazioni di rischio e attacco, ricertificazione ogni trimestre, e li
lega a un'assicurazione; lo standard è scritto da un consorzio di "more than 250 security and risk leaders from Fortune
1000 companies" che spingono l'adozione nelle loro aziende [X3022 r.67-72]. Clienti dichiarati: ElevenLabs, Anysphere
(Cursor), Harvey, KPMG, Lovable, UiPath, Fin [X3022]. **Difesa: rete (compratori che chiedono quello standard) +
contratti con assicuratori.** Il software di test si copia; l'accettazione dello standard da parte dei compratori no
[deduzione]. Raggiungibile da un fondatore solo: **no** (serve capacità assicurativa e un consorzio di compratori).
**Ricavi dimostrati:** nessuno (solo 15 M$ + 40 M$ raccolti [X3022]). **Mi fermo qui.**

## 8. Enti di certificazione ISO/IEC 42001 (BSI; in Italia CSQA) — PASSA il filtro 1, si ferma ai ricavi

**Filtro 1.** Per certificare serve l'accreditamento (ISO/IEC 17021-1 + ISO/IEC 42006); in Italia Accredia fa esame
documentale, 2-4 giorni di verifica in sede e una verifica in accompagnamento, poi controlli annuali [X3042, fine
documento]; auditor con esperienza documentata in machine learning, bias, governance dei modelli [X3042]. CSQA è stato il
primo ente accreditato in Italia [X3041 r.142]. Chi certifica non può fare consulenza allo stesso cliente [X3010 r.464]:
quindi non può vendere anche il software di preparazione. **Difesa: regole (accreditamento).** Raggiungibile da un
fondatore solo: **no** (serve una struttura con auditor qualificati e indipendenza).
**Ricavi dimostrati:** nessun numero. Il volume è piccolo: BSI ha rilasciato 11 certificati nel 2025 e 50 in tutto al
21/10/2026 [X3010 r.404-413], cioè 39 nel 2026 [`calcoli/X3_calcoli.out` (d)]. **Mi fermo qui.**
Nota italiana: le linee guida AgID (novembre 2026, art. 71 CAD) chiedono alle PA di classificare i sistemi di IA per
rischio AI Act e di adottare un modello basato su ISO/IEC 42001 [X3026 r.132-134]. È una domanda nuova, ma porta a
consulenza e formazione, non a uno status che possiamo avere [deduzione].

## 9. Organismi notificati dell'AI Act — PASSA il filtro 1, mercato quasi vuoto

**Filtro 1.** Designazione nazionale più notifica nella banca dati NANDO, con periodo d'informazione per Commissione e
Stati [X3009]. Ma l'organismo notificato serve solo per i sistemi ad alto rischio biometrici (Allegato III, n. 1); per gli
altri "the involvement of a Notified Body is not required" [X3011 r.268-277]. Gli obblighi Allegato III slittano al
2/12/2027 [F034; H3011]. Raggiungibile da un fondatore solo: **no**. Ricavi: nessuno (il mercato non è ancora partito).
**Mi fermo qui.**

## 10. Componenti certificati contro deepfake e iniezione per l'identità a distanza (iProov, Keyless, FaceTec) — PASSA il filtro 1

Il cambiamento è nuovo: per eIDAS 2 i prestatori di servizi fiduciari qualificati (QTSP) che identificano a distanza
devono finire entro la fine del 2026 i test biometrici dell'ETSI TS 119 461: attacchi alla fotocamera (ISO/IEC 19989-3),
iniezione di video falsi (CEN/TS 18099) e precisione del confronto (ISO/IEC 19795-1) [X3030 r.133-194]. Un altro termine
è il 19/8/2027 per il portafoglio europeo d'identità [X3030].

**Filtro 1.** I test li fa un laboratorio accreditato ISO/IEC 17025, il servizio lo certifica un ente ISO/IEC 17065
[X3030 r.190]; i test completi si ripetono ogni due anni [X3030 r.201]; iProov ha superato 40 giorni di attacchi a
livello "High" [X3037 r.123]; iBeta ha aperto questi test solo a giugno 2026 [X3036]. Un QTSP non se lo costruisce: "It
was out of our mind to develop a biometric system ourselves" (SIBS Multicert) [X3030 r.177], e riusa la certificazione
del componente nella propria ("composite approach") [X3030 r.180]. **Difesa: regole (test accreditati, ripetuti) +
dati biometrici + ricerca continua.** [Stima: 1-2 anni per un nuovo entrante con squadra biometrica.] Raggiungibile da un
fondatore solo: **no** (ricerca biometrica, dati, costi di laboratorio non pubblici).
**Ricavi dimostrati:** iProov 28,3 M£ nel 2024 con perdita di 5,6 M£ (bilancio depositato) [X3033 r.35]; FaceTec
"reportedly set to reach over $75 million" nel 2025 (dichiarazione volontaria) [X3033 r.40]. **Limite:** sono aziende
nate nel 2011 e nel 2013, non nel 2023-2026; nuovo è solo l'obbligo.
**Angolo servito male, disponibilità a pagare, motivo:** non trovati con fonti (i QTSP italiani come InfoCert, Namirial,
Aruba non li ho letti: pagina Namirial 404). Mi fermo qui.
**Esito: passa il filtro 1, non fattibile per noi.**

---

## Classifica delle coppie che passano il filtro 1 (dalla più forte)

| # | Prodotto | Difesa provata | Ricavi | Fattibile per un fondatore solo, budget minimo |
|---|---|---|---|---|
| 1 | Knox Systems: autorizzazione FedRAMP ereditata, per software AI che vende al governo USA | 18 autorizzazioni federali, sponsor, 2-5 M$ per farlo in proprio [X3005, X3023, X3006] | implicito 10-19 M$/anno (deduzione da prezzo e clienti dichiarati) | No. Versione italiana (ACN): barriera comune, 596 servizi già nel 2020 [X3029] |
| 2 | Componenti certificati contro iniezione/deepfake per QTSP (eIDAS, termine fine 2026) | test di laboratori accreditati ogni 2 anni; i QTSP non lo costruiscono [X3030] | iProov 28,3 M£ (2024) [X3033] | No (biometria, dati, laboratorio) |
| 3 | AIUC: standard AIUC-1 + assicurazione per agenti | consorzio di 250 responsabili della sicurezza + assicuratori [X3022] | non dichiarati | No |
| 4 | Enti accreditati ISO/IEC 42001 | accreditamento Accredia/UKAS/ANAB [X3042, X3010] | non dichiarati; 39 certificati BSI nel 2026 | No |
| 5 | Organismi notificati AI Act | designazione + NANDO [X3009] | nessuno; serve solo per la biometria [X3011] | No |

Scartati al filtro 1: Vanta/Drata, Delve, Credo AI/Holistic/Saidot, Zenity/Lakera/Keycard/Astrix, Reality
Defender/GetReal.

**Cosa ne deduco per noi [deduzione, da rivedere]:** in questo tema non ho trovato una coppia che passi il filtro 1 e sia
alla portata di un fondatore solo. Non chiudo il tema: l'unica strada che resta aperta è usare uno status **altrui** come
canale (per esempio vendere software a chi ha già lo status: QTSP, enti accreditati, Knox stesso), ma lì la difesa torna
a essere il software, e il filtro 1 lo boccia di nuovo.

## Cosa non ho potuto verificare

- Ricavi di Knox: nessun numero dichiarato; il 10-19 M$ è un mio calcolo su prezzo e clienti dichiarati da Knox.
- Quanti servizi sono oggi nel catalogo ACN (la pagina del catalogo è dietro accesso, X3027); tempi e costi reali di una
  qualifica QC1; se fornitori AI esteri restano fuori dalla PA per colpa della qualifica.
- Il testo finale delle linee guida AgID su procurement e sviluppo dell'IA (ho letto solo la bozza in parte, X3025).
- Ricavi di Credo AI, Holistic AI, Saidot, Reality Defender, GetReal, AIUC, Persona (Persona bloccata, X3013).
- Quanti organismi notificati AI Act esistono oggi in NANDO (non trovato).
- Costi dei test di laboratorio CEN/TS 18099 e chi fornisce i QTSP italiani.
- FaceTec 75 M$: dichiarazione volontaria riportata da un giornale, non bilancio.
