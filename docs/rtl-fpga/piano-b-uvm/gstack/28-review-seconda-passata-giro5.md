# Review gstack, seconda passata, giro 5: correzioni del giro 4 (`git diff 2005cf6 68b036a`)

Data: 19/12/2026, 16:05 UTC circa. Ramo `claude/agenti`, HEAD `68b036a` (il merge `1d24a26` porta file di
corsia-calendario: non giudicati; `27-review-seconda-passata-giro4.md` è un rapporto: letto, non giudicato). Skill: gstack
`review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md` e sezioni).
Revisore: istanza di Claude lanciata con i file e la domanda. **Skill INCOMPLETE:** in questa istanza non c'è lo
strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho applicati io uno per uno, non come istanze separate.
Nessun commit, push o PR; nessun file del repo toccato tranne questo. API di ricerca codice di GitHub e
`calcoli/github_codice.py` non usati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `68b036a` fatta con `git archive` in `/tmp/rev28.Befj/`):**
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` su `dati/github-codice.csv` contro `ricontrollo/github-codice-19-12.csv` e su
    `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`: le 4 uscite sono **uguali byte per byte**
    (`cmp`) a `uscita_confronta_github.txt`, `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2.txt`,
    `uscita_confronta_github_2_awk.txt`;
  - i due CSV nuovi sono **uguali byte per byte** a `/tmp/rif/github-codice.csv` e `/tmp/rif/github-codice-2.csv` (`cmp`);
  - nei 4 CSV: 0 a-capo `\r`, 0 virgolette, tutte le righe con 5 campi, 0 chiavi doppie, 0 `risultati` vuoti, negativi o
    non numerici (awk): "0 fallite, 0 doppie" delle uscite è vero;
  - secondo modo mio (`/tmp/rev28.Befj/mie/diff.py`, `split(';')` a mano): totali cambiati in **7** ricerche (5 + 2:
    Tenstorrent "verilator" 2068 → 2156 e "cocotb" 2396 → 2420; google "verilator" 37 → 38 e "cocotb" 2 → 3;
    chipsalliance "cocotb" 315 → 307 sotto Google e sotto Western Digital; OpenXiangShan "verilator" 411 → 416);
    file fra i primi 10 cambiati in **2** ricerche, con l'insieme dei repo uguale (Tenstorrent: `tt-oca-harness-aou` c'era
    già; google "cocotb": solo `google/hw-verifier-lint`, prima 2 file, ora 3, il nuovo è `README.md`). §3-ter è giusto;
  - `dati/github-controllo.md` r. 23 (Google): "cocotb solo in un linter": il repo dei 2 file vecchi è
    `google/hw-verifier-lint`, quindi "il linter già scartato a mano" è giusto (il file `README.md` in sé non è stato
    giudicato, il repo sì);
  - orari (`TZ=UTC stat` in `/tmp/rif`): `gh1.err` 14:42:22, `github-codice-2.csv` e `gh.fine` 15:50:00: "dalle 14:42
    alle 15:50", "68 minuti" giusti;
  - casi limite su file finti (`/tmp/rev28.Befj/finti/`, tabella sotto): lo script Python segnala ogni differenza; l'awk
    segnala ogni differenza "zero / non zero / fallita" ma non i repo (B1);
  - revisori esterni dei giri 1, 2, 3 e 8 del ricontrollo: in `mercato/ricontrollo/gstack/revisore-esterno.md` dicono
    di aver rifatto la prova UVM (r. 6, 18, 30, 83): giusto;
  - `02-review.md` r. 62-63: ha confrontato i riassunti in `/tmp/ric/uvmlog/` (giusto);
  - `27-…` dà PULITO 0/0/0/3 come scrive `revisore-esterno.md`; diff senza chiavi, token o `.env` (`grep`).
- **NON verificato:** il rapporto del revisore esterno del giro 4 (0/0/0/1 e "ha rifatto il confronto in un secondo modo
  proprio"): non è nel repo; chi ha lanciato la prova UVM le cui tracce sono in `/home/claude/uvmprova` alle 08:01-08:02
  (oggi quei log sono sovrascritti, ore 12:18).

### Casi limite provati (vecchio → nuovo)

| Caso | `confronta_github.py` | `confronta_github.awk` |
|---|---|---|
| chiave doppia nel nuovo (`0` poi `5`) contro `5` | "chiavi doppie: nuove 1" + "doppia: A;o;verilator" | "chiavi doppie: nuove 1" |
| `-1` → `5` | "fallite nella vecchia 1", "in una sola delle due 1" | "cambia: fallita -> non zero", cambiate 1 |
| nuovo vuoto (0 byte) e solo intestazione | "solo vecchie 2" | "solo vecchie 2" |
| chiave solo in un file | "solo vecchie 1, solo nuove 1" | "solo vecchie 1, solo nuove 1" |
| stessi totali, repo diversi | "repo nuovi ...: 1 ... nuovi: o/q o/t" | **cambiate 0** (B1) |
| repo tolto, nessuno nuovo | conta 1, ma "nuovi:" vuoto (nota) | cambiate 0 |
| `0` → vuoto, `7` → `-1` | "fallite nella nuova 2", "in una sola 2" | 2 righe "cambia", cambiate 2 |
| chiave doppia nel vecchio | "doppia" + "da >0 a 0: 1" | doppia 1, cambiate 2 (contata due volte) |

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO.** Le correzioni del giro 4 sui dati GitHub sono giuste e provate: script e
awk danno le uscite salvate, i CSV salvati sono quelli di `/tmp/rif`, i numeri nuovi di §3-ter (7 ricerche, 2 ricerche,
stesso repo, linter) sono veri. Resta sbagliata la correzione su chi ha rifatto la prova UVM nel giro 1 (M1).

## Rilievi (con prova)

### M1 — MEDIO — RICONTROLLO.md r. 55 e r. 301, `piano-b-uvm/gstack/revisore-esterno.md` r. 260: "la prova UVM l'ha rifatta `01-plan-ceo-review`" non è provato, e la prova citata dice altro

Prova (`docs/rtl-fpga/mercato/ricontrollo/gstack/01-plan-ceo-review.md`):
- r. 19-20, il riassunto della revisione stessa: "Ho rifatto tutti i conti e sono uguali. Ho rifatto 3 conti del costo
  in un modo mio. **Ho confrontato i log della prova UVM rifatta** con quelli del repo." Per i conti dice "rifatto", per
  la prova UVM "confrontato i log";
- r. 33, la sua tabella "Cosa ho letto e rifatto": come fonte cita log già presenti, "`/home/claude/uvmprova/*.log`
  (ore 08:01-08:02 del 19/12)", nessun comando `prepara.sh`/`esegui.sh` (le altre righe citano i comandi lanciati);
- r. 153, quella che `revisore-esterno.md` r. 260 porta come prova, è la "Mappa dei guasti": la colonna "Salvato?"
  descrive il documento rivisto, non la revisione. Lo mostra la riga sopra: "Gruppi A-D | errore in `prove.py` | sì, il
  terzo modo parte dai file grezzi" è `ricontrollo/terzo_modo.py` del documento. "sì, rifatta da zero, log confrontati"
  è §2 di RICONTROLLO ("Prova UVM rifatta da zero").
- Orari: la corsa dell'autore è in `/tmp/ric/uvmlog/` (riassunti 07:58); il commit `6835746` è delle 08:00:05; i log
  delle 08:01-08:02 sono quindi di una corsa lanciata durante il giro 1. Il revisore esterno del giro 1 scrive di aver
  rifatto la prova UVM (`mercato/ricontrollo/gstack/revisore-esterno.md` r. 6); `01-plan-ceo-review` scrive di aver
  confrontato i log. Che sia stata `01` a lanciarla non lo dice nessun file.

È lo stesso errore che il giro 4 voleva correggere (prima era attribuita a `02-review`, che pure ha solo confrontato).
Nessun numero cambia: la prova l'hanno rifatta i revisori esterni dei giri 1-3 e 8.
Correzione: RICONTROLLO r. 55 → "L'hanno rifatta anche i revisori esterni dei giri 1-3 e 8; nel giro 1 le revisioni
gstack hanno confrontato i log (`01-plan-ceo-review`) e i riassunti (`02-review`)"; r. 301 → "la prova UVM l'hanno
rifatta i revisori esterni dei giri 1-3 e 8; le revisioni gstack hanno confrontato log e riassunti"; `revisore-esterno.md`
r. 260-261 → dire che `01` (r. 19-20 e 33) ha confrontato i log di una corsa delle 08:01-08:02, non lanciata da lei
per quanto scritto.

### B1 — BASSO — `lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk` r. 1-6 e RICONTROLLO.md §3-ter r. 134-137: la metà "stessi repo fra i primi 10" ha un modo solo

Prova (file finti `v5.csv` = `A;o;verilator;5;o/r:x | o/s:y`, `n5.csv` = `A;o;verilator;5;o/q:x | o/t:y`):
`python3 -I ricontrollo/confronta_github.py` → "con risultati in tutte e due, repo nuovi fra i primi 10: 1 ... nuovi:
o/q o/t"; `awk -F';' -f ricontrollo/confronta_github.awk` → "cambiate 0". L'awk guarda solo la colonna `risultati`. Il
testo lo dice in modo giusto ("zero / non zero / fallita"), ma la frase in grassetto "per ogni ricerca con risultati i
repo dei primi 10 file sono gli stessi" poggia solo su `confronta_github.py`; `CLAUDE.md` ("Calcoli e mercato") chiede un
secondo modo per ogni calcolo. Sui dati veri il risultato regge (rifatto da me in `mie/diff.py`: 0 ricerche con
insieme di repo diverso).
Correzione: aggiungere all'awk il confronto dell'insieme dei repo (pezzi di `$5` divisi da `" | "`, presa la parte prima
di `:`), rifare le due uscite `_awk`, oppure scrivere in §3-ter che i repo hanno un modo solo.

### Note senza voto (nessuna nasconde una differenza)
- `confronta_github.py` r. 38 e 43-44 (righe non toccate dal diff): una ricerca in cui un repo sparisce e nessuno entra
  è contata ("1"), ma la riga stampa "nuovi:" vuoto e l'etichetta dice "repo nuovi"; meglio stampare anche `rv - rn`.
- `confronta_github.awk` r. 5: con un file vecchio di 0 byte `FNR == 1` non scatta e le righe del nuovo finiscono fra le
  "vecchie" (uscita "vecchie 2, nuove 0; solo vecchie 2" invece di "solo nuove 2"). La differenza si vede comunque, e
  `github_codice.py` scrive sempre l'intestazione.
- RICONTROLLO r. 29 e TEMPO r. 39 "stimate circa 45, misurate poi 68": i 45 minuti di `MERCATO.md` r. 409 stanno sul
  comando del primo file, che da solo ha preso 47 min 50 s (14:42:22 → 15:30:12); le due insieme 68. Il testo dice cosa
  si era stimato allora per le due: non è falso, ma il confronto 45/68 mescola le due cose.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `SESSION_ID 415-1797695979-5cb97c00`. Aggiornamento
  di gstack (1.111.7.0 → 1.113.1.0) e domanda sulla telemetria **saltati** per istruzione del chiamante (resta
  `TELEMETRY: off`).
- Step 0-1: base fissata dal compito, `DIFF_BASE = 2005cf6`, fine `68b036a`. `CONTRIBUTOR_MODE: off` (nessuna PR).
  `gstack-review-log --start` per review ed edge-case audit. `gstack-review-precision select --all-specialists`:
  `DIFF_LINES: 1049` (con il file di corsia-calendario e il rapporto 27), `REVIEW_MODE: multi-agent`,
  `edgeCaseAuditMode: subagent`.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `68b036a` e dai rilievi B1-B3 e dalla nota del 27.
  Scope Check: **CLEAN** (B1, B2, B3 e nota del 27 affrontati; nient'altro toccato fuori da corsia-calendario). Diff read:
  full.
- Step 2: checklist letta; `PR type: mixed` (docs + CSV + Python + awk). Pass 1: SQL, race, LLM, enum: non applicabili;
  Shell Injection: nessun `subprocess`/`eval`; Gate Integrity: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`.
  Pass 2: Column/Field Name Safety (colonne = intestazione dei CSV: pulito), Completeness Gaps (B1).
  `gstack-banned-terms`: nessuna lista.
- Step 2.5: nessun bot di revisione (nessuna PR). Step 3.6: learnings 0; nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: security (nessun segreto; solo file locali), testing (tabella dei casi
  limite, B1), maintainability (nota "repo nuovi"), cross-cutting (testo contro dati, orari e rapporti del giro 1: M1);
  data-migration (CSV nuovi = `/tmp/rif`, vecchi intatti), api-contract, design, performance, state-machines,
  simplification: niente da segnalare (due programmi di 35 e 16 righe).
- Step 4.7 (QA esplorativa, superficie "functional"): 8 casi su file finti più le 4 uscite vere (tabella sopra).
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: file vuoti, intestazione sola, doppie, `-1`, vuoti, chiavi solo da un lato, repo spostati, `\r` e virgolette
  nei dati (0). Nessun rilievo oltre M1 e B1.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: `gstack-review-log` scritto: review `issues_found`, `completed:false` (specialisti non indipendenti);
  edge-case `in-host`.

Pre-Landing Review: 2 issues (0 critical, 2 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:55 — prova UVM attribuita a `01-plan-ceo-review`, che scrive di aver confrontato i log (anche r. 301 e revisore-esterno.md:260)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:6 — il secondo modo non controlla i repo dei primi 10
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
