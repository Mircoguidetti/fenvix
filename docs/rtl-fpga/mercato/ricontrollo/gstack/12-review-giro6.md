# Revisione gstack `review` (modalità full, tutti gli specialisti), giro 6, del ricontrollo di mercato

Data: 19/12/2026. Istanza separata, nuova. Skill: gstack `review` 1.111.7.0 (`/root/.claude/skills/gstack/review`, non
modificata). Letti: `SKILL.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
`references/specialist-dispatch.md`, `sections/preamble.md` (comune), `sections/plan-completion.md`,
`sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`
e i 12 file in `specialists/`.

Bersaglio: le correzioni del giro 5, `git diff bcdaa54 483ed91 -- docs/rtl-fpga/mercato docs/rtl-fpga/piano-b-uvm
lab/rtl-fpga/mercato`: `MERCATO.md` (+3), `ricontrollo/RICONTROLLO.md` (+34 −9), `ricontrollo/fonti-verificate.csv`
(nuovo, 2 righe), `gstack/09-...`, `gstack/10-...`, `gstack/revisore-esterno.md` (+10), `piano-b-uvm/STIMA.md` (+4 −4).
Nessun programma cambiato. HEAD = `483ed91`, albero pulito.

Vincoli rispettati: cambiato solo questo file (e `11-plan-ceo-review-giro6.md`, l'altro rapporto). Non lanciati
telemetria, `gstack-skill-start`, `gstack-*-log`, Codex, `git commit/push/fetch`. Lanciati in sola lettura:
`gstack-review-precision select`, `gstack-gate-diff`, `gstack-banned-terms`. Prove in `/tmp/g6/` (fuori dal repo).

## Scelte della skill (deciso da Claude, da rivedere)

- Fix-First: solo rapporto, nessuna correzione (il compito lo vieta).
- Codex / voce esterna: `CODEX_MODE: disabled` per vincolo del chiamante. **Copertura esterna mancante**, non "pulita".
- Specialisti: `gstack-review-precision select --all-specialists` → "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." Questa istanza non ha lo strumento per lanciare sotto-agenti: li ho eseguiti io, uno dopo l'altro, sul
  diff intero. Anche l'audit dei casi limite è fatto in linea.
- Piano (Step 1.5): "Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file
  matches)". Intento preso dal messaggio del commit e da `RICONTROLLO.md` §7 righe 164-166 (rilievi del giro 5).
- Gravità come ai giri 1-5: CRITICO/ALTO = cambia un gruppo, un numero che regge la conclusione o la conclusione, **senza
  che il testo lo dica**; MEDIO = numero o affermazione sbagliata, o file in contraddizione fra loro; BASSO =
  tracciabilità, riproducibilità o parole. Nel metro di gstack sono tutti INFORMATIONAL: nessun difetto di codice.

PR type: docs-only (Markdown e un CSV sotto `docs/`).

Not applicable (PR type: docs-only): SQL & Data Safety, Race Conditions, LLM Output Trust Boundary, Enum Completeness,
Async/Sync Mixing, Column/Field Name Safety, LLM Prompt Issues, Time Window Safety, Timing-Dependent Tests,
Keyboard-Count Test Loops, Type Coercion, View/Frontend.

## Scope Check

```
Scope Check: DRIFT DETECTED
Intent: correzioni del giro 5 (FuriosaAI prova debole, Velaura, "sort"), tempo contro la stima
Delivered: testo corretto in RICONTROLLO.md §3, §7, §8, nota in MERCATO.md §2, STIMA.md; 2 righe di fonti
Plan items: 4 DONE (FuriosaAI nel testo, Velaura allineata, "dentro l'awk", §8), 1 PARTIAL (fonti: righe in un file nuovo, quello citato non aggiornato)
Diff read: full (7 file, tutti i blocchi)
Undeclared behavior changes: nasce un secondo `fonti-verificate.csv` in `docs/.../ricontrollo/`, senza intestazione (rilievo 3)
```

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms:
none). Banned terms: none (nessun elenco nel repo).

## Controlli chiesti dal chiamante

### Formati

| File | Controllo | Risultato |
|---|---|---|
| `docs/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv` (nuovo) | `csv.reader` con `;` e `awk -F';'` | 2 righe, 6 campi ciascuna, virgolette chiuse; **nessuna riga di intestazione** (rilievo 3) |
| `lab/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv` (quello citato da §3) | stesso | 37 righe da 6 campi con intestazione; non cambiato da 483ed91 (rilievo 3) |
| `RICONTROLLO.md` §7, tabella dei giri | `awk -F'|'` | 5 righe di dati, 6 campi tutte |
| Altri CSV di `lab/` | `git diff --stat` | nessuno cambiato |
| Segreti nel diff | grep di token, chiavi, password | nessuno |

### Coerenza fra file

| Cosa | Dove | Risultato |
|---|---|---|
| Esiti del giro 5 in §7 | `09-...` "0 MEDIO, 2 BASSO"; `10-...` "C 0 / A 0 / M 0 / B 0"; `revisore-esterno.md` "0, 0, 1 MEDIO, 1 BASSO" | uguali a "0/0/0/2, 0/0/0/0, 0/0/1/1" |
| Tempo | `RICONTROLLO.md` riga 170 e `STIMA.md` riga 34 | uguali fra loro; la fine non è misurata (rilievo 5) |
| Velaura in §3 e §7 | righe 67-70 e 159-160 | ora non si contraddicono |
| "ordinata dentro l'awk" | riga 162 e `c1_dettagli.awk` righe 11-13 | giusto |
| FuriosaAI "debole" nel testo | `RICONTROLLO.md` riga 59 contro `github-esito.csv` riga 3, `github-controllo.md` riga 18 e `fonti-verificate.csv` (lab) riga 21 | i file di dati dicono ancora "sì"/"confermato" (rilievi 1 e 3) |
| "7 su 16" e "8 su 16" | `MERCATO.md` righe 45-46, 128 contro 121-123 | in contraddizione (rilievo 2) |

### Da dove esce ogni numero nuovo

| Numero | Fonte | Esito |
|---|---|---|
| B fuori 11, C1 fuori 82 senza FuriosaAI | nessun programma o file salvato; rifatti da me su una copia con `prove.py`, `gruppi.py`, `gruppi.awk`, `terzo_modo.py` | giusti, ma senza programma salvato (rilievo 4) |
| 8 su 16 | 7 di `MERCATO.md` riga 128 + FuriosaAI; elenco rifatto da `gruppi-per-azienda.csv` e `prove.csv` | giusto, conto a mano |
| "verilator-4.202" (Enfabrica) | `enfabrica/monorepo`, `infra/dev_container/hw_dev_v3/ubuntu_pkgs.bzl` riga 406 | giusto |
| test Verilator commentato (Enfabrica) | `bazel/eda/examples/verilator/BUILD.bazel` righe 17 e 21 | giusto |
| citazioni di FuriosaAI | README di `cocotbext-fcov` (curl) e le due pagine di furiosa.ai (WebFetch; curl dava HTTP 403) | giuste; il secondo annuncio non ha indirizzo nei file (rilievo 6) |
| 11,3-17,3 h | `STIMA.md` tabella, riga "Totale" | giusto |
| 07:49 | "Si entrambi" di Mirco nel thread (`RICONTROLLO.md` riga 3) | non controllabile dai file; il primo commit del ricontrollo è delle 08:00:05 |
| 08:40, "4-8 minuti per giro" | nessuna | rilievo 5 |
| "C1 58" (`revisore-esterno.md`) | `RICONTROLLO.md` riga 30 | uguale |

## Specialisti (eseguiti in linea, uno per uno)

| Specialista | Esito |
|---|---|
| security | NO FINDINGS: solo indirizzi pubblici e citazioni, nessun segreto |
| data-migration | 1 rilievo: file di dati nuovo senza intestazione e fuori dalla cartella dei dati (rilievo 3) |
| api-contract | NO FINDINGS: nessuna interfaccia |
| design | NO FINDINGS: nessuna interfaccia grafica |
| performance | NO FINDINGS: nessun codice |
| state-machines | NO FINDINGS: nessuna macchina a stati (`gstack-state-matrix` non serve) |
| testing | 1 rilievo: i numeri "senza FuriosaAI" non hanno un programma che li rifaccia (rilievo 4) |
| maintainability (consiglio) | 2 rilievi: riassunto di `MERCATO.md` non aggiornato (rilievo 2); numeri del tempo senza fonte (rilievo 5) |
| simplification (consiglio) | NO FINDINGS |
| cross-cutting | 1 rilievo: la regola "esempi non contano" applicata in modo diverso fra file e aziende (rilievo 1) |

Audit dei casi limite (in linea): 1 rilievo, "C1 82" che si legge come il totale (rilievo 7); il file senza intestazione
letto con `csv.DictReader` perderebbe la prima riga, ma oggi nessun programma lo legge (`grep -rn fonti-verificate` su
`.py` e `.awk`: nessun risultato): fa parte del rilievo 3. Codex: saltato (`CODEX_MODE: disabled`, vincolo del
chiamante); copertura esterna mancante.

## Rilievi

```
Pre-Landing Review: 7 issues (0 critical, 7 informational)
```

### 1. MEDIO (INFORMATIONAL, confidenza 9/10) `RICONTROLLO.md:59` — FuriosaAI "debole" invece di "non conta"

`RICONTROLLO.md` riga 57: "per la regola di `MERCATO.md` §2 sono esempi, non il RTL del chip"; riga 59: "FuriosaAI va
quindi fra le prove deboli". La regola (`MERCATO.md` riga 102; `github-controllo.md` righe 9-11) dice che esempi e copie
di codice altrui "non contano", e per ByteDance (`github-controllo.md` riga 34, "solo un esempio dimostrativo ... tolto")
e Ainekko (riga 42, "no") è stata applicata così. I dati (`github-esito.csv` riga 3, `github-controllo.md` riga 18)
contano ancora FuriosaAI come "sì". Con la regola applicata FuriosaAI passa da B a C1, mentre `RICONTROLLO.md` righe
18-19 e 117 dicono che nessuna imprecisione cambia un gruppo. Non ALTO: i numeri giusti sono scritti nel testo e la
conclusione non cambia. Dettaglio e prove in `11-plan-ceo-review-giro6.md`, rilievo 1.
Correzione: verilator 0 in `github-esito.csv` riga 3 (motivo in `github-controllo.md` riga 18), rifare i programmi e le
uscite, FuriosaAI in §6 come R3.

### 2. MEDIO (INFORMATIONAL, 9/10) `MERCATO.md:45` — "7 delle 16" nel riassunto, "8 su 16" nella nota

Righe 45-46 ("In breve") e 128 dicono 7 prove deboli su 16; la nota nuova (righe 121-123) dice 8; §10-bis (righe
414-420) e "Quanto cambia con le fonti deboli" (riga 160) non nominano FuriosaAI.
Correzione: aggiornare "In breve", riga 128 e §10-bis (con il rilievo 1 applicato: B 11, C1 83 in tutto).

### 3. MEDIO (INFORMATIONAL, 9/10) `docs/rtl-fpga/mercato/ricontrollo/fonti-verificate.csv:1` — secondo file delle fonti, senza intestazione; quello citato dice "confermato"

`RICONTROLLO.md` riga 48 rimanda a `ricontrollo/fonti-verificate.csv` (per la riga 5, in `lab/rtl-fpga/mercato/`). Quel
file non è cambiato: riga 21 "FuriosaAI ... README con Verilator; HTTP 200, 1 riga; confermato", riga 8 Enfabrica
"confermato" sul solo file degli esempi. Le 2 righe nuove sono in un file nuovo in `docs/`, con 6 campi ma senza la riga
di intestazione del file di `lab/` (`gruppo_controllo;azienda;fonte;cosa_dice_il_repo;letto_il_19_12;esito`).
Correzione: spostare le 2 righe nel file di `lab/`, correggere le righe 8 e 21, cancellare il file di `docs/`.

### 4. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:60` — B 11 e C1 82 senza un programma salvato

La regola del progetto (`CLAUDE.md`, "Calcoli e mercato": "fatto da un programma salvato con i dati, rifatto in un
secondo modo") vale anche qui. Nessuna uscita del repo è del caso "senza FuriosaAI": `grep -rn "B;11"` trova solo
`calcoli/uscita_gruppi_senza_sponsor.txt` riga 3 e `ricontrollo/uscita_terzo_modo_senza_sponsor.txt` riga 4, che sono
un altro caso (senza la pagina degli sponsor: esce Marvell, FuriosaAI resta) e per coincidenza danno gli stessi B 11 e
C1 fuori 82. I numeri senza FuriosaAI li ho ottenuti solo cambiando una copia di `github-esito.csv`. Con il rilievo 1 applicato i programmi
esistenti li danno da soli, in due modi (Python e awk) più il terzo modo.

### 5. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:170` — "08:40, MISURATO" e "4-8 minuti per giro"

Il commit con il testo è delle 08:37:14 (`git log`): la fine "circa 08:40" non poteva essere misurata. "4-8 minuti"
appare solo in `RICONTROLLO.md` riga 173 e `STIMA.md` riga 36; gli intervalli fra i commit di correzione sono 10,6
minuti (giro 1) e 6,1-6,9 (giri 2-5). Stessi punti in `STIMA.md` righe 34-36.
Correzione: "fino alle 08:37 (commit del giro 5, MISURATO con git), più il giro 6"; "6-11 minuti fra due commit di
correzione (git log)".

### 6. BASSO (INFORMATIONAL, 8/10) `RICONTROLLO.md:58` — secondo annuncio di FuriosaAI senza indirizzo

Il testo nomina "Design Verification Engineer" e "Senior Design Verification Engineer"; nei file c'è solo l'indirizzo
del secondo. Ho trovato e letto il primo (`furiosa.ai/career/hardware-design-verification-engineer-4005782201`,
"SystemVerilog/UVM based methodologies", Verilator non nominato): quello che il testo dice è giusto, manca la riga nel file
delle fonti. L'"emulazione" del testo è la squadra "Emulation" nominata in tutte e due le pagine, non nella citazione
salvata.

### 7. BASSO (INFORMATIONAL, 7/10) `MERCATO.md:123` — "C1 82" si legge come il totale

La nota dice "B fuori dalla Cina 11 e C1 82"; nello stesso file "82" è il totale di C1 (righe 46-47 e 55). Senza
FuriosaAI il totale è 83 (`gruppi.py` sulla copia: "C1;82;1;83"). Correzione: "C1 fuori dalla Cina da 81 a 82 (83 in
tutto)".

## Esito

**PULITO** sul metro richiesto (0 CRITICO, 0 ALTO). Conteggio **C 0 / A 0 / M 3 / B 4**.

I numeri nuovi sono giusti (rifatti in tre modi su una copia), i formati delle righe sono giusti, nessun segreto. I tre
medi sono di coerenza: la regola degli esempi non applicata ai dati, il riassunto di `MERCATO.md` non aggiornato, il file
delle fonti doppio. I rilievi 1, 2, 5, 6 e 7 sono gli stessi del rapporto `11-plan-ceo-review-giro6.md` (stessa causa,
visti dai due lati); il 3 anche (lì rilievo 3); il 4 è solo qui.

- `COMPLETED`: true per il lavoro di questa istanza (checklist, 10 specialisti in linea, audit in linea); copertura
  esterna (Codex) mancante per vincolo.
- `CONVERGED`: true (nessuna modifica ai file rivisti). `CYCLES`: 0.
- Registro: `gstack-review-log` non lanciato (vincolo del chiamante): non salvato.
