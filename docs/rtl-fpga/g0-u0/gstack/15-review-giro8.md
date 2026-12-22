# G0 e U0: revisione gstack `review`, giro 8 (21/12/2026)

**Bersaglio:** commit `3e46d049` del ramo `claude/agenti`, diff `git diff c94316a7 3e46d049 -- lab/rtl-fpga/g0-u0`
(1 file, `RISULTATI.md`, +11 −4): la correzione del BASSO del giro 7 (`13-review-giro7.md`,
`14-revisore-esterno-giro7.md`).

**Domande:** la modifica corregge il BASSO del giro 7? Ogni frase nuova o cambiata è vera rispetto ai file del repo e ai
rapporti 10-14 (conteggi della tabella compresi)? Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO.**

- **Il BASSO del giro 7 è corretto.** La riga "- Note: commenti di `costruisci.sh` e `traccia.sh` aggiornati con le
  varianti `-traccia` e `istr`." ora è l'ultima voce delle "Correzioni del giro 5" (r. 314) e non è più sotto il giro 6.
- **Tutte le frasi nuove o cambiate sono vere** rispetto ai file del repo e ai rapporti 10-14 (tabella sotto). Anche la
  riga 7 della tabella delle revisioni ha i conteggi giusti.
- **Nessun errore nuovo** serio e provato. Due note sotto, che non conto come rilievi.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, in modalità full con `--all-specialists`. Ho letto:
- `sections/preamble.md`, `plan-completion.md`, `full-workflow.md`, `review-army.md`, `edge-case-audit.md`,
  `shared-code-reuse.md` e `checklist.md`;
- per il passo 4.7, `qa/sections/exploratory.md` e `scope.md`.

**Binari di gstack che ho lanciato** (in un clone del repo, vedi sotto):
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Il blocco `telemetry-prompt` chiedeva una
  domanda all'utente. Non l'ho fatta: sono un sotto-agente e non parlo con l'utente. Non ho cambiato impostazioni: la
  telemetria resta `off`.
- `gstack-contributor-mode detect`: off (nessuna PR).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due (`status: clean`).
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 15`, una
  checklist attiva di 7 voci e la riga "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff`: `listed=0 eligible=0 inspected=0 unread=0`. **Gate edits: none detected (0 listed, 0 read).**
  Il diff tocca solo un file `.md`: nessun test, soglia o controllo cambiato.
- `gstack-banned-terms`: `none`. `gstack-diff-scope`: solo `SCOPE_DOCS=true`. `gstack-state-matrix`: false.
- `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (il clone non ha `origin/<base>`). Il repo non ha
  `.gstack/approval-classes.json`, quindi non c'è niente da controllare.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. La voce esterna del passo 4.8 non c'è.
- `gstack-specialist-stats`, `gstack-learnings-search` (nessuna), `gstack-review-read` (`NO_REVIEWS` prima del mio
  `--finish`), `gstack-skill-end`.

**Cose che ho fatto a mano:**
- **Base del diff.** Ho clonato il repo in `/tmp/rev8/repo`, con un ramo `base` su `c94316a7` e un ramo con solo la
  cartella `lab/rtl-fpga/g0-u0` di `3e46d049`. Confronto con il diff chiesto: "DIFF IDENTICO AL BERSAGLIO". Così gli
  strumenti hanno visto solo il bersaglio (non i rapporti 13 e 14, che sono nello stesso commit).
- **Sotto-agenti.** In questa sessione manca lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho fatti
  io, uno dopo l'altro (tabella in fondo).
- **`gstack-review-precision gate`:** non lanciato, serve solo con un CRITICAL.
- **QA del passo 4.7:** il diff è solo testo e non cambia nessun comportamento. Al posto delle prove funzionali ho fatto
  i controlli a riga di comando qui sotto, senza `gstack-qa-evidence`.
- **Plan completion (passo 1.5):** nessun piano legato al ramo. Fonte dell'intento: il messaggio del commit
  ("rapporti del giro 7 e riga di nota rimessa nel giro 5") e i rilievi di 13 e 14.
  Scope Check: CLEAN. Diff read: full (1 file, 3 pezzi). Undeclared behavior changes: none.

**Dove ho lavorato:** solo in `/tmp/rev8`, cancellata alla fine. Gli strumenti di gstack scrivono il loro registro in
`/root/.gstack/projects/claude-fenvix/` (registro delle revisioni e lista di `gstack-gate-diff`): è il loro posto
normale, come nei giri prima. Nel repo ho scritto solo questo file, senza commit.

## Il BASSO del giro 7 è corretto? Sì

| Cosa chiedevano 13 e 14 | Ora (`3e46d049`) | Prova | Esito |
|---|---|---|---|
| Rimettere la riga "Note: commenti di `costruisci.sh` e `traccia.sh`…" in fondo al giro 5 | r. 314, ultima voce di "Correzioni del giro 5", prima della riga vuota e di "Correzioni del giro 6" (r. 316) | `git show 3e46d049:…/RISULTATI.md \| sed -n 305,329p` | corretto |
| La riga è proprio del giro 5 | — | `git diff 3da2abec a1216b89 -U0` su `costruisci.sh` e `traccia.sh`: le due righe `#` (`# Varianti: … e {rtl,gus,sottile,istr}-traccia` e `# Esce con 1 se una di queste cose…`). `git diff c94316a7 3e46d049 --stat` sugli stessi file: vuoto | vero |
| Il blocco del giro 6 ora è coerente con il suo titolo "solo testi e un commento" | il blocco (r. 316-324) non nomina più gli script | lettura | corretto |

## Le frasi nuove o cambiate sono vere? Prove

| Frase (r.) | Prova | Esito |
|---|---|---|
| Riga 7 della tabella (r. 247): "commit `c94316a7` (correzioni del giro 6)" | `git log -1 c94316a7`: "rapporti del giro 6 e correzione del basso"; `13-review-giro7.md` r. 3-4 rivede proprio `a1216b89..c94316a7` | vero |
| Riga 7, gstack: "PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/13-review-giro7.md`)" | `13` r. 10 "Esito: PULITO", r. 12 "0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO", r. 222-227 | vero |
| Riga 7, esterno: "PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/14-revisore-esterno-giro7.md`)" | `14` r. 13 "Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO)", r. 103-108 | vero |
| Righe 1-6 della tabella | non cambiate dal diff; le righe 5 e 6 tornano con `09`-`12` (`grep` degli esiti: 0/0/0/3, 0/0/0/1, 0/0/0/1, 0/0/0/1) | vero |
| Forma della tabella | 9 righe, tutte con 6 campi `\|` (`awk -F'\|'`) | giusta |
| Giro 6 (r. 318-319): "Ora i tre punti parlano dei bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)" | r. 174 "copre i bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)"; r. 207 "impronta dei bit che il banco usa per rispondere"; `pico_pkg.sv` r. 200 "bit usato dal banco per rispondere (non mem_instr)" | vero (e corregge la nota "citazione non letterale" di 13 e 14) |
| Giro 6 (r. 319): "Prova:" al posto di "Prova dei due revisori:" | `14` r. 96-97: ha misurato solo il revisore gstack del giro 6 | corretto |
| Giro 6 (r. 319-320): "un guscio che sbaglia `mem_instr` in ogni ciclo con richiesta passa il banco UVM con l'impronta del chip e la traccia completa lo prende" | `11-review-giro6.md` r. 113-123 (`if (u.valid) v.instr ^= 1;`, `UVM_ERROR : 0`, impronta `68aff4b0567ced7e`, `tutto 520f5ae30a1ee389`); `14` r. 48-62 (stessa riga, stessi numeri) | vero |
| "MISURATO dal revisore gstack del giro 6" | `11` r. 113-123 | vero |
| "e rifatto dall'esterno del giro 7" | `14` r. 48-62: "Rifatta da me", `G0 traccia: tutto 520f5ae30a1ee389`, chip `05a0b1b32028b015` | vero |
| "cartelle cancellate" | `11` r. 53-54 (`/tmp/rev6` "cancellata alla fine"); `14` r. 9-10 (`/tmp/rev7ext` "cancellata alla fine"); `ls -d /tmp/rev6 /tmp/rev7ext`: non esistono | vero |
| "l'esterno del giro 6 cita la corsa del giro 5" | `12` r. 72-74: "il revisore esterno del giro 5 l'ha già fatta (`10-revisore-esterno-giro5.md`, BASSO 1)"; `12` r. 14: "non ho creato cartelle in `/tmp`"; la corsa è in `10` r. 86-96, stessi numeri | vero |
| Giro 7 (r. 326): "Correzioni del giro 7 (solo testo)" | il diff tocca solo `RISULTATI.md` (`git diff --stat`) | vero |
| Giro 7 (r. 327): "BASSO (gstack e esterno, lo stesso)" | `13` rilievo 1 e `14` rilievo 1: tutti e due "la nota del giro 5 … è finita sotto il giro 6" | vero |
| Giro 7 (r. 327-328): "era finita sotto il giro 6; è del giro 5 ed è tornata lì" | vedi la tabella sopra | vero |
| Giro 7 (r. 328-329): "Nota dell'esterno: la prova del giro 6 l'aveva misurata solo il revisore gstack; scritto." | `14` r. 96-97 è una nota dell'esterno (in `13` non c'è); il blocco del giro 6 ora dice chi ha misurato | vero |

## Rilievi

Nessuno.

## Note che non conto come rilievi

- **Il blocco del giro 7 non nomina tutti i ritocchi.** Il diff cambia anche la frase del giro 6 "Ora dice «…»" in
  "Ora i tre punti parlano dei bit…", cioè corregge la nota "citazione non letterale" di `13` (r. 182-184) e di `14`
  (r. 94-95). Il blocco del giro 7 non lo scrive. Non è falso: il blocco non dice di elencare tutti i ritocchi, e i
  giri prima hanno trattato allo stesso modo una nota non ripresa (`13` r. 191-194).
- **La parentesi "(`banco_pico.usate`, non `mem_instr`)" in r. 319.** Alla lettera c'è solo in r. 174; r. 207 non nomina
  né `banco_pico.usate` né `mem_instr`. Si legge come una spiegazione di "bit che il banco usa per rispondere", non come
  una citazione, quindi è vera.

## Specialisti (`--all-specialists`, fatti da me uno per uno)

PR type: application (così lo classifica `gstack-review-precision`; in pratica è un file `.md` di risultati).

| Specialista | Esito |
|---|---|
| cross-cutting | NO FINDINGS. Ho controllato la posizione di ogni voce dei blocchi dei giri 5, 6, 7 e i titoli dei blocchi |
| testing | NO FINDINGS. Nessun test o controllo cambiato; `gstack-gate-diff` vuoto |
| security | NO FINDINGS. Ricerca di chiavi e token sulle righe `+` del diff: niente |
| performance | NO FINDINGS. Nessun codice cambiato |
| api-contract | NO FINDINGS. Nessuno script legge `RISULTATI.md`: `grep -rln RISULTATI` su `.sh`, `.py` e `.awk` trova solo un commento in `analisi.py` r. 52 |
| data-migration, state-machines, design | non si applicano: NO FINDINGS |
| maintainability (solo consiglio) | NO FINDINGS |
| simplification (solo consiglio) | NO FINDINGS. Simplification: lean already — nothing to cut. |

SPECIALIST REVIEW: 0 findings (0 critical, 0 informational) from 10 specialists. PR Quality Score: 10/10.

Checklist attiva (7 voci: perdita di dati, contratti, chiamanti, concorrenza, gate, classi di approvazione,
calibrazione): niente da segnalare. Il diff non cancella dati (la riga spostata c'è ancora, r. 314), non cambia uscite
di programmi e non tocca nessun controllo.

**EDGE-CASE AUDIT (inline, fatto da me come "defensive-security and chaos engineer"; nessuna voce esterna, perché
`CODEX_MODE: not_installed`):** NO FINDINGS.
- Una tabella Markdown rotta avrebbe nascosto la riga 7: tutte le 9 righe hanno 6 campi.
- Una riga persa nello spostamento: la riga "Note: commenti…" compare una sola volta, in r. 314.
- Un conteggio sbagliato nella riga 7: controllato contro `13` e `14` (sopra).

Pre-Landing Review: No issues found. Gate edits: none detected (0 listed, 0 read; patterns: RH-1, RH-3, RH-4, RH-12,
RH-13, RH-14, RH-15, RH-16; unlisted idioms: none).

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 0 |

Esito: **PULITO**.

## Cosa non ho verificato

- Non ho rifatto la corsa del guscio che sbaglia `mem_instr`: l'hanno fatta `10`, `11` e `14` con gli stessi numeri, e il
  diff non cambia codice.
- Non ho controllato i rapporti 01-09 oltre agli esiti delle righe 5 e 6 della tabella: il diff non tocca le righe 1-6.
