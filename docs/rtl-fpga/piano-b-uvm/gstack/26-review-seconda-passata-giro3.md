# Review gstack, seconda passata, giro 3: correzioni del giro 2 (`git diff 21d2e8d 1858dbd`)

Data: 19/12/2026, 15:10 UTC circa. Ramo `claude/agenti`, HEAD `1858dbd` (uguale a `origin/claude/agenti`). Skill: gstack
`review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md` e sezioni).
Revisore: istanza di Claude lanciata con i file e la domanda. Nessun commit, push o PR; nessun file del repo toccato
tranne questo. La sezione §3-ter di RICONTROLLO (ricerche GitHub, in corso) non è giudicata; API di ricerca codice di
GitHub e `calcoli/github_codice.py` non usati.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `1858dbd` fatta con `git archive` in `/tmp/rev26.aI7C/`):**
  - `python3 -I calcoli/prove.py` da `lab/rtl-fpga/mercato` nella copia: uscita **uguale byte per byte** a
    `dati/prove.csv` del commit (`cmp`);
  - `dati/strumenti-annunci-nuovi.csv`: intestazione 10 colonne; la riga di Western Digital ora ha **10 colonne** (con
    `awk -F';'` e con il modulo `csv`: 56 righe da 10, 1 da 11); `csv.DictReader` dà a Western Digital la colonna `data`
    intera ("... 10-K FY2025 di Western Digital), letto 2026-12-19 (ricontrollo, R4)") e la citazione giusta, nessuna
    chiave `None`; in `prove.csv` le 6 righe di Western Digital finiscono con "letto 2026-12-19 (ricontrollo, R4)"
    (`grep -c` → 6) e hanno 6 colonne come tutte le 769 righe;
  - i gruppi non cambiano: `gruppi.py`, `gruppi.py --senza-sponsor`, `gruppi.awk`, `ricontrollo/terzo_modo.py`,
    `ricontrollo/estrapola.py` ed `estrapola.awk` danno uscite uguali a quelle del repo (`cmp`);
  - `ricontrollo/campione-d1.csv` (15 righe, 7 colonne): prima passata 16 ricerche su 11 aziende; seconda passata
    **15 ricerche su 13 aziende, 9 "extended" e 6 "standard"**; le 10 "senza dati" della prima passata e le 3 "non
    cercate (tempo)" sono le 13 della seconda; 11 + 3 = 14 aziende cercate. RICONTROLLO r. 115 e TEMPO r. 42 dicono
    questi numeri;
  - Fractile: 1 ricerca in `ricerche-seconda-passata.md` e 2 annunci (greenhouse 4874020101 e 4999538101) in
    `fonti-verificate.csv` r. 52-53, come dice RICONTROLLO r. 104;
  - **conto delle soglie di §3-bis** (r. 119-122), rifatto spostando davvero Neuchips da D1 a C1 in una copia di
    `gruppi-per-azienda.csv` e lanciando `estrapola.py`: con fonte 119, D1 98, C1 fuori dalla Cina 83, "serve
    2x − y > 53, minimo x = 27" e "serve x − y > 68, minimo x = 69". Il testo è giusto. (Con anche Flex Logix in C1
    sarebbero 54/28 e 69/70; il testo calcola solo Neuchips e dice perché Flex Logix è vecchia: non è un errore.)
    Neuchips è Taiwan, zona "fuori" (`gruppi-per-azienda.csv`);
  - prova UVM rifatta da chi: `mercato/ricontrollo/gstack/revisore-esterno.md` (giri 1, 2, 3 e 8 la citano) e
    `02-review.md` r. 62-64 (la review gstack del giro 1 l'ha rifatta in `/tmp/ric/`): "4 revisori esterni e una
    revisione gstack" di TEMPO r. 43 e RICONTROLLO r. 55 è giusto;
  - orari: `TZ=UTC git log` di tutti i commit del 19/12. Giri del ricontrollo (da `6835746` a `3667e6f`): 10:38, 6:55,
    6:47, 6:08, 6:41, 11:51, 10:56, 10:00, 7:40, 8:49 → 6-12 su 10 giri. Giri del piano (da `2dbad82` a `e4016c2`):
    17:23, 42:42, 19:50, 15:32, 16:02, 18:41, 13:20, 12:55, 13:36, 11:54, 6:16, 5:33, 5:51 → 6-43, mediana 14, uno solo
    sopra 20. Passo 2 dalle 09:26 alle 12:49 (3 h 23 min). `TZ=UTC stat`: `installa.log` nato 07:51:12, `prepara.log`
    07:54:39-07:54:56, `verilator_bin` 07:56:34. TEMPO r. 12-16, 24-26, 46, 50-51, 58 e STIMA r. 38-44 sono giusti;
  - frasi sorelle rimaste vecchie (`git grep` su "13 ricerche", "11 extended", "92 s", "Fractile (2", "6-15"): nessuna
    fuori dai rapporti di revisione;
  - diff: nessuna chiave, token o file `.env`.
- **NON verificato:** l'ora 14:39:48 della richiesta di Mirco (viene dalla chat, non c'è nel repo né sulla macchina);
  i conteggi del revisore esterno del giro 2 scritti in `revisore-esterno.md` (0/0/1/4: il suo rapporto intero non è nel
  repo); le pagine web (non rilette); §3-ter (escluso dal compito).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** Tutti i rilievi del giro 2 sono chiusi e le correzioni sono vere.

## Rilievi del giro 2: chiusi?

| Rilievo | Stato | Prova |
|---|---|---|
| 25-M1 ";" nella nota di Western Digital, data tagliata in `prove.csv` | chiuso | riga a 10 colonne; `prove.csv` rifatto = commit; 6 righe con la data intera |
| 25-B1 TEMPO "13 ricerche in più" | chiuso | TEMPO r. 42 "15 ricerche in più su 13 aziende" = CSV |
| 25-B2 RICONTROLLO "11 extended" | chiuso | r. 115 "9 'extended'" = CSV |
| 25-B3 "92 s" senza fonte | chiuso | tolto da TEMPO r. 43; `git grep "92 s"` vuoto nei file del lavoro |
| 25-B4 Fractile "2 ricerche" | chiuso | r. 104 "1 ricerca, 2 annunci" = `ricerche-seconda-passata.md` e `fonti-verificate.csv` |
| nota 25: 14:39 / 14:40 | chiuso | TEMPO r. 3 e r. 63: 14:39:48 tutti e due |
| esterno giro 2: STIMA con 6-15 e `9261a5e` | chiuso, con un resto (B1 sotto) | STIMA r. 39 `e4016c2` 12:49; r. 43 "6-43 (mediana 14)" giusto |
| esterno giro 2: Neuchips e Flex Logix in D1 | scritto con il motivo, conto giusto | §3-bis r. 119-122, conto rifatto sopra |

## Rilievi (con prova)

### B1 — BASSO — `docs/rtl-fpga/piano-b-uvm/STIMA.md` r. 34-36: "fino al giro 5 ... 6-12 minuti per giro", ma i giri 1-5 sono durati 6-11 minuti

La frase parla del passo 1 "fino al giro 5 di revisione" (07:49-08:37). Prova (`git log -1 --format=%ct` sui commit
`6835746 8304d44 54a2e4d ffc61c0 bcdaa54 483ed91 1674534`, differenze):
```
giro 1: 10:38   giro 2: 6:55   giro 3: 6:47   giro 4: 6:08   giro 5: 6:41   giro 6: 11:51
```
Il "12" è il giro 6, che finisce alle 08:49, dopo le 08:37 della frase. Per lo stesso tratto RICONTROLLO §8 r. 283-287
dice "6-11 minuti": i due file ora si contraddicono. Nessun numero della conclusione cambia.
Correzione: in STIMA r. 36 "6-11 minuti" (o "6-12 minuti sui 10 giri", che è il numero di TEMPO r. 24 e r. 46).

### Note fuori bersaglio (nessun voto)
- RICONTROLLO §8 r. 290 dice "le revisioni gstack del giro 1" (plurale); §2 r. 55 e TEMPO r. 43 dicono "una". Solo
  `02-review.md` ha rifatto la prova; `01-plan-ceo-review.md` r. 33 ha confrontato i log delle 08:01-08:02, che sono
  quelli della prima stesura. Riga non toccata dal diff.
- `strumenti-annunci-nuovi.csv` r. 17 (Nordic Semiconductor) ha ancora 11 campi (";" dentro la citazione):
  preesistente, già segnalato al giro 2; in `prove.csv` la sua data resta "copia senza data", nessun effetto.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `SESSION_ID 415-1797692783-b715431f`. Due blocchi
  una tantum: aggiornamento di gstack (1.111.7.0 → 1.113.1.0) **non fatto** (il compito lo vieta); domanda sulla
  telemetria **non fatta** (impostazione dell'account, caso 2 di "Autorizzazione"; resta `TELEMETRY: off`). Deciso da
  Claude, da rivedere.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 21d2e8d`, HEAD `1858dbd`, `BASE_REFRESH: fresh`;
  `CONTRIBUTOR_MODE: off` (nessuna PR). `gstack-review-log --start` per review ed edge-case audit.
  `gstack-review-precision select --all-specialists`: `DIFF_LINES: 208`, `REVIEW_MODE: multi-agent`.
- Step 1.5: `Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches)`;
  intenzione dal messaggio di `1858dbd` e dai rilievi del giro 2. Scope Check: **CLEAN**; Diff read: full (7 file);
  Undeclared behavior changes: none (il solo comportamento cambiato, la colonna `data` di `prove.csv`, è dichiarato).
- Step 2: checklist, `blocker-gate.md`, `secondary-flows.md` letti. `PR type: mixed` (docs + dati CSV). Pass 1: SQL,
  race, LLM, shell injection, enum: non applicabili (nessun codice cambiato); Gate Integrity: `GATE_SUMMARY: listed=0
  eligible=0 inspected=0 unread=0`. Pass 2: Column/Field Name Safety (colonne del CSV: pulito), Completeness Gaps (B1).
  `gstack-banned-terms`: nessuna lista. `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (base a commit fisso).
- Step 2.5: `REVIEW_BOTS: skip (gh not logged in)`.
- Step 3.6: learnings: nessuna; `cross_project_learnings` non impostato: lasciato così, senza cambiare la configurazione
  (deciso da Claude, da rivedere). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**: in
  questa istanza non c'è lo strumento Agent. Applicati da me uno per uno: security (nessun segreto), data-migration
  (riga del CSV riparata senza perdere dati; consumatori di `prove.csv` Python e awk rifatti: uguali), testing (conti
  rifatti in due e tre modi), cross-cutting (testo contro CSV e orari: B1); api-contract, design, performance,
  state-machines, maintainability, simplification: niente da applicare (nessun codice). Copertura ridotta rispetto alla skill.
- Step 4.7 (QA esplorativa, superficie "functional", 5 minuti): catture `gstack-qa-evidence` in `/tmp/rev26.aI7C/qa/`:
  001 `prove.csv` rifatto uguale (pass), 002 colonne e data di Western Digital (pass), 003 soglie con Neuchips in C1
  (pass), 004 ricerche 15/13/9 (pass), 005 giri 1-6 del ricontrollo (fail → B1). `materialize`: verdetto "fail" per la 005.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; nessun rilievo oltre B1.
- Step 5: sola lettura per il compito: nessuna correzione applicata. Nessuna decisione "skipped" precedente da riusare.
- Step 5.8: registri `gstack-review-log` scritti: review `issues_found` (1 basso), `completed:false` (specialisti non
  indipendenti); edge-case `in-host`.

Pre-Landing Review: 1 issue (0 critical, 1 informational)
[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/piano-b-uvm/STIMA.md:36 — "6-12 minuti" per i giri 1-5, misurati 6-11
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
