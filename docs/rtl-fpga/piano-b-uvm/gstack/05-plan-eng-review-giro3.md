# plan-eng-review, giro 3, del "Piano B UVM anticipato" in PIANO-v4 (commit 8aa7aca, 19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): il commit `8aa7aca`, che corregge i rilievi del giro 2
(`03-plan-eng-review-giro2.md`, `04-plan-ceo-review-giro2.md`, `revisore-esterno.md` giro 2) in
`docs/rtl-fpga/PIANO-v4.md` (fase 5, fase 5b, §1, §3, §4, §7, §9), negli script `lab/rtl-fpga/mercato/uvm/` e in
`lab/rtl-fpga/piano-b-uvm/`. Diff: `git diff 1b6e92e 8aa7aca -- docs/rtl-fpga/PIANO-v4.md docs/rtl-fpga/piano-b-uvm
lab/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato/uvm` (identico a `git diff 61bd6b0 8aa7aca` sugli stessi percorsi,
controllato con `diff`: il merge `61bd6b0` non li tocca). Dopo `8aa7aca` il ramo ha il merge `3cc9a6d`, che non tocca
questi file (`git diff 8aa7aca HEAD` su di essi: vuoto). Domanda: le correzioni sono giuste e complete, il resto del
piano non le contraddice, i numeri tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, rifatto oggi in `/tmp/gp3/`, copia da `git archive 8aa7aca`):** `python3 -I margine.py` e
  `awk -F';' -f margine.awk margine.dati` danno uscite identiche fra loro e ai file salvati `risultato_margine.txt` e
  `risultato_margine_awk.txt` (tre `cmp` senza differenze, cattura QA 003: `TRE_UGUALI`). Terzo modo, a mano con `bc`:
  5b 23-42 h → 23/8 = 2,875 g e 42/8 = 5,25 g; 23 × 33,5/66 = 11,67 g e 42 × 33,5/66 = 21,32 g; P2 voce B
  4 × 0,8064/1,0855 × 1,22 = 3,6252 € e 8 h = 7,2504 €. Il piano scrive 23-42 h, 2,9-5,3 g, 11,7-21,3 g (r. 591): giusto.
  Il margine della fase 5 non cambia dal giro 2 (74-121 h, 0,25-0,67 g col rimedio): giusto, G5 e U5c parte 2 sono
  nella 5b.
- **Verificato (esperimento, 0 €): l'opzione `VERILATOR_BIN` non funziona con un Verilator vero.** `VERILATOR_BIN` è
  anche la variabile d'ambiente che lo script `verilator` (il "wrapper" in Perl) legge come nome del programma
  `verilator_bin` da lanciare: `bin/verilator` r. 219-220 di 5.054 (`my $basename = ($ENV{VERILATOR_BIN} || ...)`), uguale
  nel ramo `master` di oggi (scaricato da `raw.githubusercontent.com`, r. 219) e documentata in
  `docs/guide/environment.rst` r. 78-82 di `master` ("VERILATOR_BIN — If set, specifies an alternative name of the
  verilator binary"). Prova con un Verilator vero (la cartella di 5.054, usata come "altra cartella"):
  `VERILATOR_BIN=/home/claude/strumenti/inst/bin bash esegui.sh /tmp/gp3/W` → ogni chiamata fallisce con
  `Can't exec "/home/claude/strumenti/inst/bin": Permission denied` e `uscita 126`, `log/versione.txt` resta di 0 byte,
  e `esegui.sh` esce con 0 (cattura QA 002). Con il `verilator` finto (uno script bash che non legge `VERILATOR_BIN`)
  tutto passa (cattura QA 001: 5 chiamate al finto, versione finta): la prova scritta nel piano ("provato con un
  `verilator` finto") non poteva vedere il guasto. Rilievo E12.
- **Verificato (esperimento):** con `VERILATOR_BIN` relativo, la riga 10 di `esegui.sh` lo risolve da `$W` e la riga 11
  da `$W/ex` (dopo `cd ex`): `riga 10: vb/bin/verilator`, `riga 11: /home/claude/strumenti/inst/bin/verilator`
  (cattura QA 004). Rilievo B5.
- **Verificato (comando):** ultimo tag di Verilator oggi `v5.054` (`git ls-remote --tags`): U5c parte 1 oggi non si
  rifà, come dice la riga. Il rimedio proposto per E12 (un nome che Verilator non legge, per esempio
  `FNX_VERILATOR_DIR`) funziona con un Verilator vero: `verilator --version` e `--lint-only` di un modulo di prova,
  uscita 0.
- **Verificato (lettura del banco):** `tb.sv` r. 84-87 legge `dut.uart_core.rx_sync`, `rx_sync_q1`, `rx_sync_q2`,
  `rx_enable` (giusto, come nel piano). In `uart_core.sv`: `rx_sync_q1` e `rx_sync_q2` sono registri (r. 247-256),
  `rx_enable` è un filo (`assign rx_enable = reg2hw.ctrl.rx.q;`, r. 78), `rx_sync` è l'uscita di un'istanza
  (`.q_o(rx_sync)`, r. 242). FNX-IR dà un nome solo a ingressi, registri, memorie e uscite (`FNX-IR.md` §2 r. 37-45;
  `fnx.py` r. 85: `op(self, nome, ...)` dove `nome` è il nome dell'operazione, non del segnale). Rilievo E13.
- **Verificato (lettura):** la correzione del giro 2 E10 sul convertitore non è cambiata dopo `8aa7aca`: il merge
  `3cc9a6d` cambia `converti.py` solo per Q5 (`scritture_dentro_espressioni`), e il passo Q2g con
  `--mlir-print-ir-before-all` è ancora a r. 154-156. Non ho rilanciato la conversione della UART (il giro 2 ha superato
  l'80% della memoria; il dato del giro 2 basta).
- **NON verificato:** che `circt-verilog` tenga i nomi dei fili interni (servirebbe per E13; la conversione della UART
  non finisce, E10 del giro 2); che i banchi di U5 (da scegliere) passino il convertitore; un Verilator più nuovo di
  5.054 (non esiste ancora). Le ore restano STIMATE da chi ha scritto il piano.

## Skill e modo

- gstack `plan-eng-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` r. 1-1789. `gstack-skill-start` con
  `GSTACK_SESSION_KIND=spawned`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_KIND: spawned`,
  `QUESTION_TUNING: false`; blocco "spawned-session" seguito: nessuna AskUserQuestion, a ogni domanda la
  raccomandazione, segnata "deciso da Claude, da rivedere"; nessun consenso dato, nessuna configurazione cambiata,
  nessun controllo degli aggiornamenti, telemetria spenta e non attivata.
- Scope gate: eccezione 2 (bersaglio nominato: commit e file). Tipo: piano (B).
- Brain context: `product` e `recent-decisions` vuoti. Design doc: "No design doc found"; CEO plan: "No CEO plan
  found". Offerta di `/office-hours` saltata (sessione spawned). Aside: `NEEDS_ASIDE: Linux`; usati WebFetch/curl su
  fonti pubbliche e WebSearch, query senza nomi del progetto.
- Learnings: `CROSS_PROJECT: unset`; la domanda cambierebbe la configurazione di gstack: non fatta (il compito vieta
  altre scritture; deciso da Claude, da rivedere). `gstack-learnings-search`: nessun learning.
- Storia: `git log -- PIANO-v4.md lab/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato/uvm` → `8aa7aca`, `1b6e92e`,
  `2dbad82`, `095fea0`...; `git log --grep=revert`: niente. `gstack-decision-search --scope branch`: vuoto.
  `gstack-review-read`: `NO_REVIEWS`. `TODOS.md`: assente. Problema che torna: U5c parte 1 e il Verilator da usare
  sono al terzo giro di rilievi (giro 1 M1, giro 2 E9/M1, ora E12): segnale di una correzione fatta senza la prova vera.
- Strumenti di gstack per le prove degli script lanciati con `GSTACK_HOME=/tmp/gp3/gstate` (nessuna scrittura in
  `~/.gstack` oltre all'avvio della sessione). Prove QA in `/tmp/gp3/qa/` (catture 001-004, verdetto `fail`).
- File scritti nel repo: solo questo rapporto. Test Plan, compiti JSONL, registro delle revisioni e learnings di gstack
  **non salvati** (il compito vieta altri file): strada "Report-back outcome"; il comando del registro è in fondo.

## Scope Challenge

**A. Cosa c'è già.** Le correzioni riusano gli script del banco (`mercato/uvm/`), `margine.*`, il contratto FNX-IR v2
e la ricerca dei nomi prevista in G1-G2. Nessuna ricostruzione. **Minimo:** testo del piano, 3 righe di script, 1 riga
di dati. **Complessità:** file cambiati dal commit fuori dai rapporti di revisione: `PIANO-v4.md`,
`RISULTATI-UVM.md`, `esegui.sh`, `prova1.sh`, `margine.py`, `margine.awk`, `margine.dati`, due uscite = 9 file; classi
nuove 0. Con 8+ file la parte B scatta. **Ricerca:** G5 è un modello nuovo (riferimenti gerarchici del banco dentro il
chip); WebSearch "testbench hierarchical references DUT internal signals emulation acceleration": i metodi di
accelerazione con emulatore separano il banco dal DUT e trattano a parte i riferimenti gerarchici (DVCon, "off to the
races with your accelerated SystemVerilog testbench"; letto solo il titolo, non il testo) **[Layer 1]**: il problema è
noto, la soluzione del piano è nostra **[Layer 3]**.

**B. Domanda di struttura** (`plan-eng-review-structure`, sessione spawned: si prende la raccomandazione). Nessun taglio
di funzioni proposto. Disposizioni: "Original arrangement" (9 file: testo del piano, i due script che lanciano
Verilator, la coppia di conti in due modi voluta dalla regola del progetto) contro "Smaller arrangement" (stesso
elenco, ma la scelta del Verilator in un solo punto di `esegui.sh`, passata a `prova1.sh`): la disposizione più piccola
è il rimedio di E12/B5, quindi resta pendente lì. Registro: `feature answers: nessuna; structure: A (Original
arrangement, deciso da Claude, da rivedere); accepted scope: il commit come è; pending remedies: R16-R20`. Non
salvato altrove (vedi sopra).

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, livello 1):

| Premessa | Ricevuta | Esito |
|---|---|---|
| `VERILATOR_BIN=<cartella>` fa usare a `prova1.sh` ed `esegui.sh` un altro Verilator | `esegui.sh:10-11`, `prova1.sh:7`; wrapper `bin/verilator:219`; cattura 002 | falso con un Verilator vero (E12) |
| "provato con un `verilator` finto" | cattura 001: il finto non legge `VERILATOR_BIN` | vero ma non prova la frase (E12) |
| la versione usata finisce in `log/versione.txt` | cattura 002: 0 byte | falso con un Verilator vero (E12) |
| ultimo tag di Verilator = ancora 5.054 | `git ls-remote --tags` | vero oggi |
| il banco UART legge 4 segnali interni, `tb.sv` r. 84-87 | `tb.sv:84-87` | vero |
| G5: i valori si prendono dalla ricerca dei nomi (G1-G2) | `uart_core.sv:78`, `:242`; `FNX-IR.md:37-45` | vero solo per 2 segnali su 4 (E13) |
| U5c parte 2 4-8 h, G5 4-8 h, P2 4-8 h; 5b 23-42 h | `margine.py` = `margine.awk` = `bc` | vero |
| totale della 5b comprende tutto il lavoro della UART | `PIANO-v4.md:591` contro `:546-547` | incompleto: manca la correzione del convertitore (B6) |
| R11 del giro 2: prova del convertitore sui chip candidati di U5 in U5c parte 1 | `PIANO-v4.md:478` | non applicata, senza motivo scritto (B4) |
| §1, §7, §9 con le aggiunte del 19/12 | `PIANO-v4.md:21`, `:633-636`, `:682-685` | vero |
| P1 con la prova a due librerie | `PIANO-v4.md:480` | vero |

- `REALITY: premise-table finding 11 premesse; 3 false (E12), 1 vera solo in parte (E13), 2 incomplete (B4, B6); unverified=2 (nomi dei fili tenuti da circt-verilog; banchi di U5 nel convertitore) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: already-done pass dopo 8aa7aca solo il merge 3cc9a6d, che non tocca i file del piano; converti.py cambiato solo per Q5, il passo Q2g resta (r. 154-156); nessun git fetch, come chiesto lab/rtl-fpga/fase1/fnxir/converti.py:154`
- `REALITY: surface-check finding VERILATOR_BIN è una variabile che Verilator stesso legge (bin/verilator r. 219, environment.rst r. 78): l'opzione nuova si scontra con lo strumento (E12) lab/rtl-fpga/mercato/uvm/esegui.sh:10`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare) e ordine UVM poi cocotb (17/12) rispettati; G5, U5c parte 2 e P2 nella 5b fuori dal margine docs/rtl-fpga/PIANO-v4.md:516`
- `REALITY: numbers pass margine.py, margine.awk e bc danno gli stessi numeri (5b 23-42 h, 2,9-5,3 g, 11,7-21,3 g) lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue collegata; rimedi R10, R12-R15 del giro 2 applicati, R11 solo in parte (B4) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: pr-count pass nessuna PR: lavoro di documento sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:77`
- `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase eng` su questo file)

**C. Rilievi dello Scope Challenge:** quelli sopra, trattati nelle sezioni. **Esito: scope accepted as-is**
(MODE: FULL_REVIEW).

**Correzioni del giro 2, una per una (controllo di completezza):**

| Giro 2 | Correzione nel commit | Esito |
|---|---|---|
| A1 (esterno, ALTO) segnali interni del banco | G5 4-8 h nella 5b, tabella 3 r. 78, 5b r. 589 | giusta nel cosa; il come vale solo per i registri (E13) |
| E9 / M1 (esterno) Verilator 5.054 rimesso da `ambiente.sh` | `VERILATOR_BIN` in `prova1.sh:7`, `esegui.sh:10-11`, piano r. 478 | **sbagliata**: il nome scelto è letto da Verilator, ogni chiamata vera fallisce (E12) |
| E10 convertitore senza memoria sulla UART | r. 543-548, tabella 3 r. 77, §9 voce 10 | giusta; la parte "prova dei chip di U5" di R11 non c'è (B4) |
| E11 fermate del reset nel guscio | r. 538-543, U5c parte 2 4-8 h | giusta |
| B1 §1 | r. 21 | giusta |
| B2 / B1 (esterno) ore di f2 per P3 | r. 561-564, §7 r. 634-636, §9 r. 684-685 | giusta |
| B3 prova di P1 a due casi | r. 480 | giusta |

## Sezione 1. Architettura

- **E13** **[INFORMATIONAL] (confidence: 8/10) (MEDIO) `PIANO-v4.md:553-555` — G5 prende i valori "dalla ricerca dei
  nomi (G1-G2)", ma 2 dei 4 segnali che il banco legge sono fili, e FNX-IR non dà un nome ai fili.** Il piano: "G5: il
  guscio genera anche i sotto-moduli e i segnali che il banco nomina, con i valori presi a ogni ciclo dalla ricerca dei
  nomi (G1-G2)". In `uart_core.sv`: `assign rx_enable = reg2hw.ctrl.rx.q;` (r. 78, filo) e `.q_o(rx_sync)` (r. 242,
  uscita di un'istanza); solo `rx_sync_q1` e `rx_sync_q2` sono registri (r. 247-256). FNX-IR ha nomi solo per
  `in`, `reg`, `mem`, `out` (`FNX-IR.md` r. 37-45: `%ID = OP LARGHEZZA [%ARG ...]` senza nome); la ricerca dei nomi di
  G1-G2 trova quindi i registri ma non `rx_enable` e `rx_sync`. Per i due fili serve un pezzo in più: il convertitore
  deve dire quale valore del FNX-IR è quel filo (per esempio una riga `out` in più, una "sonda", per ogni nome che il
  banco legge: la forma `out NOME %VALORE` esiste già), cioè lavoro nel convertitore (file del thread N5) che le 4-8 h
  di G5 non nominano. Che `circt-verilog` tenga i nomi dei fili è NON VERIFICATO (la conversione della UART non
  finisce, E10 del giro 2). Niente soldi e niente cammino critico (5b; ripiego già scritto: "P3 usa solo un banco di
  U5"): per questo MEDIO e non ALTO. **Rimedio raccomandato (deciso da Claude, da rivedere):** nella riga di G5 dire
  come si leggono i fili (sonde del convertitore come `out` in più, o altro) e chi lo fa; mettere la parte del
  convertitore insieme alla sua correzione già chiesta a Mirco (§9 voce 10, "da stimare"), o stimarla.

**Due forme (design-twice):** G5 è un confine nuovo (il guscio rifà una parte della gerarchia del chip).
Forma 1 (piano): sotto-moduli finti nel guscio, valori dalla ricerca dei nomi a ogni ciclo. Forma 2: il convertitore
mette fra le uscite del FNX-IR una sonda per ogni nome che il banco legge (`out dut.uart_core.rx_enable %N`), e il
guscio le espone nei sotto-moduli finti come uscite normali. La forma 2 nasconde di più dietro meno: niente ricerca dei
nomi a ogni ciclo, fili e registri trattati uguale, nessun cambio al formato del FNX-IR; costa un elenco dei nomi letti
dal banco (da estrarre dal banco, per esempio con slang come in P0). Scelta: non la decido io (è il rimedio di E13,
pendente). **Bandierini rossi:** (8, "lista tenuta a mano") e (2, "informazione ripetuta"): la regola "metti
`VERILATOR_BIN` davanti nel PATH" sta in tre punti (`esegui.sh:10`, `esegui.sh:11`, `prova1.sh:7`) con tre cartelle di
lavoro diverse: è la causa di B5. Correzione: risolvere la cartella una volta, all'inizio di `esegui.sh`, prima del
`cd "$W"`, e passarla già assoluta. `margine.py`/`margine.dati` sono una lista doppia voluta (secondo modo della regola
del progetto): non è un rilievo.

**Diagramma (dopo le correzioni, con i buchi di questo giro):**

```
 fase 5 (margine 13,5 g)                                              5b (fuori margine)
 U0 ── U5c p.1: VERILATOR_BIN=dir ──X── il wrapper di Verilator legge VERILATOR_BIN: uscita 126 (E12)
 G0 ── P0(G0) ── G1-G2 (P1) ── G3 ── G4 (P0) ── U3..U5b ── prova finale ── P2 xsim ── K0..K2
                                                     │
 N5 (FNX-IR v2) ── correzione del convertitore (sì di Mirco) ──► U5c p.2 (UART, fermate del reset)
                                                     │                ▲
                                          G5: sotto-moduli finti ─────┘  registri: ricerca dei nomi ✓
                                                                         fili (rx_enable, rx_sync): nessun nome ──? (E13)
                                                     P3: prima un banco di U5, poi la UART se U5c p.2 riesce
```

**Un guasto realistico per strada:** U5c parte 1 — ogni chiamata fallisce con uscita 126 e `versione.txt` vuoto:
visibile nei log, ma `esegui.sh` esce con 0 (E12). G5 — elaborazione ferma su `rx_enable`/`rx_sync`, o sonde con il
valore sbagliato: visibile se si ferma, silenzioso se il valore è preso dal registro sbagliato (E13). U5c parte 2 —
convertitore senza memoria: visibile (giro 2).

Disposizioni: E13 rimedio raccomandato scelto (auto-decisione spawned, da rivedere; da applicare al piano dalla
sessione principale).

## Sezione 2. Qualità

- **E12** **[CRITICAL] (confidence: 10/10) (ALTO) `lab/rtl-fpga/mercato/uvm/esegui.sh:10`, `:11`, `prova1.sh:7`,
  `PIANO-v4.md:478`, `RISULTATI-UVM.md:51-52` — la correzione di E9/M1 non funziona: il nome `VERILATOR_BIN` è già una
  variabile di Verilator.** Righe citate:
  ```
  esegui.sh:10  ( source /home/claude/strumenti/ambiente.sh; if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi; verilator --version > "$LOG/versione.txt" )
  prova1.sh:7   if [ -n "${VERILATOR_BIN:-}" ]; then PATH=$VERILATOR_BIN:$PATH; fi   # Verilator compilato a parte (PIANO-v4, U5c parte 1)
  bin/verilator:219  my $basename = ($ENV{VERILATOR_BIN}
  ```
  Come si rompe: `VERILATOR_BIN=/x/bin bash esegui.sh ...` mette la variabile nell'ambiente; lo script `verilator` di
  qualsiasi versione (5.054 e `master` di oggi) la prende come nome di `verilator_bin`, non trova `/x/bin` sotto la sua
  cartella e lancia la cartella stessa: `Can't exec "/home/claude/strumenti/inst/bin": Permission denied`, `uscita 126`
  in `obj_core.txt`, `versione.txt` di 0 byte (cattura 002). Con il percorso del binario al posto della cartella va
  peggio (il wrapper rilancia se stesso fino al limite di 16 livelli, `bin/verilator` r. 32-43). La prova scritta nel
  piano e in `revisore-esterno.md` ("provato con un `verilator` finto") usava un finto che non legge la variabile, quindi
  non poteva vedere il guasto; il piano però la presenta come prova della correzione. **Perché ALTO e non MEDIO:** il
  passo U5c parte 1, come scritto, con un Verilator vero non dà mai il suo dato (fallisce sempre, 100% dei casi, non un
  caso limite), la correzione che doveva chiudere il rilievo del giro 2 non lo chiude, e il piano dice "provato": è
  un'affermazione di verifica sbagliata, che la regola del progetto tratta come errore serio. **Perché non CRITICO:**
  0 €, il guasto si vede nei log (uscita 126), il passo oggi non si fa (ultimo tag 5.054), fuori dal cammino critico, e
  la correzione è di poche righe. **Rimedio raccomandato (deciso da Claude, da rivedere):** usare un nome che Verilator
  non legge (per esempio `FNX_VERILATOR_DIR`; provato oggi con il Verilator vero: `--version` e `--lint-only` uscita 0),
  renderlo assoluto e controllare che contenga un `verilator` eseguibile all'inizio di `esegui.sh` (prima del `cd
  "$W"`), scrivere `verilator --version 2>&1` in `versione.txt`, e rifare la prova con un Verilator **vero** in un'altra
  cartella (per esempio una copia di `inst/`), non con un finto; correggere le frasi del piano (r. 478) e di
  `RISULTATI-UVM.md` (r. 51-52).
- **B5** **[INFORMATIONAL] (confidence: 8/10) (BASSO) `esegui.sh:11` — con una cartella relativa l'esempio di controllo
  usa un altro Verilator.** `esegui.sh:5` fa `cd "$W"`, la riga 10 risolve la cartella da `$W`, la riga 11 fa prima
  `cd ex` e la risolve da `$W/ex`: cattura 004, `riga 10: vb/bin/verilator`, `riga 11:
  /home/claude/strumenti/inst/bin/verilator`. L'uso scritto è con percorso assoluto (`/cartella/bin`), per questo BASSO.
  Si chiude con lo stesso rimedio di E12 (cartella resa assoluta una volta sola).

Gestione degli errori: `esegui.sh` esce con 0 anche quando tutte le compilazioni falliscono (cattura 002: `rc=0`);
era così anche prima del commit (preesistente, nessun `set -e` né controllo delle uscite), e i riassunti in `log/`
riportano le uscite: non lo conto come rilievo di questo giro. Disposizioni: E12 e B5 rimedi raccomandati scelti
(auto, da rivedere).

## Sezione 3. Prove

Framework: nessuna sezione `## Testing` in CLAUDE.md; nessun framework (rilevamento: `TESTFILES` solo script Python del
repo). Nessun framework nuovo proposto.

```
STRADE (piano dopo 8aa7aca)                                  PROVE CHE LE PROTEGGONO
[+] U5c parte 1 (Verilator all'ultimo tag, cartella a parte)
  ├── [★★  PROVATO] ultimo tag = 5.054 → non si rifà            git ls-remote (oggi)
  ├── [★   PROVATO] cartella con un verilator finto              cattura 001 (il finto non legge VERILATOR_BIN)
  ├── [GAP]         cartella con un Verilator vero               cattura 002: uscita 126 (E12)
  └── [GAP]         cartella relativa                            cattura 004: esempio con 5.054 (B5)
[+] G5 (segnali interni del banco)
  ├── [GAP]         registri (rx_sync_q1, rx_sync_q2)            si prova con G5 (ricerca dei nomi)
  └── [GAP]         fili (rx_enable, rx_sync)                    nessun meccanismo scritto (E13)
[+] U5c parte 2 / P0 / P1 / P2 / P3                              come nel giro 2 (P1 ora con i due casi)
[+] margine (5b con G5)
  └── [★★★ PROVATO] margine.py = margine.awk = bc                cattura 003

COPERTURA: 3/7 strade con prova ★★ o più | QUALITÀ: ★★★ 1, ★★ 1, ★ 1 | GAP: 4
```

Prove da aggiungere (proposte, non costruite):
- U5c parte 1 con un Verilator vero in un'altra cartella. Value: protects=gli script usano il Verilator della
  cartella e lo scrivono in versione.txt; fails_when=il nome della variabile è letto da Verilator o la cartella è
  relativa; why_new=la prova del 19/12 usava un finto che non legge la variabile; seam=none; no_claim=che il banco
  compili con il Verilator nuovo.
- G5 su un chip piccolo con un filo e un registro letti dal banco. Value: protects=il guscio dà lo stesso valore di
  Verilator per fili e registri interni; fails_when=un filo non ha nome nel FNX-IR; why_new=G4 prova solo le porte;
  seam=none; no_claim=che la UART converta.
- Regressione: nessun comportamento esistente cambia senza l'opzione (senza variabile gli script fanno quello di
  prima: righe `if [ -n ... ]` non scattano); nessuna prova di regressione obbligatoria.

**Test Plan (non salvato).** Branch: claude/agenti; Branch-Source: git-raw; Repo: Mircoguidetti/fenvix. Affected
Pages/Routes: nessuna. Key Interactions: `esegui.sh` con un Verilator vero in un'altra cartella; G5 su fili e registri.
Edge Cases: cartella relativa (Value: protects=stesso Verilator in ogni riga; fails_when=risolta dopo `cd ex`;
why_new=cattura 004; seam=none; no_claim=nessuno oltre protects). Critical Paths: U5c parte 1 con il tag nuovo (Value
sopra). Tests to Retire: nessuno. Pending Decisions: R16, R17.

Disposizioni: le due prove sono raccomandazioni (auto, da rivedere), legate a E12 ed E13.

## Sezione 4. Prestazioni

Numeri rifatti in tre modi: tutti giusti. Il commit sposta solo ore nella 5b (G5 4-8 h, U5c parte 2 da 2-4 a 4-8 h):
il margine della fase 5 non cambia (0,25-0,67 g col rimedio nel caso alto). Memoria: il passo Q2g del convertitore
resta il collo di bottiglia noto (giro 2).

- **B4** **[INFORMATIONAL] (confidence: 8/10) (BASSO) `PIANO-v4.md:478` — R11 del giro 2 applicato a metà.** R11
  ("approvato (auto, da rivedere)", `03-plan-eng-review-giro2.md`, Decision ledger) chiedeva anche "aggiungere a U5c
  parte 1 (all'inizio della fase 5, 0 €) la prova del convertitore sui chip candidati di U5, così il limite si vede
  prima di scegliere i banchi". La riga di U5c parte 1 non la ha, e `revisore-esterno.md` (giro 2) non dice perché.
  Che il passo Q2g valga anche per i chip di U5 è NON VERIFICATO (nota del giro 2), quindi BASSO. **Rimedio:**
  aggiungerla, o scrivere il motivo per non farla.
- **B6** **[INFORMATIONAL] (confidence: 7/10) (BASSO) `PIANO-v4.md:591` — il totale della 5b ("23-42 h con G5, U5c
  parte 2 e P2") non dice che la correzione del convertitore non è contata.** La riga di U5c parte 2 (r. 546-547) la dà
  "da stimare", ma la riga del totale non lo ricorda, e chi legge solo il totale crede che la strada della UART costi
  23-42 h. **Rimedio:** aggiungere "più la correzione del convertitore, da stimare (§9 voce 10)".

Disposizioni: B4 e B6 rimedi raccomandati scelti (auto, da rivedere).

## Riepilogo dei rilievi

| ID | Voto | Dove | In breve |
|---|---|---|---|
| E12 | ALTO | `esegui.sh:10-11`, `prova1.sh:7`, PIANO r. 478, RISULTATI-UVM r. 51-52 | `VERILATOR_BIN` è letto da Verilator: con un Verilator vero ogni chiamata esce con 126; "provato" con un finto che non poteva vederlo |
| E13 | MEDIO | PIANO r. 553-555; `uart_core.sv:78`, `:242`; `FNX-IR.md:37-45` | G5 con la ricerca dei nomi copre i 2 registri, non i 2 fili che il banco legge |
| B4 | BASSO | PIANO r. 478 | R11 del giro 2 a metà: manca la prova del convertitore sui chip di U5, senza motivo |
| B5 | BASSO | `esegui.sh:11` | cartella relativa: l'esempio di controllo usa 5.054 |
| B6 | BASSO | PIANO r. 591 | totale della 5b senza la nota sulla correzione del convertitore |

Totale: **CRITICO 0, ALTO 1, MEDIO 1, BASSO 3.** Esito della skill secondo la regola del progetto: **NON PULITO**
(1 alto provato: E12). Si corregge e la correzione ripassa da un revisore nuovo.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` non impostato (abilitato per difetto); `codex` non installato → `CODEX_MODE: not_installed`.
"Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`."
Strada della skill: Native fallback con agente di tipo Plan, TaskStop e timer in sottofondo. In questa istanza lo
strumento Agent non c'è: "Outside voice unavailable: Plan agent type not offered (Agent assente in questa istanza
lanciata da un'altra); Codex not installed. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to
planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". La regola di CLAUDE.md chiede comunque
un'altra istanza di Claude con solo i file e la domanda: **va lanciata dalla sessione principale**. Registro (non
salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"3cc9a6d"}`.
Tensione fra modelli: saltata.

## Decisioni finali

**TODOS.md:** assente nel repo; nessun TODO proposto (i rimedi sono correzioni del piano e degli script).

## Decision ledger

Sessione spawned: ogni scelta prende l'opzione raccomandata, "deciso da Claude, da rivedere". Nessuna rientra nei casi
1-5 di "Autorizzazione" di CLAUDE.md: i rimedi si **scrivono** nel piano e negli script, nessuno spende o esce dal
progetto; la parte del convertitore di E13 resta nel sì già elencato in §9 voce 10.

| ID | Rilievo | Opzioni | Scelta | Stato |
|---|---|---|---|---|
| R16 | E12 | A) nome non letto da Verilator, cartella assoluta e controllata, `--version 2>&1`, prova con un Verilator vero, frasi del piano e di RISULTATI corrette (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R17 | E13 | A) scrivere come G5 legge i fili (sonde del convertitore o altro), chi lo fa, e la stima o "da stimare" con la correzione del convertitore (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R18 | B4 | A) prova del convertitore sui chip candidati di U5 in U5c parte 1, o motivo scritto (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R19 | B5 | A) chiuso dal rimedio di R16 (cartella resa assoluta una volta) (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R20 | B6 | A) nota nel totale della 5b (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |

Approval readiness: PASS (R16-R20, ciascuna con l'auto-decisione della sessione spawned; nessuna applicata da questa
istanza: il compito vieta di modificare il piano e gli script).

## NOT in scope

- Scrivere il meccanismo delle sonde di E13 o correggere il convertitore: lavoro del padrone del convertitore (N5), con
  il sì di Mirco già elencato in §9 voce 10.
- Far uscire `esegui.sh` con un codice diverso da 0 quando le compilazioni falliscono: preesistente, i log riportano le
  uscite.
- Rimettere in discussione la decisione di Mirco del 19/12.

## What already exists

`mercato/uvm/` (script, con l'opzione da correggere), `ambiente.sh`, `margine.*`, FNX-IR v1/v2 (la forma `out NOME
%VALORE` serve alle sonde di E13), `converti.py`/`converti2.py`, `guscio-slang/prova.py` (slang potrebbe estrarre i nomi
gerarchici letti dal banco). Riusati; nessuna ricostruzione.

## Failure modes

| Strada | Guasto realistico | Prova o gestione | Silenzioso? |
|---|---|---|---|
| U5c parte 1, cartella assoluta | ogni chiamata esce con 126, `versione.txt` vuoto | uscite nei log; `esegui.sh` esce con 0 | no (log), ma la prova "provata" non lo diceva |
| U5c parte 1, cartella relativa | esempio di controllo con 5.054 | nessuna | sì (B5; con rimedio R19) |
| G5, filo senza nome | elaborazione ferma o sonda presa dal valore sbagliato | nessuna (E13) | sì nel secondo caso |
| U5c parte 2 | convertitore senza memoria | il processo muore | no |

Lacune critiche secondo la skill (nessuna prova, nessuna gestione e silenzioso): **2** (cartella relativa, B5; filo
del banco preso dal valore sbagliato, E13). Con rimedio raccomandato R19 e R17.

## Parallelizzazione

Sequential implementation, no parallelization opportunity (le correzioni sono testo e 3 righe di script dello stesso
thread; la parte del convertitore di E13 è del thread N5 e non tocca questi file).

## Implementation Tasks

`gstack-tasks prior --phase eng-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito).

- [ ] **T10 (P1, umano: ~1 h / CC: ~10 min)** — `mercato/uvm/esegui.sh`, `prova1.sh` — sostituire `VERILATOR_BIN` con
  un nome che Verilator non legge, cartella assoluta e controllata, versione con `2>&1`
  - Surfaced by: Sezione 2 — E12, B5
  - Files: `lab/rtl-fpga/mercato/uvm/esegui.sh`, `lab/rtl-fpga/mercato/uvm/prova1.sh`,
    `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md`, `docs/rtl-fpga/PIANO-v4.md`
  - Verify: con una copia di `inst/` in un'altra cartella (Verilator vero), `versione.txt` non vuoto e nessuna
    `uscita 126`; con una cartella relativa, stesso percorso alle righe 10 e 11
- [ ] **T11 (P2, ~20 min / ~5 min)** — PIANO-v4, G5 — come si leggono i fili interni, chi lo fa, stima — E13
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura; dopo G5, prova su un chip con un filo e un registro letti dal banco
- [ ] **T12 (P3, ~10 min / ~2 min)** — PIANO-v4, U5c parte 1 e totale della 5b — B4, B6
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura

## Unresolved decisions

Nessuna decisione aperta in questa revisione (tutte auto-decise, da rivedere). Resta aperto, fuori dalle decisioni: il
revisore esterno (da lanciare dalla sessione principale).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (riga `PLAN_REALITY` sopra), 2 unverified premises
- Architecture Review: 1 issue found (E13)
- Code Quality Review: 2 issues found (E12, B5)
- Test Review: diagram produced, 4 gaps identified
- Performance Review: 2 issues found (B4, B6)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 2 critical gaps flagged (B5, E13; con rimedio proposto)
- Unresolved decisions: 0 in this review
- Outside voice: codex not installed; native fallback unavailable (Agent/Plan non offerto) — da lanciare dalla sessione principale
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)
- Esito per la regola del progetto: NON PULITO (C 0, A 1, M 1, B 3)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 registrate (giro 3 in `06-plan-ceo-review-giro3.md`, non registrato) | — | — |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvata nel registro: not persisted) | ISSUES OPEN | 5 issues (A 1, M 1, B 3), 2 critical gaps (B5, E13) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata in questa istanza.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito); eng review
  required. Per la regola del progetto l'esito è NON PULITO: 1 alto provato (E12).

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-19T10:50:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":5,"mode":"FULL_REVIEW","commit":"3cc9a6d"}'`

NO UNRESOLVED DECISIONS
