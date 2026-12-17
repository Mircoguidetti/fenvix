# 23. gstack `plan-eng-review` della decisione sulla voce C (NUMERI.md §3) — 17/12/2026

Bersaglio fisso: `docs/rtl-fpga/fase2/NUMERI.md` §3 ("voce C della catena: compilatore ottimizzato con MILP, +14 g:
non farla adesso"), con le basi in §1-2 dello stesso file (file non ancora in un commit; ramo `claude/agenti`, ultimo
commit `a9c8423`). Contesto letto: `PROGETTO-fase2.md` §T8 e "Catena", `PIANO-v4.md` (catena), `numeri/dati.txt`,
`risultati/soglia.txt`, `risultati/istruzioni-verilator.txt`, `risultati/fra-fpga.txt`,
`risultati/confronto-verilator.txt`, `ISTRUZIONI-VERILATOR.md` §6, `compilatore/compila.py`, `compilatore/compila_fpga.py`.
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0; aggiornamento 1.112.0.0 disponibile e **non** fatto, come chiesto),
letta per intero (`SKILL.md`, `sections/preamble.md`, `sections/review-sections.md`, `sections/checklist.md`), modo non
interattivo: a ogni domanda della skill ho preso la raccomandazione, segnata "deciso da Claude, da rivedere".
Prove fatte solo in `/tmp/rev_vc/` (`ulimit -v 4000000`); nessun file del repo toccato tranne questo rapporto.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato con prove (comandi sotto, risultati veri):**
  - il conto della soglia: 3.184 × 250 MHz × (35,958 − 2) µs / 5,12 M = 5,28 (giusto); la velocità del 64 core
    250 MHz / (4.193 + 500) = 53,3 kHz (giusta); l'efficienza 256 × 4.193 / 1.541.604 = 0,696 (giusta);
  - **l'efficienza dipende da k sullo stesso chip** (prova P1): Rocket grande, F = 1, compilato a k 64, 128, 256 con il
    compilatore del repo: VCPL 1.847, 1.767, 1.874; istruzioni massime per core 902, 517, 312. Efficienza con
    x86 40.511: 2,92, 5,58, 11,84. Il VCPL non scende sotto circa 1.770 anche con 4 volte i core: il chip è già legato
    al cammino critico, non al lavoro;
  - cammino critico (in istruzioni dopo `legalizza`, `analisi/misura_cammino.py`): Rocket grande 219, Rocket a 64 core
    281 (prova P2);
  - `compila.py` righe 25-27: `K_MAX = 256` per FPGA.
- **NON verificato:** il VCPL del 64 core con più di 32 core per FPGA (la compilazione prende 5,8 GB, oltre il tetto
  delle prove); il VCPL di lr10 (non c'è il suo FNX-IR); il rapporto fra VCPL e cammino critico per il 64 core (STIMATO
  sotto per proporzione con il Rocket grande); il VCPL 4.193 in una corsa del modello C++ (già scritto in NUMERI.md).

## Preambolo e avvio
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.0.0`
  (non fatto), `TELEMETRY: off`, `LEARNINGS: 4 entries loaded`.
- Scope gate: bersaglio nominato con il percorso → eccezione 2, nessuna domanda.
- Brain context: nessun digest. Ricerca web: non serve (nessun pattern nuovo; la domanda è sui numeri del repo).
- Design doc: nessuno nel formato gstack; il "design" è `PROGETTO-fase2.md` §T8, letto. Offerta di `/office-hours`:
  saltata (deciso da Claude, da rivedere: la decisione ha già piano e progetto approvati).
- Prior learnings: 4, nessuno tocca questa decisione.
- Storia: `git log` su `NUMERI.md` e `numeri/`: nessun commit (file nuovi, non ancora in git); nessun revert.

## Step 0: Scope Challenge

### A. Cosa c'è già
| Sotto-problema | Cosa c'è già |
| --- | --- |
| soglia | `numeri/soglia.py` + `soglia.awk`, stessa tabella (verificato: le due tabelle in `soglia.txt` coincidono) |
| VCPL dei chip | `compila_fpga.compila_fpga` (F = 1 e F = 8), misure in `fra-fpga.txt` e `confronto-verilator.txt` |
| VCPL contro k | `compila.compila(k=None)` prova k = 1..256 e tiene i VCPL (`info['provati']`): il dato che serve per vedere come scala il VCPL c'è già nel compilatore, NUMERI.md non lo usa |
| cammino critico | `analisi/misura_cammino.py` |

Lavoro minimo: la decisione è un testo; non propone codice. Conteggio: 0 file di codice, 0 classi → B saltato.
Scope Challenge: **scope accepted as-is**.

### Righe di realtà
| Premessa | Fonte | Esito |
| --- | --- | --- |
| soglia 5,28 (398 core, 250 MHz, 2 µs) | `soglia.txt` righe tabella, conto rifatto | vera |
| efficienza del 64 core 0,70 | `dati.txt` riga `64core-F8`, conto rifatto | vera come numero |
| "il numero che somiglia di più a lr10 è quello del 64 core" (§2) | NUMERI.md §2 | **falsa come base** (R1, R2) |
| "7,5 volte di margine" (§3) | NUMERI.md §3 | **falsa** (R1) |
| la soglia usa C = 3.184 core | `soglia.txt`, PROGETTO §T8 | vera nel conto; il compilatore oggi ne usa al più 2.048 su 8 FPGA (R3) |

REALITY: premise-table finding 5 premesse, 2 false, unverified=0 NUMERI.md:28-36
REALITY: already-done pass nessun commit su NUMERI.md (file nuovo) git status
REALITY: surface-check pass nessun comando o opzione nuovi nella decisione NUMERI.md:30-37
REALITY: binding-decisions pass la catena (PROGETTO-fase2.md:235-240) dice "C serve se l'efficienza misurata non arriva"; la decisione non la contraddice
REALITY: numbers finding margine 7,5× non regge (R1) NUMERI.md:32
REALITY: deferred-asks pass la catena non chiede altro per C PROGETTO-fase2.md:236-237
REALITY: pr-count pass nessuna PR

## Rilievi (formato della skill: voto CRITICO/ALTO/MEDIO/BASSO, confidenza, riga citata, prova)

### R1 — ALTO (confidenza 9/10) — `NUMERI.md:31-32` e §2 riga 29
Riga citata: "Il numero più vicino a lr10 (64 core) è 0,70 contro 5,28 ammessa (7,5 volte di margine) e contro 2,28
nel caso più stretto."

**Il problema:** l'efficienza = core × VCPL / x86 non è una proprietà del chip: cresce con i core usati, perché il
VCPL ha un pavimento (cammino critico) che non scende con più core. Il 64 core è misurato a k = 256 (32 core per FPGA);
la soglia è per C = 3.184 (398 per FPGA). Confrontare 0,70 con 5,28 equivale a dire che lr10 avrebbe
VCPL = 0,70 × 5.120.000 / 3.184 = **1.126** cicli, contro 8.490 ammessi (250 MHz × 33,96 µs): da qui il "7,5".

**Prova (P1, comando eseguito):**
```
/home/claude/strumenti/venv/bin/python -I /tmp/rev_vc/scala.py /tmp/c0/grande.fnx 64 128 256
k 64: VCPL 1847, istruzioni tot 49022, max per core 902, 12 s
k 128: VCPL 1767, istruzioni tot 53246, max per core 517, 30 s
k 256: VCPL 1874, istruzioni tot 59449, max per core 312, 116 s
```
Stesso chip, efficienza 2,92 → 5,58 → 11,84 passando da 64 a 256 core: l'efficienza misurata a un k non si porta a un
altro k. Il VCPL di un SoC Rocket non scende sotto circa 1.770 (Rocket grande, 219 istruzioni di cammino critico; il
64 core ne ha 281, P2), quindi lr10 (SoC Rocket grande, PIANO-v3 riga 11) non può avere VCPL 1.126: il "7,5" viene da
un VCPL impossibile.

**Il margine vero** si scrive in VCPL, dove x86 e C spariscono: serve VCPL_lr10 ≤ f × (35,96 µs − t_x), cioè 8.490
(caso del piano) e 6.490 (caso più stretto: 250 MHz, 10 µs; il caso più stretto in VCPL non dipende dai 225 core).
Con VCPL_lr10 fra il pavimento del Rocket grande (1.767, MISURATO) e il VCPL del 64 core (4.193, dal compilatore):
margine **2,0-4,8 volte** nel caso del piano, **1,5-3,7 volte** nel caso più stretto (STIMATO: l'intervallo è un'ipotesi
su lr10, non una misura). Stima per proporzione del pavimento del 64 core: 281 × 1.767 / 219 ≈ 2.270 (STIMATO), coerente
con le 7 FPGA del 64 core a circa 2.650 (`fra-fpga.txt`).

**Conseguenza sulla decisione:** la raccomandazione "non fare C adesso" **resta sostenuta** anche con il conto giusto
(margine almeno 2 volte nel caso del piano se lr10 non supera il VCPL del 64 core), ma la base scritta è sbagliata e il
margine è sovrastimato di 1,6-3,7 volte. Non è un motivo per fare C; è un motivo per riscrivere §3 in VCPL.

**Correzione proposta (deciso da Claude, da rivedere):** in §3 confrontare VCPL con f × (35,96 µs − t_x), non
efficienze a k diversi; scrivere il margine 2,0-4,8 (STIMATO) con la sua ipotesi; in §2 togliere "somiglia di più a
lr10" (vedi R2).

### R2 — MEDIO (confidenza 8/10) — `NUMERI.md:27-29` e §3 righe 32-35
Righe citate: "Il 64 core ha 1.470.854 operazioni su 256 core, 5.745 per core, con VCPL 4.193: lì conta il lavoro,
come su lr10" e i tre casi per riguardare la decisione.

**Prova (conto):** lr10 con 3.184 core: operazioni FNX-IR stimate da x86 / (x86 per operazione dei nostri chip:
1.541.604 / 1.470.854 = 1,05 sul 64 core; 40.511 / 32.565 = 1,24 sul Rocket grande) = 4,1-4,9 M; per core
**1.290-1.530**, cioè 3,8-4,5 volte meno del 64 core (5.745). Su lr10 a 3.184 core "non conta il lavoro" come sul
64 core: è più vicino al regime del cammino critico (Rocket grande: 509 operazioni per core, legato alla latenza, P1).
Di conseguenza manca il caso che decide davvero: il VCPL di un chip grande con molti core per FPGA (pavimento del
cammino critico + scambi). Il caso (1) "T6 dà un VCPL diverso" non dice di quanto: con il margine giusto (R1) la
decisione cambia se il VCPL vero di lr10 supera 8.490 (6.490 nel caso stretto), cioè 2,0 (1,5) volte il 4.193 di
oggi, non 7,5. Il caso (3) arriva in fase 4, dopo la spesa della fase 3.

**Correzione proposta (deciso da Claude, da rivedere):** aggiungere ai casi: "(0) il VCPL del 64 core (o di un chip
più grande) con 128-398 core per FPGA, oppure il suo pavimento di cammino critico, supera 6.490-8.490"; scrivere le
soglie in VCPL. Misura possibile oggi a 0 €: `compila_fpga(f, 8, k=...)` sul 64 core (5,8 GB, sta nella macchina, non
nel tetto delle mie prove).

### R3 — BASSO (confidenza 9/10) — `compilatore/compila.py:25-27`
Riga citata: "K_MAX = 256: la potenza di 2 sotto i circa 400 core del caso prudente". Il compilatore usa al più 256
core per FPGA (2.048 su 8), la soglia di §1 conta C = 3.184. In VCPL (R1) non conta; in efficienza sì: con C = 2.048
la soglia del caso del piano è 5,28 × 2.048 / 3.184 = 3,40. Basta scriverlo accanto alla tabella (o passare a VCPL).

### Rilievi cercati e non trovati (con prova)
- Conto della soglia e della velocità: rifatti, giusti (sopra).
- Caso (2) di §3 (Verilator con i 64 hart al lavoro fa più istruzioni → efficienza migliore): la direzione è giusta;
  in VCPL (R1) il numero x86 del 64 core non entra nella decisione.
- Le efficienze dei chip piccoli contro la soglia 2,28 in §2 hanno lo stesso difetto di R1 (k diverso da C), ma NUMERI.md
  dice già che non contano per il traguardo: nessun rilievo in più.

## Sezioni della skill

### 1. Architettura
Flusso della decisione:
```
FNX-IR del chip --compila (k scelto da C5a)--> VCPL(k) --+
Verilator (callgrind) --> x86/ciclo ---------------------+--> efficienza(k) = k*VCPL/x86 --X--> confronto con
obiettivo 27,8 kHz --> periodo 35,96 µs --> f*(T - t_x) = VCPL ammesso --> * C / x86_lr10 = efficienza ammessa(C)
                                                    (X: k del chip != C di lr10 -> R1)
corretto:  VCPL_lr10 (stimato da pavimento + lavoro per core) <= f*(T - t_x)
```
Rilievi: R1 (ALTO), R2 (MEDIO), R3 (BASSO). Dispositions: tutti "pending" per chi scrive NUMERI.md, correzioni
proposte sopra (deciso da Claude, da rivedere).

### 2. Qualità
Il conto è in due programmi (py e awk) che coincidono: bene. Nessun rilievo oltre a R1-R3.

### 3. Test
Non c'è codice nuovo. Prova che servirebbe per la base della decisione (un errore che prenderebbe: R1): tabella
VCPL(k) per Rocket grande e 64 core con k fino al massimo per FPGA. Per il Rocket grande l'ho fatta (P1).

Test Plan (non salvato come file a parte: compito limitato al rapporto):
- VCPL(k) del 64 core con F = 8, k = 256, 512, 1.024, 2.048 (k totale), stesso FNX-IR `cc58e734…`;
- cammino critico in cicli (non in istruzioni) del 64 core, per il pavimento.

### 4. Prestazioni
La misura proposta (64 core a k alto) prende circa 37 min e 5,8 GB a k 256 (`fra-fpga.txt`); a k più alto il tempo
di `compila` cresce (Rocket grande: 12 s → 116 s da k 64 a 256, P1): scala sconosciuta per il 64 core.

## Outside Voice
Non lanciata: il compito vieta di lanciare altri agenti (il revisore esterno lo lancia chi ha chiesto questa revisione).
outside_status: skipped (vietato dal compito).

## NOT in scope
- Decidere se fare la voce C: la raccomandazione resta di chi scrive NUMERI.md; qui solo la base.
- Misurare il 64 core a k alto (oltre il tetto di memoria delle prove).

## What already exists
`compila.compila(k=None)` registra già `info['provati']` = {k: VCPL}: è il dato di R1/R2 senza codice nuovo.

## Failure modes
- Se la base resta in efficienza, una T6 che desse VCPL 3 volte più alto (12.600) passerebbe come "ancora dentro il
  margine 7,5" mentre in VCPL è già fuori (8.490): errore silenzioso nella decisione. Coperto dalle correzioni R1-R2.
  Critical gap: 0 (c'è la revisione prima che valga).

## Worktree parallelization
Un solo filone (testo di NUMERI.md). 1 corsia, sequenziale.

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe, 0 premesse non verificate (2 false)
- Architecture Review: 3 rilievi (R1 ALTO, R2 MEDIO, R3 BASSO)
- Code Quality Review: 0
- Test Review: diagramma fatto, 1 buco (VCPL contro k del 64 core)
- Performance Review: 0
- NOT in scope: scritto
- What already exists: scritto
- TODOS.md updates: 0
- Failure modes: 0 critical gaps
- Unresolved decisions: 3 (correzioni R1-R3, per chi scrive NUMERI.md)
- Outside voice: skipped (vietato dal compito)
- Parallelization: 1 corsia, 0 parallele / 1 sequenziale
- Lake Score: N/A

## Esito
Rilievi: CRITICO 0, ALTO 1, MEDIO 1, BASSO 1. **NON PULITO** (R1 ALTO).
Risposta alle domande chiave: (a) No: il numero del 64 core non è una base valida per dire che lr10 sta sotto la soglia
**nel modo in cui è usato** (efficienza a k = 256 confrontata con una soglia a C = 3.184; prova P1). (b) Nessun motivo
provato che la decisione "non fare C adesso" sia sbagliata: rifatta in VCPL resta sostenuta con margine 2,0-4,8 volte
nel caso del piano (STIMATO, ipotesi: VCPL di lr10 fra 1.767 e 4.193), non 7,5.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non lanciata | Independent 2nd opinion | 0 | skipped | vietata dal compito |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 3 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessuna in questa revisione (skipped: il compito vieta altri agenti).
- **VERDICT:** nessuna revisione CLEAR; eng review required (dopo la correzione di R1).

**UNRESOLVED DECISIONS:**
- R1: riscrivere §3 in VCPL (margine 2,0-4,8 STIMATO, non 7,5)
- R2: aggiungere il caso "VCPL a molti core per FPGA" e soglie in VCPL; togliere "somiglia di più a lr10"
- R3: scrivere che il compilatore usa al più 2.048 core (K_MAX) accanto a C = 3.184
