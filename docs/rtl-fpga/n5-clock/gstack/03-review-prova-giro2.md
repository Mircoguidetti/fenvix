# Revisione gstack `review`, giro 2 (full review, `--all-specialists`) della prova N5 passo 1 (18/12/2026)

- **Skill:** gstack `review`, file in `/tmp/gstack/review/` (gstack commit `c2a5f2a`, non installato in `~/.claude`),
  eseguita a mano. Modo "full review" con `--all-specialists`. Letti per intero: `SKILL.md`, `sections/` (preamble,
  plan-completion, full-workflow, review-army, edge-case-audit, shared-code-reuse), `checklist.md`, `references/`,
  tutti gli `specialists/`, e di `qa/sections/` `exploratory.md` e `scope.md`.
- **Bersaglio:** ramo `claude/agenti`, `git diff 668c025 HEAD` (commit `65aa1ab` e `62d11c8`): 11 file, 468 righe
  aggiunte, 24 tolte (492 righe di diff). Per contesto: lo stato finale di `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md`
  e di `lab/rtl-fpga/n5-clock/prova-divisore/` (anche `controesempi/`), e i rapporti del giro 1
  (`gstack/01-review-prova.md`, `gstack/02-revisore-esterno-prova.md`).
- **Fuori dal bersaglio:** il file non tracciato `gstack/04-revisore-esterno-prova-giro2.md` (lavoro di un altro
  revisore in corso): non l'ho letto, per restare indipendente.
- **Regola rispettata:** nessun file del repo modificato tranne questo rapporto; tutto compilato ed eseguito in
  `/tmp/g2*`. Nessun commit.

## Cosa ho verificato

1. **Le tre prove rifatte con Verilator 5.054** (`source /home/claude/strumenti/ambiente.sh`):
   - `div.v`: V 9.954 / 9.966 / 9.946 differenze su b, N 0, c e dv/a 0 (semi 5, 11, 23). Uguale a `risultato.txt`
     (il `diff` mostra solo le righe "seme N" e l'etichetta, scritte a mano; i numeri e i 6 cicli coincidono).
   - `controesempi/div_bloccante.v`: V 0, N 9.954 / 9.966 / 9.946. Uguale a `controesempi/risultato_bloccante.txt`.
   - `controesempi/g.v` con `prova_g.py`: 1.904 / 1.146 / 1.505 differenze (semi 7, 11, 23). Uguale a
     `controesempi/risultato_g.txt` (`diff` vuoto). Nelle prime differenze `r2` e `x` sono uguali, `w` no
     (Verilator 9, modello 132 al ciclo 6 del seme 7): "Verilator resetta `w`, lo schema no" è giusto.
2. **Riga arcilator della tabella (r. 49), rifatta da me** con un banco C mio (`/tmp/g2arc/drv.c`, posizioni prese
   da `--state-file`): `circt-verilog div.v` → `arcilator` → `llc` → `gcc`, poi `prova.py`: V 0, N 9.954 / 9.966 /
   9.946 su b, c e dv/a 0. Uguale al documento (che la segna RIPORTATO).
3. **"Il MLIR è lo stesso per `<=` e `=`" (r. 52):** `circt-verilog X.v | circt-opt <PASSI_CIRCT_OPT>` (lista presa
   da `converti.py` r. 30 con `ast`), `diff` dei due file: **uguali**
   (`%b = seq.firreg %a clock %2 preset 0 : i8`).
4. **"albero di Verilator (`--json-only`, che il convertitore legge già)" (r. 69-70):** `converti.py` r. 103 e 123
   chiamano `verilator --json-only --dump-tree-json`. L'albero distingue i due divisori: in `div.v` `dv` è
   `ASSIGNDLY` (riga 9), in `div_bloccante.v` è `ASSIGN`. La strada v2 è fattibile come scritta (resta STIMATO).
5. **Fonti sullo standard (r. 55-58), lette:** bozza Accellera `att-3961`, §9.3: "The Active region holds current
   events being evaluated and can be processed in any order"; §9.3.1: "move events in R to the Active region",
   "E = any event from region" (è una proposta di modifica del 2007, come dice il documento: "bozza").
   arXiv 2502.19348, **§5.1.4 (NB_ORDER)**: "its events are allowed to execute in any order". Numero di sezione
   giusto.
6. **Sincronizzatore classico (r. 94-95, RIPORTATO), rifatto da me:** `r1`, `r2` con asserzione asincrona dalla
   porta `arst`, `x` col reset da `r2`, modello S8c-bis composto: **0 differenze** (semi 7, 11, 23; 4.868-5.591
   cicli con `r2` alto).
7. **Convertitore** (`converti.py verilog --top ... -o /tmp/...`): `div_bloccante.v` → "clock generato: non
   supportato in v0"; `g.v` → "reset asincrono non preso direttamente da un ingresso di 1 bit ... (S8c-bis)", exit 2.
   "Il convertitore di oggi ferma tutti questi casi" (r. 99-100): giusto per i casi provati.
8. **Ogni rilievo del giro 1 contro il documento finale** (tabella sotto).
9. **Ho cercato controesempi alle due regole nuove** (strada v2 e regola del reset), cioè frasi nuove che potevano
   essere false (sezione "Controesempi cercati").

## Cosa NON ho verificato

- Il testo pubblicato di IEEE 1800 (a pagamento): solo la bozza Accellera e l'articolo.
- Gli orari della sezione "Durata" (09:31-09:33, "circa 4 minuti"): non ci sono log. Le date dei file sono compatibili
  (`div.v`, `banco.cpp` 09:29; `prova_rs.py`, `risultato_rs.txt` 09:32), ma non è una prova.
- Le stime in giorni e un simulatore a eventi conforme (Icarus non installato, niente scaricato).
- La parte di `PROVA-DIVISORE.md` fuori dal diff (per esempio r. 82-85 e r. 3): solo letta, non rivista.

## Rilievi del giro 1: sono corretti davvero?

| Rilievo del giro 1 | Dove nel documento finale | Esito |
|---|---|---|
| gstack 1, MEDIO: con `dv = ~dv;` Verilator dà l'opposto; MLIR uguale | r. 44-53 (tabella e MLIR), r. 66-73 (v2 sceglie con `<=`/`=`); file `controesempi/div_bloccante.v` | **Corretto.** Numeri rifatti (punto 1), MLIR rifatto (punto 3) |
| gstack 2, BASSO: `CONTROLLO.md` N5 non aggiornato | r. 114-116: "non lo cambio io ... è superata da questo file" | **Non corretto, dichiarato** (vedi rilievo 1 sotto) |
| gstack 3, BASSO: blocco "primi 6 cicli" senza seme | `risultato.txt` r. 10: "primi 6 cicli del seme 5:" | **Corretto** (valori uguali a `prova.py ... 5`) |
| esterno 1, ALTO: reset "esatto" ma reset a catena sbaglia | r. 87-100: limite riscritto, controesempio `g.v`, regola nuova | **Corretto.** Numeri rifatti (punto 1); la regola respinge `g.v` (il registro del reset `x` ha reset asincrono da un registro) |
| esterno 2, MEDIO: lo standard non dice "dopo NBA"; arcilator dà V | r. 18-20, 49, 55-59; docstring di `prova.py` | **Corretto.** Arcilator rifatto (punto 2), fonti lette (punto 5); tolta la frase "non un secondo simulatore: Icarus non è installato"; la docstring non dice più "come dice SystemVerilog" |
| esterno 3, BASSO: etichetta in `risultato.txt` | come gstack 3 | **Corretto** |

## Controesempi cercati (nessuno è un rilievo)

- **Strada v2 (r. 69-72), "scegliere fra V e N guardando se il registro del clock è scritto con `<=` o con `=`":**
  ho provato tre varianti di `div.v` (in `/tmp/g2var`): A `dv = ~dv; a = a + d;`, B `a = a + d; dv = ~dv;`, C
  `dv <= ~dv; a = a + d;`. Verilator dà **N** in tutte e tre (V 9.954 differenze, N 0, seme 5). La variante A ha il
  divisore con `=` ma dà N: da sola la regola "`=` → V" sbaglierebbe. **Però** il convertitore la ferma già con il
  controllo Q5 (`converti.py` r. 310-338): `ERRORE: ... variabile a scritta con '=' in un blocco con fronte ... e
  nominata in un altro ...: ordine dei blocchi non definito (Q5)` (MISURATO su A). Con Q5 attivo restano solo i casi
  in cui la regola dà il risultato di Verilator. Non è un rilievo.
- **Regola del reset (r. 97-99):** variante di `rs.v` con il registro del reset scritto con `=`
  (`r1 <= arst; r2 = r1;`, partenza a 0, clock da fuori, nessun reset asincrono suo, quindi "accettato" dalla
  regola): S8c-bis sbaglia 4.973 / 5.578 / 4.913 cicli su 10.000 (semi 7, 11, 23; la stessa con `<=`: 0). Anche
  questa il convertitore la ferma con Q5 (`variabile r2 scritta con '=' ... (Q5)`, MISURATO). Non è un rilievo.
- **Nota (non rilievo):** le due regole del documento danno il risultato giusto solo finché resta il controllo Q5;
  chi scrive il progetto di N5 lo deve sapere. Il documento non lo dice.

## Passi della skill fatti

Gli script `gstack-*` la skill li chiama da `~/.claude/skills/gstack/bin/`, che non esiste (`ls`: "No such file or
directory"): **script assente** in tutti i casi. Ce ne sono 234 in `/tmp/gstack/bin/`, ma non li ho lanciati perché
scrivono file di stato (registro della revisione, artefatti) e potevo modificare solo questo rapporto. Ogni passo
l'ho fatto a mano.

| Passo | Cosa dice la skill | Cosa ho fatto |
|---|---|---|
| Preambolo | `gstack-skill-load`, `gstack-skill-start` | script assente; modo degradato (interattiva, niente telemetria né onboarding) |
| Step 0 base | `gh pr view` / `origin/HEAD` | base data dal chiamante: `668c025` |
| Step 1 ramo | fetch, `DIFF_BASE`, `gstack-contributor-mode`, `gstack-review-log --start`, `gstack-review-precision select`, `gstack-gate-diff` | script assenti; diff non vuoto (11 file); un file non tracciato, fuori bersaglio (sopra) |
| Step 1.5 scope e piano | `gstack-issue-guard`, `gstack-paths`, `gstack-slug` | script assenti. Intento dai commit: correggere i rilievi del giro 1. Nessun `TODOS.md`. **Scope Check: CLEAN**; Diff read: full (11 file); comportamenti cambiati non dichiarati: nessuno (nessun file del motore o del convertitore nel diff) |
| Step 2 checklist | `checklist.md`, `references/` | letti. Tipo di PR: **mixed** (documenti + `.py`, `.cpp`, `.v`, `.txt`) |
| Step 2.5 bot | `greptile-triage.md` | nessuna PR: saltato |
| Step 3 diff, full workflow | 3.4 `gstack-next-version`; 3.5 `gstack-gate-diff`, `gstack-banned-terms`, `slop:diff`; 3.6 learnings, Aside | script assenti. Gate a mano: nessun test, CI o soglia nel diff. Niente VERSION. Aside assente: fonti lette con WebFetch (punto 5) |
| Step 4 passo critico | passi 1 e 2 della checklist | Passo 1: SQL, corse fra processi, LLM, enum: non applicabili. Shell injection: `subprocess.run` con lista, senza `shell=True` (`prova_g.py` r. 10): a posto. Gate integrity: niente allentato. Passo 2: completezza (rilievo 1), convenzioni (`python3 -I`, `lab/`): a posto |
| Step 4.5 specialisti | `gstack-state-matrix`, `gstack-diff-scope`, `gstack-specialist-stats`, Agent | script assenti; niente strumento Agent: specialisti fatti da me in fila (sotto) |
| Step 4.7 QA | `qa/sections/exploratory.md`, `scope.md` | superficie funzionale (programmi da riga di comando). `gstack-qa-evidence` assente: prove fatte a mano, punti 1-7 |
| Step 4.8 casi limite | `gstack-codex-probe`, `gstack-outside-voice` | `command -v codex` vuoto: `CODEX_MODE: not_installed`, voce esterna non disponibile (copertura mancante, non un via libera). Audit Claude inline (sotto) |
| Calibrazione | `gstack-review-precision gate` se CRITICAL ≥ 1 | 0 critici: non serve |
| Step 5 Fix-First, 5.0 | correzioni, `gstack-review-read` | sola lettura: nessuna correzione; nessuna revisione precedente nel registro (script assente) |
| Step 5.8 registro | `gstack-review-log --finish` | script assente: il registro è questo file |

## Specialisti (`--all-specialists`)

DIFF_LINES = 492 (> 200), quindi c'è anche cross-cutting.

| Specialista | Esito |
|---|---|
| testing | NO FINDINGS. Semi fissi; le prove sanno fallire (V 9.954 su `div.v`, N 9.954 su `div_bloccante.v`, 1.904 su `g.v`) |
| maintainability | rilievo 1 (frase "Tutti corretti" e `CONTROLLO.md`). I file `risultato*.txt` hanno righe "seme N" scritte a mano, ma giuste: non è un rilievo |
| security | NO FINDINGS (nessun ingresso esterno, nessun segreto, `subprocess` senza shell) |
| performance | NO FINDINGS (10.000 cicli, meno di un secondo) |
| data-migration | NO FINDINGS (niente dati salvati) |
| api-contract | NO FINDINGS (convertitore non toccato) |
| simplification | NO FINDINGS (programmi di 10-26 righe) |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| design | non applicabile (niente interfaccia grafica) |
| cross-cutting | NO FINDINGS: controesempi alle regole nuove cercati e fermati da Q5 (sezione sopra) |

## Audit dei casi limite (inline; Codex non installato)

- `prova_g.py` r. 23: `zip` taglierebbe senza dirlo se Verilator desse meno righe; stampa `cicli 10000`, quindi qui
  non succede. Nessun rilievo.
- Partenza dei registri: in `g.v` tutti a 0, quindi le differenze non vengono dal ciclo 0 (prima differenza al ciclo
  6, 281, 66).
- Stile delle assegnazioni (`=`) nel divisore e nel registro del reset: provato, fermato da Q5 (sopra).

## Rilievi

### 1. BASSO (confidenza 8/10) — `PROVA-DIVISORE.md` r. 114: "Tutti corretti qui sopra" non vale per il rilievo `CONTROLLO.md`, che ora contiene una frase che questo documento dice falsa

Testo, r. 109-116: elenca i 2 bassi del giro 1 di gstack (fra cui "`CONTROLLO.md` N5 non aggiornato"), poi "Tutti
corretti qui sopra. `CONTROLLO.md` ... non lo cambio io". Prova: `git diff --stat 668c025 HEAD` non tocca
`controllo-piano/`; `controllo-piano/CONTROLLO.md` r. 281-282 dice ancora "un registro sul clock diviso legge il
valore nuovo secondo SystemVerilog", mentre `PROVA-DIVISORE.md` r. 55-59 (fonti lette, punto 5) dice che lo standard
permette tutti e due i risultati, e arcilator dà l'altro (punto 2). Chi legge solo il piano trova una frase smentita.
Il documento lo dichiara subito dopo, quindi il danno è piccolo. Correzione: scrivere "corretti tutti tranne
`CONTROLLO.md`", e chiedere al thread del controllo del piano una riga in N5 che rimanda a questo file.

## Esito

```
Pre-Landing Review: 1 issue (0 critical, 1 informational)
  CRITICO 0, ALTO 0, MEDIO 0, BASSO 1 (rilievo 1)
Gate edits: none detected (0 listed, 0 read; a mano, gstack-gate-diff assente)
Voce esterna (Codex): non disponibile (not_installed): copertura mancante
```

**PULITO** (zero critici e zero alti provati). Ogni rilievo provato nel giro 1 è corretto nel documento, tranne
`CONTROLLO.md`, che è dichiarato. Tutti i numeri nuovi li ho rifatti e coincidono (anche la riga arcilator e il MLIR
uguale, segnati RIPORTATO). Le fonti sullo standard dicono quello che il documento scrive. Le due regole nuove (v2 e
reset) reggono ai controesempi che ho provato, ma solo perché il controllo Q5 del convertitore li ferma.
