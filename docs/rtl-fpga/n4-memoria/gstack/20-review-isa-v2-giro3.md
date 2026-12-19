# Revisione gstack, giro 3: correzioni del giro 2 sul contratto ISA v2 (19/12/2026)

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
`sections/review-army.md`, `sections/edge-case-audit.md`, `checklist.md`, `references/blocker-gate.md`,
`references/secondary-flows.md`, i checklist degli specialisti, lista attiva stampata da `gstack-review-precision select`).
Revisore: un'istanza di Claude lanciata come revisore gstack. Non è il revisore esterno (sottoskill non usata, come
chiesto).

Da rivedere: commit `bbf1b28` (`git diff e929807..bbf1b28`, 6 file, +221 −11), che corregge i rilievi BASSO del giro 2
(`19-review-isa-v2-giro2.md`: B1, B2; `revisore-esterno-isa-v2-giro2.md`: B1-B4). Domande: ogni rilievo è corretto
bene (o il motivo per non farlo è scritto)? Le correzioni sono vere e non portano errori?

Non ho modificato file del repo: ho scritto solo questo file.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.** In termini gstack: `Pre-Landing Review: 2 issues
(0 critical, 2 informational)`. Registro gstack segnato `completed:false` solo perché i 10 specialisti e il controllo
dei casi limite non sono partiti come sottoagenti (qui non c'è lo strumento): li ho applicati io, vedi la tabella dei
passi.

Tutti i rilievi del giro 2 sono corretti nei file di N4, e per i file di altri thread il motivo è scritto
(`BANCO-DIVISO.md` r. 104: "passate al coordinatore"). Due difetti piccoli: la nota nuova sul numero di versione
riporta male una delle due fonti che cita (B1), e la ricerca laterale del giro 2 aveva mancato una citazione per numero
di riga di `ISA.md` in un file di N4 (B2).

## Rilievi del giro 2: come sono stati corretti

| Rilievo | Correzione in `bbf1b28` | Controllo (con la prova) | Esito |
| --- | --- | --- | --- |
| gstack B1 / esterno B1 (righe di `ISA.md` spostate in `N4-MEMORIA.md` r. 51 e 147) | "`ISA.md` v1 r. 38-40, v2 r. 49-51" | `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md \| sed -n 38,40p`: "- R, W, P, L, NX, NY, F ... tetti", "W ≤ 32.768", "Passare questi tetti". `git show bbf1b28:...ISA.md \| sed -n 49,51p`: "- R, Rn, W, P, L ... tetti", "W ≤ 32.768", "Passare questi tetti". Il commit cambia `ISA.md` r. 33-34 con 2 righe (stesso numero), quindi r. 49-51 vale anche dopo il commit (219 → 222 righe, le 3 nuove sono in fondo) | corretto |
| gstack B1, parte fuori da N4 (`CONTROLLO.md` r. 206, `luce-giro4/RISULTATO.md` r. 30, `ricorrenze.py` r. 39, `PIANO-v4.md`) | non toccati; motivo in `BANCO-DIVISO.md` r. 104: "passate al coordinatore" | `git diff --stat e929807..bbf1b28`: nessuno di quei file nel commit. Che siano stati davvero passati al coordinatore non si vede dal repo (non è un rilievo) | motivo scritto |
| gstack B2 / esterno B2 ("contratto di oggi", "`ISA.md` §4 com'è") | `RISULTATI-A4-A2.md` r. 102, 104, 127, 131 e `N4-MEMORIA.md` r. 68: "v1" | `grep -n "com'è\|contratto di oggi\|contratto com" docs/rtl-fpga/n4-memoria/*.md`: restano solo "così com'è la memoria" (`N4-MEMORIA.md` r. 41) e "com'è (`SIZE(16384)`)" (`PIANO-A4-A2.md` r. 18, `RISULTATI-A4-A2.md` r. 26), che parlano del Verilog di Parendi, non del contratto | corretto |
| esterno B3 (manca RIPORTATO sulla conferma dei revisori, `ISA.md` r. 33) | "(RIPORTATO dai loro rapporti in `n4-memoria/gstack/`: riallocazione e modello di riferimento, stesse uscite)" | la fonte c'è: `gstack/revisore-esterno-isa-v2.md` r. 20-29 (`rialloca.py`, pipeline in 0-1.791, `SEND` in 1.792-2.047, "12 Vcycle su 12 uguali" in Gemmini, "2 Vcycle su 2 uguali" nel 64 core) | corretto |
| esterno, punto aperto ("ne servirebbero 8" detto in generale) | `ISA.md` r. 142 e r. 213: "nelle forme provate" | `RISULTATI-A4-A2.md` r. 102: "tutte le forme sintetizzate usano 8 BRAM per core" | corretto |
| esterno B4 (`isa` = 2 e "ISA v2" già usati nel piano per altri cambi) | nota in `ISA.md` §9 r. 218-220: il prossimo cambio prende `isa` = 3 | la conclusione è giusta, ma la nota riporta male `PIANO-v4.md`: vedi B1 qui sotto | corretto a metà (B1) |
| tabella "Revisione" di `BANCO-DIVISO.md`, riga del giro 2 | nuova riga 104 | conteggi giusti (gstack 2 BASSO, esterno 4 BASSO, entrambi PULITO, uguali ai rapporti); la descrizione di B4 ha lo stesso errore di B1 | vedi B1 |

## Rilievi del giro 3

| # | Voto | Dove | Rilievo | Prova |
| --- | --- | --- | --- | --- |
| B1 | BASSO | `ISA.md` r. 218-220; anche `BANCO-DIVISO.md` r. 104 | La nota nuova dice: "`PIANO-v4.md` e `controllo-piano/CONTROLLO.md` (decisione D4) chiamavano "ISA v2" / `isa` = 2 lo scambio sovrapposto". Per `PIANO-v4.md` è sbagliato: lì `isa` = 2 è dato alla regola del giro "corri da solo", e lo scambio sovrapposto prende il numero dopo. È proprio il rischio che il revisore esterno aveva scritto in B4 ("la regola del giro resta fissata a `isa` = 2"), e la nota non lo nomina. Stesso errore nel riassunto di B4 in `BANCO-DIVISO.md` r. 104 ("`isa` = 2 già previsto da `PIANO-v4.md` per lo scambio sovrapposto"). La conclusione ("il prossimo cambio prende `isa` = 3") resta giusta e protegge chi legge `ISA.md`; per questo BASSO. Correzione: "`PIANO-v4.md` r. 396 dava `isa` = 2 alla regola del giro "corri da solo" e chiamava "ISA v2" lo scambio sovrapposto (anche `CONTROLLO.md`, D4); ora `isa` = 2 è il banco diviso e il prossimo cambio prende `isa` = 3"; stessa cosa nella riga 104. | `sed -n 396p docs/rtl-fpga/PIANO-v4.md`: "Il cambio alza la versione (campo `isa` = 2: ISA.md r. 5 e r. 175, ...); nel piano "ISA v2" resta il nome dell'ISA dello scambio sovrapposto, che quando arriva prende il numero dopo". `grep -n 'isa\` = 2' docs/rtl-fpga/controllo-piano/CONTROLLO.md`: nessuna riga (lì c'è solo il nome "ISA v2", r. 165 e 361: per `CONTROLLO.md` la nota è giusta) |
| B2 | BASSO | `n4-memoria/PIANO-A4-A2.md` r. 45-46 (file di N4) | Altra citazione per numero di riga di `ISA.md` della v1, senza "v1": "il contratto dice "una porta di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` §4, r. 122-123)". Nella v2 quella frase è a r. 137, e r. 122-123 parlano del predicato di `LST` e di `NOP #n`. Stessa causa di B1 del giro 2: la ricerca del giro 2 (`grep -rnoE "ISA\.md...r\. [0-9]+"`) prende solo 3 caratteri fra "ISA.md" e "r.", e "` §4, r." ne ha di più. È un piano del 18/12, scritto prima della v2, quindi il danno è piccolo. Correzione: "`ISA.md` v1 §4, r. 122-123" (o "§4" senza riga). La r. 148 di `RISULTATI-A4-A2.md` ("`ISA.md` r. 123", nella tabella delle revisioni) è il registro di cosa si è corretto il 18/12: non la conto. | `git show 9321112:docs/rtl-fpga/contratti/ISA.md \| sed -n 122,123p` (v1 al tempo del piano): r. 123 "Un core riceve al più un messaggio per ciclo (una porta di scrittura dalla rete, oltre a quella della pipeline)". `sed -n 122,123p docs/rtl-fpga/contratti/ISA.md` (v2): "Il predicato di `LST` è un operando ...", "ogni scrittura con abilitazione ...". `grep -n "oltre a quella della pipeline" docs/rtl-fpga/contratti/ISA.md`: r. 137. Ricerca più larga: `grep -rnoE "ISA\.md\`?[^\|]{0,12}r\. [0-9]+(-[0-9]+)?" docs lab` (fuori da `gstack/`) dà solo le citazioni già note più questa |

Nessun rilievo CRITICO, ALTO o MEDIO. Controllato anche: che il commit non cambi le regole del contratto (in `ISA.md`
cambiano solo r. 33-34, 142, 213 e la nota r. 218-220: §1, §2 punto 5, §4 e §8 restano uguali); che "v2 r. 49-51" e
"v1 r. 38-40" puntino ai tetti della codifica (sopra); che "nelle forme provate" e RIPORTATO abbiano la fonte nel repo;
che non ci siano file non tracciati (`git status --short`: vuoto).

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `UPGRADE_AVAILABLE 1.113.0.0 1.113.1.0`. Aggiornamento e consenso alla telemetria chiedono `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza; un aggiornamento cambia la macchina): non chiesti, niente cambiato. |
| Step 0-1 | Base: `e929807` (padre del commit). Diff non vuoto (6 file). `gstack-contributor-mode detect`: `off`. `gstack-review-log --start review` e `--start edge-case-audit` prima di leggere il diff. `gstack-review-precision select --all-specialists`: `DIFF_LINES: 232`, `PR_TYPE: docs-only`, `REVIEW_MODE: multi-agent`, 10 specialisti, `edgeCaseAuditMode: subagent`. |
| Step 1.5 + plan-completion | Nessun piano legato (nessuna PR, nessun file `docs/designs/`): intenzione dal commit e dai due rapporti del giro 2. Scope Check: CLEAN. Intent: correggere i BASSO del giro 2. Delivered: etichette "v1", RIPORTATO, "nelle forme provate", nota sul numero di versione, riga della tabella e i due rapporti. Diff read: full (6 file). Undeclared behavior changes: none (solo testi). |
| Step 2 | Lista attiva di `select` (gate, classi di approvazione, shell, forced-critical, completezza, CI, convenzioni). `gstack-approval-classes check --base claude/agenti`: nessuna classe. |
| Step 2.5 | Nessuna PR, nessun commento di bot. |
| Step 3 | Letto tutto il diff, `ISA.md` r. 1-10, 30-52, 120-142, 205-222 (v2) e le righe corrispondenti della v1 (`dbf4e7d`, `9321112`), `PIANO-v4.md` r. 396 e le righe con "ISA v2", `CONTROLLO.md` r. 165, 208, 361, `revisore-esterno-isa-v2.md` r. 18-32. Nessun file non tracciato. |
| Step 3.4-3.5 | Nessun file VERSION. `gstack-gate-diff e929807`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: nessuna lista. Slop scan: non c'è nel repo. |
| Step 3.6 | `gstack-learnings-search`: nessuna voce. Aside: assente; ricerca sul web non servita (fonti tutte nel repo). |
| Step 4 | Due passate della lista sul diff e fuori dal diff. Ricerca laterale di ogni tipo di rilievo: citazioni per numero di riga di `ISA.md` in `docs` e `lab` con un'espressione più larga di quella del giro 2 (→ B2); frasi "com'è" / "di oggi" nei file di N4 (nessuna sul contratto); usi di `isa` = 2 e "ISA v2" in `PIANO-v4.md` e `CONTROLLO.md` (→ B1). Controllo dei documenti vecchi: nessun `.md` in radice toccato dal cambio. Nessun `TODOS.md`. |
| Step 4.5 (specialisti) | Lo strumento per i sottoagenti qui non c'è: ho letto i checklist e li ho applicati io. *api-contract* (versione e numero `isa`: → B1); *cross-cutting* (coerenza fra `ISA.md`, `BANCO-DIVISO.md`, `PIANO-v4.md`, `CONTROLLO.md`: → B1; citazioni nei file di N4: → B2); *maintainability* (riferimenti vecchi: → B2); *testing* (nessuno script cambiato: niente da rifare); *security* (nessun segreto, nessun ingresso esterno, solo testi); *performance*, *data-migration*, *design*, *state-machines*, *simplification*: niente codice, non applicabili. `SPECIALIST REVIEW: 2 findings (0 critical, 2 informational)`. |
| Step 4.7 (QA) | Il commit cambia solo testi: nessuna superficie da far girare. Prove fatte: i comandi `git show` / `sed` / `grep` delle tabelle sopra. |
| Step 4.8 (casi limite) | `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Revisore esterno di gstack non usato, come chiesto. `EDGE-CASE AUDIT (inline):` numero di riga stabile dopo il commit (righe aggiunte solo in fondo), citazioni v1 in file scritti prima della v2, registri storici delle revisioni (non contati): nessun rilievo nuovo oltre a B1 e B2. |
| Step 5 | Revisione in sola lettura: nessuna correzione. I due rilievi restano per chi ha fatto il lavoro. `gstack-review-read`: nessun rilievo saltato per questi file. |
| Step 5.8 | `gstack-review-log` scritto: `status: issues_found`, 0 critici, 2 informativi, `completed:false` (specialisti e casi limite non lanciati come sottoagenti); `edge-case-audit` in linea: `clean`. |

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).
