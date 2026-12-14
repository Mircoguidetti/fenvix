## Gruppo 06-ricerca-registro

Sintesi. Questo gruppo è la "regia" della ricerca idee del 13-14/12/2026: le istruzioni date ai ricercatori (agenti) per ogni giro, il registro con gli esiti e due strumenti. Racconta la svolta dalla sola Fenvix (RAM delle sandbox degli agenti contro ScaleOps) alla ricerca larga di altri prodotti, e poi al metodo "copia un prodotto che fa milioni e trova un angolo servito male" (Mirco, 14/12 13:20). Regole fisse in tutti i giri: solo software costruito da Claude, un fondatore, niente esperti pagati, pilot a prezzo fisso poi percentuale del risparmio verificato; pagine lette intere con `prendi.py` (mai WebFetch), fatti con [fonte: ID], deduzioni marcate; un concorrente non chiude un'idea. Il registro non uccide nessuna idea senza decisione di Mirco ("cade (decisione a Mirko)").
Conclusioni principali del registro: i candidati che reggono più a lungo nella notte 13-14/12 sono la memoria a livelli DRAM+NVMe per KVM/Proxmox (J1→K2→M1-3→O1-2→P1→Q3→R2) e le correzioni del kernel per il CRA (F→I5→K5→M4→O3→R1); Fenvix stessa resta "regge con condizioni (debole)" (J5, P3). Il 14/12 pomeriggio il filtro cambia due volte: alle 13:47 "si copia in settimane → scarta" (giri W, X, Z primo passaggio, 15), poi alle 14:06-14:16 il nuovo filtro di Mirco a 4 punti (mercato paga; prodotto vero richiede mesi/anni; il cliente non se lo fa in casa, manutenzione come difesa; angolo servito male con chi c'è dentro) usato nei giri Y, 16 e Z secondo passaggio. Esiti finali: UE4 Vanta→NIS2 italiano (1°, passa debole), UE7 esoneri INPS (2°), UE6 FSE 2.0 (3°), UE5 EvenUp (4°); giro Z: osservabilità agenti on-premise per clienti regolati UE, review codice AI su Azure DevOps Server, gateway modelli con prova di uscita DORA (revisore: ultimo giro non pulito, Elestio gestisce già Langfuse on-premise).

Ordine dei giri (date dal testo; ora di primo commit in UTC tra parentesi; ora italiana = UTC+1):
| Giro | Data/ora (testo) | Primo commit file | Cosa cercava | Prefisso schede |
|---|---|---|---|---|
| 1 (primo giro largo) | 13/12, 20:05-20:15 it. | registro 19:05 / istr.-ricercatori 19:14 UTC 13/12 | 6 temi larghi: A memoria, B GPU, C energia, D risparmio a %, E spesa token, F oltre l'infrastruttura (CVE kernel/CRA). Messo da parte alle 20:07 per cambio obiettivo, non scartato | A-F |
| 2 | 13/12 sera (domanda di Mirco 20:07; registro 20:20-20:35 it.) | 19:24 UTC | Fenvix contro ScaleOps: cosa facciamo di diverso e meglio nello stesso mercato | G1-G4 |
| 3 | 13/12 sera (domanda 20:16-20:18; dalle 20:40) | 19:26 UTC | Mappa dei mercati emergenti con carenza e molti nuovi attori, senza vincolo di settore | H1-H4 |
| 4 | 13-14/12 notte (registro 20:36-21:00 it.) | 19:48 UTC | Avvocato del diavolo poi difensore su un candidato, domande 1-7, verdetto regge/cade | I1-I5 |
| 5 | 13/12, 20:50-21:05 it. (solo registro, nessun file istruzioni nel gruppo) | — | Approfondimenti J1-J5 (memoria a livelli, frigoriferi, dazi USA, aiuti energia PMI, Fenvix vs ScaleOps) | J1-J5 |
| 6 | 13/12, 21:06-21:20 it. (solo registro) | — | K1-K5 (modelli piccoli, memoria hosting, mercati mancanti, RL, CRA backport) | K1-K5 |
| 7 | non presente né nel registro né nel gruppo (buco nella numerazione; forse il giro del memo `ricerca-prodotto-14-12.md`, non verificato) | — | — | — |
| 8 | 13-14/12 notte, dopo il memo | 21:17 UTC | Approfondire i 3 candidati del memo `ricerca-prodotto-14-12.md` e cercare quelli sfuggiti; ricerca solo fino alle 12:00 del 14/12 | M1-M5 |
| 9 | 14/12 notte | 21:56 UTC 13/12 | Approfondire i candidati nuovi del giro 8 e cercarne altri | N1-N3 |
| 10 | 14/12 notte | 22:31 UTC | Chiudere i dubbi che decidono i candidati 1 e 2 | O1-O3 |
| 11 | 14/12 notte | 22:54 UTC | Misure del kernel tarato, candidati sfuggiti, novità su Fenvix | P1-P3 |
| 12 | 14/12 notte | 23:22 UTC | Candidati nuovi piccoli e cosa vendere per il candidato 1 | Q1-Q3 |
| 13 | 14/12 notte | 23:43 UTC 13/12 | Cosa vendere per il candidato 2, primi clienti del candidato 1, candidati sfuggiti (4ª passata) | R1-R3 |
| 14 | 14/12 notte (testo) | 11:03 UTC 14/12 | GPU negli stessi kW, rischio "fatto in casa", domande da investitore per il candidato 1 | S (nessuna voce nel registro) |
| W | 14/12, mandato 13:20, office-hours 13:30 UTC | 13:52 UTC | "Copia un prodotto che fa milioni e trova un angolo servito male" (Bumble/Tinder, Olix/NVIDIA) | W1-W5 (nessuna voce nel registro) |
| Z (1° passaggio) | 14/12, mandato 13:20 e 13:51, regola 13:47, office-hours 14:00 UTC | 14:50 UTC | Stesso mandato negli strumenti per agenti AI, vecchio filtro "si copia → scarta" | Z1-Z4 |
| X | 14/12, office-hours 14:05 UTC | 14:03 UTC | Stesso mandato in mercati emergenti e scarsità 2027 fuori RAM e dev tools (energia DC, GPU, sicurezza/AI Act, manodopera, logistica, salute, finanza) | X1-X4 (nessuna voce nel registro) |
| 15 | 14/12 (richiesta 13:20) | 14:48 UTC | Prodotti B2B americani con ricavi che servono male Italia/UE, dove una regola è angolo e difesa | UE1-UE3 (in origine Z1-Z7, rinominati) |
| Y | 14/12, mandato 14:06 e 14:09 ("Parti"), office-hours 14:15 UTC | 14:42 UTC | Confronto con il nuovo filtro a 4 punti: Blacksmith per GitLab contro ScaleOps/DRS per Proxmox | Y1, Y2 (nessuna voce nel registro) |
| 16 | 14/12, filtro 14:06-14:16 | 14:48 UTC | Le 4 coppie del giro 15 rivalutate con il filtro nuovo | UE4-UE7 |
| Z (2° passaggio) | 14/12, 14:20 UTC | 14:50 UTC | Rifare il giro Z con il nuovo filtro: sandbox, gateway, review codice AI, osservabilità/sicurezza agenti | Z6-Z9 |
Nota: le lettere W, X, Y, Z non sono cronologicamente "dopo" il 16: sono giri paralleli del 14/12 pomeriggio. Ordine per ora di mandato: W (13:30) → Z1 (14:00) → X (14:05) → Y (14:15) → Z2 (14:20); 15 e 16 sono lo stesso mandato delle 13:20 eseguito da un altro thread.

---

### `docs/ricerca-idee/istruzioni-giro10.md` (23 righe) — LETTO TUTTO
- Cosa contiene: istruzioni del giro 10 (14/12 notte): "chiudere i dubbi che decidono i candidati 1 e 2" del memo `ricerca-prodotto-14-12.md`. Testo identico a giri 8-14 tranne titolo e prefisso (O1001). Ruolo avvocato del diavolo (giro 4), max 40 WebSearch, ≥25 pagine intere, calcoli in Python e awk con `.out`.
- Decisioni con data: Mirco ha chiesto di continuare la sola ricerca fino alle 12:00 del 14/12; niente prove pratiche, spese, contatti (testo). Primo commit 2026-12-13.
- Numeri: max 40 ricerche, ≥25 pagine, risposta ≤300 parole (DICHIARATO, regole interne; etichetta mia).
- Domande aperte: quali sono i "dubbi che decidono" (non scritti qui; sono nel memo).
- Collegamenti: `docs/memos/ricerca-prodotto-14-12.md`, `istruzioni-ricercatori.md`, `istruzioni-giro4.md`, `registro.md`, `temi/`, `calcoli/`.

### `docs/ricerca-idee/istruzioni-giro11.md` (23 righe) — LETTO TUTTO
- Cosa contiene: giro 11 (14/12 notte): misure, candidati sfuggiti, novità su Fenvix. Stesso modello dei giri 8-14, prefisso P1001.
- Decisioni con data: come giro 10 (ricerca fino alle 12:00 del 14/12, Mirco). Primo commit 2026-12-13.
- Numeri: 40 ricerche, 25 pagine, 300 parole (regole; etichetta mia DICHIARATO).
- Domande aperte: nessuna scritta.
- Collegamenti: come giro 10.

### `docs/ricerca-idee/istruzioni-giro12.md` (23 righe) — LETTO TUTTO
- Cosa contiene: giro 12 (14/12 notte): candidati nuovi piccoli e cosa vendere per il candidato 1. Prefisso Q1001. Stesso modello.
- Decisioni con data: come giro 10. Primo commit 2026-12-13.
- Numeri: stessi limiti (40/25/300).
- Domande aperte: nessuna scritta.
- Collegamenti: come giro 10.

### `docs/ricerca-idee/istruzioni-giro13.md` (23 righe) — LETTO TUTTO
- Cosa contiene: giro 13 (14/12 notte): cosa vendere per il candidato 2, primi clienti del candidato 1, candidati sfuggiti (quarta passata). Prefisso R1001.
- Decisioni con data: come giro 10. Primo commit 2026-12-13.
- Numeri: stessi limiti.
- Domande aperte: nessuna scritta.
- Collegamenti: come giro 10.

### `docs/ricerca-idee/istruzioni-giro14.md` (23 righe) — LETTO TUTTO
- Cosa contiene: giro 14 (14/12 notte): GPU negli stessi kW, rischio "fatto in casa" e domande da investitore per il candidato 1. Prefisso S1001.
- Decisioni con data: come giro 10. Primo commit 2026-12-14 (11:03 UTC, cioè dopo la notte; il registro non ha una sezione "Giro 14").
- Numeri: stessi limiti.
- Domande aperte: esiti del giro 14 non riportati nel registro.
- Collegamenti: come giro 10.

### `docs/ricerca-idee/istruzioni-giro15.md` (46 righe) — LETTO TUTTO
- Cosa contiene: giro 15 (14/12): prodotti B2B americani con ricavi provati (2024-2026, YC e simili) che servono male Europa/Italia, dove una regola (GDPR, AI Act, NIS2, CRA, DORA, SdI/Peppol, PagoPA, SPID/CIE, CCNL, INPS...) è angolo e difesa. Ordine obbligatorio in 6 punti per ogni coppia: 1) primo filtro difesa (se basta "codice e qualche settimana" → scartata; difesa = dati, rete, integrazioni controllate, contratti, regole/certificazioni, fisica; attenzione se blocca anche noi), 2) ricavi, 3) angolo, 4) disponibilità a pagare, 5) motivo non-prezzo, 6) modello di prezzo a percentuale.
- Decisioni con data: richiesta di Mirco 14/12 13:20 "copia un prodotto che fa milioni e trova un angolo che serve male con mercato e con willingness to pay". Metodo "di Mirko". Primo commit 2026-12-14.
- Numeri: max 40 ricerche, ≥25 pagine, ≤300 parole; esempi di difese che bloccano anche noi: certificazione da 100 k€, dispositivo medico classe IIa, licenza bancaria (STIMATO, etichetta mia).
- Domande aperte: quali coppie passano (risposta nel memo `prodotti-usa-angolo-italia-14-12.md`).
- Collegamenti: `istruzioni-ricercatori.md`, `registro.md`, `strumenti/prendi.py`, `calcoli/`, `temi/`. Prefissi UE1001, UE2001, UE3001.

### `docs/ricerca-idee/istruzioni-giro16.md` (32 righe) — LETTO TUTTO
- Cosa contiene: giro 16 (14/12): le 4 coppie del giro 15 rivalutate con il filtro nuovo. Il vecchio primo filtro è sostituito da 4 punti: mercato paga; prodotto vero richiede mesi o anni; il cliente non se lo fa in casa (manutenzione come difesa, provata con quante volte cambia la regola); angolo servito male con modo diverso non di prezzo. Obbligo di mappare chi c'è nell'angolo con numeri. Esito: "passa forte/debole/non passa".
- Decisioni con data: filtro cambiato da Mirco il 14/12 ore 14:06-14:16. Primo commit 2026-12-14.
- Numeri: max 30 ricerche, ≥20 pagine, ≤250 parole (regole; DICHIARATO, etichetta mia).
- Domande aperte: nessuna scritta.
- Collegamenti: `istruzioni-ricercatori.md`, `istruzioni-giro15.md`, `strumenti/prendi.py`, `calcoli/`, `temi/`.

### `docs/ricerca-idee/istruzioni-giro2.md` (40 righe) — LETTO TUTTO
- Cosa contiene: giro 2 (13/12 sera): Fenvix contro ScaleOps. Descrive il prodotto `fenvixd` (programma su ogni server che libera la RAM delle sandbox degli agenti AI mentre aspettano) e ScaleOps (stessa cosa su Kubernetes dal 17-26/11/2026: swap della memoria dell'agente fermo, abbassa la memoria riservata del pod, la riporta al risveglio). Chiede cosa facciamo di diverso e meglio nello STESSO mercato; se diciamo "ScaleOps non fa X" va provato il perché (se è perché non ci sono soldi, idea scartata). "Stile Olix". Domande da investitore (perché noi, cosa in più, perché più forti, cosa testare, perché non se lo rifanno con Claude e open source).
- Decisioni con data: domanda di Mirco 13/12 20:07: "Fenvix va avanti". Avviso: i memo esistenti hanno letto le pagine con uno strumento che riassume, ogni fatto va riletto con `prendi.py` e le differenze messe in evidenza. Primo commit 2026-12-13.
- Numeri: ScaleOps Series C 130 M$, valutazione circa 800 M$ (RIPORTATO, etichetta mia); ≥25 pagine, ≤300 parole.
- Domande aperte: tutte le domande da investitore elencate.
- Collegamenti: `istruzioni-ricercatori.md`; memo `scaleops-agenti.md`, `scaleops-cosa-fa-in-piu.md`, `concorrenti-microvm.md`, `clienti-con-nomi.md`, `agenti-modo-diverso.md`, `rischio-ai-rifare-software.md`, `v1-difesa-tempi.md`, `agenti-revisione-ceo-13-12.md`, `agenti-mercato.md` (in `docs/memos/`).

### `docs/ricerca-idee/istruzioni-giro3.md` (30 righe) — LETTO TUTTO
- Cosa contiene: giro 3 (13/12 sera): mappa dei mercati emergenti in generale (crescono in fretta, carenza, molti nuovi attori; esempio Olix nei chip per inferenza), agenti AI solo come esempio. Filtro fisso: solo software, Claude + fondatore, pilot poi percentuale. Consegna: tabella mercati (crescita, carenza, nuovi attori e soldi 2025-2026, chi paga, se entra un prodotto solo software) e 3-5 schede con i quattro controlli.
- Decisioni con data: domanda di Mirco 13/12 20:16-20:18. Regola: solo WebSearch; se il limite è finito NON usare altri motori (aggirare vietato). Primo commit 2026-12-13.
- Numeri: ≥25 pagine, 3-5 mercati, ≤300 parole.
- Domande aperte: quali mercati approfondire (scelta rinviata a dopo la mappa).
- Collegamenti: `istruzioni-ricercatori.md`, `temi/`.

### `docs/ricerca-idee/istruzioni-giro4.md` (38 righe) — LETTO TUTTO
- Cosa contiene: giro 4 (13-14/12 notte): approfondire un candidato "fino a farlo reggere o cadere". Ruolo: prima avvocato del diavolo, poi difensore. Le 7 domande riusate dai giri 8-14: 1 concorrenti (pagina letta, soldi, clienti, prezzi), 2 fatto in casa?, 3 chi paga e quanto vale il risparmio (calcolo in `calcoli/` rifatto in un secondo modo), 4 difendibile contro "lo rifaccio con Claude e open source", 5 domande da investitore/"stile Olix", 6 cosa testare, 7 verdetto "regge / regge con condizioni / cade" (mai "cade" senza prove).
- Decisioni con data: regole di Mirco: concorrente non è scarto; "non lo fa" va spiegato; non si cambia mercato per scappare dal concorrente. Primo commit 2026-12-13.
- Numeri: max 40 ricerche su un tetto condiviso con altri 4 ricercatori; ≥25 pagine; ≤300 parole.
- Domande aperte: nessuna scritta.
- Collegamenti: `istruzioni-ricercatori.md`, `fonti/`, `calcoli/`, `temi/`.

### `docs/ricerca-idee/istruzioni-giro8.md` (23 righe) — LETTO TUTTO
- Cosa contiene: giro 8 (13-14/12 notte): approfondire i tre candidati del memo e cercare quelli sfuggiti. Primo dei file con modello fisso (giri 8-14); prefisso M1001. Introduce l'obbligo di guardare `registro.md` e `temi/` prima di cercare e di non mettere il nome del progetto nelle ricerche.
- Decisioni con data: memo `ricerca-prodotto-14-12.md` con tre candidati, nessuno "da costruire"; Mirco: sola ricerca fino alle 12:00 del 14/12. Primo commit 2026-12-13.
- Numeri: 40/25/300.
- Domande aperte: nessuna scritta.
- Collegamenti: memo `ricerca-prodotto-14-12.md`, `istruzioni-ricercatori.md`, `istruzioni-giro4.md`, `registro.md`, `temi/`, `calcoli/`.

### `docs/ricerca-idee/istruzioni-giro9.md` (23 righe) — LETTO TUTTO
- Cosa contiene: giro 9 (14/12 notte): approfondire i candidati nuovi del giro 8 e cercarne altri. Prefisso N1001. Stesso modello.
- Decisioni con data: come giro 8. Primo commit 2026-12-13.
- Numeri: 40/25/300.
- Domande aperte: nessuna scritta.
- Collegamenti: come giro 8.

### `docs/ricerca-idee/istruzioni-giroW.md` (65 righe) — LETTO TUTTO
- Cosa contiene: giro W (14/12): "copia un prodotto che fa milioni e trova un angolo che serve male" (esempi di Mirco: Bumble/Tinder, Olix/NVIDIA). Registro gstack office-hours (modalità startup): prova di realtà (nessun cliente, utente, pagamento; contatti esclusi da Mirko → memo, non progetto), Q2 come risolvono oggi, Q3 chi esattamente ("le PMI" non è un angolo), 5 premesse, 3 alternative di metodo. Consegna per prodotto: ricavi dimostrati, cosa fa, angolo, disponibilità a pagare, motivo non-prezzo, cosa lo chiude; classifica finale.
- Decisioni con data: mandato Mirco 14/12 13:20. Office-hours fatto da Claude il 14/12 13:30 UTC, ogni scelta "deciso da Claude, da rivedere": premessa 1 "fa milioni" = ricavi dimostrati, soldi raccolti non bastano; premessa 2 angolo provato dalle pagine del prodotto; premessa 3 disponibilità a pagare = soldi già spesi; premessa 4 motivo = modo diverso, non sconto; scelta metodo A (partire dai prodotti con ricavi provati), B e C dentro A. Niente WebFetch.
- Numeri: max 40 ricerche, ≥20 pagine, ≤300 parole.
- Domande aperte: quali coppie sono le 3 più forti (nel memo `copia-prodotto-angolo-14-12.md`, citato dal giro Z).
- Collegamenti: `istruzioni-ricercatori.md`, `registro.md`, `temi/`, `calcoli/`; "tre idee dell'altro thread".

### `docs/ricerca-idee/istruzioni-giroX.md` (85 righe) — LETTO TUTTO
- Cosa contiene: giro X (14/12): stesso mandato nei mercati emergenti e scarsità del 2027 fuori RAM e strumenti per sviluppatori. Elenca i già chiusi (RAM in tutte le varianti; aiuti energetici micro imprese; rimborsi dazi USA; agenti vocali) e i già guardati (CRA e kernel, F-gas, CBAM acciaio, batterie, freddo industriale, recupero fatture SdI, kW interrompibili, Hammerhead, CPU, SSD/NAND, dischi, acqua, tecnici, IPv4). Office-hours con filtro 1 "difesa prima di tutto" (se basta codice e qualche settimana → scartato), filtro valido anche contro di noi. Temi X1 energia/DC, X2 GPU e materiali, X3 sicurezza/compliance AI, X4 manodopera/logistica/salute/finanza.
- Decisioni con data: office-hours Claude 14/12 14:05 UTC, "deciso da Claude, da rivedere"; lezione dal giro W: la difesa di Blacksmith (scala e hardware) arriva dopo aver vinto, serve una difesa dal primo giorno; scelta metodo A con B e C come lenti. Nota: "RAM in tutte le varianti" dichiarata chiusa qui (chi l'abbia deciso non è scritto). Primo commit 2026-12-14.
- Numeri: max 40 ricerche, ≥20 pagine, ≥5 prodotti per tema, ≤300 parole.
- Domande aperte: quali coppie passano il filtro 1 (nessun esito nel registro).
- Collegamenti: `registro.md`, `temi/R3-candidati-sfuggiti-4.md`, `istruzioni-ricercatori.md`, `calcoli/`.

### `docs/ricerca-idee/istruzioni-giroY.md` (91 righe) — LETTO TUTTO
- Cosa contiene: giro Y (14/12): confronto alla pari tra A) Blacksmith per GitLab (runner CI veloci con cache accanto per team GitLab) e B) ScaleOps/DRS per Proxmox (memoria e carico automatici per aziende medio-grandi che lasciano VMware dopo gli aumenti Broadcom). Applica la regola a 4 punti di Mirco, che sostituisce il primo filtro di W/X. Office-hours con Q2/Q3, 7 premesse (si guardano tutti e 4 i punti; per B i ricavi di VMware intera non valgono per DRS; fattibilità per noi; prova più piccola con costo). Consegna in 8 punti.
- Decisioni con data: Mirco 14/12 14:06 e 14:09 ("Parti"). Office-hours Claude 14/12 14:15 UTC, "deciso da Claude, da rivedere"; scelta A (due ricercatori in parallelo). Primo commit 2026-12-14.
- Numeri: max 35 ricerche, ≥20 pagine nuove, ≤300 parole. Fonti già lette citate: W1025 (bilanciatore Proxmox 9.2), W1026 (ProxLB), W1027, O2072, O2073, Q3001, W2001-W2050, W3001, W3027.
- Domande aperte: esito di A contro B (non nel registro).
- Collegamenti: `docs/memos/copia-prodotto-angolo-14-12.md`, fonti W4xxx/W5xxx, schede J1, O1, P1, R2, `registro.md`, `istruzioni-ricercatori.md`.

### `docs/ricerca-idee/istruzioni-giroZ-nuovo-filtro.md` (70 righe) — LETTO TUTTO
- Cosa contiene: secondo passaggio del giro Z (14/12 14:20 UTC). Spiega che il vecchio filtro era sbagliato secondo Mirco (vuole un prodotto che richiede mesi o anni, la versione base non conta) e che il primo passaggio (memo `strumenti-agenti-copia-14-12.md`, schede Z1-Z4) aveva scartato quasi tutto: va rifatto. Nuovo filtro a 4 punti, più "le domande che mi sono fatto da solo" (Mirco: "ti fai 100 domande da solo e poi mi rispondi"). Temi Z6 sandbox agenti, Z7 gateway agenti, Z8 review codice AI (GitLab self-managed, Bitbucket, Azure DevOps, Gerrit, chi non può mandare il codice fuori), Z9 osservabilità/sicurezza agenti più SecNumCloud, AgID, ACN.
- Decisioni con data: filtro corretto da Mirco 14/12 14:06-14:16 UTC, "approvato da Mirko"; office-hours Claude 14:20 UTC: la difesa non deve esistere dal primo giorno, basta che il prodotto vero richieda mesi/anni e che mantenerlo sia pesante. Escluso il risparmio RAM.
- Numeri: Daytona circa 100 M$ di run rate "secondo la fonte" [G2022] (RIPORTATO); LiteLLM ARR oltre 25 M$ [E046] (RIPORTATO, etichetta mia); max 40 ricerche, ≥20 pagine, ≤300 parole.
- Domande aperte: coppie che passano (esito nel registro: 3 coppie).
- Collegamenti: `docs/memos/strumenti-agenti-copia-14-12.md`, schede `temi/Z1-*`...`Z4-*`, fonti Z3026, Z3027, Z3050, Z3051, Z3052, G2022, E046, schede G2, G3, E, H1, `registro.md`, `istruzioni-ricercatori.md`.

### `docs/ricerca-idee/istruzioni-giroZ.md` (87 righe) — LETTO TUTTO
- Cosa contiene: giro Z primo passaggio (14/12): prodotti da copiare negli strumenti per agenti AI (valutazione, osservabilità, sicurezza, sandbox, dati, integrazioni, review codice, test, costi token). Già fatto, da non rifare: Blacksmith e runner CI (giro W), risparmio RAM agenti, esecuzione speculativa dei tool, piattaforma costi Kubernetes "alla Bumble". Ordine obbligatorio in 5 punti con primo filtro difesa. Temi Z1 integrazioni (Composio, Merge, Nango, PSD2, gestionali italiani), Z2 dati (Exa, Tavily, Firecrawl, Mercor, Surge, Scale), Z3 sicurezza/regole (Lakera, Noma, AI Act, ISO 42001, ACN, BSI C5, SecNumCloud), Z4 strumenti di sviluppo (Braintrust, Langfuse, CodeRabbit, OpenRouter, E2B, QA Wolf).
- Decisioni con data: mandato Mirco 14/12 13:20 e 13:51; regola dell'ordine approvata da Mirco 14/12 13:47; office-hours Claude 14:00 UTC, "deciso da Claude, da rivedere": premessa 2 "nel software per sviluppatori di agenti quasi tutto si copia con codice: la maggior parte cadrà al filtro 1"; scelta metodo A con B dentro. Superato dal secondo passaggio (registro: memo "superato").
- Numeri: max 40 ricerche, ≥20 pagine, ≤300 parole.
- Domande aperte: nessuna (superato).
- Collegamenti: `docs/memos/copia-prodotto-angolo-14-12.md`, `registro.md`, schede E, G2, G3, H1, H3, I4, `istruzioni-ricercatori.md`, `calcoli/`.

### `docs/ricerca-idee/istruzioni-ricercatori.md` (45 righe) — LETTO TUTTO
- Cosa contiene: regole di base per tutti i ricercatori (13-14/12). Obiettivo: prodotti solo software, scritti da Claude, un fondatore, niente esperti né hardware; pilot a prezzo fisso poi percentuale del risparmio verificato. "Stile Olix". Metodo di lettura obbligatorio: WebSearch, mai WebFetch; scaricare con `prendi.py` in `fonti/<ID>.txt`; leggere tutto con `sed -n` a blocchi di 250 righe (niente grep o head al posto della lettura); pagine bloccate dichiarate; fatto/numero del venditore/deduzione distinti; niente "Fenvix" nelle ricerche; niente scritture in `/mnt/project-files`; niente commit. Scheda per idea: cosa vendiamo e a chi, i 4 controlli, modo diverso, esito (forte/debole/scartato).
- Decisioni con data: regole fissate da Claude per i ricercatori (autore non scritto). Primo commit 2026-12-13.
- Numeri: 15-25 pagine lette per intero (DICHIARATO, regola; etichetta mia).
- Domande aperte: nessuna.
- Collegamenti: `strumenti/prendi.py`, `fonti/`, `temi/`. Nota: i percorsi sono `/home/user/fenvix/...` (non `/home/claude/fenvix`).

### `docs/ricerca-idee/registro.md` (175 righe) — LETTO TUTTO
- Cosa contiene: registro di ogni idea guardata dal 13/12 sera al 14/12, con esito e perché. Riga 0: Fenvix candidato (ScaleOps dal 26/11/2026 prova la domanda). Sezioni: primo giro largo (6 temi A-F), giri 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, giri 15-16 (UE4-UE7), giro Z (due passaggi). Mancano sezioni per giri 7, 14, W, X, Y. Per i giri 1-6 è scritto che le schede non sono passate da gstack né dal revisore esterno; dal giro 8 "Revisione: nel giro del memo aggiornato"; giri 15-16 plan-ceo-review + 6 giri revisore (ultimo pulito); giro Z revisore 5 giri, ultimo non pulito.
- Decisioni con data (principali):
  - 13/12 sera, Mirko: un concorrente non è motivo di scarto; si scarta solo senza vantaggio chiaro o segmento diverso con soldi.
  - 13/12 20:07, Mirco: cambio obiettivo, primo giro (A-F) messo da parte, non ucciso.
  - 13/12 giro 3: strumento di ricerca di riserva `cerca.py` (Bing) scritto e tolto senza uso, aggirare il tetto è vietato (Claude).
  - Giro 4: I3 agenti vocali a percentuale **cade (decisione a Mirko)**; I1, I2, I4, I5 reggono con condizioni.
  - Giro 5: J2 solo spostamento del freddo **cade**; J3 rimborsi dazi USA **cade (decisione a Mirko)**; J4 micro imprese **cade sui numeri**; J1, J5 reggono con condizioni.
  - Giro 6: K1 metodo diverso **cade (decisione a Mirko)**; K4 Fenvix nei rollout RL **cade come mercato principale (decisione a Mirko)**; K3 nuovo candidato forte (provare le patch su copia del server per banche).
  - Giri 8-13: memoria a livelli KVM e CRA kernel sempre "regge con condizioni"; P3 Fenvix "regge con condizioni, più debole".
  - Giri 15-16 (14/12 pomeriggio): UE4 Vanta→NIS2 1°, UE7 MainStreet/Gusto→esoneri INPS 2°, UE6 Abridge/Redox→FSE 2.0 3°, UE5 EvenUp 4°, tutti "passa debole".
  - Giro Z: memo primo passaggio superato; secondo passaggio 3 coppie.
- Numeri (tutti RIPORTATI dalle schede, etichetta mia salvo dove indicato):
  - Pagine lette primo giro: A 38 (13 bloccate), B 30 (10), C 44+4 (13), D 34 (9), E 38 (9), F 29+2 (10); giro 2: G1 48, G2 41, G3 49, G4 27; giro 3: H1 37, H2 34, H3 43, H4 28 (DICHIARATO dai ricercatori).
  - ScaleOps AWS Marketplace 4.167 $/mese più 9 $ per unità (DICHIARATO). Ambar: recupero stile ScaleOps 5,2x agenti per server, segnali del modello +3/+14% densità (RIPORTATO). AgentZip -88,55% contro -51,24% KSM+zswap (RIPORTATO, preprint su 1 server).
  - Spesa AI aziende 33 → 177 mld $ (Menlo 2026); Retell 100 M$ ricavi (DICHIARATO); dazi USA 166 mld $ da rimborsare; energia Italia 2026 +117,5% (RIPORTATO).
  - I1 valore per cliente medio 3-57 mila $/anno (STIMATO); 481 CVE con Claude per 192 $ (RIPORTATO); OpenAI chiude il fine-tuning self-serve il 15/12/2026 (RIPORTATO).
  - J1 risparmio ~15.700 $ per host da 1 TB (STIMATO); NVMe rincarato 6,5x (RIPORTATO); J2 spostamento ~2% bolletta (8 mila €/anno), prodotto completo 30-95 mila €/sito, quota 2-13 M€/anno (STIMATO); J4 micro da 10 MWh ~327 €/anno (STIMATO); J5 attese corte 15-26% del tempo acceso (RIPORTATO).
  - K3 >100.000 CVE nel 2026 contro 48.000 nel 2025 (RIPORTATO); K4 RAM sandbox = 3,3-3,7% del costo GPU (STIMATO da dati Amazon Sandman); K5 CIP 20.000 $/scheda/anno (DICHIARATO); Applied Compute 4,5 mld $ (RIPORTATO); Hostinger ~30 settimane di attesa server (RIPORTATO).
  - M1 Azure Coach fino a circa +26% VM in simulazione (RIPORTATO); 172-3.773 €/anno per host (STIMATO); M4 NXP/Timesys 25.000 $ a scheda (DICHIARATO), studi LLM 62-80% (RIPORTATO).
  - O2 Hetzner -15% Helsinki, Contabo -5-11% (RIPORTATO); 250-380 provider medi UE (STIMATO); O3 72-139 stable di arretrato (MISURATO/RIPORTATO, etichetta mia RIPORTATO); 6.1 e 6.6 finiscono a dicembre 2027.
  - P1 gratuito misurato 1,25-1,59x, VMware dichiara 2x (RIPORTATO/DICHIARATO); prova a 40-185 $ a settimana (STIMATO); P3 Blaxel pausa dopo circa 5 s, ripresa in 25 ms (DICHIARATO).
  - Q1 Texas 0,05% tasso d'errore, recuperato 0,00038% (RIPORTATO); 0,005-6 k€ per cliente mediano in 2 anni (STIMATO); Q2 52-737 € a negozio dal basso, 589-2.227 € dall'alto, non coincidono (STIMATO); Q3 pilot 10 host × 3 mesi a 431-5.825 €, poi 25% del valore, 172-2.330 € per host l'anno (STIMATO).
  - R1 Timesys 23 k€ per scheda l'anno (2020), CIP 9,2 k€, freelance 90 €/h (DICHIARATO); pilot 3,6-10,8 k€, 3,6-13,5 k€ per ramo l'anno (STIMATO); R2 16 provider con segnali, 87 provider UE27 nell'elenco Virtualizor, 35.700-134.000 host KVM (STIMATO); R3 26-306 k$ per MW l'anno (STIMATO, ipotesi).
  - UE4 5-6 cambi ACN in 18 mesi; UE7 19 atti in 30 mesi; UE6 33 versioni del Gateway, 43 connettori di 38 fornitori; UE5 7,0 mld €/anno pagati (RIPORTATO).
- Domande aperte: K3 "da testare"; P1 prova 1 "serve il sì"; M5 batterie MACSE "non approfondito, il 'cade' della scheda non era provato"; Q2 software "indiretto" in Italia non confermato; UE5 angolo non provato; giro Z ultimo giro del revisore non pulito (Elestio gestisce già Langfuse on-premise); giri 14, W, X, Y senza esiti nel registro.
- Collegamenti: `fonti/`, `temi/` (A-F, G1-G4, H1-H4, I1-I5, J1-J5, K1-K5, M1-M5, N1-N3, O1-O3, P1-P3, Q1-Q3, R1-R3, UE1-UE7, Z1-Z4, Z6-Z9), `docs/handoff.md`, `istruzioni-giro15.md`, `istruzioni-giro16.md`, memo `prodotti-usa-angolo-italia-14-12.md`, `strumenti-agenti-copia-14-12.md`, `strumenti-agenti-nuovo-filtro-14-12.md`. Git: commit dal 2026-12-13 19:05 UTC al 2026-12-14 14:51 UTC; un commit rinomina i prefissi Z1-Z7 in UE1-UE7 ("Z usato da un altro thread").

### `docs/ricerca-idee/strumenti/F_calcolo_triage_kernel.py` (18 righe) — LETTO TUTTO
- Cosa contiene: calcolo del tema F: ore di triage manuale delle CVE del kernel Linux per UNA configurazione di prodotto in un anno, dopo il filtro automatico. Due modi: semestre 2026 ×2 e 60/settimana ×52. Varia residuo (5-10%) e ore per decisione (2-4 h); costo 84 $/h. Dichiarato "stima, NON verificata sul campo".
- Decisioni con data: nessuna decisione; primo commit 2026-12-13.
- Numeri: CVE kernel 1ª metà 2026 = 2308 [F032] (RIPORTATO); ~60/settimana nel 2024-25 [F011] (RIPORTATO); filtro CIP 90-95% non rilevanti [F011] (RIPORTATO); 2-4 h per decisione e 84 $/h [F035] (DICHIARATO da un venditore AppSec USA, "NON verificato"). Risultati che ho ricalcolato con awk (non ho eseguito il programma): modo 1 (4616 CVE/anno) → 231-462 CVE da valutare, 462-1.846 h, 38.774-155.098 $/anno; modo 2 (3120 CVE/anno) → 156-312 CVE, 312-1.248 h, 26.208-104.832 $/anno (STIMATO).
- Domande aperte: le ore per decisione vengono da un venditore non-kernel; i due modi non sono indipendenti nei dati (stesso filtro e stessa tariffa).
- Collegamenti: fonti F032, F011, F035; scheda tema F; I5, K5.

### `docs/ricerca-idee/strumenti/prendi.py` (44 righe) — LETTO TUTTO
- Cosa contiene: strumento che scarica una pagina intera con curl (timeout 60 s, user-agent Chrome), converte PDF con `pdftotext -layout` o HTML con BeautifulSoup (toglie script/style/noscript/svg), salva tutto il testo in `fonti/<id>.txt` con in testa URL, data UTC e stato HTTP, e stampa righe e parole. Scopo: evitare i riassunti di WebFetch.
- Decisioni con data: scelta di leggere solo pagine intere (primo commit 2026-12-13 19:05 UTC, insieme al registro).
- Numeri: timeout 60 s (MISURATO no, parametro; etichetta mia DICHIARATO).
- Domande aperte: nessuna; dipende da `bs4`, `curl`, `pdftotext`.
- Collegamenti: `fonti/`, `/tmp/prendi_raw/`.

---

Conteggio: 21 file LEGGI letti per intero su 21; 0 file DATI catalogati su 0; non letti: nessuno.
