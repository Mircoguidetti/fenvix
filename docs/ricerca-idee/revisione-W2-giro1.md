# Revisione esterna - W2 "Esperti scarsi" (giro 1, 14/12/2026)

Revisore: Claude (sotto-agente, revisore severo). Non ho scritto la scheda. Non l'ho modificata, nessun commit.
Oggetto: `docs/ricerca-idee/temi/W2-esperti-scarsi.md` (righe citate come "scheda r.N"), calcoli `calcoli/W2_*`,
fonti `fonti/W2*.txt`. Criteri: `istruzioni-giro-olix-da-zero.md`.

**Fonti nuove scaricate (prefisso RA, `prendi.py`):** RA001 (Normattiva, DPR 380 art. 20 vigente), RA002 (art. 22),
RA003 (art. 23), RA004 (art. 6-bis), RA005 (art. 36-bis), RA006 / RA007 / RA008 (stato del condono in manovra,
2-9/12/2026), RA009 (articolo "EdilIA"), RA010, RA011, RA012 (ANCE AI), RA013 / RA014 (AgID, analisi SUE),
RA017 (Lazio, monitoraggio PNRR settembre 2026), RA018 (Regione Siciliana, rilevazioni), RA022 / RA023 (accesso agli
atti). **Bloccate:** RA015 (HTTP 410), RA016 (404), RA019-RA021 (Comune di Firenze, HTTP 000).
RA002-RA005 sono Brocardi (testo di legge riportato, non Normattiva): il testo dell'art. 20 c.8 l'ho invece letto su
Normattiva (RA001 r.555-560, vigente dal 18/12/2025, r.516).

**Calcoli rifatti:** `calcoli/REV_W2_verifica.py` (→ `.out`) e `calcoli/REV_W2_verifica.awk` (→ `_awk.out`). Il secondo
modo usa una capacità diversa (220 giorni × 7,2 h invece di 1.600 h/anno), confronta l'MDR in euro invece che in ore,
e la FV per caso. I due modi coincidono entro l'1%.

---

## 1. Controlli fatti (61), con file e riga

| # | Cosa dice la scheda | Dove l'ho controllato | Esito |
|---|---|---|---|
| 1 | Art. 20 c.1: asseverazione del progettista (r.145) | W2026 r.97; RA001 r.519-523 | OK |
| 2 | c.13: falsa asseverazione, 1-3 anni (r.146) | W2026 r.129 | OK |
| 3 | c.3: 60 giorni; c.6: dirigente (r.147-148) | W2026 r.104, r.113 | OK |
| 4 | c.8: silenzio-assenso; con vincoli "paesaggistici" solo se assensi già acquisiti (r.149-150) | RA001 r.555-560 (Normattiva) | **In parte**: la norma vale per TUTTI i vincoli (idrogeologici, ambientali, paesaggistici, culturali) e rimanda alla conferenza di servizi |
| 5 | Silenzio non si forma su domanda "inconfigurabile" (r.150-151) | W2026 r.187, r.193 | OK, ma la scheda omette l'altra metà di r.187: sono "giuridicamente inconfigurabili" anche permessi in deroga, piani casa, proroghe e **sanatorie** |
| 6 | (omesso) orientamento più rigoroso dei TAR | W2026 r.184 | Parte dei TAR vuole anche la conformità sostanziale: rischio legale non citato |
| 7 | Annullamento in autotutela (r.222) | W2026 r.190 | OK |
| 8 | (domanda dell'utente) SCIA: niente attesa del Comune | RA002 r.203 (art. 22 c.1, via art. 19 L. 241) | SCIA: si parte subito, il Comune controlla dopo |
| 9 | SCIA alternativa al permesso | RA003 r.212 | Si deposita 30 giorni prima dei lavori |
| 10 | CILA | RA004 r.201-208 | Comunicazione asseverata, nessuna attesa |
| 11 | Vincoli anche per SCIA | RA002 r.227 (art. 22 c.6); RA003 r.213-217 | Serve prima l'atto di assenso: il collo di bottiglia vero è l'ente del vincolo |
| 12 | Sanatorie già oggi con silenzio-assenso | RA005 r.236 (art. 36-bis c.6: 45 giorni); RA013 r.558-560 | Esiste già (Salva Casa 2024); la scheda non lo dice |
| 13 | 4,2 milioni condoni, 2019, Sogeea (r.158) | W2021 r.53 | OK; somma 2,84+0,81+0,611 = 4,261 M (REV_W2_verifica.out r.1) |
| 14 | "circa 3 milioni oggi, stima più recente" (r.158-159) | W2021 r.53-56 | È una stima del Sole 24 Ore, "dati comunque incerti": la scheda non nomina chi la fa |
| 15 | Condono: legge o proposta? (r.203, r.221) | W2021 r.49-52, r.62; RA007 r.43-45; RA008 r.98, r.116 | **Proposta** (emendamento alla legge di bilancio 2027); al 3/12/2026 "testo non depositato" (RA007 r.43); non ho trovato prova di approvazione al 14/12/2026 |
| 16 | Scadenze 30/4/2027 e 31/10/2027 (r.203-204) | W2021 r.62-63; RA007 r.64-73, r.80-83 | Una sola delle bozze. Altre: 31/12/2028 (bozza MIT), 180 giorni (RA006 r.66), giugno 2027 |
| 17 | (omesso) silenzio-assenso anche su domande **incomplete** | W2021 r.64; RA007 r.91, r.124; RA008 r.126 | Fatto decisivo non usato dalla scheda (vedi rilievo B2) |
| 18 | "uffici tecnici senza personale" / Unitel (r.159-160, r.197) | W2021 r.65-66 | OK |
| 19 | Torre del Greco 10.000 pratiche (r.160) | W2021 r.69 | OK (dichiarazione del sindaco a Repubblica, non dato ufficiale) |
| 20 | Gettito e fonte dei 4 M | RA006 r.31-37 | La stima Sogeea è usata da un partito come base dei propri emendamenti: numero di parte, non verificabile |
| 21 | Fondo per i comuni | RA006 r.86-88 | Emendamento PD, 100 M€/anno 2027-2029: proposta, non legge |
| 22 | Arretrati edilizi già in calo con esperti PNRR | RA017 r.1714-1716, r.2121 | Lazio: altre procedure edilizie 21.155 → 4.147 (-80%); permessi 4.009 → 2.423 (-40%) |
| 23 | Cause dei ritardi sui permessi (a favore della scheda) | RA018 r.70-72 | Regione Siciliana: oltre alla carenza di personale, "carenza documentale" delle istanze → serve una check-list unica. **Sostiene l'idea** |
| 24 | DDL paesaggio "notevole rallentamento" (r.160-161) | W2013 r.235-236 | OK, ma è un DDL (n. 1372) del 17/02/2025, frase della relazione politica, non una misura; la scheda non lo data |
| 25 | GreenLite 49,5 M$ (r.170) | W2001 r.5, r.31 | OK (comunicato dell'investitore, 15/9/2025, r.21) |
| 26 | "quasi 100 clienti Fortune 500" (r.170-171) | W2001 r.38 | Numero del venditore/investitore **non segnato** come tale |
| 27 | "quasi un quarto degli stati ha fatto leggi" (r.166-167) | W2001 r.34 | Fonte: "have **advanced** legislation" = proposte avanzate, non per forza approvate |
| 28 | PermitFlow 54 M$, Accel (r.171) | W2007 r.24 | OK |
| 29 | Denver 4,6 M$ / 5 anni; 37% al primo giro (r.172, r.31) | W2006 r.66-68 | OK; 0,92 M$/anno (REV_W2_verifica.out) |
| 30 | Honolulu 3,4 → 1,4 cicli; 73 → 32,5 giorni (r.189-190) | W2006 r.84-85 | Numeri giusti. Ma: (a) solo case uni-bifamiliari (r.84); (b) li dicono "sia i funzionari sia CivCheck" (r.85), non "un ente pubblico, non il venditore" come scrive la scheda r.189; (c) 7,7 contro 23,5 correzioni è chi usa CivCheck contro chi no (auto-selezione); (d) nello stesso periodo Honolulu ha cambiato tutta la piattaforma (HNL Build, r.76-79) |
| 31 | Percentuali Honolulu (r.201) | REV_W2_verifica.out | -55,5% giorni, -58,8% cicli, -67,2% correzioni: OK |
| 32 | Seattle 87% / 92%, non adottato (r.190-191) | W2006 r.90-91 | OK |
| 33 | GreenLite "si fa pagare per progetto e misura ricavi recuperati = pagamento a risultato" (r.175-176) | W2028 r.199-200, r.176 | **Errato**: prezzo "per-project based on scope, jurisdiction mix and service level"; il calcolatore di ricavi ha valori "illustrative". Non è una percentuale del risparmio |
| 34 | GreenLite 45 vs 90+ giorni, 0,5 vs 3,2 giri, 998 giurisdizioni (r.185-186) | W2028 r.40, r.93, r.140-146, r.198 | OK, segnati come numeri del venditore |
| 35 | "Il livello di responsabilità è sempre umano" (r.37) | W2028 r.36 | OK |
| 36 | Normo.AI: 5.000 regolamenti, aggiornati ogni notte, "valutazione finale al tecnico" (r.173, r.181, r.211) | W2023 r.209, r.214 | Sono "regolamenti **urbanistici**" (r.214). E r.204-205: "allega i documenti da analizzare. Normo.AI studia il caso e prepara un elaborato": analizza già documenti di una pratica |
| 37 | Udine: AI solo su planimetrie (r.174, r.180) | W2022 r.130, r.156-163 | OK; uso per l'idoneità abitativa, non per l'istruttoria dei titoli |
| 38 | SUE "non legge il contenuto" (r.179-180) | RA013 r.551-552 | In parte: alcune Regioni già validano i dati in ingresso col catasto |
| 39 | Concorrente "EdilIA" (non nella scheda) | RA009 r.194 e corpo | Articolo del **1° aprile 2025** ("firma qualificata della CPU del server"): pesce d'aprile, **non** è un concorrente. Segnalato per evitare che un giro successivo lo usi |
| 40 | Calcolo condoni 7.500-42.000 persone (r.205) | W2_edilizia.out; REV_W2_verifica.out; _awk.out | Aritmetica giusta (awk: 7.576-42.424). Con la bozza al 31/12/2028: 2.250-12.600 persone |
| 41 | W2_edilizia.awk è "secondo modo indipendente" (r.206) | calcoli/W2_edilizia.awk r.5-8 | **No**: stessa formula (pratiche × ore / ore di 6 mesi) |
| 42 | MDR: 31.101 domande (r.60) | W2005 r.310-313 | OK |
| 43 | "Domande nuove" 8.462 e 3.271 (r.100) | W2005 r.334-337; serie r.383-405 (S#7 19.368, S#13 27.830*, S#19 31.101*) | Valori giusti, ma le "applications lodged" includono **le domande di modifica** di certificati esistenti (r.337): non sono tutte domande nuove |
| 44 | 6.060 QMS e 3.199 prodotto prima volta (r.60-61) | W2005 r.349-370 | OK |
| 45 | 4.897 FTE, +0,2% (r.61-62) | W2005 r.1332 | OK (MDR+IVDR insieme) |
| 46 | 13.619 clienti, 90% PMI (r.64, r.71) | W2005 r.544, r.575 | OK |
| 47 | 92% NB accetta nuovi clienti / vede rinvii (r.62, r.129) | W2005 r.608, r.747 | OK |
| 48 | Eurofins 7.140-39.900 €, 255-285 €/h (r.72, r.75) | W2031 r.45-62 | OK |
| 49 | TÜV Nord 7.200-45.600 €, 406,25 €/h, 2026/27 (r.73) | W2032 r.343, r.381-384 | OK |
| 50 | Johner 4.900 € come prezzo di mercato (r.86, r.102) | W2016 r.443, r.449, r.473, r.479 | È un **esperimento una tantum** di un consulente ("la pausa di Natale è il momento perfetto"), non il prezzo di un prodotto |
| 51 | Flinn "Series A" (r.73-74) | W2017 r.79, r.90 | La fonte dice "additional funding", non "Series A" |
| 52 | NB: 4.3, 4.4, 4.7, 4.8 non subappaltabili; niente pubblicità "più rapida" (r.50-52) | W2025 r.21, r.30 | OK |
| 53 | Riforma MDR 16/12/2025 "riduce il ruolo NB per IIa/IIb" (r.116) | W2033 r.61-73; W2034 r.144 | Fonti: tolta la validità di 5 anni, tempi massimi NB, dialogo strutturato, tecnologie consolidate, classi più basse "per alcuni dispositivi". "IIa/IIb" **non** compare: affermazione più forte della fonte |
| 54 | Metodi 1 e 2 MDR (r.101-108) | REV_W2_verifica.out | Aritmetica giusta (23-386 M; 799-1.273 M). Ma il metodo 2 implica 370-958 ore NB per domanda, contro 18-179 ore del listino: non è una verifica del metodo 1 (rilievo A1) |
| 55 | Penali FERC 1.000/2.000/2.500 $, 150 giorni (r.240-241) | W2008 r.183-184 | OK |
| 56 | 830 GW, 11.000 richieste (r.246) | W2019 r.44 | OK |
| 57 | 341 GW, 6.097 pratiche (r.247) | W2014 r.123-125 | OK; 55,9 MW/pratica |
| 58 | DSO: carenza personale, dati scadenti, calcoli manuali (r.33, r.242, r.245) | W2018 r.390-391, r.401, r.417 | OK |
| 59 | e-distribuzione 56% / 65%; E.ON; 50% (r.269-271) | W2018 r.1645-1648, r.965, r.1241 | OK |
| 60 | AWS 4×, -92%, ambiente esistente; Piq 5 M$, 10.000; PJM 60×; Archistar 30+ (r.258-265, r.172) | W2002 r.178, r.184, r.188; W2003 r.21, r.26; W2015 r.153, r.182; W2020 r.48 | OK |
| 61 | FV: 2,5 M casi FAERS, "4-8 ore", 15 giorni; Graph AI 13,3 M$ (r.296-298) | W2029 r.48-50, r.90, r.144; W2011 r.22, r.35, r.37 | 2,5 M, 15 giorni e 13,3 M$ OK. **"4-8 ore" no**: la fonte dice "**up to** eight hours" (r.90); il 4 non c'è; Graph AI dice ">3 ore" (r.35) |

Conteggio fonti della scheda (r.8-21): 28 lette + 1 parziale + 6 bloccate = 35 ID: corrisponde. Stati HTTP delle
bloccate verificati (W2004 429, W2010/W2010b 404, W2024 403, W2027 vuota, W2030 404).

---

## 2. Risposte alle domande sull'idea B

**Il silenzio-assenso vale davvero per il permesso di costruire?** Sì, art. 20 c.8 (Normattiva, RA001 r.555).
**Esclusioni:** (a) immobili con vincoli idrogeologici, ambientali, paesaggistici **o** culturali: si va in
conferenza di servizi, salvo assensi già acquisiti e validi (RA001 r.558-560); (b) domande "strutturalmente
inconfigurabili" (manca un elemento del c.1) e "giuridicamente inconfigurabili": permessi in deroga, piani casa,
proroghe, sanatorie (W2026 r.187, r.217); (c) parte dei TAR chiede anche la conformità sostanziale (W2026 r.184).
Dopo la formazione resta l'autotutela (W2026 r.190).

**Se la maggior parte delle pratiche è CILA/SCIA, dov'è il collo di bottiglia?** Il dato "la maggior parte è
CILA/SCIA" **non l'ho verificato con un numero**: non ho trovato una statistica nazionale per tipo di titolo; ISTAT
conta solo permessi e SCIA (ricerca web, non scaricata). Quello che è verificato è la legge: con CILA e SCIA non c'è
attesa del Comune (RA004 r.201-208; RA002 r.203); con la SCIA alternativa si aspettano 30 giorni (RA003 r.212).
Quindi per queste pratiche **il tempo dell'istruttore comunale non blocca già oggi**, senza alcun software.
I colli di bottiglia che restano, secondo le fonti:
- l'ente del vincolo (Soprintendenza): RA002 r.227, RA003 r.213-217, W2013;
- gli arretrati sui permessi, che esistono nonostante il silenzio-assenso: RA017 r.1716 (Lazio, 4.009 pratiche
  arretrate); cause: carenza di personale **e** "carenza documentale" delle istanze (RA018 r.70). Questo **sostiene**
  la parte "domanda completa" dell'idea, ma solo per i permessi di costruire;
- lo stato legittimo e l'accesso agli archivi (RA022 r.276, r.334; RA023 r.194, r.231-232): fascicoli vecchi di
  carta o irreperibili. **Quanto pesa non l'ho verificato** (solo testimonianze, nessun dato).

**I 3-4,2 milioni di condoni:** 4,2 M (più precisamente 4,261 M) è la stima Sogeea **del 2019** (W2021 r.53);
"circa 3 M oggi" è una stima del Sole 24 Ore, "incerta" (W2021 r.55-56). Sogeea non pubblica il metodo nelle fonti
lette; la cifra è usata da un partito come base degli emendamenti (RA006 r.31). Il condono è **una proposta**
(emendamento alla legge di bilancio 2027), non legge al 14/12/2026 per quanto ho trovato (RA007 r.43-45; RA008 r.98,
r.116). Le scadenze cambiano da una bozza all'altra (RA007 r.64-83).

**Chi paga in Italia e quanto:** la scheda non ha **nessun prezzo italiano** (r.174, r.208). Io ho trovato:
TeamSystem vende Normo.AI ai progettisti (W2023, prezzo non pubblicato); i comuni comprano software SUE con fondi
PNRR (determina di Firenze da 420.686,50 €, vista solo nel risultato di ricerca: RA019-RA021 **bloccate**, numero
non verificato); le Regioni pagano task force di esperti PNRR per gli arretrati (RA017). Nessun dato su quanto un
progettista o un cittadino pagherebbe per una pre-verifica. Come misurare il risparmio per una percentuale: nella
scheda manca. Proposta: per il progettista, numero di richieste di integrazione e giorni di sospensione (art. 20 c.5)
prima/dopo; per il comune, pratiche chiuse per ora di istruttore. Nessuno dei due è in euro diretti: la percentuale
"del risparmio verificato" è difficile da applicare a un comune (gara pubblica).

**Concorrenti italiani:** Normo.AI/TeamSystem (W2023); piattaforme SUE regionali e software house (RA013 r.390,
r.726; quote di mercato non verificate: RA015 bloccata); task force PNRR (RA017); ANCE con TeamSystem fa agenti AI
ma per gare e sicurezza, non per pratiche edilizie (RA012 r.18-19, r.33-59). Startup italiane AI di pre-istruttoria:
**non trovate** (una ricerca web, una tesi Polito su "ArcAi" non letta). Per la regola: un concorrente prova la
domanda, non scarta.

**È "stile OLIX"?** Vedi rilievo B1: per le pratiche nuove la "architettura alternativa" (la responsabilità al
progettista e il silenzio del Comune) **esiste già per legge**; il software ne è un aiuto, cioè uno strato sopra.

---

## 3. Rilievi

Severità: **alta** = cambia un verdetto; **media** = cambia un numero o un'affermazione che regge una caratteristica;
**bassa** = forma, fonte non nominata.

### Idea B (pratiche edilizie)

**B1 - alta. Il vantaggio "il tempo del Comune smette di bloccare" lo dà già la legge, non il prodotto.**
Scheda r.152-155, r.163-165, r.168-169, r.227-228. Prove: CILA e SCIA senza attesa (RA004 r.201-208, RA002 r.203);
silenzio-assenso sul permesso già in vigore (RA001 r.555); silenzio-assenso sulle sanatorie 36-bis già in vigore
(RA005 r.236). Per il Consiglio di Stato il silenzio si forma su una domanda con gli elementi essenziali **anche se
non conforme** (W2026 r.193): la soglia "strutturalmente completa" è bassa e un progettista la passa già.
Il negozio USA che la scheda copia (Private Plan Review: il privato sostituisce la città, W2001 r.34) in Italia
corrisponde a CILA/SCIA, che esistono da anni. Quindi le caratteristiche 2 e 3 per le pratiche nuove sono al massimo
"in parte" e "no", non "sì, in parte" e "in parte".
**Correzione:** riscrivere 2 e 3 dicendo che il vantaggio strutturale è già nella norma; il valore del prodotto è
ridurre il **rischio** (diniego, autotutela, reato del c.13, banche e notai) e le **integrazioni** sui permessi
(RA018 r.70), non togliere una dipendenza.

**B2 - alta. Per i condoni le bozze fanno scattare il silenzio-assenso anche su domande incomplete.**
Scheda r.158-160, r.203-206, r.224. Prove: W2021 r.64; RA007 r.91; RA008 r.126. Se resta così, il cittadino non ha
motivo di comprare una "domanda completa"; resta solo il Comune, che vuole **esaminare e negare** in tempo (W2021
r.65), cioè un altro prodotto (triage per il funzionario). Inoltre il silenzio dell'art. 20 c.8 non vale per le
sanatorie (W2026 r.187): il meccanismo citato a r.149 non c'entra coi condoni.
**Correzione:** separare B in due idee: B-progettisti (permessi nuovi) e B-comuni (triage condoni, solo se la legge
passa). Per B-comuni il cliente è il Comune, con fondi da trovare (RA006 r.86-88: proposta, non legge).

**B3 - alta. "Candidato forte" senza un solo dato che qualcuno in Italia paghi.**
Scheda r.170-174, r.208, r.227-229. La caratteristica 4 chiede "aziende che pagano già". Gli esempi pagati sono
negli USA (W2001, W2007, W2006) e si reggono su leggi USA (Private Plan Review, fondi federali W2006 r.56-60). Per la
regola di CLAUDE.md ("cosa vendiamo e a chi", poi ogni numero fuori riga si butta) i numeri USA provano la domanda
negli USA, non il mercato italiano. La scheda stessa dice "manca la prova che qualcuno in Italia paghi" (r.229).
**Correzione:** l'idea non cade (nessuna prova che sia sbagliata), ma l'esito giusto con le prove attuali è
**"debole, da verificare sul cliente italiano"**, non "forte".

**B4 - media. GreenLite non si fa pagare a risultato.** Scheda r.175-176, r.224. Prova: W2028 r.199-200 (prezzo per
progetto secondo perimetro e livello di servizio), r.176 (ricavi "illustrativi"). **Correzione:** "GreenLite usa i
ricavi recuperati come argomento di vendita; il prezzo è per progetto. Nessun esempio letto di pagamento a
percentuale". La caratteristica 5 scende a "in parte" o "non provata".

**B5 - media. Honolulu non è "misurato da un ente pubblico, non dal venditore".** Scheda r.189-190. Prove: W2006 r.85
(numeri dati da funzionari **e** CivCheck), r.84 (solo case uni-bifamiliari), r.76-79 (cambio di piattaforma nello
stesso periodo), r.85 (7,7 contro 23,5: utenti contro non utenti). **Correzione:** "dati comuni città+venditore, su
case piccole, con un cambio di piattaforma insieme: effetto del solo pre-controllo non isolato". Il dato più
indipendente è Seattle (r.90: -50% giorni di accettazione, -35% cicli) e la mediana Civil Beat (-40%, r.79), da citare
accanto.

**B6 - media. Calcolo condoni appeso a una bozza e "secondo modo" non indipendente.** Scheda r.203-206;
`W2_edilizia.py` r.16; `W2_edilizia.awk` r.5-8. La finestra di 6 mesi è una sola bozza; con quella MIT (31/12/2028)
servono 2.250-12.600 persone invece di 7.500-42.000 (REV_W2_verifica.out). Si assume che tutte le pratiche
pendenti vengano riattivate: non ci sono dati. L'awk rifà la stessa formula. **Correzione:** dare il calcolo per
ogni bozza, dire "tutte riattivate = ipotesi", e rifare in modo diverso (es. per giorni lavorativi, come in
REV_W2_verifica.awk, o dal basso per comune).

**B7 - media. Normo.AI analizza già documenti allegati.** Scheda r.181-182, r.192. Prova: W2023 r.204-205, r.220
(carica "checklist e archivi proprietari"). La regola severa ("aggiungere al software che il cliente usa già") qui
colpisce in parte: TeamSystem lo vende dentro la sua suite ai progettisti. **Correzione:** dirlo, e indicare cosa
servirebbe che Normo.AI non fa (non verificato: va provato).

**B8 - bassa.** c.8 citato solo per i vincoli paesaggistici (r.149-150; RA001 r.558: tutti i vincoli). "3 milioni"
senza dire che è del Sole 24 Ore (r.158-159; W2021 r.54-55). "Quasi 100 Fortune 500" non segnato come numero del
venditore (r.170-171; W2001 r.38). "Quasi un quarto degli stati ha fatto leggi" (r.166-167): la fonte dice
"advanced" (W2001 r.34). DDL paesaggio senza data (r.160-161; W2013: 17/02/2025).

**B9 - media. La "prova che decide" non decide la domanda principale.** Scheda r.215-218. Misura se l'agente prevede
le integrazioni, non chi paga. **Correzione:** aggiungere una prova gratuita sulla domanda: quante pratiche sono
permessi (non CILA/SCIA) e quante integrazioni/sospensioni hanno, da dati aperti dei comuni o dai monitoraggi PNRR
regionali (RA017, RA018); se esistono dati pubblici per tipo di titolo **non l'ho verificato**.

### Idea A (fascicolo MDR)

**A1 - media. I due metodi di mercato non sono due modi di contare la stessa cosa.** Scheda r.98-108;
`W2_mdr.py` r.19, r.33-35. Il metodo 2 (0,8-1,3 mld) implica 370-958 ore NB per ogni domanda nuova, contro 18-179
ore dei listini (REV_W2_verifica.out): non può confermare il metodo 1. E il 40% è un'ipotesi senza fonte. La scheda lo
ammette (r.106-108), ma allora il CLAUDE.md non è rispettato ("rifatto in un secondo modo indipendente"); anche
`W2_mdr.awk` rifà le stesse moltiplicazioni. **Correzione:** come secondo modo contare la stessa cosa da un'altra
fonte (es. certificati di prodotto rilasciati per anno dalla serie W2005 × listino), e togliere 0,8-1,3 mld dal testo
di mercato o chiamarlo "tetto, ipotesi 40%".

**A2 - media. "Domande nuove" comprende le modifiche.** Scheda r.100; W2005 r.337. Le modifiche costano meno
(Eurofins da 765 €, W2031 r.48): il metodo 1 col prezzo pieno del fascicolo è gonfiato per questa parte, sgonfiato
dal cambio di conteggio (W2005 r.432). **Correzione:** chiamarle "domande presentate (nuove + modifiche)".

**A3 - media. Johner 4.900 € non è un prezzo di mercato.** Scheda r.86, r.102-103. W2016 r.443, r.473, r.479:
esperimento di Natale fatto a mano dal consulente. **Correzione:** "16-42 M€ al prezzo di un esperimento di un
consulente; prezzo di un prodotto non verificato (W2010 bloccata)".

**A4 - bassa.** Flinn "Series A" (r.73-74): la fonte dice "additional funding" (W2017 r.90). Riforma "riduce il ruolo
NB per IIa/IIb" (r.116): non nelle fonti (W2033 r.61-73); scrivere quello che dicono.

### Idea C (studi di rete)

**C1 - bassa.** Tutti i numeri controllati tornano (controlli 55-60). "In Italia il blocco principale è la
saturazione virtuale" (r.274-275) viene solo dal motore di ricerca: è usato come conclusione, va segnato "non
verificato" anche nel testo dell'esito. Nessun rilievo che cambi il verdetto.

### Idea D (farmacovigilanza)

**D1 - media. "4-8 ore a caso" non è nella fonte.** Scheda r.296, r.301; `W2_fv.py` r.5. W2029 r.90 dice "fino a 8
ore" (massimo, e numero del venditore); W2011 r.35 dice "oltre 3 ore". Con 3 ore il valore scende a 225-450 M€
(REV_W2_verifica.out). **Correzione:** "fino a 8 ore (Capgemini), oltre 3 (Graph AI)" e calcolo con 3-8 ore.

**D2 - media. Il numero di mercato è fuori dalla riga "a chi".** Scheda r.293-294 (aziende medie), r.301 (tutti i
casi FAERS, di tutte le aziende, grandi comprese). Per CLAUDE.md va buttato o ristretto alle aziende medie.

### Generale

**G1 - media.** I file awk di W2_edilizia, W2_mdr e W2_fv rifanno le stesse formule: non sono "un secondo modo
indipendente" come dice la scheda r.21-22.

---

## 4. Verdetto per idea

- **A - fascicolo MDR:** l'esito "debole" regge. Da correggere A1-A4 (numeri e parole). Non pulita.
- **B - pratiche edilizie:** **l'esito "candidato forte" non regge sulle prove** (B1, B2, B3). L'idea **non cade**:
  non ho prove che sia sbagliata, e ci sono prove a favore (arretrati sui permessi RA017 r.1716; ritardi per carenza
  documentale RA018 r.70; concorrenti che provano la domanda). Proposta: esito "**debole, da riformulare**" in due
  parti (progettisti: meno integrazioni e rischio sui permessi; comuni: triage condoni solo se la legge passa), con la
  prova sul pagamento in Italia prima di tutto.
- **C - studi di rete:** l'esito "debole, quasi scartato" regge. Solo C1.
- **D - farmacovigilanza:** l'esito "debole" regge. Da correggere D1-D2.

## 5. Verdetto finale: **NON PULITO**

Motivo: tre rilievi alti sull'idea B (la classifica finale r.318 la mette prima), più rilievi medi su numeri che
reggono le caratteristiche (B4-B7, A1-A3, D1-D2) e secondi calcoli non indipendenti (G1).

## 6. Cosa non ho potuto verificare
- Quota nazionale di CILA / SCIA / permessi sul totale delle pratiche: nessuna statistica trovata.
- Se l'emendamento sul condono è stato approvato dopo il 9/12/2026 e in che forma: trovate solo notizie fino al
  9-10/12.
- Prezzo del software SUE pagato dai comuni (Firenze 420.686,50 €: solo dal motore di ricerca, RA019-RA021 bloccate).
- Quote di mercato dei fornitori SUE (RA015 bloccata).
- Quanto pesa l'accesso agli archivi (stato legittimo) nei tempi reali: solo testimonianze.
- Metodo Sogeea per i 4,2 M.
- Lettura del grafico W2005 sulla percentuale di fascicoli rinviati per NB: il testo estratto dal PDF è confuso.
