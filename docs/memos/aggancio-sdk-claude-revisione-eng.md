# Revisione gstack `plan-eng-review` del piano A (aggancio all'SDK di Claude), 13/12/2026

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Nomi degli eventi, `on_failure`, `HookMatcher.timeout`: controllati nel codice della libreria (`types.py`).
- Che non esisteva già un aggancio per `fenvixd` (`git log`).

**NON verificato (o non trattato):**
- Che `PreToolUse` arrivi prima che lo strumento giri con un agente vero: scritto nella documentazione, non provato (manca la chiave API).
- L'ordine degli eventi in caso di permesso negato.
- Le soglie di 50 ms e 2 s: scelte, misurate solo dalle prove del modulo, non da un agente vero.

Skill: gstack `plan-eng-review` completa (Scope Challenge, sezioni 1-4 Architettura, Qualità, Test, Prestazioni,
revisore esterno). Bersaglio: `docs/memos/aggancio-sdk-claude-piano.md` (nominato da Claude, che lo ha scritto).
Le scelte ai punti di decisione sono "deciso da Claude, da rivedere" (`CLAUDE.md`, sezione gstack).
Nessun design doc, nessun `TODOS.md`, nessun apprendimento salvato.

## Scope Challenge

**A. Cosa esiste già**
- Libreria `claude-agent-sdk` 0.2.193 (installata in un ambiente separato per leggerla): `HookMatcher(matcher, hooks,
  timeout)`; callback `async (input, tool_use_id, context) -> dict`; eventi Python: `PreToolUse`, `PostToolUse`,
  `PostToolUseFailure`, `UserPromptSubmit`, `Stop`, `SubagentStop`, `PreCompact`, `Notification`, `SubagentStart`,
  `PermissionRequest` (`claude_agent_sdk/types.py`, righe 325-336) [codice]. `PostToolBatch` non è tra gli eventi Python.
- Protocollo del prototipo: una riga di testo "comando argomenti" su socket unix, risposta JSON su una riga
  (`lab/exp9-densita-vera/script/fenvixd.py`, `servi` e `Cliente._chiedi`) [codice].
- Ricerca [Layer 1]: gli hook dell'SDK sono il modo previsto per seguire il ciclo di vita dell'agente (documentazione
  "Intercept and control agent behavior with hooks"). Nessun aggancio esterno già pronto per fenvixd: va scritto.

**Minimo necessario:** un file modulo + un file di prove. Complessità: 2 file nuovi + 1 `RISULTATI.md`, 1 classe
nuova. Sotto le soglie (8 file, 2 classi): nessuna domanda di struttura.

**Righe di realtà**
| Riga | Esito | Prova |
|---|---|---|
| premise-table | finding: unverified=1 | "PreToolUse arriva prima che lo strumento giri" è scritto nella documentazione ("Tool call request (can block or modify)") ma non provato con un agente vero (manca la chiave API) |
| already-done | pass | `git log origin/claude/agenti -- lab/exp12-aggancio-sdk`: niente; `docs/memos/fenvixd-v1-piano.md` (thread della prova 6) elenca l'aggancio come punto 2 senza codice |
| surface-check | finding (corretto) | nomi degli eventi verificati in `types.py`; in Python il campo è `on_failure` (non `onFailure`, che è TypeScript), `types.py` riga 905; `HookMatcher.timeout` in secondi, predefinito 60 |
| binding-decisions | pass | sì di Mirko ad A; nessun tocco alla prova 6; solo tipo di evento e nome della sandbox escono |
| numbers | pass | 50 ms e 2 s sono soglie scelte [stima], non misure; la prova 4 del piano le misura |
| deferred-asks | pass | nessuna issue |
| pr-count | n/a | niente PR, lavoro sul ramo |

**C. Problemi trovati nella Scope Challenge**
1. **[CRITICO] (9/10) Strumenti in parallelo e sotto-agenti addormentano la sandbox mentre lavora.** Se due
   strumenti girano insieme, o due sotto-agenti (il campo `agent_id` esiste proprio perché "their tool-lifecycle
   hooks interleave", `types.py`, `_SubagentContextMixin`), il `PostToolUse` del primo manda `dormi` mentre il
   secondo sta ancora lavorando. Con F la sandbox verrebbe congelata a metà di un comando. **Rimedio (deciso da
   Claude):** il modulo conta gli strumenti in corso per sandbox (per `tool_use_id`); `dormi` parte solo quando il
   conto torna a zero; `sveglia` parte al primo strumento.
2. **[ALTO] (8/10) Gli hook sono `async`:** una chiamata al socket bloccante fermerebbe tutto il ciclo dell'agente
   per la durata del timeout. **Rimedio:** chiamate con `asyncio.open_unix_connection` e `asyncio.wait_for`.
3. **[ALTO] (8/10) Valore di ritorno.** Con il blocco su errore, un callback che ritorna `None` blocca l'azione
   (`types.py`, commento di `HookMatcher`). **Rimedio:** ritornare sempre `{}`; non impostare il blocco su errore.
4. **[MEDIO] (7/10) `Stop` con strumenti ancora segnati in corso** (per esempio un turno interrotto senza
   `PostToolUse`): il conto resterebbe sopra zero e la sandbox non dormirebbe più. **Rimedio:** `Stop` azzera il conto
   e manda `dormi`.
5. **[MEDIO] (6/10) `sveglia` aspetta la risposta**: per F è giusto (lo strumento non deve partire su una sandbox
   congelata); per S la sveglia può tornare subito. Il prototipo già risponde dopo lo scongelamento
   (`Cliente`, docstring). Va bene così; tempo massimo 2 s, poi si lascia andare l'agente e si registra.

Dispositions: 1-5 accolti (deciso da Claude, da rivedere). Scope accepted as-is.

## Sezione 1. Architettura
```
 agente (SDK di Claude, processo del cliente)
   hook async ──(riga "dormi sb1"/"sveglia sb1", socket unix, timeout)──> fenvixd (nodo)
   │ conteggio strumenti in corso per sandbox (unico proprietario dello stato: il modulo)
   └─ errore/timeout → log + l'agente prosegue (mai eccezioni verso l'SDK)
```
- Due forme confrontate: (A) il modulo tiene il conto e manda solo dormi/sveglia; (B) il modulo manda tutti gli
  eventi grezzi e fenvixd decide. Scelta A: interfaccia più piccola verso fenvixd (2 comandi), e il conto dipende da
  dettagli dell'SDK (`tool_use_id`, `agent_id`) che fenvixd non deve conoscere. Rischio di A: la logica va ripetuta
  per ogni framework (OpenHands avrà il suo conto). Accettato: ogni framework ha eventi diversi.
- Bandiere rosse: nessuna "doppia via" (un solo modulo); lo stato del conto ha un solo proprietario.
- Guasto realistico: fenvixd riavviato mentre una sandbox dorme → il successivo `sveglia` trova il socket nuovo e
  funziona; se fenvixd è giù, lo strumento parte comunque (con S la memoria rientra da sola dallo swap; con F la
  sandbox resterebbe congelata: è il cane da guardia di fenvixd, tappa 2, non di questo modulo). Scritto nel piano.
- Sicurezza: il modulo non legge `tool_input` né prompt; manda solo comando e nome della sandbox. Il nome viene dal
  cliente: va controllato (solo lettere, numeri, `-`, `_`), altrimenti uno spazio o un a-capo nel nome cambierebbe
  il comando sulla riga del protocollo. **[ALTO] accolto.**

## Sezione 2. Qualità del codice
- Errori: ogni eccezione del socket (`FileNotFoundError`, `ConnectionRefusedError`, `TimeoutError`, `OSError`) presa
  per nome, registrata con evento e sandbox, mai rilanciata.
- Nessun codice condiviso da estrarre: il `Cliente` del prototipo è sincrono, quindi non si riusa; si riusa il
  formato del protocollo.

## Sezione 3. Test
Nessun framework di test nel repo: si usa `unittest` della libreria standard (nessuna dipendenza nuova).
| Cosa | Test | Regressione che prende |
|---|---|---|
| Ordine: 0, 1, 3 strumenti, fallito | sequenza attesa di comandi | segnali mancanti o in più |
| 2 strumenti in parallelo / 2 sotto-agenti intrecciati | nessun `dormi` finché uno è in corso | finding 1 |
| `Stop` con conto sopra zero | conto azzerato, `dormi` mandato | finding 4 |
| socket mancante, server che non risponde | ritorno `{}` entro il tempo massimo, niente eccezioni | regola 1 |
| nome della sandbox con spazio o a-capo | rifiutato alla creazione | sezione 1 |
| con `fenvixd.py` in modo `nulla` | risposte JSON reali | protocollo cambiato |
| tempo di un hook | media e p99 su 1.000 chiamate | hook lenti |
Test "alle 2 di notte" (agente vero) rimandato: serve una chiave API (da chiedere a Mirko).

## Sezione 4. Prestazioni
- Una connessione per comando sul socket locale: costo atteso sotto il millisecondo [stima], misurato dal test.
- Il `dormi` con 50 ms massimi non rallenta l'agente oltre 50 ms per strumento nel caso peggiore (fenvixd fermo).

## Revisore esterno
Codex non è installato: revisore di riserva di gstack (agente Plan, solo i file), entro il timer di 5 minuti.
Esito FINDINGS, 7 obiezioni. Verificate nel codice dell'SDK prima di accettarle:
| # | Obiezione | Gravità | Risposta |
|---|---|---|---|
| 1 | comandi verso fenvixd possono arrivare invertiti (hook concorrenti, un thread per connessione) | Critica | **Accolta**, verificata (`query.py` `spawn_task`, `fenvixd.py` `ThreadingUnixStreamServer`): un comando alla volta per sandbox, solo ai cambi di stato |
| 2 | `PreToolUse` prima del permesso; strumento negato senza `PostToolUse` | Alta | **In parte**: non si addormenta durante il permesso (dopo il sì lo strumento partirebbe su una sandbox addormentata); limiti dichiarati, ordine [non verificato] |
| 3 | strumenti che non toccano la sandbox la svegliano; `Task` la tiene sveglia | Alta | **Accolta**: elenco obbligatorio degli strumenti della sandbox |
| 4 | `Stop` azzera anche lavoro in sottofondo | Alta | **Accolta**: azzera solo l'agente principale; sottofondo come limite |
| 5 | `JSONDecodeError`, `CancelledError`, prova in modo `nulla` che salta il controllo | Media | **Accolta** |
| 6 | premessa: gli strumenti predefiniti non girano nella sandbox | Media | **Accolta**: premessa scritta, elenco del cliente |
| 7 | i test provano solo l'ordine supposto | Bassa | **Accolta**: ordine [non verificato] fino alla prova con agente vero |

### Secondo giro (sulle correzioni)
Stesso revisore di riserva, nuova istanza, solo i file e la domanda. Esito: "non sicuro così com'è scritto", 7 punti.
| # | Obiezione | Gravità | Risposta |
|---|---|---|---|
| 1 | il lock non basta se la scelta dormi/sveglia si fa fuori dal lock | Critica | **Accolta**: `_sync()` unico, decide dentro il lock |
| 2 | tempo scaduto o annullamento: lo stato memorizzato è sbagliato, `sveglia` saltata | Critica | **Accolta**: stato "sconosciuto", `sveglia` mai saltata, socket asyncio; `dormi` tardivo resta limite del prototipo (numero di sequenza nella v1) |
| 3 | `sveglia` fallita con F: strumento congelato | Alta | **Accolta**: secondo tentativo a 5 s + errore visibile; limite dichiarato |
| 4 | sotto-agente interrotto tiene alto il conto | Media | **Accolta**: azzeramento su `SubagentStop`, tutto passa da `_sync()` |
| 5 | prova in modo S: rischi se si manda `aggiungi` | Media | **Accolta**: socket nuovo, solo dormi/sveglia, controllo di `{}` |
| 6 | elenco strumenti: nomi MCP, strumento mancante | Bassa | **Accolta** |
| 7 | negato senza PostToolUse tiene alto il conto | Bassa | Già coperto da `Stop`; resta [non verificato] |
Verificato da me: `SubagentStopHookInput.agent_id` (`types.py` 486-493), `StopHookInput.background_tasks` (478),
`handle()` di fenvixd senza gestione errori (270-274).

### Terzo giro (sulle correzioni del secondo)
Nuova istanza, solo file e domanda. Esito: il disegno regge; 5 problemi nuovi, tutti **accolti** e risolti con il
"Disegno finale" del piano: (1, alta) `PreToolUse` annullato perde la sveglia → `asyncio.shield` e lavoratore per
sandbox; (2, media) ciclo senza limite → un comando per giro, giro ripetuto solo per eventi nuovi; (3, media) coda
sul lock oltre i 60 s → nessun lock negli hook, sveglie unite; (4, medio-bassa) "mai saltare sveglia" in contrasto
con "solo ai cambi di stato" → sveglia sempre; (5, bassa) `CancelledError` è l'unica eccezione a "ritorna `{}`".
Minori accolti: insieme di `tool_use_id`, aggiornato prima di ogni `await`, confronto esatto del `tool_name`.
Il codice che realizza il disegno finale passa da gstack `review` completo con revisore esterno: è lì che si
controlla che le correzioni del 3° giro siano giuste (deciso da Claude, da rivedere).

## Completamento
Stato: DONE_WITH_CONCERNS. Resta: prova con un agente vero (serve chiave API e budget, da chiedere a Mirko).
