# Review gstack, seconda passata, giro 7: correzioni del giro 6 (`git diff dc030ff 8c52fb6`)

Data: 19/12/2026, 16:20 UTC circa. Ramo `claude/agenti`, HEAD `8c52fb6` (`29-review-seconda-passata-giro6.md` è un
rapporto: letto per sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con
`--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con
i file e la domanda. **Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e
l'edge-case audit li ho applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del
repo toccato tranne questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `8c52fb6` fatta con `git archive` in `/tmp/rev30.cmUr/`, uscite in
  `/tmp/rev30out.eEBT/`):**
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` (mawk 1.3.4 e nawk) su `dati/github-codice.csv` contro
    `ricontrollo/github-codice-19-12.csv` e su `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`:
    uscita 0, e le 4 uscite sono **uguali byte per byte** (`cmp`) a `uscita_confronta_github.txt`,
    `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2.txt`, `uscita_confronta_github_2_awk.txt`; i file della
    copia sono uguali (`cmp`) a quelli della cartella di lavoro;
  - sui dati veri i due modi danno gli stessi numeri: righe 420/420 e 174/174, doppie 0, fallite 0, stato cambiato 0,
    totale cambiato **5** e **2**, repo cambiati 0 e 0, stessi repo ma file cambiati **2** e 0. I 4 CSV: 0 righe con un
    numero di campi diverso da 5, 0 `\r`, 0 virgolette, colonna `risultati` sempre `-1` o un intero;
  - §3-ter: 14:42-15:50 (`/tmp/rif/gh1.err` nato 14:42:22, `gh.fine` 15:50:00, `ls --full-time`); 7 totali (5 + 2), 2
    file nello stesso repo (Tenstorrent "verilator", google "cocotb" con `google/hw-verifier-lint:README.md`); il linter
    è già scartato a mano in `dati/github-controllo.md` r. 23 ("cocotb solo in un linter"). Tutto giusto;
  - le correzioni del 29: con `0 → 5`, `5 → 0` e una chiave solo nel nuovo con `-1` ora i due modi danno gli stessi
    numeri (tabella sotto, casi 01, 02, 13). B1 del 29 è sistemato per quei casi;
  - §8 r. 301-303 contro i rapporti `docs/rtl-fpga/mercato/ricontrollo/gstack/*.md` (`grep -n -i uvm`): rifatta dai
    revisori esterni dei giri 1, 2, 3, 8 (`revisore-esterno.md` r. 5-6, 17-18, 29-30, 82-83: "Ha rifatto ... la prova
    UVM"); confrontata da `01` (r. 20, 33: log), `02` (r. 62-63), `03` (r. 41) e `04` (r. 67-68), cioè gstack dei giri
    1-2, e dai revisori esterni dei giri 4 e 7 (r. 42, 69: "i riassunti UVM"); `05`-`20` non toccano la prova (le righe
    con "UVM" parlano della colonna uvm dei dati, della prova per mutazione o del testo di §8; `15` r. 40 e `16` r. 70
    la tolgono "come chiesto"). B2 del 29 è sistemato (vedi la nota 1 sotto);
  - `piano-b-uvm/gstack/revisore-esterno.md`: r. 230 (giro 2) dice davvero "prova UVM rifatta da 4 revisori esterni e una
    gstack"; in `2005cf6` la riga del giro 4 diceva "la prova UVM nel giro 1 l'ha rifatta `01-plan-ceo-review` (r. 153)",
    come ora riportato a r. 260-261; "PULITO 0/0/0/2" del 29 giusto; "12-13 casi": il 29 ne ha 13;
  - diff senza chiavi o token (`grep`); dopo il diff "stesse definizioni" / "stesse voci" stanno solo in RICONTROLLO
    r. 136 e `confronta_github.py` r. 5 (`grep`).
- **NON verificato:** il rapporto del revisore esterno del giro 6 ("PULITO 0/0/0/3", r. 279): non è nel repo; se i
  revisori esterni dei giri 5 e 6, che scrivono "Ha rifatto tutto" (r. 49, 59), abbiano rifatto anche la prova UVM.

### Casi limite provati (vecchio → nuovo; `/tmp/rev30finti.ShPf/`, mawk = nawk in tutti i casi)

| # | Caso | `confronta_github.py` | `confronta_github.awk` | Stessi numeri? |
|---|---|---|---|---|
| 01 | `0` → `5` | da 0 a >0: 1, totale cambiato 0 | stato cambiato 1, totale cambiato 0 | sì |
| 02 | `5` → `0` | da >0 a 0: 1, totale cambiato 0 | stato cambiato 1, totale cambiato 0 | sì |
| 03 | `5` → `6` | totale cambiato 1 | totale cambiato 1 | sì |
| 04 | `-1`→`5`, `5`→`-1`, `-1`→vuoto | fallite vecchia 2, nuova 2, in una sola 2 | fallite nuova 2, stato cambiato 2 | sì nelle voci comuni (B3 sul nome) |
| 05 | vuoto→`5`, `5`→vuoto | fallite vecchia 1, nuova 1, in una sola 2 | fallite nuova 1, stato cambiato 2 | sì |
| 06 | **vecchio di 0 byte**, nuovo con 1 riga | righe vecchie 0, nuove 1; solo nuove 1 | **righe vecchie 1, nuove 0; solo vecchie 1** | **no (B2)** |
| 07 | nuovo di 0 byte | solo vecchie 1 | solo vecchie 1 | sì |
| 08 | nuovo con sola intestazione | solo vecchie 1 | solo vecchie 1 | sì |
| 09 | doppia nel nuovo (`0` poi `5`) | doppie nuove 1, tutto il resto 0 | doppie nuove 1, tutto il resto 0 | sì |
| 10 | doppia nel vecchio (`5` poi `7`) contro `7` | doppie vecchie 1 | doppie vecchie 1 | sì |
| 11 | **doppia nel vecchio (`5`, `5`) contro `6`** | doppie 1, **totale cambiato 1** | doppie 1, **totale cambiato 2** | **no (B1)** |
| 12 | **doppia nel vecchio, assente nel nuovo** | **solo vecchie 1** | **solo vecchie 2** | **no (B1)** |
| 13 | chiave solo nel nuovo con `-1` | solo nuove 1, fallite nuova 1 | solo nuove 1, fallite nuova 1 | sì |
| 14 | chiave solo nel vecchio con `-1` | solo vecchie 1, fallite vecchia 1 | solo vecchie 1 | sì (l'awk non ha "fallite nella vecchia") |
| 15 | repo cambiato (`o/r` → `o/q`) | repo cambiati 1 | repo cambiati 1 | sì |
| 16 | solo ordine diverso | tutto 0 | tutto 0 | sì |
| 17 | file cambiato nello stesso repo | stessi repo, file cambiati 1 | stessi repo, file cambiati 1 | sì |
| 18 | **doppia nel vecchio (`0`, `0`) contro `5`** | **da 0 a >0: 1** | **stato cambiato 2** | **no (B1)** |
| 19 | doppia nel vecchio (`o/r`, poi `o/q`) contro `o/q` | tutto 0 | tutto 0 | sì |
| 20 | un repo tolto | repo cambiati 1 | repo cambiati 1 | sì |

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO.** Le correzioni del giro 6 sono giuste e provate per quello che il 29
chiedeva: le 4 uscite rifatte sono uguali a quelle salvate, `0 ↔ 5` e la chiave nuova con `-1` ora danno gli stessi
numeri nei due modi, §8 e il registro dicono quello che i file dicono. Non sono complete sulla frase "stesse definizioni
per ogni voce": con una chiave doppia nel file vecchio o con un file vecchio vuoto i due modi danno ancora numeri
diversi, e "stato cambiato" dell'awk non è la stessa voce dei "passaggi fra zero e non zero" del .py. Sui dati veri
nessuno di questi casi c'è (doppie 0, fallite 0, file non vuoti), quindi nessun numero del documento cambia: per questo
sono bassi.

## Rilievi (con prova)

### B1 — BASSO — `confronta_github.awk` r. 17-18 e 21: con una chiave doppia nel file vecchio l'awk conta la ricerca due volte, il .py una

Prova: r. 18 fa `if (f == 1) ord[++m] = k` per ogni **riga** del vecchio, e r. 21 gira su `ord`; il .py gira sulle
**chiavi** (`chiavi = [k for k in v if k in n]`, r. 20, un dizionario). File finti:
- caso 11, vecchio `A;o;verilator;5;o/r:x` due volte, nuovo `…;6;o/r:x`: .py "totale cambiato: 1", awk "totale cambiato 2";
- caso 12, vecchio con `A` doppia e `Z`, nuovo solo `Z`: .py "solo vecchie 1", awk "solo vecchie 2";
- caso 18, vecchio `…;0;` due volte, nuovo `…;5;o/r:x`: .py "da 0 a >0: 1", awk "stato cambiato 2".
Contraddice `confronta_github.py` r. 5 ("stesse voci, stesse definizioni") e RICONTROLLO r. 135-136 ("con le stesse
definizioni"). Sui dati veri doppie vecchie 0 in tutti e due i modi: nessun numero cambia.
Correzione (provata): a r. 17-18 registrare la chiave in `ord` solo la prima volta:
`if ((f, k) in s) d[f]++; else if (f == 1) ord[++m] = k` e togliere `if (f == 1) ord[++m] = k` da r. 18. Con questa
riga i casi 11, 12, 18 danno 1, 1, 1 come il .py, e le 2 uscite awk vere restano uguali byte per byte (`cmp`,
`/tmp/rev30finti.ShPf/fix.awk`).

### B2 — BASSO — `confronta_github.awk` r. 16: con il file vecchio di 0 byte l'awk scambia vecchio e nuovo

Prova: caso 06 (vecchio vuoto, nuovo con 1 riga): .py "righe lette: vecchie 0, nuove 1 … solo vecchie 0, solo nuove
1"; awk (mawk e nawk) "righe: vecchie 1, nuove 0 … solo vecchie 1, solo nuove 0". `FNR == 1 { f++; next }` non scatta
mai sul file vuoto, quindi il nuovo diventa il file 1. Il 28 e il 29 lo avevano scritto come nota senza voto; ora il
diff dice "stesse voci, stesse definizioni" (`.py` r. 5) e l'intestazione dell'awk elenca i limiti (r. 5, spazi nei
nomi) senza questo. Sui dati veri i file non sono vuoti: nessun numero cambia.
Correzione (provata): sostituire r. 16 con `{ f = (FILENAME == ARGV[1]) ? 1 : 2 }` seguita da `FNR == 1 { next }`:
caso 06 dà "vecchie 0, nuove 1 … solo nuove 1" con mawk e nawk, uscite awk vere uguali (`cmp`,
`/tmp/rev30finti.ShPf/fix2.awk`). Oppure scrivere il limite nell'intestazione dell'awk.

### B3 — BASSO — RICONTROLLO.md r. 134-136 e `confronta_github.py` r. 5: "stesse voci" e "tutti e due contano … passaggi fra zero e non zero": l'awk non ha quella voce

Prova: caso 04 (`-1 → 5`, `5 → -1`, `-1 → vuoto`): .py "da 0 a >0: 0", "da >0 a 0: 0", "fallite in una sola delle
due: 2"; awk "stato cambiato 2" (r. 23 conta ogni cambio fra "zero", "non zero" e "fallita"). La riga di riepilogo
dell'awk quindi non conta i passaggi fra zero e non zero ma la somma di tre voci del .py (da 0 a >0 + da >0 a 0 + fallite
in una sola); il dettaglio riga per riga (`stato cambiato: k: zero -> non zero`) permette di separarli, il riepilogo no.
Allo stesso modo l'awk non stampa "fallite nella vecchia" (caso 14) né "chiavi in comune", che il .py stampa: le voci
non sono le stesse. Sui dati veri tutte queste voci sono 0 nei due modi: nessun numero cambia.
Correzione: in `confronta_github.py` r. 5 "(voci comuni con le stesse definizioni; 'stato cambiato' dell'awk = da 0 a
>0 + da >0 a 0 + fallite in una sola)"; in RICONTROLLO r. 134-135 "passaggi fra zero, non zero e fallita" oppure far
stampare all'awk i due passaggi zero ↔ non zero a parte.

### Note senza voto (nessuna nasconde una differenza sui dati veri)
1. RICONTROLLO r. 303 "gli altri giri non l'hanno guardata": i revisori esterni dei giri 5 e 6 scrivono "Ha rifatto
   tutto" (`mercato/ricontrollo/gstack/revisore-esterno.md` r. 49, 59) senza nominare la prova; non si sa se "tutto" la
   comprenda. Più esatto: "gli altri non la nominano".
2. `confronta_github.py` r. 6: la docstring dice ancora "ricerche con il totale cambiato" senza "con risultati in tutte
   e due" (la riga stampata invece lo dice).
3. `confronta_github.py` con una riga di meno di 4 campi si ferma (`TypeError: int() … 'NoneType'`, caso 21 in
   `/tmp/rev30finti.ShPf/`), l'awk la conta come fallita. Nei 4 CSV veri: 0 righe così.
4. Il totale si confronta come stringa nell'awk (r. 25) e come intero nel .py: "05" e "5" sarebbero diversi solo
   nell'awk. Nei CSV veri la colonna è sempre `-1` o un intero scritto da `github_codice.py`.
5. Fuori dal diff: TEMPO 1h "6-12 minuti l'uno" e RICONTROLLO §8 r. 299 "6-11 minuti"; TEMPO 1e cita solo il giro 1
   fra le gstack che hanno confrontato la prova UVM (§8 ora dice giri 1-2).

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `SESSION_ID 415-1797696657-62ee82db`. Blocchi
  `upgrade-flow` (`UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`) e `telemetry-prompt` **saltati** per istruzione del
  chiamante (resta `TELEMETRY: off`).
- Step 0-1: base fissata dal compito, `DIFF_BASE = dc030ff`, fine `8c52fb6`. `CONTRIBUTOR_MODE: off` (nessuna PR).
  `gstack-review-log --start` per review ed edge-case audit. `gstack-review-precision select --all-specialists`:
  `DIFF_LINES: 180` (col rapporto 29), `REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`.
  `gstack-gate-diff`: `listed=0 eligible=0 inspected=0 unread=0`.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `8c52fb6` ("stesse definizioni nei due confronti
  GitHub, registro e §8 precisi") e da B1, B2 e note del 29. Scope Check: **CLEAN** (B1, B2, note r. 268, docstring,
  spazi nei nomi affrontati; nota sul file vecchio vuoto non affrontata: ora B2).
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk + uscite). Pass 1: SQL, race, LLM, enum, approval:
  non applicabili; Shell Injection: nessun `subprocess`/`eval`; Gate Integrity: niente da leggere. Pass 2: Completeness
  Gaps (B1, B2), Type Coercion at Boundaries (nota 4), Column/Field Name Safety (intestazione uguale nei 4 CSV: pulito).
- Step 2.5: nessun bot di revisione (nessuna PR). Learnings 0; nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: testing (20 casi su file finti più uno a campi corti: B1, B2, B3),
  cross-cutting (testo contro dati e rapporti dei 10 giri: nota 1, nota 5), maintainability (note 2-3), security
  (nessun segreto nel diff; solo file locali), data-migration (CSV invariati, `/tmp/rif` presente), api-contract (righe
  stampate rinominate: nessun programma le legge), design, performance, state-machines, simplification: niente da
  segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 21 casi su file finti con mawk e nawk più le 4 uscite vere;
  correzioni proposte per B1 e B2 provate sugli stessi casi e sulle uscite vere.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: file vuoti, intestazione sola, doppie dai due lati, `-1`, vuoto, `0 ↔ >0`, chiavi da un lato solo, repo
  tolti o cambiati, solo ordine, righe corte, totali non canonici. Rilievi: B1, B2 (e note 3-4).
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 3 issues (0 critical, 3 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 10/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:18 — ord registra ogni riga del vecchio: chiave doppia contata due volte (totale 2 contro 1, solo vecchie 2 contro 1)
[INFORMATIONAL] (confidence: 10/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:16 — file vecchio di 0 byte: vecchio e nuovo scambiati
[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md:134 — "stesse voci" / "passaggi fra zero e non zero": l'awk conta "stato cambiato", che include le fallite
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
