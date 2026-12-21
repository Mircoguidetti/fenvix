# Revisione gstack `plan-eng-review` del piano del knock-out fine, giro 3 (21/12/2026)

Bersaglio (scelto dalla sessione che mi ha lanciato, non chiesto): `docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md`
(140 righe), dopo le correzioni dei giri 1 e 2 (rapporti `01`-`04` in questa cartella).
Skill: gstack `plan-eng-review`, repo garrytan/gstack commit a7273c0, copia in `/home/claude/gstack/src/plan-eng-review/`
(`SKILL.md`, `sections/preamble.md`, `sections/checklist.md`, `sections/review-sections.md`), seguita a mano.
Nessun file del repo modificato tranne questo rapporto. Nessuna misura sul chip (i `.fnx` non ci sono): lettura del
codice, conti sui JSON salvati e tre piccole prove Python fuori dal repo (`/tmp/kofine3/loo.py`, `quota.py`,
`conto.py`, lanciate con `python3 -I`).

## Come è stata eseguita la skill (e cosa è stato saltato)

- Scope gate: eccezione 2 (bersaglio nominato con il percorso).
- Script `bin` di gstack non installati: saltati `gstack-skill-start` (modo degradato), `gstack-slug`,
  `gstack-design-doc-find`, `gstack-plan-reality rows/check` (righe REALITY scritte a mano, senza `PLAN_REALITY`),
  learnings, Review Log, telemetria.
- Voce esterna (Outside Voice): non disponibile in questo processo (niente codex, niente strumento per lanciare
  un'altra istanza). Il revisore esterno va lanciato a parte dalla sessione madre.
- Ricerca web: non usata (nessuno schema esterno nuovo; tutto è codice del repo).
- Domande: questo processo non può chiedere. Ogni scelta è **deciso da Claude, da rivedere**.

## Step 0: Scope Challenge

- Cosa esiste già: `knockout.knockout`, `confronta`, `ingressi_di`, `risveglio.trova_rom/metti_rom`,
  `due_rocket.misura`, `base_stesso_compilatore.velocita` (invariato dai giri 1-2).
- Lavoro nuovo: `ko_fine.py`, il suo test, `ko_fine_conto.sh`: 3 file, 0 classi. Sotto la soglia (8 file / 2 classi):
  parte B saltata. **Scope accettato così com'è.**

Righe REALITY (a mano):

- REALITY: premise-table finding 1 premessa non regge: "il lascia-uno-fuori di F-provato" prova le 11 istanze "provate" (per 4 di esse nessun carico può mostrare una rottura, R1) PIANO-KO-FINE.md:89-91; unverified=1 (compilatore del 17/12 = quello di `risveglio-base.json`, si prova al passo 1b).
- REALITY: already-done pass nessun `ko_fine` nel repo (`ls lab/rtl-fpga/idee-fable/`: nessun `ko_fine*`) PIANO-KO-FINE.md:14-15
- REALITY: surface-check pass `knockout.py` r. 21-22 carica compilatore e convertitore dalla propria cartella; `knockout` salta le radici costanti (r. 211, 258), quindi la regola "memr mai a costante" serve davvero PIANO-KO-FINE.md:36-47
- REALITY: binding-decisions pass D2 citata con data e ora PIANO-KO-FINE.md:3-4
- REALITY: numbers finding "circa 300 compilazioni" = 6 varianti x 49 k (24 di M1 + 25 di M2) = 294: non conta F-provato e F-tutto (R2) PIANO-KO-FINE.md:106
- REALITY: deferred-asks pass (nessuna issue collegata)
- REALITY: pr-count pass nessun PR; 3 file nuovi in una cartella PIANO-KO-FINE.md:5-7

## Controllo delle correzioni del giro 2

| rilievo giro 2 | dove nel piano | esito |
| --- | --- | --- |
| N1 ALTO / esterno 2 MEDIO: `memr` a costante scartata da `knockout` | passo 2, r. 45-47 | corretto: le `memr` non si mettono mai a costante, quindi r. 211 e r. 258 di `knockout.py` non le toccano |
| N2 ALTO / esterno 1 ALTO: 5 istanze con un solo carico | passo 5b r. 79-80, regole r. 89-94 | corretto in parte: il verdetto ora si decide con F-provato (giusto), ma il controllo del lascia-uno-fuori è per carico e non vede le rotture nelle 11 istanze "provate" proprio sui 5 carichi che le svegliano di più (R1, nuovo ALTO) |
| N3 MEDIO: memoria fra gli ingressi | passo 3, r. 57-58 | corretto: la `memr` della logica tolta va in `radici_in_piu`, diventa viva (non è costante) e con lei la memoria (r. 216-218 seguono gli argomenti); il "si ripete" converge |
| N4 MEDIO: secondo conto sulle righe `const` | passo 6, r. 82-85 | corretto per il lato awk; il primo lato non è definito e quello naturale non torna (R3, BASSO) |
| N5 BASSO: 11 carichi | passo 5b, r. 75-76 | corretto |

## Sezione 1: Architettura

Flusso: tracce (passo 2) → costanti → knock-out F1/F2 (passo 3) → `confronta` (passo 4) → compilazioni (passo 5) →
lascia-uno-fuori con F-provato e F-tutto (5b) → secondo conto (6). Design-twice: nessun modulo con interfaccia
pubblica (script di laboratorio): saltato.

### R1 — ALTO — Il controllo del lascia-uno-fuori è per carico: sui 5 carichi dove il metodo a grana di istanza rompe già, le rotture di F-provato non si vedono; per 4 delle 11 istanze "provate" non esiste nessun carico che le possa mostrare

`[CRITICAL] (confidence: 9/10)` PIANO-KO-FINE.md:89-91: "il lascia-uno-fuori di F-provato non deve rompere costanti
**in carichi dove** il metodo a grana di istanza non rompe".

Prova (`/tmp/kofine3/loo.py` su `risultati/risveglio.json`, `carichi.*.sveglie` ristretto alle 16 istanze di
`S_primo.tolte`):

```
grana di istanza rompe su: ['C1', 'C2', 'C3', 'C5', 'C7']
Queue8_BundleMap_16  svegliata da C3, C7, C8;  carichi dove una rottura fine si vede: C8
Queue8_BundleMap_18, Queue8_BundleMap_2, nodeIn_b_q, nodeOut_c_q, tlb_pmp, pma
                     svegliate da C0-C8;       carichi dove una rottura fine si vede: C0, C4, C6, C8
nodeIn_r_deq_q, nodeOut_ar_deq_q, qs_queue_3, Queue1_BundleMap_1
                     svegliate da C2, C3, C5;  carichi dove una rottura fine si vede: nessuno
controesempio: F-provato rompe una costante di qs_queue_3 lasciando fuori C3 -> regola r.90-91 passa? True
```

Perché: lasciando fuori C1, C2, C3, C5 o C7 il metodo a grana di istanza rompe sempre (ognuno è l'unico a svegliare
una delle 5 istanze: C3 `ptw`, C1 `fpmu`, C5 `wrapped_error_device`, C7 `TLBroadcastTracker_1`, C2 `intsource`).
Su quei carichi la regola permette a F-provato di rompere qualsiasi cosa. Le 4 code MMIO sono svegliate solo da C2,
C3, C5, tutti carichi "esenti": le loro costanti fini entrano in F-provato come "provate", ma nessun esito del
lascia-uno-fuori le può bocciare. Le altre 7 si possono bocciare solo su 4 carichi su 9 (C0, C4, C6, C8;
`Queue8_BundleMap_16` solo su C8), e i carichi esenti sono proprio quelli che le fanno lavorare in modo diverso
(MMIO, tabelle delle pagine, FPU). È lo stesso buco dei giri 1-2 (costanti mai messe alla prova fuori campione),
spostato dentro le 11 istanze.

Il metodo a grana di istanza, per costruzione, non rompe mai nessuna delle 11 (ognuna è svegliata da almeno 2
carichi, quindi lasciandone fuori uno resta sveglia negli altri). Quindi il confronto giusto è per istanza, non per
carico.

Correzione (deciso da Claude, da rivedere): regola di r. 89-91 così: "nel lascia-uno-fuori, per ognuno degli 11
carichi, le costanti di F-provato **dentro le 11 istanze** imparate dagli altri 10 non devono rompersi sul carico
lasciato fuori (zero rotture; il metodo a grana di istanza ne ha zero su queste istanze per costruzione). Le rotture
fuori dalle 11 istanze (quelle di S') si confrontano con il metodo a grana di istanza istanza per istanza." Se si
usa il piano B1 (costanti in tutto il chip fuori da S'), la stessa regola per istanza vale anche lì. Nel test
piccolo: il controesempio sopra (rottura in un'istanza svegliata solo da carichi esenti) deve dare "non passa".

## Sezione 2: Qualità del codice e casi limite

### R2 — MEDIO — F-provato e F-tutto non sono stati portati nei passi 4, 5, nella stima e nel piano B; il piano B parte con F1/F2, mentre F-provato da solo quasi certamente non arriva a 1,15

`[INFORMATIONAL] (confidence: 8/10)` PIANO-KO-FINE.md:62, 67-68, 106, 115.

- Passo 4 (r. 62): "ogni FNX-IR che si compila (intero-F2, S', S'-F2, F1, F2)": F-provato, la variante che decide il
  verdetto (r. 89), non è nell'elenco della prova di correttezza; F1/F2 sono pulizie, F-provato/F-tutto sono insiemi
  di costanti, quindi le combinazioni sono 4 (F-provato/F-tutto × F1/F2) e l'elenco ne nomina 2 senza dire quali.
- Passo 5 (r. 67-68) e stima (r. 106): "circa 300 compilazioni" = 6 varianti × 49 k (M1 k = 9-32: 24; M2 k = 16-40:
  25) = 294. Con le 4 combinazioni le varianti sono 8, cioè 392 compilazioni (+98, circa +2-4 min in 4 processi a
  5-10 s: poco, ma il conto scritto non torna).
- Piano B (r. 115): B1 parte "se F1 e F2 restano sotto 1,15". Conto STIMATO (`/tmp/kofine3/quota.py`, costo L2 di
  `test3-knockout.json` `AB_misura.top20`, fuori dalla top20 fra 0 e il minimo 44): le 11 istanze provate pesano
  795-1.015 su 2.796-3.060 di W, cioè **28-34%**; per 1,15 serve togliere circa il 60% delle istruzioni di W (r. 12-13).
  Anche togliendo il 100% delle 11 istanze, F-provato da solo non arriva a 1,15 (il costo L2 è solo un peso, non le
  istruzioni compilate: relazione STIMATA). Se F-tutto supera 1,15, la regola di r. 91-92 dà "da provare con carichi
  nuovi" e B1, che darebbe costanti provabili fuori da W (istanze attive in A e B, che il lascia-uno-fuori vede),
  non partirebbe.

Correzione (deciso da Claude, da rivedere): nominare le 4 combinazioni e metterle tutte nel passo 4 e nel passo 5;
stima "circa 390 compilazioni"; piano B1 con innesco "se **F-provato** resta sotto 1,15"; scrivere prima della
misura, come STIMATO, che F-provato da solo vale al più il 28-34% di W per il costo L2, così un risultato sotto 1,15
non si legge come sorpresa e la strada (B1, carichi nuovi per le 5 funzioni) è già scritta.

### R3 — BASSO — Nel secondo conto il primo lato non è definito, e quello naturale (`conteggi['operazioni']` di `knockout`) conta le `const` originali: i due conti non tornano

`[INFORMATIONAL] (confidence: 8/10)` PIANO-KO-FINE.md:82-85 contro knockout.py:264-265 (`'operazioni': len(vivi_n)`,
che comprende i nodi `const` originali vivi).

Prova (`/tmp/kofine3/conto.py`: registro di W fermo, `and` di W fermo che legge una `const 5` di W, letto da un
`add` fuori; registro e `and` a costante):

```
knockout operazioni intero, variante, tolte: 3 1 2
awk righe op senza const intero, variante, tolte: 2 1 1
```

La `const 5` originale muore insieme al suo lettore: `knockout` la conta fra le operazioni tolte, l'awk "senza le
const" no. Il conto non è silenzioso (si vede che non torna), per questo BASSO.

Correzione (deciso da Claude, da rivedere): scrivere che anche `ko_fine.py` conta le operazioni senza i nodi `const`
(intero e variante), non con `conteggi['operazioni']`.

### R4 — BASSO — Riga doppia nelle regole di decisione

PIANO-KO-FINE.md:94-95: la r. 95 ripete la fine della r. 93-94 ("si scrive quante istruzioni mancano e la strada per
arrivarci); **< 1,06 non serve** come leva da sola."). Resto di una correzione. Correzione: togliere la r. 95.

## Sezione 3: Test

```
codice nuovo                 prova nel piano                       manca
traccia dei valori di W      confronta su A,B,C0-C7 (passo 4)       -
costanti(W)                  lascia-uno-fuori (5b)                  regola per istanza, non per carico (R1)
F-provato / F-tutto          nessuna (non sono nel passo 4)         confronta su tutte e 4 le combinazioni (R2)
pulizia F2                   confronta su intero-F2 e S'-F2         -
ingressi per l'host          memr mai a costante, memr al posto     -
                             della memoria (passi 2-3)
secondo conto                awk senza const                        stesso conto nel primo lato (R3)
```

Test piccolo da aggiungere: il controesempio di R1 (deve dare "non passa"); il caso di `conto.py` (i due conti uguali).

## Sezione 4: Prestazioni

Nessun rilievo nuovo oltre al conto delle compilazioni (R2: 392 invece di 294, pochi minuti).

## NOT in scope

Costo dei controlli sull'host; FPGA vera; suite ISA RISC-V; carichi nuovi per le 5 funzioni con un solo carico
(lavoro nuovo, da proporre a Mirco).

## What already exists

Riuso giusto del codice esistente; regola unica degli ingressi scritta una volta sola (passo 3).

## Failure modes

| percorso | guasto | coperto? | si vede? |
| --- | --- | --- | --- |
| lascia-uno-fuori di F-provato | rotture nelle 11 istanze su C1, C2, C3, C5, C7 ignorate (R1) | no | no, silenzioso (VIVA con costanti rotte fuori campione) |
| F-provato | non passa da `confronta` (R2) | no | no |
| piano B | B1 non parte se F-tutto ≥ 1,15 e F-provato no (R2) | no | sì, ma a lavoro finito |
| secondo conto | non torna per le `const` originali (R3) | no | sì |

Buchi critici silenziosi: 1 (R1).

## Parallelizzazione

Un solo filone; tracce e compilazioni in 4 processi come dice il piano.

## Decisioni non risolte (tutte "deciso da Claude, da rivedere")

- R1: confronto del lascia-uno-fuori per istanza; zero rotture ammesse nelle 11 istanze di F-provato.
- R2: 4 combinazioni nominate nei passi 4 e 5; stima 390 compilazioni; B1 innescato da F-provato; tetto STIMATO 28-34%
  scritto prima.
- R3: stesso conto senza `const` nei due lati.
- R4: togliere la r. 95.

## Riassunto

- Step 0: scope accettato così com'è; righe REALITY 7/7 a mano (script non installato), 1 premessa non verificata.
- Correzioni del giro 2: N1, N3, N5 giuste; N2 giusta nell'idea (verdetto con F-provato) ma con un nuovo buco nella
  regola (R1); N4 giusta per metà (R3).
- Architettura: R1 ALTO. Qualità: R2 MEDIO, R3 BASSO, R4 BASSO. Test: 2 casi da aggiungere. Prestazioni: nessuno.
- Voce esterna: non disponibile in questo processo.
- Esito: **NON PULITO** (0 CRITICI, 1 ALTO, 1 MEDIO, 2 BASSI).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 (not persisted: niente Review Log) | ISSUES OPEN | 4 issues, 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** nessun fornitore esterno in questo processo; il revisore esterno va lanciato dalla sessione madre.
- **VERDICT:** nessuna revisione CLEAR; eng review required.
