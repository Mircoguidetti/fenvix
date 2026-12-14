# U3 — Dipendenze care e "pedaggi" (giro OLIX da zero, 14/12/2026)

Ricercatore: Claude (sotto-sessione). Metodo: `istruzioni-ricercatori.md` + `istruzioni-giro-olix-da-zero.md`.
Non ho letto memo, registro o altre schede.

## Fonti

**Lette per intero (20):** U3001-splunk-faq, U3002-cribl-300m, U3003-s1-observo, U3004-sentinel-lake-ga,
U3005-sentinel-billing, U3006-splunk-pricing-shift, U3008-paddle-ios-ext, U3009-rc-iap-vs-web,
U3010-appcharge-58m, U3011-appcharge-26m, U3012-scotusblog-apple, U3013-macrumors-feefight,
U3016-nhs-passkeys, U3017-yahoojp-passkeys, U3018-corbado-enterprise, U3019-fido-vicroads,
U3020-snowflake-datometry, U3023-vmware-72core, U3027-aiven-kip1150, U3028-confluent-warpstream.
(U3020 e U3023 riletti dalla prima all'ultima riga con `sed -n` il 14/12, dopo la revisione.)

**Lette in parte (4):** U3015-twilio-verify-price, U3021-ms-ora2pg-ai, U3022-aws-plsql-claude,
U3030-sqlserver-airbyte: righe filtrate con `awk 'length>N'`, quindi non lette per intero come chiede il metodo
(corretto dopo il rilievo U3-2; prima erano contate tra le "lette per intero", e il totale era 24).
**Fonti nuove (14/12, lette in parte):** U5021 (Plivo Verify, prezzi), U5023 (Twilio, prezzi SMS USA e sovrapprezzi
operatori). **Bloccata:** U5022 (Vonage Verify, 403).

**Bloccate (6):** U3007 e U3026 (courthousenews, HTTP 403), U3014 (Twilio support, aumento tariffe T-Mobile
gennaio 2026, 403), U3024 (brentozar, 403), U3025 (gamesbeat Appcharge 1 miliardo, 403), U3029 (PDF listino
SQL Server 2025, 403). Per lo stesso fatto ho usato altre fonti dove possibile (U3012/U3013 per lo stato legale
Apple, U3030 per i prezzi SQL Server); l'aumento T-Mobile resta **non verificato**.

**Calcoli:** `docs/ricerca-idee/calcoli/U3_sms_passkey_v2.py/.awk` (ricalcolo dopo la revisione, sostituisce i
numeri di `U3_sms_passkey`), `U3_sms_passkey.py/.awk`, `U3_appstore_web.py/.awk`,
`U3_licenze_core.py/.awk` (con file `.out` e `_awk.out`). I due metodi danno gli stessi numeri (differenza NHS
0,0167 vs 0,0160 GBP perché uno usa la formula della rampa e l'altro la somma mese per mese).

## Risultato in breve

Sei pedaggi studiati. Nessun **candidato forte**. Due **candidati deboli** (C: pedaggio SMS → passkey; D: licenze
per core dei database → PostgreSQL con prova di equivalenza). Quattro **scartati** con prove (A: ingest SIEM;
B: 30% App Store; E: VMware 72 core; F: traffico tra zone di Kafka). Il motivo ricorrente: dove il pedaggio è
grosso, nel 2025-2026 il venditore stesso o il progetto open source ha già aggiunto l'alternativa **come
configurazione** (Splunk, Sentinel, RevenueCat, Apache Kafka), oppure un'azienda finanziata l'ha già fatto ed è
stata comprata (WarpStream, Observo, Datometry).

---

## Idea A — Pedaggio "per GB ingerito" dei SIEM/log (Splunk, Sentinel)

**Cosa vendiamo e a chi:** un livello che tiene i log nello storage del cliente e manda al SIEM solo quello che
serve, a team sicurezza di aziende medio-grandi che pagano il SIEM a GB; pagati a % del risparmio in bolletta.

**Avvocato del diavolo.** Il pedaggio esiste ma i venditori lo stanno smontando da soli:
- Splunk (set. 2026) lancia "activity-based pricing" con Machine Data Lake: non serve più indicizzare tutto
  all'ingresso, si paga quando si cerca; obiettivo dichiarato "aggiungere uno zero ai dati a costo uguale"
  [fonte: U3006]. La pagina prezzi Splunk offre già Ingest/Edge Processor per filtrare prima e Federated Search
  per cercare i dati "dove stanno" (S3) [fonte: U3001].
- Microsoft Sentinel: data lake GA dal 30/09/2025 [fonte: U3004]; le tabelle "with retention set to data lake tier only" si
  pagano al livello economico [fonte: U3005 r.124] (il percorso di menu che scrivevo prima non è nella fonte). È una **configurazione**.
- Il mercato "pipeline davanti al SIEM" è già preso: Cribl oltre 300 M$ di ARR nel 2025, ~50% delle Fortune 100
  [fonte: U3002, numeri del venditore]; SentinelOne compra Observo AI per ~225 M$ [fonte: U3003].

**Difensore.** Il dolore è vero: l'analista di Moor Insights scrive che i clienti di Splunk "sono ancora
preoccupati per i costi in crescita" [fonte: U3006 r.104] (non è Splunk a dirlo: corretto). Datadog non l'ho studiato: lì il pedaggio potrebbe restare (non verificato).

**5 caratteristiche OLIX:** 1 collo di bottiglia: in parte (costo, non scarsità) [U3006]; 2 architettura
diversa: in parte (separare storage e analisi) ma ormai dentro i prodotti [U3004, U3006]; 3 vantaggio strutturale:
no, il venditore lo offre; 4 mercato grande: sì [U3002]; 5 nuova economia: no.

**Regola severa:** **non passa.** Sentinel: un'impostazione per tabella [U3005]; Splunk: modello di prezzo e
processori già nel prodotto [U3001, U3006].

(1) Cribl, Observo (SentinelOne), Splunk Edge Processor, Sentinel data lake [U3001-U3004]. (2) Sì, con gli strumenti
del venditore [U3005]. (3) Calcolo non fatto: prezzo per GB del livello Analytics di Sentinel non letto su pagina
ufficiale. (4) No: lo rifà il venditore stesso.

**Prova che decide:** nessuna utile. **Esito: scartato** (per Splunk e Sentinel, con prove U3001/U3005/U3006).
Datadog: non verificato.

---

## Idea B — Commissione App Store 15-30% → pagamento sul web

**Cosa vendiamo e a chi:** pagamento web con ritorno nell'app per app iOS USA che pagano il 30%; pagati a % del
ricavo netto in più.

**Avvocato del diavolo.**
- Il risparmio **non è automatico**. RevenueCat ha misurato su una sua app (Dipsea, ~12.500 utenti USA): con solo
  web il ricavo lordo per utente è il 70% di quello IAP; netto dopo commissioni il web dà 6 centesimi in meno per
  dollaro [fonte: U3009]. Il mio calcolo indipendente conferma: il web pareggia solo se il ricavo lordo/utente web
  è almeno **74,5%** di quello IAP (con Apple al 30%) o **90,4%** (Apple al 15%); osservato **70,1%**
  [`U3_appstore_web.out`, dati U3009].
- Legge incerta: Apple non incassa sui link dal 4/2025, ma la Corte Suprema ha accettato di rivedere l'oltraggio e
  il tribunale deve ancora fissare una commissione "ragionevole" [fonte: U3013; U3012: stay negato il 13/08/2026].
- Già venduto da molti e come configurazione: RevenueCat "Web Purchase Button" attivo per tutte le app iOS USA
  [fonte: U3009]; Paddle [fonte: U3008]; Appcharge 89 M$ raccolti, >100 giochi, >500 M$ di transazioni
  [fonte: U3010; U3011 serie A 26 M$ con Supercell].

**Difensore.** Paddle dichiara +15-24% di incasso netto e +10-17% di LTV sui suoi clienti [fonte: U3008, numeri del
venditore]; Appcharge cresce 14x in un anno [fonte: U3010]. La domanda c'è.

**5 caratteristiche:** 1 sì (30% su un mercato IAP USA di 52 G$, numero RevenueCat [U3009]); 2 no (è un percorso di
pagamento permesso da un giudice, non un'architettura); 3 in parte (dipende dalla sentenza); 4 sì; 5 no.

**Regola severa:** **non passa**: è un'opzione dentro RevenueCat/Paddle che i clienti usano già [U3008, U3009].

(1) RevenueCat, Paddle, Appcharge, Stash, Xsolla, Aghanim (ultimi tre solo da risultati di ricerca, non letti).
(2) Sì, con un clic in RevenueCat [U3009]. (3) Vedi calcolo: il valore va misurato con A/B, può essere negativo.
(4) No.

**Esito: scartato** (architettura no, regola severa no, risparmio misurato negativo in un caso [U3009]).

---

## Idea C — Pedaggio SMS OTP → passkey (candidato debole; più basso dopo la revisione)

**Cosa vendiamo e a chi:** un livello "passkey-first" che si mette sopra il login esistente e sposta i login da
SMS OTP a passkey, per aziende B2C con ≥1 milione di OTP al mese; pilot fisso, poi % delle fatture SMS in meno.

**Il pedaggio (corretto dopo il rilievo U3-1).** Twilio Verify: 0,05 $ per verifica riuscita + 0,0083 $ per SMS
USA; i tentativi SMS si pagano anche se l'utente non finisce [fonte: U3015 r.409-410, r.439, r.468-469]. L'85,8% è la
**tariffa della piattaforma Verify** (uguale per email, voce, push, TOTP [U3015 r.447-457]), non il costo
dell'operatore. Tre costi per OTP [`U3_sms_passkey_v2.out`]:
- A) Twilio Verify SMS: 0,0583 $ → 1 M OTP/mese = 699.600 $/anno; con i sovrapprezzi operatore, che Twilio dice di
  mettere a budget **a parte** [U3015 r.489], 0,0627 $ (A/B = 4,9) [`U3_corbado_giro2.out`];
- B) **stima** solo SMS + sovrapprezzo operatore: 0,0083 $ (prezzo Twilio, usato anche per chi passa ad altri
  fornitori: il loro prezzo SMS USA non verificato) [U5023 r.441] + media semplice, non pesata per operatore, dei
  sovrapprezzi long code USA 0,0044 $ [U5023 r.589-608] = 0,0127 $ → 152.880 $/anno;
- C) solo SMS: 0,0083 $ → 99.600 $/anno.
**Quale paga il cliente se cambia:** chi lascia Verify per un fornitore senza tariffa di verifica paga B (Plivo:
"$0 Verification fee", protezione frodi inclusa [U5021 r.52-55]; il prezzo SMS USA di Plivo non era nella pagina
scaricata: non verificato). Lo può fare **senza passkey**: quindi il valore che dipende da noi va calcolato su B, non
su A. Chi sposta i login su passkey dentro Twilio Verify ("Pilot program" [U3015 r.479]) potrebbe pagare ancora la
base 0,05 $ (prezzo pilota non pubblico: non verificato). I sovrapprezzi **non** sono inclusi nello 0,0083 di Verify
(chiuso, rilievo G2-U3-2: U3015 r.489); il valore che dipende da noi (base B) non cambia. L'aumento T-Mobile 2026 resta **non verificato** (U3014 bloccata).

**L'architettura diversa.** La passkey è una firma fatta dal telefono dell'utente: niente messaggio, niente
operatore, quindi il pedaggio per messaggio sparisce per quei login. Prove che funziona e fa risparmiare:
- NHS England: 6,7 M passkey create, 6 M login passkey/mese, fino a **1,2 M£ risparmiati** in OTP, login da 43 a 5
  secondi [fonte: U3016].
- Yahoo! JAPAN: 11% dei login con passkey (18% su smartphone), "calo significativo" dei costi SMS [fonte: U3017].
- VicRoads con Corbado: attivazione fino all'80% su mobile, 30% dei login con passkey dopo 7 settimane
  [fonte: U3019, caso scritto con il venditore].

**Avvocato del diavolo.**
- La tecnologia è facile e aperta: NHS dice "l'implementazione tecnica di WebAuthn è stata semplice, la sfida è
  la UX" [fonte: U3016]. Un cliente con Claude se la rifà.
- Il risparmio per login è piccolo: NHS ≈ **0,016 £ per login** [deduzione, `U3_sms_passkey.out`, ipotesi rampa
  lineare]. Sotto 1 M OTP/mese la nostra quota (20% del risparmio incrementale) vale pochi migliaia di $/anno.
- Gli incumbenti entrano: Twilio elenca "Passkeys: Pilot program" dentro Verify [fonte: U3015]. Che Cognito, Auth0,
  Okta abbiano le passkey come configurazione è **non verificato** in questo giro (non ho letto le loro pagine).
- Concorrente già specializzato: Corbado (clienti dichiarati Rakuten, Oracle, Klarna, UBS, VicRoads)
  [fonte: U3018, U3019]; soldi raccolti **non trovati**.
- L'SMS resta come riserva: NHS tiene password+SMS per non escludere nessuno [fonte: U3016]. Il pedaggio cala,
  non si azzera.

**Difensore.**
- Il valore non è la passkey ma **quanti la usano**. Corbado stesso scrive: fai-da-te 5-10% di adozione, 5-10% di
  login con passkey e 5-10% di risparmio SMS; con loro 50-80% di adozione, 60-90% di login con passkey e 60-90% di
  risparmio [fonte: U3018 r.76-87, **numeri del venditore**]. Yahoo
  mostra che piccoli cambi di testo spostano molto: su Windows il clic su "Registra" passa da 25,6% a 41,0%
  [fonte: U3017]; NHS: l'autofill (Conditional UI) fa crescere l'uso di 1,7x [fonte: U3016]. Questo è lavoro di
  prodotto/esperimenti, adatto a un fondatore con Claude.
- Il risparmio **si misura bene**: numero di SMS in fattura prima/dopo, con gruppo di controllo. È il caso più
  pulito del giro per farsi pagare a percentuale.
- Con 1 M OTP/mese, valore che dipende da noi (costo B, quota 20%) [`U3_sms_passkey_v2.out`, rifatto in awk
  `U3_sms_passkey_v2_awk.out`]:
  - **caso centrale (corretto, rilievo G2-U3-1):** quota dei login con passkey = adozione × tasso di login, stessa
    definizione e stessa finestra di 3 anni [U3018 r.77-83]: Corbado 30-72%, fai-da-te 0,25-1% → **29-72 punti** in
    più → **8.867-21.938 $/anno** per noi [`U3_corbado_giro2.py`, `.out`; secondo modo `U3_corbado_giro2.awk`, per
    singolo login spostato]. Il risparmio SMS supera questa quota solo se chi ha la passkey fa login più spesso della
    media (non verificato);
  - la riga "risparmio SMS possibile" del venditore (60-90% contro 5-10%, finestra non scritta [U3018 r.84-87]) dà
    50-85 punti → 15.288-25.990 $/anno: caso **ottimista**, oltre la quota di login della stessa pagina;
  - **primo anno:** i numeri sopra sono a 3 anni. VicRoads con Corbado: 30% dei login dopo 7 settimane [U3019 r.54];
    meno il fai-da-te a 3 anni (max 1%) = 29 punti → 8.867 $/anno: il minimo del caso centrale è raggiungibile già
    nel primo anno in un caso reale (con il venditore);
  - il vecchio confronto (30% VicRoads a **7 settimane** [U3019 r.54] contro 10% fai-da-te a **3 anni**) mescolava
    finestre diverse (rilievo U3-3): 20 punti → 6.115 $/anno; lo tengo solo come caso basso;
  - con il costo A (cliente che resta su Verify) i numeri sono 4,9 volte più alti (con i sovrapprezzi), ma non
    dipendono da noi. Con 10 M OTP/mese, base B: **88.670-219.383 $/anno** (caso centrale; 61.152 col vecchio caso
    basso a finestre diverse; 259.896 con la riga ottimista del venditore).

**5 caratteristiche:** 1 collo di bottiglia: in parte (costo per messaggio dell'operatore, non scarsità; aumenti
2026 non verificati); 2 architettura diversa: sì (firma sul dispositivo invece di messaggio via operatore)
[U3016]; 3 vantaggio strutturale: sì per i login spostati [U3016, U3017]; 4 mercato grande: in parte (chi paga
Twilio Verify esiste [U3015], quante aziende sopra 1 M OTP/mese: non verificato); 5 nuova economia: in parte
(login MFA a costo marginale ~0 [deduzione]).

**Regola severa:** passa **solo in parte**. Aggiungere la passkey all'IdP esistente è una configurazione; quello
che la configurazione non dà è l'adozione alta (5-10% contro 50-80%, numero del venditore [U3018]). Il prodotto
vendibile è "adozione misurata", non "passkey". **In più (rilievo U3-1):** la parte più grossa del costo per OTP
(tariffa Verify) si toglie cambiando fornitore OTP, che è un cambio di configurazione/contratto, senza passkey
[U5021 r.52-53].

(1) Corbado, Twilio (pilot), Authsignal (solo risultato di ricerca, non letto). (2) Sì, la tecnica sì [U3016]; l'alta
adozione richiede esperimenti UX [U3017]. (3) Chi firma: responsabile identità/CIAM; spesa: vedi calcolo. (4) Debole:
nessun dato esclusivo; la difesa sarebbe il benchmark di adozione su molti clienti (come fa Corbado [U3018]).

**Prova che decide:** (a) gratis su Linux 4 CPU/16 GB senza KVM: login di prova con WebAuthn + autenticatore
virtuale di Chrome/Playwright, per stimare i giorni di lavoro (verifica tecnica, non di adozione). (b) Quella vera:
un cliente con ≥1 M OTP/mese, 8 settimane, gruppo di controllo, si misura SMS in fattura e % login passkey; costo:
un pilot, non gratis. (c) Prima di tutto, gratis: leggere se Cognito/Auth0/Okta offrono già passkey + prompt
post-login (se sì, la regola severa pesa di più).

**Esito: candidato debole, più basso** (non più "il migliore del giro"). Risparmio misurabile e architettura vera,
ma il pedaggio vero (SMS + operatore) è 4,9 volte più piccolo di quello che usavo, la tecnica è facile da copiare,
gli incumbenti entrano, e i soldi diventano interessanti solo sopra ~10 M OTP/mese (89-219 k$/anno, base B, caso
centrale; 8,9-21,9 k$ a 1 M OTP/mese).

---

## Idea D — Licenze per core dei database (SQL Server / Oracle) → PostgreSQL con prova di equivalenza

**Cosa vendiamo e a chi:** migrazione di applicazioni da SQL Server/Oracle a PostgreSQL con un banco che riesegue
il carico reale su entrambi e dimostra che i risultati coincidono; per aziende con server Enterprise; pilot fisso,
poi % delle licenze disdette.

**Il pedaggio.** SQL Server Enterprise 15.123 $ per 2 core (perpetua), 5.434 $ per 2 core/anno in abbonamento
[fonte: U3030, fonte secondaria]. Server da 16 core = 120.984 $ perpetua o 43.472 $/anno [`U3_licenze_core.out`].
Dal 2022 serve Software Assurance per usarlo in VM [fonte: U3030]. Prezzi Oracle: non letti.

**Avvocato del diavolo.**
- Nessun aumento recente di listino: SQL Server 2025 ha gli stessi prezzi del 2022 [fonte: U3030]. Il requisito
  del tema (aumenti 2024-2026) **non è soddisfatto** per SQL Server; Oracle non verificato.
- La conversione del codice ormai è gratis dai grandi: Microsoft (estensione VS Code con IA, preview) [fonte: U3021];
  AWS DMS con IA arriva "fino al 90% del codice convertito", e un agente con Claude converte un oggetto PL/SQL per
  0,03-0,07 $ [fonte: U3022]. Datometry (virtualizzazione: l'app non cambia, si traduce il protocollo) è stata
  comprata da Snowflake [fonte: U3020].
- Una configurazione toglie già molto: con SQL Server 2025 Standard sale a 32 core/256 GB; Enterprise→Standard su
  32 core risparmia 178.848 $ (U3030 scrive "circa 175.000 $", il mio calcolo lo conferma) [`U3_licenze_core.out`].
- Fiducia: un'azienda non affida il database centrale a un fondatore solo [deduzione].

**Difensore.** Il pezzo che nessuno regala è **la prova di equivalenza**. Microsoft stesso: dopo la conversione
restano 44 differenze di comportamento su 78 oggetti; "compilare prova la sintassi, non l'equivalenza"; transazioni
dentro i package Oracle non riproducibili [fonte: U3021]. AWS: anche a temperatura 0 il modello varia, servono test
[fonte: U3022]. Un banco che riesegue il traffico vero e confronta i risultati è software, costruibile con Claude,
e rende **misurabile** il risparmio (licenze disdette sono una riga di contratto).

**5 caratteristiche:** 1 in parte (costo alto, nessuna scarsità) [U3030]; 2 sì (database open source al posto di
quello a core); 3 sì se la migrazione riesce; 4 sì (concorrenti grandi: Microsoft, AWS, Google, Snowflake
[U3020-U3022]); 5 no.

**Regola severa:** migrare non è configurazione, ma la scorciatoia Enterprise→Standard lo è e cattura il 74%
della spesa in abbonamento su 16 core (43.472 → 11.344 $/anno) [`U3_licenze_core.out`].

(1) AWS DMS, Microsoft, Google DMS (Gemini, solo da ricerca), Snowflake/Datometry; soldi Datometry 28 M$
[fonte: U3020]. (2) Sì, con strumenti gratuiti e consulenti [U3021, U3022]. (3) Vedi calcolo. (4) In parte: il banco
di equivalenza è copiabile, la fiducia e i casi fatti no.

**Prova che decide:** gratis su Linux 4 CPU/16 GB (Docker non richiede KVM — da verificare sulla macchina): Oracle
Free in container + Swingbench SOE (come U3021) + PostgreSQL; convertire con Claude; costruire il confronto dei
risultati query per query; misurare % di transazioni identiche e ore umane rimaste. Se il banco trova da solo le
differenze che Microsoft ha lasciato a mano [U3021], c'è un prodotto.

**Esito: candidato debole.** Mercato e risparmio veri; ma niente aumento recente, conversione regalata dai
grandi, e problema di fiducia per un fondatore solo.

---

## Idea E — VMware: minimo 72 core per ordine

**Cosa vendiamo e a chi:** migrazione da VMware a KVM per piccole aziende/sedi con server piccoli.

**Fatto:** dal 10/04/2025 il minimo per ordine passa da 16 a 72 core; un server da 8 core paga 72 core (64 inutili,
9x; 4,5x rispetto al minimo di 16) e c'è una penale del 20% per rinnovo tardivo (detto dal distributore Arrow, non
confermato da Broadcom) [fonte: U3023; `U3_licenze_core.out`].

**Avvocato del diavolo / regola severa:** l'alternativa è Proxmox/KVM/OpenShift: è esattamente il caso che la regola
severa esclude. Il valore sta nei servizi di migrazione, non in un software nuovo. Seconda fonte (giro 2): The
Register conferma il minimo di 72 core per riga d'ordine dal 10 aprile, citando la mail di Arrow [RI009 r.104-109];
StarWind (che vende alternative: parte interessata) scrive che VMware è tornata a 16 core più tardi nel 2025
[RI010 r.290-291], senza fonte Broadcom (non verificato). In entrambi i casi lo scarto regge: o vale la regola
severa, o il pedaggio non c'è più.

**Difensore:** pedaggio enorme e documentato per i piccoli [U3023]. Ma non è OLIX.

**Esito: scartato** (regola severa).

---

## Idea F — Kafka: traffico tra zone (cross-AZ) → "diskless" su object storage

**Cosa vendiamo e a chi:** broker Kafka-compatibile che scrive su S3 e non paga traffico tra zone.

**Fatti:** è l'idea più "OLIX" del giro (architettura diversa che toglie un pedaggio del cloud), ma è già fatta:
WarpStream (13 persone, 20 M$ raccolti) comprata da Confluent nel 2024 [fonte: U3028]; KIP-1150 "Diskless Topics"
accettato in Apache Kafka il 2/03/2026 con 9 voti vincolanti, implementazione aperta (Inkless) di Aiven
[fonte: U3027]. Quando sarà nel Kafka ufficiale sarà **una configurazione per topic**.

**Esito: scartato con condizione** (corretto dopo il rilievo U3-4): il motivo è la regola severa, non il concorrente
(WarpStream prova la domanda). KIP-1150 accettato [U3027 r.60] ma non ancora una configurazione rilasciata in Kafka:
lo scarto vale **quando Diskless è in una release di Apache Kafka**; fino ad allora "debole". Lezione utile: un
team piccolo con un'architettura giusta su un pedaggio cloud è stato comprato in ~1 anno [U3028].

---

## Cosa non ho potuto verificare

- Aumenti 2026 delle tariffe operatori SMS (T-Mobile): pagina Twilio bloccata (U3014).
- Prezzo delle passkey dentro Twilio Verify (pilota) e prezzo SMS USA di Plivo/Vonage (U5022 bloccata).
- (Chiuso) Il canone 0,0083 $ di Verify **non** include i sovrapprezzi: vanno a budget a parte [U3015 r.489].
- Se chi crea una passkey fa login più spesso della media (deciderebbe se il risparmio SMS supera adozione × login).
- Se Cognito/Auth0/Okta offrono passkey con prompt post-login "di serie" (decide quanto pesa la regola severa su C).
- Quante aziende mandano ≥1 M OTP/mese (dimensione reale del mercato C).
- Soldi raccolti da Corbado.
- Prezzo per GB del livello Analytics di Sentinel e listino Datadog (idea A per Datadog).
- Prezzi e aumenti Oracle Database; prezzi SQL Server da fonte primaria (PDF bloccato U3029; uso U3030, secondaria).
- Esito finale Epic v. Apple alla Corte Suprema (dopo agosto 2026 non ho trovato pagine).
- Che Docker funzioni sulla macchina di prova senza KVM (per la prova di D).
- Tutti i numeri di Cribl, Paddle, Corbado, Appcharge, VicRoads sono dei venditori.
