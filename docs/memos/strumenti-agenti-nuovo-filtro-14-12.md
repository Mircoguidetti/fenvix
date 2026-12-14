# Strumenti per agenti AI con il nuovo filtro di Mirko: cosa copiare e in quale angolo (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Nuovo filtro di Mirko (14/12, 14:06-14:16 UTC): (1) il mercato paga, con ricavi dimostrati; (2) il prodotto vero
  richiede mesi o anni, la versione base non conta; (3) il cliente non se lo fa in casa, anche perché mantenerlo è
  pesante, e la manutenzione è una difesa; (4) c'è un angolo servito male, con un modo diverso che non sia il prezzo,
  e si verifica chi c'è davvero dentro, con numeri. Regole del giro: `docs/ricerca-idee/istruzioni-giroZ-nuovo-filtro.md`.
- 4 ricercatori (istanze di Claude). Schede: `docs/ricerca-idee/temi/Z6-sandbox-agenti.md`, `Z7-gateway-agenti.md`,
  `Z8-review-codice-ai.md`, `Z9-osservabilita-sicurezza-agenti.md`. Pagine nuove lette per intero (dichiarate dai
  ricercatori): 45 + 36 + 58 + 47 = 186, tutte in `docs/ricerca-idee/fonti/` (ID `Z6xxx`-`Z9xxx`). Riusate le fonti
  del primo passaggio (`Z1xxx`-`Z5xxx`, memo `docs/memos/strumenti-agenti-copia-14-12.md`).
- Dopo le schede ho scaricato e letto per intero io 2 pagine di Langfuse (`Z5003` partner, `Z5004` enterprise) per
  contare chi c'è nell'angolo 1, la pagina di ClickHouse Private (`Z5006`) e la pagina dei clienti di Langfuse
  (`Z5005`, letta dopo il giro 4 del revisore).
- Le frasi su cui poggia il verdetto le ho rilette io nelle fonti: Z9008 r.13, Z9027 r.47, Z9047 r.40-51, Z9020 r.16,
  Z9026 r.113-115, Z9031 r.21-22, Z9017 r.450-451, Z5003 (tutta), Z5004 (tutta), Z4001 r.21, Z8012 r.30-37, Z8017
  r.35-36, Z6001 r.39-41, G2005 r.34, Z6047 r.79, Z7048 r.422-424, E046 r.48.
- Calcoli: `docs/ricerca-idee/calcoli/Z6_*`, `Z7_*`, `Z8_*`, `Z9_*`, in Python e rifatti in awk (i ricercatori
  dichiarano numeri uguali nei due modi).

**NON verificato:**
- Quanto spendono oggi banche, assicurazioni, sanità e PA europee per gestire in casa questi strumenti (ore di
  persone, contratti): nessuna pagina letta lo dà. È il buco principale di tutte le coppie.
- Le ore di manutenzione di un Langfuse installato in casa: Langfuse dice solo che "operating it is not" gratis
  [Z9047 r.51].
- I ricavi di Langfuse, Braintrust, Qodo, Greptile; quante aziende usano Azure DevOps Server.
- L'ARR di Arize (circa 40 M$) è dedotto dalla guida di Dynatrace, non dichiarato [`Z9_calcoli.out` §1].
- Se ClickHouse, Inc. (che possiede Langfuse) è soggetta al CLOUD Act.
- Nessun cliente contattato (escluso da Mirko). Nessuna prova pratica.

**Cosa vendiamo e a chi (una riga, coppia 1):** la gestione di uno strumento open source di osservabilità e
valutazione degli agenti (Langfuse o Phoenix) installato nei server del cliente (installazione, aggiornamenti e
migrazioni, backup, dimensionamento del database, registro per i revisori), a banche, assicurazioni, sanità e PA
europee che non possono mandare i dati dei loro agenti in un cloud esterno. Ogni numero fuori da questa riga non conta.

## Risposta breve

Con il nuovo filtro **tre coppie passano i punti 1-3 e il punto 4 a metà, tutte con lo stesso buco**: nessuna fonte
dice quanto spendono oggi quei clienti. La 1 ha questo angolo: **i leader vendono la licenza per installare
il prodotto in casa, ma la gestione resta al cliente**; lì la difesa è proprio la manutenzione che chiede Mirko.

| # | Prodotto da copiare (punto 1) | Anni per il prodotto vero (2) | Perché non se lo fanno in casa (3) | Angolo e chi c'è dentro (4) |
|---|---|---|---|---|
| 1 | **Osservabilità e valutazione degli agenti.** Dynatrace ha comprato Arize per 915 M$ [Z9008 r.13] (ARR di Arize circa 40 M$, dedotto [`Z9_calcoli.out` §1]) | Da 23-36 a 100 mesi tra i leader dell'osservabilità, mediana 56 con un valore per azienda e senza Noma (che è sicurezza), sia contando Langfuse a 23 sia a 36 mesi; 36 nel calcolo, che conta Langfuse tre volte [`Z9_calcoli.out` §2]; Langfuse ha avuto tre architetture in tre anni, cioè due cambi [Z9019; Z9] | Langfuse stesso: "The software is free under the MIT license; operating it is not"; "ClickHouse needs an owner" [Z9047 r.45, r.51]. Le patch della versione 3 finiscono a fine gennaio 2027 e la 4 rompe le vecchie SDK [Z9020 r.16, r.29]. **Contro:** "Adding Langfuse to a well-run Kubernetes and data setup costs little extra" [Z9047 r.52]; il policlinico universitario di Lipsia fa girare la sua piattaforma di IA tutta nel proprio centro dati [Z9043 r.77] (non è scritto se con Langfuse) | **Installazione gestita nei server propri (non cloud pubblico) del cliente regolato europeo.** Nel cloud del cliente la parte più pesante è già gestita: ClickHouse BYOC gestisce il database nell'account cloud del cliente, mentre i container di Langfuse restano "operated by you" [Z9047 r.45, r.61]; LangSmith ha un piano dati nel VPC del cliente [Z9053 r.26]. Nei server propri: Langfuse "does not operate installations on customer infrastructure" [Z9027 r.47]; il supporto in casa si compra solo insieme a ClickHouse [Z9026 r.113-115]. Gli altri leader vendono la versione in casa, ma come licenza: Arize AX self-hosted e Phoenix "locally in a VPC or on-prem" con un documento per le banche che mappa DORA [Z9034 r.65, r.99, r.150]; LangSmith self-hosted "priced at a premium" per finanza e sanità; LangChain ha 47 ingegneri e 13 architetti "helping customers implement AI" [Z9012 r.114-116] (aiuto a costruire, non gestione delle installazioni: non è scritto). Langfuse ha anche un piano "Government" per Stato e settori regolati, a licenza; il listino lo dà air-gapped [Z9026 r.121-128], la pagina enterprise dice che il funzionamento air-gapped e la sua documentazione sono "in progress" [Z5004 r.120]: le due pagine non dicono la stessa cosa. Quanti clienti regolati europei hanno server propri e non il cloud: non trovato. Nell'angolo ci sono anche Principled Intelligence (Roma, fondata nel 2025, 1,85 M€ raccolti, piloti in banche, assicurazioni e PA; fa governo degli agenti, non osservabilità gestita) [Z9038 r.47-48, r.61]. Partner approvati di Langfuse: 3, nessuno in Europa (Giappone, Nord America) [Z5003]. Datadog "cloud prem": a maggio 2026 non era ancora disponibile (lo dice un analista nella call, Datadog non smentisce) [Z9017 r.450-451]; oggi non verificato. LangSmith e Braintrust in casa solo nel piano Enterprise [Z9]. Clienti europei regolati di Langfuse: DKB, Trade Republic, Merck, SumUp [Z5004]; Trade Republic (banca tedesca) lo usa "Self-hosted" [Z5005 r.445-446], e lo gestisce da sola: è insieme la prova che l'angolo esiste e un caso di "fatto in casa" (come Monzo per la sandbox). Altri che lo installano e gestiscono da soli: Ramp, HP su AWS EKS, freee, Cybozu [Z5005 r.51, r.250, r.226, r.178]. Se Trade Republic usi server propri o un suo cloud non è scritto. ClickHouse Private, l'offerta in casa del proprietario di Langfuse, è solo per chi ha più di 2 TB di memoria, e "Customers are responsible for managing all infrastructure" [Z5006] |
| 2 | **Review del codice con AI.** CodeRabbit: oltre 100 M$ di ARR, detto dall'azienda [Z4001 r.21] | CodeRabbit 3,5-3,8 anni per arrivare a 100 M$; Qodo 3-4 anni per girare dentro la rete del cliente [Z8] | Cloudflare spende circa 156.000 $ in 30 giorni di soli modelli per la sua review fatta in casa [Z8]. Contro: Uber, Cloudflare, Snap, HubSpot se la fanno da soli [Z8] | **Azure DevOps Server in rete chiusa.** La review di Copilot c'è solo su Azure DevOps Services, il cloud [Z8012 r.30-37]; Greptile non lo nomina [Z8066]; CodeRabbit si collega dal suo cloud e per le reti private chiede di contattare il supporto [Z8017 r.35-36]; **ma CodeRabbit self-hosted gira nella rete del cliente, anche per Git "that have no public endpoint", su "Azure DevOps" (se anche Server non è scritto), solo da 500 posti in su** [Z4021 r.20, r.25, r.43-47]; Qodo: fonti in contraddizione [Z8]. Quindi l'angolo libero è più stretto: **reti chiuse con Azure DevOps Server e meno di 500 sviluppatori**, dove però arrivano Qodo e PR-Agent [Z8] (Greptile non supporta Azure DevOps [Z8066 r.162]). Numero di clienti di Azure DevOps Server: non trovato |
| 3 | **Gateway dei modelli.** LiteLLM: oltre 25 M$ di ARR, detto dall'azienda [E046 r.48] | I leader 34-41 mesi; LiteLLM pubblica ancora 25 versioni dal 1 al 13 dicembre [Z7] | Un team ha tolto il suo gateway fatto in casa: "maintaining it was becoming a full-time job" [Z7002 r.459]; i fornitori ritirano i modelli con 2 settimane-6 mesi di preavviso [Z7]. Contro: Uber e CSE se lo fanno da soli [Z7] | **Banche e assicurazioni UE con la "prova di uscita" chiesta da DORA.** Un cambio di modello nel gateway "proves the plumbing", non che il modello di riserva faccia lo stesso lavoro [Z7048 r.422-424] (lo scrive Particula, che vende il servizio). Dentro solo 2 nomi piccoli: Swfte (ricavi non trovati) e Particula [Z7] |

**Perché quest'ordine (deciso da Claude, da rivedere), con il punto 4 contato allo stesso modo:**
- **1:** nei server propri del cliente un solo gestore trovato, generico: Elestio (Dublino) gestisce Langfuse anche su
  VM "on-premise" del cliente, "backed up, updated and secured", da 16 $ al mese, con ISO 27001 e SOC2 [Z5007 r.87,
  r.108-114, r.243-248, r.317] (trovato dal revisore esterno al giro 5). Specializzati per clienti regolati (registro
  per i revisori, ClickHouse grande, reti chiuse): nessuno trovato. Langfuse non gestisce [Z9027 r.47], ClickHouse
  Private lascia la gestione al cliente [Z5006], gli altri vendono licenze. Il
  produttore ha un programma partner (dentro quello di ClickHouse) con registrazione delle trattative e "field
  collaboration", e nessun partner in Europa [Z5003]. Debolezze al punto 3: per chi ha già Kubernetes ben gestito
  costa poco [Z9047 r.52], e Trade Republic se lo gestisce da sola [Z5005 r.445-446].
- **2:** angolo stretto (sotto i 500 sviluppatori, rete chiusa, Azure DevOps Server), con 3 prodotti che ci arrivano
  (Qodo, PR-Agent) ma nessuno che lo gestisce per il cliente provato; numero di clienti non trovato.
- **3:** nell'angolo solo 2 nomi piccoli, ma il bisogno lo scrive chi vende il servizio (Particula).
- **Sandbox sotto le tre:** nel suo angolo Northflank gestisce già con un prodotto.

**Il modo diverso (non il prezzo), coppia 1:** Langfuse vende il cloud o la licenza; Datadog vende il suo cloud. Noi
saremmo quelli che **tengono in vita l'installazione dentro casa tua**: aggiornamenti e migrazioni (come la 3 → 4 di
adesso), ClickHouse dimensionato e salvato, e il registro delle prove per il revisore (AI Act; ISO 42001 citata nelle
linee guida AgID adottate il 9/11/2026 [Z9048]). Il codice è open source: il valore è la manutenzione, ed è la difesa.

**Le domande che mi sono fatto da solo (coppia 1):**
- *Chi c'è già?* Langfuse/ClickHouse (licenza, non gestione), 3 partner fuori Europa, Arize e LangSmith con versioni
  in casa a licenza (LangChain con 60 persone che aiutano i clienti), Braintrust solo Enterprise, Datadog in arrivo,
  Principled Intelligence in Italia. Gestori europei: Elestio, generico, da 16 $ al mese, anche su VM on-premise [Z5007];
  integratori specializzati per clienti regolati: cercati (2 ricerche e la pagina partner), non trovati.
- *Chi paga e quanto?* Non trovato: è il buco. Unico indizio vicino: ISTAT ha comprato Dynatrace per 924.490,88 €
  [Z4048 r.117-119].
- *Perché Langfuse non lo fa?* Lo scrive: non opera installazioni dei clienti [Z9027 r.47]; i servizi gestiti
  "multi-tenant" o OEM richiedono il suo permesso caso per caso; per un solo cliente i partner "may help with a single-tenant Langfuse deployment" [Z5003 r.80-82] (che non serva un permesso è una mia deduzione).
- *Cosa lo chiude?* ClickHouse che vende la gestione in casa (oggi "Private" la lascia al cliente e solo sopra 2 TB di
  memoria, con "onboarding capacity is limited" [Z5006]);
  Datadog cloud prem disponibile; i clienti che accettano il cloud europeo di Langfuse [Z9027].
- *È solo un servizio di persone?* Rischio vero: se ogni cliente vuole lavoro a mano, è consulenza. Il prodotto è
  il software che fa aggiornamenti, migrazioni e controlli da solo nei server del cliente (lo costruisce Claude).
- *Si paga a percentuale del risparmio?* Il risparmio sono le ore di ingegneri non spese a mantenerlo: misurabile solo
  se il cliente le conta prima. Il modello di prezzo lo decide Mirko.

**Le altre coppie, e perché sono sotto:**
- **Sandbox per agenti + centro dati del cliente europeo regolato.** Passa 1-3: E2B circa 120 M$ dichiarati [G2005
  r.34]; StackAI (startup) non poteva permettersi 5-6 ingegneri per mantenerla [Z6024 r.29]. Al punto 4 è sotto la 3:
  Northflank gestisce già con un prodotto, anche air-gapped [Z6046 r.86, r.223]; ci sono VirtusLab (self-hosted, senza
  gestione del venditore) [Z6044 r.72-74] e NVIDIA OpenShell, open source, che Red Hat sta validando [Z6035 r.73; Z6019
  r.324]; la banca Monzo se l'è fatta da sola, prima versione in circa 3 settimane [Z6043 r.93-94]. Le pagine su
  Daytona e Northflank sono del blog di Northflank [Z6018, Z6046].
- **Osservabilità + PA italiana (ACN QC2) e + Stato francese (SecNumCloud):** varianti della coppia 1 [Z9 r.325-330].
  ACN: dentro c'è già Dynatrace, qualificata QC1 il 23/10/2025 per i soli dati ordinari, prima dell'acquisto di Arize
  [Z9031 r.8, r.35], più Almawave e Principled Intelligence. SecNumCloud: la regola esclude le aziende con casa madre
  americana [Z3026 r.262], ma a noi servono 18-30 mesi e NumSpot sta già qualificando "observabilité et IA" [Z3051
  r.45]. Sono sotto perché aggiungono una qualifica lunga sopra lo stesso angolo della coppia 1.
- **Gateway + PA italiana (ACN), dati in UE, installazione in casa, costi per reparto:** angoli pieni (13 nomi per i
  dati in UE, 8 per l'installazione in casa, Red Hat lo regala dentro OpenShift AI) [Z7].
- **Sicurezza degli agenti (Zenity, Noma, Lakera):** il mercato paga, ma nessuna prova di manutenzione pesante per il
  cliente e banche ed Europa già servite (Giskard, NeuralTrust, Zenity, Arize) [Z9].
- **Review del codice + GitLab self-managed:** angolo affollato (GitLab Duo, CodeRabbit, Greptile, Qodo,
  Privatemode) [Z8]. **+ Gerrit:** Qodo e GerritForge già dentro dal 2026 [Z8].
- **Sandbox gestita da un'azienda europea:** dentro Mistral con Koyeb; bisogno scritto solo da chi vende [Z6].

**Cosa insegna:** con il nuovo filtro il mercato degli strumenti per agenti non è chiuso: i leader fanno soldi veri e
il prodotto vero richiede anni. Quello che i leader servono peggio è **la gestione dentro i server di chi non può
usare il loro cloud**: vendono la licenza per installare in casa, non la manutenzione. La coppia 1 è il punto d'ingresso con più prove; sandbox e gateway potrebbero venire dopo,
per gli stessi clienti.

## Cosa decide

**Verifiche gratis (ricerca, nessuna spesa):**
1. Integratori europei che già gestiscono Langfuse o Phoenix in casa dei clienti (elenco House Mates di ClickHouse,
   casi cliente di DKB, Trade Republic, Merck).
2. Gare e capitolati europei e italiani per "osservabilità IA" installata in casa (Consip "Soluzioni integrate per
   l'IA", bando previsto nel IV trimestre 2026 [Z9050]).
3. Le ore di manutenzione dichiarate da chi gestisce Langfuse in casa (blog tecnici, discussioni su GitHub).

**KILL/CONTINUE (proposta, le soglie le decide Mirko):** la coppia 1 continua se entro il 31/1/2027 si trovano almeno
3 organizzazioni europee regolate che usano Langfuse o Phoenix installato su server propri (oggi due
candidate: Trade Republic, "Self-hosted" [Z5005 r.445-446], e G-Research, Londra, che contribuisce al Langfuse
self-hosted [Z5005 r.237-238]; per tutte e due non si sa se su server propri, per G-Research neanche se è regolata) e almeno una spesa pubblica (gara o
contratto) per gestirlo, e se nessun gestore europeo lo vende già con quello che chiedono i revisori (Elestio lo gestisce,
ma generico [Z5007]). Altrimenti si guarda la
coppia 2 con la stessa prova (numero di clienti di Azure DevOps Server e chi paga la review in rete chiusa).

**Attenzione:** tutte e tre le coppie sono fuori dall'idea attiva (`fenvixd`). Cambiare idea è una decisione di
Mirko. Blacksmith (runner CI) è in un altro thread e non è rifatto qui.

## Revisione

- Metodo: gstack `office-hours` (registro in `docs/ricerca-idee/istruzioni-giroZ-nuovo-filtro.md`).
- Memo: gstack `plan-ceo-review`, HOLD SCOPE, solo strategia (registro in
  `docs/ricerca-idee/temi/Z-nuovo-filtro-revisione-ceo.md`): 2 medi, corretti.
- Revisore esterno (istanza nuova di Claude a ogni giro, solo file e domanda; Codex non installato), rilievi
  critici/alti/medi/bassi:
  - giro 1: 0/2/3/2. Gateway DORA messo sotto con un buco che avevano anche le altre; Arize in casa non contato.
    Corretti.
  - giro 2: 0/2/1/2. ClickHouse BYOC non contato; "Contro" di Langfuse (costa poco con Kubernetes già pronto) omesso.
    Corretti.
  - giro 3: 0/0/4/3, **pulito**. Medi: LangChain "aiuta a implementare", non gestisce; prova del punto 3 della sandbox
    fuori dall'angolo (Monzo); motivo sbagliato per la coppia 2; pochi numeri sui concorrenti. Corretti.
  - giro 4 (sulle correzioni): 0/1/2/2. Alto: Trade Republic usa Langfuse "Self-hosted" [Z5005], non letto. Medi:
    sandbox sopra il gateway con un criterio fuori dal filtro; CodeRabbit self-hosted per Azure DevOps non contato.
    Corretti (sandbox spostata sotto, gateway coppia 3, angolo 2 ristretto sotto i 500 sviluppatori).
  - giro 5 (sulle correzioni): 0/1/2/1, **non pulito**. Alto: Elestio gestisce Langfuse anche su VM on-premise
    [Z5007]. Medi: Greptile non supporta Azure DevOps; varianti ACN e SecNumCloud cadute dal memo. Basso: G-Research.
    Corretti dopo il giro 5, **non riletti da un revisore**.
- **Esito:** 5 giri, l'ultimo non pulito. Per la regola di CLAUDE.md mi fermo e lo dico a Mirco. Il rilievo che pesa:
  l'angolo della coppia 1 non è vuoto (Elestio, generico, 16 $ al mese); resta da provare che i clienti regolati
  vogliano qualcosa di più di un gestore generico.
