# Revisione gstack, giro 5: correzioni del giro 4 sul contratto ISA v2 (19/12/2026)

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
`sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `references/blocker-gate.md`,
`references/secondary-flows.md`, `references/specialist-dispatch.md`, `checklist.md`, i checklist degli specialisti,
`qa/sections/exploratory.md`, `qa/sections/scope.md`, `qa/sections/system-functional.md`). Revisore: un'istanza di Claude
lanciata come revisore gstack. Non è il revisore esterno (sottoskill non usata, come chiesto).

Da rivedere: commit `7c73319` (`git diff b6304ae..7c73319`, 4 file, +131 −2), che corregge i 3 BASSO del giro 4
(`21-review-isa-v2-giro4.md`: B1, B2, B3; il revisore esterno del giro 4 non aveva rilievi). Domande: ogni rilievo è
corretto bene (o il motivo per non farlo è scritto)? Il commento cambiato in `lab/rtl-fpga/n4-memoria/a2/rf_2w4r_lvt.v`
lascia il circuito uguale?

Non ho modificato file del repo: ho scritto solo questo file. Nella cartella `gstack/` c'è un file non tracciato,
`revisore-esterno-isa-v2-giro5.md` (di un altro revisore): non l'ho letto, per restare indipendente.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.** In termini gstack: `Pre-Landing Review: No issues found.`

I tre rilievi del giro 4 sono chiusi: B1 con un motivo scritto, B2 e B3 corretti. Il circuito non cambia: ho rifatto la
sintesi su una copia e tutti i 6 file `.stat` (e `a2-sintesi.txt`) sono uguali byte per byte a quelli nel repo. Restano
quattro osservazioni senza voto (sotto): nessuna è un errore serio provato.

## Rilievi del giro 4: come sono stati corretti

| Rilievo del giro 4 | Correzione in `7c73319` | Controllo (con la prova) | Esito |
| --- | --- | --- | --- |
| B1: `BANCO-DIVISO.md` r. 104 (riga 2 della tabella) riassume il B4 esterno del giro 2 con `isa` = 2 "per lo scambio sovrapposto" | Riga non toccata; motivo scritto nella r. 106 (riga del giro 4): "La riga 2 resta com'è perché riporta il rilievo di allora: la lettura giusta è nella riga 3" | `sed -n 105p docs/rtl-fpga/n4-memoria/BANCO-DIVISO.md`: la riga 3 dice "`isa` = 2 era della regola degli ingressi nel giro di N Vcycle, non dello scambio sovrapposto", che è la lettura giusta (`PIANO-v4.md` r. 396: "Il cambio alza la versione (campo `isa` = 2 ...)" nella riga della regola degli ingressi; "ISA v2 ... prende il numero dopo" per lo scambio sovrapposto). `CLAUDE.md`: "I medi e i bassi provati si correggono o si scrivono con il motivo": il motivo c'è | chiuso (vedi osservazione O1) |
| B2: non scritto se `PIANO-v4.md` r. 396 è stata passata al coordinatore | Riga 3 della tabella (r. 105) completata: "`PIANO-v4.md` r. 396, che dice ancora `isa` = 2, passata al coordinatore" | `sed -n 396p docs/rtl-fpga/PIANO-v4.md \| grep -o "campo \`isa\` = 2[^;]*"` → "campo `isa` = 2: ISA.md r. 5 e r. 175, ..." (quindi "dice ancora `isa` = 2" è vero). L'invio al coordinatore non si vede dai file (vedi O3) | chiuso |
| B3: commento di `a2/rf_2w4r_lvt.v` r. 1 senza "v1" | "come nel contratto v1 (ISA.md v1 §1 e §4 r. 122-123)" | `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md` (v1, uguale a `9321112` e a quella di `0ca8135`, il commit della prova A2 del 18/12): §1 a r. 30, r. 34 "R = 2.048 ... 16 bit `V[r]` e un riporto di 1 bit `C[r]`" (= 17 bit); §4 a r. 113, r. 123 "Un core riceve al più un messaggio per ciclo (una porta di scrittura dalla rete, oltre a quella della pipeline)" (= 2 scritture). Il commento ora dice giusto che il banco è "come nel contratto v1" | corretto (vedi O2 sul numero di riga) |

Riga nuova del registro (`BANCO-DIVISO.md` r. 106, giro 4): conteggi uguali ai due rapporti (gstack PULITO 0/0/0/3 BASSO,
`21-review-isa-v2-giro4.md` "CRITICO 0, ALTO 0, MEDIO 0, BASSO 3"; esterno "PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO)",
`revisore-esterno-isa-v2-giro4.md` r. 5); le tre descrizioni corrispondono a B1, B2, B3. Vero.

## Il commento non cambia il circuito

| Controllo | Comando | Risultato |
| --- | --- | --- |
| Cosa cambia nel sorgente | `git diff -U0 b6304ae..7c73319 -- lab/ \| grep -c '^[-+][^-+]'` | 2 righe (una tolta, una messa): solo la r. 1, che comincia con `//` e finisce prima del ritorno a capo (nessun `\` finale, nessun `/*`) |
| Sintesi rifatta sul sorgente nuovo | `cp -r lab/rtl-fpga/n4-memoria/a2 /tmp/rev5-isa/a2` e `A2=/tmp/rev5-isa/lavoro bash /tmp/rev5-isa/a2/sintesi_a2.sh` (Yosys 0.72 WASM, `/home/claude/strumenti/venv-yosys`; copia, non il repo) | uscita 0, 1 min 22 s; `head -1 /tmp/rev5-isa/lavoro/rf_2w4r_lvt.v` mostra il commento nuovo ("come nel contratto v1 ...") |
| Confronto con i risultati nel repo | `cmp` fra `risultati/` del repo (copiati prima della corsa in `/tmp/rev5-isa/riferimento/`) e `risultati/` della copia | `UGUALE` per `a2-rf_1w4r.stat`, `a2-rf_2w4r_diviso.stat`, `a2-rf_2w4r_lvt.stat`, `a2-rf_2w4r_lvt_array.stat`, `a2-rf_2w4r_lvt_xor.stat`, `a2-rf_2w4r_lvt_xor_m8.stat`, `a2-sintesi.txt`. sha256 di `a2-rf_2w4r_lvt.stat`: `4cc7cfc06f271b41...` nei due |
| I `.stat` del repo vengono dal sorgente vecchio | `git log -- lab/rtl-fpga/n4-memoria/a2/risultati/a2-rf_2w4r_lvt.stat` | ultimo commit `0ca8135` (18/12), prima del cambio del commento: sorgente vecchio e sorgente nuovo danno lo stesso `.stat` |
| Impronte del file scritte da qualche parte | `grep -rn "sha256\|sha1\|md5\|impronta" lab/rtl-fpga/n4-memoria docs/rtl-fpga/n4-memoria` (senza `gstack/`) | nessuna impronta di `rf_2w4r_lvt.v`: niente da rifare |

## Osservazioni senza voto (non sono errori seri provati)

| # | Dove | Osservazione |
| --- | --- | --- |
| O1 | `BANCO-DIVISO.md` r. 106 | "riporta il rilievo di allora" va letto come "è il registro com'era scritto allora": il B4 originale (`revisore-esterno-isa-v2-giro2.md` r. 77-82) dava `isa` = 2 alla regola del giro e "ISA v2" allo scambio sovrapposto, quindi la riga 2 non lo riassume bene. Il lettore però è avvisato ("la lettura giusta è nella riga 3") e il contratto è giusto. Se si vuole, "riporta la lettura sbagliata di allora" è più chiaro. |
| O2 | `a2/rf_2w4r_lvt.v` r. 1 | Nella v1 la regola delle 2 scritture sta a r. 123-124 (r. 122 è la fine della regola sui collegamenti: "ciclo sono un errore (il compilatore, T3 passo 6, ...)"). "r. 122-123" c'era già il 18/12 (`0ca8135`, stessa v1), il giro 4 l'aveva visto e non contato, e la riga con la regola (123) è dentro l'intervallo. Lo stesso "r. 122-123" è in `PIANO-A4-A2.md` r. 46, già passato ai giri di prima. Correzione facoltativa: "r. 123-124". |
| O3 | `BANCO-DIVISO.md` r. 105 ("passata al coordinatore") | Non verificabile dai file del repo. Nel thread (letto in sola lettura, messaggi dalle 07:40 alle 09:01) non ho visto un messaggio al coordinatore, ma un messaggio al coordinatore può non comparire lì. Chi ha fatto il lavoro deve essere sicuro di averlo mandato (o di mandarlo) prima di chiudere. |
| O4 | `gstack/revisore-esterno-isa-v2-giro4.md` r. 23-24 | Il rapporto del revisore esterno dice "r. 122: Un core riceve al più ..."; nella v1 la frase è a r. 123 (vedi O2). È il registro di un altro revisore e la sua conclusione (la citazione "v1" serve) resta vera: non va corretto. |

Ricerca laterale (stessa classe dei rilievi del giro 4) fuori dal diff: `grep -rnE "ISA|contratto|§" lab/rtl-fpga/n4-memoria`
(file `.v`, `.sv`, `.sh`, `.py`, `.md`). Righe che parlano del contratto: `a2/rf_1w4r.v` r. 1 (§1, uguale in v1 e v2),
`a2/rf_2w4r_diviso.v` r. 1-2 ("chiede una regola nuova nel contratto": descrizione della prova del 18/12, vera),
`a2/tb_equivalenza.sv` r. 3 ("mai lo stesso registro dalle due porte nello stesso ciclo": vero in v1 e ancora di più in
v2), `banco-diviso/*` (già scritti per la v2), `banco-diviso/registri_divisi.py` r. 16 ("ISA §2 punto 5": §2 uguale in
v1 e v2, controllato con `awk` sulle due versioni). Nessuna altra citazione da correggere.

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | Letto `sections/preamble.md` (`45dd687aefbf`). `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `UPGRADE_AVAILABLE 1.113.0.0 1.113.1.0`, blocchi "upgrade-flow" e "telemetry-prompt". Tutti e due chiedono `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza; un aggiornamento cambia la macchina, punto 4 di "Autorizzazione" in `CLAUDE.md`): non chiesti, niente cambiato. |
| Step 0-1 | Base: `b6304ae` (padre del commit, come chiesto; nessuna PR). Diff non vuoto (4 file). `gstack-contributor-mode detect`: `off` (nessuna PR). `gstack-review-log --start review` e `--start edge-case-audit` prima di leggere il diff. `gstack-review-precision select --diff-base b6304ae --markers --all-specialists`: `DIFF_LINES: 133`, `PR_TYPE: mixed`, `REVIEW_MODE: multi-agent`, "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.", `edgeCaseAuditMode: subagent`. `gstack-gate-diff b6304ae`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=4`. |
| Step 1.5 + plan-completion | Nessun piano legato (nessuna PR, nessun `docs/designs/`): `Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches).` Intenzione dal messaggio del commit e dal rapporto del giro 4. Scope Check: CLEAN. Intent: correggere i 3 BASSO del giro 4. Delivered: riga 4 della tabella e riga 3 completata in `BANCO-DIVISO.md`, "v1" nel commento di `rf_2w4r_lvt.v`, i due rapporti del giro 4. Plan items (dal rapporto): 3 DONE (B1 con motivo, B2, B3), 0 PARTIAL, 0 NOT DONE. Diff read: full (4 file, 4 hunk). Undeclared behavior changes: none (il cambio nel `.v` è un commento; sintesi uguale). |
| Step 2 | Lista attiva di `select` (state-data-preservation, boundaries-contracts, enum-callers-sideways, concurrency-safety, gate-integrity, approval-classes-repairs, calibration) e `checklist.md`. `gstack-approval-classes check --base b6304ae`: non controllato (`APPROVAL_SOURCE_UNAVAILABLE`: vuole `origin/<base>`); il diff non tocca `.gstack/`. |
| Step 2.5 | Nessuna PR, nessun commento di bot. |
| Step 3 | Letto tutto il diff e i file intorno: `BANCO-DIVISO.md` r. 98-106, `revisore-esterno-isa-v2-giro2.md` r. 70-90, `ISA.md` v1 (`dbf4e7d`, `9321112`, `0ca8135`) r. 1-12, 30-36, 113-124 e titoli, `ISA.md` v2 r. 127 e 137, `PIANO-v4.md` r. 396, `a2/sintesi_a2.sh`, `a2/rf_2w4r_diviso.v` r. 1-3. File non tracciato: solo il rapporto di un altro revisore (non letto). |
| Step 3.4-3.5 | Nessun file `VERSION` (coda delle versioni non applicabile). Gate scan: nessun test o CI cambiato. `gstack-banned-terms check`: `none` (nessuna lista). Slop scan: `slop:diff` non c'è nel repo. |
| Step 3.6 | `gstack-learnings-search`: nessuna voce. `cross_project_learnings` non impostato: la domanda vuole `AskUserQuestion`, non fatta, niente cambiato. Aside: assente; ricerca sul web non servita (tutte le fonti sono nel repo). |
| Step 4 | Due passate della lista su diff e fuori dal diff (ricerca laterale sopra). Categorie di Pass 1 (SQL, concorrenza, LLM, shell, enum, gate): non applicabili a testi e a un commento Verilog, tranne Gate Integrity (nessun gate toccato). QA: letti `qa/sections/exploratory.md`, `scope.md` e `system-functional.md`; superficie scelta: funzionale, un solo contratto (il circuito sintetizzato non cambia); sonda: la sintesi su copia con lo script del repo, confrontata con `cmp` (tabella sopra). Non ho usato `gstack-qa-evidence`/`gstack-qa-deadline`: le prove sono i comandi scritti sopra, con il loro risultato. Documenti vecchi: nessun `.md` in radice toccato; nessun `TODOS.md`. Segreti nel diff: `grep -inE "api[_-]?key\|token\|secret\|password\|ghp_\|sk-\|AKIA\|BEGIN .*PRIVATE"`: una sola riga, il testo del rapporto del giro 4 che riporta lo stesso comando; nessun segreto. |
| Step 4.5 (specialisti) | Lo strumento per i sottoagenti qui non c'è: ho letto i checklist e li ho applicati io. *maintainability* (commenti vecchi: il commento ora dice "v1", vero → O2 solo osservazione); *cross-cutting* (coerenza fra `BANCO-DIVISO.md`, rapporti, `PIANO-v4.md`, `ISA.md` v1/v2 → O1, O3, O4); *api-contract* (numero `isa` e nomi: invariati); *testing* (nessun test cambiato; la sintesi rifatta fa da prova); *security* (nessun segreto); *performance*, *data-migration*, *design*, *state-machines*, *simplification*: niente codice che cambia comportamento, non applicabili. `SPECIALIST REVIEW: 0 findings (0 critical, 0 informational)`. `gstack-specialist-stats`: nessuno specialista escluso per il tasso. |
| Step 4.8 (casi limite) | `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Revisore esterno di gstack non usato, come chiesto. `EDGE-CASE AUDIT (inline): NO FINDINGS` (casi guardati: commento `//` con caratteri non ASCII `§` già presenti prima; un `\` finale avrebbe unito la riga dopo al commento: non c'è; Yosys WASM che vede solo la sua cartella: lo script copia i sorgenti in `$A2`, la corsa è andata a buon fine con uscita 0; `.stat` scritti dallo script e non copiati da vecchi: lo script cancella `$t.stat` prima e si ferma se manca `design hierarchy`). Revisione strutturata Codex: non fatta (`not_installed`, e diff < 200 righe). |
| Step 5 | Revisione in sola lettura: nessuna correzione. `gstack-review-read`: nessun rilievo saltato per questi file. |
| Step 5.8 | `gstack-review-log` per `review` e `edge-case-audit` con i token presi all'inizio: `status: clean`, 0 rilievi, `completed:false` per `review` (specialisti non lanciati come sottoagenti, applicati da me). |

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).
