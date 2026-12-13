# Revisione gstack `plan-ceo-review` della tabella di marcia (13/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- La revisione CEO completa della tabella di marcia del mattino del 13/12, con tre giri del revisore esterno e le righe di realtà controllate.

**NON verificato (o non trattato):**
- È la revisione della versione 2 della tabella di marcia: le versioni 3 e 4 (direzione ScaleOps, stima 6,5-10,5 settimane) hanno le loro revisioni nel piano v1.
- 6 affermazioni erano non verificate al momento della revisione (riga premise-table), tra cui i numeri parziali della prova 6, poi superati.
- Le durate sono stime.

Skill: gstack `plan-ceo-review`, completa (audit, Step 0 0A-0I, sezioni 1-11, revisore esterno). Modalità HOLD SCOPE. Profondità: strategia (la tabella di marcia non progetta codice). Le scelte ai punti di approvazione sono "deciso da Claude, da rivedere" (`CLAUDE.md`, sezione gstack).
Piano rivisto: `docs/memos/tabella-di-marcia.md`.
Nota: la prima versione della pagina (13/12, ore 10:14) ha avuto una revisione accorciata (solo revisore esterno, 9 obiezioni). Questa revisione la sostituisce.

## Audit iniziale
- Ramo `claude/agenti`, ultimo commit `febd712` (CLAUDE.md). Nessuno stash, nessun `TODOS.md`, nessun design doc di gstack, nessun apprendimento salvato.
- Offerta di `/office-hours` prima della revisione: saltata (deciso da Claude): il problema e le strade sono già nei memo agenti, e la tabella di marcia non è un'idea nuova.
- Impostazioni gstack chieste dalla skill: telemetria spenta (nessun dato esce, deciso da Claude per riservatezza); suggerimenti "core".
- Ricerca di contesto (Landscape check), 3 ricerche:
  - Livello 1 (strada nota): gli ottimizzatori di Kubernetes (ScaleOps, Cast AI) usano un agente sul nodo + richieste di memoria abbassate.
  - Livello 2 (trovato): l'SDK di Claude ha già gli hook giusti (`PostToolBatch` = inizio attesa del modello); OpenHands manda `ConversationStateUpdateEvent` e `TokenEvent` via websocket; il ridimensionamento dei pod senza riavvio è stabile da Kubernetes 1.35.
  - Livello 3 (primi principi): la nostra differenza possibile è nei segnali presi dentro l'agente; ma anche "capire l'attesa dal traffico" va provato, perché toglie la riga di integrazione.

## 0A. Premessa
- Problema vero: Mirco non vede cosa si costruisce e se si può fare qualcosa in parallelo. La tabella risponde direttamente.
- Costo del non fare niente: settimane di attesa senza preparare la v1, oppure (peggio) scheletro Go scritto per la variante sbagliata.
- Premessa nascosta da sfidare: "il prodotto è congelare". I numeri parziali della prova 6 (F 8 contro K 16 e S 28, non rivisti) la mettono in dubbio. La tabella lo dice in tappa 0. **OK.**

## 0B. Cosa esiste già (righe di realtà)
| Riga | Esito | Prova |
|---|---|---|
| premise-table | finding: 6 affermazioni non verificate (unverified=6) | abbassare la memoria di un pod acceso; swap dei nodi solo su cgroup v2 (non riletto oggi); errore nel confronto con K (riferito dal coordinatore); numeri K/S/F (checklist di un altro thread); valori di stato di OpenHands; stime di durata |
| already-done | pass | `git log origin/claude/agenti`: nessun lavoro su B o A già fatto; prototipo Python in `lab/exp9-densita-vera/script/fenvixd.py` |
| surface-check | pass | nomi degli hook verificati sulla pagina dell'SDK; eventi OpenHands sulla pagina dell'SDK |
| binding-decisions | pass | decisioni di Mirko: prodotto e cliente fissi; niente interviste; niente brevetti; v1 in Go dopo la prova 6. Rispettate |
| numbers | finding: K 16 / S 28 / F 8 vengono dalla checklist del thread della prova 6, non ricalcolati; soglia 21 = 1,3 × 16 ricalcolata [calcolo a mano] | `lab/exp9-densita-vera/PIANO.md` "Regola" |
| deferred-asks | pass | nessuna issue collegata |
| pr-count | n/a | nessuna PR: il lavoro va sul ramo |

## 0C. Dove porta
```
  OGGI                          QUESTA TABELLA                     TRA 12 MESI
  prototipo Python, cgroup v1   variante scelta con dati rivisti   fenvixd in Go nei pilot a pagamento,
  numeri parziali non rivisti   + B (v2/K8s) e A (segnali) pronti  risparmio misurato per fattura,
  nessun segnale reale          prima di scrivere Go               cervello nel cloud Fenvix
```
La tabella va nella direzione giusta. **OK.**

## 0D. Alternative (deciso da Claude, da rivedere)
| Impegno | A) piano attuale | B) niente in parallelo | C) parto anche con scheletro Go e demo |
|---|---|---|---|
| Lavori paralleli | B + A | nessuno | B + A + scheletro Go + demo |
| Rischio di rifare lavoro | basso (B e A valgono per ogni variante) | nessuno | alto (Go e demo dipendono dalla variante) |
| Tempo guadagnato | 1-2 settimane sulla tappa 2 [stima] | 0 | di più solo se la variante non cambia |
| Sforzo | M | S (nessun lavoro) | L |
Scelta: **A**, perché B e A servono a qualsiasi variante, mentre lo scheletro Go e la demo si rifarebbero se vince S invece di F. Nota: le opzioni sono diverse per tipo, non per copertura.

## 0E. Modalità
HOLD SCOPE: la tabella non aggiunge funzioni al prodotto, ordina lavori già decisi; HOLD controlla guasti e rischi di ogni tappa, cosa che SELECTIVE EXPANSION farebbe proponendo aggiunte che Mirco non ha chiesto. Comando gstack: "Mode: HOLD SCOPE; approved decisions: none." Nessuna nuova scelta di approccio oltre 0D.

## 0G. Controlli HOLD
1. Complessità: B e A sono due lavori piccoli e separati. OK.
2. Minimo necessario: B è il solo che blocca la v1. A si può spostare, ma costa poco e non dipende da niente. Tenuto.
3. Requisiti da non perdere: soglia della prova 6 scritta prima; "mai chiudere senza dati" (F non si chiude); nessun tocco alla prova 6. Tutti nel piano.

## 0I. Interrogazione nel tempo
- Giorno 1 di B: serve una macchina cgroup v2. Non l'abbiamo: decisione di spesa di Mirko. **Blocco di fattibilità**, scritto nel piano.
- Giorni 2-3 di B: Kubernetes con swap su un nodo singolo (kind/k3s su VM). Sorpresa possibile: il ridimensionamento verso il basso della memoria potrebbe non essere permesso o richiedere il riavvio. Da provare per primo.
- Giorni 1-3 di A: gli hook dell'SDK di Claude girano dentro il processo dell'agente: serve un modo di parlare con fenvixd (socket). Il prototipo ha già un socket unix (`PIANO.md`, punto 9).
- Settimana 6+ (v1): ci si chiederà di aver previsto il cane da guardia e l'uscita sicura (F14). Sono nella tappa 2.

## Sezione 1. Architettura
```
  agente (SDK Claude / OpenHands) --segnali--> fenvixd (nodo) --cgroup v2--> sandbox
          |                                        |   \--> kubelet (richieste di memoria)
          +--stream (TokenEvent) -----------------+    \--> cloud Fenvix (metadati, misura)
```
- Punto unico di guasto: fenvixd sul nodo. Coperto dal cane da guardia in tappa 2.
- Percorso di errore: segnale perso → la sandbox resta congelata fino alla prima richiesta (scongelamento all'anteprima, già nel prototipo). OK.
- Valore degli artefatti: la tabella stessa serve a Mirco per decidere la spesa di B; si ritira quando la v1 parte. OK.
Nessun nuovo problema oltre a quelli già nel piano.

## Sezione 2. Mappa degli errori (per tappa)
| Tappa / lavoro | Cosa può andare storto | Cosa fa il piano |
|---|---|---|
| Prova 6 | numeri cambiano dopo la correzione di K | tappa 0 dice "non rivisti", soglia provvisoria |
| Prova 6 | F perde per un difetto del banco | diagnosi prima di scegliere; F non si chiude |
| B | `memory.reclaim` o freezer v2 non funzionano come su v1 | B serve a scoprirlo prima del Go |
| B | abbassare la memoria di un pod acceso non è permesso | **GAP**: senza, il risparmio in soldi va cercato in un altro modo (per esempio meno nodi tramite Karpenter, come ScaleOps). Aggiunto come domanda di B |
| A | hook dell'SDK lenti o assenti in qualche versione | prova su una versione fissata |
| v1 | fenvixd muore con sandbox congelate | cane da guardia |
| v1 | risvegli in massa → OOM | limite ai risvegli, uscita sicura |

## Sezione 3. Sicurezza
- DaemonSet con privilegi alti: probabilità alta di revisione lunga dal cliente, impatto alto. Mitigato in parte (permessi elencati, swap cifrato in v1).
- Hook nell'agente: l'aggancio vede i nomi degli strumenti, non deve mandare argomenti o codice fuori. Da scrivere nella prova A: solo tipo di evento e orario. **Aggiunto al piano come vincolo di A.**
- Macchina cloud di B: nessun dato del cliente, nessun segreto. OK.

## Sezione 4. Flussi e casi limite
- Segnale "attesa" senza "fine attesa" (agente che muore): fenvixd deve scongelare a tempo. Coperto dal cane da guardia (tappa 2).
- Due segnali in disordine: `sveglia` è idempotente nel prototipo (se la sandbox è già sveglia non fa niente; un sonno in corso viene annullato con un contatore di generazione, `lab/exp9-densita-vera/script/fenvixd.py`, funzioni `dormi` e `sveglia`) [codice]. La v1 deve tenere lo stesso comportamento.
- Nessun'altra interazione utente nuova.

## Sezione 5. Qualità del codice
Non c'è codice in questa tappa. Per lo scheletro Go: riusare le lezioni del prototipo (lettura a pezzi da 1 MiB, interruzione della rilettura: `PIANO.md`, punti dichiarati). OK.

## Sezione 6. Test
- B: ogni capacità provata con un test che fallisce se non funziona (per esempio RAM del cgroup prima/dopo `memory.reclaim`).
- A: test con un agente vero (SDK di Claude) su un compito piccolo, controllando l'ordine degli eventi.
- Test "alle 2 di notte": risvegliare 20 sandbox insieme con il server pieno. In tappa 2.
Nessuna lacuna nuova.

## Sezione 7. Prestazioni
- Il costo del segnale dall'hook (socket locale) va misurato: deve stare sotto i millisecondi rispetto ai secondi di attesa del modello. Da misurare in A.

## Sezione 8. Osservabilità
- fenvixd v1 deve esporre: sandbox congelate, tempi di risveglio p50/p99, OOM, RAM liberata. Serve anche per la fattura (risparmio ricontrollabile). Già in tappa 2, punto 6.

## Sezione 9. Messa in produzione
- Pilot dietro un interruttore per sandbox (etichetta Kubernetes): si attiva su poche sandbox e si spegne subito. **Aggiunto al piano in tappa 2** (deciso da Claude, da rivedere).

## Sezione 10. Traiettoria
- Reversibilità: la tabella è 5/5 (si cambia). La scelta della variante in tappa 1 è 3/5 (il Go si può cambiare, ma costa).
- Debito: `docs/handoff.md` superato. In tappa 0.

## Sezione 11. Pagina per Mirco (UI)
- Prima cosa vista: la risposta (cosa si fa ora, cosa in parallelo), poi il binario delle tappe. OK.
- Funziona a 400 px (griglie a una colonna sotto 820 px), tema chiaro e scuro. OK.
- Rischio: troppo testo per Mirco. Le tabelle lunghe stanno sotto, la parte in alto basta per capire. OK.

## Revisore esterno: esito
Codex non è installato: revisore di riserva di gstack (agente Plan indipendente, con solo i file e la domanda), entro il timer di 5 minuti. Esito: FINDINGS, 10 obiezioni. Prima ho cercato prove contro ciascuna.

| # | Obiezione | Gravità | Risposta |
|---|---|---|---|
| 1 | Nessuna tappa per il pilot a pagamento; mancano misura nel cloud, Helm, immagini firmate, campi, GDPR | Critica | **Accolta**: tappa 2b e punti 9-10 aggiunti |
| 2 | La variante si sceglie su cgroup v1 con `force_empty`, il prodotto userà v2 | Alta | **Accolta**: B diventa condizione della tappa 1 |
| 3 | Revisione incompleta: mancano 0F e 0H, manca l'esito del revisore, idempotenza non verificata | Alta | **In parte.** 0F e 0H valgono solo per le modalità EXPANSION: in HOLD SCOPE la skill prevede 0G → 0I (tabella "Mode" di `review-sections.md`), quindi non mancano. Esito del revisore: aggiunto qui. Idempotenza: verificata nel codice, sezione 4 corretta |
| 4 | "Partono subito" viola la regola del sì di Mirko | Alta | **Accolta**: B e A sono proposte che aspettano il sì |
| 5 | La demo può venire prima, con il prototipo sul cluster di B | Alta | **Accolta**, segnata "deciso da Claude, da rivedere" |
| 6 | Agente dentro la sandbox: il segnale deve uscire in modo sicuro | Media | **Accolta**: aggiunta ad A |
| 7 | Stime senza base | Media | **Accolta**: stima per pezzo e linea di taglio |
| 8 | `valore.py` non rispetta la regola dei due metodi | Media | **Accolta**, verificata nel file (righe 22, 30-33; manca `RISULTATI.md`). Non tocco il file: è del thread della prova 6, lo segnalo |
| 9 | I numeri di S non vanno usati prima della correzione di K e del punto a velocità vera | Media | **Accolta**: scritto in tappa 0 |
| 10 | Il 31% va sostituito con 38,5-55,7% (solo Claude) | Bassa | **Accolta**, verificata in `lab/exp8-tracce/RISULTATI.md` |

## Revisore esterno, secondo giro
Esito: FINDINGS, 6 obiezioni, tutte **accolte** e corrette nel piano: (1) linea di taglio contraddittoria → OpenHands e risveglio dallo stream spostati dopo il pilot; (2) cane da guardia che "risveglia tutto" contro F14 → risveglio a poco a poco entro un limite di memoria; (3) stima che non copriva tutti i punti → stima per ogni punto e un solo totale (8-11 / 6-9 settimane); (4) numerazione rifatta; (5) "stesso contenuto" e "21-25" senza prova → dichiarato e calcolo mostrato; (6) conteggio dei non verificati portato a 6. Il revisore ha confermato che i 10 punti del primo giro sono nel piano e che 0F/0H non servono in HOLD SCOPE (`review-sections.md`, righe 520, 525, 574).

## Revisore esterno, terzo giro (ultimo previsto dalla skill)
Esito: FINDINGS, 4 obiezioni. Accolte e corrette: B e A senza stima (aggiunte: B 1-2 settimane dopo il sì alla macchina, A 1 settimana); la pagina usava i numeri di S come fatto (ora al condizionale); la riga della tappa 2 sulla pagina senza "6-9"; il ripiego di B (meno nodi) mancava sulla pagina. Respinte con prova: (a) il nome "Mirco" sulla pagina è quello con cui firma nel progetto, quindi resta; (c) la causa delle "2 riletture" viene dal revisore del giro accorciato del 13/12 mattina ed è verificata nel codice (`threading.Semaphore(2)`), quindi resta attribuita al revisore. Fix verificati sul testo: 4 su 4 (spec non rivista una quarta volta: limite di 3 giri della skill).

## Completamento
- Modalità HOLD SCOPE; decisioni: 0D = A (deciso da Claude, da rivedere); demo con prototipo (deciso da Claude, da rivedere).
- unverified=6 (vedi 0B), tutti dichiarati nel piano.
- Stato: DONE_WITH_CONCERNS. Restano: spesa di B da far approvare a Mirko; calcolo del valore da correggere nel thread della prova 6; numeri della prova 6 non rivisti.
