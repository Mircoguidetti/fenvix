# Review gstack, seconda passata: citazioni ISA (a096980) e conti del mercato dopo R4 (8db6bf8, parte `lab/`)

Data: 19/12/2026, 14:55 UTC circa. Ramo `claude/agenti`, HEAD `8db6bf8`. Skill: gstack `review`, modalità "full review"
con `--all-specialists` (file `/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude
lanciata con i soli file e la domanda. Nessun commit, push o PR; nessun file del repo toccato tranne questo.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi, uscite in `/tmp/rev24.8BDz/`, copia pulita di HEAD fatta con `git archive`):**
  - tutti i comandi di `docs/rtl-fpga/mercato/MERCATO.md` §9 tranne i due esclusi qui sotto (11 comandi: elenco
    aziende, prove, gruppi con e senza sponsor, gruppi in awk, velocità ×2, costo ×2, piccoli ×2): **12 file su 12
    uguali byte per byte** a quelli del repo (compresi `dati/aziende-tutte.csv`, `dati/prove.csv`,
    `dati/gruppi-per-azienda.csv`);
  - tutti i programmi di `lab/rtl-fpga/mercato/ricontrollo/` secondo le righe "Uso" (c1_dettagli py e awk,
    c1_emulatore awk, campione, conta_d1_github py e awk, costo_terzo, estrapola py e awk, intervalli, terzo_modo con e
    senza sponsor): **12 uscite su 12 uguali** a quelle del repo; in più `terzo_modo.py --per-azienda` dà la stessa
    coppia azienda → gruppo per tutte le 280 aziende (Western Digital: B);
  - `ricontrollo/fonti-verificate.csv`: 64 righe, tutte con 6 colonne (lettura con il modulo `csv` di Python e con
    `awk`); le 25 righe nuove dicono, nella colonna `cosa_dice_il_repo`, gli stessi strumenti che
    `dati/gruppi-per-azienda.csv` dà a quelle aziende (24 aziende controllate una per una);
  - le due pagine chiave di R4/R5 rilette con WebFetch: l'annuncio di Western Digital su SmartRecruiters ("Emulation
    Engineer", Longmont, "Sorry, this job has expired", nessuna data, "Expertise with Cadence, Siemens and/or Synopsys
    emulators") e l'annuncio di Tenstorrent ("Emulator experience (e.g. Palladium, Veloce, ZeBu, HAPS, custom FPGA
    emulation solutions)", Verilator non nominato): le citazioni del CSV ci sono;
  - commit `a096980`: ogni riga nuova di `contratti/ISA.md` citata (r. 52, 57, 65-67, 153-154, 7, 194) letta nel file
    di oggi, e ogni riga vecchia (r. 41, 46, 54-56, 135-136, 5, 175) letta nella versione 1
    (`git show 34f4103~1:docs/rtl-fpga/contratti/ISA.md`); ricerca di "ISA v2" anche spezzato a capo nei 4 file
    toccati e in tutti i `.md`/`.py` di `docs/` e `lab/`; `ricorrenze.py` si compila e `LAT` resta 14;
  - diff dei due commit: nessuna chiave, token o file `.env`.
- **NON verificato:** `calcoli/github_codice.py` (escluso dal compito: quota di GitHub condivisa) e la prova UVM e
  slang di §9 (servono cartelle e un ambiente in `/home/claude/` che il compito non chiedeva); le altre 22 pagine nuove
  di `fonti-verificate.csv` non le ho rilette sul web; i file `docs/` del commit `8db6bf8` (MERCATO.md, RICONTROLLO.md,
  TEMPO.md) sono fuori dal bersaglio: li ho letti solo dove servivano a confrontare i numeri dei programmi (da qui il
  rilievo R2).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO** (uno dei bassi è fuori bersaglio, in un file che nessuno dei due
commit tocca).

Risposte alle domande del compito:
1. Le righe nuove di `ISA.md` dicono quello che il testo che le cita attribuisce loro; le righe vecchie erano quelle
   giuste nella versione 1. "ISA v4" per lo scambio sovrapposto e `isa` = 3 per la regola degli ingressi sono coerenti
   con `ISA.md` §9 (r. 218-221). Il nome nuovo è usato ovunque nei 4 file **tranne una volta** (R1).
2. Tutti i conti rifatti danno gli stessi file del repo. Il CSV è sano. Una cifra di MERCATO.md non segue i programmi
   (R2).

## Rilievi

### R1 — BASSO — `docs/rtl-fpga/controllo-piano/CONTROLLO.md` r. 209-210: resta un "ISA v2" spezzato a capo

Testo (r. 208-210):
```
Con l'ISA v4 (due cicli in volo, stato in doppia copia, r. 282-287) la regola "a motore fermo fra due Vcycle" va
riscritta: la lettura deve prendere la copia del ciclo giusto. Si stima con l'ISA v4, come gli altri costi che l'ISA
v2 porta (r. 286-287).
```
Prova: `perl -0ne 'while(/ISA\s+v2/g){...}'` sui 4 file toccati trova PIANO-v4.md:293, CONTROLLO.md:165 (le due note
volute "fino al 19/12 'ISA v2'") e **CONTROLLO.md:210** (cattura QA 004). Il commit ha cambiato "l'ISA v2" in "l'ISA v4"
alla r. 209 ma non la "v2" a capo della r. 210. Ora "ISA v2" è il banco diviso, che non porta costi di doppia copia.
Danno basso: la frase parla chiaramente dello stesso lavoro. Correzione: "l'ISA v4 porta".

### R2 — MEDIO — `docs/rtl-fpga/mercato/MERCATO.md` r. 344: "7 aziende in A e 11 in B" dopo R4

Testo (r. 343-344): "**Il mercato è troppo piccolo? ...** 7 aziende in A e 11 in B, contate da fonti pubbliche, ...".
Prova: `calcoli/uscita_gruppi.txt` (rifatto uguale) dà `A;3;3;6` e `B;12;0;12`; lo stesso file dice 6 e 12 alla r. 45
("6 senza emulatore né FPGA nominati ... e 12 con un emulatore") e alla r. 353 ("delle 6 in A"). `git blame -L 344,345`
dà il commit `e083c4dc` delle 09:10: la riga è di prima di R4 e il commit `8db6bf8` non l'ha aggiornata. È nel giudizio
da CEO (§7) che Mirco legge: due cifre diverse per lo stesso gruppo nello stesso paragrafo. Il totale (18) e la
conclusione non cambiano. Correzione: "6 aziende in A e 12 in B". Il file è nel commit 8db6bf8 ma fuori dalla parte
`lab/` del bersaglio: lo segnalo perché contraddice l'uscita dei programmi che il compito chiedeva di confrontare.

### R3 — BASSO — `lab/rtl-fpga/mercato/dati/strumenti-annunci-nuovi.csv` r. 26 e `ricontrollo/fonti-verificate.csv` r. 51: l'annuncio di R4 è di prima del 21/02/2025, non "senza data"

Prova: la pagina SmartRecruiters (WebFetch del 19/12) elenca "SanDisk®" fra i marchi di Western Digital; Western Digital
ha completato la separazione di Sandisk il 21/02/2025 ("On February 21, 2025 (the "Separation Date"), we completed the
separation of our HDD and Flash business units", 10-K FY2025, sec.gov,
`Archives/edgar/data/106040/000010604025000038/wdc-20250627.htm`). Quindi l'annuncio è stato scritto prima di quella
data: almeno 22 mesi fa, e quando l'azienda faceva ancora anche la memoria flash. Il repo scrive "annuncio scaduto senza
data". Per Flex Logix lo stesso ricontrollo segna l'età dell'annuncio ("sarebbe C1 (annuncio del 2022)"). Danno basso:
Western Digital non è una startup, non entra nella riga del piano, e A+B resta 18; ma la prova che l'ha spostata in B è
vecchia quanto le altre sue prove (sponsor "passato senza data"). Correzione: nella nota, "scritto prima del 21/02/2025
(Sandisk ancora marchio di Western Digital)".

### R4 — BASSO, fuori bersaglio — `docs/rtl-fpga/contratti/ISA.md` r. 218: "`PIANO-v4.md` r. 396" non è più la riga giusta

Prova: la riga "Regola nell'ISA: con il giro di N Vcycle" di PIANO-v4.md è alla r. 396 nei commit del 17-18/12
(`03b06cd` ... `95f13e0`), alla 402-404 nei commit del 19/12 mattina e alla **406** dopo `a096980` (ciclo
`git show <c>:docs/rtl-fpga/PIANO-v4.md | grep -n`). ISA.md non dice a quale commit si riferisce il numero. Nessuno dei
due commit tocca ISA.md (è del thread N4): lo segnalo solo perché il compito chiedeva la coerenza con §9.
Correzione possibile: "r. 396 al 18/12 (oggi r. 406)", da chi tiene ISA.md.

## Cose controllate che reggono (nessun rilievo)

- `PIANO-v4.md` r. 291-294: r. 65-67 di ISA.md contengono "al Vcycle dopo non resta niente in volo" (r. 66) e "Fra due
  Vcycle ... l'host consegna i valori degli `XSEND`" (r. 67); r. 153-154 "L'host consegna tutti i valori fra due Vcycle".
  Nella v1 le stesse frasi sono alle r. 55-56 e 135.
- `PIANO-v4.md` r. 406: r. 7 di ISA.md ("ogni cambio alza la versione (`isa` nel JSON del programma)") e r. 194
  (campo `isa`, oggi "= 2"); nella v1 r. 5 e r. 175 (`isa` (= 1)). `modello_rif.py` r. 59 accetta solo `isa` intero = 1:
  la citazione regge. "ISA §6" per "un ingresso non scritto per un ciclo è un errore": r. 161, vero.
- `CONTROLLO.md` r. 206: r. 57 di ISA.md è "Caricamento (una volta)", nella v1 r. 46. Le righe di PIANO-v4.md citate in
  CONTROLLO.md (r. 282-287, 310-318, 291-293) seguono la regola scritta in cima al file ("r." = riga al commit
  `924dc4a`): non sono rilievi.
- `luce-giro4/RISULTATO.md` r. 30 e `ricorrenze.py` r. 39: r. 52 di ISA.md è la latenza L, default 14 (v1: r. 41).
- `isa` = 3 per la regola degli ingressi e "il numero dopo" (v4) per lo scambio sovrapposto: è quello che dice ISA.md
  §9 r. 220-221; PIANO-v4.md r. 293 e r. 406 e CONTROLLO.md r. 165 dicono lo stesso.
- Dati del mercato: Western Digital in `gruppi-per-azienda.csv` ora `...;1;0;1;0;1;0;B` (emulatore 1); i numeri nuovi
  (A 6, B 12, A fuori 3, "C1 senza emulatore / A" 36/3 = 12,00, "A: 3 su 118 (2,5%)", 3 × 217/118 = 5,5) escono uguali
  dai programmi in Python, in awk e dal terzo modo.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Due blocchi una tantum: aggiornamento di gstack
  (1.111.7.0 → 1.113.1.0) **non fatto** (il compito lo vieta); domanda sulla telemetria **non fatta** (è un'impostazione
  dell'account di Mirco, caso 2 di "Autorizzazione": resta spenta, `TELEMETRY: off`).
- Step 1: base fissata dal compito, `DIFF_BASE = e015fe7` (genitore di `a096980`); `CONTRIBUTOR_MODE: off` (nessuna PR).
- Step 1.5 (plan-completion): nessun piano legato al ramo (`Plan completion audit: not run`); fonti di intenzione = i
  messaggi dei due commit e il compito. Scope Check: **DRIFT DETECTED** in senso stretto: R1 (rinomina incompleta) e R2
  (cifra non aggiornata). Diff letto per intero (20 file). Nessun cambio di comportamento non dichiarato: l'unico file di
  codice toccato cambia un commento.
- Step 2: checklist letta. PR type: **mixed** (docs + dati + uno script Python). Pass 1 (SQL, race, LLM, shell injection,
  enum, gate integrity): non applicabili tranne Gate Integrity (`GATE_SUMMARY: listed=0 eligible=0 ...`: nessun test,
  CI o soglia toccati). `gstack-banned-terms`: nessuna lista. `gstack-approval-classes`: non eseguibile (nessun
  `origin/<base>` per un commit fisso; nessuna classe dichiarata nel repo).
- Step 2.5: nessuna PR, nessun commento di bot.
- Step 3.6: ricerca web fatta con WebFetch e WebSearch (Aside non installato), solo su fonti pubbliche, senza nomi del
  progetto.
- Step 4.5 (Review Army): `gstack-review-precision select --all-specialists` → "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." **Non ho potuto lanciarli come istanze separate**: in questa istanza non c'è lo strumento Agent, e
  `claude -p` nel contenitore risponde "Authentication error · Claude Code isn't signed in". Li ho applicati io, uno
  per uno, sulle checklist in `review/specialists/`: security (nessun segreto nel diff, nessun input esterno nuovo),
  data-migration, api-contract, design, performance, state-machines: non applicabili (niente database, API, interfacce,
  stati); testing: i programmi non hanno test ma la regola del progetto (due o tre modi indipendenti) è rispettata e
  rifatta qui; maintainability: commento di `ricorrenze.py` coerente con il codice, nessun codice morto; simplification:
  niente da togliere; cross-cutting: confronto fra uscite dei programmi e testo (da qui R2). Copertura degli specialisti
  quindi **ridotta** rispetto alla skill (stessa istanza, non indipendente).
- Step 4.7 (QA esplorativa, superficie "functional"): 4 catture con `gstack-qa-evidence` in `/tmp/rev24.8BDz/qa/`
  (checkpoint `exploration-002.json`, `exploration-003.json`, `exploration-004.json`): 001 gruppi.py rifatto uguale
  (pass), 002 secondo e terzo modo uguali (pass), 003 `ricorrenze.py` solo commento e `LAT` = 14 (pass), 004 "ISA v2"
  rimasto (fail → R1). Verdetto della materializzazione: `fail` (per R1). Contratti di input non validi non provati: i
  commit non cambiano il codice dei programmi.
- Step 4.8 (edge-case audit): `CODEX_MODE: not_installed`, revisore esterno della skill non disponibile; l'audit l'ho
  fatto io nella stessa istanza (da qui R3 e R4). Revisione strutturata Codex: non disponibile.
- Step 5 (Fix-First): modalità sola lettura per il compito: nessuna correzione applicata, i 4 rilievi restano aperti per
  chi ha fatto i commit.
- Step 5.8: registri `gstack-review-log` scritti con `completed:false` (specialisti non indipendenti, verdetto QA
  `fail` per R1), `status: issues_found`.

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
