# Revisione gstack, giro 2: correzioni del contratto ISA v2 (19/12/2026)

Skill: gstack `review` completa, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e i file che richiama: `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
`sections/review-army.md`, lista attiva stampata da `gstack-review-precision select`).
Revisore: un'istanza di Claude lanciata come revisore gstack. Non è il revisore esterno (sottoskill non usata, come
chiesto).

Da rivedere: commit `e929807` (`git diff 34f4103..e929807`, 8 file, +274 −24), che corregge i rilievi del giro 1
(`18-review-isa-v2.md`: 6 BASSO; `revisore-esterno-isa-v2.md`: 1 MEDIO, 2 BASSO). Domande: ogni rilievo è corretto
bene (o il motivo per non farlo è scritto)? Le correzioni hanno portato errori? `ISA.md`, `BANCO-DIVISO.md`,
`RISULTATI-A4-A2.md` e `N4-MEMORIA.md` dicono la stessa cosa?

Non ho modificato file del repo: ho scritto solo questo file. Prove su copie in `/tmp/rev-isa2-giro2/`.

## Esito: PULITO

Rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.** In termini gstack: `Pre-Landing Review: 2 issues
(0 critical, 2 informational)`. Registro gstack segnato `completed:false` solo perché i 10 specialisti e il controllo
dei casi limite non sono partiti come sottoagenti (qui non c'è lo strumento): li ho applicati io, vedi la tabella dei
passi.

Tutti i 9 rilievi del giro 1 sono corretti, tranne i numeri di riga in `PIANO-v4.md`, lasciati con il motivo scritto
(file di un altro thread). I numeri nuovi messi dalle correzioni tornano con i file di risultato. I due BASSO sono
dello stesso tipo di B3 e B5 del giro 1, in punti che il giro 1 non aveva elencato.

## Rilievi del giro 1: come sono stati corretti

| Rilievo | Correzione in `e929807` | Controllo (con la prova) | Esito |
| --- | --- | --- | --- |
| B1 (etichetta MISURATO su "con Rn = 256 stanno tutti i core") | `ISA.md` r. 30-35: valori vivi MISURATI; "che con Rn = 256 tutti i core stiano è STIMATO dai valori vivi", confermato dalle allocazioni vere dei revisori | `awk` sui `.tsv`: Pv > 1.024 in 3 core di Gemmini, 0 nel 64 core; Pv > 1.792: 0; Nv > 256: 0 | corretto |
| B2 / esterno BASSO 2 (costante 0 non contata) | `BANCO-DIVISO.md` r. 23-24, "Non contato", con margine "Pv + Nv + Hv al più 1.252 su 2.048" | `awk` su `c64-f8-k256.tsv`: massimo di Pv + Nv + Hv 1.252 (core 0:178); Gemmini 1.226 (core 0:28). Uguale ai margini dei due rapporti (796 e 822) | corretto |
| B3 (numeri di riga di `ISA.md` spostati) | `RISULTATI-A4-A2.md` r. 64, 114, 120: "`ISA.md` v1 r. ..." | `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md \| sed -n 123,126p`: r. 123 "una porta di scrittura dalla rete...", r. 124-125 invio e scrittura della pipeline mai in volo insieme sullo stesso registro, r. 126 "Differenza da Manticore: nessuna" | corretto; `PIANO-v4.md` r. 283 e 396 lasciati, motivo scritto in `BANCO-DIVISO.md` r. 103 (altre citazioni rimaste: rilievo B1 qui sotto) |
| B4 (cambio in cima; "la versione 1 resta aperta") | `ISA.md` r. 3 rimanda a §9; §9 in fondo (r. 207-219); r. 5-6 "è rimasta aperta ... chiusa il 19/12" | `PIANO-v4.md` r. 132-134: "scrive il cambio in fondo al file e avvisa tutti i thread aperti": cambio ora in fondo; avviso: scritto "passato al coordinatore" (r. 218-219, fuori dal repo: non verificabile qui) | corretto |
| B5 ("In breve" di `N4-MEMORIA.md` senza la decisione) | `N4-MEMORIA.md` r. 73-74: "Deciso da Mirco il 19/12: banco diviso ... Rn = 256, deciso da Claude, da rivedere ... 4 BRAM e 420 / 504" | stessi numeri di `BANCO-DIVISO.md` r. 73 e `ISA.md` §9 | corretto (le frasi "com'è" sopra restano: rilievo B2 qui sotto) |
| B6 (testi vecchi negli script) | `registri_divisi.py` r. 1-3 (Rn del contratto, conti "sta" alla metà); `vivi_b.py` r. 6 senza `--core` | `vivi_b.py --help`: "usage: vivi_b.py [-h] [--campione CAMPIONE] pkl primo", uguale al testo; `registri_divisi.py` r. 182 `mezzo = R // 2`, come dice il testo; `ast.parse` dei due file: sintassi giusta | corretto |
| Esterno MEDIO 1 (Rn = 256 senza "deciso da Claude, da rivedere" in `ISA.md`) | `ISA.md` §9 r. 211-212, con il motivo (a metà 3 core di Gemmini non stanno; la rete usa al più 133) | `grep -n "deciso da Claude" ISA.md`: r. 211. Il revisore chiedeva anche §1 (r. 44): lì c'è solo il valore, e r. 3 rimanda a §9; chi legge il contratto trova chi ha deciso | corretto |
| Esterno BASSO 1 ("con un clock solo") | `ISA.md` r. 142 e r. 213 | `RISULTATI-A4-A2.md` r. 102 "e un clock solo, tutte le forme sintetizzate usano 8 BRAM" | corretto |
| Esterno, punto aperto (il compilatore alloca troppo) | `BANCO-DIVISO.md` r. 93-95: riuso dei registri, "core 28 di Gemmini usa 1.995 registri distinti della pipeline per 1.187 valori vivi" | `gemmini16-k80.tsv`, riga `0 28`: P_pipeline 1995, Pv 1187 | aggiunto, giusto |

Numeri nuovi delle correzioni, controllati: "1.504 contro 952 in un core" (`gemmini16-k80.tsv` core 0:79: Pv 952; 1.504
dal rapporto gstack del giro 1, controllo 3); "Gemmini 1.527 e 84, 12 Vcycle; 64 core 1.246 e 133, 2 Vcycle" (rapporto
del revisore esterno, punto 2); "rete 133" (rapporto gstack, controllo 3); "3 core di Gemmini su 80" a metà
(`gemmini16-k80.txt` r. 5: "Pv > 1024: 3"). `rete_parametro.sh` rifatto su una copia: `rete-parametro.txt` uguale.

## Rilievi del giro 2

| # | Voto | Dove | Rilievo | Prova |
| --- | --- | --- | --- | --- |
| B1 | BASSO | `N4-MEMORIA.md` r. 51 e r. 147; fuori da N4: `controllo-piano/CONTROLLO.md` r. 206, `luce-giro4/RISULTATO.md` r. 30, `lab/rtl-fpga/sovrapposizione/ricorrenze.py` r. 39 | Altre citazioni per numero di riga di `ISA.md` spostate dalla v2 (stessa causa di B3 del giro 1, non elencate allora). `N4-MEMORIA.md` è un file di questo thread: "`ISA.md` r. 38-40" per i tetti di W, che ora sono a r. 49-51 (r. 38-40 oggi sono il titolo "## 1. Macchina" e la riga della macchina). Gli altri tre sono di altri thread: r. 46 (era "Caricamento (una volta)", ora "Memoria locale", che è a §2 r. 57) e r. 41 (era la latenza L, ora r. 52). Correzione: in `N4-MEMORIA.md` scrivere "v1 r. 38-40" o il numero di sezione (§1); gli altri tre passarli al coordinatore come `PIANO-v4.md`. | `git show dbf4e7d:docs/rtl-fpga/contratti/ISA.md \| sed -n '38,41p;46p'` (tetti, latenza, caricamento) contro `sed -n '38,41p;46p' ISA.md` (titolo §1, macchina, memoria locale); `grep -rnoE "ISA\.md...r\. [0-9]+"` su `docs` e `lab` |
| B2 | BASSO | `RISULTATI-A4-A2.md` r. 102-105 e r. 127-131; `N4-MEMORIA.md` r. 68-70 | Frasi che chiamano "contratto di oggi" / "`ISA.md` §4 com'è" il contratto v1, ma oggi `ISA.md` è la v2. Lette alla lettera dicono il contrario della v2: r. 102 "Con il contratto di oggi (2 scritture) e un clock solo, tutte le forme sintetizzate usano 8 BRAM", r. 104 "con `ISA.md` §4 com'è, O8 non aggiunge core", mentre `ISA.md` v2 §4 r. 140-142 dice 4 BRAM, e `BANCO-DIVISO.md` r. 73 dice 420 / 504. La decisione è scritta subito sotto (`RISULTATI-A4-A2.md` r. 132-135, `N4-MEMORIA.md` r. 73-74), quindi chi legge tutto capisce; per questo BASSO. Correzione: "contratto v1" / "`ISA.md` v1 §4" in quei punti, come è stato fatto a r. 64. | Le righe citate (`grep -n "com'è\|contratto di oggi" RISULTATI-A4-A2.md N4-MEMORIA.md`); la variante 3 della tabella A2 (r. 76) ha 2 scritture e 4 BRAM, quindi con la v2 "tutte le forme ... 8 BRAM" non vale più |

Nessun rilievo CRITICO, ALTO o MEDIO. Prima del via libera ho controllato anche: che le correzioni non cambino la
regola del contratto (le modifiche a `ISA.md` sono etichette, posto del cambio e "con un clock solo": §1, §2 punto 5,
§4 e §8 sono uguali a `34f4103` tranne r. 142); che correggere la v2 sul posto non violi la regola dei contratti
(`ISA.md` r. 7: dal primo utilizzatore ogni cambio alza la versione; la fase 3 non esiste ancora, nessuna cartella
`fase3`, e il compilatore scrive ancora `isa` = 1); che il testo di §9 dica le stesse cose di `BANCO-DIVISO.md` e di
`RISULTATI-A4-A2.md` r. 132-135 (1.792-2.047 alla rete, Rn = 256 deciso da Claude, 4 BRAM, 420 / 504, compilatore e
modelli ancora alla v1).

Non verificabile dal repo (non è un rilievo): che l'avviso ai thread e i numeri di riga di `PIANO-v4.md` siano stati
davvero passati al coordinatore (`ISA.md` r. 218-219, `BANCO-DIVISO.md` r. 103).

## Passi della skill e cosa ho fatto

| Passo della skill | Cosa ho fatto |
| --- | --- |
| Preamble | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, `UPGRADE_AVAILABLE 1.113.0.0 1.113.1.0`. Aggiornamento e consenso alla telemetria chiedono `AskUserQuestion`, che qui non c'è (sono un revisore lanciato da un'altra istanza; un aggiornamento cambia la macchina): non chiesti, niente cambiato. |
| Step 0-1 | Base: `34f4103` (padre del commit). Diff non vuoto (8 file). `gstack-contributor-mode detect`: `off`. `gstack-review-log --start review` e `--start edge-case-audit` prima di leggere il diff. `gstack-review-precision select --all-specialists`: `DIFF_LINES: 298`, `PR_TYPE: mixed`, `REVIEW_MODE: multi-agent`, 10 specialisti, `edgeCaseAuditMode: subagent`. |
| Step 1.5 + plan-completion | Nessun piano legato (nessuna PR, nessun file `docs/designs/`): intenzione dal commit e dai rapporti del giro 1. Scope Check: CLEAN (solo correzioni dei rilievi e i due rapporti; nessun cambio di regola). |
| Step 2 | Lista attiva di `select` (stato e dati, confini e contratti, enum e chiamanti, concorrenza, gate, classi di approvazione, python). `gstack-approval-classes check --base claude/agenti`: nessuna classe. |
| Step 2.5 | Nessuna PR, nessun commento di bot. |
| Step 3 | Letto tutto il diff e i file interi `ISA.md`, `BANCO-DIVISO.md`, le parti toccate di `RISULTATI-A4-A2.md` (r. 1-30, 60-150) e `N4-MEMORIA.md` (r. 1-80, 300-316), `PIANO-v4.md` r. 126-135. Nessun file non tracciato. |
| Step 3.4-3.5 | Nessun file VERSION. `gstack-gate-diff 34f4103`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. `gstack-banned-terms`: nessuna lista. Slop scan: non c'è nel repo. |
| Step 3.6 | `gstack-learnings-search`: nessuna voce. Ricerca sul web: non serviva (fonti tutte nel repo). |
| Step 4 | Due passate della lista sul diff e fuori dal diff. Ricerca laterale (sideways sweep) di ogni tipo di rilievo del giro 1: citazioni per numero di riga di `ISA.md` in tutto `docs` e `lab` (→ B1), frasi sul "contratto com'è" nei file di N4 (→ B2). Documenti vecchi: B1, B2. |
| Step 4.5 (specialisti) | Lo strumento per i sottoagenti qui non c'è: li ho applicati io. *api-contract* (il contratto: regola invariata, versione e posto del cambio giusti; citazioni → B1); *cross-cutting* (coerenza fra i 4 file → B2); *testing* (`rete_parametro.sh` rifatto, `vivi_b.py --help`); *maintainability* (testi degli script, a posto); *security* (nessun segreto, nessun ingresso esterno, solo testi); *performance*, *data-migration*, *design*, *state-machines*, *simplification*: niente codice che cambia comportamento, non applicabili. `SPECIALIST REVIEW: 2 findings (0 critical, 2 informational)`. |
| Step 4.7 (QA) | Superficie a riga di comando, prova breve: `rete_parametro.sh` su copia (uscita uguale, passa); `vivi_b.py --help` (usage uguale al testo, passa). Nessun'altra prova serve: il commit cambia solo testi. |
| Step 4.8 (casi limite) | `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Revisore esterno di gstack non usato, come chiesto. `EDGE-CASE AUDIT (inline):` versione aperta o chiusa (r. 5-8 contro §9), citazioni a v1 e v2 con lo stesso numero di riga, margine con la costante 0 (1.252 + 1 su 2.048): nessun rilievo nuovo oltre a B1 e B2. |
| Step 5 | Revisione in sola lettura: nessuna correzione. I due rilievi restano aperti per chi ha fatto il lavoro. `gstack-review-read`: nessun rilievo saltato per questi file. |
| Step 5.8 | `gstack-review-log` scritto: `status: issues_found`, 0 critici, 2 informativi, `completed:false` (specialisti e casi limite non lanciati come sottoagenti); `edge-case-audit` in linea: `clean`. |

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).

## Exploratory QA and Verification Results

| Campo | Valore |
|---|---|
| Data / ramo / revisione | 19/12/2026 / `claude/agenti` / `e929807`, albero pulito |
| Chi / permessi / profondità | review; scritture solo in `/tmp/rev-isa2-giro2/`; prova breve |
| Superfici | script di `banco-diviso/` (riga di comando) |

| Contratto e fonte | Prova | Atteso → visto | Esito |
|---|---|---|---|
| `rete_parametro.sh` rifà `rete-parametro.txt` | copia in `/tmp/rev-isa2-giro2/bd` | uguale → `diff` vuoto | pass |
| `vivi_b.py` r. 6 documenta l'uso | `vivi_b.py --help` | `[--campione n]`, senza `--core` → uguale | pass |
