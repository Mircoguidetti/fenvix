# Revisione gstack `plan-ceo-review`, giro 4: REVISIONE.md (aziende di chip AI)

gstack 1.112.1.0 (commit `37b3e49df`, non modificato), skill `plan-ceo-review`, modo **HOLD SCOPE**, senza utente
interattivo: ai punti di approvazione ho scelto la raccomandazione ("deciso da Claude, da rivedere"). Letti per intero:
`SKILL.md`, `sections/preamble.md`, `sections/review-sections.md`, `sections/checklist.md`. Revisore: istanza di
Claude nuova, che non ha scritto né corretto il documento. Scritto solo questo file: nessun log in `~/.gstack`, nessun
TODOS.md, nessun contatto con persone o aziende, nessuna pagina web letta.

Oggetto: `docs/rtl-fpga/aziende-ai-revisione/REVISIONE.md` con `dati/` e `calcoli/`, al commit `a7ffa8d`
("correzioni del giro 3"), confrontato con `HEAD~1` (`bac1194`). Contesto letto: `CLAUDE.md`, rapporti `gstack/01-`,
`02-`, `03-`, `revisore-esterno.md`, `../aziende-ai/ANALISI.md` (riga 501), `lab/rtl-fpga/testbench-clienti/aziende.csv`
(riga 17).

## Rilievi per voto

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 0 | - |
| MEDIO | 0 | - |
| BASSO | 3 | K1, K2, K3 |

**Verdetto:** nessun errore CRITICO, ALTO o MEDIO provato. Le 4 correzioni del giro 3 (H1-H4) sono fatte nei dati e
nei programmi. I 12 programmi (6 della revisione, 6 dell'analisi originale) rigirano con `diff` vuoto. Ogni numero del
testo coincide con le uscite e con i CSV. Le correzioni hanno lasciato 3 resti piccoli (BASSO): un "15" non aggiornato
in C5 (ora sono 14), la nota del revisore sul giro 2 ("AWS") non annotata mentre il §7 dice "fatte tutte", e la nota
di Tachyum senza la fonte del dato vecchio. Nessuno cambia una conclusione.

## Rilievi, con prova e correzione

### K1 (BASSO): C5 dice ancora "fra le 15 seed/A/B con dati", ma dopo la regola Velaura sono 14

**Dove:** REVISIONE.md riga 169 (§4.2, C5, colonna Verdetto). È nella stessa cella corretta al giro 3: lì "10 su 15"
è diventato "9 su 14", ma il "15" più avanti è rimasto.

**Prova:**
- `calcoli/risultato_conta_emu.txt` (rigirato oggi, `diff` vuoto): `fase seed/A/B (dichiarata nel file): 23 aziende; ...`
  e `con dati sul flusso (senza X): 14`.
- Stessa riga 169, prima parte: "9 su 14 seed/A/B nominano l'emulazione". Nella stessa cella ci sono quindi due totali
  diversi (14 e 15).
- `grep -n -o ".\{60\}\b15\b.\{40\}" REVISIONE.md` trova solo questa riga.

**Effetto:** la conclusione non cambia. Con 14 resta vero che nessuna nomina Verilator (`risultato_conta_emu_awk.txt`:
`Verilator fra seed/A/B: 0`).

**Correzione:** riga 169, "fra le 15 seed/A/B con dati" → "fra le 14 seed/A/B con dati".

### K2 (BASSO): §7 dice "fatte tutte" per il giro 3, ma una parte di H2 non è fatta

**Dove:** REVISIONE.md riga 231 (§7, giro 2, colonna "Revisore esterno") e riga 232 (giro 3, colonna Correzioni:
"fatte tutte").

**Prova:** la correzione di H2 al giro 3 (`gstack/03-plan-ceo-review-giro3.md`, H2) aveva due parti: (1) il totale 186
e (2) "Nel §7, giro 2, colonna del revisore: annotare che 'AWS' era un errore del revisore". La parte (1) è fatta
(riga 20). La parte (2) no. La riga 231 dice ancora "18 aziende in più sono meno, AWS e Sapeon" e non ha nessuna
annotazione (`sed -n 231p REVISIONE.md`). `git diff HEAD~1` cambia, nella riga 231, solo la colonna Correzioni.

Il conto conferma che AWS non era fra le 18. Ho confrontato per nome i CSV degli emulatori con `censimento.csv` e poi
ho controllato a mano i nomi scritti in modo diverso (Houmo AI/HOUMO.AI, CelestialAI/Celestial AI). Le aziende fuori
dal censimento sono esattamente 18 e AWS non c'è.

**Perché conta:** è la quarta volta di fila che il §7 dichiara complete delle correzioni che lo sono solo in parte
(R2 → G1 → H1 → K2). Qui l'effetto è minimo, perché la riga 232 scrive "totale 186" e `revisore-esterno.md` spiega
l'errore su AWS.

**Correzione:** nella riga 231, colonna "Revisore esterno", aggiungere "(AWS era un errore del revisore: non è fra le
18; corretto al giro 3)". Oppure scrivere nella riga 232 "fatte, tranne l'annotazione su AWS nella riga del giro 2".

### K3 (BASSO): nella riga di Tachyum del censimento il dato vecchio ha perso la fonte

**Dove:** `dati/censimento.csv`, riga di Tachyum (cambiata al giro 3).

**Prova:** la correzione di H3 chiedeva di mettere in `fonte_url` il link del comunicato Tachyum "e lasciare
newmarketpitch nella nota come fonte del dato vecchio". Il link è stato cambiato. La nota dice ancora "prima: B, 25 nel
2021", ma non dice da dove viene: `sed -n '/^Tachyum/p' dati/censimento.csv | grep -c newmarketpitch` dà `0`.

**Correzione:** in fondo alla nota aggiungere "(dato vecchio da newmarketpitch, ai-chip-top-startups-valuation)".

## Le correzioni del giro 3, una per una

| Rilievo giro 3 | Stato oggi | Prova |
| --- | --- | --- |
| H1(a) fasi delle 7 righe delle 13 | **Fatto** | `emulatore-13.csv`: Etched C, SambaNova D+, Tenstorrent D+, Positron C, FuriosaAI D, Taalas acquisita, Lightmatter D+, tutte "(dal censimento)". Coincidono con la colonna 6 di `censimento.csv`. Groq "licenza (D+ nel censimento)" |
| H1(b) regola Velaura | **Fatto** | §3.1 righe 90-92. Cella: "C (fase piu alta raggiunta: ...)". `conta_emu.py` non la mette più fra le seed/A/B |
| H1 numeri 9 su 14 | **Fatto** nelle righe 46 e 101 e nella prima parte di C5. **Resta** il "15" più avanti in C5 (K1) | `risultato_conta_emu.txt`: 23; P 1, A 8, F 1, N 4, X 9; 14 con dati; 64,3% |
| H1(c) §7 vero | **Fatto** per il giro 2 ("le fasi delle 13 sono state completate solo al giro 3"). Per il giro 3 vedi K2 | riga 231 |
| H2 totale 186 | **Fatto**. Annotazione su AWS nel §7 non fatta (K2) | riga 20; 169 + 18 − 1 = 186; 13/186 = 7,0% |
| H3 link Tachyum | **Fatto**. Fonte del dato vecchio tolta (K3) | `fonte_url` = comunicato tachyum.com |
| H4 intestazione di `fisher.py` | **Fatto** | riga 2: "Secondo modo: fisher.awk" |
| H4 cocotb e Verilator seed/A/B in awk | **Fatto** | `risultato_conta_emu_awk.txt`: `cocotb: 3; Verilator fra seed/A/B: 0`, uguale a `conta_emu.py` |
| Revisore esterno giro 3 (186) | **Fatto** | riga 20 |

**Errori nuovi portati dalle correzioni:** K1 (aggiornamento lasciato a metà nella stessa cella) e K3 (fonte tolta).
Ho controllato anche altri due possibili problemi, e non sono errori:
- La nuova riga di `conta_emu.awk` per Verilator fra le seed/A/B non accetta le fasi scritte solo "a" o "b", come fa
  invece la regola "presto". Nessuna cella ha però una fase scritta così (colonna 3 dei tre CSV letta per intero),
  quindi il numero non cambia.
- La regola "fase più alta raggiunta" non sposta altre aziende. Le altre aziende che hanno cambiato nome sono
  Tensordyne (Series C) e femtoAI (n). L'altra cella con due round, Rain AI ("Series A (B da 150 fallita...)"), ha come
  fase più alta la A.

## Cosa ho controllato ed è giusto

- **6 programmi della revisione**, rigirati oggi con `python3 -I` e awk: `conta_emu.py`, `conta_emu.awk`, `fisher.py`,
  `fisher.awk`, `pareggio.py`, `pareggio.awk`. `diff` vuoto con tutti i 6 `risultato_*.txt`.
- **6 programmi dell'analisi originale**: `conta.py`, `conta.awk`, `ore.py`, `ore.awk`, `parendi.awk` (su
  `lab/rtl-fpga/dati/parendi_tab3.csv`) e `piccoli.awk`. `diff` vuoto per tutti e 6. 21,6, 50,4 e 71,9 volte sono in
  `risultato_conta.txt`.
- **CSV:** ogni riga dei tre file degli emulatori ha 14 colonne (14 + 44 + 43 righe con l'intestazione).
- **§2, rifatto con awk su `censimento.csv`:** 169 righe. Tipi 44/41/25/18/15/11/6/9. Fasi: seed 11, A 16, B 16,
  C 17, D + D+ 3 + 11 = 14, quotate 29, acquisite 7, n 59. Paesi: USA 73, Cina 42, UK 9, Corea 7, Israele 6,
  Giappone 5. Iniziali 43. Hygon, Black Sesame, Sophgo e Intellifusion non sono nel censimento, come dice il testo.
- **§1 punto 1:** 18 aziende fuori dal censimento (Akeana, Ventana, Baya, Upscale AI, Snowcap, TetraMem, femtoAI,
  Eridu AI, Kinara, Black Sesame, Chain Reaction, Hygon, Sapeon, SpiNNcloud, Codasip, Black Semiconductor, Salience
  Labs, Bitfury). Totale 186; le 13 sono il 7,0%.
- **§3.2:** le 13: P1 A10 F1 N1 X0, 84,6%. Le 79: P8 A26 F1 N13 X31, 70,8%. Tutte 92: 73,8%, N 23,0%. Seed/A/B:
  23, 9 su 14 (64%). Big tech: 6 A. Verilator 2 su 92, cocotb 3 su 92. P = 9, con gli stessi nomi del testo.
- **Gruppo N:** 14 nomi uguali al §3.3. UVM 10, simulatore commerciale 3, Verilator 1 (Fractile). DeepX e Syntiant
  sono in fase D. NeuReality e Akeana hanno fase `n`, come scrive C5 ("fase non trovata").
- **Fisher:** p = 0,482 in tutti e due i modi.
- **Pareggio:** 25,4 / 34,3 / 32,5 / 43,8 milioni di cicli al 3×; 50,8-87,7 all'1,5×; 46-58 e 91-117 minuti.
- **Riferimenti al repo:** `ANALISI.md` riga 501 è la riga del giro 5. `aziende.csv` riga 17 è Normal Computing, con
  emulazione = 1.
- **NON verificato da me (nessuna pagina web letta in questo giro):** le citazioni web dei CSV, heise 135, TechNode
  3.901, il comunicato Tachyum, la Series C di Auradine (153 M$, 2025) usata per la regola Velaura.

## Revisione gstack, sezione per sezione (HOLD SCOPE)

**Avvio e preambolo.** Non ho lanciato `gstack-skill-start`, la telemetria, `gstack-plan-reality check`,
learnings e brain, perché scrivono o leggono lo stato in `~/.gstack` e il compito lo vieta. Ho usato il modo
degradato: nessuna domanda di onboarding. Base: `a7ffa8d` (HEAD), confrontata con `HEAD~1`. Non c'è un design doc.
Ho saltato l'offerta di `/office-hours` perché la sessione è avviata da un'altra sessione, senza utente. Aside e Codex
non sono installati (`command -v codex aside`: assenti). Non ho fatto ricerche web, perché non servono per verificare
le correzioni.

**Audit di sistema.** Tre commit sulla cartella (`ed8b17c`, `bac1194`, `a7ffa8d`), nessuno stash. Il giro 3 ha toccato
10 file (+371/−23, compreso il rapporto 03). Problema ricorrente: il §7 dichiara complete delle correzioni fatte solo
in parte. È il quarto giro di fila, anche se questa volta riguarda solo un'annotazione (K2). Causa: nessun controllo
confronta la lista dei rilievi, punto per punto, con il diff.

**0A Premessa.** La domanda di Mirco era: quali sono le altre aziende di chip oltre le 13, e cosa vale l'analisi. Il
documento risponde in modo diretto: 186 aziende, 92 classificate sul flusso di verifica. Il giro 4 controlla soltanto
che le correzioni siano fatte.

**0B Riuso.** Il documento riusa `../aziende-ai/calcoli/`, `STIMA.md`, `aziende.csv` e `parendi_tab3.csv`, senza
rifarli.

```
REALITY: premise-table pass 12 programmi rigirati, numeri del testo controllati; unverified=5 (citazioni web, heise, TechNode, Tachyum, Auradine C) REVISIONE.md:18-30
REALITY: already-done pass git diff HEAD~1: H1-H4 applicati nei dati e nei programmi REVISIONE.md:90-101
REALITY: surface-check pass le righe "Uso:" dei 12 programmi funzionano come scritte calcoli/conta_emu.awk:1
REALITY: binding-decisions pass CLAUDE.md: nessun "da chiudere"; due modi per ogni conto; regola Velaura segnata "deciso da Claude, da rivedere" REVISIONE.md:90-92
REALITY: numbers finding "15" rimasto in C5 (K1) REVISIONE.md:169
REALITY: deferred-asks pass la richiesta "altre aziende oltre le 13" è soddisfatta (186) REVISIONE.md:3-6,18-25
REALITY: pr-count n/a nessuna pull request (documento di ricerca)
```
PLAN_REALITY: non eseguito (non scrivo stato gstack). Righe 7/7, compilate a mano.

**0C Stato ideale.**
```
  OGGI (giro 4)                        QUESTA REVISIONE             TRA 12 MESI
  186 aziende, 92 classificate,  --->  0 C / 0 A / 0 M; 3 B   --->  lista di clienti veri con flusso di
  12 programmi uguali                  (resti di correzioni)        verifica provato; prezzo del noleggio
```

**0D.** Non serve nessuna scelta nuova. La regola Velaura del giro 3 resta "deciso da Claude, da rivedere".

**0E Modo.** Mode: HOLD SCOPE; approved decisions: none. Il compito chiede HOLD SCOPE in modo esplicito. Ci sono 3
correzioni di testo e dati: HOLD le controlla senza aggiungere ricerche. No new approach decision was needed.

**0G (HOLD).** Le correzioni toccano 2 file (REVISIONE.md, censimento.csv). Nessun programma va cambiato. Non c'è niente
da rimandare.

**0I Interrogazione nel tempo.** Ora 1: tre modifiche di testo. Dopo: nessun numero da rigirare, perché K1-K3 non
toccano i dati contati. Stima: circa 10 minuti per una persona, circa 3 minuti con CC.

**Sezioni 1-11.**
1. *Architettura (flusso dei dati):* invariata rispetto al giro 3.
   ```
   censimento.csv ──(fase "dal censimento")──> emulatore-*.csv ──> conta_emu.py / .awk ──> risultato_*.txt ──> REVISIONE.md
        │ (K3: nota Tachyum)                                                                    │ (K1: "15" in C5)
        └──> conteggi §2 (awk, rifatti oggi: uguali) ──> §1 punto 1 (186: giusto)               └──> §7 (K2)
   ```
   Rilievi: K1.
2. *Mappa errori e rimedi:* registro sotto. Rilievi: K1, K2, K3.
3. *Sicurezza:* solo dati pubblici di aziende, nessun dato personale o segreto. Nessun problema trovato.
4. *Flusso dati e casi limite:* nomi scritti in modo diverso fra i file (HOUMO.AI/Houmo AI, Celestial AI/CelestialAI)
   controllati a mano: il 186 è giusto. Celle con più fasi: solo Velaura e Rain AI, tutte e due trattate bene. No issues
   found.
5. *Qualità dei programmi:* la nuova riga awk non accetta le fasi "a" e "b" scritte da sole, ma senza effetto (nessuna
   cella è scritta così). Non è un errore. No issues found.
6. *Test:* i due modi coincidono su tutti i numeri. Manca ancora un controllo automatico "rilievi del giro contro diff":
   con quel controllo K2 non sarebbe nato. Rilievi: K2.
7. *Prestazioni:* non pertinente. No issues found.
8. *Osservabilità:* ogni riga ha citazione e URL. Fa eccezione il dato vecchio di Tachyum (K3). Rilievi: K3.
9. *Uscita:* il §7 dice "fatte tutte" (K2). Rilievi: K2.
10. *Traiettoria:* reversibilità 5/5 (è testo). Debito: 3 voci (K1-K3).
11. *Design e UX:* SKIPPED (no UI scope).

**Registro errori e rimedi.**

| Capacità | Cosa può andare storto | Rimedio oggi | Chi lo controlla |
| --- | --- | --- | --- |
| Numeri nel testo | aggiornati solo in parte dentro una cella | nessuno (K1) | `grep` del vecchio numero dopo ogni correzione |
| Stato dei giri (§7) | "fatte tutte" con una parte mancante | nessuno (K2) | lista dei rilievi spuntata contro il diff |
| Fonti dei dati | fonte del dato vecchio tolta quando si cambia l'URL | nessuno (K3) | revisore |

**Registro dei modi di guasto.**
```
  CAPACITÀ      | GUASTO                         | RIMEDIATO? | TEST? | CHI LEGGE VEDE?         | SCRITTO?
  --------------|--------------------------------|------------|-------|-------------------------|---------
  C5            | "15" invece di 14              | N          | N     | due totali nella cella  | no (K1)
  §7 giro 2     | "AWS" non annotato             | N          | N     | errore del revisore     | sì, in revisore-esterno.md
  Tachyum nota  | dato 2021 senza fonte          | N          | N     | dato senza origine      | no (K3)
```
0 CRITICAL GAP: ogni guasto si vede e nessuno cambia una conclusione.

**Voce esterna.** Non disponibile: Codex non è installato, il compito vieta di contattare altri e non lancio
sottoagenti. Non c'è copertura esterna. Come chiede `CLAUDE.md`, chi coordina deve lanciare un revisore esterno nuovo.

**TODO:** nessuno (HOLD SCOPE; il compito vieta TODOS.md).

**Approval readiness: PASS.** Nessuna riga nuova nel registro delle decisioni. Resta quella del giro 3 (regola
Velaura: deciso da Claude, da rivedere).

## NOT in scope
- Nuove ricerche sulle 31 aziende X e sulle 59 fasi "n" (S5 del documento, prossimo turno).
- Rilettura delle citazioni web una per una.
- Trovare altre aziende oltre le 186 (S5).

## What already exists
`../aziende-ai/calcoli/*` (riusati e rigirati), `STIMA.md`, `lab/rtl-fpga/testbench-clienti/aziende.csv`,
`parendi_tab3.csv`.

## Dream state delta
Il documento risponde alla domanda di Mirco: 186 aziende oltre l'esempio delle 13, con classi e fonti. Mancano ancora
la lista di clienti veri con il flusso di verifica provato e il prezzo del noleggio (S3, S5).

## Diagrammi
Prodotti: flusso dei dati (Sezione 1), stato ideale (0C), registro dei modi di guasto. Architettura, macchina a
stati, deploy e rollback: non pertinenti per un documento. Diagrammi vecchi: REVISIONE.md non ne ha.

## Implementation Tasks
- [ ] **T1 (P3, umano: ~2min / CC: ~1min)**: REVISIONE.md riga 169, "le 15" → "le 14". Da: K1. Verifica: il `grep` di
  " 15 seed" non trova niente.
- [ ] **T2 (P3, ~3min / ~1min)**: §7 riga 231, annotare l'errore su AWS (oppure correggere "fatte tutte" alla riga
  232). Da: K2.
- [ ] **T3 (P3, ~2min / ~1min)**: `dati/censimento.csv`, nota di Tachyum: fonte del dato 2021. Da: K3. Verifica:
  rigirare i conteggi del §2 con awk (non devono cambiare).

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | correzioni giro 3 fatte; 3 resti piccoli; §7 "fatte tutte" 4° giro |
  | Step 0               | HOLD SCOPE; nessuna decisione nuova         |
  | Section 1  (Arch)    | 1 issue found (K1)                          |
  | Section 2  (Errors)  | 3 error paths mapped, 3 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 2 edge cases mapped, 0 unhandled            |
  | Section 5  (Quality) | 0 issues found                              |
  | Section 6  (Tests)   | Diagram produced, 1 gap (K2)                |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 1 gap found (K3)                            |
  | Section 9  (Deploy)  | 1 risk flagged (K2)                         |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 3           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 3 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 3 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex unavailable (non installato; contatti vietati) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (flusso dati, stato ideale, modi di guasto) |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 1 (regola Velaura, dal giro 3, deciso da Claude, da rivedere) |
  | Reality rows         | 7/7 rows (PLAN_REALITY non eseguito), 5 unverified |
  +====================================================================+
```

## Unresolved Decisions
- Regola per la fase di Velaura (fase più alta raggiunta, oppure ultimo round dichiarato), dal giro 3: deciso da
  Claude, da rivedere da Mirco.

Review Log, decision log, telemetria e refresh della cache: **not persisted** (il compito vieta di scrivere in
`~/.gstack`). Campi: `{"skill":"plan-ceo-review","status":"issues_open","unresolved":1,"critical_gaps":0,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"a7ffa8d"}`.
Non ho lanciato `gstack-review-read`, quindi non mostro la dashboard e non ne invento il contenuto. Prossimo passo
consigliato: un revisore esterno nuovo. Si applica una sola revisione, quindi non c'è un menu.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 4 | ISSUES OPEN (not persisted nel registro gstack) | mode: HOLD_SCOPE, 0 critical gaps; 0 C, 0 A, 0 M, 3 B |
| Outside Review | Codex | Independent 2nd opinion | 0 | unavailable | Codex non installato, contatti vietati: no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | non lanciata | - |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | non pertinente | - |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | non pertinente | - |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; nessun sottoagente; contatti vietati dal compito).
- **VERDICT:** nessuna revisione CLEAR per gstack (3 BASSO aperti). Per la regola di `CLAUDE.md`, in questo giro non
  c'è nessun CRITICO, ALTO o MEDIO provato. Eng review required.

**UNRESOLVED DECISIONS:**
- Regola per la fase di Velaura AI (dal giro 3): "fase più alta raggiunta", deciso da Claude, da rivedere
