# plan-ceo-review, giro 5, del "Piano B UVM anticipato" in PIANO-v4 (commit 000847e, 19/12/2026)

Bersaglio (fisso, nominato dal chiamante): il commit `000847e`, correzioni del giro 4 al "Piano B UVM anticipato" in
`docs/rtl-fpga/PIANO-v4.md` (fase 5, 5b, §1, §3, §4, §5, §7, §9) e in `lab/rtl-fpga/mercato/uvm/esegui.sh`. Diff:
`git diff f40c67a 000847e -- docs/rtl-fpga/PIANO-v4.md docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato/uvm`; `000847e`
è HEAD. Modo: **HOLD SCOPE** (dato dal chiamante, "deciso da Claude, da rivedere"). Domanda: le correzioni sono giuste
e complete e il resto del piano non le contraddice.

## Cosa ha verificato / cosa NON ha verificato

Le prove sono le stesse di `11-plan-eng-review-giro5.md` (sezione in cima), fatte in questa istanza il 19/12 su una
copia del banco in `/tmp/gp5/` con gli script di `git archive 000847e`:
- **Verificato (esperimento):** uso scritto nel piano con un Verilator vero in un'altra cartella e percorsi relativi:
  6 chiamate dalla cartella, 29/26/3 errori, `UVM_ERROR 0`, riassunti uguali a quelli salvati (prova A, 141 s, memoria
  massima 48%). Catture `/tmp/gp5/qa13/.qa-evidence/001-006`: cartella assente → 2; prefisso senza `bin` → 2 con
  messaggio; `verilator` che non parte → errore scritto in `versione.txt`; `W` sbagliato → 2, nulla cancellato; `W`
  relativo → riassunti "Cannot find file", uscita 0 (preesistente); percorso a un file → 2.
- **Verificato (programma):** la sonda come `out` è respinta da `controlla_porte` del banco di HEAD
  (`/tmp/gp4/sonda/prova_sonda.py` → `ErroreVerilator ... solo in FNX-IR [('OUT', 'w', 1)]`): il cambio di contratto
  scritto in G5 è necessario. `margine.py` = `margine.awk` = file salvati.
- **Verificato (lettura):** N1 (`controllo-piano/CONTROLLO.md` r. 188-203) ha la scrittura dello stato 0-0,5 g più la
  regola nell'ISA, come U3 e C6; N2 nella 5b (r. 732); ultimo tag Verilator `v5.054`.
- **NON verificato:** un Verilator più nuovo (non esiste); che `circt-verilog` tenga i nomi dei fili; se un cliente
  pagherà il Piano B (dato di mercato futuro, non verificabile). Ore STIMATE da chi ha scritto il piano.

## Skill e modo

- gstack `plan-ceo-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` r. 1-1933 (Step 0, Sezioni 1-11, Outside Voice, Required
  Outputs, report, dashboard, EXIT PLAN MODE GATE). `gstack-skill-start --skill plan-ceo-review` con
  `GSTACK_SESSION_KIND=spawned`, `GSTACK_HOME=/tmp/gp5/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`,
  `QUESTION_TUNING: false`, `SESSION_ID: 514-1797678745-8eae0ddf`; blocco "spawned-session" seguito (nessuna domanda,
  raccomandazione presa, nessun consenso, nessun aggiornamento, nessuna telemetria).
- Step 0 della skill (base): nessuna PR; nessun `git fetch` (vietato dal compito); base `f40c67a` dal chiamante.
- Prerequisito `/office-hours`: saltato (sessione spawned). Brain context: "brain unreachable; no cache" per tutti i
  digest. Learnings: `CROSS_PROJECT` non impostato, domanda non fatta (cambierebbe la configurazione), nessun learning.
- Landscape Check: `NEEDS_ASIDE: Linux`; WebSearch "Verilator install bin verilator wrapper verilator_bin VERILATOR_ROOT
  environment" (senza nomi del progetto). **[Layer 1]** la guida di Verilator
  ([environment](https://veripool.org/guide/latest/environment.html), [install](https://veripool.org/guide/latest/install.html))
  descrive `verilator` come script che lancia `verilator_bin`: passare la cartella `bin` è l'uso giusto; **[Layer 2]**
  nessuna uscita più nuova di 5.054; **[Layer 3]** il Piano B (guscio nel simulatore del cliente) resta la scelta giusta
  per i banchi scritti per VCS come quello della UART.
- File scritti nel repo: solo questo rapporto. Piano CEO (0H) saltato dal modo; registro delle revisioni, compiti JSONL
  e metriche **non salvati** (vietato dal compito): strada "not persisted", comando del registro in fondo.

## PRE-REVIEW SYSTEM AUDIT

`git log --oneline -30`: `000847e` è HEAD, sopra `049db18` (merge) e `f40c67a`; `git stash list`: vuoto. File più
toccati in 30 giorni: `REGISTRO-GSTACK.md` (70), `converti.py` (38), `FNX-IR.md` (27), `COMPILATORE.md` (26),
`PIANO-v4.md` (26). Letti: `CLAUDE.md`, il piano (§1, §3, §4, §5, fase 5, 5b, §7, §9, §11), `RISULTATI-UVM.md`,
`CONTROLLO.md` §N1, `banco/verilator.py`. `TODOS.md` assente; nessun TODO/FIXME nei file del bersaglio. Design doc:
"No design doc found". UI: nessuna (DESIGN_SCOPE no).
**Retrospettiva:** quinto giro sullo stesso passo. Al giro 4 la retrospettiva diceva "le correzioni vanno controllate
contro l'elenco del rimedio, non solo contro il guasto": questa volta ogni voce dei rimedi R26-R30 e dei 4 bassi esterni
è applicata (tabella in `11`, "Controllo delle correzioni del giro 4"). Resta un effetto collaterale di testo (C24).

## Step 0

### 0A. Premessa

Problema vero: avere il Piano B pronto per i clienti che usano un simulatore a pagamento (decisione di Mirco del
19/12) senza spostare la fine del progetto. Il commit chiude i buchi di precisione del giro 4: lo strumento di U5c parte
1 ora si ferma da solo sugli usi sbagliati (risolve direttamente il rischio "dato vecchio che sembra nuovo"), e G5 dice
che le sonde cambiano il contratto (risolve direttamente il rischio di partire con un mezzo che il banco respinge). Costo
del non fare: nessuno nuovo; restano tre bassi di testo e di script (C23-C25).

### 0B. Codice che c'è già e righe di realtà

| Sotto-problema | Cosa c'è già | Riuso |
|---|---|---|
| Verilator a parte | `ambiente.sh`, `esegui.sh` (controlli nuovi), `prova1.sh` | sì |
| fili interni in G5 | `out` del FNX-IR, `controlla_porte`, regola dei contratti di §5 | sì, con un segno "sonda" (scritto) |
| scrittura dello stato su FPGA | N1 della sezione 11 | sì (U3, C6 ora lo citano) |
| conti | `margine.py` / `margine.awk` | invariati |

Righe di realtà (`gstack-plan-reality rows --phase ceo`, livello 1); tabella delle premesse completa in `11` (12
premesse, stesse ricevute):
- `REALITY: premise-table finding 12 premesse; 1 falsa nell'ordine ("esce con 2 dopo ambiente.sh", C24), 1 vera in parte (§9 voce 10, C23); unverified=2 (Verilator più nuovo di 5.054; nomi dei fili tenuti da circt-verilog) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: already-done pass 000847e è HEAD; nessun cambio dopo; nessun git fetch (vietato) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: surface-check pass uscite 2 e messaggi provati (catture 001-006); controlla_porte rifatto su HEAD lab/rtl-fpga/mercato/uvm/esegui.sh:11`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare), ordine UVM poi cocotb (17/12) e regola dei 4 mesi rispettati docs/rtl-fpga/PIANO-v4.md:504`
- `REALITY: numbers pass margine.py = margine.awk = file salvati; 29/26/3 e UVM_ERROR 0 rifatti lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue; rimedi R26-R30 del giro 4 e i 4 bassi esterni applicati docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md:56`
- `REALITY: pr-count pass nessuna PR; documento e script sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:130`
- `PLAN_REALITY`: riga di `gstack-plan-reality check --phase ceo` su questo file, in fondo al Completion Summary.

### 0C. Stato sognato

```
  OGGI (000847e)                          QUESTO PIANO                          FRA 12 MESI
  U5c p.1: script che si ferma sugli usi  U5c p.1 rifatta a ogni tag nuovo,     banchi UVM dei clienti sul guscio,
  sbagliati; G5: sonde con segno nel      G5 con sonde, UART sul guscio in      in Verilator o nel loro simulatore
  contratto (scritto, da stimare)         xsim (P2) e in VCS/Xcelium (P3)       (Piano B), anche con fili interni
```
Il piano va verso l'ideale; C23-C25 sono precisione di testo, non direzione.

### 0D-0E. Alternative e modo

Nessuna scelta di strada nuova richiesta: "No new approach decision was needed". Modo dato dal chiamante (scelta
esplicita, salta i passi 2-3 di 0E). Handoff (`gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"`):

Mode: HOLD SCOPE; approved decisions: none. Si tiene lo scope del commit (correzioni del giro 4) e si cercano guasti,
casi limite e contraddizioni nel resto del piano; nessuna espansione. Provenienza: istruzione esplicita del chiamante,
nessuna domanda; la scelta è "deciso da Claude, da rivedere".

### 0G. Analisi HOLD SCOPE

1. Complessità: 2 file cambiati fuori dai rapporti (piano, `esegui.sh`), 0 classi: sotto le soglie.
2. Minimo: già testo e 5 righe di script; nulla da rimandare.
3. Criteri da tenere: R26-R30 del giro 4 (approvati, auto) e i 4 bassi esterni: tutti applicati. Le riparazioni che
   servono a rispettarli sono nello scope: la frase rimescolata (C24) e §9 voce 10 (C23, parte di R26). Nessun elemento
   da rimandare.

### 0I. Interrogazione nel tempo (per chi fa U5c parte 1 e G5)

```
  ORA 1 (basi):        compilare Verilator al tag nuovo e passare <prefisso>/bin: lo script controlla e si ferma con 2
                       se sbagliato (provato). Il piano dice "esce con 2 dopo ambiente.sh": falso nell'ordine (C24)
  ORE 2-3 (logica):    G5: la sonda chiede segno nel FNX-IR, controlla_porte, guscio (scritto in G5)
  ORE 4-5 (insieme):   il sì a Mirco si chiede con §9 voce 10, che dice solo "file del convertitore" (C23)
  ORE 6+ (prove):      W relativo → riassunti "Cannot find file" (C25, preesistente, rumoroso)
```
Ore: umano ~30 min, CC ~5 min per i tre rimedi (STIMATO). Nessun blocco di fattibilità.

## Sezione 1. Architettura

**Current scope:** modo HOLD SCOPE (chiamante, da rivedere); righe che governano: R26-R30 del giro 4 (approvate, auto,
applicate in `000847e`); nessuna scelta nuova accettata, rimandata o rifiutata in questo giro.

```
 fase 5                                        5b (fuori margine, fuori cammino critico)
 U0 ─ U5c p.1 (esegui.sh: controlli ✓) ─┐      N5 ─ correzione convertitore ─┐
 G0 ─ G1-G2 ─ G3 ─ G4 (banco H5) ─ U3..U5b     sonda: segno FNX-IR + controlla_porte + guscio ─┤
        │                    └─ prova finale    (sì: §9 voce 10, testo incompleto C23)         ├─► G5 ─► U5c p.2 ─► P2, P3
        └─ P0, P1 ──────────────────────────────────────────────────────────────────────────┘
 fase 3: N1 (lettura e scrittura dello stato) ──► U3 e C6 su FPGA (ora citato)
```
Accoppiamento nuovo: G5 dipende dal contratto FNX-IR (padrone, versione nuova): giustificato dalla prova H5, ed è
scritto in §3 r. 78. Punto unico di guasto: nessuno nuovo. Ritorno indietro: tutto è testo (reversibile, 5/5).

- **C23** (BASSO) `PIANO-v4.md:694` — §9 voce 10 dice "sonda ... (U5c parte 2 e G5, file del convertitore, da
  stimare)", mentre G5 (r. 557-561) dice che è "lavoro sul convertitore e sul contratto" (segno nel FNX-IR con versione
  nuova, `controlla_porte`, generatore del guscio). §1 r. 26: Mirco decide "solo le cose elencate nella sezione 9".
  Prova: le due righe citate. Stesso rilievo di B12 in `11`. Rimedio (auto, da rivedere): completare la parentesi.

**Decision gate:** C23 → R31 (auto, da rivedere).

## Sezione 2. Mappa errori e rimedi (a livello di capacità)

```
  CAPACITÀ / CODICE                  | COSA PUÒ ANDARE STORTO                 | ESITO OGGI
  -----------------------------------|----------------------------------------|---------------------------------
  esegui.sh, FNX_VERILATOR_DIR       | cartella assente                       | uscita 2 + messaggio (001)
                                     | cartella senza verilator (prefisso)    | uscita 2 + messaggio (002)
                                     | percorso a un file                     | uscita 2 (006)
                                     | verilator che non parte                | errore in versione.txt, uscita 0 (003)
                                     | solo lo script, senza verilator_bin    | gira 5.054, versione.txt lo dice (nota)
  esegui.sh, W                       | cartella assente                       | uscita 2, nulla cancellato (004)
                                     | percorso relativo                      | "Cannot find file", uscita 0 (005) ← C25
  G5, sonde                          | sonda come out normale                 | H5 ferma (rumoroso); ora scritto
  §9 voce 10                         | sì dato su un lavoro descritto a metà  | riga di G5 completa ← C23
```
Nessun errore silenzioso nuovo; quelli silenziosi del giro 4 (prefisso, `cd`) sono chiusi e provati.

- **C25** (BASSO, preesistente) `esegui.sh:6`, `:14`, `:22-30` — `W` relativo: dopo `cd "$W"` i percorsi `$W/...` non
  esistono; uscita 0, riassunti "Cannot find file containing module: 'Wv/uvmcore/src/uvm_pkg.sv'" (cattura 005). Era
  "NON verificato" nel giro 4, ora provato. Rumoroso, uso scritto assoluto. Rimedio (auto, da rivedere):
  `W=$(cd "$1" && pwd) || exit 2`. Stesso rilievo di B11 in `11`.

**Decision gate:** C25 → R33 (auto, da rivedere).

## Sezione 3. Sicurezza e minacce

Nessuna superficie nuova: script locale, nessuna rete, nessun segreto. Le chiavi AWS ora elencate anche per la 5b (r.
152) restano "nei segreti dell'ambiente, mai nel repo": corretto. `rm -rf obj_ex` gira solo dopo un `cd` riuscito
(cattura 004): il rischio di cancellare fuori da `W` (giro 4) è chiuso. Nessun rilievo.

## Sezione 4. Flussi di dati e casi limite

```
  FNX_VERILATOR_DIR ─► cd && pwd ─(fallisce)─► "non trovata", 2
                        └─► -x dir/verilator ─(no)─► "non c'è il programma verilator", 2
                              └─► PATH=dir:$PATH dopo ambiente.sh ─► versione.txt (anche l'errore) ─► 5 compilazioni ─► $LOG/*.txt
  W ─► cd "$W" ─(fallisce)─► "non trovata", 2
        └─(relativo)─► $W/... non esiste dopo il cd ─► "Cannot find file" nei riassunti (C25)
  LOG ─► mkdir -p, reso assoluto ─► riassunti separati da log/ (prova A)
```
Vuoto: `FNX_VERILATOR_DIR=""` vale come non dato (`-n`), si usa 5.054 come documentato; nessun argomento → `$1: unbound
variable`, uscita 1 (`set -u`). Nessuna interazione utente.

- **C24** (BASSO) `PIANO-v4.md:478` — "se non c'è o non contiene `verilator` lo script esce con 2 dopo `ambiente.sh`":
  la frase nuova è entrata in mezzo a "la cartella va davanti nel PATH dopo `ambiente.sh`" (ancora così in
  `RISULTATI-UVM.md:52`); ora dice che l'uscita 2 viene dopo `ambiente.sh`, ma i controlli (`esegui.sh:10-11`) sono
  prima del primo `source ambiente.sh` (`:19`), e la regola "davanti nel PATH dopo `ambiente.sh`" si è persa. Prova:
  ordine delle righe; catture 001-002 escono in 24 ms senza `versione.txt`. Rimedio (auto, da rivedere): rimettere la
  frase in ordine. Stesso rilievo di B10 in `11`.

**Decision gate:** C24 → R32 (auto, da rivedere).

## Sezione 5. Qualità

Le 5 righe nuove di `esegui.sh` seguono lo stile del file (`|| { echo ...; exit 2; }`), i messaggi dicono cosa fare
("serve la cartella bin"). Nessuna duplicazione nuova. Nessun rilievo oltre C24-C25.

## Sezione 6. Prove

Diagramma completo delle strade in `11`, Sezione 3: 8 strade su 9 con prova (prova A, catture 001-004 e 006,
`prova_sonda.py`, `margine.*`); 1 buco (W relativo, C25). Prova "alle 2 di notte": prova A con un Verilator vero passato
per cartella relativa; prova "ostile": catture 002 e 006 (cartella sbagliata). Nessuna prova dipende da tempo o rete.

## Sezione 7. Prestazioni

Esempio di Antmicro ricompilato ogni volta (`rm -rf obj_ex`): 141 s per tutta `esegui.sh`, memoria massima 48%. Nessun
rilievo.

## Sezione 8. Osservabilità

`versione.txt` ora contiene anche l'errore di un Verilator che non parte (003); i messaggi di uscita 2 nominano la
cartella. Resta che `esegui.sh` esce con 0 quando le compilazioni falliscono (preesistente, gli esiti sono nei
riassunti). Nessun rilievo nuovo.

## Sezione 9. Rilascio

Nessun rilascio: documento e script sul ramo. Ordine: rimedi C23-C25 nello stesso thread del piano, poi revisore nuovo.
Ritorno indietro: `git revert` del commit di correzione. Nessun rilievo.

## Sezione 10. Traiettoria

Debito: tre bassi di testo e script; il cambio di contratto per le sonde resta "da stimare" (scritto, con il sì).
Reversibilità 5/5. Un ingegnere nuovo fra 12 mesi capisce U5c parte 1 da r. 478 (dopo C24) e da `RISULTATI-UVM.md`.
Nessun rilievo.

## Sezione 11. Design e UX

SKIPPED (no UI scope).

## Rilievi CEO (con prova e voto)

| ID | Voto | Prova | Rimedio |
|---|---|---|---|
| C23 | BASSO | `PIANO-v4.md:694` contro `:557-561` e `:26` | §9 voce 10 con il lavoro completo della sonda |
| C24 | BASSO | `PIANO-v4.md:478` contro `esegui.sh:10-11`, `:19` e `RISULTATI-UVM.md:52`; catture 001-002 | frase in ordine |
| C25 | BASSO (preesistente) | cattura 005 | `W` reso assoluto |

Totale: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.** Esito per la regola del progetto: **PULITO**.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` = `unset`, `codex` non installato → `CODEX_MODE: not_installed`. "Running the outside voice
automatically (standard step). Disable: `gstack-config set codex_reviews disabled`." Native fallback: lo strumento Agent
(tipo Plan) non c'è in questa istanza. "Outside voice unavailable: Plan agent type not offered; Codex not installed.
Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)". Per CLAUDE.md il revisore esterno (un'altra istanza di Claude con solo i file e la
domanda) **va lanciato dalla sessione principale**. Registro (non salvato): `{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"000847e"}`.

## TODO

Nessun TODO: in HOLD SCOPE un TODO deve chiudere un buco provato dello scope accettato; C23-C25 sono correzioni dirette.

## Decision ledger

| ID e chi | Contratto e prova | Attuale | Proposto | Stato | Approvazione esatta e scope |
|---|---|---|---|---|---|
| MODE (chiamante) | compito: HOLD SCOPE | HOLD SCOPE | — | approved | istruzione del chiamante; deciso da Claude, da rivedere |
| R31 / C23 (Sez. 1) | r. 694 contro r. 557-561 | "file del convertitore" | parentesi completa (segno FNX-IR, `controlla_porte`, guscio) | approved (auto, da rivedere) | solo il testo di §9 voce 10 |
| R32 / C24 (Sez. 4) | r. 478 contro `esegui.sh:10-19` | frase rimescolata | frase in ordine | approved (auto, da rivedere) | solo il testo di r. 478 |
| R33 / C25 (Sez. 2) | cattura 005 | `W=$1` | `W=$(cd "$1" && pwd) \|\| exit 2`, catture 004-005 rifatte | approved (auto, da rivedere) | `esegui.sh` r. 6 e 14 |

Nessuna riga rientra nei casi 1-5 di "Autorizzazione" di CLAUDE.md (0 €, reversibile, dentro il lavoro concordato).
Approval readiness: PASS (MODE, R31-R33, con l'auto-decisione della sessione spawned; nessuna applicata qui: il
compito vieta di modificare il piano e lo script).

## NOT in scope

- Codice di uscita diverso da 0 quando le compilazioni falliscono (preesistente, deciso al giro 3).
- Controllo di `verilator_bin` accanto a `verilator` (la versione vera è già in `versione.txt`).
- Scrivere il segno delle sonde nel contratto (lavoro del padrone del FNX-IR, con il sì di §9 voce 10).

## What already exists

`mercato/uvm/` (script con i controlli), `ambiente.sh`, `margine.*`, `banco/verilator.py`, `CONTROLLO.md` (N1, N2),
regola dei contratti (§5): riusati.

## Dream state delta

Dopo `000847e` e i tre bassi, U5c parte 1 è pronta per il primo tag nuovo di Verilator e G5 ha il lavoro scritto per
intero; manca la stima della sonda e della correzione del convertitore (sì di Mirco), come già scritto.

## Error & Rescue Registry

Righe della Sezione 2 (9 righe): 0 lacune critiche (nessuna senza prova, senza gestione e silenziosa).

## Failure Modes Registry

```
  CODEPATH              | FAILURE MODE          | RESCUED? | TEST?     | USER SEES?             | LOGGED?
  ----------------------|-----------------------|----------|-----------|------------------------|--------
  esegui.sh FNX dir     | prefisso senza bin    | Y (2)    | Y (002)   | messaggio              | stdout
  esegui.sh FNX dir     | verilator rotto       | N        | Y (003)   | errore in versione.txt | file
  esegui.sh W           | W assente             | Y (2)    | Y (004)   | messaggio              | stdout
  esegui.sh W           | W relativo            | N        | Y (005)   | "Cannot find file"     | riassunti
  G5 sonda              | out normale           | Y (H5)   | Y (prova) | ErroreVerilator        | eccezione
```
0 CRITICAL GAPS.

## Diagrammi prodotti

Architettura (Sez. 1), errori (Sez. 2), flusso dei dati (Sez. 4), 0C, 0I. Macchina a stati, rilascio, ritorno: non
applicabili (nessuno stato nuovo, nessun rilascio). Diagrammi vecchi nei file toccati: nessun diagramma ASCII in
`PIANO-v4.md` §5-§9 o in `esegui.sh`; 0 vecchi.

## Implementation Tasks

`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito). Stessi compiti di
`11` (T15, T16):
- [ ] **T15 (P2, umano ~15 min / CC ~3 min)** — PIANO-v4 r. 478 e r. 694 — C24, C23. Verify: rilettura contro
  `esegui.sh:9-19` e r. 556-562.
- [ ] **T16 (P3, ~15 min / ~3 min)** — `esegui.sh` r. 6 e 14 — C25. Verify: catture 004 e 005 rifatte, prova A invariata.

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | quinto giro; rimedi del giro 4 tutti fatti  |
  | Step 0               | HOLD SCOPE; nessuna scelta nuova            |
  | Section 1  (Arch)    | 1 issue found (C23)                         |
  | Section 2  (Errors)  | 9 error paths mapped, 0 GAPS critici (C25)  |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 6 edge cases mapped, 1 unhandled (C25); C24 |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | Diagram produced (in 11), 1 gap             |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found                                |
  | Section 9  (Deploy)  | 0 risks flagged                             |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 3           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 9 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 5 (arch, errori, dati, 0C, 0I)              |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows, 2 unverified                      |
  +====================================================================+
```
Esito per la regola del progetto: **PULITO** (C 0, A 0, M 0, B 3).
`PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase ceo`
su questo file).

## Unresolved Decisions

Nessuna (tutte auto-decise, da rivedere). Aperto fuori dalle decisioni: revisore esterno dalla sessione principale.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (not persisted) | CLEAR (not persisted) | mode: HOLD_SCOPE, 0 critical gaps (3 bassi da correggere) |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (`11-plan-eng-review-giro5.md`, not persisted) | ISSUES OPEN | 3 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente).
- **VERDICT:** CEO CLEAR in questa istanza (not persisted: registro non scritto, vietato dal compito); Eng non CLEAR
  (3 bassi aperti): eng review required. Per la regola del progetto: PULITO (0 critici, 0 alti provati).

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-ceo-review","timestamp":"2026-12-19T11:40:00Z","status":"clean","unresolved":0,"critical_gaps":0,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"000847e"}'`

NO UNRESOLVED DECISIONS
