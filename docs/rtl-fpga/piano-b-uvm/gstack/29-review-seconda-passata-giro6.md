# Review gstack, seconda passata, giro 6: correzioni del giro 5 (`git diff 68b036a dc030ff`)

Data: 19/12/2026, 16:10 UTC circa. Ramo `claude/agenti`, HEAD `dc030ff` (`28-review-seconda-passata-giro5.md` è un
rapporto: letto per sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con
`--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con
i file e la domanda. **Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e
l'edge-case audit li ho applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del
repo toccato tranne questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `dc030ff` fatta con `git archive` in `/tmp/rev29.qyxV/`):**
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` (mawk 1.3.4, e anche nawk) su `dati/github-codice.csv` contro
    `ricontrollo/github-codice-19-12.csv` e su `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`:
    uscita 0, e le 4 uscite sono **uguali byte per byte** (`cmp`) a `uscita_confronta_github.txt`,
    `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2.txt`, `uscita_confronta_github_2_awk.txt` (sia nella
    copia sia nella cartella di lavoro del repo);
  - i due programmi danno gli stessi numeri sui dati veri: righe 420/420 e 174/174, doppie 0, fallite 0, stato cambiato
    0, totale cambiato **5** e **2**, repo dei primi 10 cambiati **0** e 0, stessi repo ma file cambiati **2** e 0;
  - terzo modo mio (`/tmp/rev29mie.PL9S/mio.py`, `split(';')` a mano, controllo di 5 campi per riga): stessi numeri
    (5 + 2 totali, 0 repo, 2 file: Tenstorrent "verilator", entrato `tt-oca-harness-aou:…verilator_lint.vlt`, uscito
    `tt-oca-harness:…prim_sync3.sv`; google "cocotb", entrato `google/hw-verifier-lint:README.md`). §3-ter r. 134-140 è
    giusto sui dati;
  - `/tmp/rif/github-codice.csv` e `github-codice-2.csv` sono ancora uguali (`cmp`) ai CSV del 19/12 nel repo;
  - minuti (`TZ=UTC stat`, ultima scrittura e nascita): `gh1.err` nato 14:42:22, `github-codice.csv` scritto 15:30:12
    (47 min 50 s → "48"); `gh2.err` nato 15:30:12, cioè il secondo comando è partito quando il primo è finito;
    `github-codice-2.csv` 15:50:00 (in tutto 67 min 38 s → "68"). `MERCATO.md` r. 409 mette "circa 45 minuti" sul solo
    primo comando (r. 410 non ha stima) e `calcoli/github_codice.py` r. 34 aspetta 6,5 s per ricerca: 420 × 6,5 s =
    45,5 min. RICONTROLLO r. 29 e TEMPO 1a ("45 per le 420 del primo comando, misurati 48, e 68 per tutte e 594") sono
    giusti;
  - prova UVM: `mercato/ricontrollo/gstack/revisore-esterno.md` r. 6, 18, 30, 83: i revisori esterni dei giri 1, 2, 3 e
    8 scrivono di averla rifatta (4: TEMPO 1e giusto); i giri 4 e 7 (r. 42, 69) solo "i riassunti UVM", 5, 6, 9, 10
    niente. `01-plan-ceo-review.md` r. 19-20 "Ho confrontato i log della prova UVM rifatta" e r. 33 (log delle 08:01-08:02);
    `02-review.md` r. 62-63 i riassunti in `/tmp/ric/uvmlog/`. RICONTROLLO r. 55 è giusto; `piano-b-uvm/gstack/
    revisore-esterno.md` r. 264-273: "PULITO 0/0/1/1" del 28 giusto, numeri 45/48/68 e 5 + 2 / 0 / 2 giusti;
  - casi limite su file finti (`/tmp/rev29finti.E2ST/`, tabella sotto), con mawk e nawk;
  - nessun'altra frase nel repo attribuisce ancora la prova UVM del giro 1 a una revisione gstack o dice "stimate 45,
    misurate 68" fuori dai rapporti e dalla riga storica del giro 4 (`grep`); diff senza chiavi o token (`grep`).
- **NON verificato:** il rapporto del revisore esterno del giro 5 ("PULITO 0/0/2/1", r. 264): non è nel repo; chi ha
  lanciato la corsa UVM delle 08:01-08:02 in `/home/claude/uvmprova` (nessun file lo dice: "nessuna revisione gstack
  l'ha rifatta", r. 266, vale "per quanto scritto"); "l'hanno rifatta 6 volte i revisori del piano" (TEMPO 1e, ultima
  colonna, riga non toccata dal diff).

### Casi limite provati (vecchio → nuovo)

| Caso | `confronta_github.py` | `confronta_github.awk` (mawk = nawk) |
|---|---|---|
| repo cambiato (`o/r` → `o/q`), stesso totale | "repo dei primi 10 cambiati: 1", entrati `o/q`, usciti `o/r` | "repo cambiati" 1 |
| solo ordine diverso | tutto 0 | tutto 0 |
| file cambiato nello stesso repo | "stessi repo ma file … cambiati: 1" | "stessi repo ma file cambiati 1" |
| repo tolto, nessuno nuovo | conta 1, "usciti: o/s" (la nota del 28 è sistemata) | repo cambiati 1 |
| `-1` → `5` e `5` → `-1` | fallite vecchia 1, nuova 1, in una sola 2 | stato cambiato 2, fallite nella nuova 1 |
| nuovo vuoto (0 byte) e solo intestazione | solo vecchie 1 | solo vecchie 1 |
| chiave doppia nel nuovo (`0` poi `5`) | doppia 1 | doppie nuove 1 |
| chiave doppia nel vecchio (`5` poi `7`) contro `7` | doppia 1 | doppie vecchie 1 |
| chiave in un solo file | solo vecchie 1, solo nuove 1 | solo vecchie 1, solo nuove 1 |
| totale `5` → `6`, stessi file | totale cambiato 1 | totale cambiato 1 |
| **`0` → `5`** | da 0 a >0: 1, **totale cambiato: 1** | stato cambiato 1, **totale cambiato 0** (B1) |
| **`5` → `0`** | da >0 a 0: 1, **totale cambiato: 1** | stato cambiato 1, **totale cambiato 0** (B1) |
| **chiave solo nel nuovo con `-1`** | **fallite nella nuova: 1** | **fallite nella nuova 0** (B1) |

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.** Le correzioni del giro 5 sono giuste e provate: i due programmi
rifatti danno le uscite salvate e gli stessi numeri sui dati veri, un terzo modo mio dà gli stessi, i minuti 45/48/68
tornano con `stat` e con 420 × 6,5 s, e la prova UVM del giro 1 ora è attribuita come dicono i file. Restano due bassi.

## Rilievi (con prova)

### B1 — BASSO — `confronta_github.py` r. 35 e `confronta_github.awk` r. 22-23; RICONTROLLO §3-ter r. 134-135: "totale cambiato" e "fallite" non contano la stessa cosa nei due modi

Prova (file finti in `/tmp/rev29finti.E2ST/`):
- `v8.csv` = `A;o;verilator;0;`, `n8.csv` = `A;o;verilator;5;o/r:x`: Python → "da 0 a >0: 1" e "totale cambiato: 1";
  awk → "stato cambiato 1" e "totale cambiato 0". Lo stesso con `5` → `0` (`v12`/`n12`). Python conta ogni totale
  diverso fra due ricerche non fallite (r. 35, prima del filtro `x > 0 and y > 0`); l'awk solo se tutte e due sono "non
  zero" (r. 23 salta prima di r. 24).
- `n11.csv` con in più `B;o;verilator;-1;` (chiave solo nel nuovo): Python → "fallite nella nuova: 1"; awk → "fallite
  nella nuova 0" (r. 22 conta solo le chiavi presenti in tutti e due, dopo il `continue` dei mancanti).
RICONTROLLO r. 134-135 dice "Tutti e due contano … ricerche fallite (0), … totali cambiati … con gli stessi numeri".
Sui dati veri è vero (0 passaggi di stato, 0 chiavi da un lato solo), quindi nessun numero del documento cambia; ma con
dati diversi i due modi darebbero numeri diversi per definizione, non per un errore, e il confronto fra i due non
proverebbe niente su quelle righe.
Correzione: nell'awk contare il totale per ogni coppia non "fallita" (spostare il controllo del totale prima di r. 23)
e le fallite su tutte le chiavi del nuovo; oppure in Python mettere `t.append` dentro `x > 0 and y > 0` e scrivere in
§3-ter che "totale cambiato" è solo fra ricerche con risultati in tutte e due. Rifare le 4 uscite e ripassare.

### B2 — BASSO — RICONTROLLO.md r. 301-302: "le revisioni gstack del giro 1 e le altre hanno confrontato log e riassunti"

Prova (`grep -c -i 'uvm-log\|uvm/log\|riassunt.*uvm\|uvm.*riassunt\|29/26\|29 / 26'` sui rapporti in
`docs/rtl-fpga/mercato/ricontrollo/gstack/`): fuori dal giro 1, solo `03-` e `04-` (giro 2) toccano i riassunti UVM;
`05-` … `20-` (giri 3-10) danno 0, e `15-plan-ceo-review-giro8.md` r. 40 e `16-review-giro8.md` r. 70 dicono di aver
tolto la prova UVM. Fra i revisori esterni (`revisore-esterno.md`), i giri 4 e 7 confrontano i riassunti (r. 42, 69), i
giri 5, 6, 9, 10 non nominano la prova. "Le altre" (tutte le altre istanze dei 10 giri) quindi non hanno confrontato
log e riassunti: li hanno toccati solo `01`-`04` (giri 1-2) e i revisori esterni dei giri 4 e 7. La frase era già larga prima
(`68b036a`: "le altre hanno confrontato i riassunti"), il diff l'ha riscritta senza stringerla. Nessun numero cambia.
Correzione: "la prova UVM l'hanno rifatta i revisori esterni dei giri 1-3 e 8; log o riassunti li hanno confrontati le
revisioni gstack dei giri 1-2 e i revisori esterni dei giri 4 e 7; gli altri giri non l'hanno guardata".

### Note senza voto (nessuna nasconde una differenza)
- `piano-b-uvm/gstack/revisore-esterno.md` r. 268: "la riga del giro 4 qui sopra lo diceva sbagliato", ma lo stesso
  commit ha riscritto quella riga (r. 260, ora "corretto nel giro 5 (vedi sotto)"; in `68b036a` diceva "l'ha rifatta
  `01-plan-ceo-review`"). Chi legge non trova più la frase sbagliata; meglio lasciare la riga storica com'era o dire
  "diceva" con la frase vecchia.
- `confronta_github.py` r. 5: "Secondo modo: … (zero / non zero per ogni ricerca)" descrive l'awk di prima; ora fa
  anche totali, repo e file.
- `confronta_github.awk` r. 6-12: l'insieme è una stringa unita da spazi; un nome di file con uno spazio potrebbe far
  sembrare uguali due insiemi diversi. Nei 4 CSV veri 0 file con spazi (awk): nessun effetto.
- Nota del 28 ancora valida: con un file vecchio di 0 byte l'awk mette le righe del nuovo fra le "vecchie".

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `SESSION_ID 415-1797696349-c91dbba8`. Blocchi
  `upgrade-flow` e `telemetry-prompt` **saltati** per istruzione del chiamante (resta `TELEMETRY: off`).
- Step 0-1: base fissata dal compito, `DIFF_BASE = 68b036a`, fine `dc030ff`. `CONTRIBUTOR_MODE: off` (nessuna PR).
  `gstack-review-log --start` per review ed edge-case audit. `gstack-review-precision select --all-specialists`:
  `DIFF_LINES: 262` (col rapporto 28), `REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`.
  `gstack-gate-diff`: `listed=0 eligible=0 inspected=0 unread=0`.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `dc030ff` e da M1, B1 e note del 28. Scope Check:
  **CLEAN** (M1, B1, nota "repo nuovi" e nota 45/68 affrontati; nota sul file vecchio vuoto non toccata, senza voto).
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk + uscite). Pass 1: SQL, race, LLM, enum, approval:
  non applicabili; Shell Injection: nessun `subprocess`/`eval`; Gate Integrity: niente da leggere. Pass 2: Column/Field
  Name Safety (colonne = intestazione `azienda;org;parola;risultati;file` dei 4 CSV: pulito), Completeness Gaps (B1),
  Type Coercion at Boundaries (B1: `-1`/`0` trattati in modo diverso nei due modi).
- Step 2.5: nessun bot di revisione (nessuna PR). Step 3.6: learnings 0; nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: security (nessun segreto; solo file locali), testing (13 casi su file
  finti, B1), maintainability (note r. 5 e r. 268), cross-cutting (testo contro dati, orari, rapporti dei 10 giri: B2);
  data-migration (CSV invariati, `/tmp/rif` uguali), api-contract (righe stampate rinominate: nessun programma le
  legge, `grep` sul repo), design, performance, state-machines, simplification: niente da segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 13 casi su file finti con mawk e nawk più le 4 uscite vere.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: file vuoti, intestazione sola, doppie da tutti e due i lati, `-1`, `0` ↔ `>0`, chiavi da un lato solo,
  repo tolti o cambiati, solo ordine, spazi nei nomi (0 nei dati). Nessun rilievo oltre B1.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 2 issues (0 critical, 2 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:23 — "totale cambiato" e "fallite" definiti in modo diverso da confronta_github.py:35 (0 → 5, chiave nuova con -1)
[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:301 — "le altre hanno confrontato log e riassunti": 16 rapporti gstack su 16 dei giri 3-10 non guardano la prova UVM
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
