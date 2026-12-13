# Prova A: aggancio del Claude Agent SDK a fenvixd (13/12/2026)

Piano e revisione: `docs/memos/aggancio-sdk-claude-piano.md`, `docs/memos/aggancio-sdk-claude-revisione-eng.md`.

## Cosa c'è
- `fenvix_hooks.py`: il modulo. Il cliente crea `FenvixHooks(sandbox, socket, strumenti_sandbox)` e passa
  `fx.hooks()` a `ClaudeAgentOptions(hooks=...)`. Un solo lavoratore asyncio per sandbox manda `dormi`/`sveglia`.
- `test_fenvix_hooks.py`: 34 prove (`unittest`), senza chiave API.
- `latenza.json`: risultato della prova 4 (si riscrive solo con `FENVIX_SALVA_LATENZA=1`).

Avvio: `cd lab/exp12-aggancio-sdk && /tmp/venv-a/bin/python -m unittest -v test_fenvix_hooks`
(venv con `claude-agent-sdk` 0.2.193; `fenvixd.py` gira con `/usr/bin/python3` perché usa numpy).

## Risultati (questo container, cgroup v1, macchina scarica)
34 prove su 34 passate, 6 esecuzioni di fila senza errori (dopo le correzioni della revisione).
Controllo che le prove servano: 8 modifiche sbagliate fatte apposta al modulo (liberare chi aspetta dopo
qualsiasi giro, liberarlo solo dopo il suo giro, sollevare l'errore di attesa, ignorare il lavoro in sottofondo, contare i monitor come innocui, togliere la chiave per gli strumenti senza id, ignorare il sottofondo tardivo, non aspettare l'ultimo dormi in `chiudi`):
ognuna fa fallire almeno una prova.

| Prova | Cosa controlla | Esito |
|---|---|---|
| 1 Ordine | turni con 0, 1, 3 strumenti, strumento fallito, 2 in parallelo, PostToolUse e PreToolUse nello stesso giro (20 ripetizioni), PreToolUse mentre un `dormi` lento è già partito, PreToolUse a metà di una sveglia, sotto-agenti intrecciati con `Stop` e `SubagentStop`, PostToolUse tardivo, `dormi` ripetuto senza fidarsi dello stato ricordato, strumenti fuori elenco (`WebSearch`, `Task`, `BashOutput`, MCP di altri), nomi MCP con trattino, nomi non validi, escono solo comando e nome | passate |
| 1b Sottofondo | `Bash` con `run_in_background`: nessun `dormi` dopo il PostToolUse né dopo uno `Stop` senza elenco o con una shell ancora attiva; si dorme quando `Stop` elenca solo sotto-agenti | passate |
| 1c-1d Robustezza | input storti (`{}`, `None`): l'hook risponde `{}`; il lavoratore sopravvive a un errore; `chiudi()` libera chi aspetta; stesso oggetto in due `asyncio.run` di fila | passate |
| 2 Guasti | socket assente (< 1 s), fenvixd muto con 9 strumenti in parallelo (sveglie unite: al massimo 4 tentativi, non 18), attesa scaduta (l'hook risponde `{}` e lo scrive nel log), risposta vuota, hook annullato con `cancel()` su un compito asyncio (la sveglia parte lo stesso), secondo tentativo di sveglia | passate |
| 3 Prototipo vero | `fenvixd.py` in modo `nulla`: turno completo senza errori; in modo `S` con utente `nobody` e sandbox non registrata: `KeyError` in fenvixd e l'hook risponde `{}`. Che nessun cgroup venga toccato lo dice il codice di fenvixd (il controllo del nome viene prima), la prova non lo misura | passate |
| 4 Costo | 300 chiamate sul socket locale al prototipo vero, macchina scarica | media 1,0-1,4 ms, p99 ≈ 4 ms, massimo 5,7-8,7 ms |

Su questa macchina scarica il costo dell'hook (p99 ≈ 4 ms) è circa 250 volte sotto il ritardo di 1 s che il
prototipo aspetta prima di mandare in swap. Sotto carico non l'ho misurato.

## Cosa fa quando fenvixd non risponde
L'agente va avanti lo stesso (regola 1 del piano: l'agente non si deve mai fermare per colpa nostra). Quindi uno
strumento può partire su una sandbox addormentata o, con la variante F, congelata: in quel caso lo strumento resta
fermo finché fenvixd non la scongela. Il modulo lo segnala con un errore nel log e con il contatore `errori`. La
scelta opposta (bloccare lo strumento) è possibile con `on_failure="block"` dell'SDK: decisione da prendere nella v1.

## Cosa non è verificato
- **Ordine vero degli eventi** con un agente vero (prova 5): serve una chiave API e un piccolo budget, da chiedere a
  Mirco come passo a parte. Le prove 1-2 controllano il modulo sulle sequenze che supponiamo.
- Se `PreToolUse` arriva prima della richiesta di permesso; se uno strumento negato ha `PostToolUseFailure`; cosa fa
  Claude Code quando un hook scade o viene annullato (la prova di annullamento usa `cancel()` di asyncio, non il
  percorso vero dell'SDK); come applica il filtro `matcher` (per questo il modulo confronta anche il nome esatto);
  se `agent_id` arriva davvero negli strumenti dei sotto-agenti (per i tipi dell'SDK è facoltativo); come si comporta
  davvero un `Bash` in sottofondo.
- Limiti dichiarati: `dormi` tardivo dopo una `sveglia` (serve un numero di sequenza in fenvixd, v1 in Go); seconda
  `sveglia` fallita con F; uno strumento senza `PostToolUse` tiene sveglia la sandbox fino a `Stop` (perdita di
  risparmio, non di sicurezza); un `dormi` fallito non si ripete fino all'evento dopo; fenvixd risponde `null` a
  tutto, quindi "risposta JSON" vale come riuscita (nella v1 serve una risposta `ok` esplicita); il socket non ha
  autenticazione (compito di fenvixd).

## Revisione
**Skill gstack:** `review` in "full review" con `--all-specialists`: 10 specialisti (security, data-migration,
api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting) e
controllo dei casi limite con un sotto-agente. Codex non è installato, quindi la voce esterna di gstack non c'è:
come dice CLAUDE.md, **revisore esterno** = un'altra istanza di Claude con solo i file e la domanda.

Esiti: security, data-migration, design, performance, simplification: nessun problema. Gli altri, con la risposta:

| Fonte | Obiezione | Risposta |
|---|---|---|
| api-contract + revisore esterno | oggetto usato in due cicli asyncio: il lavoratore muore | **Accolta**, verificata dal revisore con una prova; corretto (`_ciclo`), prova 1d |
| state-machines + casi limite + revisore esterno | PreToolUse arrivato a metà giro può scadere prima della sua sveglia | **Accolta**: una sveglia riuscita libera anche chi è arrivato durante il giro; `t_attesa` 15 s (due giri interi) |
| cross-cutting + casi limite + revisore esterno | lavoro in sottofondo addormentato (anche a metà turno) | **Accolta**: `run_in_background` e `background_tasks` di `Stop` (tipi dell'SDK verificati) |
| casi limite + revisore esterno | `dormi` a 50 ms troppo stretto | **Accolta**: 1 s (nessun hook lo aspetta) |
| cross-cutting + casi limite | stato ricordato "dorme" può essere vecchio | **Accolta**: `dormi` si manda sempre |
| cross-cutting + casi limite | nomi MCP con `-` rifiutati | **Accolta** |
| casi limite | `chiudi()` lascia in attesa; manca `wait_closed`; id mancante | **Accolte** |
| casi limite | far scadere gli strumenti vecchi in `_in_corso` | **Respinta**: un comando lungo (una build di 30 minuti) verrebbe addormentato; resta sveglia fino a `Stop`, che è il lato sicuro |
| casi limite | bloccare lo strumento se la sveglia fallisce | **Non decisa qui**: va contro la regola 1 del piano; scritta sopra come decisione per la v1 |
| testing | 5 casi senza prova, una prova che non provava il caso "dormi lento", `latenza.json` riscritto a ogni giro, p99 | **Accolte**: 10 prove nuove, controllo con modifiche sbagliate apposta |
| maintainability | segnaposto `"assente"`, espressione dei nomi in linea, numeri di riga | **Accolte** |
| casi limite | "Mirco" scritto male | **Respinta**: il nome è Mirco (lo usa la persona); CLAUDE.md scrive Mirko |
| cross-cutting + casi limite | qualsiasi JSON vale come riuscita; socket senza autenticazione | Limiti scritti sopra, per la v1 |

Revisore esterno sul codice prima delle correzioni: "VERDICT: FINDINGS" (5 punti, tutti nella tabella).

### Secondo giro (sulle correzioni)
Rifatto con gli specialisti che avevano trovato problemi (state-machines; testing + api-contract) e un nuovo
revisore esterno; gli altri 6 specialisti non avevano trovato niente su codice in gran parte uguale (scelta mia,
deciso da Claude, da rivedere). Il revisore esterno conferma sicure la regola di sveglia, l'attesa sotto i 60 s
dell'SDK e la gestione dell'annullamento; "VERDICT: FINDINGS" su punti minori.

| Fonte | Obiezione | Risposta |
|---|---|---|
| testing (alta) | nessuna prova di `SubagentStop` con lavoro in sottofondo | **Accolta**: prova nuova |
| api-contract | tipi `monitor`, `workflow` e nuovi mandavano a dormire | **Accolta**: si dorme solo se l'elenco ha soltanto sotto-agenti |
| testing | strumenti senza id, sottofondo tardivo, strumento estraneo, `quiete()` silenziosa | **Accolte**: 4 prove nuove, `quiete()` fallisce |
| revisore esterno | margine di `t_attesa` stretto (peggior caso ≈ 14,4 s) | **Accolta**: 20 s (sotto i 60 s dell'SDK) |
| revisore esterno + state-machines | cambio di ciclo senza chiudere quello vecchio | **Accolta**: il lavoratore vecchio si annulla, le attese del ciclo vecchio si liberano dal loro ciclo |
| state-machines | `chiudi()` perde l'ultimo `dormi` | **Accolta**: aspetta al massimo `t_dormi` + 0,5 s; prova nuova |
| revisore esterno | Claude Code può mandare in sottofondo un `Bash` da solo, senza `run_in_background` | **Limite dichiarato**: il campo che lo dice non l'ho verificato; lo `Stop` dopo lo vede (shell nell'elenco) |
| revisore esterno | dopo uno `Stop` con shell attiva, la sandbox resta sveglia fino allo `Stop` dopo | **Limite dichiarato** (perdita di risparmio, non di sicurezza) |
| state-machines | togliere gli strumenti vecchi a `UserPromptSubmit` | **Respinta per ora**: non ho verificato che a quel punto nessuno strumento dell'agente principale giri |

Dopo il secondo giro: 34 prove passate 6 volte di fila; 8 modifiche sbagliate apposta, tutte prese dalle prove.
