# Revisione gstack `plan-eng-review` del piano del knock-out fine, giro 2 (21/12/2026)

Bersaglio (scelto dalla sessione che mi ha lanciato, non chiesto): `docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md`,
dopo le correzioni del giro 1 (`01-plan-eng-review.md`, `02-revisore-esterno-piano.md`).
Skill: gstack `plan-eng-review`, repo garrytan/gstack commit a7273c0, copia in `/home/claude/gstack/src/plan-eng-review/`
(`SKILL.md`, `sections/review-sections.md`, `sections/preamble.md`, `sections/checklist.md`), seguita a mano.
Nessun file del repo modificato tranne questo rapporto. Nessuna misura sul chip (i `.fnx` non ci sono): lettura del
codice, conti sui JSON salvati e tre piccole prove Python su FNX-IR finti fuori dal repo (`/tmp/kofine2/prova.py`,
`prova2.py`, `prova3.py`), lanciate con `/home/claude/strumenti/venv/bin/python -I`.

## Come è stata eseguita la skill (e cosa è stato saltato)

- Scope gate: eccezione 2 (bersaglio nominato con il percorso).
- Script `bin` di gstack non installati: saltati `gstack-skill-start` (modo degradato), `gstack-slug`,
  `gstack-design-doc-find`, `gstack-plan-reality rows/check`, learnings, Review Log, telemetria. Righe REALITY scritte
  a mano, senza `PLAN_REALITY`.
- Voce esterna (Outside Voice): non disponibile in questo processo (niente codex, niente strumento per lanciare
  un'altra istanza). Saltata: il revisore esterno va lanciato a parte dalla sessione madre.
- Ricerca web: non usata (nessuno schema esterno nuovo; tutto è codice del repo).
- Domande: questo processo non può chiedere. Ogni scelta è **deciso da Claude, da rivedere**.

## Step 0: Scope Challenge

- Cosa esiste già: invariato rispetto al giro 1 (`knockout.knockout`, `confronta`, `ingressi_di`, `risveglio.trova_rom/
  metti_rom`, `due_rocket.misura`, `base_stesso_compilatore.velocita`).
- Lavoro nuovo: `ko_fine.py`, il suo test, `ko_fine_conto.sh`: 3 file, 0 classi. Sotto la soglia (8 file / 2 classi):
  parte B saltata. **Scope accettato così com'è.**

Righe REALITY (a mano):

- REALITY: premise-table finding 2 premesse del piano non reggono: "memr a costante resta calcolata nel chip" con `knockout` così com'è (N1), e "lascia-uno-fuori prova le costanti" per le istanze con un solo carico che le sveglia (N2) PIANO-KO-FINE.md:44-47, 71-77, 85-88; unverified=1 (compilatore del 17/12 = quello di `risveglio-base.json`: si prova al passo 1b).
- REALITY: already-done pass nessun `ko_fine` nel repo (`grep -rn "ko_fine\|knock-out più fine" lab/rtl-fpga/idee-fable/`: niente) PIANO-KO-FINE.md:14-15
- REALITY: surface-check pass le funzioni usate esistono; i file di `lab/rtl-fpga/idee-fable/` sono identici fra `559e3dca` e HEAD (`git diff --stat 559e3dca HEAD -- lab/rtl-fpga/idee-fable/`: vuoto; cambiano solo `converti.py` e il compilatore), quindi la copia in `git worktree` del passo 1 funziona PIANO-KO-FINE.md:36-40
- REALITY: binding-decisions pass D2 citata con data e ora PIANO-KO-FINE.md:3-4
- REALITY: numbers pass 41.323 (S' M1 k=11), 39.360, 3.245, 1,0954, intero M1 k=12 VCPL 3.954, intero migliore M2 k=24 VCPL 3.923: tutti ritrovati in `risveglio-base.json`; 1.963/3.245 = 60,5%; stima 215-245 min = 3,6-4,1 h PIANO-KO-FINE.md:11-13, 35-36, 103
- REALITY: deferred-asks pass (nessuna issue collegata)
- REALITY: pr-count pass nessun PR; 3 file nuovi in una cartella PIANO-KO-FINE.md:5-7

## Controllo delle correzioni del giro 1

| rilievo giro 1 | dove nel piano | esito |
| --- | --- | --- |
| R1 ALTO regola unica degli ingressi | passo 3, r. 53-59 | corretto. In più: con questa regola ogni ingresso è già vivo nella variante (è letto da logica viva nell'intero e sta fuori dalla logica tolta), quindi il "si ripete" converge al primo giro; nessun problema |
| R2 MEDIO `memr` su memoria viva | passo 2 r. 45-46, passo 3 r. 56 | **non corretto**: la correzione non funziona con `knockout` così com'è (N1) e copre solo le `memr` a costante (N3) |
| R3 MEDIO F2 senza `confronta` | passo 4, r. 60-62 | corretto |
| R4 MEDIO un solo carico fuori | passo 5b | corretto solo in parte (vedi esterno 1) |
| R5 BASSO tempo delle tracce | stima r. 99 | corretto (30-60 min) |
| R6 BASSO secondo modo sul JSON | passo 6 | corretto per il guadagno; il nuovo conto di costanti e operazioni è sbagliato (N4) |
| R7 BASSO soglia con F2 | passo 5, r. 69 | corretto |
| R8 BASSO K per W | piano B, r. 114-115 | corretto |
| esterno 1 ALTO C8 non prova 9 istanze | passo 5b, regola r. 85-88 | **non corretto nella sostanza** (N2) |
| esterno 2 MEDIO worktree | passo 1 | corretto e verificato (file uguali a `559e3dca`) |
| esterno 3, 5 BASSI | passi 4-5 | corretti |
| esterno 4 BASSO secondo conto del taglio | passo 6 | vedi N4 |

## Sezione 1: Architettura

Flusso invariato rispetto al giro 1, con in più il lascia-uno-fuori (5b) e la regola unica degli ingressi.
Design-twice: nessun modulo con interfaccia pubblica (script di laboratorio): saltato.

### N1 — ALTO — Una `memr` messa a costante non "resta calcolata nel chip": `knockout` la scarta anche se è fra le `radici_in_piu`

`[CRITICAL] (confidence: 9/10)` PIANO-KO-FINE.md:45-47 e 56-57 contro knockout.py:211 e 258.

Il piano dice: "Una lettura di memoria (`memr`) messa a costante resta calcolata nel chip e il suo valore va all'host"
(r. 45-46), e al passo 3 usa `knockout.knockout(f, m, S', costanti di S' ∪ costanti di W, ingressi)` **così com'è**,
con le `memr` a costante passate come `radici_in_piu` (r. 56-57). Ma in `knockout.py`:

- r. 211: `if v in costanti or v in ingr: continue` — una radice in più che è anche costante non diventa mai viva;
- r. 258: `for j, v in enumerate(sorted(x for x in radici_in_piu if x not in f.mems and x not in costanti)):` — e non
  diventa nemmeno un'uscita `__ingresso_host`.

Prova (`/tmp/kofine2/prova.py`): memoria `W/M` con scritture, `memr` di W messa a costante e passata come radice in
più, letta da un registro fuori. Risultato: `memr in g 0`, `uscite di g ['o']` (nessuna `__ingresso_host`).

Effetto: la variante compilata non contiene il lavoro che il piano dice resta nel chip (le letture e, con F2, anche
la memoria, se la leggono solo `memr` a costante, con le sue scritture e il loro cono); i bit per l'host si contano
per un valore che il chip non calcola più. Il guadagno misurato è **più alto** del modello del piano, in silenzio, e
`confronta` non lo vede (la `memr` tolta non è un'uscita della cima). Le code di W (`Queue8_*`, code MMIO,
`nodeIn_b_q`, `nodeOut_c_q`) sono il caso tipico di memorie lette da `memr`; quante `memr` di W sono ferme **non si
può sapere** senza i `.fnx`.

Correzione (deciso da Claude, da rivedere): le `memr` non si mettono a costante, come le memorie (passo 2: "Le memorie
e le loro letture non si mettono a costante"). Restano calcolate nel chip con il loro valore vero; se le legge la
logica tolta diventano ingressi per l'host con la regola normale. Così `knockout` resta "così com'è" e la frase di
r. 45-47 sparisce. Nel test piccolo: il caso di `prova.py` deve dare una `memr` in `g`.

### N2 — ALTO — Il lascia-uno-fuori non prova le costanti delle 5 istanze svegliate da un solo carico, che valgono il 59-77% di W; la regola VIVA le lascia passare

`[CRITICAL] (confidence: 9/10)` PIANO-KO-FINE.md:71-77 e 85-88.

Dati (`risultati/risveglio.json`, `carichi.*.sveglie`, ristretto alle 16 istanze di `S_primo.tolte`; costo L2 da
`test3-knockout.json`, `A_misura.top20`, minimo della lista 85):

| istanze di W | svegliate da | costo L2 su A |
| --- | --- | --- |
| `ptw` | solo C3 | 1.156 |
| `fpuOpt/fpmu` | solo C1 | 534 |
| `cbus/wrapped_error_device` | solo C5 | 226 |
| `TLBroadcastTracker_1` | solo C7 | 85 |
| `clint_domain/intsource` | solo C2 | < 85 |
| `tlb_pmp`, `pma` | C0-C8 | 495 + 111 |
| altre 9 (3 `Queue8`, `nodeIn_b_q`, `nodeOut_c_q`, 4 code MMIO) | 2-9 carichi | < 85 ciascuna |

Le 5 istanze con un solo carico valgono 2.001-2.086, le altre 11 606-1.371: le prime sono il **59-77%** del costo di
W (2.001/3.372 e 2.086/2.692). Il costo L2 è solo il peso di ogni istanza, non le istruzioni compilate (relazione
STIMATA). Anche togliendo il 100% delle 11 istanze provabili (al più il 41%) non si arriva al 60% che serve per 1,15.

Perché il passo 5b non le prova. Con il carico L lasciato fuori, un'istanza svegliata solo da L non è svegliata da
nessuno degli altri: negli altri 10 carichi è sempre ferma e le sue costanti imparate sono quelle "da spenta", che L
rompe. Questo vale per tutti e due i metodi: il metodo a grana di istanza rompe già esattamente sui carichi che sono
gli unici a svegliare qualcosa, cioè **C1, C2, C3, C5, C7 (5 carichi su 11)**, conto fatto ora da `risveglio.json`
(A e B non svegliano niente per costruzione di K_S). La regola r. 85-88 chiede solo che il fine non rompa **più**
carichi di quello: il fine passa se regge su A, B, C0, C4, C6, C8, cioè solo sulle istanze svegliate da almeno due
carichi. Le costanti interne di `ptw`, `fpmu`, `wrapped_error_device`, `TLBroadcastTracker_1`, `intsource` (imparate
quando sono sveglie, da un solo programma) non sono mai messe alla prova da nessun carico, e un VIVA (≥ 1,15) per i
conti sopra poggia per forza su di loro. È proprio il rilievo ALTO del revisore esterno del giro 1, che il piano
dichiara corretto (r. 124) ma non lo è: la divisione del guadagno in due parti (r. 76-77) si scrive ma non entra
nella regola.

Correzione (deciso da Claude, da rivedere): nella regola di r. 85-88, VIVA si decide con il guadagno calcolato **solo**
con le costanti delle istanze svegliate da almeno due carichi (provate dal lascia-uno-fuori) più quelle di S'; il
guadagno con anche le costanti delle 5 istanze con un solo carico vale come tetto, con il verdetto "da provare con
altri carichi". La strada (0 €, da proporre, non da fare in questo passo): un secondo carico per ogni funzione con un
solo carico (tabelle delle pagine diverse per C3, altre operazioni FPU per C1, un altro indirizzo d'errore per C5, un
altro timer per C2, un'altra dimensione per C7), come già suggerito dal revisore esterno del giro 1 (b).

## Sezione 2: Qualità del codice e casi limite

### N3 — MEDIO — Una `memr` che cambia ma finisce nella logica tolta fa entrare una memoria fra gli ingressi (rilievo R2 del giro 1 corretto solo in parte)

`[INFORMATIONAL] (confidence: 8/10)` PIANO-KO-FINE.md:55-57; fnx.py `op` (`memr`: `args[0]` è la memoria); knockout.py:192-194.

La regola nuova: ingressi = valori nati fuori dalla logica tolta e letti da essa (argomenti, `next`, scritture). Una
`memr` non costante può finire nella logica tolta quando i suoi lettori sono tutti costanti (o morti con F2); il suo
primo argomento è la memoria. Prova (`/tmp/kofine2/prova3.py`): `memr` di W con indirizzo che cambia, letta solo da un
`and` con 0 (fermo, messo a costante). Logica tolta `[5, 6, 7]` (la `memr` compresa), ingressi `{1, 2}`, memorie fra
questi `[1]`. `f.larghezza(memoria)` dà `KeyError` (già provato nel giro 1, P2) e `ingressi_di` si ferma apposta in
questo caso (knockout.py:193-194). Il piano copre solo le `memr` a costante.

Correzione (deciso da Claude, da rivedere): una `memr` della logica tolta che legge una memoria viva diventa lei stessa
un ingresso per l'host (resta calcolata nel chip, `radici_in_piu`, bit = sua larghezza); la memoria non è un ingresso.
Insieme a N1 la regola diventa una sola: "le `memr` non vanno mai nella logica tolta: o restano vive, o sono un
confine". Caso nel test piccolo.

### N4 — MEDIO — Il secondo conto di costanti e operazioni "dalle righe `const`" non può tornare uguale

`[INFORMATIONAL] (confidence: 9/10)` PIANO-KO-FINE.md:78-81 contro knockout.py:240-245.

`knockout` scrive una riga `const` per una costante solo se qualcosa di vivo la legge (r. 241-244), e fra i "valori
nati in W che non cambiano" del passo 2 ci sono anche le `const` originali di W, che sono già righe `const`. Prova
(`/tmp/kofine2/prova2.py`): registro di W fermo, `const` di W, operazione di W ferma → `costanti messe: 3`, righe
`const` intero 1 e variante 1 (differenza 0); operazioni 3 → 2 (2 tolte, 1 `const` nuova). Il conto "deve essere
uguale" (r. 81) fallisce sempre su un Rocket, e il piano non dice cosa fare quando non torna.

Correzione (deciso da Claude, da rivedere): definire prima cosa si conta in tutti e due i modi: (1) costanti
**lette** (= righe `const` della variante con valore e larghezza che non sono nell'intero, contate da awk, contro
`ko_fine.py` che conta le chiavi `('k', v)` create); (2) operazioni = righe `%n = <op>` meno righe `const`, nell'intero
e nella variante. Le `const` originali di W si tolgono dall'elenco delle costanti del passo 2 (non cambiano per
definizione e non tolgono niente).

## Sezione 3: Test

Diagramma di copertura (aggiornato al giro 2):

```
codice nuovo                 prova nel piano                      manca
traccia dei valori di W      confronta su A,B,C0-C7 (passo 4)      -
costanti(W)                  lascia-uno-fuori (5b)                 5 istanze con un solo carico (N2)
pulizia F2                   confronta su intero-F2 e S'-F2        -
ingressi per l'host          nessuna prova piccola                 memr a costante (N1), memr che cambia (N3)
conto di costanti/op         awk sui .fnx                          definizione del conto (N4)
```

Test piccolo (`test_ko_fine.py`) da aggiungere ai 4 casi del giro 1: i casi di `prova.py` (N1: la `memr` deve
restare in `g`) e `prova3.py` (N3: nessuna memoria fra gli ingressi).

## Sezione 4: Prestazioni

Nessun rilievo nuovo. Stima delle tracce già corretta (30-60 min in 4 processi).

## Altri rilievi

### N5 — BASSO — "10 carichi A, B, C0-C8 ... dagli altri 9": i carichi sono 11

PIANO-KO-FINE.md:72-73 e 87 ("numero di carichi su 10"). A, B e C0-C8 sono 11 (`risveglio.py` r. 27: 9 carichi C;
stima r. 99: "Tracce di 11 carichi"). La regola scritta prima della misura deve dire su quale insieme si conta.
Correzione: "per ognuno degli 11 carichi, costanti imparate dagli altri 10; numero di carichi su 11".

## NOT in scope

Costo dei controlli sull'host; FPGA vera; suite ISA RISC-V; i carichi nuovi proposti in N2 (lavoro nuovo, da
proporre a Mirco).

## What already exists

Riuso giusto del codice esistente; i file di `idee-fable` sono gli stessi a `559e3dca` (worktree verificato). La
regola unica degli ingressi va scritta una volta sola in `ko_fine.py` e usata per tutte le varianti (red flag 6 del
giro 1: rispettato dal piano).

## Failure modes

| percorso | guasto | coperto? | si vede? |
| --- | --- | --- | --- |
| memr a costante | non calcolata nel chip, memoria tolta con F2 (N1) | no | no, silenzioso (gonfia il guadagno) |
| costanti delle 5 istanze con un solo carico | sbagliate su un altro programma (N2) | no | no, silenzioso |
| memr che cambia nella logica tolta | memoria fra gli ingressi (N3) | no | sì (`KeyError`) |
| secondo conto | non torna mai (N4) | no | sì |

Buchi critici silenziosi: 2 (N1, N2).

## Parallelizzazione

Un solo filone; tracce e compilazioni in 4 processi come dice il piano.

## Decisioni non risolte (tutte "deciso da Claude, da rivedere")

- N1: le `memr` non si mettono mai a costante.
- N2: VIVA solo con le costanti provate dal lascia-uno-fuori; il resto è tetto; carichi nuovi da proporre.
- N3: la `memr` della logica tolta su memoria viva è il confine (ingresso con la sua larghezza).
- N4: definizione del secondo conto (costanti lette, operazioni senza `const`), `const` originali escluse.
- N5: 11 carichi.

## Riassunto

- Step 0: scope accettato così com'è; righe REALITY 7/7 a mano (script non installato), 1 premessa non verificata.
- Correzioni del giro 1: 10 su 13 giuste; R2 e l'ALTO esterno 1 non corretti nella sostanza; il secondo conto nuovo ha un errore.
- Architettura: N1 ALTO, N2 ALTO. Qualità: N3 MEDIO, N4 MEDIO. Test: 2 casi da aggiungere. Prestazioni: nessuno.
  Altri: N5 BASSO.
- Voce esterna: non disponibile in questo processo.
- Esito: **NON PULITO** (0 CRITICI, 2 ALTI, 2 MEDI, 1 BASSO).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 (not persisted: niente Review Log) | ISSUES OPEN | 5 issues, 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessun fornitore esterno in questo processo; il revisore esterno va lanciato dalla sessione madre.
- **VERDICT:** nessuna revisione CLEAR; eng review required.
