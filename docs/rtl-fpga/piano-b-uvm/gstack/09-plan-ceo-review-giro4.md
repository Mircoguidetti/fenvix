# plan-ceo-review, giro 4, del "Piano B UVM anticipato" in PIANO-v4 (commit f40c67a, 19/12/2026)

Bersaglio (fisso, nominato dal chiamante): il commit `f40c67a`, correzioni del giro 3 al "Piano B UVM anticipato" in
`docs/rtl-fpga/PIANO-v4.md` (fase 5, 5b, §1, §3, §4, §7, §9) e negli script `lab/rtl-fpga/mercato/uvm/`. Diff:
`git diff 8aa7aca f40c67a -- docs/rtl-fpga/PIANO-v4.md docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/piano-b-uvm
lab/rtl-fpga/mercato/uvm`; dopo `f40c67a` nessun cambio a questi file (`git diff f40c67a HEAD`: vuoto). Modo: **HOLD
SCOPE** (dato dal chiamante, "deciso da Claude, da rivedere"). Domanda: le correzioni sono giuste e complete e il resto
del piano non le contraddice.

## Cosa ha verificato / cosa NON ha verificato

Le prove sono le stesse del giro 4 di `plan-eng-review` (`08-plan-eng-review-giro4.md`, sezione in cima), fatte in
questa stessa istanza il 19/12 su una copia del banco in `/tmp/gp4/`:
- **Verificato (esperimento):** l'opzione `FNX_VERILATOR_DIR` con un Verilator vero in un'altra cartella e percorsi
  relativi fa passare dalla cartella tutte e 5 le compilazioni e il `--version`, e dà 29/26/3 errori e `UVM_ERROR 0`
  (prova A): la frase del piano r. 478 è giusta. Cartella assente → uscita 2 (cattura 001). Cartella senza `verilator`
  → 5.054 in silenzio, uscita 0 (cattura 002). `verilator` che non parte → `versione.txt` vuoto (cattura 003). `W`
  sbagliato → `rm -rf obj_ex` nella cartella di lancio (cattura 004).
- **Verificato (esperimento):** una sonda come `out` in più fa fermare il controllo H5 del banco della fase 1
  (`controlla_porte`, `lab/rtl-fpga/fase1/banco/verilator.py` r. 57-60): `ErroreVerilator ... solo in FNX-IR [('OUT',
  'w', 1)]` (prova in `/tmp/gp4/sonda/`).
- **Verificato (programma):** `margine.py` e `margine.awk` uguali ai file salvati; il commit non tocca i conti.
- **Verificato (comando/fonte):** ultimo tag Verilator `v5.054`; Antmicro/CHIPS Alliance dichiarano il supporto a
  UVM 2017 "upstream" in Verilator (titoli delle pagine "Support for upstream UVM 2017 in Verilator", chipsalliance.org e
  antmicro.com, ottobre 2025; letto solo il titolo): coerente con U0 del piano.
- **NON verificato:** che `circt-verilog` tenga i nomi dei fili; un Verilator più nuovo di 5.054 (non esiste); se un
  cliente pagherà il Piano B (non verificabile: dato di mercato futuro). Ore STIMATE da chi ha scritto il piano.

## Skill e modo

- gstack `plan-ceo-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` r. 1-1933 (comprese Outside Voice, Required Outputs, report,
  dashboard ed EXIT PLAN MODE GATE), `ETHOS.md` (Search Before Building). `gstack-skill-start --skill plan-ceo-review` con
  `GSTACK_SESSION_KIND=spawned`, `GSTACK_HOME=/tmp/gp4/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`,
  `SESSION_KIND: spawned`, `QUESTION_TUNING: false`, `SESSION_ID: 514-1797677818-476eeb91`; blocco "spawned-session"
  seguito (nessuna domanda, raccomandazione presa, nessun consenso, nessun aggiornamento, nessuna telemetria).
- Step 0 della skill (base): nessuna PR, `gh` non usato; `origin/HEAD` non usato senza `git fetch` (vietato dal
  compito); base del bersaglio `8aa7aca` dal chiamante.
- Prerequisito `/office-hours`: saltato (sessione spawned). Brain context: "brain unreachable; no cache" per tutti i
  digest. Learnings: `CROSS_PROJECT: unset`, domanda non fatta (cambierebbe la configurazione), nessun learning.
- Landscape Check: `NEEDS_ASIDE: Linux`; WebSearch "Verilator UVM support status 2026 release notes" e "FPGA
  emulation internal signal probes ..." (query senza nomi del progetto). **[Layer 1]** UVM su Verilator è sostenuto da
  Antmicro/CHIPS Alliance (UVM 2017 upstream); **[Layer 2]** nei risultati non c'è un'uscita più nuova di 5.054;
  **[Layer 3]** il Piano B (guscio nel simulatore del cliente) resta la scelta giusta per i banchi scritti per VCS come
  quello della UART.
- File scritti nel repo: solo questo rapporto. Piano CEO (0H) saltato dal modo; registro delle revisioni, compiti JSONL
  e metriche **non salvati** (vietato dal compito): strada "not persisted", comando del registro in fondo.

## PRE-REVIEW SYSTEM AUDIT

`git log --oneline -30`: dopo `f40c67a` solo lavoro sulla licenza Vivado (`0cfe638`...`2812658`) e merge; `git stash
list`: vuoto. File più toccati in 30 giorni: `REGISTRO-GSTACK.md` (70), `converti.py` (38), `FNX-IR.md` (27). Letti:
`CLAUDE.md`, il piano (§1, §3, §4, fase 5, 5b, §7, §9), `RISULTATI-UVM.md`, `FNX-IR.md` §1-2, `banco/verilator.py`.
`TODOS.md` assente. Design doc: "No design doc found". UI: nessuna (DESIGN_SCOPE no).
**Retrospettiva:** lo script di U5c parte 1 è al quarto giro di rilievi (giro 1 M1, giro 2 E9, giro 3 E12/C13, ora
C19): ogni correzione chiude il guasto provato e lascia fuori una parte del rimedio approvato. Segnale: le correzioni
vanno controllate contro l'elenco del rimedio, non solo contro il guasto.

## Step 0

### 0A. Premessa

Problema vero: avere il Piano B pronto per i clienti che usano un simulatore a pagamento (decisione di Mirco del
19/12), senza spostare la fine del progetto. Il commit tocca due cose: lo strumento per rifare U5c parte 1 con un
Verilator nuovo (risolve direttamente: dice se un Verilator nuovo compila il banco della UART) e il modo di G5 per
leggere i segnali interni (risolve direttamente il blocco "Can't find definition of 'uart_core'"). Costo del non fare:
U5c parte 1 rifatta con un Verilator sbagliato darebbe di nuovo 29/26/3 (C19); G5 partirebbe con un mezzo che il banco
respinge (C18).

### 0B. Codice che c'è già e righe di realtà

| Sotto-problema | Cosa c'è già | Riuso |
|---|---|---|
| Verilator a parte | `ambiente.sh`, `esegui.sh`, `prova1.sh` | sì, con `FNX_VERILATOR_DIR` |
| segnali interni (registri) | ricerca dei nomi di G1-G2, nomi `reg` con `/` | sì |
| segnali interni (fili) | nessun nome nel FNX-IR; `out` per le porte; banco H5 | serve un segno per le sonde (C18) |
| conti | `margine.py` / `margine.awk` | invariati |

Righe di realtà (`gstack-plan-reality rows --phase ceo`, livello 1); tabella delle premesse completa in `08` (12
premesse, stesse ricevute):
- `REALITY: premise-table finding 12 premesse; 1 falsa (sonda "nessun cambio al contratto", C18), 2 vere in parte (cartella "controllata", versione in versione.txt: C19), 1 contraddetta (§3 r. 78, C20); unverified=2 (nomi dei fili in circt-verilog; Verilator più nuovo) docs/rtl-fpga/PIANO-v4.md:557`
- `REALITY: already-done pass dopo f40c67a nessun cambio ai file del bersaglio (git diff f40c67a HEAD vuoto); nessun git fetch (vietato) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: surface-check finding la sonda come out non passa controlla_porte (H5) del banco lab/rtl-fpga/fase1/banco/verilator.py:57`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare), ordine UVM poi cocotb (17/12) e regola dei 4 mesi rispettati docs/rtl-fpga/PIANO-v4.md:516`
- `REALITY: numbers pass margine.py = margine.awk = file salvati; 29/26/3 e UVM_ERROR 0 rifatti lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue; rimedi R21-R25 del giro 3: R22-R25 applicati, R21 in parte (C19) lab/rtl-fpga/mercato/uvm/esegui.sh:9`
- `REALITY: pr-count pass nessuna PR; documento e script sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:77`
- `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase ceo`
  su questo file)

### 0C. Stato sognato

```
  OGGI (f40c67a)                         QUESTO PIANO                          FRA 12 MESI
  U5c p.1: script con FNX_VERILATOR_DIR  U5c p.1 rifatta a ogni tag nuovo,     banchi UVM dei clienti sul guscio,
  (provato con Verilator vero); G5:      G5 con sonde, UART sul guscio in      in Verilator o nel loro simulatore
  sonde scritte come `out` (C18)         xsim (P2) e in VCS/Xcelium (P3)       (Piano B), anche con fili interni
```
Il piano va verso l'ideale; C18 e C19 sono buchi di precisione, non di direzione.

### 0D-0E. Alternative e modo

Nessuna scelta di strada nuova richiesta: "No new approach decision was needed". Modo dato dal chiamante (scelta
esplicita, salta i passi 2-3 di 0E). Handoff (`gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "MODE (compito del
chiamante)"`):

Mode: HOLD SCOPE; approved decisions: MODE (compito del chiamante). Si tiene lo scope del commit (correzioni del giro
3) e si cercano guasti, casi limite e contraddizioni nel resto del piano; nessuna espansione. Provenienza: istruzione
esplicita del chiamante, nessuna domanda.

### 0G. Analisi HOLD SCOPE

1. Complessità: 4 file cambiati (piano, `RISULTATI-UVM.md`, `esegui.sh`, `prova1.sh`), 0 classi: sotto le soglie.
2. Minimo: testo e poche righe di script; nulla da rimandare.
3. Criteri da tenere: R21-R25 del giro 3 (approvati, auto). Le riparazioni che servono a rispettarli sono nello scope:
   la parte mancante di R21 (C19) e la precisione della sonda di R22 (C18). Nessun elemento da rimandare.

### 0I. Interrogazione nel tempo (per chi fa U5c parte 1 e G5)

```
  ORA 1 (basi):        compilare Verilator al tag nuovo: quale cartella passare? Il piano dice "<cartella>": se si
                       passa il prefisso e non bin/, lo script usa 5.054 in silenzio (C19)
  ORE 2-3 (logica):    G5: le sonde come `out` fanno fermare il banco H5 e diventano porte del guscio (C18)
  ORE 4-5 (insieme):   §3 dice che G5 parte dopo G1-G2 e G4: manca la sonda (C20)
  ORE 6+ (prove):      `W` scritto male → rm -rf obj_ex fuori da W (C21)
```
Ore: umano ~1 h, CC ~10 min per i rimedi di testo e script (STIMATO). Nessun blocco di fattibilità.

## Sezione 1. Architettura

Current scope: modo HOLD SCOPE (chiamante); righe in vigore: MODE; R21-R25 del giro 3 approvati (auto), ora
controllati. Accettato: il commit. Pendente: R31-R35 sotto.

```
  esegui.sh ──(FNX_VERILATOR_DIR assoluta)──► PATH ──► verilator ──► log in $LOG
        │                                         └── se manca nella cartella: verilator di ambiente.sh (C19)
        └── cd "$W" (non controllato) ──► rm -rf obj_ex (C21)
  convertitore ──► FNX-IR (in/reg/mem/out) ──► banco H5: porte == in/out
                              └── sonda come out ──X (C18)
  §3 tabella: G5 ◄── G1-G2, G4 (manca la sonda: C20)
```
Accoppiamento nuovo: le sonde legano G5 al contratto FNX-IR e al banco della fase 1 (C18): giustificato, ma va scritto.
Punti singoli di guasto: il Verilator scelto dal PATH (C19). Sicurezza: nessuna superficie nuova (script locali, 0 €).
Ritorno indietro: testo e script, `git revert`, minuti.

- **C18 (MEDIO)** = E14 di `08`. Prova: `PIANO-v4.md:557` "(nessun cambio al contratto, `out` esiste già)" contro
  `banco/verilator.py:57-60`; prova in `/tmp/gp4/sonda/`: `ErroreVerilator ... solo in FNX-IR [('OUT', 'w', 1)]`; il
  generatore del guscio prende le porte da `in`/`out` (r. 472). Perché MEDIO: 0 €, 5b, già "da stimare" con il sì di
  Mirco, guasto rumoroso. Decision gate: rimedio raccomandato preso (auto, da rivedere), R31.

## Sezione 2. Mappa errori e rimedi (a livello di capacità)

```
  CAPACITÀ                         | COSA PUÒ ANDARE STORTO                  | CLASSE
  ---------------------------------|-----------------------------------------|---------------------------
  esegui.sh, scelta del Verilator  | cartella assente                        | uscita 2 (gestito)
                                   | cartella senza verilator                | ripiego silenzioso (C19)
                                   | verilator che non parte                 | versione.txt vuoto (C19)
  esegui.sh, cartella di lavoro    | W sbagliato                             | cd fallito, rm fuori da W (C21)
  esegui.sh, compilazioni          | errori di Verilator                     | uscita N nei riassunti (gestito)
  G5, sonde                        | sonda come out                          | ErroreVerilator H5 (C18)

  CLASSE                     | GESTITO? | AZIONE                           | CHI LO VEDE
  ---------------------------|----------|----------------------------------|-----------------------------
  cartella assente           | S        | exit 2 con messaggio             | chi lancia
  ripiego silenzioso         | N ← GAP  | —                                | nessuno (solo versione.txt)
  versione.txt vuoto         | parziale | uscite 127 nei riassunti         | chi legge i riassunti
  cd fallito                 | N ← GAP  | —                                | nessuno, uscita 0
  ErroreVerilator H5         | S        | il banco si ferma                | chi fa G5
```
- **C19 (MEDIO)** = E15 di `08`. Prova: catture 002 (prefisso `inst` → 5.054, uscita 0, nessun avviso) e 003
  (`versione.txt` 0 byte); R21 del giro 3 chiedeva "cartella resa assoluta e controllata", "`--version 2>&1`";
  `esegui.sh:10` controlla solo che la cartella esista, `:18` senza `2>&1`. Perché MEDIO: dato sbagliato in silenzio
  proprio sulla domanda di U5c parte 1, ma 0 €, passo che oggi non si fa, `versione.txt` lo dice a chi lo legge.
  Decision gate: rimedio raccomandato preso, R32.
- **C21 (BASSO)** = B8 di `08`. Prova: cattura 004 (`obj_ex/importante.txt` cancellato dalla cartella di lancio, uscita
  0). Rimedio `cd "$W" || exit 2`, R34.

## Sezione 3. Sicurezza e minacce

Superficie: due variabili d'ambiente dell'operatore sulla sua macchina (`FNX_VERILATOR_DIR`, `LOG`); usate solo come
assegnamenti (`PATH=...`, nessuna valutazione come comando): nessuna iniezione. Nessun segreto, nessuna rete, nessuna
spesa. Minaccia: cancellazione fuori da `W` (C21): probabilità bassa, impatto basso (cartella rigenerabile); non mitigata.
Nessun rilievo di sicurezza oltre C21.

## Sezione 4. Flussi di dati e casi limite

```
  FNX_VERILATOR_DIR ─► cd && pwd (assoluta) ─► [manca?] exit 2 ─► PATH davanti ─► verilator --version ─► $LOG/versione.txt
     ombre: vuota → opzione spenta (giusto) | relativa → assoluta (prova A) | senza verilator → 5.054 (C19)
            | verilator rotto → file vuoto (C19) | con ':' nel nome → PATH spezzato (non realistico, non rilievo)
  LOG ─► mkdir -p ─► cd && pwd ─► riassunti
     ombre: vuota → log/ (sovrascrive 5.054: scritto nelle istruzioni) | relativa → assoluta (prova A)
  W ─► cd (non controllato) ─► rm -rf obj_ex ─► compilazioni
     ombre: sbagliata → lavoro nella cartella di lancio (C21) | relativa → $W/uvmcore sbagliato dopo cd (preesistente, uso scritto assoluto)
```
Interazioni: lanciare due volte con lo stesso `LOG` sovrascrive i riassunti (atteso). Nessun rilievo nuovo oltre C19 e
C21.

## Sezione 5. Qualità

- **C22 (BASSO)** = B9 di `08`. Prova: `esegui.sh:17` "la versione va in log/versione.txt" e `:5` "vanno in
  log/<nome>.txt", mentre con `LOG` vanno in `$LOG`. Rimedio: commenti con `$LOG`, R35.
- Nomi: `FNX_VERILATOR_DIR` dice cosa è ed evita lo scontro con `VERILATOR_BIN` (giusto). Nessuna complessità nuova.

## Sezione 6. Prove

Diagramma delle prove in `08` (sezione 3): 4 strade provate (prova A, catture 001, margine), 4 buchi (catture 002, 003,
004, sonda). Per la regola del progetto le prove richieste dal rimedio approvato R21 ("prova con un Verilator vero")
sono state fatte dal commit e rifatte qui (prova A). Prova a "le 2 di notte di venerdì": catture 002-004 rifatte dopo i
rimedi. Prova del QA ostile: cartella del prefisso (002), `W` sbagliato (004). Nessuna prova dipende da tempo o rete.

## Sezione 7. Prestazioni

`rm -rf obj_ex` fa ricompilare l'esempio ogni volta: 155 s misurati; memoria al massimo 52% della macchina. Nessun
rilievo.

## Sezione 8. Osservabilità

`versione.txt` è l'unico segnale di quale Verilator è stato usato: oggi è scritto anche quando il Verilator scelto non è
quello della cartella (C19) e resta vuoto quando non parte (C19). Con il rimedio R32 il segnale diventa affidabile. Gap
contato in C19, non a parte.

## Sezione 9. Rilascio

Nessun rilascio: documento e script locali. Ordine: i rimedi di testo e script prima di rifare U5c parte 1 al primo tag
nuovo di Verilator. Rischio: chi segue la tabella §3 avvia G5 prima della sonda.
- **C20 (BASSO)** = B7 di `08`. Prova: `PIANO-v4.md:78` "| G5 (5b) | G1-G2 (ricerca dei nomi) e G4 | i segnali interni
  si leggono con la ricerca dei nomi |" contro r. 554-558 (fili non visti, sonda con il sì di Mirco). Rimedio: aggiungere
  la sonda fra le dipendenze di G5, R33.

## Sezione 10. Traiettoria

Debito: C18 (sonda non definita nel contratto). Reversibilità 5/5 (testo e script). Un ingegnere nuovo fra 12 mesi
capisce `FNX_VERILATOR_DIR` dal commento; le sonde vanno scritte nel contratto per essere ovvie. Nessun altro rilievo.

## Sezione 11. Design e UX

SKIPPED (no UI scope).

## Rilievi CEO (con prova e voto)

| ID | Voto | Prova | Rimedio raccomandato (deciso da Claude, da rivedere) |
|---|---|---|---|
| C18 | MEDIO | `PIANO-v4.md:557`; `banco/verilator.py:57-60`; `/tmp/gp4/sonda` → `ErroreVerilator` | togliere "nessun cambio al contratto"; segno delle sonde nel FNX-IR (versione nuova, padrone del contratto), cambi a `controlla_porte` e al generatore del guscio, nel "da stimare" di §9 voce 10 |
| C19 | MEDIO | catture 002 e 003; R21 del giro 3 | `[ -x "$FNX_VERILATOR_DIR/verilator" ]` con uscita 2; `--version ... 2>&1`; `<cartella>/bin` nel piano r. 478 |
| C20 | BASSO | `PIANO-v4.md:78` contro `:554-558` | riga di G5 in §3 con la sonda |
| C21 | BASSO | cattura 004 | `cd "$W" \|\| exit 2` |
| C22 | BASSO | `esegui.sh:5`, `:17` | commenti con `$LOG` |

Nota, non rilievo: la prova del convertitore sui chip di U5 (C15 del giro 3) è nel paragrafo della 5b (r. 548-549), non
nella riga di U5; il momento è quello giusto.

Totale CEO: **CRITICO 0, ALTO 0, MEDIO 2, BASSO 3.** Esito della skill per la regola del progetto: **PULITO** (0
critici e 0 alti provati); medi e bassi da correggere e rileggere.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` non impostato, `codex` non installato → `CODEX_MODE: not_installed`. "Running the outside
voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`." Native fallback (agente Plan
con timer): lo strumento Agent non c'è in questa istanza. "Outside voice unavailable: Plan agent type not offered; Codex
not installed. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions and
Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". Per CLAUDE.md il revisore esterno (altra istanza di Claude con solo
file e domanda) **va lanciato dalla sessione principale**. Registro (non salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"049db18"}`.

## TODO

HOLD SCOPE: nessun TODO (i rimedi sono riparazioni dello scope accettato). `TODOS.md` assente.

## Decision ledger

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione esatta e scope |
|---|---|---|---|---|---|
| MODE (0E) | compito del chiamante | — | HOLD SCOPE | approvato | "plan-ceo-review in modo HOLD SCOPE (deciso da Claude, da rivedere)" nel compito |
| R31 / C18 (Sez. 1, 5b) | vedi tabella | sonda = `out`, "nessun cambio al contratto" | segno delle sonde nel contratto, cambi a banco e guscio, nel "da stimare" | approvato (auto, da rivedere) | solo testo della riga di G5; il cambio del contratto non si avvia (lavoro con il sì di §9 voce 10) |
| R32 / C19 (Sez. 2, fase 5) | vedi tabella | cartella solo "esiste" | `-x verilator`, `2>&1`, `<cartella>/bin` | approvato (auto, da rivedere) | `esegui.sh`, PIANO r. 478 |
| R33 / C20 (Sez. 9, §3) | vedi tabella | G5 senza sonda in §3 | sonda fra le dipendenze | approvato (auto, da rivedere) | PIANO r. 78 |
| R34 / C21 (Sez. 2) | vedi tabella | `cd "$W"` senza controllo | `\|\| exit 2` | approvato (auto, da rivedere) | `esegui.sh:13` |
| R35 / C22 (Sez. 5) | vedi tabella | commenti a `log/` | `$LOG` | approvato (auto, da rivedere) | `esegui.sh:5`, `:17` |

Nessuna scelta rientra nei casi 1-5 di "Autorizzazione" (nessuna spesa, nessun lavoro nuovo avviato, nessuna modifica
fuori dal progetto). Approval readiness: PASS (MODE, R31-R35, ciascuna con l'auto-decisione della sessione spawned;
nessuna applicata qui: il compito vieta di modificare piano e script).

## NOT in scope

- Definire il segno delle sonde nel contratto o cambiare banco e guscio (lavoro del padrone del FNX-IR, con il sì di §9
  voce 10).
- Uscita diversa da 0 quando le compilazioni falliscono (preesistente).
- `W` relativo (preesistente; l'uso scritto è assoluto).

## What already exists

Script del banco con `FNX_VERILATOR_DIR` (provato), `ambiente.sh`, `margine.*`, FNX-IR (`out`, nomi gerarchici dei
registri), `banco/verilator.py` (H5), `converti.py`. Riusati.

## Dream state delta

Dopo i rimedi R31-R35 lo strumento di U5c parte 1 dà un dato affidabile (o si ferma), e G5 ha un mezzo per i fili che il
resto della catena accetta. Resta lontano dall'ideale solo ciò che è già fuori: la UART che non converte (memoria) e P3.

## Error & Rescue Registry

| Capacità | Guasto | Gestito | Chi lo vede | Chi deve verificare |
|---|---|---|---|---|
| scelta del Verilator | cartella assente | sì, exit 2 | chi lancia | — |
| scelta del Verilator | cartella senza verilator | **no (GAP)** | nessuno | chi corregge `esegui.sh` (R32) |
| scelta del Verilator | verilator che non parte | in parte | chi legge i riassunti | R32 |
| cartella di lavoro | `W` sbagliato | **no (GAP)** | nessuno | R34 |
| sonde di G5 | sonda come `out` | sì (H5 ferma) | chi fa G5 | padrone del FNX-IR (R31) |

## Failure Modes Registry

```
  CODEPATH                 | FAILURE MODE               | RESCUED? | TEST? | USER SEES?   | LOGGED?
  -------------------------|----------------------------|----------|-------|--------------|--------
  esegui.sh:9-12, :18      | cartella senza verilator   | N        | N     | Silent       | versione.txt (5.054)   ← CRITICAL GAP
  esegui.sh:18             | verilator che non parte    | parziale | N     | uscite 127   | .log
  esegui.sh:13, :19        | W sbagliato, rm fuori da W | N        | N     | Silent       | no                     ← CRITICAL GAP
  G5 sonde (piano)         | out respinta da H5         | S        | N     | errore       | sì
  esegui.sh:10             | cartella assente           | S        | S(001)| messaggio    | sì
```
Totale 5 righe, 2 CRITICAL GAP nel senso della skill (C19 MEDIO e C21 BASSO per il progetto).

## Diagrammi prodotti

Architettura (Sez. 1), mappa degli errori (Sez. 2), flussi di dati con ombre (Sez. 4), stato sognato (0C), tempo (0I).
Stato e rilascio: nessuna macchina a stati nuova, nessun rilascio. **Stale Diagram Audit:** i file toccati (piano,
script) non hanno diagrammi ASCII legati a questo cambio: 0 vecchi.

## Implementation Tasks

`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito). Stessi compiti di
`08` (T13, T14), riferiti qui:

- [ ] **T13 (P2, umano: ~30 min / CC: ~5 min)** — `esegui.sh` — `-x verilator`, `2>&1`, `cd` controllato, commenti —
  C19, C21, C22. Verify: catture 002-004 rifatte, prova A invariata.
- [ ] **T14 (P2, ~20 min / ~5 min)** — PIANO-v4 G5, §3 r. 78, r. 478 — C18, C20. Verify: rilettura.

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | quarto giro sullo script di U5c p.1         |
  | Step 0               | HOLD SCOPE (chiamante); nessuna scelta nuova|
  | Section 1  (Arch)    | 1 issue found (C18)                         |
  | Section 2  (Errors)  | 6 error paths mapped, 2 GAPS (C19, C21)     |
  | Section 3  (Security)| 0 issues found, 0 High severity (C21 in 2)  |
  | Section 4  (Data/UX) | 9 edge cases mapped, 2 unhandled (C19, C21) |
  | Section 5  (Quality) | 1 issue found (C22)                         |
  | Section 6  (Tests)   | Diagram produced (in 08), 4 gaps            |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (parte di C19)                  |
  | Section 9  (Deploy)  | 1 risk flagged (C20)                        |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1 (C18)     |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 2 GAPS                              |
  | Failure modes        | 5 total, 2 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 5 (architettura, errori, dati, 0C, 0I)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 2 unverified       |
  +====================================================================+
```
Voto del progetto: **PULITO** (C 0, A 0, M 2, B 3).

## Unresolved Decisions

Nessuna (tutte auto-decise, da rivedere). Fuori dalle decisioni resta il revisore esterno, da lanciare dalla sessione
principale.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non registrata: not persisted) | ISSUES OPEN | mode: HOLD_SCOPE, 5 issues (M 2, B 3), 2 critical gaps |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (`08-plan-eng-review-giro4.md`, non registrata) | ISSUES OPEN | 5 issues (M 2, B 3), 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata in questa istanza.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito). Per la regola
  del progetto l'esito è PULITO: 0 critici e 0 alti provati.

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-ceo-review","timestamp":"2026-12-19T11:05:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"049db18"}'`

NO UNRESOLVED DECISIONS
