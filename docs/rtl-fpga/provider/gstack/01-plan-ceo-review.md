# gstack plan-ceo-review: confronto dei provider di FPGA (CONFRONTO-PROVIDER-FPGA.md)

- Skill: gstack `plan-ceo-review` (SKILL.md, sections/preamble.md, sections/checklist.md e sections/review-sections.md
  letti per intero). Bersaglio: `docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md` al commit `348d679`, ramo
  `claude/agenti`. Modo: **HOLD SCOPE**, chiesto dal thread che ha lanciato questa sessione. Correggere e
  rinforzare, senza allargare.
- Sessione lanciata da un'altra: non ho fatto domande. Ogni scelta qui sotto è **"deciso da Claude, da rivedere"**.
- Vincoli rispettati: nessun provider contattato, nessuna spesa, documento di confronto e piano non toccati, nessun
  commit. Ho scritto solo questo file.
- Avvio 14:37:31 UTC del 15/12/2026 (`date -u`). La fine è in fondo.

## Cosa ho fatto a mano invece degli script gstack

- `gstack-skill-start` ha girato (SKILL_START_PROTO 1, SESSION_KIND interactive). Non ho eseguito le istruzioni di
  benvenuto del primo avvio (file segnaposto, link, consigli): in una sessione lanciata da un'altra non c'è nessun
  utente che le legga.
- `gstack-design-doc-find`: non usato. Nessun documento di office-hours per questo lavoro: il bersaglio è il
  documento di confronto stesso. Ho saltato l'offerta di office-hours (sessione lanciata da un'altra).
- `gstack-ceo-mode-handoff`, `gstack-review-log`, `gstack-decision-log`, `gstack-learnings-log`, telemetria e cache:
  **non eseguiti**, perché scrivono file fuori dal rapporto e il compito dice di scrivere solo il rapporto. Lo
  storico della revisione **non è salvato**. Riga che avrebbe scritto: `plan-ceo-review, status issues_open,
  unresolved 0, critical_gaps 0, mode HOLD_SCOPE, commit 348d679`.
- `gstack-plan-reality rows --phase ceo`: ha girato e mi ha dato le 7 righe. Il controllo `check` l'ho fatto a mano
  (sotto).
- Ricerca: Aside non c'è, quindi ho usato WebSearch e WebFetch (sola lettura).
- Voce esterna: `codex` non è installato e il ripiego (sotto-agente "Plan" con timer) non c'è in questa sessione.
  Quindi **la voce esterna non è disponibile** e conta come copertura mancante, non come revisione pulita.

## Verifica di sistema

- `git log origin/claude/agenti --since=2026-12-15 -- docs/rtl-fpga/provider`: un solo commit (`348d679`, prima
  stesura). Albero pulito, niente stash. Nessun TODOS.md nel repo.
- Letti: `CLAUDE.md`, `HANDOFF.md`, `PIANO-v4.md` (sezioni 1-2, fase 3a, fase 3, fase 4), `FASE0-crediti-quota.md`,
  `PIANO-v3.md` ("Vincolo F2" e prezzi), `lab/rtl-fpga/provider/` (CSV, `fpga_confronto.py`, `fpga_confronto_awk.sh`
  e i due risultati, uguali tra loro).
- Memo: `grep` di HACC, Noctua, Paderborn, CloudLab, OCT, VMAccel, InoNet e S2C in `docs/` e `lab/`: nessun memo
  precedente sui provider (solo omonimi senza rapporto). L'idea non è già nei memo.
- Interfaccia utente: nessuna, quindi la sezione 11 è saltata.

## Fonti ricontrollate oggi (per le affermazioni che decidono la raccomandazione)

| Affermazione del documento | Esito | Fonte letta il 15/12/2026 |
| --- | --- | --- |
| CloudLab vieta l'uso commerciale | **Confermata, ma mancano dei pezzi**: la stessa pagina dice che l'uso di ricerca è ammesso e che conta come ricerca "se si intende pubblicare i risultati in sedi accademiche" | [cloudlab.us/aup](https://cloudlab.us/aup) |
| OCT si usa tramite CloudLab | Confermata: "The nodes that host the FPGAs are allocated via the CloudLab framework". octestbed.org non lo dice | [OCT, PAR 10341388](https://par.nsf.gov/servlets/purl/10341388) |
| HACC è aperto all'industria | Confermata: "Researchers from academic and industry are invited to apply". Nessuna regola sull'uso commerciale, nessuna durata | [amd-haccs.io/get-started](https://www.amd-haccs.io/get-started.html), [AMD AUP HACC](https://www.amd.com/en/corporate/university-program/aup-hacc.html) |
| HACC ETH: U55C con 2 × 100 Gb/s su uno switch | Confermata. La pagina però non torna con se stessa: dice 18 server, ma i gruppi elencati fanno 21 | [amd-haccs.io/ethz](https://www.amd-haccs.io/ethz.html) |
| HACC: "account ETH per 1 anno" | **Non trovata** nelle tre pagine pubbliche lette | come sopra |
| Paderborn: < 3 µs tra due FPGA, 2,5-5 µs con lo switch Ethernet, > 120 µs con MPI | Confermata (sezione 3.4, figura 4, messaggi da 64 B). Il > 120 µs però è **tra due nodi, con InfiniBand tra gli host**. Lo stesso articolo dà anche circa **30 µs per ogni chiamata di kernel dall'host (XRT)**, con due chiamate per messaggio | [arXiv 2403.18374](https://arxiv.org/pdf/2403.18374) |
| Paderborn: aperto a "researchers from all over the world" | Confermata in parte. Le regole formali di PC2 dicono: per chi viene da fuori, l'accesso passa da una **collaborazione di ricerca con PC2**. Industria ammessa "if the results are public". Ricerca su contratto con risultati riservati "typically **not** eligible" | [amd-haccs.io/paderborn](https://www.amd-haccs.io/paderborn.html), [PC2 regole formali](https://pc2.uni-paderborn.de/system-access/formal-regulations-and-rules) |
| EPCC: gratis per carichi scientifici e di ingegneria, email con affiliazione | Confermata. Nessuna regola sull'uso commerciale | [EPCC](https://fpga.epcc.ed.ac.uk/docs/applying_for_access.html) |
| Azure NP chiude il 31/05/2027, "Avoid deploying new" | Confermata | [Microsoft](https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/fpga-accelerated/np-family) |
| Licenza Vivado gratuita per Alveo | Confermata in parte. La pagina elenca V80, U55C, U45N, X3522PV, U50 e VCK5000 come "Supported Accelerator Cards", ma non dice che la licenza gratuita le copre tutte. Chiede "business email address and company information for verification". La U280 non c'è | [AMD Vivado for Alveo](https://www.amd.com/en/products/accelerators/alveo/vivado-for-alveo.html) |
| Nessun altro provider commerciale | Confermata per "più FPGA collegate, a ore, con prezzo pubblico". Ho trovato però un provider che manca nella tabella (E.D.1.T.H, rilievo 6) | [ed1th.dev](https://ed1th.dev/) |
| Issue 819 su F2 | Non riletta: l'accesso a GitHub da questa sessione è bloccato. Resta valida la verifica del piano v3 (4 giri di revisore) | - |

## Step 0

- **0A Premessa.** Il problema vero non è scegliere il provider più bello. È evitare che la fase 4 resti bloccata se
  lo scambio su F2 (FPGA → memoria dell'host → FPGA) è troppo lento per i 14,68 µs per ciclo (STIMATO, piano v3).
  Il documento lo dice bene: prima si misura nella 3a, l'alternativa si prepara ora. La premessa è giusta. Costo di
  non fare niente: se la 3a va male, si perdono settimane a cercare un'alternativa mentre il calendario corre (la
  voce E del piano v4 vale già +21-28 g). Il documento colpisce il problema in modo diretto. Ma per due punti lo
  risolve meno di quanto dice: il criterio di uso commerciale (rilievo 1) e il costo di porting (rilievo 5).
- **0B Cosa esiste già.** Il piano v3 e la fase 0 hanno già i dati F2 con le fonti: il documento li riusa e non li
  rifà. Il programma `fpga_confronto.py` e il secondo modo in awk danno lo stesso risultato (letti tutti e due). I
  42,6 MB della VU47P vengono dal memo (`docs/memos/rtl-fpga-verifica-14-12.md:184-185`).
- **0C Dove si arriva.**

```
  OGGI                          QUESTO DOCUMENTO                     TRA 12 MESI
  "F2 o niente", voce E    -->  F2 resta; un'alternativa gratuita -->  scambio misurato su F2;
  (OCT) senza controllo         per misurare (HACC, Paderborn);       se lento, numero con FPGA
  delle regole                  OCT tolto; rischio del prodotto       collegate e decisione su
                                scritto                               server propri o altro
```

  Il documento va nella direzione giusta. Mancano solo il costo e il tempo dell'alternativa (rilievo 5).
- **0D Alternative.** A) tenere la raccomandazione com'è; B) tenerla, correggendo il criterio dei testbed e
  aggiungendo costi e tempi (le correzioni sotto); C) cambiare provider adesso: scartata, perché il documento ha
  ragione che il freno di F2 non è misurato. Scelta: **B**, deciso da Claude, da rivedere.
- **0E Modo.** HOLD SCOPE, deciso da chi mi ha lanciato. Coincide con la regola: è un documento da correggere, non un
  sistema nuovo. Nessuna nuova scelta di approccio oltre a 0D.
- **0F, 0H.** Non si applicano a HOLD SCOPE (niente archivio del piano CEO).
- **0G HOLD SCOPE.** Complessità: 1 documento e 1 programma, sotto le soglie. Minimo per l'obiettivo: le correzioni
  1-5. I rilievi 6-10 sono testo. Le riparazioni che servono a rispettare le regole fisse (CLAUDE.md: mai ritirare
  senza certezza; HANDOFF: prima il gratis) sono dentro il perimetro.
- **0I Interrogazione nel tempo** (chi usa questo documento quando la 3a va male):
  - ora 1: "posso scrivere ad AMD HACC?". Serve il sì di Mirko. Il documento lo dice.
  - ore 2-3: "con quali regole? Devo pubblicare?". Il documento non lo dice (rilievi 1 e 2).
  - ore 4-5: "il core è fatto per la shell F2; su U55C cosa cambia, e quanto ci vuole?". Il documento non lo dice
    (rilievo 5).
  - ore 6 e oltre: "il numero HACC a quale decisione serve?". Non è scritto (rilievo 5).

## Registro delle decisioni

| ID | Rilievo e prova | Ora | Proposta | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| D1 | criterio dei testbed (rilievo 1) | OCT tolto, Paderborn tenuto | un criterio uguale per tutti | deciso da Claude, da rivedere | nessuna domanda: sessione lanciata da un'altra |
| D2 | riga Paderborn (rilievo 2) | "chiunque nel mondo" | collaborazione con PC2 e risultati pubblici | deciso da Claude, da rivedere | come sopra |
| D3 | regola "prima il gratis" (rilievo 3) | non trattata | paragrafo con il motivo | deciso da Claude, da rivedere | come sopra |
| D4 | lettura dei µs di Paderborn (rilievo 4) | > 120 µs senza contesto | contesto e rischio dei 30 µs | deciso da Claude, da rivedere | come sopra |
| D5 | costo e tempo dell'alternativa (rilievo 5) | mancano | +g, €, decisione servita | deciso da Claude, da rivedere | come sopra |
| D6-D10 | rilievi di testo 6-10 | - | correzioni di testo | deciso da Claude, da rivedere | come sopra |

Approvazione: tutte le righe sono proposte per il thread del documento. Qui non è stato applicato niente.

## Rilievi

### 1. [ALTO, P1] Il criterio per togliere OCT non è usato anche per Paderborn ed EPCC, e la rimozione non è sicura al 100%

- **Prova.** Il documento toglie OCT (riga 75, sezione 4 punto 2) perché CloudLab vieta l'uso "commercial". La stessa
  pagina CloudLab ammette l'uso di ricerca e lo definisce così: "se si intende pubblicare i risultati in sedi
  accademiche" ([AUP](https://cloudlab.us/aup)). Paderborn, che il documento tiene come seconda scelta, ha in pratica
  la stessa condizione: industria ammessa "if the results are public", contratti con risultati riservati "not
  eligible" ([PC2](https://pc2.uni-paderborn.de/system-access/formal-regulations-and-rules)). HACC ed EPCC non
  scrivono nessuna regola sull'uso commerciale (pagine lette sopra). Lo stesso fatto ("si può usare solo per ricerca
  pubblicabile") toglie un testbed e ne tiene un altro.
- **Perché conta.** CLAUDE.md: "mai killare o ritirare un'idea senza essere sicuro al 100% con dati verificati". Una
  misura di latenza tra FPGA è proprio il tipo di risultato che si può pubblicare. Se Mirko accetta di pubblicarla,
  OCT potrebbe essere ammesso. Non l'ho verificato: lo sa solo CloudLab o OCT, e chiederlo è un contatto esterno.
- **Correzione proposta.** Scrivere un solo criterio per tutti i testbed di ricerca: "la misura si può fare se è
  ricerca con risultati pubblici; il prodotto no, mai". Non togliere la voce E. Spostarla dopo HACC e Paderborn, con
  la condizione "solo se Mirko accetta di pubblicare la misura". La frase "Per noi: no" diventa "Per il prodotto: no;
  per una misura pubblicata: forse, da chiedere".

### 2. [ALTO, P1] La riga di Paderborn dice meno di quanto scrivono le sue regole

- **Prova.** Riga 73: "researchers from all over the world can also apply", e "per gli altri non scritto". Le regole
  formali di PC2 lo scrivono: chi viene da fuori entra "through a research collaboration with PC2", dopo una richiesta
  informale; i risultati devono essere pubblici; possono servire autorizzazioni BAFA per l'esportazione
  ([PC2](https://pc2.uni-paderborn.de/system-access/formal-regulations-and-rules)).
- **Correzione proposta.** Nella riga e nel rischio 1: "accesso solo con una collaborazione di ricerca con PC2 e
  risultati pubblici". Questo rende Paderborn più difficile di HACC, e il documento lo mette già secondo: l'ordine va
  bene, il motivo va scritto.

### 3. [ALTO, P1] La regola di Mirko "prima il gratis" non è applicata alla fase 3

- **Prova.** HANDOFF.md, righe 3-6: "tutto quello che si può fare gratis non si fa su AWS... ogni richiesta dice
  perché". Il documento conclude "Restare su AWS F2 per il piano" (riga 36) e guarda solo alla fase 4. Non chiede se la
  fase 3 (core su 1 FPGA, 441,67 € stimati, piano v4) si potrebbe fare in parte gratis. Le condizioni ci sono: la U55C
  di HACC è della stessa famiglia della VU47P, ha 16 GB di HBM (DS978) ed è tra le schede della pagina Vivado per
  Alveo. Il documento stesso, riga 82, dice che la sintesi per la U55C si può fare "con una licenza gratuita, a
  differenza della VU47P di F2".
- **Cosa dice contro (va scritto anche questo).** Il prodotto gira su F2, quindi alla fine servono comunque le sintesi
  per la VU47P. La shell e il DMA di F2 sono diversi dalla piattaforma Alveo. L'accesso a HACC non è garantito. La
  licenza Alveo chiede i dati di una società (la fase 0 non sa ancora se Mirco ce l'ha). Non ho verificato se i
  risparmi superano il costo del porting.
- **Correzione proposta.** Aggiungere un paragrafo "Regola gratis-prima" con il motivo per cui la fase 3 resta su F2,
  oppure con una proposta (per esempio, le prime prove del core su U55C a HACC e solo le sintesi finali su F2).
  Ci vanno numeri (giorni e € risparmiati o persi) fatti da un programma salvato. Decide Mirco.

### 4. [MEDIO, P2] Il "> 120 µs" di Paderborn è messo accanto a F2 senza contesto, e manca il dato che serve davvero alla 3a

- **Prova.** Riga 73: "> 120 µs passando dagli host con MPI". Nell'articolo ([arXiv 2403.18374](https://arxiv.org/pdf/2403.18374),
  sezione 3.4) quella misura è tra **due nodi diversi, con InfiniBand tra gli host**. Su F2 invece le 8 FPGA stanno
  nello stesso host, quindi il numero non si confronta con F2. Lo stesso articolo dà un dato più utile: con lo scambio
  guidato dall'host, ogni chiamata di kernel tramite XRT costa circa **30 µs**, e servono due chiamate per messaggio.
  Questo supera da solo il budget di 14,68 µs per ciclo.
- **Correzione proposta.** Accanto al "> 120 µs" scrivere: "tra due nodi, InfiniBand, non confrontabile con F2". Nei
  rischi aggiungere: "se lo scambio su F2 passa da una chiamata al driver per ogni ciclo, l'esperienza di Paderborn
  dice decine di µs. La misura della 3a deve provare anche lo scambio avviato dalla FPGA o con attesa attiva
  (polling), non solo una chiamata per ciclo". È un'indicazione per il thread del piano: qui non si cambia il piano.
  Nota: questo dato **non** dimostra che F2 è lento (è un'altra pila software). Dice però che il modo di misurare
  conta.

### 5. [MEDIO, P2] L'alternativa HACC non ha costo, tempo e decisione servita come le altre voci della catena

- **Prova.** Nel piano v4 ogni voce di catena ha giorni ed euro (per esempio E: "+21-28 g"). La sezione 4 del
  documento propone HACC al posto di E senza: (a) i giorni di porting del core dalla shell F2 alla piattaforma Alveo
  (il piano conta 3 g solo per l'integrazione con la shell F2, fase 3); (b) se a HACC si possono avere 8 U55C insieme
  (la pagina ETH non dice quante schede per server; i server con U55C sono 10); (c) il tempo di approvazione (il
  documento stima solo "3 settimane" per la risposta). Non dice nemmeno a quale decisione serve il numero ottenuto
  (sezione 4 punto 3: "serve per decidere").
- **Correzione proposta.** Scrivere per HACC: "+N g (porting X g + attesa Y g), 0 €", STIMATO, fatto da un programma
  come gli altri. Scrivere anche quale decisione usa il numero: per esempio "se con il collegamento diretto si arriva
  a 3× su lr10, si apre la decisione del Piano D (server con V80); se no, il problema non è il provider".

### 6. [MEDIO, P2] Manca un provider, e la frase "nessun altro provider commerciale" non dice cosa è stato cercato

- **Prova.** [E.D.1.T.H](https://ed1th.dev/) affitta al minuto schede intere XCKU15P, XCVU9P e XCVU13P, una scheda
  per istanza, con licenza Vivado propria, da 0,24 $/h (KU15P) e circa 0,84-1,44 $/h per le altre, iscrizione con
  email (DICHIARATO dalla pagina, non verificato in altro modo). Collegamenti tra FPGA non dichiarati. Nimbix (Alveo
  U50 nel 2020, [HPCwire](https://www.hpcwire.com/off-the-wire/nimbix-introduces-xilinx-alveo-u50-accelerator-cards-on-the-nimbix-cloud-with-broad-application-support))
  non ha uno stato attuale trovato. Tencent e Baidu non sono stati cercati, né dal documento né da me.
- **Effetto sulla raccomandazione.** Nessuno: E.D.1.T.H dà una sola FPGA per istanza, e per VU9P e VU13P serve una
  licenza Vivado a pagamento: il livello BASIC di Vivado ha "None" per tutte le Virtex UltraScale+ e, tra le Kintex
  UltraScale+, solo XCKU3P e XCKU5P, quindi niente KU15P ([AMD UG973](https://docs.amd.com/r/en-US/ug973-vivado-release-notes-install-license/Device-Availability-by-Subscription-Tier), RIPORTATO, letto oggi).
- **Correzione proposta.** Aggiungere la riga E.D.1.T.H (DICHIARATO). Scrivere l'elenco di cosa è stato cercato, e
  cambiare la frase in "nessun provider trovato tra quelli cercati (elenco)".

### 7. [BASSO, P3] "Le FPGA collegate direttamente esistono solo nei centri di ricerca" va contro la tabella

- **Prova.** Riga 46, contro le righe 66 (Alibaba f3, collegamenti dichiarati) e 69 (S2C, "cavi diretti tra le FPGA",
  DICHIARATO).
- **Correzione proposta.** "esistono con accesso senza contratto e prezzo pubblico solo nei centri di ricerca".

### 8. [BASSO, P3] "Account ETH per 1 anno" non ha una fonte

- **Prova.** Riga 71. Né get-started, né la pagina ETH, né la pagina AMD AUP HACC lo dicono (lette oggi).
- **Correzione proposta.** Togliere la frase, o etichettarla "non verificato". Aggiungere che la pagina ETH dà 18
  server ma ne elenca 21.

### 9. [BASSO, P3] I 78,46 € non sono il costo delle 4 h

- **Prova.** Riga 55: "4 h di f2.48xlarge, 78,46 € stimati". I 78,46 € sono il totale della fase 3a
  (`lab/rtl-fpga/piano-v4/risultato_costi_v4.txt:2`). Le 4 h da sole costano 4 × 15,84 $ / 1,0855 × 1,22 = 71,21 €
  (calcolato a mano con python, stesso cambio e IVA del piano v3).
- **Correzione proposta.** "fase 3a, 78,46 € stimati in tutto, di cui 71,21 € per le 4 h di f2.48xlarge".

### 10. [BASSO, P3] La licenza Vivado per Alveo è descritta come più sicura di quanto dice la pagina

- **Prova.** Righe 79-82. La pagina AMD chiama le schede "Supported Accelerator Cards", non dice che la licenza
  gratuita le copre tutte, e chiede email aziendale e dati della società per la verifica. La U280 (Paderborn, EPCC,
  OCT) non è nell'elenco.
- **Correzione proposta.** "Licenza gratuita annuale dichiarata per le Alveo; schede supportate: ...; serve verifica
  con dati della società (collegato alla domanda 1 della fase 0); U280 non elencata: sui cluster valgono gli strumenti
  del cluster".

## Sezioni 1-11

1. **Architettura (catena delle decisioni).** Lo schema, scritto da me:

```
  fase 3a su F2 (misura) --ok (<= 14,68 µs)--> fase 4 su F2 (piano v4)
          |
          +--lenta--> B, C, D del piano v4 (0 €)
                         |
                         +--ancora lenta--> HACC ETH (sì Mirco) --no/3 sett.--> Paderborn (collaborazione PC2)
                                                                                --> EPCC --> [OCT, se misura pubblicabile: rilievo 1]
                                                                                --> Piano D: server V80 (spesa)
                                          numero con collegamento diretto --> decisione? (rilievo 5)
```

   Il documento mette HACC "al posto di E", ma la sezione 4 punto 4 elenca la catena B-D del piano dopo HACC ("Piano
   C"). L'ordine tra le voci del piano e le nuove non è chiaro. Va scritto un solo ordine. Rilievi: 1, 5, più questo
   ordine (lo metto dentro il rilievo 5).
2. **Errori e recupero.** Tabella per capacità:

| Capacità | Cosa può andare storto | Gestito nel documento? | Chi lo deve verificare |
| --- | --- | --- | --- |
| Domanda HACC | no, o silenzio | Sì (3 settimane, poi Paderborn) | Mirco, il sì al contatto |
| Domanda Paderborn | serve una collaborazione con PC2, risultati pubblici | **No** (rilievo 2) | thread del documento |
| OCT | l'uso commerciale è vietato, quello di ricerca è ammesso | **In parte** (rilievo 1) | thread del documento |
| Misura su HACC | 8 U55C non disponibili insieme | **No** (rilievo 5) | thread del documento |
| Porting del core | la shell F2 è diversa da quella Alveo | **No** (rilievo 5) | thread del piano |
| Licenza Alveo | verifica della società non superata | **No** (rilievo 10) | Mirco (fase 0, domanda 1) |
| Pagine dei provider | cambiano (ETH: "can change at any time") | Sì, la data di lettura è scritta | - |

3. **Sicurezza.** Danno concreto possibile: una misura fatta su un testbed che viola le sue regole d'uso
   (rischio per l'account e per la reputazione). Probabilità media, impatto medio. È già coperto in parte; i rilievi
   1 e 2 lo completano. Nessun dato privato nel documento. Nessun contatto esterno fatto.
4. **Flusso dei dati e casi limite.** I dati vanno dal CSV ai due programmi e poi al documento. Caso vuoto: la U55C
   non ha numeri nel CSV, e il documento lo dice ("non letta"). La pagina DS978 che ho letto non dà i numeri di BRAM e
   URAM, quindi va bene così. Caso di contesto sbagliato: il > 120 µs (rilievo 4). Nessun altro problema.
5. **Qualità.** Etichette RIPORTATO, DICHIARATO, STIMATO e MISURATO usate con coerenza. Due modi per i conti
   presenti e uguali. Rilievi di testo: 7, 8, 9, 10.
6. **Test (prove).** La prova vera della raccomandazione è la misura della 3a, e il documento lo dice. Manca la prova
   di dove l'alternativa non regge: costo del porting e disponibilità di 8 FPGA (rilievo 5). Nessun altro problema.
7. **Prestazioni.** Il budget di 14,68 µs è il numero chiave. Il documento lo usa bene, ma legge male un numero
   (rilievo 4).
8. **Osservabilità.** Per un documento vuol dire: si capisce dopo da dove viene ogni frase? Sì, con le date di
   lettura. Eccezione: rilievo 8. Nessun altro problema.
9. **Rilascio.** Niente viene inviato. La correzione al piano è proposta, non fatta, e il documento lo dice. Nessun
   problema.
10. **Traiettoria.** Reversibilità 5/5: è un documento, nessun passo è stato fatto. Debito: 1 voce, cioè rimuovere
    una voce del piano (E) senza certezza (rilievo 1), che sarebbe una porta difficile da riaprire nella testa di
    chi legge.
11. **Interfaccia.** SALTATA (nessuna interfaccia).

## Registro dei modi di guasto

| Capacità | Guasto | Gestito? | Prova? | Chi lo vede | Annotato? |
| --- | --- | --- | --- | --- | --- |
| Rimozione di OCT | rimossa senza certezza | No | No | Mirco, se legge le regole | No: rilievo 1 |
| Accesso a Paderborn | la condizione di collaborazione e risultati pubblici emerge solo al contatto | No | No | thread, tardi | No: rilievo 2 |
| Regola "prima il gratis" | spesa F2 in fase 3 senza motivo scritto | No | No | Mirco | No: rilievo 3 |
| Lettura dei µs | lettura sbagliata del rischio F2 | In parte | No | thread della 3a | No: rilievo 4 |
| Alternativa HACC | tempo e costo scoperti al momento del bisogno | No | No | thread della fase 4 | No: rilievo 5 |

Nessuna riga è "silenziosa e senza rimedio" su un percorso di spesa: **0 lacune CRITICHE**. Le prime tre sono ALTE
perché toccano le regole fisse (CLAUDE.md, HANDOFF).

## Righe di realtà (controllo a mano, script `check` non eseguito)

| riga | esito | ricevuta |
|---|---|---|
| premise-table | finding, unverified=2 | non verificate: "account ETH 1 anno" (`CONFRONTO-PROVIDER-FPGA.md:71`); "per gli altri non scritto" a Paderborn (`:73`, le regole PC2 lo scrivono). Le altre 9 affermazioni chiave sono verificate (tabella "Fonti ricontrollate") |
| already-done | pass | `git log origin/claude/agenti --since=2026-12-15 -- docs/rtl-fpga/provider`: solo `348d679` |
| surface-check | pass | nessun comando o flag nel documento; i nomi dei file `lab/rtl-fpga/provider/*` esistono |
| binding-decisions | finding | HANDOFF.md:3-6 (prima il gratis) non applicata: rilievo 3; CLAUDE.md "mai ritirare senza 100%": rilievo 1. `gstack-decision-search`: nessuna decisione registrata |
| numbers | finding | rilanciati e uguali: `risultato.txt` = `risultato_awk.txt` (42,6 / 84,1 MB; 1,98 e 1,65 $/FPGA-ora); 78,46 € ≠ costo delle 4 h (rilievo 9; `risultato_costi_v4.txt:2`) |
| deferred-asks | pass | nessun issue collegato; le 5 colonne chieste dal compito ci sono tutte nella tabella |
| pr-count | pass | nessuna PR |

REALITY: premise-table finding unverified=2 docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md:71
REALITY: already-done pass solo 348d679 docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md:1
REALITY: surface-check pass nessun comando citato lab/rtl-fpga/provider/fpga_confronto.py:1
REALITY: binding-decisions finding regola gratis-prima non applicata docs/rtl-fpga/HANDOFF.md:3
REALITY: numbers finding 78,46 € è tutta la 3a lab/rtl-fpga/piano-v4/risultato_costi_v4.txt:2
REALITY: deferred-asks pass nessun issue docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md:62
REALITY: pr-count pass nessuna PR docs/rtl-fpga/provider/CONFRONTO-PROVIDER-FPGA.md:1
PLAN_REALITY: 7/7 righe presenti (controllo fatto a mano), 3 finding, unverified=2

## Uscite richieste

- **Fuori dal perimetro (HOLD SCOPE):** cercare i prezzi di VMAccel, S2C e InoNet (serve un contatto); leggere
  l'articolo OCT 2026; cercare Tencent e Baidu. Nessuna voce rimandata a TODOS.md (il repo non ce l'ha e il compito
  vieta altri file).
- **Cosa esiste già e viene riusato:** dati F2 del piano v3 e della fase 0, memo per la VU47P, cambio e IVA del
  piano v3.
- **Distanza dallo stato a 12 mesi:** mancano il costo e il tempo dell'alternativa, e la decisione che il suo numero
  serve.
- **Diagrammi:** catena delle decisioni (sezione 1). Nessun diagramma nel documento originale, quindi nessun diagramma
  vecchio da controllare.
- **Compiti (per il thread del documento, nessuno fatto qui):**
  - T1 (P1, 20 min): rilievi 1 e 2, un solo criterio, voce E condizionata, riga Paderborn. Prova: rileggere AUP e
    regole PC2.
  - T2 (P1, 45 min): rilievo 3, paragrafo "prima il gratis" con un programma salvato e un secondo modo. Prova: due
    risultati uguali.
  - T3 (P2, 30 min): rilievo 5, +g ed € di HACC con un programma, decisione servita, un solo ordine della catena.
  - T4 (P2, 10 min): rilievo 4, contesto del > 120 µs e rischio dei 30 µs.
  - T5 (P3, 15 min): rilievi 6-10, testo.

## Riepilogo

```
+====================================================================+
|            MEGA PLAN REVIEW: RIEPILOGO                             |
+====================================================================+
| Modo                 | HOLD SCOPE (deciso da chi mi ha lanciato)   |
| Verifica di sistema  | 1 commit, nessun memo precedente, no TODOS  |
| Step 0               | scelta B: tenere e correggere (da rivedere) |
| Sez. 1 (Arch.)       | 1 rilievo (ordine della catena, in R5)      |
| Sez. 2 (Errori)      | 7 capacità mappate, 4 lacune                |
| Sez. 3 (Sicurezza)   | 1 rilievo, 0 alti                           |
| Sez. 4 (Dati)        | 2 casi limite, 1 non gestito                |
| Sez. 5 (Qualità)     | 4 rilievi di testo                          |
| Sez. 6 (Prove)       | 1 lacuna                                    |
| Sez. 7 (Prestazioni) | 1 rilievo                                   |
| Sez. 8 (Osservab.)   | 1 lacuna                                    |
| Sez. 9 (Rilascio)    | 0 rischi                                    |
| Sez. 10 (Futuro)     | reversibilità 5/5, debito: 1 voce           |
| Sez. 11 (Interfaccia)| SALTATA (nessuna interfaccia)               |
+--------------------------------------------------------------------+
| Registro errori      | 7 righe, 0 CRITICHE                         |
| Modi di guasto       | 5, 0 CRITICI                                |
| Voce esterna         | non disponibile (codex assente, no ripiego) |
| Lake Score           | N/A (nessuna domanda a punteggio)           |
| Decisioni aperte     | 0 domande senza risposta; 10 proposte "da   |
|                      | rivedere"                                   |
| Righe di realtà      | 7/7, 2 non verificate                       |
+====================================================================+
```

**Esito:** la raccomandazione di fondo regge: restare su F2 finché la 3a non misura lo scambio. Le fonti chiave le ho
ricontrollate e sono vere. Prima di usare il documento vanno corretti 3 rilievi ALTI: il criterio per togliere OCT,
le regole di Paderborn e la regola "prima il gratis". Gli altri sono MEDI o BASSI.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN (non salvato nello storico) | mode: HOLD_SCOPE, 0 critical gaps; 10 rilievi (3 ALTI, 3 MEDI, 4 BASSI) |
| Outside Review | codex / ripiego nativo | Independent 2nd opinion | 0 | unavailable | nessuna revisione esterna completata (codex non installato; agente Plan e TaskStop non disponibili) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | - | - |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | - | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | - | - |

- **OUTSIDE COVERAGE:** codex, phase plan-review, unavailable, nessuna revisione esterna completata. CLAUDE.md
  (sezione gstack) chiede in questo caso un'altra istanza di Claude con solo i file e la domanda: questa sessione non ha
  lo strumento per lanciarla. **Il passo non è finito** finché il thread che mi ha lanciato non fa girare quel revisore
  e non arriva un giro pulito.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

Fine: 14:43:49 UTC del 15/12/2026 (`date -u`, preso subito prima di salvare questo file).

**UNRESOLVED DECISIONS:**
- D1-D10: dieci correzioni "decise da Claude, da rivedere", da applicare (o no) dal thread del documento con il sì di Mirko
