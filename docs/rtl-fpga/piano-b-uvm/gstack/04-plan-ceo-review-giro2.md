# plan-ceo-review, giro 2, del "Piano B UVM anticipato" in PIANO-v4 (commit 1b6e92e, 19/12/2026)

Bersaglio (fisso): il commit `1b6e92e`, correzioni del giro 1 in `docs/rtl-fpga/PIANO-v4.md` (§2, §3, §4, fase 5,
fase 5b, §7, §9), `mercato/MERCATO.md` e `lab/rtl-fpga/piano-b-uvm/`. Modo: **HOLD SCOPE** (deciso da Claude, da
rivedere, come chiesto nel compito). La decisione di Mirco del 19/12 ("Sì, anticiparlo") non si rimette in discussione.
Rapporto tecnico gemello: `03-plan-eng-review-giro2.md` (stessi fatti, rilievi E9-E11, B1-B3).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, tre modi):** `margine.py` e `margine.awk` rifatti in `/tmp/gp2/` (copia di `1b6e92e`):
  uscite uguali fra loro e ai file salvati; terzo modo con `bc`: 3,6253 € e 7,2505 € (P2 voce B), tetto 5,9817 e
  11,9634 €, 5b 17-30 h = 2,125-3,75 g e 8,63-15,23 g, fase 5 −1,625 g nel caso alto. Tutti i numeri del piano tornano.
- **Verificato (dati, due modi):** C1 = 83 su 280: 81 con UVM, 21 con simulatore a pagamento, 19 con tutti e due;
  A+B = 18 (`mercato/dati/gruppi-per-azienda.csv`, Python e awk).
- **Verificato (esperimento):** gli script di U5c parte 1 rimettono sempre Verilator 5.054 (`prova1.sh` r. 5,
  `esegui.sh` r. 8, `ambiente.sh` r. 1); ultimo tag di Verilator oggi `v5.054`.
- **Verificato (esperimento, 0 €):** `converti2.py` sui 49 file RTL della UART di OpenTitan (`--clock clk_i=2`): ucciso
  per memoria dopo 497 s su 15 GB; il passo che esplode è `converti.py` r. 154-156 (1,16 GB di testo in 240 s, non
  finito). La prova ha superato il limite dell'80% della memoria della sessione (processo mio, nessun altro toccato).
- **Verificato (fonti, oggi):** UG973 (XSIM Basic "Limited (50 K instance max)"; funzioni non elencate in tutti i
  livelli; UVM e DPI non nominati); guida AWS F2 (XSIM di serie; AMI con "pre-installed Vivado tools and license").
  Panorama (WebSearch): la strada nota per accelerare banchi UVM è a transazioni (emulatori, co-emulazione FPGA;
  DVCon "UVM and emulation", "UVM hardware assisted acceleration with FPGA co-emulation") e i componenti DPI-C
  portabili fra simulatori esistono (MathWorks HDL Verifier) **[Layer 1]**: il piano non inventa niente.
- **Verificato (lettura):** FNX-IR v2 r. 36-38 (`negedge porta`), §5 r. 122-136 (fermate del guscio per il reset);
  `PROGETTO-n5.md` r. 179 ("Il guscio vero si costruisce nella fase 5"); OpenTitan `clk_rst_if.sv` r. 279-305 (reset a
  un istante a caso fra due fronti).
- **NON verificato:** che i chip dei banchi di U5 passino il convertitore (provato solo sulla UART); tempi del guscio
  in un simulatore a pagamento (P2/P3); licenza dell'AMI su m7i; quante aziende di C1 abbiano banchi che non girano in
  Verilator (il campione dice solo chi nomina UVM).

## Skill e modo

- gstack `plan-ceo-review` 1.0.0 (non modificata), letta per intero (`SKILL.md`, `sections/preamble.md`,
  `sections/review-sections.md` r. 1-1934). `gstack-skill-start` con `GSTACK_SESSION_KIND=spawned`:
  `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `QUESTION_TUNING: false`; blocco "spawned-session" seguito (nessuna
  AskUserQuestion; raccomandazione presa e segnata "deciso da Claude, da rivedere"; nessun consenso, nessuna scrittura
  di configurazione).
- Step 0 (piattaforma e base): nessuna PR; nessun `origin/HEAD` né `origin/main` locali; base = `main` per la regola
  di ripiego (nessun `gh` e nessun `git fetch`, come chiesto). Brain context: `product`, `goals`,
  `recent-decisions`, `user-profile` vuoti. Design doc: nessuno; offerta di `/office-hours` saltata (spawned). Learnings:
  `CROSS_PROJECT: unset`, domanda non fatta (cambierebbe la configurazione; deciso da Claude, da rivedere); nessun
  learning. Aside: `NEEDS_ASIDE`; WebSearch e WebFetch con query senza nomi del progetto.
- **Mode handoff** (`gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"`), copiato com'è:
  `Mode: HOLD SCOPE; approved decisions: none.` Applicazione: si controlla che lo scope deciso da Mirco il 19/12 e
  corretto nel giro 1 regga, senza aggiungere né togliere voci. Provenienza: istruzione esplicita del compito ("modo
  HOLD SCOPE (deciso da Claude, da rivedere)"); nessuna domanda fatta, nessun registro. No new approach decision was
  needed.
- File scritti: solo questo rapporto. Registro delle revisioni, decisioni, compiti JSONL, learnings: **non salvati**
  (il compito vieta altri file); i campi sono in fondo.

## PRE-REVIEW SYSTEM AUDIT

- `git log --oneline -5`: `61bd6b0` (merge su ISA e corsia-calendario, non tocca questi file), `1b6e92e` (bersaglio),
  `b492bdb`, `d6f9268`, `670f500`. `git stash list`: vuoto. Albero pulito (`gstack-review-read`: `DIRTY false`).
- TODO/FIXME nei file toccati: nessuno. `TODOS.md`: assente. Storia: il Piano B è al secondo giro; giro 1 NON PULITO
  (1 ALTO, il reset attivo basso della UART), corretto in `1b6e92e`. Nessun revert.
- UI: nessuna (Sezione 11 saltata).

## Step 0

### 0A. Premessa

Problema vero: i banchi UVM scritti per VCS (come OpenTitan UART, MISURATO: 29/26/3 errori in Verilator 5.054) non
entrano nella strada Verilator; il Piano B li porta nel simulatore del cliente. Il commit lo tiene. Costo del non fare:
il guscio nascerebbe con costrutti di Verilator e andrebbe rifatto. Il piano risolve il problema direttamente (guscio
standard, P0, P1) e prova il valore con P2/P3. Effetto delle correzioni sulla premessa: la sola prova del Piano B su un
banco che **ha bisogno** del Piano B (la UART) ora dipende da N5, dal convertitore (C8) e dalle regole del reset nel
guscio (C10); P3 parte su un banco di U5, cioè su un banco che gira già in Verilator. Per la parte tecnica (guscio
portabile, S_c) basta; per la prova "un banco solo VCS gira con noi" no. Lo dico come conseguenza di C8, non come
rilievo a parte.

### 0B. Codice che c'è già e righe di realtà

Riusati: `mercato/uvm/` (script), `guscio-slang/prova.py`, `svdpi.h`, xsim, AMI F2, `converti2.py` e FNX-IR v2 di N5,
guscio di prova di N5 (`lab/rtl-fpga/n5-clock/guscio/`), `margine.*`. Niente ricostruito.

| Premessa | Ricevuta | Esito |
|---|---|---|
| C1 = 83 (81 UVM, 21 simulatore) | CSV, Python e awk | vero |
| UART: 14 `negedge rst_ni` | `grep -c` | vero |
| FNX-IR v2 accetta `negedge porta` | `FNX-IR-v2.md:36` | vero |
| U5c parte 1 "così come sono" con un altro Verilator | `prova1.sh:5` + esperimento | falso (C9) |
| U5c parte 2 "NON VERIFICATO" che OpenTitan passi | prova di oggi: memoria | verificabile; oggi non passa (C8) |
| guscio con reset asincrono previsto | `PROGETTO-n5.md:179`, `PIANO-v4.md:455` | non assegnato (C10) |
| UG973 50 K istanze; AMI con licenza | fonti lette oggi | vero, RIPORTATO |
| costi e giorni di P2 e 5b | tre modi | vero |
| §1: solo il 17/12 fuori dal tetto | `PIANO-v4.md:21`, `:617-620` | incompleto (C11) |
| P3 sull'host f2 "sì di Mirco" | `PIANO-v4.md:547-550`, `:666-668` | non elencato fra le spese (C12) |

- `REALITY: premise-table finding 10 premesse; 3 false o non verificate a torto (C8, C9, C10), 2 incomplete (C11, C12); unverified=2 (chip dei banchi di U5 nel convertitore; licenza AMI su m7i) docs/rtl-fpga/PIANO-v4.md:537`
- `REALITY: already-done pass nessun commit dopo 1b6e92e sui file del piano; nessun git fetch, come chiesto docs/rtl-fpga/PIANO-v4.md:477`
- `REALITY: surface-check finding prova1.sh rimette Verilator 5.054 (C9) lab/rtl-fpga/mercato/uvm/prova1.sh:5`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 e ordine UVM poi cocotb del 17/12 rispettati docs/rtl-fpga/PIANO-v4.md:515`
- `REALITY: numbers pass margine.py, margine.awk e bc uguali; C1 81/21/19 ricontato lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue collegata; rimedi C1-C7 del giro 1 applicati docs/rtl-fpga/PIANO-v4.md:520`
- `REALITY: pr-count pass nessuna PR: documento sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:76`
- `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase ceo` su questo file)

### 0C. Stato sognato

```
  OGGI (1b6e92e)                      QUESTO PIANO (corretto)                 IDEALE A 12 MESI
  guscio non scritto; UART non        guscio standard (P0, P1) a 0 €;          un banco UVM scritto per VCS gira
  compila in Verilator; P2/P3   --->  P2 xsim e P3 su un banco di U5;    --->  nel simulatore del cliente con il
  solo sulla carta                    UART solo dopo N5 + convertitore (C8)    nostro motore, numeri S_c pubblicati
```
Il piano va verso l'ideale; il passo "banco solo VCS" resta condizionato (C8, C10).

### 0D-0E. Alternative e modo

Nessuna scelta di approccio aperta (lo scope è deciso da Mirco). Modo dal compito: HOLD SCOPE.

### 0G. Analisi HOLD SCOPE

1. Complessità: 7 file cambiati, 0 classi nuove: sotto la soglia di 8.
2. Minimo: le correzioni sono testo e conti; nessun lavoro rimandabile.
3. Invarianti: "0 € in più nella fase 5", "P2 e P3 solo con un sì", "il margine della fase 5 non si allarga con la
   5b": tutti rispettati. Riparazioni necessarie per tenerli: C8-C12 (sotto).

### 0I. Interrogazione nel tempo (per chi fa la fase 5 e la 5b)

```
  ORA 1 (fondamenta):   U5c parte 1: quale Verilator usa davvero lo script? (C9; 5 min con un verilator finto)
  ORE 2-3 (nucleo):     G0 + P0: il primo guscio a mano passa slang? P1 dentro G1-G2.
  ORE 4-5 (integraz.):  U5c parte 2: converti2 sulla UART → oggi memoria (C8); guscio con reset asincrono → regole
                        di FNX-IR v2 §5 da mettere nel generatore (C10).
  ORE 6+ (prove):       P2: istanze sotto 50 K (contare); P3 sul banco di U5, poi UART solo se C8 e C10 sono risolti.
```
Blocchi di fattibilità: C8 (per la UART). Scelte aperte: nessuna (tutte auto-decise, sotto). Sforzo umano/CC: vedi
compiti in fondo.

## Sezione 1. Architettura

**Current scope:** modo HOLD SCOPE (istruzione del compito); nessuna riga di scope nuova; accettato: P0, P1, U5c
parte 1 nella fase 5; U5c parte 2 e P2 nella 5b; P3 a parte con il sì; rimandato o rifiutato: niente.

```
 fase 5 ── G0 ─ P0 ─ G1-G2 (P1) ─ G3 ─ G4 (P0) ─ U3..U5b ─ prova finale ──► 5b: P2 ─ K0..K2
   └ U5c p.1 (ultimo tag) ──X── ambiente.sh rimette 5.054 (C9)
 N5 ─ FNX-IR v2 ─► U5c p.2 ─ converti2(UART) ──X── memoria (C8) ─ guscio + reset ──?── v2 §5 (C10) ─► P3 (UART)
                                                  P3 ─ prima su un banco di U5 (convertitore da provare sui suoi chip)
```
Accoppiamento nuovo: U5c parte 2 → N5 (scritto) e → convertitore (non scritto, C8) e → regole del guscio di N5 (non
scritte, C10). Punto unico di guasto: il convertitore per la strada Verilog (vale anche per i chip di U5; non provato
oltre la UART). Ritiro: `git revert 1b6e92e`, pochi minuti. Valore degli artefatti: i file `piano-b-uvm/` servono al
conto chiesto dalla regola del progetto (programma + secondo modo): usati, nessun artefatto inutile.

**Rilievi (con prova):**
- **C8 (MEDIO)** = E10. Prova: `converti2.py` sulla UART ucciso per memoria dopo 497 s; `converti.py` r. 154-156
  produce 1,16 GB in 240 s (non finito); il piano scrive "NON VERIFICATO" (r. 541) dove la prova costava 0 € e 10
  minuti, contro la regola di CLAUDE.md ("'Non l'ho verificato' non si scrive mai quando la verifica si poteva fare").
  Effetto: la dipendenza della UART da una correzione del convertitore manca in tabella 3 (r. 77) e nelle 2-4 h; il
  ripiego "P3 usa solo un banco di U5" c'è, quindi nessuna spesa a rischio: MEDIO.
- **C10 (MEDIO)** = E11. Prova: FNX-IR v2 §5 r. 122-136 (fermate del reset, "senza fermata il modello sbaglia");
  `PROGETTO-n5.md` r. 179; nessuna riga del piano le mette nel guscio (r. 455, 471-473, 537-541).

Decision gate: rimedi raccomandati presi (auto, da rivedere), righe R16 e R18 sotto.

## Sezione 2. Mappa errori e rimedi (a livello di capacità)

```
  CAPACITÀ                   | COSA PUÒ ANDARE STORTO                     | CLASSE
  ---------------------------|--------------------------------------------|---------------------------
  U5c p.1 (script UVM)       | usa 5.054 invece del tag nuovo             | versione sbagliata (C9)
  U5c p.2 converti2          | memoria esaurita al passo Q2g              | processo ucciso (C8)
                             | forma non in v2 (§4)                       | ErroreConversione
  guscio della UART          | impulso di reset fra due fronti            | differenza silenziosa (C10)
  P0 slang                   | funzione di sistema di Verilator           | uscita 1 (prova.py)
  P1 nm                      | simbolo di Verilator nella libreria        | prova fallita
  P2 xsim BASIC              | oltre 50 K istanze                         | limite di licenza
  P3                         | licenza o costo                            | sì di Mirco

  CLASSE                     | GESTITA? | AZIONE                              | CHI LO VEDE
  ---------------------------|----------|-------------------------------------|------------------------
  versione sbagliata         | N ← GAP  | versione nel log (R17)              | nessuno oggi (silenzioso)
  processo ucciso            | S        | il kernel lo ferma                  | chi lancia (rumoroso)
  ErroreConversione          | S        | messaggio e uscita 2                | chi lancia
  differenza silenziosa      | N ← GAP  | regole v2 §5 nel guscio (R18)       | nessuno oggi
  uscita 1 / prova fallita   | S        | il guscio non passa G4              | chi lancia
  limite di licenza          | S        | contare le istanze in P2            | chi lancia
```
Le due lacune hanno un rimedio proposto; nessuna è nel margine della fase 5 tranne C9 (1-2 h).

## Sezione 3. Sicurezza e minacce

Nessuna superficie nuova. Rete verso AMD: chiusa (403 dal proxy), il piano chiede il sì per aprirla (voce A). Spesa:
P2 voce B 3,63-7,25 € e P3 con il sì di Mirco; ore di f2 per P3 sull'host senza riga di spesa (C12). Nessun segreto nei
file del commit (letti: testo e conti). No issues found oltre a C12 (che è di spesa, non di sicurezza).

## Sezione 4. Flussi di dati e casi limite

```
 banco UVM ──► guscio SV ──DPI-C──► libmotore.so ──► uscite al fronte ──► banco
   ombra: reset asincrono fra due fronti ──► senza regole v2 §5: perso in silenzio (C10)
   ombra: chip multi-file ──► converti2 ──► memoria esaurita (C8)
   ombra: Verilator nuovo ──► ambiente.sh ──► 5.054 (C9)
```
Ordine nel tempo: un solo thread per la fase 5; nessuna corsa fra flussi. Casi limite (U5c parte 1 con tag uguale a
5.054: "non si rifà", gestito; tag nuovo: C9). Interazioni utente: nessuna UI.

## Sezione 5. Qualità

`margine.py`/`margine.awk`: intestazione "cosa conta", dati separati, uscite salvate, rifatti uguali. Rilievi di testo:
- **C11 (BASSO)** = B1: `PIANO-v4.md` r. 21 nomina solo le aggiunte del 17/12 fuori dal tetto; P2 voce B (19/12) è
  fuori anche lei (r. 617-620).
- **C9 (MEDIO)** = E9 (qualità della prova): "così come sono" con un altro Verilator; prova in `03`, Sezione 2.

## Sezione 6. Prove

Diagramma delle strade e delle prove: `03-plan-eng-review-giro2.md`, Sezione 3 (3 strade su 9 provate; 6 gap).
Prova da venerdì alle 2 di notte: P3 su un banco di U5 il cui chip è già passato da `converti2`/`converti` (oggi non
provato su nessun chip multi-file). Prova del QA ostile: un Verilator finto davanti al `PATH` (fatta oggi: lo script
lo scavalca). Prova di caos: banco UVM che dà un impulso di reset fra due fronti (`clk_rst_if.sv` lo fa): il guscio
deve fermarsi (FNX-IR v2 §5). Asserzioni: U5c parte 1 deve stampare la versione usata (no_claim: che il banco
compili); U5c parte 2 deve dare uscita 0 di `converti2` o un messaggio (no_claim: che il guscio giri).

## Sezione 7. Prestazioni

Memoria: il passo Q2g di `converti.py` tiene in memoria il testo di 271+ passi (1,16 GB in 240 s): è C8. Numeri del
margine: invariati rispetto al giro 1 (U5c parte 2 è nella 5b). Nessun altro rilievo.

## Sezione 8. Osservabilità

Gap: i log della prova UVM non scrivono la versione di Verilator (C9, rimedio R17). P2/P3: scrivere in un
`RISULTATI.md` comando, versione del simulatore, istanze ed esito (come nel giro 1). Nessun altro gap.

## Sezione 9. Rilascio

Nessuna migrazione; ordine scritto (r. 484-486); ritiro `git revert 1b6e92e`. Rischio: C12 (spesa di f2 per P3 senza
riga in §7 e §9).
- **C12 (BASSO)** = B2: `PIANO-v4.md` r. 547-550 contro r. 617-620 e 666-668.

## Sezione 10. Traiettoria

Debito nuovo: la dipendenza "convertitore che regge chip multi-file" non scritta (C8) è debito di conoscenza.
Reversibilità 5/5. Fra 12 mesi un ingegnere nuovo capisce P0-P3 e le due parti di U5c dalle tabelle; non capirebbe
perché la UART non passa senza C8.

## Sezione 11. Design e UX

SKIPPED (no UI scope).

## Rilievi CEO (con prova e voto)

| ID | Voto | Prova | Rimedio raccomandato (deciso da Claude, da rivedere) |
|---|---|---|---|
| C8 | MEDIO | `converti2.py` sui 49 file della UART: ucciso per memoria dopo 497 s (15 GB); `converti.py` r. 154-156: 1,16 GB in 240 s, 271 copie, non finito; PIANO r. 541 "NON VERIFICATO" | scrivere il risultato MISURATO e la dipendenza da una correzione del convertitore (tabella 3 e U5c parte 2); provare il convertitore sui chip candidati di U5 dentro U5c parte 1 |
| C9 | MEDIO | `prova1.sh` r. 5 ed `esegui.sh` r. 8: `source ambiente.sh` mette 5.054 davanti; esperimento con un `verilator` finto: scavalcato; i log non hanno la versione | togliere "così come sono"; ambiente da variabile; `verilator --version` nel log |
| C10 | MEDIO | FNX-IR v2 §5 r. 122-136; `PROGETTO-n5.md` r. 179; PIANO r. 455, 471-473, 537-541 senza le regole del reset nel guscio | scrivere nella riga U5c parte 2 le regole di FNX-IR v2 §5 nel guscio, con la stima |
| C11 | BASSO | PIANO r. 21 contro r. 617-620 | "aggiunte del 17/12 e del 19/12" |
| C12 | BASSO | PIANO r. 547-550 contro r. 617-620 e 666-668 | ore di f2 di P3 sull'host nei due elenchi, "non stimate" |

Corrispondenza con il rapporto eng: C8 = E10, C9 = E9, C10 = E11, C11 = B1, C12 = B2 (B3 è solo nel rapporto eng).
Correzioni del giro 1 (C1-C7): applicate e giuste (tabella in `03`, "Correzioni del giro 1, una per una"); C1 non è
completa per i motivi di C8 e C10; C4 non funziona per C9.

Totale CEO: **CRITICO 0, ALTO 0, MEDIO 3, BASSO 2.** Esito della skill per la regola del progetto: **PULITO** (0
critici e 0 alti provati); medi e bassi da correggere o scrivere con il motivo, poi rilettura di un revisore nuovo.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` = `enabled`; `codex` non installato → `CODEX_MODE: not_installed`. Native fallback: serve un
agente di tipo Plan con TaskStop e un timer; in questa istanza Agent non c'è → "Outside voice unavailable: Plan agent
type not offered; Codex not installed. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to
planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". Per CLAUDE.md il revisore esterno (un'altra
istanza di Claude con solo i file e la domanda) va lanciato dalla sessione principale; senza, il lavoro non è finito.
Registro (non salvato): `{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"61bd6b0"}`.

## TODO

HOLD SCOPE: nessun TODO (i rimedi sono riparazioni dello scope accettato). `TODOS.md` assente.

## Decision ledger

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione esatta e scope |
|---|---|---|---|---|---|
| MODE (0E) | compito del chiamante | — | HOLD SCOPE | approvato | "modo HOLD SCOPE (deciso da Claude, da rivedere)" nel compito |
| R16 / C8 (Sez. 1, fase 5 e 5b) | vedi tabella | "NON VERIFICATO", dipendenza solo da N5 | MISURATO, dipendenza dal convertitore, prova dei chip di U5 in U5c parte 1 | approvato (auto, spawned) | solo testo del piano; la correzione del convertitore non si avvia (lavoro nuovo: sì di Mirco) |
| R17 / C9 (Sez. 5, fase 5) | vedi tabella | "così come sono" | ambiente da variabile, versione nel log | approvato (auto) | riga U5c parte 1 |
| R18 / C10 (Sez. 1, 5b) | vedi tabella | guscio senza regole del reset | regole di FNX-IR v2 §5 nella riga, con stima | approvato (auto) | riga U5c parte 2 |
| R19 / C11 (Sez. 5, §1) | vedi tabella | "17/12" | "17/12 e 19/12" | approvato (auto) | frase r. 21 |
| R20 / C12 (Sez. 9, §7 e §9) | vedi tabella | ore di f2 di P3 assenti | aggiunte come "non stimate" | approvato (auto) | due elenchi |

Nessuna scelta rientra nei casi 1-5 di "Autorizzazione" (nessuna spesa, nessun lavoro nuovo avviato, nessuna modifica
fuori dal progetto). Approval readiness: PASS (MODE, R16-R20, ciascuna con l'istruzione del compito o l'auto-decisione
della sessione spawned; nessuna applicata al piano da questa istanza).

## NOT in scope

- Correggere il convertitore (passo Q2g): lavoro nuovo del padrone del convertitore, con il sì di Mirco.
- Cercare un secondo banco UVM scritto per VCS con un chip che il convertitore regge: espansione, fuori da HOLD SCOPE
  (resta come nota per Mirco: sarebbe la prova "banco solo VCS" che oggi dipende dalla UART).
- Rimettere in discussione la decisione di Mirco del 19/12.

## What already exists

`mercato/uvm/`, `guscio-slang/prova.py`, `svdpi.h`, xsim, AMI F2, `converti2.py`, FNX-IR v2, guscio di prova di N5,
`margine.*`: riusati.

## Dream state delta

Dopo le correzioni il piano arriva a "guscio portabile provato in xsim e in un simulatore a pagamento su un banco di
U5" a 0 € nella fase 5 e con un sì nella 5b; manca, rispetto all'ideale, la prova su un banco che oggi non gira in
Verilator (condizionata da C8 e C10).

## Error & Rescue Registry

Righe di capacità della Sezione 2: 8 strade, 2 lacune (C9 versione, C10 reset), ciascuna con padrone (thread della
fase 5) e verifica richiesta (versione nel log; impulso di reset che ferma il guscio).

## Failure Modes Registry

```
  CODEPATH          | FAILURE MODE                 | RESCUED? | TEST? | USER SEES?   | LOGGED?
  ------------------|------------------------------|----------|-------|--------------|--------
  U5c p.1 script    | Verilator 5.054 al posto del | N        | N     | Silent       | N   → CRITICAL GAP finché R17 non è scritto
                    | tag nuovo                    |          |       |              |
  U5c p.2 converti2 | memoria esaurita             | S        | S(oggi)| processo ucciso | S
  guscio UART       | impulso di reset perso       | N        | N     | Silent       | N   → CRITICAL GAP finché R18 non è scritto
  P0                | funzione di Verilator        | S        | S     | uscita 1     | S
  P1                | simbolo di Verilator         | S        | N     | prova fallita| S
  P2                | > 50 K istanze               | S        | N     | errore xsim  | S
```
Le due righe CRITICAL GAP sono lacune del piano come è scritto oggi, entrambe con rimedio approvato (auto) da scrivere;
nessuna è un difetto in codice esistente. Conteggio: 2 critical gaps (nel senso della skill, non nel voto del progetto:
sono C9 e C10, MEDI, perché stanno in una prova da 1-2 h e nella 5b, fuori dal cammino critico e senza spesa).

## Diagrammi prodotti

Architettura (Sezione 1), flusso di dati con ombre (Sezione 4), errori (Sezione 2), stato sognato (0C), sequenza nel
tempo (0I). Macchina a stati, rilascio e ritiro: non applicabili (documento; ritiro = `git revert`). Diagrammi vecchi
nei file toccati: `PIANO-v4.md` non ha diagrammi ASCII; nessuno da aggiornare.

## Implementation Tasks

`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito).

- [ ] **T10 (P2, umano: ~20 min / CC: ~5 min)** — PIANO-v4 U5c parte 2 e tabella 3 — risultato MISURATO del
  convertitore, dipendenza dalla sua correzione, regole del reset nel guscio — C8, C10
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura contro `FNX-IR-v2.md` §5 e contro il log della prova del convertitore
- [ ] **T11 (P2, ~15 min / ~3 min)** — PIANO-v4 U5c parte 1 — C9
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: un `verilator` finto davanti al `PATH` compare nel log
- [ ] **T12 (P3, ~10 min / ~2 min)** — PIANO-v4 §1, §7, §9 — C11, C12
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | 1b6e92e corregge C1-C7; merge 61bd6b0 fuori |
  | Step 0               | HOLD SCOPE dal compito; nessuna scelta nuova |
  | Section 1  (Arch)    | 2 issues found (C8, C10)                    |
  | Section 2  (Errors)  | 8 error paths mapped, 2 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 3 edge cases mapped, 2 unhandled (C8, C10)  |
  | Section 5  (Quality) | 2 issues found (C9, C11)                    |
  | Section 6  (Tests)   | Diagram produced (in 03), 6 gaps            |
  | Section 7  (Perf)    | 1 issue found (C8)                          |
  | Section 8  (Observ)  | 1 gap found (C9)                            |
  | Section 9  (Deploy)  | 1 risk flagged (C12)                        |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 8 rows, 2 CRITICAL GAPS                     |
  | Failure modes        | 6 total, 2 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 5 (architettura, dati, errori, 0C, 0I)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 2 unverified       |
  +====================================================================+
```
Voto del progetto: **PULITO** (C 0, A 0, M 3, B 2).

## Unresolved Decisions

Nessuna (tutte auto-decise, da rivedere). Fuori dalle decisioni resta il revisore esterno, da lanciare dalla sessione
principale.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non registrata: not persisted) | ISSUES OPEN | mode: HOLD_SCOPE, 2 critical gaps (C9, C10; MEDI per il progetto) |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (`03-plan-eng-review-giro2.md`, non registrata) | ISSUES OPEN | 6 issues, 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito); eng review
  required. Per la regola del progetto (0 critici, 0 alti provati) l'esito è PULITO, con 3 medi e 2 bassi da
  correggere.

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-ceo-review","timestamp":"2026-12-19T10:50:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"61bd6b0"}'`

NO UNRESOLVED DECISIONS
