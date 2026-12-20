# N5 — rilettura delle correzioni dopo il giro 8: gstack `review` (full review, `--all-specialists`), 19/12/2026

## Cosa ha verificato / cosa NON ha verificato

- Verificato (comandi eseguiti, risultati sotto): il controllo nuovo del convertitore (`registri_senza_iniziale`,
  `registri_spariti`, `_valori_costanti_dei_registri`, `registri_diversi_da_zero`) su 13 forme scritte da me, contro
  Verilator con `fnxir2/prova2.py`; tutte le misure citate da RISULTATI-n5.md per questo giro, rifatte e confrontate
  con i file; una prova a caso nuova (seme 4141, 300 casi).
- NON verificato: forme con `generate` confrontate con Verilator (il confronto di `prova2.py` si ferma prima, su H5,
  per i nomi `g_0.r`: vedi g2/g3 sotto); memorie grandi; altri chip oltre PicoRV32. Non ho letto i rapporti in
  `docs/rtl-fpga/n5-clock/gstack/` (come chiesto).

**Esito: NON pulito — 0 critici, 2 alti, 1 medio, 0 bassi.**

## Bersaglio

`git diff e015fe7a 32209875 -- lab/rtl-fpga/fase1/fnxir/converti.py lab/rtl-fpga/n5-clock
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/n5-clock/PROGETTO-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md`
(HEAD 32209875, ramo `claude/agenti`; commit 3abcbe62, 47ebbe5d, d926116f, 32209875). 28 file, +671/−99 righe.
`converti.py` di e015fe7a è uguale a quello di 28663af3 (`git diff --stat 28663af3 e015fe7a` vuoto).

## Skill usata e file letti

Skill gstack `review` in modalità "full review" con `--all-specialists`, eseguita a mano da `/tmp/gstack/review/`
(clone di github.com/garrytan/gstack al commit c2a5f2a, non installata). Letti per intero: `SKILL.md`,
`sections/preamble.md`, `sections/full-workflow.md`, `sections/plan-completion.md`, `sections/review-army.md`,
`sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`, `gate-integrity.md` (catalogo RH),
`references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
specialisti (`testing.md`, `testing-reliability.md`, `maintainability.md`, `security.md`, `performance.md`,
`reliability.md`, `data-migration.md`, `api-contract.md`, `state-machines.md`, `targeted.md`, `simplification.md`,
`cross-cutting.md`); di `greptile-triage.md`, `design-checklist.md` e `TODOS-format.md` la parte che dice quando si
applicano (non si applicano: niente PR con commenti di bot, niente frontend, niente TODOS.md); QA:
`qa/sections/scope.md`, `exploratory.md`, `system-functional.md` (superficie funzionale: CLI del convertitore).

Contesto del progetto letto: `CLAUDE.md`; RISULTATI-n5.md (testa, §1, §2, §4, §5, §8 ultima voce, §9); contratto
FNX-IR-v2.md §4; PROGETTO-n5.md (voce nuova); `converti.py` (funzioni nuove, `valori_iniziali_non_supportati`,
`mlir_da_verilog`, `_esegui`, `_nodi`, `_bersagli`, `_tipo`); `fuzz/fuzz_n5.py`, `analisi.py`, `confronta.py`,
`risultato.sh`; `fnxir2/prova2.py` (testa); `test_converti2.py` (casi nuovi); script e controesempi del giro 8.

## Passi fatti a mano (i programmi `bin/*` non ci sono)

| Passo della skill | Programma gstack | Fatto a mano così |
|---|---|---|
| Preambolo | `gstack-skill-start`, `gstack-skill-load` | saltati; modo degradato come dice la skill (sessione `spawned`, niente telemetria) |
| Step 0-1 base e diff | `gh pr view`, `git fetch` | niente PR: base = e015fe7a data dal compito; niente fetch (vietato il pull) |
| Step 1 contributor, review-log | `gstack-contributor-mode`, `gstack-review-log --start` | non applicabili; nessun registro scritto (modalità solo rapporto) |
| Step 1.5 piano | `gstack-issue-guard`, `gstack-paths`, `gstack-slug` | nessun piano legato al ramo (niente PR): intenzione presa dai messaggi dei commit e dalla richiesta di Mirco "0 differenze silenziose" (RISULTATI §8) |
| Step 3.4 coda versioni | `gstack-next-version` | non applicabile (niente VERSION) |
| Step 3.5 gate scan | `gstack-gate-diff` | a mano: letti tutti i pezzi di test, risultati e script nel diff (sotto) |
| Step 3.5 termini vietati, slop | `gstack-banned-terms`, `bun run slop:diff` | nessuna lista nel repo; slop non disponibile |
| Step 3.6 learnings, ricerca web | `gstack-learnings-search`, Aside | non disponibili; ricerca web non servita (domanda tutta locale, provata con gli strumenti) |
| Step 4 QA esplorativa | `gstack-qa-deadline`, `gstack-qa-evidence` | sonde eseguite a mano con comandi salvati, in `/tmp/rev41` (fuori dal repo) |
| Step 4.5 scelta specialisti | `gstack-state-matrix`, `gstack-diff-scope`, `gstack-review-precision select`, `gstack-specialist-stats` | a mano: DIFF_LINES 770, PR type `mixed`, `--all-specialists` ⇒ tutti gli specialisti più cross-cutting |
| Step 4.5 invio specialisti | strumento Agent | **non c'è uno strumento per lanciare sotto-agenti in questa sessione**: ho applicato io ogni lista di specialista, una per una (sotto). È una copertura diversa da quella della skill (stesso lettore, non contesti nuovi): la scrivo come limite |
| Step 4.8 Codex | `gstack-codex-probe`, `gstack-outside-voice` | `CODEX_MODE: not_installed` (Codex non installato); controllo dei casi limite fatto inline |
| Calibrazione | `gstack-review-precision gate` | a mano con le 4 condizioni di `blocker-gate.md` (riga e citazione, innesco, traccia, chiamanti) per ogni rilievo |
| Step 5 Fix-First | — | modalità solo rapporto: nessuna correzione; le scelte ASK sono "deciso da Claude, da rivedere" (sotto) |
| Step 5.8 registro | `gstack-review-log --finish` | non scritto; il record è questo file |

Scelte ai punti di approvazione: piano (Step 1.5) → "nessun piano, salta l'audit" (raccomandazione per esecuzioni
non interattive); learnings fra progetti → non attivati (niente stato gstack); Fix-First → tutti i rilievi ASK, nessuna
correzione (modalità solo rapporto). Deciso da Claude, da rivedere.

## Step 1.5 — Scope

`Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches).`
Intenzione dai commit: fermare ogni registro senza valore iniziale che circt-verilog sostituisce con una costante
diversa da 0, rifare la prova a caso, aggiornare documenti e contratto. Nessuna modifica fuori da questo scopo (gli
script e i risultati nuovi servono tutti alle misure citate). Requisito mancante: vedi ALTO-1 e ALTO-2 (lo stop non
copre tutti i registri sostituiti con una costante, mentre documenti e contratto lo dicono).

## Step 3.5 — Gate scan (a mano)

PR type: `mixed` (Python, shell, Markdown, risultati). Pezzi letti: `test_converti2.py` (+19, solo 4 casi
aggiunti, nessuno tolto); `risultato_test_converti2.txt` e `risultato_test_forme.txt` (righe cambiate = conteggi
nuovi, 37→39 e 288→320; rifatti da me, uguali); `misura_q5_giro3.sh` (k3 aggiunto alla lista, niente tolto);
`misura_giro8.sh` (nuovo); `risultato_fuzz.txt` (riscritto da `risultato.sh`, numeri rifatti dagli esiti salvati,
uguali); `fuzz_n5.py` (il blocco `ing` spostato prima delle dichiarazioni: cambia la sequenza casuale, scritto in
RISULTATI §9 "quella grammatica non si rifà più"). Nessun test tolto, saltato o allentato.

`Gate edits: none detected (7 listed, 7 read; patterns: test, risultati, script di misura — scansione a mano; unlisted idioms: n/a)`

## Step 4 — Passaggio principale (checklist)

- Pass 1: SQL, concorrenza, LLM, iniezione shell (i `subprocess.run` usano liste, niente `shell=True`), Enum: non
  applicabili o puliti. Gate Integrity: pulito (sopra). Approval classes: nessuna.
- Pass 2: Completeness Gaps → ALTO-1, ALTO-2 (il controllo copre una parte dei casi che dice di coprire). Le altre
  categorie (async, colonne, frontend, CI, time window, coercizione) non applicabili.
- Controlli prima di "pulito" (sentinelle, effetti laterali, ordine delle chiamate, guardie allargate): `sonda` è
  `None` solo quando `trovati` non è vuoto, e `mlir_da_verilog` si ferma prima (righe 835-838); l'ordine
  `_ferma_se_cicli` → `registri_diversi_da_zero` è giusto; il `try/except ErroreConversione` della sonda ferma
  tutti i registri (non accetta in silenzio). Nessun difetto qui.
- Shared-code: nessuna proposta (le funzioni nuove non duplicano helper esistenti; `_nodi`, `_bersagli`, `_tipo`
  sono riusati).

## Step 4.5 — Specialisti (applicati da me, uno per uno; vedi limite sopra)

`Dispatching 10 specialists: testing, maintainability, security, performance, data-migration, api-contract,
simplification, state-machines, reliability, cross-cutting.` (Design: non applicabile, niente frontend.)

| Specialista | Esito |
|---|---|
| testing | i 4 casi nuovi di `test_converti2` coprono reset asincrono, senza reset, valore iniziale, costante 0; manca ogni caso con sotto-moduli, nomi uguali, tipi impaccati, variabili scritte solo con `=`: è la causa per cui ALTO-1 e ALTO-2 non si vedono (stub: le forme n3.v, g1.v, mn.v, pa.v, ps.v, bl.v sotto, attese "senza valore iniziale tolto") |
| maintainability | NO FINDINGS (difetti); nota di stile senza peso: `import tempfile` dentro la funzione |
| security | NO FINDINGS: argomenti a lista, file temporanei in `TemporaryDirectory`, nome inserito nel testo solo dopo il controllo `righe[r][c:c+len(nome)] == nome` |
| performance | NO FINDINGS: una corsa in più di circt-verilog solo se ci sono registri spariti (PicoRV32: 1, totale 5,7 s) |
| data-migration, api-contract | non applicabili (niente schema, niente API); NO FINDINGS |
| simplification | NO FINDINGS (`Simplification: lean already — nothing to cut.`) |
| state-machines | nessuna macchina a stati di proposte/approvazioni: NO FINDINGS |
| reliability | ALTO-1 (corrispondenza dei nomi troppo larga), ALTO-2 (candidati troppo stretti) |
| cross-cutting | MEDIO-3 (affermazione sulle memorie nei documenti smentita da una prova) |

## Step 4.7 — QA esplorativa e misure rifatte

Ambiente: `source /home/claude/strumenti/ambiente.sh`, `TMPDIR=/tmp/rev41/tmp`, lavoro in `/tmp/rev41`. Al massimo
4 processi pesanti insieme.

| Prova | Comando | Esito | Uguale al file? |
|---|---|---|---|
| Fermate del convertitore v2 | `python3 -I lab/rtl-fpga/n5-clock/fnxir2/test_converti2.py` | `39 su 39 come atteso`; 10 accettati, 29 fermate | Sì (`diff` delle righe OK/NO con `risultato_test_converti2.txt`: vuoto) |
| Forme accettate | `python3 -I lab/rtl-fpga/n5-clock/fnxir2/test_forme.py` (4 min 32 s) | `totale: 320 corse da 400 tick attivi, 0 fermate` | Sì (`diff` delle righe "fermate su"/"totale": vuoto) |
| Controesempi giro 8 | `bash .../controesempi/misura_giro8.sh` | rc.v e cz.v fermati "(registro senza valore iniziale tolto ...)", rci.v 0 differenze ×4 | Sì (prima sezione di `risultato_giro8.txt`) |
| Controesempi giri 3-8 | `bash .../controesempi/misura_q5_giro3.sh` | 16 su 16 FERMATO (Q5), k3.v compreso | Sì (`diff` con le prime 16 righe di `risultato_q5_giro3.txt`: vuoto) |
| Conteggio "32 su 32" | lettura dei file | 14 in `risultato_q5_dopo_D7.txt` (7 file × 2 varianti) + 16 in `risultato_q5_giro3.txt` + rc.v + cz.v = 32 | Sì |
| PicoRV32 | `python3 -I lab/rtl-fpga/fase1/fnxir/converti.py verilog $FNX_STRUMENTI/src-picorv32/picorv32.v --top picorv32 -o /tmp/rev41/pico.fnx; sha256sum` | `72a19ad213ebf11c2f5f1dc89de0a24598c0d59440350ece59e41b719d49cbeb` | Sì (`q5/risultato_t8_test_fase1.txt`, ultima riga) |
| PicoRV32, registri spariti | spia su `registri_diversi_da_zero` (`/tmp/rev41/pico_sp.py`) | 148 candidati, 9 spariti (eoi, irq_pending, irq_state, mem_16bit_buffer, mem_la_secondword, pcpi_insn, pcpi_timeout_counter, timer, trace_data), 0 da fermare | Sì ("PicoRV32 ha 9 registri spariti, tutti così") |
| Casi Q5 casuali | `cd q5; python3 -I casi_q5.py 300 1 3` | `accettato_uguale 19, fermato_q5 281` | Sì (riga "oggi" di §5; il file `risultato_casi_q5.txt`, non cambiato dal giro 6, ha gli stessi numeri) |
| Prova a caso, tabella §9 | `xz -dc` dei 4 esiti salvati + `risultato_fuzz.txt` | 0/249/1751, 0/288/1712, 1/249/1750, 1/288/1711; 537 accettati; 63, 80, 256, 177, 61, 64, 178, 127, 84 | Sì (tutti i numeri di §9 corrispondono a `risultato_fuzz.txt`) |
| "intermedio seme 1 = oggi caso per caso" | esiti di 3abcbe62 da `git show 3abcbe62:.../esiti/seme1_oggi.jsonl.xz` contro quelli di oggi | 0 casi diversi su 2000; seme 2: diverso solo il 1732 (DIVERSO → fermato); seme 1 contro 28663af3: solo il 1196 | Sì |
| Prova a caso nuova | `python3 -I lab/rtl-fpga/n5-clock/fuzz/fuzz_n5.py 300 4141 4 /tmp/rev41/fz` | `300 casi su 300 (seme 4141): accettato_uguale 41, fermato 259`; 0 DIVERSI, 0 errori; 2 fermati dal controllo nuovo; fra gli accettati 15 con registri senza valore iniziale e 14 con `r <= r` | — (seme nuovo) |

La prova a caso fa quello che dice `fuzz_n5.py` e RISULTATI §9 (costrutti, due clock, 6 calendari, reset alto e
basso, confronto stretto nei modi v2 e v0, seme del banco 1). Il suo limite è quello scritto ("grammatica fissa,
niente memorie"); in più, per costruzione, non genera mai: sotto-moduli, nomi uguali in posti diversi, tipi
impaccati, variabili di stato scritte solo con `=` senza valore iniziale (le `l*_*` hanno sempre un valore
iniziale). Per questo non può vedere ALTO-1 e ALTO-2.

### Forme mie (in `/tmp/rev41/forme`; testo nei rilievi)

Comandi: conversione `python3 -I /tmp/rev41/conv.py F.v` (chiama `converti.mlir_da_verilog([F], "q")`);
confronto `python3 -I lab/rtl-fpga/n5-clock/fnxir2/prova2.py F.v --top q --clock clk=2 --tick 100 --semi 1,2`.

| Forma | Convertitore di oggi | Contro Verilator | Convertitore e015fe7a |
|---|---|---|---|
| n3.v (registro `cnt` sparito, `u.cnt` in un sotto-modulo) | ACCETTATO | DIFFERENZA al tick 0, semi 1 e 2, modi v2 e v0: o0 interprete 0x4, Verilator 0x0 | ACCETTATO |
| n3b.v (uguale, solo il registro del sotto-modulo rinominato `acc`) | FERMATO "registro senza valore iniziale tolto: cnt" | — | ACCETTATO |
| g1.v (due istanze con parametri diversi: `u1/r` resta, `u2/r` vale 4) | ACCETTATO | DIFFERENZA al tick 0: o1 0x4 contro 0x0 (×4) | ACCETTATO |
| n1.v (`r` sparito, un altro registro `r_1`) | ACCETTATO | DIFFERENZA al tick 0: o0 0x4 contro 0x0 (×4) | — |
| mn.v (registro `q` nel modulo `q`) | ACCETTATO | DIFFERENZA al tick 0: o0 0x4 contro 0x0 (×4) | — |
| pa.v (`logic [1:0][3:0] r`, `if (e) r <= 8'h45`) | ACCETTATO | DIFFERENZA al tick 0: o0 0x45 contro 0x0 (×4) | ACCETTATO |
| ps.v (struttura impaccata, stessa logica) | ACCETTATO | DIFFERENZA al tick 0: o0 0x45 contro 0x0 (×4) | — |
| bl.v (variabile `t` scritta solo con `=`, senza valore iniziale) | ACCETTATO | seme 1: DIFFERENZA al tick 0, registro r 0x4 contro 0x0 (v2 e v0); seme 2: 0 differenze | ACCETTATO |
| ua.v (`reg [3:0] m [0:1]` scritto solo con costanti) | ACCETTATO | DIFFERENZA al tick 0: o0 0x5 contro 0x0 (×4) | — |
| ib.v (valore iniziale in un blocco `initial`) | ACCETTATO | 0 differenze (×4) | — |
| na.v (porta non ANSI, reset a 0 e tiene se stessa) | ACCETTATO | 0 differenze (×4, `--reset rst`) | — |
| cm.v / cm0.v (porta registrata, `;` nel commento dopo il nome) | FERMATO / FERMATO | — | — |
| du.v, du2.v (registri uguali senza valore iniziale) | ACCETTATO (niente fermate sbagliate) | — | — |
| g2.v, g3.v (`generate`) | ACCETTATO | non confrontabile: `prova2.py` si ferma su H5 ("mancano in Verilator ['g_0.r']") | — |

Fermate sbagliate di forme giuste: non ne ho trovate (ib.v, na.v, du.v, du2.v, rci.v, PicoRV32 passano; cm.v si
ferma giustamente perché `circt-verilog -E` toglie i commenti).

## Step 4.8 — Casi limite (inline; Codex non installato)

`CODEX_MODE: not_installed` — "Codex not installed; outside coverage unavailable." Il controllo dei casi limite
(defensive-security e chaos engineer) l'ho fatto inline: punti di ingresso del controllo nuovo (nomi, tipi, forme di
scrittura, posizione della dichiarazione, commenti, porte ANSI e non ANSI, sotto-moduli, parametri, `generate`,
fallimento della sonda). Risultati: ALTO-1, ALTO-2, MEDIO-3; il ramo d'errore della sonda chiude (ferma).

```
EDGE-CASE AUDIT SYNTHESIS (always-on):
  High confidence: ALTO-1, ALTO-2 (trovati dalle sonde e dalla lettura del codice)
  Unique to the parent checklist/specialists: MEDIO-3
  Review sources: parent checklist/specialists ✓  Claude edge-case audit ✓ (inline)  Codex ✗ (not_installed)
```

## Rilievi

### ALTO-1 — `registri_spariti` cerca il nome del registro in tutto il design: un nome uguale altrove nasconde il registro sparito (accettato e diverso da Verilator)

[gstack: CRITICAL, confidenza 9/10] `lab/rtl-fpga/fase1/fnxir/converti.py:887-891`:

```python
    nomi = set(re.findall(r'(?:name|namehint) = "([^"]*)"', testo_mlir))
    ...
        m = re.compile(r"(?:^|.*[./])" + re.escape(nome) + r"(?:_\d+)*$")
        if not any(m.match(x) for x in nomi):
```

Il candidato è solo `(origName, loc)`, senza il modulo o l'istanza: basta un qualsiasi nome del testo MLIR finale
che finisca con lo stesso nome (un registro di un sotto-modulo `u/cnt`, un'altra istanza dello stesso modulo con un
altro parametro, un nome `r_1`, perfino `sym_name = "q"` del modulo) e il registro sparito risulta "presente";
`registri_diversi_da_zero` (riga 950) restituisce `[]` senza sonda e `mlir_da_verilog` (riga 849) accetta.

Prova (convertitore di oggi, `prova2.py --clock clk=2 --tick 100 --semi 1,2`):

```verilog
// n3.v
module sub(input clk, input [3:0] d, output [3:0] o);
  reg [3:0] cnt = 4'd0;
  always @(posedge clk) cnt <= cnt + d;
  assign o = cnt;
endmodule
module q(input clk, input [3:0] d, input e, output [3:0] o0, output [3:0] o1);
  reg [3:0] cnt;
  always @(posedge clk) if (e) cnt <= 4'd4;
  sub u(clk, d, o1);
  assign o0 = cnt;
endmodule
```

- conversione: ACCETTATO, nomi MLIR `['q', 'u/cnt']` (il `cnt` di `q` è sparito);
- `seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0`
  (uguale nei modi v0 e al seme 2);
- controprova n3b.v (solo `cnt` del sotto-modulo rinominato `acc`): FERMATO con "registro senza valore iniziale
  tolto da circt-verilog: cnt (e,8:13,8:16)". Quindi è solo la corrispondenza dei nomi a decidere.
- Lo stesso con g1.v (`sub #(1) u1` e `sub #(0) u2`, `if (c) r <= K ? d : 4'd4;`: nomi `['q', 'u1/r']`, o1 0x4
  contro 0x0), n1.v (`reg [3:0] r;` sparito e `reg [3:0] r_1 = 0` che resta: nomi `['q', 'r_1']`), mn.v (registro
  `q` nel modulo `q`: il nome `q` viene da `sym_name = "q"`).

Perché ALTO: il convertitore accetta e il modello è diverso da Verilator copia 0, in silenzio, per forme comuni
(sotto-moduli con nomi di registri uguali a quelli del padre, come `cnt`, `state`, `valid`; istanze con parametri);
contraddice contratto §4 ("si ferma ... un registro senza valore iniziale ... che circt-verilog sostituisce con una
costante diversa da 0"), PROGETTO-n5.md:374 ("si ferma ogni registro ...") e RISULTATI-n5.md:25. Non CRITICO: la
differenza c'è solo prima della prima scrittura, dove lo standard dà X. C'era anche prima (e015fe7a accetta n3.v e
g1.v), ma è proprio il caso che la correzione dice di chiudere. Correzione proposta (non fatta): legare il candidato
al percorso di istanza (o contare per modulo: il nome cercato solo fra i nomi con lo stesso prefisso di istanza, una
volta per ogni istanza del modulo che dichiara il registro) e non contare `sym_name`.

### ALTO-2 — I candidati di `registri_senza_iniziale` escludono tipi impaccati e variabili di stato scritte solo con `=` (accettati e diversi da Verilator)

[gstack: CRITICAL, confidenza 9/10] `lab/rtl-fpga/fase1/fnxir/converti.py:872` e `:878-879`:

```python
            if x.get("type") != "ASSIGNDLY":
...
                if var and not var.get("hasUserInit") and _tipo(per_indirizzo, var).get("type") in ("BASICDTYPE",
                                                                                                    "ENUMDTYPE"):
```

circt-verilog toglie allo stesso modo un registro di tipo impaccato (`logic [1:0][3:0]`, `struct packed`) o una
variabile del modulo che tiene il valore fra due fronti ed è scritta solo con `=`; questi non diventano mai
candidati, quindi nessun controllo.

Prova (convertitore di oggi; un registro in più `k` tiene usato il clock):

```verilog
// pa.v
module q(input clk, input e, output [3:0] o9, output [7:0] o0);
  logic [1:0][3:0] r;
  always @(posedge clk) if (e) r <= 8'h45;
  assign o0 = r;
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
// bl.v
module q(input clk, input c, output [3:0] o0);
  reg [3:0] t;
  reg [3:0] r = 4'd0;
  always @(posedge clk) begin if (c) t = 4'd4; r <= t; end
  assign o0 = r;
endmodule
```

- pa.v: ACCETTATO (nomi `['k', 'q']`); `DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete
  0x45, verilator 0x0` (semi 1 e 2, modi v2 e v0). ps.v (`typedef struct packed {logic [3:0] a; logic [3:0] b;}
  s_t; s_t r;` con la stessa logica): uguale, 0x45 contro 0x0.
- bl.v: ACCETTATO (nomi `['q', 'r']`, `t` sparito); seme 1: `DIFFERENZA: tick attivo 0 (tick base 0): registro r
  diverso: interprete 0x4, verilator 0x0` (v2 e v0); seme 2: 0 differenze (lì `c` vale 1 al primo fronte).

Perché ALTO: risultato sbagliato in silenzio; il contratto §4 limita il controllo a "variabile semplice, non array"
e a "scritto con `<=`", ma non dichiara come limite né le strutture impaccate né le variabili di stato scritte con
`=`; per i tipi impaccati l'utente non ha nemmeno la via d'uscita del messaggio ("dare un valore iniziale nella
dichiarazione"), perché Q2d ferma il valore iniziale su un tipo che non è `BASICDTYPE`/`ENUMDTYPE`. C'era anche prima
(e015fe7a accetta pa.v e bl.v). La prova a caso non genera queste forme (le variabili locali `l*_*` hanno sempre un
valore iniziale). Correzione proposta (non fatta): prendere come candidati tutte le variabili del modulo scritte in
un blocco con fronte (anche con `=`, `++`, `+=`) e tutti i tipi impaccati; oppure, più semplice e più largo,
confrontare i registri di Verilator (`--json-only`) con quelli rimasti in MLIR per ogni variabile con stato.

### MEDIO-3 — RISULTATI-n5.md:32-34 dice che una memoria scritta solo con una costante resta in circt-verilog: una prova lo smentisce

[gstack: INFORMATIONAL, confidenza 9/10] `docs/rtl-fpga/n5-clock/RISULTATI-n5.md:32-34`: "Array (memorie) senza
valore iniziale: il controllo ... guarda solo le variabili semplici. Una memoria scritta solo con una costante resta
in circt-verilog (`seq.firmem`, provato a mano su un caso), ma non c'è una prova a caso con memorie."

Prova:

```verilog
// ua.v
module q(input clk, input e, output [3:0] o9, output [3:0] o0, output [3:0] o1);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) begin m[0] <= 4'd5; m[1] <= 4'd6; end
  assign o0 = m[0]; assign o1 = m[1];
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
```

ACCETTATO (nomi `['k', 'q']`: `m` sparito); `DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete
0x5, verilator 0x0` (semi 1 e 2, modi v2 e v0). Il limite è scritto ("NON verificato", "non controllati" nel
contratto), per questo MEDIO e non ALTO; ma la frase rassicurante è sbagliata in generale (almeno per le memorie
piccole) e va corretta: "una memoria senza valore iniziale scritta solo con costanti può essere tolta da
circt-verilog (2 parole, MISURATO: differenza al tick 0)".

## Riepilogo nel formato della skill

```
Pre-Landing Review: 3 issues (2 critical, 1 informational)

NEEDS INPUT (deciso da Claude, da rivedere: modalità solo rapporto, nessuna correzione):
- [CRITICAL] (9/10) lab/rtl-fpga/fase1/fnxir/converti.py:887 — nome del registro cercato in tutto il design:
  sparito ma accettato se un nome uguale c'è altrove (n3.v, g1.v, n1.v, mn.v: differenza al tick 0)
  Recommended fix: legare il candidato al percorso di istanza; non contare sym_name
- [CRITICAL] (9/10) lab/rtl-fpga/fase1/fnxir/converti.py:878 (anche :872) — candidati solo BASICDTYPE/ENUMDTYPE e
  solo `<=`: tipi impaccati e variabili di stato scritte con `=` mai controllati (pa.v, ps.v, bl.v)
  Recommended fix: allargare i candidati a ogni variabile con stato scritta in un blocco con fronte, di ogni tipo impaccato
- [INFORMATIONAL] (9/10) docs/rtl-fpga/n5-clock/RISULTATI-n5.md:33 — "una memoria scritta solo con una costante
  resta in circt-verilog": smentito da ua.v
  Recommended fix: correggere la frase con la misura

SPECIALIST REVIEW: 3 findings (2 critical, 1 informational) from 10 specialists (applicati inline)
PR Quality Score: 5.5/10
Gate edits: none detected (7 listed, 7 read; patterns: test, risultati, script — a mano; unlisted idioms: n/a)
```

Stato del giro: COMPLETED con il limite scritto sopra (specialisti applicati dallo stesso lettore, non da
sotto-agenti; Codex non installato). Le misure e i conteggi dei documenti corrispondono tutti ai file e ai programmi
salvati; il controllo nuovo fa quello che i documenti descrivono come meccanismo, ma non quello che promettono come
copertura ("si ferma ogni registro senza valore iniziale che circt-verilog sostituisce con una costante diversa da
0"): ALTO-1 e ALTO-2.

**Esito: NON pulito. Rilievi: CRITICO 0, ALTO 2, MEDIO 1, BASSO 0.**
