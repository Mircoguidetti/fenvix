# Revisione gstack `review`, giro 3 (full review, `--all-specialists`) della prova N5 passo 1 (18/12/2026)

- **Skill:** gstack `review`, file in `/tmp/gstack/review/` (gstack commit `c2a5f2a`, non installato in `~/.claude`),
  eseguita a mano. Modo "full review" con `--all-specialists`. Letti per intero: `SKILL.md`, `sections/` (preamble,
  plan-completion, full-workflow, review-army, edge-case-audit, shared-code-reuse), `checklist.md`, `references/`
  (blocker-gate, secondary-flows, specialist-dispatch), tutti gli `specialists/`, e di `/tmp/gstack/qa/sections/`
  `exploratory.md`, `scope.md`, `system-functional.md`.
- **Bersaglio:** ramo `claude/agenti`, `git diff 62d11c8 HEAD` (un commit, `3f567d0`): 10 file, 421 righe aggiunte,
  4 tolte (425 righe, 11 pezzi). In più lo stato finale di `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e di
  `lab/rtl-fpga/n5-clock/prova-divisore/controesempi/`. Rapporti del giro 2 letti: `gstack/03-*.md`, `gstack/04-*.md`
  (e 01, 02 per contesto). Nessun altro file nuovo di `gstack/` letto.
- **Regola rispettata:** nessun file del repo modificato tranne questo rapporto; tutto compilato in `/tmp/g3*`,
  programmi miei in `/tmp/g3s/`. Nessun commit.

## Cosa ho verificato

1. **Numeri nuovi rifatti con Verilator 5.054** (`source /home/claude/strumenti/ambiente.sh`):
   - `q.v`: il convertitore lo accetta (exit 0, `next %2 %1`, `next %3 %2`); `prova_q.py` dà **5.061 / 5.092 / 5.006**
     differenze (semi 7, 11, 23). Uguale a `risultato_q.txt`.
   - `rsC.v`: `prova_rs0.py` dà **4.973 / 5.578 / 4.913** (492 / 471 / 545 cambi di arst). Uguale a
     `risultato_rsC.txt`. La stessa cosa con `r2 <= r1` (`/tmp/g3s/rsN.v`): **0 / 0 / 0**, come dice il documento.
2. **Le differenze sono vere, non un errore del banco** (secondo modo, programmi miei):
   - `q.v` (`/tmp/g3s/chk_q.py`): `r_o` (cioè `r2`) è uguale in tutti i cicli; cambia solo `y_o`. Un modello in cui
     `y` legge il valore **nuovo** di `r2` dà 0 differenze su tutti e tre i semi.
   - `rsC.v` (`/tmp/g3s/rs_nuovo.py`): un modello in cui il blocco di `x` vede `r2` già aggiornato dà 0 differenze.
     "Verilator fa leggere il valore nuovo di `r2`" (r. 99) è giusto.
3. **"Il MLIR è uguale a quello con `<=`" (r. 100-101):** `circt-verilog --ir-hw | circt-opt` con i passi di
   `PASSI_CIRCT_OPT` (`converti.py` r. 30) su `rsC.v` e `rsN.v`: `diff` vuoto
   (`%x = seq.firreg %0 clock %clk reset async %r2, %c5_i8 preset 0 : i8`).
4. **"Q5 guarda solo i corpi dei blocchi, non i fili" (r. 101-102):** `converti.py` r. 314-325: legge solo
   `stmtsp` dei blocchi con fronte; non guarda `ASSIGNW`, blocchi senza fronte, né `sentreep`. Giusto.
5. **Convertitore su `rsC.v`:** si ferma con `reset asincrono non preso direttamente da un ingresso di 1 bit ...
   (S8c-bis)`, exit 2. Giusto.
6. **Citazioni:** contratto FNX-IR §5 (`docs/rtl-fpga/contratti/FNX-IR.md` r. 126: "mai un risultato sbagliato in
   silenzio"): giusta. `CONTROLLO.md` r. 273 "contratto del padrone FNX-IR (fase 1 chiusa: passa a questo lavoro)":
   giusta. Le frasi di `CONTROLLO.md` su N5 ci sono, ma alle r. 283-284 (rilievo 3).
7. **Rilievi del giro 2 contro il documento finale** (tabella sotto).
8. **Controesempi alla regola nuova e alla soluzione proposta per Q5** (rilievo 1).
9. **"Un controllo in più ferma solo design nuovi" (r. 119-121, scritto "da verificare"):** ho contato su PicoRV32
   (albero di Verilator, `/tmp/g3s/scan.py`) le variabili scritte con `=` in un blocco con fronte e lette fuori dal
   loro blocco: **0**. Lo stesso programma le trova in `q.v` (r2), `q2.v` (r2), `rsD.v` (r1). Quindi anche un
   controllo più largo di quello proposto non fermerebbe PicoRV32. Rocket non l'ho controllato.

## Cosa NON ho verificato

- Rocket (punto 9) e i test della fase 1 con un Q5 allargato (il controllo non esiste ancora).
- Il testo IEEE 1800 (a pagamento) e un simulatore conforme allo standard (Icarus non installato).
- Gli orari della sezione "Durata"; la parte del documento fuori dal diff è solo letta.
- Varianti con porte di sottomoduli, funzioni o `always_comb`: ho provato solo `always @*` (basta per il rilievo 1).

## Rilievi del giro 2: sono corretti davvero?

| Rilievo del giro 2 | Dove nel documento finale | Esito |
|---|---|---|
| gstack 03, BASSO: "Tutti corretti" con `CONTROLLO.md` vecchio | r. 136-141: "Corretti qui sopra, tranne `CONTROLLO.md`" | **Corretto**, ma il numero di riga citato è sbagliato (rilievo 3) |
| gstack 03, nota: le regole reggono solo finché c'è Q5 | r. 97-102 e sezione "Buco" | **In parte**: ora il documento dice che Q5 non vede i fili, ma la regola del reset dipende ancora da un Q5 completo, e la soluzione proposta non lo è (rilievo 1) |
| esterno 04, ALTO: regola del reset accetta `rsC.v` | r. 97-108: controesempio, numeri, "scritto solo con `<=`" | **Corretto per `rsC.v`** (numeri rifatti, MLIR uguale). Ma la regola resta aggirabile (rilievo 1) |
| esterno 04, osservazione: buco di Q5 nella v0 (`q.v`) | r. 110-122 | **Scritto**, numeri rifatti. Soluzione incompleta (rilievo 1); frase finale contraddittoria (rilievo 2) |

## Passi della skill fatti

Gli script `gstack-*` la skill li chiama da `~/.claude/skills/gstack/bin/`, che non esiste (`ls`: "No such file or
directory"): **script assente** in tutti i casi; ogni passo fatto a mano. Strumento Agent non disponibile:
specialisti fatti da me in fila.

| Passo | Cosa dice la skill | Cosa ho fatto |
|---|---|---|
| Preambolo | `gstack-skill-load`, `gstack-skill-start` | script assente; modo degradato (interattiva, niente telemetria né onboarding) |
| Step 0 base | `gh pr view` / `origin/HEAD` | base data dal chiamante: `62d11c8` |
| Step 1 ramo | fetch, `DIFF_BASE`, `gstack-contributor-mode`, `gstack-review-log --start`, `gstack-review-precision select`, `gstack-gate-diff` | script assenti; diff non vuoto (10 file); nessun file non tracciato |
| Step 1.5 scope e piano | `gstack-issue-guard`, `gstack-paths`, `gstack-slug` | script assenti. Nessun piano legato, nessun `docs/designs/`, nessun `TODOS.md`: "Plan completion audit: not run". Intento dal commit `3f567d0`: rapporti del giro 2 e correzioni |
| Step 2 checklist | `checklist.md`, `references/` | letti. **PR type: mixed** (Markdown + `.py`, `.cpp`, `.v`, `.txt`) |
| Step 2.5 bot | `greptile-triage.md` | nessuna PR: saltato |
| Step 3 diff | `git diff`, 3.4 `gstack-next-version`, 3.5 `gstack-gate-diff`, `gstack-banned-terms`, `slop:diff`, 3.6 learnings, Aside | script assenti. Diff letto tutto. Gate a mano: nessun test, CI o soglia nel diff. Niente VERSION. Nessuna ricerca web servita |
| Step 4 passo critico | checklist passo 1 e 2; QA `exploratory`, `scope`, `system-functional` | Passo 1: SQL, corse fra processi, LLM, enum: non applicabili; shell injection: `subprocess.run` con lista, senza `shell=True` (`prova_q.py` r. 18): a posto; gate integrity: niente allentato. Passo 2: completezza (rilievo 1), convenzioni (`python3 -I`, `lab/`): a posto. Superficie: funzionale (programmi da riga di comando) |
| Step 4.5 specialisti | `gstack-state-matrix`, `gstack-diff-scope`, `gstack-specialist-stats`, Agent | script assenti; in fila (sotto) |
| Step 4.7 QA | `gstack-qa-evidence`, `gstack-qa-deadline` | script assenti; prove a mano, punti 1-5 e rilievo 1 |
| Step 4.8 casi limite | `gstack-codex-probe`, `gstack-outside-voice` | `command -v codex` vuoto: `CODEX_MODE: not_installed`, voce esterna non disponibile (copertura mancante, non un via libera). Audit Claude inline (sotto) |
| Calibrazione | `gstack-review-precision gate` se CRITICAL ≥ 1 | script assente; verifica a mano dei rilievi (riga, testo, prova) |
| Step 5 Fix-First, 5.0 | correzioni, `gstack-review-read` | sola lettura: nessuna correzione; registro assente |
| Step 5.8 registro | `gstack-review-log --finish` | script assente: il registro è questo file |

Scope Check: CLEAN. Diff read: full (10 file, 11 pezzi). Comportamenti cambiati non dichiarati: nessuno (nessun file
del motore o del convertitore nel diff).

## Specialisti (`--all-specialists`)

DIFF_LINES = 425 (> 200), quindi anche cross-cutting.

| Specialista | Esito |
|---|---|
| testing | NO FINDINGS. Semi fissi; le prove sanno fallire (5.061 su `q.v`, 4.973 su `rsC.v`) e il controllo con `<=` dà 0 |
| maintainability | rilievo 2 (frase spostata fuori posto) e rilievo 3 (righe citate). Nota senza voto: la docstring di `prova_rs0.py` dice ancora `prova_rs.py` nell'uso |
| security | NO FINDINGS (nessun ingresso esterno, nessun segreto, `subprocess` senza shell) |
| performance | NO FINDINGS (10.000 cicli, meno di un secondo) |
| data-migration | NO FINDINGS (niente dati salvati) |
| api-contract | NO FINDINGS (convertitore non toccato) |
| simplification | NO FINDINGS (programmi di 9-32 righe) |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| design | non applicabile (niente interfaccia grafica) |
| cross-cutting | rilievo 1: la regola e la soluzione di Q5 insieme lasciano passare un risultato sbagliato in silenzio |

## Audit dei casi limite (inline; Codex non installato)

- `prova_q.py` r. 25: legge `out[k]`; se Verilator desse meno righe il programma si fermerebbe con un errore, non
  darebbe un numero sbagliato. A posto.
- Partenza dei registri: in `q.v`, `rsC.v` e `rsD.v` tutti a 0; le differenze non vengono dal ciclo 0.
- Strade combinatorie diverse da un filo per leggere una variabile scritta con `=`: provato `always @*` (rilievo 1).

## Rilievi

### 1. ALTO (confidenza 8/10) — La regola del reset e la soluzione proposta per Q5 lasciano passare un risultato sbagliato in silenzio: basta un `always @*` al posto del filo

Testo: r. 104-107 (la regola controlla solo che **il registro del reset** sia scritto con `<=`) e r. 117-118
("Soluzione proposta: allargare Q5 ai fili (`assign`/`wire`, anche a catena) e alle liste di sensibilità").

Prova 1, buco della v0 non coperto dalla soluzione proposta. `/tmp/g3s/q2.v` è `q.v` con `reg rr; always @* rr = r2;`
al posto di `wire rr = r2;`. Non è un filo, non è un `assign`, non è una lista di sensibilità. Il convertitore di oggi
lo accetta (exit 0, `next %3 %2`), e contro Verilator dà **5.061 / 5.092 / 5.006** differenze (semi 7, 11, 23;
`chk_q.py`: `r_o` sempre uguale, il modello "y legge r2 nuovo" dà 0).

Prova 2, controesempio alla regola. `/tmp/g3s/rsD.v`:

```verilog
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       r1 = 1'b0, r2 = 1'b0;
  reg       w;
  reg [7:0] x  = 8'd0;
  reg [7:0] y  = 8'd0;
  always @(posedge clk) r1 = arst;
  always @* w = r1;
  always @(posedge clk) r2 <= w;
  always @(posedge clk or posedge r2)
    if (r2) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = r2;
endmodule
```

Il registro del reset `r2` rispetta tutte le condizioni della regola: clock `clk` da fuori, nessun reset asincrono,
parte a 0, scritto solo con `<=`. Il `=` sta a monte, su `r1`, e arriva a `r2` passando da `always @*`, che la
soluzione proposta per Q5 non nomina.

```
verilator --cc --exe --build -Wno-fatal -O2 --prefix Vrs --Mdir /tmp/g3d /tmp/g3s/rsD.v \
  lab/rtl-fpga/n5-clock/prova-divisore/banco_rs.cpp -o banco
python3 -I lab/rtl-fpga/n5-clock/prova-divisore/controesempi/prova_rs0.py /tmp/g3d/banco 10000 {7,11,23}
```

Risultato: **5.199 / 5.795 / 5.162** differenze. Prima differenza (seme 7, ciclo 5): Verilator `(r2 x y) = (1, 5, 31)`,
modello `(0, 253, 31)`: in Verilator `r2` sale un ciclo prima, perché legge il valore nuovo di `r1` (il
sincronizzatore perde uno stadio). Controprova in un secondo modo: lo stesso modello con `r2_next = arst` (cioè `r2`
che legge `r1` nuovo; `/tmp/g3s/prova_rsD_nuovo.py`) dà **0 / 0 / 0**. Quindi lo schema S8c-bis va bene; sbaglia `r2`.

Che il convertitore farebbe proprio quel modello sbagliato per `r2`: `/tmp/g3s/rsD0.v` (la parte di `rsD.v` senza
reset: `r1 = a`, `always @* w = r1`, `r2 <= w`) oggi è **accettato** (exit 0, `next %2 %1`) e `prova_q.py` dà
**5.061 / 5.093 / 5.006** differenze. Oggi `rsD.v` si ferma solo per S8c-bis (MISURATO); con la regola nuova
passerebbe, e Q5 allargato come scritto non lo vedrebbe.

Difesa del documento cercata: "fili ... anche a catena" potrebbe voler dire ogni strada combinatoria. Ma il testo
nomina solo `assign`/`wire` e le liste di sensibilità, e chi scrive il codice seguirà il testo. Non regge.

Correzione possibile (da provare): scrivere Q5 come "ferma se una variabile scritta con `=` in un blocco con fronte è
letta fuori dal suo blocco, in qualsiasi modo (filo, `assign`, `always @*`/`always_comb`, funzione, porta di un
sottomodulo)", con test su `q.v`, `q2.v`, `rsC.v`, `rsD.v`. Nella regola del reset: "e Q5 (allargato) passa". Su
PicoRV32 questa forma più stretta non trova niente (punto 9), quindi non lo fermerebbe.

### 2. MEDIO (confidenza 9/10) — `PROVA-DIVISORE.md` r. 121-122: frase rimasta fuori posto che dice il contrario della sezione

Testo, r. 113-114: "**Il convertitore di oggi lo accetta senza errore e il risultato è sbagliato in silenzio**"
(`q.v`). Poi, chiudendo lo stesso paragrafo, r. 121-122: "Il convertitore di oggi ferma tutti questi casi (MISURATO:
`reset asincrono non preso direttamente da un ingresso di 1 bit ... (S8c-bis)`)".

Prova: in `62d11c8` quella frase chiudeva il paragrafo della regola del reset (r. 99-100 di allora:
`git show 62d11c8:docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md`), dove "questi casi" erano i reset da registro. Il
commit `3f567d0` ha inserito la sezione "Buco" in mezzo, e ora "questi casi" segue `q.v`, che il convertitore
**accetta** (MISURATO sopra, exit 0). Chi legge di fretta trova scritto che il convertitore ferma il caso del buco.
Correzione: riportare la frase dopo la regola (r. 108), scrivendo "ferma tutti i reset presi da un registro (anche
`rsC.v`)".

### 3. BASSO (confidenza 9/10) — `PROVA-DIVISORE.md` r. 138: righe di `CONTROLLO.md` sbagliate

Il documento dice "r. 281-282". `grep -n "secondo SystemVerilog\|STIMATO dalla regola"
docs/rtl-fpga/controllo-piano/CONTROLLO.md` dà **283 e 284**, sia in `HEAD` sia in `62d11c8`. Correzione: "r. 283-284".

## Esito

```
Pre-Landing Review: 3 issues (0 critical, 3 informational)
  CRITICO 0, ALTO 1 (rilievo 1), MEDIO 1 (rilievo 2), BASSO 1 (rilievo 3)
Gate edits: none detected (0 listed, 0 read; a mano, gstack-gate-diff assente)
Voce esterna (Codex): non disponibile (not_installed): copertura mancante
```

(Nella scala della skill un difetto di un documento di progetto è INFORMATIONAL; nella scala chiesta qui il
rilievo 1 è ALTO perché porta a un risultato sbagliato in silenzio se la regola si implementa come è scritta, come il
rilievo ALTO del giro 2.)

**NON PULITO** (1 alto provato). I rilievi del giro 2 sono corretti: numeri di `q.v` e `rsC.v` rifatti e uguali,
controllo con `<=` a 0, MLIR uguale, Q5 che guarda solo i corpi dei blocchi, citazioni giuste. Ma la regola del reset
dipende da un Q5 completo, e la soluzione proposta per Q5 non lo è: con `always @*` al posto del filo il buco resta,
nella v0 (`q2.v`, accettato oggi, 5.061 differenze) e nella regola (`rsD.v`, 5.199 differenze con `r2` scritto solo
con `<=`). In più c'è una frase fuori posto che dice il contrario della sezione "Buco", e due numeri di riga sbagliati.
I file dei controesempi sono in `/tmp/g3s/` (fuori dal repo); se servono nel repo li deve copiare chi corregge.
