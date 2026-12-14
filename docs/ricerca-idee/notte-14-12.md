# Registro della notte 14/12/2026 (lavoro autonomo autorizzato da Mirko)

Mirko, 14/12: "rimani tutta la notte a cercare e testare [...] fino a quando non hai trovato qualcosa".
Limiti che mi do: niente spese, niente contatti con terzi, niente registrazioni a servizi. gstack non è installato in
questa sessione: al suo posto uso revisori esterni (agenti nuovi) a giri finché non danno PULITO.

Ogni decisione presa da me senza Mirko è segnata **[deciso da Claude, da rivedere]**.

## Stato all'inizio della notte

| Lavoro | Stato |
|---|---|
| S1-S3 pool di memoria tra server | giro 1 NON PULITO → corretto (17 accettati, 4 in parte); giro 2 in corso |
| T1-T3 OLIX (memoria/dati, calcolo/energia, libera) | giro 1 NON PULITO (3 alti, 8 medi), "nessun candidato forte" regge; correzioni in corso |
| U1-U3 OLIX da zero, senza memo (scarsità, architetture storiche, pedaggi) | ricerca in corso |
| Verifica KVM su GitHub Actions | fatta: KVM c'è (VM vera, "Hypervisor detected: KVM"), runner privato 2 CPU / 8 GB, disco virtuale ~5.600 IOPS e ~170 µs per lettura 4k (`lab/gha-kvm/RISULTATO.txt`) |
| Pista GPU deframmentazione (OSDI 2026, Alibaba) | chiusa da Mirko, non verificata |
| Pista CRISP / inferenza da DRAM | non verificata; obiezioni con dati in chat (DDR5 rincarata T1032/T1034, KTransformers T1019) |

## Decisioni

- [deciso da Claude, da rivedere] Rete dell'ambiente personale "fenvix" aperta a tutti i siti (approvata da Mirko nel
  prompt), per leggere siti di aziende.
- [deciso da Claude, da rivedere] La prova 1 ridotta su GitHub Actions non parte: Mirko ha detto "non serve, aspettiamo
  la ricerca".

## Avanzamento

- U2 (architetture storiche): candidato forte "rimborso dazi USA (drawback) sotto la soglia dei broker". Un giro
  precedente (J3) lo aveva fatto cadere per 19 CFR 111.1 e CBP HQ H350722: il revisore U2 deve confrontare U2 con J3
  sulle fonti primarie. [deciso da Claude, da rivedere]
- U3 (pedaggi): nessun candidato forte; deboli passkey al posto degli SMS OTP e licenze per core verso PostgreSQL.
- U1 (scarsità): candidato forte "software per i gruppi olandesi con tetto di potenza condiviso (GTO, dal 1/1/2027)".
  Il giro M5 lo aveva giudicato debole: il revisore U1-U3 deve confrontarli. Segnale per il candidato 1: secondo U1 anche
  gli NVMe sono saliti di 7 volte (da verificare sulla fonte).
- Prova gratuita avviata [deciso da Claude, da rivedere]: con un dataset aperto di consumi di edifici non residenziali,
  quanto vale il picco di un gruppo di 5-30 aziende rispetto alla somma dei picchi (`lab/gto-picco/`).
- Nuovo giro avviato [deciso da Claude, da rivedere]: V1 soglie che crollano con gli agenti, V2 colli di bottiglia
  fisici fuori dai datacenter, V3 obblighi UE 2026-2028 (escluso il CRA).
- U2 dopo la revisione: la forma scritta del drawback (prepariamo noi, firma il broker, a percentuale) cade per tre
  regole (preparazione riservata 19 CFR 111.1, divisione dei compensi 111.36, luogo 111.3). Restano aperte 4 varianti
  (software all'importatore, software ai broker a canone, analisi a prezzo fisso, protest con procura): le decide una
  richiesta di ruling a CBP, che è scrivere a terzi → serve il sì di Mirko. La decisione finale resta a Mirko.
- Da correggere nel registro del ramo `claude/agenti` (riga J3, non posso scrivere su quel ramo): H350722 riguarda una
  piattaforma estera e le dichiarazioni d'importazione, non il drawback; aggiungere HQ 114199 (1998) e H097816 (2010).
- U1 dopo la revisione: GTO olandese da "forte" a "debole con condizioni" (fee solo sul valore del coordinamento:
  ~4-11 k€ per hub l'anno; Bergeijk: picco di gruppo "nauwelijks lager"; hub medio 7,9 aziende). V2 è arrivata
  da sola a un'idea vicina (dossier per allacci di gruppo e flessibili).
- Dato NVMe: OVHcloud (post del fondatore) RAM ×6, SSD ×3,2: il rapporto RAM/disco sale, a favore della memoria a livelli.
- S3 dopo il giro 2: "dipende da tre misure" (latenza per pagina su KVM, RAM bloccata, latenza NVMe del provider).
- Avviati [deciso da Claude, da rivedere]: W1 (shock della RAM, chi è limitato), W2 (esperti scarsi + agenti).
- W1 (shock della RAM, senza memo): il ricercatore è arrivato da solo all'idea Java (JVM a due heap, tipo TeraHeap:
  oggetti freddi su NVMe non visitati dal GC) come candidato forte. Mirko aveva detto "Java non serve": NON avvio la prova
  TeraHeap; riporto il dato e decide Mirko. TeraHeap era già nei memo Java (idee-stile-olix.md r.325).
  [deciso da Claude, da rivedere]
- W2 (esperti scarsi): candidato forte "agente che prepara pratiche edilizie complete in Italia" (firma il progettista;
  silenzio-assenso art. 20 c.8 DPR 380). In revisione.

## Stato alle ~02:30 UTC (per riprendere dopo un riassunto del contesto)

Revisioni (ognuna: revisore nuovo → autore che prima difende poi corregge → revisore nuovo, finché PULITO):
- S1-S3 pool memoria: giro 3 NON PULITO (1 alto, 2 medi) → correzioni giro 3 in corso. Verdetti stabili: S1 debole non
  scartato, S2 fattibile con condizioni, S3 dipende da tre misure (latenza per pagina su KVM, RAM bloccata, latenza NVMe
  del provider). Nuovo: la latenza NVMe del provider decide anche il valore del candidato 1 (calcoli/R8_budget_fisso.*).
- T1-T3: giro 2 NON PULITO (1 alto, 4 medi) → correzioni giro 2 in corso. Nessun candidato forte.
- U1-U3: giro 1 corretto (U1 GTO ora "debole, regge con condizioni"; fee 0,6-1,1 M€/anno su 500 hub contando solo il
  coordinamento; 2,6-7,6 M€ se si paga per kW liberato) → serve revisore giro 2.
- U2 drawback: giro 2 NON PULITO (3 alti) → correzioni giro 2 in corso. Resta aperta solo "software ai broker a pratica"
  (non compatibile con la percentuale) e i protest con procura.
- V1-V3: giro 1 NON PULITO (1 critico su V2) → correzioni in corso. Tutte deboli.
- W1 (JVM a due heap, candidato forte, è l'idea Java che Mirko ha detto di non seguire): revisore giro 1 in corso.
- W2 (pratiche edilizie Italia, candidato forte): revisore giro 1 in corso.
Prove:
- lab/gto-picco: senza coordinamento, 20 aziende KIT a 15 min → picco di gruppo 0,708 della somma dei picchi; in
  bolletta 0,755. Seconda prova in corso: quanto aggiunge il coordinamento (spostamento carico 5-20%, batteria condivisa).
