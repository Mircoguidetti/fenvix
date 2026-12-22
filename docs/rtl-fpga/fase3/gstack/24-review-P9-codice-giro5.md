# Fase 3, P9 (CL per la shell F2): `review` gstack del codice, giro 5 (22/12/2026)

Bersaglio: le correzioni dopo il giro 4, `git diff 76ce0e46 70452f6c -- lab/rtl-fpga/fase3
docs/rtl-fpga/contratti/CL.md docs/rtl-fpga/fase3/P9-shell-F2-risultati.md` (4 file, +45 −7: `test_cl.py` +20 −2,
`test_guasti_cl.py` +12, `CL.md` una riga, `P9-shell-F2-risultati.md`). HEAD `333b4b6a` è un merge che sul bersaglio
non cambia niente (`git diff 70452f6c HEAD` tocca solo `isa-v4`; working tree pulito). RTL, host e top F2 non sono
cambiati (`git diff --stat 76ce0e46 70452f6c -- lab/rtl-fpga/fase3/rtl lab/rtl-fpga/fase3/host lab/rtl-fpga/fase3/f2`
vuoto). Rilievi del giro 4: `23-review-P9-codice-giro4.md` (0/0/0/3) e `revisore-esterno-P9-codice-giro4.md`
(0/0/0/2). Lavoro mio solo in `/tmp/gstack-p9-giro5/` (copia `repo/` = `git archive 70452f6c`, librerie in
`FNXR_CARTELLA=/tmp/gstack-p9-giro5/costruito`, `TMPDIR` lì sotto). Nel repo ho scritto solo questo file. `/tmp/p9/`
solo letto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato leggendo**: tutto il diff del bersaglio; `fnx_cl.sv` r. 115-120 (`e_avvio`) e r. 280-345 (bit 2, ponte
  OCL, le due strade dell'`avvio`, lettura diretta della macchina); `fnx_macchina.sv` r. 58, 85-86, 130-142 (solo i
  registri 0, 1, 3 si scrivono; 0, 2, 3, 4, 5 si leggono); `test_cl.py` (`Porta.durante`, `durante_ris`,
  `prova_avvio_ocl_durante_pcis` intera); `piattaforma_cl.cpp` r. 176-197 e 255-268 (`fai_durante`: un'operazione OCL
  dopo **ogni** battuta, anche l'ultima); `test_guasti_cl.py` intero (`prepara` vuole la stringa una volta sola);
  `fnx_host.c` (chi scrive i registri della macchina: solo `M_VCPL`, `M_ERR`, `M_AVVIO`); `CL.md` tabella in cima,
  §1 r. 82, regole 1 e 8-11; `P9-shell-F2-risultati.md` intero per le righe cambiate e la sezione in cima; i log
  dell'autore `/tmp/p9/log7/` e `/tmp/p9/prove.sh`.
- **Verificato con comandi** (Verilator 5.054, `source /home/claude/strumenti/ambiente.sh`, tutti eseguiti qui):
  - `python test_cl.py --caso 0` nella copia → **18 su 18** prove dirette passate (38 s, `caso0.log`);
  - le 2 librerie fatte da questa corsa (`cl-620bd5d7e9fc57a9`, `cl-979cda0e88e26425`; l'etichetta è lo sha256 di
    RTL, banco, finta, host e header, `rtl_cl.py` r. 33-37) sono anche in `/tmp/p9/costruito7`, la cartella di
    `log7/cl.log` (`prove.sh`): il log è del codice di `70452f6c`. `test_cl.py` e `test_guasti_cl.py` non sono
    nell'etichetta: l'ultimo cambio è delle 11:18:54, `log7/` parte alle 11:27:41, il commit è delle 11:43:28 e dopo le
    11:27 nel bersaglio è cambiato solo `P9-shell-F2-risultati.md` (`find -newermt`, mtime);
  - `test_guasti_cl.py --solo avvio --programmi 1` (`g_avvio.log`, 622 s): i **12 guasti `avvio` del file presi**,
    compresi i 5 nuovi, ognuno con la sua riga (tabella sotto);
  - 4 guasti miei nella copia (`--solo 'MIO:' --programmi 1`, `g_mio.log`, 287 s): **3 presi, 1 non preso** (nota N1,
    senza voto);
  - log `/tmp/p9/log7/` (solo letti): 22 + 20 + 19 = **61 presi**, 0 non presi, 793 + 814 + 757 s, "4 programmi x 2
    Vcycle"; con `ast`: `GUASTI` ha 59 chiavi e `GUASTI_TOP` 2, ognuna delle 61 compare fra i "preso" (differenza
    vuota); `cl.log`: 18 "passata", "28 programmi x 3 Vcycle", 1.314 cicli, 545 s le prove a caso, "18 prove dirette
    passate (570 s)";
  - QA della skill (`gstack-qa-deadline`, `gstack-qa-evidence`): 2 catture in `/tmp/gstack-p9-giro5/qa/`, verdetto
    `pass`.
- **NON verificato**: i 48 guasti che non sono `avvio` non li ho rilanciati (li prendo da `log7/`, codice uguale per
  sha delle librerie e orari); le 28 prove a caso intere (solo lette in `log7/cl.log`); PicoRV32 intero e Rocket
  (solo letti, sono del giro 1-2; dopo `fab4a470` RTL e host cambiano solo in due commenti, `git diff --stat
  fab4a470 70452f6c`); `piattaforma_vera.c` e la shell vera (serve la F2). La parte RH-13 di
  `lab/rtl-fpga/isa-v4/guasti_v4.py` che il merge porta nel diff dal `76ce0e46` non è del bersaglio: non l'ho guardata.

## Skill e revisore

- Skill: gstack `review` v1.0.0 (`/root/.claude/skills/gstack/review/SKILL.md`, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`. File letti per intero: `SKILL.md`, `sections/preamble.md`,
  `sections/full-workflow.md`, `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md`,
  `sections/shared-code-reuse.md`, `checklist.md`, `gate-integrity.md`, `references/blocker-gate.md`,
  `references/secondary-flows.md`, `references/specialist-dispatch.md`, `greptile-triage.md` (inizio: nessuna PR,
  triage saltato), le checklist degli specialisti (`testing`, `maintainability`, `security`, `performance`,
  `data-migration`, `api-contract`, `simplification`, `state-machines`, `cross-cutting`, più `reliability`,
  `targeted`, `testing-reliability`), `qa/sections/exploratory.md`, `qa/sections/scope.md`,
  `qa/sections/system-functional.md`, `qa/templates/functional-report-template.md`. `design-checklist.md`: non letta,
  nessuna interfaccia nel diff.
- Helper eseguiti: `gstack-skill-start` (SESSION_ID `407-1797939847-f4a5b381`), `gstack-contributor-mode detect`
  (off), `gstack-review-log --start review` e `--start edge-case-audit` (e i due `--finish`), `gstack-review-precision
  select --all-specialists --markers` (REVIEW_MODE multi-agent, 10 specialisti), `gstack-gate-diff 76ce0e46`,
  `gstack-banned-terms` (nessuna lista), `gstack-approval-classes` (non leggibile: nessuna base `origin/...`,
  APPROVAL_SOURCE_UNAVAILABLE), `gstack-state-matrix detect` (false), `gstack-diff-scope`, `gstack-specialist-stats`,
  `gstack-learnings-search --cross-project`, `gstack-review-read` (nessun "skipped" da riusare), `gstack-codex-probe`,
  `gstack-qa-deadline`, `gstack-qa-evidence` (capture 001, 002, materialize), `gstack-learnings-log`,
  `gstack-skill-end`. `gstack-next-version`: saltato (nessuna base remota del bersaglio). Ricerca web: Aside non c'è
  (`NEEDS_ASIDE`); non serviva.
- **Specialisti**: in questa sessione non c'è lo strumento Agent. I 10 specialisti del selettore li ho fatti io, uno per
  uno, con la loro checklist; lo stesso per l'edge-case audit (con `--all-specialists` sarebbe un subagente). Non sono
  contesti freschi: è una riduzione di indipendenza, scritta qui.
- **Voce esterna della skill** (Codex): `CODEX_MODE: not_installed` ("outside coverage unavailable"). Per CLAUDE.md il
  revisore esterno è un'altra istanza di Claude lanciata a parte dal chiamante, con solo i file e la domanda: questo
  rapporto non lo sostituisce.
- Apprendimento applicato: **"Prior learning applied: p9-avvio-solo-tre-condizioni (confidence 9/10, from
  2026-12-22)"** (la prova del "solo `avvio`" deve toccare bit 31, bit `[3:0]` e `w_d[0]`: ora le tocca tutte e tre,
  guasti presi sotto).
- Decisioni ai punti di approvazione (**deciso da Claude, da rivedere**): (1) base del diff `76ce0e46` limitata ai
  percorsi del bersaglio (il selettore, sul diff intero fino a HEAD, conta 4.078 righe di altri lavori portati dai
  merge: `isa-v4`, `g1-g2`, `fase3a`); (2) piano legato = la tabella "Rilievi del giro 4 e cosa è cambiato" di
  `P9-shell-F2-risultati.md`; (3) solo lettura: nessuna correzione applicata; (4) nessun rilievo di Gate Integrity,
  quindi nessuna domanda sui gate; (5) apprendimenti cross-project già attivi.

## Esito

**PULITO** — rilievi provati: **CRITICO 0, ALTO 0, MEDIO 0, BASSO 0** (C/A/M/B = 0/0/0/0).

1. **Domanda 1**: i 5 rilievi del giro 4 (gstack B1, B2, B3; esterno B1, B2) e le due note sono chiusi tutti, con la
   prova (tabella sotto). I 4 guasti non presi del revisore esterno e i 2 della `review` del giro 4 ora sono presi,
   ognuno dalla prova nuova.
2. **Domanda 2**: le correzioni non hanno rotto niente che ho visto: 18 prove dirette passate, 12 guasti `avvio`
   presi, 3 guasti miei nuovi presi; la prova nuova lascia VCPL a 50 e gli errori spenti.
3. **Domanda 3**: i numeri nuovi di `P9-shell-F2-risultati.md` e la riga nuova di `CL.md` sono veri (tabella
   "Numeri").

`Pre-Landing Review: No issues found.`
`Gate edits: 4 listed, 3 read, 0 findings` (nel bersaglio i 2 pezzi letti di `test_cl.py` tolgono solo una riga di
docstring e un commento, e aggiungono asserzioni: nessuna prova tolta o allentata; il terzo, RH-13, è
`lab/rtl-fpga/isa-v4/guasti_v4.py`, fuori dal bersaglio, portato dal merge.)

Una nota senza voto (N1, sotto): un guasto di `e_avvio` sui soli bit `[2:0]` non è preso, ma tocca solo i registri
8-15 della macchina, che non fanno niente quando si scrivono e che nessuno scrive.

## Rilievi del giro 4: chiusi? (domanda 1)

| Rilievo del giro 4 | Correzione | Chiuso? Prova (mia) |
| --- | --- | --- |
| gstack B1 = esterno B1: "solo `avvio` è rifiutato" non provato per gli altri registri della macchina | `prova_avvio_ocl_durante_pcis` (`test_cl.py` r. 473-486): durante 11 battute PCIS, 9 operazioni OCL: VCPL = 77 diretto e riletto, VCPL = 66 indiretto e riletto, 0x44 letto, 0 scritto in 0x4C (errori, k = 3); vuole `[_, 77, …, 66, 0, _]`, bit 2 spento, nessun Vcycle, VCPL 66, dati PCIS giusti; 5 guasti nuovi | **Sì**: i 5 guasti nuovi **presi** dalla prova nuova (tabella guasti); coprono i 6 guasti non presi dei due revisori del giro 4 (5 diversi: `a[31]` è in tutti e due; l'esterno MIO:3, `e_avvio(ind_addr) \|\| ind_addr[31]`, è uguale al guasto "avvio indiretto: rifiutati tutti", perché `e_avvio` vuole già il bit 31). Tocca le tre condizioni: bit 31 (guasto "bit 31", r. 459-471), bit `[3:0]` (VCPL k = 0 ed errori k = 3), `w_d[0]` (lettura indiretta di `avvio`) |
| gstack B2: "con altre 5 prove sulla macchina" | tolto | **Sì**: `grep "con altre"` trova la frase solo nella tabella dei rilievi (r. 146) |
| gstack B3 = esterno B2: "solo un commento (`fnx_host.h`)"; "il resto è l'host via OCL" | "solo commenti (`fnx_host.h`, `fnx_host.c`)"; "via OCL e XDMA, conto in cima" | **Sì**: `git diff --stat fab4a470 70452f6c -- rtl host f2` = `fnx_host.c` e `fnx_host.h`, 2 file; il conto del 1.409 con OCL e XDMA è a r. 21-26 (in cima) |
| note senza voto: commento "8 battute", docstring | "9 battute (il byte 13.600 non è allineato a 64): 7 operazioni"; docstring con il "solo `avvio`" | **Sì**: 1.700 × 8 = 13.600, 13.600 mod 64 = 32; 64 parole = 512 B da 13.568 a 14.112 = 9 battute; 80 parole = 640 B fino a 14.240 = 11 battute ("11 battute: 9 operazioni", giusto); `fai_durante` fa un'operazione dopo ogni battuta (`piattaforma_cl.cpp` r. 268), e `len(ris) == 7` / `== 9` controlla che siano state fatte tutte |

Guasti (con le 18 prove dirette e 1 programma a caso, `g_avvio.log` e `g_mio.log`; quelli del file anche in
`log7/` con 4 programmi, stesso risultato):

| Guasto | Esito | Cosa la prova ha visto |
| --- | --- | --- |
| file: avvio: bit bassi non guardati (`return a[31];`) | preso | `[0, 50, 0, 0, 0, 0, 50, 0, 0]`: VCPL diretto e indiretto buttati |
| file: avvio: guardato solo il bit 0 (`a[31] && a[0]`) | preso | bit 2 acceso dalla scrittura negli errori (k = 3): `err_cl() == 0` falsa |
| file: avvio diretto: rifiutati tutti i registri della macchina | preso | `[0, 50, …, 66, 0, 0]`: VCPL diretto buttato |
| file: avvio indiretto: rifiutati tutti i registri della macchina | preso | `[0, 77, …, 77, 0, 0]`: VCPL indiretto buttato |
| file: lettura diretta di avvio rifiutata durante il PCIS | preso | `[…, 66, 66, 0]`: 0x44 letto col dato vecchio, non 0 |
| file: gli altri 7 guasti `avvio` (vecchi) | presi | come in `log7/` |
| MIO:2 bit 2 acceso per ogni scrittura diretta nella macchina durante il PCIS | preso | `err_cl() == 0` falsa |
| MIO:3 bit 2 acceso per ogni scrittura indiretta nella macchina durante il PCIS | preso | `err_cl() == 0` falsa |
| MIO:4 lettura diretta della macchina durante il PCIS sempre 0 | preso | `[0, 0, 0, 0, 0, 0, 0, 0, 0]` |
| MIO:1 `e_avvio` sui soli bit `[2:0]` (anche k = 9 rifiutato) | **non preso** | nota N1 |

## Errori nuovi delle correzioni? (domanda 2)

Nessuno provato. Guardati: le 9 operazioni cadono dopo le battute 1-9 di 11, tutte durante la scrittura (lo
confermano i guasti presi, che contano solo con `p_scrittura_in_corso`); `IND_ADDR` è riscritto (`A_MACCH(0)`) prima
del comando indiretto, quindi il valore lasciato dal blocco prima (`A_MACCH(1)`) non conta; la lettura diretta di
0x44 è distinguibile da una lettura rifiutata (dato vecchio 66, MIO:4 e guasto del file presi); la scrittura di 0 negli
errori non spegne niente (sono già spenti) e serve solo a vedere il bit 2; `P.w(M, 50)` prima e dopo rimette VCPL a 50,
e il blocco dopo ("a PCIS fermo lo stesso avvio va") rilegge `n0` e passa; `vals` e `n0` riassegnati non sono usati
dopo col valore vecchio. I 5 guasti nuovi stanno nella sezione `# avvio` di `GUASTI`: il conto "18 guasti del ponte
PCIS e dell'arbitro" di `CL.md` r. 26 resta giusto. Le stringhe dei guasti compaiono una volta sola (`prepara` lo
controlla; tutti applicati). 18 prove dirette passate.

## Numeri (domanda 3)

| Dove | Scritto | Fonte o misura mia | Esito |
| --- | --- | --- | --- |
| risultati, prove dirette | 18 su 18; durante un PCIS non rifiutate le scritture indirette nei core, dirette e indirette negli altri registri della macchina, le letture di `avvio` dirette e indirette | `caso0.log` 18 su 18; `test_cl.py` r. 459-486 | giusto |
| risultati, prove a caso | 28 su 28, 3 Vcycle, 1.314 cicli, 570 s, `log7/cl.log`, codice finale | `log7/cl.log`: "28 programmi x 3 Vcycle … 1314 cicli … 545 s", "18 prove dirette passate (570 s)"; librerie = sorgenti di `70452f6c` | giusto |
| risultati, guasti | 61 su 61, 59 + 2, 18 prove + 4 programmi, 793 + 814 + 757 s, `log7/`, codice finale dopo il giro 4 | `log7/0.log` 22/22 (793 s), `1.log` 20/20 (814 s), `2.log` 19/19 (757 s), "4 programmi x 2 Vcycle"; `GUASTI` 59 + `GUASTI_TOP` 2, tutti fra i presi | giusto |
| risultati, guasti | storico: giro 3 56 su 56, `log6/` | rapporto del giro 4 (`log6/`: 56) | giusto |
| risultati, riga PicoRV32 | "il resto è l'host, via OCL e XDMA, conto in cima"; "solo commenti (`fnx_host.h`, `fnx_host.c`)" | r. 21-26 del file; `git diff --stat fab4a470 70452f6c` | giusto |
| risultati, tabella dei giri | giro 4: 0/0/0/3 e 0/0/0/2, PULITO tutti e due, giro 3 chiuso "uno in parte" | i due rapporti del giro 4 (esterno B2 del giro 3 "in parte") | giusto |
| risultati, rilievi del giro 4 | VCPL 77 diretto e 66 indiretto, `avvio` letto 0, errori scritti, 5 guasti presi | `test_cl.py` r. 473-486; `log7/`, `g_avvio.log` | giusto |
| `CL.md` r. 32 | regola 10: solo `avvio` rifiutato, non le scritture nei core, né negli altri registri, né le letture; guasti nominati | ogni nome è una chiave (o un pezzo di chiave) di `GUASTI`, presa | giusto (per k 8-15 vedi N1) |
| sezione in cima di `P9-shell-F2-risultati.md` | non cita i guasti né `log6`/`log7` | letta | niente da aggiornare |

## Note (consigli, non rilievi)

- **N1** (senza voto: provato, ma non serio). Guasto mio MIO:1, `fnx_cl.sv` r. 118 `return a[31] && a[3:0] ==
  4'd1;` → `return a[31] && a[2:0] == 3'd1;`: rifiuta anche k = 9 (0x64 e `A_MACCH(9)`) durante un PCIS e accende il
  bit 2. **Non preso** (`g_mio.log`, `g_avvio.log`). Perché non è un rilievo: in `fnx_macchina.sv` una scrittura fa
  qualcosa solo a k 0, 1, 3 (r. 58, 85-86), quindi rifiutare k = 9 non cambia la macchina e si vede solo dal bit 2; e
  nessuno scrive k 8-15 (`fnxh_macch_scrivi` è chiamata solo con `M_VCPL`, `M_ERR`, `M_AVVIO`: `banco_cl.cpp:211`,
  `fnx_host.c:112, 143`). `CL.md` r. 82 chiama "registro k della macchina" anche k 8-15: se si vuole chiudere anche
  questo, basta una scrittura in 0x64 fra le operazioni `durante` (il bit 2 deve restare spento).
- `[ADVISORY]` Le operazioni `durante` sono contate a mano nei commenti (7 su 9 battute, 9 su 11): con
  `len(ris) == N` la prova se ne accorge già se diventano troppe; niente da cambiare.

## Plan Completion Audit (sezione della skill)

Piano legato: la tabella "Rilievi del giro 4 e cosa è cambiato" (`P9-shell-F2-risultati.md` r. 141-148, 4 righe).

- [DONE] gstack B1 = esterno B1 — `test_cl.py` r. 473-486, 5 guasti in `test_guasti_cl.py` r. 84-95, presi.
- [DONE] gstack B2 — frase tolta.
- [DONE] gstack B3 = esterno B2 — due frasi della riga PicoRV32.
- [DONE] note — commento e docstring.
- `COMPLETION: 4/4 DONE, 0 PARTIAL, 0 NOT DONE, 0 UNVERIFIABLE`

```
Scope Check: CLEAN
Intent: correggere i bassi e le note del giro 4 della revisione del codice di P9
Plan: tabella "Rilievi del giro 4 e cosa è cambiato" di docs/rtl-fpga/fase3/P9-shell-F2-risultati.md
Delivered: prova del "solo avvio" sugli altri registri della macchina (VCPL diretto e indiretto, 0x44 letto, errori
  scritti), 5 guasti nuovi, frasi dei risultati, numeri di log7, riga della regola 10 in CL.md
Plan items: 4 DONE, 0 PARTIAL, 0 NOT DONE
Diff read: full (4 file, 8 hunk)
Undeclared behavior changes: none (CL, host e top non cambiano; cambiano prove, guasti e documenti)
```

## Specialisti (fatti da me uno per uno; niente strumento Agent)

`Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting.` (`DIFF_LINES` 4.078 dal `76ce0e46` a HEAD; sul bersaglio 52 righe)

- security: NO FINDINGS (nessun `subprocess` nuovo; i guasti scrivono solo in cartelle temporanee).
- data-migration: NO FINDINGS. design: nessuna interfaccia. performance: NO FINDINGS (la prova nuova dura 0,0 s).
  state-machines: NO FINDINGS (`SCOPE_STATE_MACHINE=false`). api-contract: NO FINDINGS (nessuna firma cambiata).
  simplification: NO FINDINGS.
- testing: NO FINDINGS (la prova nuova protegge la regola 10, fallisce con i 5 guasti nuovi e con i miei MIO:2-4;
  nessuna asserzione allentata; N1 è una nota).
- maintainability: NO FINDINGS (commenti e docstring ora giusti; nomi dei guasti in `CL.md` = chiavi).
- cross-cutting: NO FINDINGS (documenti contro log `log7/` e librerie di `costruito7`: tutto coincide).

`SPECIALIST REVIEW: 0 findings (0 critical, 0 informational) from 10 specialists` — `PR Quality Score: 10/10`

## Edge-case audit (fatto da me; con `--all-specialists` sarebbe un subagente)

Guardati: dove cade ogni operazione `durante` (dopo ogni battuta, anche l'ultima; 9 battute per 64 parole e 11 per 80
da quel byte); che ogni lettura buona sia distinguibile da una rifiutata (dato vecchio 66; 0x5555_6666 per `avvio`
indiretto); stato lasciato dalla prova (VCPL 50, errori spenti); un comando buono che non è `avvio` rifiutato (VCPL,
errori; k 8-15 in N1); bit 2 acceso senza rifiuto (MIO:2, MIO:3 presi). `EDGE-CASE AUDIT (inline): NO FINDINGS`.
`Recommendation: Ship as-is because the strongest point is N1, a fault on machine registers 8-15 that do nothing when
written and that no caller writes.`

## Exploratory QA and Verification Results

| Field | Value |
| --- | --- |
| Date / revision | 22/12/2026, `70452f6c` (HEAD `333b4b6a` uguale sul bersaglio), copia in `/tmp/gstack-p9-giro5/repo` |
| Caller / depth | review, solo lettura, smoke da 5 minuti (`gstack-qa-deadline`) più le prove della tabella del giro 4 |
| Surfaces | funzionale: `test_cl.py`, `test_guasti_cl.py` |
| Runtime | Verilator 5.054, Python del venv, gcc/g++ di sistema |
| Fixture | librerie in `/tmp/gstack-p9-giro5/costruito`, cartelle temporanee dei guasti in `/tmp/gstack-p9-giro5/tmp`; nessun file del repo cambiato tranne questo rapporto |

| Contratto | Prova | Atteso → visto | Esito |
| --- | --- | --- | --- |
| regola 10: rifiutato solo `avvio` (prova nuova passa) | 001 `--solo prova_avvio_ocl_durante_pcis` | passata → passata | pass |
| regola 10: un rifiuto di ogni scrittura diretta nella macchina deve far fallire una prova | 002 `--solo 'avvio diretto: rifiutati' --programmi 0` | preso → preso | pass |
| tutte le prove dirette | `test_cl.py --caso 0` | 18 → 18 | pass |
| guasti `avvio` del file | `--solo avvio --programmi 1` | 12 presi → 12 | pass |
| guasti miei | `--solo 'MIO:' --programmi 1` | — → 3 presi, 1 non preso (N1) | nota |

Checkpoint: [checkpoint 002](/tmp/gstack-p9-giro5/qa/exploration-002.json) (catture in
`/tmp/gstack-p9-giro5/qa/.qa-evidence/`, `materialize` fatto, verdetto `pass`). Limiti: 48 guasti non `avvio` non
rilanciati, prove a caso intere, PicoRV32 intero e Rocket non rifatti, shell vera non vista. Processi: tutti i miei
sono finiti; restano solo file in `/tmp/gstack-p9-giro5/`.

## Per il prossimo passo

Giro 5 del codice: gstack `review` 0/0/0/0, **PULITO**, nessun basso da correggere (N1 è una nota). Il revisore esterno
(altra istanza di Claude, solo file e domanda) è un lavoro a parte del chiamante.
