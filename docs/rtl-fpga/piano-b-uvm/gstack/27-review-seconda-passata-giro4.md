# Review gstack, seconda passata, giro 4: bassi del giro 3 e ricerche GitHub rifatte (`git diff 1858dbd 2005cf6`)

Data: 19/12/2026, 16:00 UTC circa. Ramo `claude/agenti`, HEAD `1d24a26` (i merge `31f3b41` e `1d24a26` portano file di
corsia-calendario: non giudicati). Skill: gstack `review`, modalità "full review" con `--all-specialists`
(`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda.
**Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho
applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del repo toccato tranne questo.
API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `2005cf6` fatta con `git archive` in `/tmp/rev27.WI1X/`):**
  - `python3 -I ricontrollo/confronta_github.py` (da `lab/rtl-fpga/mercato`) sui file del 18/12 e su
    `/tmp/rif/github-codice.csv` e `/tmp/rif/github-codice-2.csv`: uscite **uguali byte per byte** a
    `uscita_confronta_github.txt` e `uscita_confronta_github_2.txt` (`cmp`);
  - secondo modo mio, indipendente (`/tmp/rev27.WI1X/mie/confronto2.py`: `split(';')` a mano, niente `DictReader`):
    420 + 174 = **594** righe in tutti e quattro i file, chiavi nello **stesso ordine**; 0→0: 379 + 153, 0→>0: **0**,
    >0→0: **0**, >0→>0: 41 + 21; repo diversi fra i primi 10 file: **0**; totali cambiati: 5 + 2 (Tenstorrent
    "verilator" **2068 → 2156**, Tenstorrent "cocotb" 2396 → 2420, chipsalliance "cocotb" 315 → 307 in tutti e due i
    file, google "verilator" 37 → 38, google "cocotb" 2 → 3, OpenXiangShan "verilator" 411 → 416);
  - con awk, su tutti e quattro i file: tutte le righe hanno 5 campi, **0 chiavi duplicate**, **0** campi `risultati`
    vuoti o `-1`, 0 valori non numerici: "nessuna fallita" è vero e il dizionario dello script non ha perso righe;
  - il campo `file` ha sempre la forma `repo:percorso` (o `repo (fork):percorso`, come scrive `github_codice.py`):
    `split(':')[0]` prende il repo; nessuna voce di altra forma;
  - le chiavi dei file nuovi sono esattamente quelle che `github_codice.py` fa da `dati/github-org.csv` e
    `dati/github-org-2.csv` di `2005cf6` (420 e 174, stesso ordine);
  - `ricontrollo/conta_d1_github.py` e `.awk` con i file nuovi al posto dei vecchi: uscite uguali a quelle salvate
    ("70 D1 cercate, 7 con risultati"): i 70 D1 reggono;
  - i 2 casi in cui cambia un file fra i primi 10 (stesso repo): Tenstorrent "verilator" (già "sì") e google "cocotb"
    (nuovo `google/hw-verifier-lint:README.md`, lo stesso linter che `github-controllo.md` r. 23 giudica "no"):
    nessun giudizio a mano cambia; i 16 "sì" reggono;
  - i file del 18/12 non sono stati sovrascritti (`git diff --quiet 2005cf6 HEAD`; ultimo commit `095fea0` del 18/12);
  - ore (`TZ=UTC stat`): `github-codice.csv` e `gh1.err` nati 14:42:22; `github-codice.csv` ultima scrittura e
    `github-codice-2.csv` nato 15:30:12; `github-codice-2.csv` e `gh.fine` ("fatto") 15:50:00. Dalle 14:42:22 alle
    15:50:00 sono 67 min 38 s: "14:42-15:50, 68 minuti" di TEMPO e `revisore-esterno.md` è giusto (594/67,6 = 8,8
    ricerche al minuto, coerente con "10 al minuto più le attese"); nessun "14:58" rimasto nei file del lavoro;
  - bassi di `8d895f9`: STIMA "6-11 nei giri 1-5; 6-12 su tutti i 10" giusto (`git log` `%ct`: 10:38, 6:55, 6:47,
    6:08, 6:41, poi 11:51+0:01, 10:55, 9:59, 7:40, 8:48); riga di Nordic: 57 righe da 10 campi su 57; `prove.py`
    rifatto = `dati/prove.csv` (`cmp`), `terzo_modo.py` con e senza `--senza-sponsor` = uscite salvate; **conto con
    Flex Logix rifatto davvero**: Neuchips e Flex Logix spostate da D1 a C1 in una copia di `gruppi-per-azienda.csv`,
    `estrapola.py` dà "con fonte 120; D1 97", "C1: oggi 84", "2x − y > 54, minimo x = 28", "x − y > 69, minimo
    x = 70" = "C1 84, D1 97, soglie 28 e 70" di §3-bis; con la sola Neuchips 27 e 69, come prima; `02-review.md`
    esiste in `mercato/ricontrollo/gstack/` e al punto 8 confronta la prova UVM rifatta;
  - §3-bis r. 125 "vedi sotto (§3-ter)" e §3-ter r. 130 "una cartella fuori dal repo": coerenti (§3-ter segue subito,
    e la cartella è `/tmp/rif`, fuori dal repo);
  - `revisore-esterno.md`: "gstack ... PULITO 0/0/0/1" = esito del rapporto 26; diff senza chiavi, token o `.env`.
- **NON verificato:** il conteggio 0/0/0/3 del revisore esterno del giro 3 (il suo rapporto non è nel repo); la "riga
  awk" che §3-ter cita come secondo modo (non è salvata da nessuna parte: B1); se qualche "0" dei file nuovi viene da un
  errore 422 di GitHub (lo script lo scrive come 0 e non lo registra); le pagine GitHub (API vietata dal compito).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSI.** Quello che §3-ter afferma (594 ricerche, 420 + 174, nessuna fallita,
nessun passaggio 0↔>0, stessi repo fra i primi 10, Tenstorrent 2.068 → 2.156) è vero, rifatto in due modi.

## Rilievi (con prova)

### B1 — BASSO — RICONTROLLO.md r. 129-132: la prova di §3-ter non si può rifare dal repo

Prova: `git ls-tree -r --name-only 2005cf6 | grep github-codice` → solo `dati/github-codice.csv` e
`dati/github-codice-2.csv` (quelli del 18/12); i file nuovi da cui vengono le due uscite salvate ("nuove 420", "nuove
174") stanno solo in `/tmp/rif/`. `git grep -i awk 2005cf6 -- .../confronta_github.py` → 0 righe: la "riga awk" del
secondo modo non è scritta da nessuna parte. È lo stesso caso di `02-review.md` rilievo 7 e di `06-review-giro3.md`
r. 145 (la riga awk va salvata come in `intervalli.py`). Le conclusioni non cambiano (rifatte sopra).
Correzione: copiare `/tmp/rif/github-codice.csv` e `-2.csv` in `lab/rtl-fpga/mercato/ricontrollo/` (per esempio
`github-codice-19-12.csv` e `-2`; 32 KB e 15 KB, solo percorsi di file pubblici) e scrivere la riga awk in fondo a
`confronta_github.py` come commento, con la sua uscita.

### B2 — BASSO — RICONTROLLO.md r. 133: "Cambiano solo i totali"

Prova (`/tmp/rev27.WI1X/mie/file_diversi.py` sui file di 18/12 e 19/12): oltre ai totali cambia anche un file fra i
primi 10 in 2 ricerche, sempre nello stesso repo:
```
('Tenstorrent','tenstorrent','verilator')  solo vecchi: tt-oca-harness:hw/sys/smc/dv/tb/verilator_stubs/prim_sync3.sv
                                           solo nuovi:  tt-oca-harness-aou:hw/ip/aou/dv/lint/verilator_lint.vlt
('Google (TPU)','google','cocotb')         solo nuovi:  google/hw-verifier-lint:README.md
```
Nessun giudizio di `github-controllo.md` cambia (Tenstorrent già "sì"; google "cocotb" resta il linter, "no").
Correzione: "Cambiano solo i totali di alcune organizzazioni grandi e, in 2 ricerche, un file fra i primi 10 nello stesso
repo (Tenstorrent "verilator", google "cocotb"; nessun giudizio a mano cambia)".

### B3 — BASSO — `lab/rtl-fpga/mercato/ricontrollo/confronta_github.py` r. 8-10 e r. 19: due casi in cui lo script nasconde una differenza

Prova (catture `gstack-qa-evidence` in `/tmp/rev27.WI1X/qa/`, file sintetici):
- 002, chiave duplicata nel file nuovo (`A;o;verilator;0;` poi `A;o;verilator;5;...`) contro `5` nel vecchio: stampa
  "nuove 1 ... da >0 a 0: 0". Il dizionario tiene l'ultima riga e "righe" conta le chiavi, non le righe;
- 005, `-1` nel file vecchio e `5` nel nuovo: nessuna riga segnalata (x = −1 non entra in nessun ramo).
Nei dati veri nessuno dei due casi c'è (0 duplicati e 0 `-1`, con awk sopra): le uscite salvate sono giuste.
Correzione: contare le righe lette e le chiavi duplicate e stamparle; stampare anche "fallite nella vecchia" (x = −1).

### Nota fuori bersaglio (nessun voto)
- TEMPO r. 39 (colonna "Era troppo in fretta?") e RICONTROLLO r. 29 dicono "circa 45 min di rete" per le 2 ricerche;
  misurate oggi sono 68 minuti (la prima da sola 47 min 50 s, che torna con MERCATO r. 409). È la ragione data allora,
  righe non toccate dal diff; la stessa riga di TEMPO ora ha anche il numero misurato.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `SESSION_ID 415-1797695541-c4de00cc`. Due blocchi
  una tantum: aggiornamento di gstack (1.111.7.0 → 1.113.1.0) **non fatto** (pacchetti/configurazione: caso 2 e 4 di
  "Autorizzazione"); domanda sulla telemetria **non fatta** (impostazione dell'account; resta `TELEMETRY: off`). Deciso
  da Claude, da rivedere.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 1858dbd`, fine `2005cf6`. `CONTRIBUTOR_MODE: off` (nessuna PR,
  `gh` GraphQL 403). `gstack-review-log --start` per review ed edge-case audit. `gstack-review-precision select
  --all-specialists` (calcolato su HEAD, quindi con il file di corsia-calendario): `DIFF_LINES: 406`,
  `REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`.
- Step 1.5: `Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches)`;
  intenzione dai messaggi di `8d895f9` e `2005cf6` e dai rilievi del giro 3. Scope Check: **CLEAN**; Diff read: full
  (9 file); Undeclared behavior changes: none.
- Step 2: checklist, `blocker-gate.md`, `secondary-flows.md` letti. `PR type: mixed` (docs + CSV + Python). Pass 1: SQL,
  race, LLM, enum: non applicabili; Shell Injection: nessun `subprocess`/`eval` nello script; Gate Integrity:
  `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. Pass 2: Column/Field Name Safety (colonne `azienda`, `org`,
  `parola`, `risultati`, `file` = intestazione dei CSV: pulito), Completeness Gaps (B1, B3).
  `gstack-banned-terms`: nessuna lista. `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (base a commit fisso).
- Step 2.5: nessun bot di revisione (nessuna PR).
- Step 3.5-3.6: learnings: nessuna; `cross_project_learnings` non impostato: lasciato così (deciso da Claude, da
  rivedere). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: security (nessun segreto; lo script legge solo file locali), data-migration
  (riga Nordic: consumatori `prove.py` e `terzo_modo.py` rifatti, uguali), testing (B3, prove 002 e 005),
  maintainability (B3: "righe" che conta chiavi), cross-cutting (testo contro dati e orari: B1, B2); api-contract,
  design, performance, state-machines, simplification: niente da applicare (script di 31 righe, nessuna interfaccia).
- Step 4.7 (QA esplorativa, superficie "functional", 5 minuti): charter e catture in `/tmp/rev27.WI1X/qa/`: 001 uscita
  rifatta uguale (pass), 002 chiave duplicata (fail → B3), 003 file nuovo vuoto ("solo vecchie 1": pass), 004 repo
  marcato "(fork)" (contato come diverso: pass), 005 `-1` nel vecchio (fail → B3). `materialize`: verdetto "fail" per
  002 e 005, casi latenti (non presenti nei dati).
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; rubrica difensiva sullo script: codifica
  dei file (Python 3 con UTF-8), campo `file` con ":" nel percorso (preso solo il primo pezzo: giusto), errore 422 scritto
  come 0 (non verificabile dai file: scritto sopra); nessun rilievo oltre B1-B3.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: registri `gstack-review-log` scritti: review `issues_found` (3 bassi), `completed:false` (specialisti non
  indipendenti); edge-case `in-host`.

Pre-Landing Review: 3 issues (0 critical, 3 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:129 — dati nuovi e riga awk di §3-ter non salvati
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:133 — "cambiano solo i totali": cambia anche un file in 2 ricerche
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.py:10 — chiavi duplicate e -1 nel file vecchio non segnalati (casi assenti nei dati)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
