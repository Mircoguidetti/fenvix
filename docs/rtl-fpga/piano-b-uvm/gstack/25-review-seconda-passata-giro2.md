# Review gstack, seconda passata, giro 2: correzioni del giro 1 (`git diff 8db6bf8 21d2e8d`)

Data: 19/12/2026, 15:05 UTC circa. Ramo `claude/agenti`, HEAD `21d2e8d`. Skill: gstack `review`, modalità "full review"
con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude
lanciata con i file e la domanda. Nessun commit, push o PR; nessun file del repo toccato tranne questo.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; uscite in `/tmp/rev25.y3X4/`, copia di `21d2e8d` fatta con `git archive`):**
  - gli 11 comandi di conto di `MERCATO.md` §9: **12 file su 12 uguali byte per byte** a quelli del repo
    (`aziende-tutte.csv`, `prove.csv`, `gruppi-per-azienda.csv` e 9 uscite di `calcoli/`);
  - i programmi di `ricontrollo/` secondo le loro righe "Uso" (c1_dettagli py e awk, c1_emulatore, campione,
    conta_d1_github, costo_terzo, estrapola py e awk, intervalli, terzo_modo con e senza sponsor): **11 su 11 uguali**;
    `terzo_modo.py --per-azienda`: stesso gruppo di `gruppi-per-azienda.csv` per tutte le 280 aziende (Western Digital: B);
  - numeri dei gruppi: A 6 (3 fuori dalla Cina), B 12, C1 83 (82 fuori), senza sponsor A 6 e B 10, emulatore
    nominato da 69 su 117 fuori dalla Cina, A+B fuori 15, rapporto e soglie 27 e 68 (`uscita_estrapola.txt`);
  - coerenza di A 6 / B 12 / A+B 18 con `grep` in tutti i `.md` di `docs/` e `lab/rtl-fpga/mercato/`: le sole cifre
    vecchie (A 7, B 11) restano nelle frasi storiche "prima/dopo R3" di RICONTROLLO §1, §6 (R3) e §7, giuste come storia;
  - orari: `TZ=UTC git log --date=format-local:%H:%M` di tutti i commit del 19/12 (giri del ricontrollo 10, 7, 7, 6, 7,
    12, 11, 10, 7, 9 minuti: 6-12; giri del piano 17, 43, 20, 15, 16, 19, 13, 13, 14, 12, 6, 6, 6: 6-43, mediana 14, uno
    solo sopra 20; passo 1 fino a `3667e6f` 09:26; passo 2 fino a `e4016c2` 12:49); `TZ=UTC stat` su
    `/home/claude/installa.log` (nascita 07:51:12), `prepara.log` (07:54:39-07:54:56), `src-verilator` (07:51:39),
    `configure` (07:51:42), `verilator_bin` (07:56:34): TEMPO r. 12-16 è giusto; `STIMA.md` r. 15 dice davvero "circa 30 min";
  - CSV: colonne di `fonti-verificate.csv` (64 righe, 6 colonne), `campione-d1.csv` (16 righe, 7 colonne col modulo
    `csv`), `strumenti-annunci-nuovi.csv` (rilievo M1);
  - campione C1 di 8: `random.Random(19122026).sample(sorted(nomi), 8)` sulle 36 dà le 8 aziende scritte;
  - rilievi del giro 1 (file 23, 24 e `revisore-esterno.md`): uno per uno, tabella sotto;
  - l'annuncio di Western Digital su SmartRecruiters (WebFetch): elenca "SanDisk®", "Sorry, this job has expired",
    "Expertise with Cadence, Siemens and/or Synopsys emulators", nessuna data;
  - diff: nessuna chiave, token o file `.env`.
- **NON verificato:** il 10-K di Western Digital (data della separazione di Sandisk) non l'ho riletto: è RIPORTATO dal
  giro 1; `calcoli/github_codice.py` e la sezione §3-ter (esclusi dal compito); la prova UVM e slang di §9 (non chiesta);
  le altre pagine web della seconda passata; i dettagli dei 2 medi e 6 bassi del revisore esterno del giro 1 (nel repo
  c'è solo il riassunto in `revisore-esterno.md` r. 204-220: ho controllato le voci di quel riassunto).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO.** I rilievi del giro 1 sono chiusi; una correzione (data di Western
Digital) ha rotto una riga del CSV (M1). I numeri dei gruppi sono giusti e uguali dappertutto.

## Rilievi del giro 1: chiusi?

| Rilievo | Stato | Prova |
|---|---|---|
| 23-M1 durata dei giri | chiuso | TEMPO r. 22-25, 45, 57 = intervalli dei commit (sopra) |
| 23-M2 compilazione di Verilator | chiuso | TEMPO r. 12-16, 42 = date `stat` |
| 23-M3 MERCATO r. 344 e §10-bis | chiuso | r. 344 "6 aziende in A e 12 in B"; r. 447-449 nuove |
| 23-M4 RICONTROLLO e campione D1 | chiuso, con 2 bassi (B2, B4) | "In breve", §1, §4, §5, §6 (R4, R5), §8 aggiornati; `campione-d1.csv` con 3 colonne nuove; `ricerche-seconda-passata.md` |
| 23-B1 fine del passo 2 | chiuso | TEMPO r. 49-50: `e4016c2` 12:49 |
| 24-R1 "ISA v2" a CONTROLLO r. 210 | chiuso | `perl` su "ISA\s+v2": restano solo CONTROLLO r. 165 e PIANO-v4 r. 293, note volute |
| 24-R2 = 23-M3 | chiuso | come sopra |
| 24-R3 data dell'annuncio WD | chiuso nel testo, ma con un errore nuovo nel CSV | M1 |
| 24-R4 ISA.md r. 218 | scritto con il motivo (fuori bersaglio) | `revisore-esterno.md` r. 217-220 |

## Rilievi (con prova)

### M1 — MEDIO — `lab/rtl-fpga/mercato/dati/strumenti-annunci-nuovi.csv` r. 26: la nota nuova ha un ";" senza virgolette, la riga ha 11 colonne e `prove.csv` perde la data di lettura

La correzione di 24-R3 ha scritto nella colonna `data`: "... (elenca SanDisk fra i marchi; separazione di Sandisk
completata il 21/02/2025, ...), letto 2026-12-19 (ricontrollo, R4)". Il ";" è il separatore del file.
Prova:
```
$ awk -F';' 'NF!=10{print FILENAME": riga "NR": "NF" campi: "$1}' dati/strumenti-annunci-nuovi.csv
dati/strumenti-annunci-nuovi.csv: riga 17: 11 campi: Nordic Semiconductor
dati/strumenti-annunci-nuovi.csv: riga 26: 11 campi: Western Digital
$ git show 8db6bf8:lab/rtl-fpga/mercato/dati/strumenti-annunci-nuovi.csv | awk -F';' 'NF!=10{print NR": "$1}'
17: Nordic Semiconductor
```
Con `csv.DictReader` (come legge `calcoli/prove.py` r. 72-78) la riga dà `data` = "copia senza data | annuncio scaduto
senza data ma scritto prima del 21/02/2025 (elenca SanDisk fra i marchi", `citazione` = la seconda metà della nota, e la
citazione vera ("using UVM methodology" / "Expertise with ... emulators") finisce nella chiave `None`.
Effetto, misurato: `dati/prove.csv` (rifatto da `prove.py`, uguale a quello del repo) ha nelle 6 righe di Western
Digital la colonna `data` tagliata a "...(elenca SanDisk fra i marchi" (`grep -c "elenca SanDisk fra i marchi$"
dati/prove.csv` → 6): parentesi aperta, e niente più "letto 2026-12-19 (ricontrollo, R4)", che a `8db6bf8` c'era.
`MERCATO.md` r. 26-29 dice come verificato che la data è "quella della fonte quando c'è, altrimenti 'senza data' con il
giorno di lettura": per Western Digital in `prove.csv` non è più vero. **Nessun numero cambia** (le colonne degli
strumenti vengono prima; `terzo_modo.py` r. 80-81 riattacca i campi in più alla citazione).
Riga sorella preesistente (fuori dal diff, senza effetto sulla data): Nordic Semiconductor r. 17, ";" dentro la citazione.
Correzione: nella nota di r. 26 mettere "," al posto di ";" (o le virgolette sul campo), rifare
`python3 -I calcoli/prove.py > dati/prove.csv` e controllare 10 colonne con l'`awk` sopra.

### B1 — BASSO — `docs/rtl-fpga/piano-b-uvm/TEMPO.md` r. 41: "13 ricerche in più" contro le 15 di RICONTROLLO e del CSV

TEMPO, tabella 1d: "cercate le 3 mancanti e ricercate le 10 senza dati (13 ricerche in più)". RICONTROLLO r. 115
(corretto in questo diff): "15 ricerche in più su 13 aziende". Prova sul CSV:
```
$ python3 -I -c "...righe con seconda_passata_19_12_ricerche, divise su ' | '..."
13 15 9      # aziende, ricerche, extended
```
Il 13 è il numero di aziende, non di ricerche. Correzione: "15 ricerche in più su 13 aziende".

### B2 — BASSO — `docs/rtl-fpga/mercato/ricontrollo/RICONTROLLO.md` r. 115: "11 'extended'", nel CSV sono 9

Stessa prova di B1: delle 15 ricerche della seconda passata 9 sono "(extended)" e 6 "(standard)" (Phison 1+1, GreenWaves
1+1, Flex Logix 0+1, Mastiska, HyperX Logic, GrAI Matter Labs 0+1, le altre 7 una "extended" ciascuna).
Correzione: "9 'extended'".

### B3 — BASSO — `docs/rtl-fpga/piano-b-uvm/TEMPO.md` r. 42: "prova rifatta (92 s)" è un numero tolto al giro 1 del ricontrollo perché non verificabile

Il "92 s" era in RICONTROLLO alla prima stesura (`git show 6835746`: "Tempo di `esegui.sh`: 92 s") ed è stato tolto in
`8304d44` dopo il rilievo di `mercato/ricontrollo/gstack/02-review.md` r. 141: "il tempo '92 s' (`/tmp/ric/esegui.out`
è vuoto: non verificabile)". Ora torna in TEMPO senza fonte, in un file che in cima dice MISURATI solo orari dei
commit, `stat` e contenuto dei file. Nessun log del repo o di `/home/claude/uvmprova` lo dà (i log lì sono della
rifatta delle 12:18 dei revisori; `obj_ex.log` dice "Walltime 89.084 s" per il solo esempio Antmicro).
Correzione: togliere "(92 s)" o scriverlo come "non verificabile".

### B4 — BASSO — `lab/rtl-fpga/mercato/ricontrollo/ricerche-seconda-passata.md` r. 7-8: per Fractile c'è 1 ricerca, RICONTROLLO ne dichiara 2

RICONTROLLO r. 104: "Fractile (2 ricerche e un secondo annuncio)"; r. 118 (in questo diff): "Le ricerche per il gruppo
A sono in `ricerche-seconda-passata.md`". Il file nuovo elenca per Fractile una sola ricerca ("Fractile AI chip FPGA
prototyping emulation verification job"). Una delle due ricerche dichiarate non è salvata, oppure il "2" è sbagliato.
Correzione: aggiungere la seconda ricerca o scrivere "1 ricerca".

### Nota fuori bersaglio (nessun voto)
- TEMPO r. 3 dice la richiesta di Mirco alle 14:39 UTC, r. 62 alle 14:40: righe non toccate dal diff.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Due blocchi una tantum: aggiornamento di gstack
  (1.111.7.0 → 1.113.1.0) **non fatto** (il compito lo vieta); domanda sulla telemetria **non fatta** (impostazione,
  caso 2 di "Autorizzazione"; resta `TELEMETRY: off`). Deciso da Claude, da rivedere.
- Step 1: base fissata dal compito, `DIFF_BASE = 8db6bf8`, HEAD `21d2e8d`, `BASE_REFRESH: fresh`;
  `CONTRIBUTOR_MODE: off` (nessuna PR). `gstack-review-log --start` per review ed edge-case audit.
- Step 1.5: nessun piano legato al ramo (`Plan completion audit: not run`); intenzione dai messaggi dei commit
  `f70c6dd` e `21d2e8d` e dai rilievi del giro 1. Scope Check: nessuna deriva (12 file, tutti legati ai rilievi);
  correzioni mancanti: B1, B4; correzione con effetto non voluto: M1.
- Step 2: checklist letta. PR type: **mixed** (docs + dati CSV). Pass 1: SQL, race, LLM, shell injection: non
  applicabili; Enum completeness: nessun valore nuovo; Gate Integrity: `GATE_SUMMARY: listed=0 eligible=0 inspected=0
  unread=0`. Pass 2: Column/Field Name Safety → M1; Completeness Gaps → B4. `gstack-banned-terms`: nessuna lista.
  `gstack-approval-classes`: non eseguibile (`APPROVAL_SOURCE_UNAVAILABLE`, base a commit fisso).
- Step 2.5: nessuna PR, nessun commento di bot.
- Step 3.6: learnings: nessuna; `cross_project_learnings` non impostato: lasciato così, senza cambiare la configurazione
  (deciso da Claude, da rivedere). Aside non installato (`NEEDS_ASIDE`); una pagina riletta con WebFetch.
- Step 4.5 (Review Army): `gstack-review-precision select --all-specialists` → "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." **Non lanciati come istanze separate**: in questa istanza non c'è lo strumento Agent. Applicati da me
  uno per uno: security (nessun segreto, nessun input nuovo), data-migration (il formato del CSV: M1), api-contract,
  design, performance, state-machines (non applicabili), testing (i conti hanno due o tre modi, rifatti qui),
  maintainability e simplification (niente), cross-cutting (confronto fra testo, CSV e uscite: B1, B2, B4). Copertura
  ridotta rispetto alla skill.
- Step 4.7 (QA esplorativa, superficie "functional", 5 minuti): catture con `gstack-qa-evidence` in
  `/tmp/rev25.y3X4/qa/` (`exploration-002.json` … `004.json`): 001 gruppi A 6 B 12 (pass), 002 colonne del CSV (fail →
  M1), 003 data tagliata in `prove.csv` (fail → M1), 004 ricerche 13/15/9 (fail → B1, B2).
- Step 4.8 (edge-case audit): `CODEX_MODE: not_installed`; audit fatto in questa istanza (nessuna istanza separata
  possibile); niente oltre M1.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: registri `gstack-review-log` scritti: review `issues_found`, `completed:false` (specialisti non
  indipendenti, QA con fail); edge-case `in-host`.

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
