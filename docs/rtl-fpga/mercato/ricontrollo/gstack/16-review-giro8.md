# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 8, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`, non
modificata). Letti: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
`references/specialist-dispatch.md`, `sections/preamble.md` (comune), `sections/plan-completion.md`,
`sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`
e i 12 file in `specialists/`.

Bersaglio: le correzioni del giro 7, commit 65913c7 contro la base 1320013, `git diff 1320013 65913c7`: 6 file, +461 −16
(`MERCATO.md` +16 −9, `RICONTROLLO.md` +28 −7, `ricontrollo/fonti-verificate.csv` +1, i rapporti del giro 7 e
`revisore-esterno.md`). Nessun programma e nessun file di `dati/` cambiato; per richiesta del chiamante ho rifatto
anche tutti i programmi e i dati di `lab/rtl-fpga/mercato/` e `ricontrollo/`. HEAD del repo è 50df4e1 (merge del lavoro
Vivado), ma `git log 65913c7..HEAD -- docs/rtl-fpga/mercato lab/rtl-fpga/mercato` è vuoto: i file sono quelli del commit.

Vincoli rispettati: cambiato solo questo file (e `15-plan-ceo-review-giro8.md`, l'altro rapporto). Non lanciati
telemetria, `gstack-skill-start`, `gstack-*-log` (anche `--start`/`--finish`), Codex, `git commit/push/fetch`. Lanciati
in sola lettura, in un clone locale `/tmp/g8/clone` fermo a 65913c7 (per avere base 1320013 e HEAD 65913c7 senza toccare
il repo): `gstack-review-precision select --all-specialists`, `gstack-gate-diff` (scrive solo il suo elenco in
`/root/.gstack/projects/user-fenvix/gate-diff/`, fuori dal repo), `gstack-banned-terms`, `gstack-approval-classes`,
`gstack-state-matrix detect`, `gstack-diff-scope`, `gstack-specialist-stats`. Prove in `/tmp/g8/`.

## Scelte della skill (deciso da Claude, da rivedere)

- Base: 1320013 (data dal chiamante); niente `git fetch` (vincolo). Base coverage: locale.
- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: non installato e vietato dal chiamante (`CODEX_MODE: not_installed`). **Copertura esterna
  mancante**, non "pulita".
- Specialisti: `gstack-review-precision select --all-specialists` → "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." (`REVIEW_MODE: multi-agent`, DIFF_LINES 477). Questa istanza non ha lo strumento per lanciare
  sotto-agenti: li ho eseguiti io, uno dopo l'altro, sul diff intero; anche l'audit dei casi limite è in linea. Per la
  skill questo rende la revisione `completed:false` (specialisti non dispatciati come agenti nuovi).
- `gstack-approval-classes`: "APPROVAL_SOURCE_UNAVAILABLE" (cerca `origin/<base>`); nel repo non c'è `.gstack/`, quindi
  nessuna classe dichiarata.
- Piano (Step 1.5): "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file
  matches)". Intento preso dal messaggio del commit 65913c7 e dai rilievi del giro 7 (`13-…`, `14-…`,
  `revisore-esterno.md` giro 7).
- Gravità come ai giri 1-7: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione, **senza
  che il testo lo dica**; MEDIO = numero o affermazione sbagliata, o file in contraddizione fra loro; BASSO =
  tracciabilità, riproducibilità o parole. Nel metro di gstack sono tutti INFORMATIONAL: nessun difetto di codice.

PR type: mixed (Markdown e un CSV).

Not applicable (PR type: mixed, nessun soggetto nel diff): SQL & Data Safety, Race Conditions, LLM Output Trust
Boundary, Shell Injection (nessun programma cambiato), Async/Sync Mixing, Column/Field Name Safety, LLM Prompt Issues,
Time Window Safety, Timing-Dependent Tests, Keyboard-Count Test Loops, Type Coercion, View/Frontend, Distribution &
CI/CD, Approval Classes. Enum Completeness: nessun valore nuovo (la riga nuova del CSV usa gruppo `verilator` ed esito
`nessuna altra prova di Verilator`, già presenti alla riga 38; nessun programma legge `fonti-verificate.csv`: `grep -rl`
su `lab/` per `.py`, `.awk`, `.sh`: nessuno). Repo Conventions: nessun file nuovo di strumenti.

## Scope Check

```
Scope Check: CLEAN
Intent: correggere i rilievi del giro 7 (ALTO "mercato troppo piccolo", 25 -> 24, comandi di §9, GEM/BSG, mutazione dopo R3, secondo annuncio FuriosaAI, "C1 fuori: 81", §10-bis)
Delivered: testo di MERCATO.md e RICONTROLLO.md, una riga in fonti-verificate.csv, rapporti del giro 7
Plan items (da fonti di ripiego): 10 DONE (i 10 rilievi del giro 7 corretti o motivati), 0 PARTIAL, 0 NOT DONE
Diff read: full (6 file, tutti i blocchi)
Undeclared behavior changes: none (nessun programma o dato cambiato)
```

Nota: una delle correzioni DONE (l'ALTO) introduce un'affermazione nuova non giusta (rilievo 1).

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms:
none). Banned terms: none (nessun `.gstack/banned-terms.json`). Segreti nel diff: `grep` di chiavi, token, password,
`ghp_`, `sk-`, `AKIA`: nessuno.

## Controlli chiesti dal chiamante

### I comandi di `MERCATO.md` §9 (tranne le 2 ricerche GitHub, la prova UVM e la prova slang)

Copia del commit in `/tmp/g8/repo` (`git archive 65913c7`), comandi di §9 righe 381-391 lanciati da
`lab/rtl-fpga/mercato` della copia, uscita 0 per tutti, poi `cmp` con i file del repo:

| File rifatto | Esito |
|---|---|
| `dati/aziende-tutte.csv`, `dati/prove.csv`, `dati/gruppi-per-azienda.csv` | uguali byte per byte |
| `calcoli/uscita_gruppi.txt`, `uscita_gruppi_senza_sponsor.txt`, `uscita_gruppi_awk.txt` | uguali |
| `calcoli/uscita_velocita.txt`, `uscita_velocita_awk.txt` | uguali |
| `calcoli/uscita_costo.txt`, `uscita_costo_awk.txt` | uguali |
| `calcoli/uscita_piccoli.txt`, `uscita_piccoli_awk.txt` | uguali |

### I programmi di `ricontrollo/` (comandi scritti in testa a ogni file, da `lab/rtl-fpga/mercato`)

| Comando | Esito |
|---|---|
| `python3 -I ricontrollo/c1_dettagli.py`; `awk -F';' -f ricontrollo/c1_dettagli.awk dati/gruppi-per-azienda.csv dati/prove.csv` | uguali a `uscita_c1_dettagli.txt` e `_awk.txt` |
| `awk -F';' -f ricontrollo/c1_emulatore.awk dati/gruppi-per-azienda.csv \| sort` | uguale a `uscita_c1_emulatore.txt` |
| `python3 -I ricontrollo/campione.py` | uguale a `uscita_campione.txt`; il file non è mai cambiato dal primo commit (6835746, `git log --follow`) |
| `python3 -I ricontrollo/conta_d1_github.py` e `conta_d1_github.awk` (5 file) | uguali |
| `python3 -I ricontrollo/costo_terzo.py` | uguale |
| `python3 -I ricontrollo/estrapola.py` e `estrapola.awk` | uguali |
| `python3 -I ricontrollo/intervalli.py` e la riga awk del commento | uguale; 73.5 tutti e due |
| `python3 -I ricontrollo/terzo_modo.py`, `--senza-sponsor`, `--per-azienda` | uguali; 280 su 280 nello stesso gruppo di `gruppi-per-azienda.csv` |
| Mutazione (`prove.py` riga 60 ridotta a `('1',)` in una copia) | `gruppi.py` C1 fuori 59, `terzo_modo.py` C1 fuori 82: come `RICONTROLLO.md` riga 36 |

### Ogni numero nuovo o riscritto nel diff

| Numero / frase | Dove | Fonte e controllo | Esito |
|---|---|---|---|
| 24 VCS & co. | `MERCATO.md` 312 | `uscita_gruppi.txt` `sim_comm;24;0;116;3` | giusto |
| 15 comandi, 11 di conto, slang non rifatta | `RICONTROLLO.md` 27-29 | righe 381-395 di `MERCATO.md`; `import pyslang` → `ModuleNotFoundError`, `/home/claude/venv-slang` assente | giusti |
| GEM la più recente "fra GEM, ESSENT e Snyder"; BSG 39,6 più recente | `MERCATO.md` 59-60 | `uscita_velocita.txt` `39.611`; WebFetch della PR 797: aperta il 26/11/2026, "713 s instead of 18 s"; GEM DAC 2025, ESSENT e Snyder 2020 | giusti |
| 58/81 prima di R3, 59/82 dopo | `RICONTROLLO.md` 34-36 | `03-…giro2.md` riga 40; mutazione rifatta | giusti |
| "C1 fuori: 81" spiegato | `RICONTROLLO.md` 72-74 | `campione.py` righe 9-11 | giusto |
| Secondo annuncio FuriosaAI | `RICONTROLLO.md` 66-69; `fonti-verificate.csv` 39 | WebFetch: "SystemVerilog/UVM based methodologies", "Strong Python programming skills", "Design, Model, Emulation and Silicon validation teams"; Verilator e cocotb assenti; l'annuncio "senior" ha cocotb ed "Emulation" | giusto; il CSV ha 6 campi in `csv` e in `awk` |
| 83 > 4 × 18 | `MERCATO.md` 72 | 83/18 = 4,61 | giusto (nel campione; rilievo 2 del CEO review) |
| almeno 18, almeno 0,80-2,4 M$ | `MERCATO.md` 68-70, 335; `RICONTROLLO.md` 16 | `uscita_piccoli.txt`: 803.160 e 2.409.480 | i conti sono giusti, la parola "almeno ... con il problema" no (rilievo 1) |
| 4,8 M$ "dentro le 280 aziende" | `MERCATO.md` 335-336 | 36 × 133.860 = 4.818.960; 36 ≤ 18 + 162 di D | giusto |
| "altre 8 righe" con `;` in `github-esito.csv` | `RICONTROLLO.md` 201 | `awk -F';'`: 9 righe con più di 10 campi (FuriosaAI + 8); `terzo_modo.py` riga 81 | giusto |
| Riga 7 della tabella dei giri | `RICONTROLLO.md` 149 | `13-…` 0/0/1/2, `14-…` 0/0/1/3, esterno 0/1/0/3 | giusta |
| "i numeri di questo documento sono già quelli dopo lo spostamento" | `MERCATO.md` 425-427 | `grep` di 19, 12, 16, 81, 82, 25, 0,85, 2,5 in `MERCATO.md`: solo righe datate "prima" (127-128) e "16 con un sì" (riga 105: ancora 16, FuriosaAI tiene cocotb) | giusto |

## Specialisti (eseguiti in linea, uno per uno)

| Specialista | Esito |
|---|---|
| security | NO FINDINGS: solo indirizzi pubblici e citazioni, nessun segreto |
| data-migration | NO FINDINGS: nessun dato di `dati/` cambiato; la riga nuova del CSV è letta giusta da `csv` e `awk`; nessun programma la legge |
| api-contract | NO FINDINGS: nessuna interfaccia; formato di `fonti-verificate.csv` invariato (6 colonne) |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: nessun programma cambiato |
| state-machines | NO FINDINGS: `gstack-state-matrix detect` → `SCOPE_STATE_MACHINE=false` |
| testing | 1 rilievo, quello che i conti fanno vedere: con la variante che il repo già calcola (`--senza-sponsor`) A+B è 16, non "almeno 18" (rilievo 1); nessuna prova confronta i numeri del testo con le uscite (osservazione 1) |
| maintainability (consiglio) | 3 rilievi: rimandi "§2 e §4" sbagliati (rilievo 2); "GEM è il più recente" rimasto in §4 (rilievo 3); "6 giri" in `RICONTROLLO.md` §8 (rilievo 4) |
| simplification (consiglio) | NO FINDINGS: nessun codice |
| cross-cutting | nessun rilievo nuovo oltre ai 4 (cercato: ogni altra frase con "troppo piccolo", "più recente", "minimo", "giri" in `docs/rtl-fpga/`; trovato solo `piano-b-uvm/STIMA.md` righe 14 e 29, la stima scritta prima: osservazione 2) |

SPECIALIST REVIEW: 4 findings (0 critical, 4 informational) from 10 specialists (in linea). PR Quality Score: 8.0/10.
Simplification: lean already — nothing to cut.

Audit dei casi limite (in linea, "defensive-security and chaos engineer"): la riga nuova di `fonti-verificate.csv` ha
virgolette raddoppiate (`"""…"""`): un lettore che non gestisse le virgolette CSV vedrebbe le `"` doppie, ma i due
lettori usati nel repo (`csv` di Python, `awk -F';'`) danno 6 campi per tutte le 39 righe, e nessun programma legge il
file. `campione.py` toglie FuriosaAI per nome (osservazione del giro 7): se il nome cambiasse, il `cmp` con
`uscita_campione.txt` se ne accorgerebbe; non è un guasto silenzioso. EDGE-CASE AUDIT (inline): NO FINDINGS di codice.
Codex: `CODEX_MODE: not_installed`; copertura esterna mancante.

## Rilievi

Pre-Landing Review: 4 issues (0 critical, 4 informational). Nel metro del progetto: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.
INCOMPLETE nel metro della skill (specialisti in linea, non come sotto-agenti; voce esterna mancante).

### 1. MEDIO (INFORMATIONAL, confidenza 8/10) `MERCATO.md:68` — "almeno 18 aziende con il problema" e "almeno 0,80-2,4 M$": i dati del repo non danno quel minimo

- Cosa dice: righe 68-70, "almeno 18 aziende con il problema ... prendendole tutte, almeno 0,80-2,4 M$ l'anno ... È un
  minimo"; uguale in `RICONTROLLO.md` riga 16 ("almeno 18 aziende e almeno 0,80-2,4 M$ l'anno; è un minimo") e
  `MERCATO.md` riga 335 "(almeno questo)".
- Prova: il problema è "il test RTL lungo su Verilator è lento e l'ingegnere aspetta" (`MERCATO.md` riga 309); per 7
  delle 15 aziende fuori dalla Cina il "sì" "dice che qualcuno nell'azienda usa Verilator, non che il gruppo che fa il
  chip lo usa per i suoi test" (righe 133-136). Uscita del repo rifatta: `calcoli/uscita_gruppi_senza_sponsor.txt` dà
  A 6 e B 10, cioè **16** aziende (0,71-2,14 M$); senza le 7 prove deboli restano **11** (0,49-1,47 M$). Conti in Python
  e awk: 16 × 44.620 = 713.920 e 16 × 133.860 = 2.141.760; 11 × 44.620 = 490.820 e 11 × 133.860 = 1.472.460.
- Effetto: nessuno sulla conclusione (il mercato visibile è più piccolo ancora); "minimo" è giusto rispetto al gruppo D,
  non rispetto alle prove deboli, e la frase lo dice di aziende "con il problema".
- Correzione proposta: "18 aziende nominano Verilator (7 delle 15 fuori dalla Cina con prova debole, §2); il gruppo D
  può aggiungerne, le prove deboli toglierne"; incasso "0,80-2,4 M$ se tutte e 18 comprano; 0,49-1,47 M$ senza le prove
  deboli".

### 2. BASSO (INFORMATIONAL, 9/10) `MERCATO.md:71` — rimandi "§2 e §4" sbagliati

- Cosa dice: "il gruppo D e le aziende fuori dall'elenco possono contenere altre aziende con Verilator, §2 e §4".
- Prova: `grep -n "^## " MERCATO.md` → §2 riga 99 "Dove ho cercato gli strumenti", §4 riga 171 "Velocità". Il peso di
  D e "A e B sono un minimo" sono in §3 (righe 161-164), "campione dei nomi noti" in §1 (righe 94-97).
- Correzione proposta: "§1 e §3 (e `ricontrollo/RICONTROLLO.md` §4)".

### 3. BASSO (INFORMATIONAL, 7/10) `MERCATO.md:191` — "GEM è il più recente" rimasto in §4

- Cosa dice: righe 191-192, "(GEM 3,20; ESSENT 0,28; Snyder 0,23-0,42). GEM è il più recente e usa design grandi".
- Prova: la stessa tabella, riga 183, ha BSG PR 797 del 26/11/2026 (WebFetch della PR), più recente di GEM (DAC 2025).
  Il giro 7 ha corretto la stessa affermazione (B3 del revisore esterno) solo in "In breve" punto 3 (righe 59-60).
  Nel contesto delle tre fonti fra parentesi la frase regge quasi; manca "dei tre".
- Correzione proposta: "GEM è il più recente dei tre".

### 4. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:212` — "6 giri" con 7 righe in tabella

- Cosa dice: "La revisione da capo che la regola chiede è stata fatta: 6 giri".
- Prova: il diff aggiunge la riga 7 (riga 149); `git show 1320013:docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md`
  riga 191 aveva già "6 giri" con 6 righe in tabella.
- Correzione proposta: "7 giri", o una frase che non invecchia ("un giro per riga della tabella di §7").

### Osservazioni (non sono rilievi)

1. Ogni giro trova numeri o frasi corrette in un punto e rimaste vecchie in un altro (25 al giro 7; qui rilievi 3 e 4).
   I conti hanno due o tre modi; il testo non ha nessun controllo contro le uscite. Un piccolo programma che cerchi nei
   due documenti i numeri chiave delle uscite lo coglierebbe; è un lavoro nuovo, non chiesto.
2. `docs/rtl-fpga/piano-b-uvm/STIMA.md` righe 14 e 29 scrivono ancora "mercato ... troppo piccolo": è la stima scritta
   prima del ricontrollo (descrive cosa controllare), fuori dal bersaglio di questo giro.

## Esito

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 1 / B 3**.

I dati e i programmi sono giusti: i 12 file dei comandi di conto di §9 e le 12 uscite di `ricontrollo/` escono uguali
byte per byte su una copia; i gruppi sono uguali in tre modi per tutte le 280 aziende; la mutazione rifatta dà 59 e 82
come scritto; la riga nuova di `fonti-verificate.csv` dice quello che dice la pagina. Le correzioni del giro 7 sono
tutte fatte. Resta una parola sbagliata introdotta dalla correzione dell'ALTO ("almeno ... con il problema", rilievo 1)
e tre dettagli di testo (rilievi 2-4).

Step 5.8: `gstack-review-log` non lanciato (vincolo del chiamante): risultato non salvato nel registro di gstack (not
persisted). Record che sarebbe stato scritto: status `issues_found`, issues_found 4, critical 0, informational 4,
quality_score 8.0, completed false (specialisti eseguiti in linea, non come sotto-agenti; voce esterna mancante),
converged true (nessuna modifica), cycles 0, commit 65913c7. Learnings: non registrati (vincolo).
