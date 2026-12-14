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

## Stato (aggiornamento dopo i giri S4, T4, U2-3, U1U3-2, V2, W1-1, W2-2, test GTO 2)

- **Test GTO 2** (lab/gto-picco/README-coordinamento.md): coordinatore realistico 0,65-0,68 (20 aziende), 0,68-0,71 (8); con il futuro noto 0,57-0,64. Il migliore realistico, 0,646, è 4,6 punti sopra la soglia del 60%: buon risultato, e una previsione del giorno dopo potrebbe portarlo verso 0,61 (non simulato). Valore a noi 1.100-8.400 €/anno per hub (200 kW per azienda).
- **Fattore 1,21**: verificato da me su R5001 r.588-593, 2020-2021, l'ACM non l'ha adottato. Nota aggiunta al README del lab. [deciso da Claude, da rivedere]
- **S (giro 4)**: candidato 1, a noi su 100 server: 24-35 mila €/anno (ancora a 25 µs) o 60-89 mila €/anno (ancora a 80 µs). Decide la misura; quarta incognita: il rallentamento che il provider accetta.
- **T (giro 4)**: T1-A, vLLM ricarica la KV in parallelo per default, quindi ramo 0%; resta il cuneo "governare la RAM dell'offload piena". Nessun forte.
- **U2 (giro 3)**: V1a aperta, condizione 7, bozza di domanda di ruling scritta in risposta-revisione-U2-giro3.md, NON inviata (serve il sì di Mirko). Mercato grande non dimostrato.
- **U1 (giro 2)**: fee 0,29-0,66 M€/anno su 250 hub; caso centrale batteria equivalente 0,33-1,58 M€/anno. Debole, regge con condizioni.
- **V2-1 (giro 2)**: software per scan EHUB 0,9-4,8 M€ per giro di sussidio. Debole con condizioni.
- **W1 (giro 1)**: unico "candidato forte da provare" (JVM a due heap per Spark; 1,3-4,6× meno DRAM). Test TeraHeap non fatto: serve il sì di Mirko.
- **W2 (giro 2)**: B-progettisti (verifica dello stato legittimo prima del rogito) primo della scheda; la RTI non è obbligo di legge ma prassi notarile (Bologna dal 2017).
- **Nuove ricerche lanciate** [deciso da Claude, da rivedere]: X1 (bollette IT con risparmio misurabile: log, egress, licenze), X2 (risorse fisiche scarse risparmiate solo con software).

## Interruzione per limite di spesa (circa 05:00-07:10 UTC)

Tutti gli agenti si sono fermati per il limite di spesa individuale (reset 05:30 UTC). Lavori parziali salvati nel commit 78abc7a.
Alle 07:10 UTC ripresi 5 agenti (W1 revisione giro 2, ricerche X1 e X2, W2 correzioni giro 2, S revisione giro 5).
In attesa, da riprendere quando questi finiscono: T correzioni giro 4, U2 revisione giro 4, V revisione giro 3, U1-U3 revisione giro 3.
[deciso da Claude, da rivedere: ripresa a gruppi per non consumare il limite troppo in fretta]

## Decisione di Mirko (mattina 14/12)

"Blocca tutto a parte pool". Fermati: revisione W1 giro 2, ricerche X1 e X2, correzioni W2 giro 2. Resta attiva solo la revisione S (pool di memoria) giro 5.
Non riprendere T, U, V, W, X senza un sì di Mirko. Il lavoro parziale degli agenti fermati è salvato così com'è (non rivisto).

## Mirko: "ci sentiamo tra un paio d'ore con il risultato" (pool / candidato 1)

Trovato concorrente diretto: AMD MEXT (RV001, RV002), tiering DRAM+flash solo software, anche con VM, 3,99 $/GB/anno prima dell'acquisto AMD (giugno 2026).
Lanciati [deciso da Claude, da rivedere]: Y1 (MEXT e concorrenti del pool, cosa resta di diverso), Y2 (RAM ferma da tracce pubbliche di VM, latenza NVMe pubblica, valore del candidato 1 in un solo intervallo). Poi un revisore. Niente misure sul Mac senza Mirko.
- [deciso da Claude, da rivedere] Misura vera gratuita su GitHub Actions (agente Z, lab/pool-misura/): latenza page fault disco vs RAM remota via nbd/TCP, curva rallentamento/memoria spostata con Redis e memcached, confronto con DAMON_RECLAIM (regola severa: basta una configurazione di Linux?). Ricerca Y3: clienti VPS concreti e prezzo contro MEXT.
