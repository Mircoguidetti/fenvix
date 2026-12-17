# Revisione gstack `plan-ceo-review`, giro 5: REVISIONE.md (aziende di chip AI)

gstack 1.112.1.0 (commit `37b3e49df`, non modificato), skill `plan-ceo-review`, modo **HOLD SCOPE**. Non c'era un
utente interattivo: ai punti di approvazione ho scelto la raccomandazione ("deciso da Claude, da rivedere"). Ho letto
per intero `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` e `sections/checklist.md`. Il revisore è
un'istanza di Claude nuova, che non ha scritto né corretto il documento. Ho scritto solo questo file: nessun log in
`~/.gstack`, nessun TODOS.md, nessun contatto con persone o aziende. Ho letto una sola pagina web pubblica, TechNode,
per controllare la correzione sulla fonte ICCAD.

Oggetto: `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md` con `dati/` e `calcoli/`, al commit `5cc16c2`
("correzioni del giro 4"), confrontato con `HEAD~1` (`a7ffa8d`). Il working tree della cartella è pulito
(`git status --short` vuoto). Contesto letto: `CLAUDE.md`, `gstack/01-` … `04-` e `revisore-esterno.md`.

## Rilievi per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 0 | - |
| MEDIO | 0 | - |
| BASSO | 3 | L1, L2, L3 |

**Verdetto:** nessun errore CRITICO, ALTO o MEDIO provato.
- Ho rigirato i 6 programmi di `calcoli/`: il `diff` con i risultati salvati è vuoto.
- Ogni numero del testo controllato coincide con le uscite e con i CSV.
- Delle 6 correzioni del giro 4 (K1-K3 di gstack e i 3 BASSO del revisore esterno), 4 sono fatte bene e 2 lo sono solo
  in parte: K2 (annotazione su AWS) e la fonte ICCAD.
- La riga del giro 4 aggiunta al §7 ha rotto la tabella e ha lasciato vecchio l'"Esito".
- Nessuno di questi problemi cambia una conclusione.

## Rilievi, con prova e correzione

### L1 (BASSO): nel §7 la riga del giro 4 è fuori dalla tabella e l'"Esito" dice ancora "3 giri"

**Dove:** REVISIONE.md, righe 228-238.

**Prova:** con `grep -n "" REVISIONE.md | sed -n '225,238p'` la struttura è questa:
- righe 228-232: tabella dei giri 1-3;
- riga 233: riga vuota;
- righe 234-236: paragrafo "**Esito:** 3 giri. Il revisore esterno è PULITO ai giri 2 e 3 …";
- riga 237: riga vuota;
- riga 238: "| 4 | 0 CRITICO, …".

In Markdown una riga con `|` che arriva dopo un paragrafo, senza intestazione né separatore, non fa parte della
tabella. Viene mostrata come testo con i caratteri `|` in vista. Il diff del giro 4 (`git diff HEAD~1`, ultimo blocco)
ha aggiunto la riga 238 dopo l'Esito. L'Esito stesso è rimasto vecchio: dice "3 giri" e "PULITO ai giri 2 e 3",
mentre secondo `gstack/revisore-esterno.md` anche il giro 4 è PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO).

**Correzione:**
1. Spostare la riga 238 subito sotto la riga 232, dentro la tabella.
2. Riscrivere l'Esito così: "**Esito:** 5 giri. Il revisore esterno è PULITO ai giri 2, 3 e 4; gstack non ha trovato
   critici o alti dal giro 2 al giro 5."
3. Aggiornarlo con il risultato del giro 5 del revisore esterno, quando ci sarà.

### L2 (BASSO): la nota su AWS (K2 del giro 4) è nella colonna sbagliata e nella colonna giusta manca

**Dove:** REVISIONE.md riga 231 (§7, giro 2).

**Prova:**
- La correzione ha aggiunto, nella colonna **gstack**, "il giro 3 ha poi trovato che AWS non era fra le 18, totale
  186". Però al giro 2 gstack non aveva mai parlato di AWS: `gstack/02-plan-ceo-review-giro2.md` riga 162 scrive
  "169 + 18 = 187".
- L'errore su AWS era del **revisore esterno**: `gstack/revisore-esterno.md`, giro 2, dice "le 18 aziende fuori dal
  censimento comprendono AWS Annapurna e Sapeon".
- La colonna del revisore nella riga 231 dice ancora "18 aziende in più sono meno, AWS e Sapeon", senza nota.
  Proprio questo chiedeva K2 (`gstack/04-…`, K2: "nella riga 231, colonna 'Revisore esterno', aggiungere …").
- Chi legge la riga 231 trova quindi un errore attribuito a gstack, che non lo aveva fatto, e trova ancora senza nota
  quello vero del revisore.
- Il conto conferma che AWS non è fra le 18. L'ho rifatto oggi: per nome esatto, 27 aziende degli emulatori (big tech
  escluse) non sono nel censimento. 9 di queste ci sono con un nome scritto in modo diverso (SambaNova, Positron,
  Cerebras, Celestial, Enflame, Preferred, Biren, Kunlun, Houmo: `grep -c` dà 1 per ciascuna). Restano 18, e AWS non
  c'è.

**Correzione:**
- Nella colonna gstack della riga 231, togliere "il giro 3 ha poi trovato che AWS non era fra le 18" e lasciare
  "(… totale 187, corretto in 186 al giro 3)".
- Nella colonna "Revisore esterno", dopo "AWS e Sapeon", aggiungere "(AWS era un errore del revisore: non è fra le
  18; corretto al giro 3)".

### L3 (BASSO): la correzione "TechNode non attribuisce le cifre a ICCAD" è fatta solo in REVISIONE.md

**Dove:** `dati/censimento-fonti.md` riga 50.

**Prova:**
- REVISIONE.md riga 28, corretta al giro 4, dice: "la pagina non dice da chi vengono le cifre".
- `censimento-fonti.md` riga 50, il file a cui il §1 punto 2 rimanda per i dettagli, dice ancora: "Cifre presentate
  alla fiera ICCAD".
- La riga 51 (2024) ripete "stessa origine".
- Ho riletto oggi la pagina TechNode. Dà le cifre ("rose 5% from 3,451 to 3,626", "to 3901 companies, a 7.6%
  increase") e nomina ICCAD una volta sola, per dire che l'autore c'era. Nessuna frase dice chi ha presentato le
  cifre.
- Quindi REVISIONE.md ha ragione e `censimento-fonti.md` lo contraddice. Il §7 (riga 238) dice "fatte tutte".

**Correzione:**
- Riga 50: scrivere "L'autore era alla fiera ICCAD; la pagina non dice da chi vengono le cifre. Il testo non nomina
  Wei Shaojun né la CSIA".
- Riga 51: scrivere "origine non detta".

## Le correzioni del giro 4, una per una

| Rilievo giro 4 | Stato oggi | Prova |
| --- | --- | --- |
| K1 "15" → "14" in C5 | **Fatto** | riga 169: "fra le 14 seed/A/B con dati"; `risultato_conta_emu.txt`: 14 con dati; `Verilator fra seed/A/B: 0` |
| K2 nota AWS nel §7 | **Fatto in parte** (L2) | la nota è nella colonna gstack, non in quella del revisore |
| K3 fonte del dato vecchio di Tachyum | **Fatto** | `censimento.csv`, nota di Tachyum: "(newmarketpitch, ai-chip-top-startups-valuation)"; tutte le 170 righe hanno ancora 10 campi |
| Revisore 4: "15" in C5 | **Fatto** | come K1 |
| Revisore 4: Sapeon contata fra le 92 | **Fatto** (nota) | riga 99: Sapeon è X nelle 79 (`emulatore-resto-del-mondo.csv` riga 35). Le X sono fuori dai denominatori, quindi 34/48, 45/61 e Fisher non cambiano: il `diff` dei programmi è vuoto |
| Revisore 4: TechNode e ICCAD | **Fatto in parte** (L3) | REVISIONE.md sì; `censimento-fonti.md` no |

**Errori nuovi portati dalle correzioni:** L1 (riga del giro 4 fuori dalla tabella, Esito vecchio) e L2 (nota nella
colonna sbagliata). È il quinto giro di fila in cui il §7 scrive "fatte tutte" per correzioni fatte solo in parte (L2,
L3).

## Cosa ho controllato ed è giusto

- **6 programmi**, rigirati oggi con `python3 -I` e `awk`: `conta_emu.py`, `conta_emu.awk`, `fisher.py`,
  `fisher.awk`, `pareggio.py` e `pareggio.awk`. Il `diff` con tutti i 6 `risultato_*.txt` è vuoto (OK1-OK6).
- **§3.2:**
  - le 13: P1 A10 F1 N1 X0, 84,6%;
  - le 79: P8 A26 F1 N13 X31, 70,8%;
  - tutte e 92: P9 A36 F2 N14 X31, 73,8%;
  - seed/A/B: 23 aziende, 9 su 14 (64,3%);
  - big tech: 6, tutte A.
- **Verilator e cocotb:** Verilator 2 su 92, cocotb 3 su 92.
- **Gruppo N:** 14 aziende, UVM 10, simulatore commerciale 3, Verilator 1 (Fractile).
- **Fisher:** p = 0,482 in tutti e due i modi, come nel testo ("0,48").
- **Pareggio:** al 3× 25,4 / 34,3 / 32,5 / 43,8 milioni di cicli, all'1,5× da 50,8 a 87,7 milioni; 46-58 minuti e
  91-117 minuti. Coincidono con C6 e con il paragrafo sul conto del pareggio.
- **§2, rifatto con awk su `censimento.csv`:**
  - righe: 169;
  - tipi: 44/41/25/18/15/11/6/9;
  - fasi: seed 11, A 16, B 16, C 17, D + D+ = 3 + 11 = 14, quotate 29, acquisite 7, n 59;
  - paesi: USA 73, Cina 42, UK 9, Corea 7, Israele 6, Giappone 5;
  - startup iniziali: 11 + 16 + 16 = 43.
- **§1 punto 1:** 18 aziende fuori dal censimento, totale 169 + 18 − 1 (Sapeon) = 186; 13/186 = 7,0%.
- **Richiesta di Mirco "trovare le altre aziende, non solo le 13":** il documento risponde (169 nel censimento,
  186 in tutto, 79 nuove classificate). Non riusa le 13 come campione unico.
- **NON verificato da me:** le citazioni web dei CSV (in questo giro ho riletto solo TechNode), heise 135, il
  comunicato Tachyum, la fusione Sapeon-Rebellions. La riga 99 la dà per certa; il CSV la scrive "non verificato
  qui".

## Revisione gstack, sezione per sezione (HOLD SCOPE)

**Avvio e preambolo.** Non ho lanciato `gstack-skill-start`, la telemetria, `gstack-plan-reality check`, learnings e
brain, perché scrivono o leggono lo stato in `~/.gstack` e il compito lo vieta. Ho usato il modo degradato. Base:
`5cc16c2`, confrontata con `HEAD~1`. Non c'è un design doc. Ho saltato l'offerta di `/office-hours` (sessione avviata
da un'altra sessione). Aside e Codex non sono installati (`command -v codex aside` vuoto). Al posto di Aside ho fatto
una sola lettura web (WebFetch su TechNode), per controllare L3.

**Audit di sistema.** Quattro commit sulla cartella (`ed8b17c`, `bac1194`, `a7ffa8d`, `5cc16c2`), nessuna modifica non
salvata. Il giro 4 ha toccato 4 file (+326/−6, compreso il rapporto 04). Problema ricorrente: il §7 dichiara complete
delle correzioni fatte solo in parte, per il quinto giro di fila (R2 → G1 → H1 → K2 → L2/L3). La causa è sempre la
stessa: nessuno controlla la lista dei rilievi contro il diff, file per file. Qui il file dimenticato è
`censimento-fonti.md`.

**0A Premessa.** Mirco chiedeva le altre aziende di chip oltre le 13 e un giudizio sull'analisi. Il documento risponde
in modo diretto. Il giro 5 controlla soltanto le correzioni.

**0B Riuso.** Riusa `../aziende-ai/calcoli/`, `STIMA.md` e `aziende.csv` senza rifarli.

```
REALITY: premise-table pass 6 programmi rigirati, numeri del testo controllati; unverified=4 (citazioni web dei CSV, heise, Tachyum, fusione Sapeon) REVISIONE.md:18-30
REALITY: already-done finding K2 e TechNode/ICCAD fatti in parte REVISIONE.md:231, dati/censimento-fonti.md:50
REALITY: surface-check pass le righe "Uso:" dei 6 programmi funzionano come scritte calcoli/conta_emu.py:2
REALITY: binding-decisions pass CLAUDE.md: nessun "da chiudere"; due modi per ogni conto; regola Velaura "deciso da Claude, da rivedere" REVISIONE.md:90-92
REALITY: numbers pass tutti i numeri coincidono con le uscite REVISIONE.md:96-102
REALITY: deferred-asks pass "altre aziende oltre le 13": 186 REVISIONE.md:18-25
REALITY: pr-count n/a nessuna pull request (documento di ricerca)
```
PLAN_REALITY: non eseguito (non scrivo stato gstack). Righe 7/7, compilate a mano.

**0C Stato ideale.**
```
  OGGI (giro 5)                        QUESTA REVISIONE             TRA 12 MESI
  186 aziende, 92 classificate,  --->  0 C / 0 A / 0 M; 3 B   --->  lista di clienti veri con flusso di
  6 programmi uguali                   (§7 e una fonte)             verifica provato; prezzo del noleggio
```

**0D.** Non serve nessuna scelta nuova.

**0E Modo.** Mode: HOLD SCOPE; approved decisions: none. Il compito chiede HOLD SCOPE in modo esplicito: controllare le
correzioni senza nuove ricerche. No new approach decision was needed.

**0G (HOLD).** Le correzioni toccano 2 file (REVISIONE.md, censimento-fonti.md). Nessun programma va cambiato.

**0I Interrogazione nel tempo.** Ora 1: tre modifiche di testo. Dopo: nessun numero da rigirare. Stima: circa 10
minuti per una persona, circa 3 minuti con CC.

**Sezioni 1-11.**
1. *Architettura (flusso dei dati):* invariata. Rilievi: nessuno sul flusso.
   ```
   censimento.csv ──> emulatore-*.csv ──> conta_emu.py / .awk ──> risultato_*.txt ──> REVISIONE.md §1-§4
   censimento-fonti.md (L3: ICCAD) ──────────────────────────────────────────────────> REVISIONE.md §1.2
   gstack/*.md + revisore-esterno.md ────────────────────────────────────────────────> REVISIONE.md §7 (L1, L2)
   ```
2. *Mappa errori e rimedi:* il registro è sotto. Rilievi: L1, L2, L3.
3. *Sicurezza:* solo dati pubblici di aziende, nessun dato personale o segreto. No issues found.
4. *Flusso dati e casi limite:* rifatto oggi il confronto dei nomi fra i file (9 nomi scritti in modo diverso), il 186
   regge. Sapeon come X non tocca i denominatori. No issues found.
5. *Qualità dei programmi:* programmi invariati dal giro 4. No issues found.
6. *Test:* i due modi coincidono. Manca ancora il controllo "rilievi del giro contro diff, file per file": con quel
   controllo L2 e L3 non sarebbero nati. Rilievi: L2, L3.
7. *Prestazioni:* non pertinente. No issues found.
8. *Osservabilità:* una fonte attribuita in modo diverso in due file (L3). Rilievi: L3.
9. *Uscita:* il §7 non si legge come tabella, e l'Esito è vecchio (L1). Rilievi: L1.
10. *Traiettoria:* reversibilità 5/5 (è testo). Debito: 3 voci.
11. *Design e UX:* SKIPPED (no UI scope).

**Registro errori e rimedi.**

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo controlla |
| --- | --- | --- | --- |
| Stato dei giri (§7) | riga aggiunta fuori dalla tabella, Esito non aggiornato | nessuno (L1) | rilettura del §7 mostrato a schermo |
| Note di correzione | nota messa nella colonna sbagliata | nessuno (L2) | confronto con `revisore-esterno.md` |
| Fonti | correzione fatta in un file e non nell'altro | nessuno (L3) | `grep` della parola corretta in tutta la cartella |

**Registro dei modi di guasto.**
```
  CAPACITÀ            | GUASTO                          | RIMEDIATO? | TEST? | CHI LEGGE VEDE?          | SCRITTO?
  --------------------|---------------------------------|------------|-------|--------------------------|---------
  §7 tabella          | riga 4 fuori tabella; "3 giri"  | N          | N     | testo con "|", Esito vecchio | no (L1)
  §7 giro 2           | AWS attribuito a gstack         | N          | N     | autore sbagliato         | sì, in revisore-esterno.md
  censimento-fonti 50 | "presentate a ICCAD"            | N          | N     | due fonti in contrasto   | no (L3)
```
0 CRITICAL GAP: ogni guasto si vede e nessuno cambia una conclusione.

**Voce esterna.** Non disponibile: Codex non è installato, il compito vieta di contattare altri e non lancio
sottoagenti. Non c'è copertura esterna. Come chiede `CLAUDE.md`, chi coordina deve lanciare un revisore esterno nuovo.

**TODO:** nessuno (HOLD SCOPE; il compito vieta TODOS.md).

**Approval readiness: PASS.** Nessuna riga nuova nel registro delle decisioni. Resta quella del giro 3 (regola Velaura:
deciso da Claude, da rivedere).

## NOT in scope
- Nuove ricerche sulle 31 aziende X e sulle 59 fasi "n" (S5 del documento).
- Rilettura delle citazioni web una per una.

## What already exists
`../aziende-ai/calcoli/*`, `STIMA.md`, `lab/rtl-fpga/testbench-clienti/aziende.csv`, i 6 programmi di `calcoli/`.

## Dream state delta
Il documento risponde alla domanda di Mirco: 186 aziende oltre l'esempio delle 13, con classi e fonti. Mancano ancora
la lista di clienti veri con il flusso di verifica provato e il prezzo del noleggio (S3, S5).

## Diagrammi
Prodotti: flusso dei dati (Sezione 1), stato ideale (0C), registro dei modi di guasto. Macchina a stati, deploy e
rollback non sono pertinenti per un documento. REVISIONE.md non ha diagrammi vecchi.

## Implementation Tasks
- [ ] **T1 (P3, umano: ~3min / CC: ~1min)**: §7, spostare la riga del giro 4 dentro la tabella e aggiornare l'Esito
  (L1). Verifica: la tabella mostrata a schermo ha 4 righe di dati.
- [ ] **T2 (P3, ~3min / ~1min)**: §7, riga 231, spostare la nota su AWS nella colonna del revisore esterno (L2).
- [ ] **T3 (P3, ~2min / ~1min)**: `dati/censimento-fonti.md` righe 50-51, togliere l'attribuzione a ICCAD (L3).
  Verifica: `grep -rn "presentate alla fiera ICCAD" .` non trova niente.

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | correzioni giro 4: 4 fatte, 2 a metà; §7 "fatte tutte" 5° giro |
  | Step 0               | HOLD SCOPE; nessuna decisione nuova         |
  | Section 1  (Arch)    | 0 issues found                              |
  | Section 2  (Errors)  | 3 error paths mapped, 3 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 2 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 1 gap (controllo rilievi/diff) |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (L3)                            |
  | Section 9  (Deploy)  | 1 risk flagged (L1)                         |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 3           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 3 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed (vietato dal compito)      |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not installed; unavailable            |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (flusso dati, stato ideale, guasti)       |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (a mano, PLAN_REALITY non eseguito), 4 unverified |
  +====================================================================+
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
| --- | --- | --- | --- | --- | --- |
| CEO Review | `/plan-ceo-review` | Scope & strategy | 5 | issues_open | mode: HOLD_SCOPE, 0 critical gaps; 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO |
| Outside Review | codex (non installato) | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | - | non eseguita |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | - | non pertinente |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | - | non pertinente |

**OUTSIDE COVERAGE:** codex, plan-review, unavailable (CLI assente). Il revisore esterno di CLAUDE.md è separato: va
lanciato da chi coordina.

**VERDICT:** CEO review senza CRITICO, ALTO o MEDIO. Restano 3 BASSO di forma (§7 e una fonte); le conclusioni sono
stabili. Eng review non eseguita (documento di ricerca, non codice).

NO UNRESOLVED DECISIONS
