# Lavoro A: aggancio all'SDK di Claude (piano)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Gli hook dell'SDK di Claude disponibili in Python: letti sulla documentazione ufficiale e nel codice della libreria (`claude-agent-sdk` 0.2.193, `types.py`, in una cartella temporanea che non c'è più).
- Il protocollo del prototipo `fenvixd` (socket, una riga), letto nel codice.

**NON verificato (o non trattato):**
- **L'ordine vero degli eventi con un agente vero:** le prove usano un ordine supposto; serve la prova con una chiave API (non fatta).
- Cosa fa Claude Code quando un hook scade o viene annullato; se arriva `PostToolUse` per uno strumento negato.
- La stima di 1 settimana: stima, non misura.
- Il controllo sulla 0.2.193 oggi non si ripete così: la cartella `/tmp/venv-a` non esiste più e il sistema ha la 0.2.172. Per rifarlo: `python3 -m venv` in una cartella del progetto e `pip install --only-binary :all: claude-agent-sdk==0.2.193`.

Sì di Mirko: 13/12/2026 ore 13:00. Deciso da Claude, da rivedere. Passa da gstack `plan-eng-review` + revisore esterno
prima del codice. Etichette come in `docs/handoff.md`.

**Cosa vendiamo e a chi:** `fenvixd`, che libera la RAM delle sandbox degli agenti AI mentre aspettano (il modello o
l'utente), per aziende che le fanno girare sui propri server o Kubernetes. Questo pezzo è il punto 1 della tappa 2
(`docs/memos/tabella-di-marcia.md`) e il punto 2 di `docs/memos/fenvixd-v1-piano.md`.

## Obiettivo
Un piccolo modulo Python che un cliente aggiunge al suo agente costruito con l'SDK di Claude (Claude Agent SDK) e che
dice a fenvixd quando la sandbox può dormire e quando deve svegliarsi. Oggi il prototipo riceve questi segnali da un
rigiocatore di tracce (`lab/exp9-densita-vera`); questo è il primo segnale da un agente vero.

## Cosa dice la fonte (verificato il 13/12)
Hook dell'SDK disponibili anche in **Python** [fonte: https://code.claude.com/docs/en/agent-sdk/hooks, tabella
"Available hooks"]: `PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `UserPromptSubmit`, `Stop`, `SubagentStart`,
`SubagentStop`, `PreCompact`, `PermissionRequest`, `Notification`. `PostToolBatch` (una volta per gruppo di strumenti,
"before the next model call") c'è **solo in TypeScript**. Ogni hook ha un `timeout` e `onFailure: "continue" | "block"`.

## Regola dei segnali (agente fuori dalla sandbox, come nella prova 6)
La tabella dice lo stato voluto dopo ogni evento; il comando lo manda solo `_sync()` (vedi "Correzioni dal revisore
esterno", punto 1).
| Momento | Hook Python | Segnale a fenvixd | Perché |
|---|---|---|---|
| L'utente manda un messaggio: parte la chiamata al modello | `UserPromptSubmit` | `dormi` | la sandbox non lavora finché il modello non chiede uno strumento |
| Il modello chiede uno strumento | `PreToolUse` | `sveglia` (aspetta la risposta) | lo strumento gira nella sandbox |
| Lo strumento ha finito (o è fallito) | `PostToolUse`, `PostToolUseFailure` | `dormi` | segue un'altra chiamata al modello |
| Il turno finisce: si aspetta l'utente | `Stop` | `dormi` | attesa dell'umano |

**Strumenti in parallelo e sotto-agenti** (revisione eng, finding 1): il modulo conta gli strumenti in corso per sandbox, per `tool_use_id`. `sveglia` parte al primo strumento; `dormi` solo quando il conto torna a zero. `Stop` azzera il conto dell'agente principale e chiama `_sync()` (un turno interrotto può non avere il `PostToolUse`); dettagli e correzioni del revisore esterno più sotto: nessun hook manda comandi da solo, tutto passa da `_sync()`. Così il `PostToolUse` di uno strumento non addormenta la sandbox mentre un altro strumento o un altro sotto-agente sta lavorando. Il
prototipo aspetta 1 s prima di mandare in swap e annulla il sonno se arriva una sveglia (`fenvixd.py`, `dormi` e
`sveglia`, contatore di generazione) [codice]. In TypeScript `PostToolBatch` darebbe un solo `dormi` per gruppo: da
fare dopo, se serve.

Non coperto in questa versione: il preavviso dallo stream del modello (la sveglia arriva quando lo strumento è già
chiesto, senza anticipo; tappa 2 punto "dopo il pilot"); l'agente dentro la sandbox (il segnale dovrebbe uscire dalla
sandbox con autenticazione: lavoro a parte).

## Regole di sicurezza e di affidabilità
1. **L'agente non si deve mai fermare per colpa nostra.** Ogni chiamata a fenvixd ha un tempo massimo (50 ms per
   `dormi`, 2 s per `sveglia`, poi un secondo tentativo a 5 s per `sveglia`) ed è asincrona (`asyncio`), perché gli hook girano nel ciclo dell'agente. Se fenvixd
   non risponde o il socket non c'è, l'hook registra l'errore (preso per nome) e lascia proseguire l'agente: ritorna
   sempre `{}`, non usa `on_failure="block"`, non solleva eccezioni verso l'SDK.
   Limite noto: con F, se fenvixd è fermo mentre la sandbox è congelata, lo strumento resta bloccato finché il cane
   da guardia di fenvixd la scongela (tappa 2); non è compito di questo modulo.
2. **Escono solo tipo di evento e nome della sandbox.** Mai argomenti degli strumenti, prompt, codice o risultati.
3. **Solo i comandi `dormi` e `sveglia`.** Il prototipo esegue qualsiasi metodo chiesto sul socket (`getattr`): il
   modulo non lo sfrutta, e la v1 in Go dovrà accettare solo i comandi previsti.
4. **Una sandbox per agente**, nome passato dal cliente alla creazione degli hook; ammessi solo lettere, numeri, `-`
   e `_` (uno spazio o un a-capo cambierebbe il comando sulla riga del protocollo).

## Correzioni dal revisore esterno (plan-eng-review, 13/12)
1. **Ordine dei comandi verso fenvixd.** L'SDK lancia ogni hook come compito separato (`_internal/query.py` righe
   428-439, `spawn_task`) e fenvixd serve ogni connessione su un suo thread (`fenvixd.py` righe 270-279): un `dormi` e
   un `sveglia` mandati uno dopo l'altro possono arrivare invertiti [codice]. Regola (corretta al 2° giro): **nessun
   hook manda comandi da solo.** Ogni hook aggiorna il conto e chiama `_sync(sandbox)`, che sotto un `asyncio.Lock`
   per sandbox legge il conto *dentro il lock*, calcola lo stato voluto (sveglia se conto > 0, altrimenti dorme) e
   manda il comando finché lo stato voluto e l'ultimo stato **confermato** coincidono. Così l'ultimo comando mandato
   corrisponde sempre al conto più recente.
   **Stato "sconosciuto":** dopo un errore, un tempo scaduto o un annullamento lo stato confermato diventa
   "sconosciuto" (un `dormi` scaduto può essere arrivato lo stesso). **`sveglia` non si salta mai** quando serve: è
   idempotente ed economica in fenvixd (`fenvixd.py` righe 158-165). Il collegamento usa `asyncio.open_unix_connection`
   (non un thread), così un tempo scaduto chiude davvero il socket.
   **Limite dichiarato:** un `dormi` già scritto sul socket e scaduto per noi può arrivare a fenvixd dopo il `sveglia`
   successivo; fenvixd allora programma il sonno con la sandbox al lavoro. Il prototipo non ha un numero di sequenza
   dei comandi; nella v1 in Go fenvixd dovrà scartare i comandi vecchi (numero di sequenza per sandbox). Qui non si
   tocca `fenvixd.py` (è della prova 6).
   **Se `sveglia` fallisce** (con F la sandbox resta congelata e lo strumento si blocca): un secondo tentativo con
   limite più lungo (5 s, il limite dell'hook è 60 s, `types.py` riga 893), poi un messaggio d'errore ben visibile.
   Limite dichiarato: se fallisce anche quello, lo strumento parte su una sandbox che può essere congelata.
2. **Strumenti che non toccano la sandbox** (ricerca web, `Task`, strumenti MCP esterni) non devono svegliarla: il
   cliente passa l'elenco degli strumenti che girano nella sandbox (obbligatorio); gli altri non contano. Il confronto è sul `tool_name` esatto, compresi i nomi MCP (`mcp__server__strumento`), e si fa
   con `HookMatcher.matcher`. Uno strumento che gira nella sandbox ma manca dall'elenco la lascia addormentata: è
   responsabilità della configurazione del cliente, scritto nella guida. Così un
   sotto-agente lanciato con `Task` non tiene sveglia la sandbox mentre aspetta il modello.
3. **Premessa dichiarata:** l'aggancio serve solo se gli strumenti dell'agente girano nella sandbox (per esempio un
   `Bash` che esegue i comandi nel container, o strumenti MCP del cliente). Con gli strumenti predefiniti li esegue il programma Claude Code lanciato dall’SDK, nel suo
   processo [non verificato nel codice]; quali strumenti vanno nella sandbox lo sa solo il cliente, per questo l'elenco è suo.
4. **Azzeramenti.** `Stop` azzera solo gli strumenti dell'agente principale (quelli senza `agent_id`; `agent_id`
   c'è solo negli hook degli strumenti, `types.py` righe 364-369); `SubagentStop` azzera quelli del suo `agent_id`
   (`types.py` righe 486-493), così un sotto-agente interrotto non tiene sveglia la sandbox. `UserPromptSubmit`,
   `Stop` e `SubagentStop` passano da `_sync()`, non mandano `dormi` a prescindere. Limite: un comando in sottofondo
   che continua dopo `Stop` può essere addormentato (con F congelato); `StopHookInput` ha un campo
   `background_tasks` (`types.py` riga 478) che la v1 potrà usare per non addormentare in quel caso.
5. **Errori in più da prendere:** risposta vuota o non JSON da fenvixd (`json.JSONDecodeError`: con una sandbox
   sconosciuta `fenvixd.py` riga 150 lancia `KeyError` e `handle()` non scrive niente) e annullamento dell'hook da
   parte dell'SDK (`asyncio.CancelledError`, `query.py` righe 478-484): l'annullamento si lascia passare, ma il lock
   va sempre rilasciato e lo stato diventa "sconosciuto". Prove: il caso "sandbox sconosciuta" gira con il
   `fenvixd.py` vero in modo `S` su un socket nuovo in una cartella temporanea, senza mai mandare `aggiungi`
   (il controllo del nome alla riga 150 viene prima di ogni accesso ai cgroup); la prova controlla che il modulo mandi
   solo `dormi` e `sveglia` e che l'hook risponda `{}`. Il modo `nulla` non serve a questo caso (risponde `null` anche
   a nomi sconosciuti, riga 148); si usa per i casi normali.
6. **Permessi:** se `PreToolUse` arriva prima della richiesta di permesso a un umano (indizio: `duration_ms`
   "Excludes permission-prompt and hook time", `types.py` riga ~407) [non verificato], la sandbox resta sveglia mentre
   l'umano decide. In questa versione non si addormenta durante il permesso (dopo il sì lo strumento parte senza un
   nuovo hook: con F sarebbe congelata). Se lo strumento è negato e non arriva `PostToolUse` [non verificato], il conto
   resta alto fino a `Stop`. Limiti dichiarati.
7. **L'ordine vero degli eventi è [non verificato]** finché non gira la prova 5 con un agente vero: le prove 1-4
   controllano il nostro modulo sulle sequenze che supponiamo, non il comportamento reale dell'SDK.

### Disegno finale dopo il 3° giro (sostituisce i dettagli dei punti 1 e 5 dove diversi)
- **Un lavoratore per sandbox.** Ogni sandbox ha un solo compito `asyncio` (il "lavoratore") che parla con fenvixd.
  Gli hook non aspettano un lock: aggiornano l'insieme degli strumenti in corso e svegliano il lavoratore. Il
  lavoratore a ogni giro **rilegge** l'insieme e manda un solo comando: `sveglia` se c'è almeno uno strumento (sempre,
  anche se l'ultimo stato era "sveglia": è idempotente, `fenvixd.py` righe 158-165), `dormi` se è vuoto e l'ultimo
  stato non è "dorme". Il giro si ripete solo se nel frattempo è arrivato un evento nuovo: niente ciclo senza fine.
- **Strumenti in corso come insieme di `tool_use_id`** (non un numero), aggiornato prima di ogni `await`: un
  `PostToolUse` arrivato dopo un azzeramento non fa niente.
- **`PreToolUse` aspetta** una `sveglia` iniziata dopo il suo evento, con un limite totale di 8 s (2 s + secondo
  tentativo 5 s + margine), sotto `asyncio.shield`: se l'SDK annulla l'hook, il lavoratore manda comunque la sveglia.
  Con fenvixd bloccato, gli strumenti in parallelo aspettano la stessa sveglia, non una a testa.
- **Filtro degli strumenti:** `HookMatcher.matcher` è un'espressione (`types.py` righe 884-888), quindi dentro l'hook
  si confronta anche `tool_name` esatto con l'elenco.
- **Eccezione alla regola "ritorna sempre `{}`":** un hook annullato dall'SDK termina con `CancelledError`; è
  voluto (lo chiede l'SDK), il lavoro di sveglia continua nel lavoratore.
- [non verificato] cosa fa il programma Claude Code quando un hook scade o è annullato (lo strumento parte lo stesso?).

## Come si prova (senza chiave API)
Nel container non c'è una chiave API (verificato: `ANTHROPIC_API_KEY` assente), quindi un agente vero non si può
lanciare qui. Si prova:
1. **Ordine degli eventi** (anche 2 strumenti in parallelo, 2 sotto-agenti intrecciati, `Stop` con strumenti ancora
   segnati in corso, nome della sandbox non valido): si chiamano le funzioni hook con gli stessi input che l'SDK passa (tipi
   `HookInput` della libreria `claude-agent-sdk` installata), per sequenze tipiche (un turno con 0, 1 e 3 strumenti,
   strumento fallito, turno interrotto), contro un finto fenvixd che registra i comandi. Si controlla la sequenza.
2. **fenvixd assente o lento:** socket mancante, server che non risponde: l'hook ritorna entro il tempo massimo e non
   solleva eccezioni.
3. **Con il prototipo vero:** il finto fenvixd sostituito da `fenvixd.py` in modo `nulla` (che non tocca i cgroup):
   stesso protocollo, risposta reale.
4. **Costo dell'hook:** tempo medio e p99 di una chiamata `dormi`/`sveglia` sul socket locale (deve essere molto
   sotto i secondi delle attese).
5. **Con un agente vero:** serve una chiave API e un piccolo budget. Da chiedere a Mirko come passo a parte.

## Dove
`lab/exp12-aggancio-sdk/`: `fenvix_hooks.py` (il modulo), `test_fenvix_hooks.py` (prove 1-4, con `unittest` della
libreria standard), `RISULTATI.md`.
Nessun file della prova 6 viene modificato; `fenvixd.py` si importa solo in lettura per la prova 3.

## Stima
1 settimana [stima mia], la maggior parte per le prove; il modulo è piccolo.
