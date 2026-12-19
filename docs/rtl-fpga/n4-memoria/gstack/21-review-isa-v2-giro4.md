# Revisione gstack, giro 4: correzioni del giro 3 sul contratto ISA v2 (19/12/2026)

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
`sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `references/blocker-gate.md`,
`references/secondary-flows.md`, `references/specialist-dispatch.md`, lista attiva stampata da
`gstack-review-precision select`). Revisore: un'istanza di Claude lanciata come revisore gstack. Non è il revisore
esterno (sottoskill non usata, come chiesto).

Da rivedere: commit `b6304ae` (`git diff bbf1b28..b6304ae`, 6 file, +131 −5), che corregge i rilievi del giro 3
(`20-review-isa-v2-giro3.md`: B1, B2; `revisore-esterno-isa-v2-giro3.md`: MEDIO 1, BASSO 1). Domande: ogni rilievo è
corretto bene (o il motivo per non farlo è scritto)? Le righe nuove sono vere?

Non ho modificato file del repo: ho scritto solo questo file. Nella cartella c'è un file non tracciato,
`gstack/revisore-esterno-isa-v2-giro4.md` (di un altro revisore): non l'ho letto, per restare indipendente.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 3.** In termini gstack: `Pre-Landing Review: 3 issues
(0 critical, 3 informational)`.

Le righe nuove sono vere: la nota sul numero di versione in `ISA.md` §9 ora riporta bene `PIANO-v4.md` r. 396 e
`CONTROLLO.md` (D4), e le due citazioni con "v1" puntano alle righe giuste della v1. Restano tre difetti piccoli, tutti
di registro o di citazione, nessuno nel contratto: una parte del rilievo B1 del giro 3 non corretta né motivata (B1), il
seguito proposto dal MEDIO del revisore esterno non scritto (B2), e una citazione v1 senza "v1" in un file di prova di N4
fuori da `docs/` (B3).

## Righe nuove: controllo

| Riga nuova | Controllo (con la prova) | Esito |
| --- | --- | --- |
| `ISA.md` r. 218: "`PIANO-v4.md` r. 396 dava `isa` = 2 alla regola degli ingressi nel giro di N Vcycle" | `git show b6304ae:docs/rtl-fpga/PIANO-v4.md \| sed -n 396p`: la riga è quella della tabella "Regola nell'ISA: con il giro di N Vcycle gli ingressi restano quelli dell'ultimo ciclo scritto ..." e dice "Il cambio alza la versione (campo `isa` = 2: ...)" | vero |
| "(non ancora scritta qui)" | `grep -n "giro\|N Vcycle\|ingresso non scritto" docs/rtl-fpga/contratti/ISA.md`: solo r. 161 "Un ingresso non scritto per un ciclo è un errore." (la regola vecchia), r. 8 e r. 78 (altro), r. 218 (la nota). La regola nuova non c'è | vero |
| "e "il numero dopo" allo scambio sovrapposto" | stessa r. 396: "nel piano "ISA v2" resta il nome dell'ISA dello scambio sovrapposto, che quando arriva prende il numero dopo" | vero |
| "che `PIANO-v4.md` e `controllo-piano/CONTROLLO.md` (D4) chiamano "ISA v2"" | `grep -n "ISA v2" docs/rtl-fpga/PIANO-v4.md`: r. 287, 292, 298, 312-313, 322, 399, 505-506, 653 (tutte sullo scambio sovrapposto). `grep -n "D4\|ISA v2" docs/rtl-fpga/controllo-piano/CONTROLLO.md`: r. 165 ("quando scrivere l'ISA v2 dello scambio sovrapposto ... (D4)"), r. 208, r. 361 (riga D4 della tabella) | vero |
| "Ora `isa` = 2 è il banco diviso: la regola degli ingressi prende `isa` = 3 e lo scambio sovrapposto il numero dopo" | `ISA.md` r. 1 ("versione 2 (19/12/2026)") e §8 ("`isa` (= 2; ...)"). Lo spostamento di uno tiene l'ordine che il piano dava (regola degli ingressi prima, scambio sovrapposto "il numero dopo"); non è una scelta nuova | vero |
| `N4-MEMORIA.md` r. 310: "con le 2 scritture di `ISA.md` v1 §4" | `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md \| sed -n 123p`: "Un core riceve al più un messaggio per ciclo (una porta di scrittura dalla rete, oltre a quella della pipeline)": nella v1 le due scritture vanno nello stesso banco, e con un clock solo, nelle forme provate, 8 BRAM (`RISULTATI-A4-A2.md`) | vero |
| `PIANO-A4-A2.md` r. 46: "(`ISA.md` v1 §4, r. 122-123; nella v2 la regola è cambiata)" | v1 (`dbf4e7d` e `9321112`, uguali): "## 4." a r. 113, la frase citata a r. 123 (r. 122 è la fine del punto prima: la riga in più c'era già nella citazione del 18/12, non la conto). v2 r. 122-123: "ogni scrittura con abilitazione ...", "`NOP #n`: ..." (altro), quindi "v1" serve. "La regola è cambiata": la frase citata è ancora nella v2 (r. 137), ma la v2 aggiunge r. 140 ("Un `SEND` scrive solo nella parte della rete ... Le due porte di scrittura vanno così in due memorie diverse"), che cambia come vanno le due scritture: è la stessa formula di `RISULTATI-A4-A2.md` r. 64, già passata ai giri di prima. Non la conto | vero |
| `BANCO-DIVISO.md` r. 105 (riga del giro 3) | conteggi uguali ai due rapporti: gstack PULITO 0/0/0/2 BASSO; esterno PULITO 0/0/1 MEDIO/1 BASSO; descrizioni giuste. Ma la colonna "Corretti" non copre tutto: vedi B1 e B2 | vedi B1, B2 |

## Rilievi del giro 3: come sono stati corretti

| Rilievo | Correzione in `b6304ae` | Esito |
| --- | --- | --- |
| gstack B1 / esterno MEDIO 1 (nota in `ISA.md` §9) | nota riscritta, r. 218-221 | corretto (tabella sopra) |
| gstack B1, seconda parte ("stessa cosa nella riga 104" di `BANCO-DIVISO.md`) | non toccata, nessun motivo scritto | **non corretto: B1** |
| esterno MEDIO 1, seconda parte ("passare la riga 396 al coordinatore insieme alle altre citazioni") | non scritto da nessuna parte | **non scritto: B2** |
| gstack B2 (`PIANO-A4-A2.md` r. 45-46 senza "v1") | "`ISA.md` v1 §4, r. 122-123; nella v2 la regola è cambiata" | corretto |
| esterno BASSO 1 (`N4-MEMORIA.md` r. 310 senza "v1") | "`ISA.md` v1 §4" | corretto |

## Rilievi del giro 4

| # | Voto | Dove | Rilievo | Prova |
| --- | --- | --- | --- | --- |
| B1 | BASSO | `BANCO-DIVISO.md` r. 104 | Il riassunto del B4 del revisore esterno del giro 2 dice ancora "`isa` = 2 già previsto da `PIANO-v4.md` per lo scambio sovrapposto". È lo stesso errore che il giro 3 ha trovato nella nota di `ISA.md`: il B4 originale diceva che `isa` = 2 era della regola del giro e "ISA v2" il nome dello scambio sovrapposto. Il giro 3 (gstack B1) chiedeva di correggere anche questa riga ("stessa cosa nella riga 104"); il commit non la tocca e la r. 105 non dice perché. È una tabella di registro, il contratto è giusto: per questo BASSO. Correzione: "`isa` = 2 già dato da `PIANO-v4.md` alla regola degli ingressi, "ISA v2" nome dello scambio sovrapposto", oppure scrivere in r. 105 perché la riga resta com'è. | `sed -n 104p docs/rtl-fpga/n4-memoria/BANCO-DIVISO.md \| grep -o "\`isa\` = 2 già previsto[^)]*"` → "`isa` = 2 già previsto da `PIANO-v4.md` per lo scambio sovrapposto". `gstack/revisore-esterno-isa-v2-giro2.md` r. 78-82: "`PIANO-v4.md` r. 396 dice che la regola del giro "corri da solo" "alza la versione (campo `isa` = 2 …)" ... chiamano "ISA v2" lo scambio sovrapposto". `gstack/20-review-isa-v2-giro3.md`, riga B1: "Stesso errore nel riassunto di B4 in `BANCO-DIVISO.md` r. 104 ... stessa cosa nella riga 104". `git diff bbf1b28..b6304ae -- docs/rtl-fpga/n4-memoria/BANCO-DIVISO.md`: solo una riga aggiunta (105), la 104 non cambia |
| B2 | BASSO | `BANCO-DIVISO.md` r. 105; `PIANO-v4.md` r. 396 (file di un altro thread) | Il MEDIO del revisore esterno del giro 3 proponeva anche di "passare la riga 396 al coordinatore insieme alle altre citazioni". `PIANO-v4.md` r. 396 dice ancora `isa` = 2 per la regola degli ingressi, lo stesso numero che oggi ha il banco diviso. La colonna "Corretti" della r. 105 non dice né che è stato passato né perché no (per i giri 1 e 2 sì: r. 103-104, "passati al coordinatore"). Regola di `CLAUDE.md`: "I medi e i bassi provati si correggono o si scrivono con il motivo". Il danno è piccolo, perché la regola la cambia il padrone dell'ISA (r. 396), che legge la nota di `ISA.md` §9: per questo BASSO. Correzione: aggiungere in r. 105 "`PIANO-v4.md` r. 396 passata al coordinatore" (dopo averlo fatto) o il motivo. | `grep -n "coordinatore" docs/rtl-fpga/n4-memoria/BANCO-DIVISO.md`: r. 103 e 104, non r. 105. `git show b6304ae:docs/rtl-fpga/PIANO-v4.md \| sed -n 396p \| grep -o "campo \`isa\` = 2[^;]*"` → "campo `isa` = 2: ISA.md r. 5 e r. 175, ...". `gstack/revisore-esterno-isa-v2-giro3.md`, MEDIO 1, ultima frase della correzione proposta |
| B3 | BASSO | `lab/rtl-fpga/n4-memoria/a2/rf_2w4r_lvt.v` r. 1 (fuori da `docs/`, ma è un file di N4; trovato con la ricerca laterale che la skill chiede) | Commento: "banco dei registri del core FNX-W come nel contratto (ISA.md §1 e §4 r. 122-123)". Nella v2 r. 122-123 parlano dell'abilitazione delle scritture di memoria e di `NOP #n`, e il banco con 2 scritture nello stesso banco non è più "come nel contratto". Stessa classe di B2 del giro 3. È il sorgente della prova A2 del 18/12, quindi il danno è piccolo: BASSO. Correzione: "come nel contratto v1 (`ISA.md` v1 §1 e §4 r. 123)". Se un'impronta del file è scritta nei risultati, va rifatta (non l'ho controllato: non serve per il rilievo). | `sed -n 1p lab/rtl-fpga/n4-memoria/a2/rf_2w4r_lvt.v` → "// N4, prova A2: banco dei registri del core FNX-W come nel contratto (ISA.md §1 e §4 r. 122-123): 2.048 registri da". `sed -n 122,123p docs/rtl-fpga/contratti/ISA.md` → "  ogni scrittura con abilitazione (tutte le `memw` di FNX-IR hanno un'abilitazione).", "- `NOP #n`: un'attesa lunga occupa una sola parola di programma ...". `grep -rnE "ISA\.md[^\|]{0,15}(r\.\|§)" lab/rtl-fpga/n4-memoria`: solo questa riga e `rf_1w4r.v` r. 1 ("ISA.md §1: 2.048 registri, V 16 bit + C 1 bit = 17 bit", vero anche nella v2) |

Nessun rilievo CRITICO, ALTO o MEDIO.

Ricerca delle citazioni di `ISA.md` senza "v1" nei file di `docs/rtl-fpga/n4-memoria/` (non `gstack/`): fatta con
`grep -rn "ISA\.md\|ISA §\|ISA v1\|ISA v2\|contratto ISA\|isa\.csv"` (tutte le citazioni, non solo quelle con "r."),
poi ogni riga confrontata con la v1 (`git show dbf4e7d:...`) e la v2. Righe con numero di riga: `N4-MEMORIA.md` r. 51 e
147 ("v1 r. 38-40, v2 r. 49-51"), `PIANO-A4-A2.md` r. 46, `RISULTATI-A4-A2.md` r. 64, 114, 120 (tutte con "v1"), e
`RISULTATI-A4-A2.md` r. 148 e `BANCO-DIVISO.md` r. 105 (registri delle revisioni: dicono cosa si è corretto, non le conto).
Righe con solo il paragrafo e senza "v1": `N4-MEMORIA.md` r. 13 (1 URAM = 16.384 parole: v1 r. 35, v2 r. 46, uguale),
r. 148 (`ISA.md` §7, campo in più pezzi: v1 r. 161, v2 r. 180, uguale), `RISULTATI-A4-A2.md` r. 62 (17 bit: uguale),
r. 122 (raccomandazione del 18/12 "cambia il contratto `ISA.md` §4": è ciò che poi è successo), `BANCO-DIVISO.md` r. 3
(titolo della card di Mirco). Nessuna di queste è sbagliata con la v2. Nessuna altra citazione da correggere in
`docs/rtl-fpga/n4-memoria/`.

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | `gstack-skill-load preamble`: già caricato (`45dd687aefbf`), letto `sections/preamble.md`. `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `UPGRADE_AVAILABLE 1.113.0.0 1.113.1.0`. Aggiornamento e domanda sulla telemetria chiedono `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza; un aggiornamento cambia la macchina, punto 4 di "Autorizzazione"): non chiesti, niente cambiato. |
| Step 0-1 | Base: `bbf1b28` (padre del commit; nessuna PR: `gh pr view` non disponibile). Diff non vuoto. `gstack-contributor-mode detect`: `off`. `gstack-review-log --start review` e `--start edge-case-audit` prima di leggere il diff. `gstack-review-precision select --markers`: `DIFF_LINES: 136`, `PR_TYPE: docs-only`; con `--all-specialists`: `REVIEW_MODE: multi-agent`, "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.", `edgeCaseAuditMode: subagent`. `gstack-gate-diff bbf1b28`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 ... unmatched=6`. |
| Step 1.5 + plan-completion | Nessun piano legato (nessuna PR, nessun file `docs/designs/`): intenzione dal messaggio del commit e dai due rapporti del giro 3. Scope Check: CLEAN. Intent: correggere i rilievi del giro 3. Delivered: nota riscritta in `ISA.md` §9, "v1" in `N4-MEMORIA.md` r. 310 e `PIANO-A4-A2.md` r. 46, riga 105 della tabella, i due rapporti. Plan items (dai rapporti): 3 DONE, 2 NOT DONE (B1, B2 sopra), 0 PARTIAL. Diff read: full (6 file). Undeclared behavior changes: none (solo testi). |
| Step 2 | Lista attiva di `select` (gate, classi di approvazione, shell, forced-critical, completezza, CI, convenzioni, casi limite in linea, calibrazione). `gstack-approval-classes check --base bbf1b28`: non controllato (`APPROVAL_SOURCE_UNAVAILABLE`: vuole `origin/<base>`); il diff non tocca `.gstack/`. |
| Step 2.5 | Nessuna PR, nessun commento di bot. |
| Step 3 | Letto tutto il diff, `ISA.md` (v2) r. 1-12, 28-36, 122-145, 155-195, 200-223, `ISA.md` v1 (`dbf4e7d`, `9321112`) r. 113-128 e i titoli, `PIANO-v4.md` r. 385-399 e le righe con "ISA v2", `CONTROLLO.md` r. 165, 208, 361, i due rapporti del giro 3, `revisore-esterno-isa-v2-giro2.md` r. 77-85. File non tracciato: solo il rapporto di un altro revisore (non letto, vedi in cima). |
| Step 3.4-3.5 | Nessun file VERSION (coda delle versioni non applicabile). Gate scan: nessuna modifica a test o CI (`Gate edits` sotto). `gstack-banned-terms check`: nessuna lista. Slop scan: non c'è nel repo. |
| Step 3.6 | `gstack-learnings-search`: nessuna voce. Aside: assente; ricerca sul web non servita (tutte le fonti sono nel repo). |
| Step 4 | Due passate della lista sul diff e fuori dal diff. QA: letti `qa/sections/exploratory.md` e `qa/sections/scope.md`; superficie scelta: nessuna (il commit cambia solo testi, né browser né programma da far girare), quindi niente charter né sonde con `gstack-qa-evidence`; le prove sono i comandi `git show` / `sed` / `grep` delle tabelle. Ricerca laterale per ogni tipo di rilievo: riassunti del B4 del giro 2 nei registri (→ B1); seguiti delle correzioni proposte che passano ad altri thread (→ B2); citazioni di `ISA.md` per riga o paragrafo in `docs/rtl-fpga/n4-memoria/` e in `lab/rtl-fpga/n4-memoria/` (→ B3). Documenti vecchi: nessun `.md` in radice toccato dal cambio; nessun `TODOS.md`. Segreti nel diff: `grep -iE "api[_-]?key\|token\|secret\|password\|ghp_\|sk-\|AKIA"`: niente. |
| Step 4.5 (specialisti) | Lo strumento per i sottoagenti qui non c'è: ho letto le regole e le ho applicate io. *api-contract* (numero `isa` e nome "ISA v2": nota giusta); *cross-cutting* (coerenza fra `ISA.md`, `BANCO-DIVISO.md`, `PIANO-v4.md`, `CONTROLLO.md`: → B1, B2); *maintainability* (riferimenti vecchi: → B3); *testing* (nessuno script cambiato); *security* (nessun segreto, solo testi); *performance*, *data-migration*, *design*, *state-machines*, *simplification*: niente codice, non applicabili. `SPECIALIST REVIEW: 3 findings (0 critical, 3 informational)`. |
| Step 4.8 (casi limite) | `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Revisore esterno di gstack non usato, come chiesto. `EDGE-CASE AUDIT (inline):` numero di riga 396 di `PIANO-v4.md` stabile a `b6304ae` (il commit non tocca il file); ordine dei numeri di versione futuri dedotto dal piano, non scelto; "r. 122-123" contro r. 123 (già nel testo del 18/12, non contato). Nessun rilievo nuovo oltre a B1-B3. |
| Step 5 | Revisione in sola lettura: nessuna correzione. I tre rilievi restano per chi ha fatto il lavoro. `gstack-review-read`: nessun rilievo saltato per questi file. |
| Step 5.8 | `gstack-review-log`: `status: issues_found`, 0 critici, 3 informativi, `completed:false` (specialisti e casi limite non lanciati come sottoagenti); `edge-case-audit` in linea: `clean` (nessun rilievo nuovo). |

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).
