# plan-eng-review, giro 5, del "Piano B UVM anticipato" in PIANO-v4 (commit 000847e, 19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): il commit `000847e`, che corregge i rilievi del giro 4
(`08-plan-eng-review-giro4.md`, `09-plan-ceo-review-giro4.md`, `10-review-giro4.md`, `revisore-esterno.md` giro 4) in
`docs/rtl-fpga/PIANO-v4.md` (fase 5, fase 5b, §1, §3, §4, §5, §7, §9) e in `lab/rtl-fpga/mercato/uvm/esegui.sh`. Diff:
`git diff f40c67a 000847e -- docs/rtl-fpga/PIANO-v4.md docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato/uvm` (6 file, di
cui 3 rapporti nuovi; fuori dai rapporti: `PIANO-v4.md` +11 −11 righe, `esegui.sh` +5 −4, `revisore-esterno.md` +13).
`000847e` è HEAD del ramo (`git log -1`). Domanda: le correzioni sono giuste e complete, e il resto del piano non le
contraddice.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €, copia del banco `cp -a /home/claude/uvmprova /tmp/gp5/W` con le cartelle `obj_*`
  tolte; script presi da `git archive 000847e` in `/tmp/gp5/repo`; Verilator 5.054 di `ambiente.sh`).** Prova A, l'uso
  scritto nel piano (r. 478) con percorsi relativi: da `/tmp/gp5`, `LOG=logA FNX_VERILATOR_DIR=vb bash .../esegui.sh
  /tmp/gp5/W`, dove `vb/verilator` scrive una riga in `chiamate.txt` e poi fa `exec` del Verilator 5.054 vero. Risultato:
  6 chiamate da `vb` (1 `--version`, l'esempio di Antmicro dopo `cd ex`, le 4 compilazioni di `prova1.sh`),
  `versione.txt` = `Verilator 5.054 2026-11-01 rev v5.054`, `obj_core` 29 errori, `obj_12a` 26, `obj_12b` 3,
  `obj_ex_run.txt` `UVM_ERROR : 0`, `UVM_FATAL : 0`, `uscita 0`; i 5 riassunti in `logA/` sono **uguali** a quelli
  salvati in `mercato/uvm/log/` dopo aver tolto i percorsi e i secondi (`cmp`). Uscita dello script 0, 141 s, memoria
  massima usata 7.685 MB su 16.087 (48%, sotto l'80%).
- **Verificato (catture QA, `/tmp/gp5/qa13/.qa-evidence/001-006`, banco vuoto `/tmp/gp5/Wv`):** 001 cartella che non
  esiste → uscita 2, "cartella FNX_VERILATOR_DIR non trovata"; 002 prefisso `/home/claude/strumenti/inst` (senza `bin`)
  → uscita 2, "in ... non c'è il programma verilator (serve la cartella bin)" (era il guasto silenzioso E15 del giro 4:
  **chiuso**); 003 `verilator` che non parte → `versione.txt` contiene il messaggio d'errore (era 0 byte: **chiuso**),
  uscita dello script 0 (preesistente, "NOT in scope" dal giro 3); 004 `W` sbagliato lanciato da una cartella con
  `obj_ex/importante.txt` → uscita 2, "cartella di lavoro ... non trovata", `obj_ex` intatta (B8 del giro 4: **chiuso**);
  005 `W` relativo (`bash esegui.sh Wv` da `/tmp/gp5`) → uscita 0 e riassunti "Cannot find file containing module:
  'Wv/uvmcore/src/uvm_pkg.sv'" (preesistente, vedi B11); 006 `FNX_VERILATOR_DIR` che punta al file `verilator` invece
  che alla cartella → uscita 2.
- **Verificato (esperimento):** una cartella con il solo script `verilator` (senza `verilator_bin` accanto) passa il
  controllo `-x` e `verilator --version` stampa `Verilator 5.054`: lo script di Verilator cerca `verilator_bin` nel PATH,
  dove c'è quello di `ambiente.sh` (`bin/verilator` r. 219-225 del 5.054 installato). Il dato giusto finisce comunque in
  `versione.txt`: nota, non rilievo (sotto, Sezione 2).
- **Verificato (programma):** la sonda come `out` è ancora respinta dal banco di HEAD: `python3 -I
  /tmp/gp4/sonda/prova_sonda.py lab/rtl-fpga/fase1/banco` → "solo porte: passa", "con sonda: ErroreVerilator porte
  diverse fra Verilator e FNX-IR (H5): solo in Verilator [], solo in FNX-IR [('OUT', 'w', 1)]" (`verilator.py` r. 51-61).
  La frase nuova del piano (r. 557-559) è giusta.
- **Verificato (programma, due modi):** `python3 -I margine.py` e `awk -F';' -f margine.awk margine.dati` uguali ai file
  salvati (`cmp`); 5b 23-42 h, 2,88-5,25 g, 11,67-21,32 g, come il totale della 5b (r. 601).
- **Verificato (comando e lettura):** ultimo tag di Verilator `v5.054` (`git ls-remote --tags`), quindi U5c parte 1 oggi
  non si rifà, come dice il piano; N1 in `controllo-piano/CONTROLLO.md` r. 188-203 ha "Scrittura dello stato ... 0-0,5 g"
  e la "regola nell'ISA" (0,5 g), come scrivono U3 (r. 475) e C6 (r. 482); N2 è nella 5b con 5,5-7,5 g (r. 732), come
  scrive il totale della 5b; §5 r. 152 ha ora la 5b fra i thread a pagamento (P2 voce B e prove su FPGA della 5b sono a
  pagamento: r. 598, 602).
- **NON verificato:** un Verilator più nuovo di 5.054 (non esiste); che `circt-verilog` tenga i nomi dei fili della UART
  (la conversione non finisce, giro 2). Le ore restano STIMATE da chi ha scritto il piano.

## Skill e modo

- gstack `plan-eng-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` r. 1-1788. `gstack-skill-start` con
  `GSTACK_SESSION_KIND=spawned` e `GSTACK_HOME=/tmp/gp5/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`,
  `SESSION_KIND: spawned`, `QUESTION_TUNING: false`, `SESSION_ID: 514-1797678328-c1346822`. Blocco "spawned-session"
  seguito: nessuna AskUserQuestion, a ogni domanda la raccomandazione "deciso da Claude, da rivedere"; nessun consenso
  dato, nessuna configurazione cambiata, nessun controllo degli aggiornamenti, telemetria spenta.
- Scope gate: eccezione 2 (bersaglio nominato: commit e file). Tipo: piano (B).
- Brain context: `product` e `recent-decisions` "brain unreachable; no cache available". Design doc: "No design doc
  found"; CEO plan: nessuno. Offerta di `/office-hours` saltata (sessione spawned). Aside: `NEEDS_ASIDE: Linux`; usato
  WebSearch (query senza nomi del progetto).
- Learnings: `CROSS_PROJECT` vuoto (non impostato); la domanda cambierebbe la configurazione di gstack: non fatta (il
  compito vieta altre scritture; deciso da Claude, da rivedere). Nessun learning.
- Storia: `git log -- PIANO-v4.md lab/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato/uvm` → `000847e`, `f40c67a`, `8aa7aca`,
  `1b6e92e`, `2dbad82`; `--grep=revert`: niente. `gstack-decision-search --scope branch`: vuoto. `gstack-review-read`:
  `NO_REVIEWS`. `TODOS.md`: assente. Problema che torna: è il quinto giro sullo stesso passo; i rilievi scendono
  (giro 4: 0/0/2/3; ora 0/0/0/3) e ogni guasto provato del giro 4 è chiuso.
- File scritti nel repo: solo questo rapporto. Test Plan, compiti JSONL, registro delle revisioni e learnings **non
  salvati** (il compito vieta altri file): strada "Report-back outcome"; il comando del registro è in fondo.

## Scope Challenge

**A. Cosa c'è già.** Le correzioni riusano gli script, `ambiente.sh`, `controlla_porte`, la regola dei contratti di §5 e
le stime di N1/N2 della sezione 11. **Minimo:** testo e 5 righe di script, fatto. **Complessità:** file cambiati fuori
dai rapporti: `PIANO-v4.md`, `esegui.sh` (più il registro `revisore-esterno.md`) = 3; classi nuove 0. Sotto le soglie
(8 file, 2 classi): la parte B salta. **Ricerca** (nessuno schema nuovo; controllo del comportamento di Verilator): WebSearch
"Verilator install bin verilator wrapper verilator_bin VERILATOR_ROOT environment" → guida di Verilator,
[environment.rst](https://veripool.org/guide/latest/environment.html) e [install](https://veripool.org/guide/latest/install.html)
**[Layer 1]**: il programma `verilator` è uno script che lancia `verilator_bin`; coerente con quanto misurato (nota della
Sezione 2). **TODOS:** assente.

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, livello 1):

| Premessa | Ricevuta | Esito |
|---|---|---|
| `FNX_VERILATOR_DIR=<cartella>/bin` fa usare quel Verilator a tutte le compilazioni | prova A: 6 chiamate da `vb` | vero |
| cartella assente → uscita 2 | cattura 001 | vero |
| cartella senza `verilator` → uscita 2 (nuovo) | cattura 002 | vero |
| la versione usata (anche un errore) finisce in `versione.txt` | prova A; cattura 003 | vero |
| `cd "$W"` controllato, niente `rm -rf` fuori da `W` | cattura 004 | vero |
| "stessi esiti 29/26/3 e `UVM_ERROR 0`" | prova A, `cmp` dei riassunti | vero |
| "esce con 2 dopo `ambiente.sh`" (r. 478) | `esegui.sh:9-11` contro `:19` | falso nell'ordine (B10) |
| sonda `out` respinta da `controlla_porte` | `prova_sonda.py` su `banco/` di HEAD | vero |
| §9 voce 10 descrive il lavoro della sonda | `PIANO-v4.md:694` contro `:556-562` | in parte (B12) |
| N1: scrittura 0-0,5 g più la regola nell'ISA | `CONTROLLO.md:197-200` | vero |
| N2 nella 5b, 5,5-7,5 g, fuori dal totale | `PIANO-v4.md:732`, `:601` | vero |
| 5b 23-42 h | `margine.py` = `margine.awk` = file salvati | vero |

- `REALITY: premise-table finding 12 premesse; 1 falsa nell'ordine (B10), 1 vera in parte (B12); unverified=2 (Verilator più nuovo di 5.054; nomi dei fili tenuti da circt-verilog) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: already-done pass 000847e è HEAD; nessun commit dopo sui file del bersaglio; nessun git fetch (vietato dal compito) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: surface-check pass FNX_VERILATOR_DIR, LOG e i messaggi di uscita 2 provati (catture 001-006); controlla_porte rifatto su HEAD lab/rtl-fpga/mercato/uvm/esegui.sh:11`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare) e ordine UVM poi cocotb rispettati; G5, U5c parte 2 e P2 restano nella 5b docs/rtl-fpga/PIANO-v4.md:504`
- `REALITY: numbers pass margine.py e margine.awk uguali ai file salvati; 29/26/3 e UVM_ERROR 0 rifatti (prova A) lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue collegata; rimedi del giro 4 R26-R30 e i 4 bassi del revisore esterno applicati (tabella sotto) docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md:56`
- `REALITY: pr-count pass nessuna PR: lavoro di documento sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:130`
- `PLAN_REALITY`: vedi la riga stampata da `gstack-plan-reality check --phase eng` su questo file, in fondo alla sezione
  "Completion summary".

**C. Rilievi dello Scope Challenge:** quelli sopra, trattati nelle sezioni. **Esito: scope accepted as-is.**

**Controllo delle correzioni del giro 4:**

| Rilievo del giro 4 | Correzione in `000847e` | Esito |
|---|---|---|
| E14 / C18 (MEDIO) sonda = "nessun cambio al contratto" | r. 556-562: segno "sonda" nel FNX-IR, versione nuova, padrone, `controlla_porte` e generatore del guscio, fuori dalle 4-8 h | giusta (rifatta la prova di `controlla_porte`); §9 voce 10 non aggiornata (B12) |
| E15 / C19 (MEDIO) cartella senza `verilator` in silenzio; `2>&1` | `esegui.sh:11` controllo `-x` con uscita 2; `:19` `2>&1`; piano `<cartella>/bin` | giusta (catture 002, 003); frase del piano rimescolata (B10) |
| B7 / C20 §3 riga di G5 | r. 78 con la sonda | giusta |
| B8 / C21 `cd "$W"` | `esegui.sh:14` | giusta (cattura 004) |
| B9 / C22 commenti a `log/` | `esegui.sh:5`, `:18` con `$LOG` | giusta |
| esterno: chiavi AWS alla 5b | r. 152 | giusta |
| esterno: P2/P3 dipendono da un banco di U5 | r. 79 | giusta (coerente con r. 568 e 598) |
| esterno: N2 non contato nel totale della 5b | r. 601 | giusta (r. 732) |
| esterno: U3 e C6 rimandano a N1 | r. 475, 482 | giusta (`CONTROLLO.md` §N1) |

## Sezione 1. Architettura

Nessun confine nuovo in questo commit (design-twice: "nessun modulo o confine nuovo; la sonda resta proposta, con la
forma 2 del giro 4 ora scritta nel piano"). Bandierini rossi: nessuno nuovo; la regola "cartella davanti nel PATH" resta in
tre punti (`esegui.sh:19`, `:21`, `prova1.sh:7`) ma con un valore controllato una volta (r. 9-12).

- **B12** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `docs/rtl-fpga/PIANO-v4.md:694` — §9 voce 10 descrive ancora la
  sonda come lavoro sui soli "file del convertitore".** Riga: "sì alla correzione del convertitore per la UART di
  OpenTitan e alla sonda per i fili letti dal banco (U5c parte 2 e G5, file del convertitore, da stimare)". Dopo la
  correzione, la riga di G5 (r. 557-561) dice che la sonda è "lavoro sul convertitore e sul contratto": segno "sonda"
  nel FNX-IR "con versione nuova e padrone", più `controlla_porte` (`fase1/banco/verilator.py`) e il generatore del
  guscio; e la stessa riga rimanda il sì a "sezione 9 voce 10". §1 (r. 26) dice che Mirco decide "solo le cose elencate
  nella sezione 9": chi legge §9 per dare il sì vede un lavoro più piccolo di quello scritto in G5. **BASSO:** testo, 0 €,
  5b fuori dal cammino critico, la riga di G5 (dove si fa il lavoro) è giusta e completa. **Rimedio raccomandato
  (deciso da Claude, da rivedere):** "(U5c parte 2 e G5: file del convertitore, segno "sonda" nel FNX-IR con versione
  nuova, `controlla_porte` e generatore del guscio; da stimare)".

**Diagramma (dopo `000847e`):**

```
 fase 5 (margine)                                                     5b (fuori margine)
 U0 ── U5c p.1: FNX_VERILATOR_DIR=dir ─┬─ dir/bin con verilator ──► versione + 29/26/3 ✓ (prova A)
                                       ├─ dir assente ──────────► uscita 2 ✓ (001)
                                       ├─ dir senza verilator ──► uscita 2 ✓ (002)
                                       ├─ verilator rotto ──────► errore in versione.txt ✓ (003)
                                       └─ W sbagliato ──────────► uscita 2, nulla cancellato ✓ (004)
 G0 ── G1-G2 ── G3 ── G4 (banco H5: porte = in/out) ── U3..U5b ── prova finale
 N5 ── correzione del convertitore + sonda (segno nel FNX-IR, controlla_porte, guscio; sì §9 v.10) ──► G5 ──► U5c p.2
                                                         ▲ §9 v.10 dice solo "file del convertitore" (B12)
```

**Un guasto realistico per strada:** U5c parte 1 lanciato con il prefisso invece di `bin` → ora si ferma con 2 e lo
dice (prima: dato vecchio in silenzio). G5: il sì chiesto con §9 voce 10 così com'è scritto copre in apparenza meno
lavoro di quello in G5 (B12, rumoroso al momento della stima). Disposizioni: B12 rimedio raccomandato (auto, da rivedere),
R31.

## Sezione 2. Qualità

- **B10** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `docs/rtl-fpga/PIANO-v4.md:478` — la frase nuova sull'uscita 2
  è stata inserita in mezzo a un'altra e ne cambia il senso.** Testo: "la cartella va davanti nel PATH; se non c'è o
  non contiene `verilator` lo script esce con 2 dopo `ambiente.sh` e la versione usata finisce in `versione.txt`".
  Prima del commit era "la cartella va davanti nel PATH dopo `ambiente.sh` e la versione usata finisce..." (come ancora
  `RISULTATI-UVM.md:52`): "dopo `ambiente.sh`" diceva **dove** va la cartella nel PATH. Ora si legge che lo script
  "esce con 2 dopo `ambiente.sh`", ma il controllo è prima: `esegui.sh:10-11` (uscita 2) vengono prima di `:19`, la prima
  riga che fa `source ambiente.sh`; e "la cartella va davanti nel PATH" ha perso il "dopo `ambiente.sh`", che è la ragione
  per cui il Verilator nuovo vince su quello di `ambiente.sh`. Prova: catture 001 e 002 escono in 24 ms senza creare
  `versione.txt`. **BASSO:** testo, l'uso (`LOG=... FNX_VERILATOR_DIR=<cartella>/bin`) è giusto e lo script fa la cosa
  giusta. **Rimedio raccomandato (deciso da Claude, da rivedere):** "la cartella va davanti nel PATH dopo `ambiente.sh` e
  la versione usata finisce in `versione.txt` dentro `LOG`; se la cartella non c'è o non contiene `verilator`, lo script
  esce con 2 prima di compilare".
- **B11** **[INFORMATIONAL] (confidence: 9/10) (BASSO, preesistente) `lab/rtl-fpga/mercato/uvm/esegui.sh:6`, `:14`,
  `:22-23`, `:28-30` — `W` relativo dà riassunti sbagliati con uscita 0.** `W=$1` non è reso assoluto, mentre `LOG` e
  `FNX_VERILATOR_DIR` sì (r. 6, 10); dopo `cd "$W"` (r. 14) le righe usano `$W/uvmcore`, `$W/uvm12`, `$W/uvmv` (e dopo
  `cd ex`, r. 22-23). Cattura 005: `bash esegui.sh Wv` da `/tmp/gp5` → uscita 0 e in `obj_core.txt` "Cannot find file
  containing module: 'Wv/uvmcore/src/uvm_pkg.sv'" al posto dei 29 errori. Era nel "NON verificato" del giro 4
  (`10-review-giro4.md`, "W relativo (preesistente, l'uso scritto è assoluto)"): ora è provato. **BASSO:** preesistente,
  l'uso scritto (r. 2, `RISULTATI-UVM.md`) è assoluto, e l'errore è rumoroso nei riassunti (non si confonde con 29/26/3).
  **Rimedio raccomandato (deciso da Claude, da rivedere):** r. 6 `W=$(cd "$1" && pwd) || { echo "cartella di lavoro $1
  non trovata"; exit 2; }`, che prende anche il posto del controllo della r. 14; rifare le catture 004 e 005.

**Nota, non rilievo (provata):** una cartella con il solo script `verilator` (per esempio i sorgenti di Verilator non
compilati) passa il controllo `-x` e fa girare il `verilator_bin` di 5.054 trovato nel PATH; `versione.txt` lo dice
("Verilator 5.054"), quindi il dato è visibile e il piano chiede di leggerlo. Non rientra in E15, che era il caso del
prefisso (ora chiuso). Lo stesso vale per `prova1.sh` lanciato da solo (nessun documento lo chiede).

Gestione degli errori: `esegui.sh` esce con 0 anche quando le compilazioni falliscono (cattura 003): preesistente,
"NOT in scope" dal giro 3. Disposizioni: B10, B11 rimedi raccomandati (auto, da rivedere), R32-R33.

## Sezione 3. Prove

Framework: nessuna sezione `## Testing` in CLAUDE.md; nessun framework nuovo proposto.

```
STRADE (dopo 000847e)                                          PROVE CHE LE PROTEGGONO
[+] U5c parte 1 (esegui.sh, prova1.sh)
  ├── [★★★ PROVATO] Verilator vero in altra cartella, relativa    prova A (6 chiamate, 29/26/3, cmp dei riassunti)
  ├── [★★  PROVATO] cartella che non esiste → uscita 2            cattura 001
  ├── [★★  PROVATO] cartella senza verilator → uscita 2           cattura 002
  ├── [★★  PROVATO] verilator che non parte → errore nel file     cattura 003
  ├── [★★  PROVATO] W sbagliato → uscita 2, nulla cancellato      cattura 004
  ├── [★★  PROVATO] percorso a un file invece che cartella → 2    cattura 006
  └── [GAP]         W relativo → riassunti sbagliati, uscita 0    cattura 005 (B11, preesistente)
[+] G5 (sonde dei fili)
  └── [★★  PROVATO] sonda come out → H5 ferma (motivo del cambio di contratto)   prova_sonda.py su HEAD
[+] margine (5b)
  └── [★★★ PROVATO] margine.py = margine.awk = file salvati

COPERTURA: 8/9 strade con prova ★★ o più | GAP: 1
```

Prove da aggiungere (proposte, non costruite):
- Cattura 005 dopo il rimedio di B11. Value: protects=con W relativo lo script usa i percorsi giusti o esce con 2;
  fails_when=W non reso assoluto; why_new=le prove usano solo W assoluto; seam=none; no_claim=che un Verilator nuovo
  compili il banco.
- Regressione: senza `FNX_VERILATOR_DIR` e senza `LOG` lo script fa quello di prima (le righe `if` non scattano; prova A
  copre anche il ramo con la variabile): nessuna prova di regressione obbligatoria in più.

**Test Plan (non salvato).** Branch: claude/agenti; Branch-Source: git-raw; Repo: Mircoguidetti/fenvix. Affected
Pages/Routes: nessuna. Key Interactions: `esegui.sh` con `FNX_VERILATOR_DIR` e `LOG`. Edge Cases: `W` relativo (Value
come sopra). Critical Paths: U5c parte 1 con il tag nuovo (prova A come modello). Tests to Retire: nessuno. Pending
Decisions: R31-R33 (auto-decise, da rivedere).

## Sezione 4. Prestazioni

`rm -rf obj_ex` fa ricompilare l'esempio di Antmicro: prova A 141 s in tutto, voluto. Memoria massima 48% della
macchina. Numeri del margine invariati e rifatti. Nessun rilievo di prestazioni.

## Riepilogo dei rilievi

| ID | Voto | Dove | In breve | Prova |
|---|---|---|---|---|
| B10 | BASSO | PIANO r. 478 | "esce con 2 dopo `ambiente.sh`": frase rimescolata, il controllo è prima; perso "davanti nel PATH dopo `ambiente.sh`" | `esegui.sh:10-11` contro `:19`; `RISULTATI-UVM.md:52`; catture 001-002 |
| B11 | BASSO (preesistente) | `esegui.sh:6`, `:14`, `:22-30` | `W` relativo → riassunti "Cannot find file", uscita 0 | cattura 005 |
| B12 | BASSO | PIANO r. 694 | §9 voce 10: sonda = "file del convertitore", G5 dice anche contratto, banco e guscio | r. 694 contro r. 557-561; §1 r. 26 |

Totale: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.** Esito della skill secondo la regola del progetto: **PULITO** (0 critici
e 0 alti provati). I bassi vanno corretti (o scritti con il motivo) e la correzione ripassa da un revisore nuovo.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` = `unset`; `codex` non installato → `CODEX_MODE: not_installed`. "Running the outside voice
automatically (standard step). Disable: `gstack-config set codex_reviews disabled`." Strada della skill: Native fallback
con agente di tipo Plan, TaskStop e timer in sottofondo. In questa istanza lo strumento Agent non c'è: "Outside voice
unavailable: Plan agent type not offered (Agent assente in questa istanza lanciata da un'altra); Codex not installed.
Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)". La regola di CLAUDE.md chiede comunque un'altra istanza di Claude con solo i file e la
domanda: **va lanciata dalla sessione principale**. Registro (non salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"000847e"}`.
Tensione fra modelli: saltata.

## Decisioni finali

**TODOS.md:** assente nel repo; nessun TODO proposto (i rimedi sono correzioni del piano e dello script).

## Decision ledger

Sessione spawned: ogni scelta prende l'opzione raccomandata, "deciso da Claude, da rivedere". Nessuna rientra nei casi
1-5 di "Autorizzazione" di CLAUDE.md: sono correzioni di testo e di una riga di script dentro il lavoro già concordato.

| ID | Rilievo | Opzioni | Scelta | Stato |
|---|---|---|---|---|
| R31 | B12 | A) §9 voce 10 con il lavoro completo della sonda (segno nel FNX-IR, `controlla_porte`, guscio) (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R32 | B10 | A) riscrivere la frase della r. 478 nell'ordine giusto (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R33 | B11 | A) `W=$(cd "$1" && pwd) \|\| exit 2` e catture 004-005 rifatte (raccomandata); B) lasciare, scrivendo che `W` va assoluto | A | approvato (auto, da rivedere) |

Approval readiness: PASS (R31-R33, ciascuna con l'auto-decisione della sessione spawned; nessuna applicata da questa
istanza: il compito vieta di modificare il piano e gli script).

## NOT in scope

- Far uscire `esegui.sh` con un codice diverso da 0 quando le compilazioni falliscono: preesistente.
- Controllare che accanto a `verilator` ci sia `verilator_bin`: `versione.txt` già mostra la versione vera (nota).
- Scrivere il segno delle sonde nel contratto: lavoro del padrone del FNX-IR, con il sì di §9 voce 10.

## What already exists

`mercato/uvm/` (script con i controlli nuovi), `ambiente.sh`, `margine.*`, `banco/verilator.py` (`controlla_porte`),
`controllo-piano/CONTROLLO.md` (N1, N2), FNX-IR §5 (regola dei contratti). Riusati; nessuna ricostruzione.

## Failure modes

| Strada | Guasto realistico | Prova o gestione | Silenzioso? |
|---|---|---|---|
| U5c parte 1, cartella del prefisso | prima: 5.054 in silenzio | uscita 2 con messaggio (002) | no |
| U5c parte 1, verilator che non parte | errori 127 | messaggio in `versione.txt` (003) | no |
| U5c parte 1, `W` sbagliato | prima: cancellazione fuori da `W` | uscita 2 (004) | no |
| U5c parte 1, `W` relativo | riassunti "Cannot find file" | nessuna gestione, uscita 0 | no: l'errore è nei riassunti (B11) |
| U5c parte 1, sorgenti non compilati | gira 5.054 | `versione.txt` = 5.054 | no (nota) |
| G5, sì chiesto con §9 voce 10 | stima più piccola del lavoro | riga di G5 completa | no (B12) |

Lacune critiche secondo la skill (nessuna prova, nessuna gestione e silenzioso): **0**.

## Parallelizzazione

Sequential implementation, no parallelization opportunity (testo del piano e una riga di script, stesso thread).

## Implementation Tasks

`gstack-tasks prior --phase eng-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito).

- [ ] **T15 (P2, umano: ~15 min / CC: ~3 min)** — PIANO-v4 r. 478 e r. 694 — frase dell'uscita 2 nell'ordine giusto;
  §9 voce 10 con il lavoro completo della sonda
  - Surfaced by: Sezione 1 e 2 — B10, B12
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura contro `esegui.sh:9-19` e r. 556-562
- [ ] **T16 (P3, ~15 min / ~3 min)** — `mercato/uvm/esegui.sh` — `W` reso assoluto
  - Surfaced by: Sezione 2 — B11
  - Files: `lab/rtl-fpga/mercato/uvm/esegui.sh`
  - Verify: catture 004 e 005 rifatte (uscita 2 / percorsi giusti); prova A invariata

## Unresolved decisions

Nessuna decisione aperta in questa revisione (tutte auto-decise, da rivedere). Resta aperto, fuori dalle decisioni: il
revisore esterno (da lanciare dalla sessione principale).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted, 2 unverified premises
- Architecture Review: 1 issue found (B12)
- Code Quality Review: 2 issues found (B10, B11)
- Test Review: diagram produced, 1 gap identified
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex not installed; native fallback unavailable (Agent/Plan non offerto) — da lanciare dalla sessione principale
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)
- Esito per la regola del progetto: PULITO (C 0, A 0, M 0, B 3)
- `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase eng`
  su questo file)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 registrate (giro 5 in `12-plan-ceo-review-giro5.md`, non registrato) | — | — |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvata nel registro: not persisted) | ISSUES OPEN | 3 issues (B 3), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata in questa istanza.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito); eng review
  required. Per la regola del progetto l'esito è PULITO: 0 critici e 0 alti provati; 3 bassi da correggere.

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-19T11:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":0,"issues_found":3,"mode":"FULL_REVIEW","commit":"000847e"}'`

NO UNRESOLVED DECISIONS
